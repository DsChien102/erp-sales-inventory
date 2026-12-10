// Hàm thuần đối chiếu Dart + mọi ca vẽ được. Chạy: node --test (từ thư mục html/).
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { render, caseView, renderView } from '../app/main.js';
import { CASES, SCREENS, GROUPS } from '../app/cases.js';
import { chipLabel, emptyCopy, localStockFilter, stockText, cfDisplay, filterLabel } from '../app/list.js';
import { pctShort, pricePercentLabel, stepTitles, hasAnyData, matchUnits, createState } from '../app/create.js';
import { money } from '../app/data.js';

test('formatCatalogCurrency', () => {
  assert.equal(money(125000), '125.000 đ');
  assert.equal(money(1250000), '1.250.000 đ');
  assert.equal(money(104000.00000000001), '104.000 đ');
});

test('ProductCatalogFilterChips: nhãn có / không số', () => {
  assert.equal(chipLabel('all', { all: 48 }), 'Tất cả (48)');
  assert.equal(chipLabel('inStock', { all: 48 }), 'Còn hàng');
});

test('_ProductCatalogEmptyState: câu theo chip, không xét từ khoá', () => {
  assert.deepEqual(emptyCopy('all', false), ['Chưa có sản phẩm nào được tạo', null, true]);
  assert.equal(emptyCopy('incomplete', true)[0], 'Không có sản phẩm "Thiếu dữ liệu"');
  assert.equal(emptyCopy('all', true)[0], 'Không tìm thấy sản phẩm');
  assert.equal(filterLabel('inactive'), 'Ngừng KD');
});

test('Lọc tồn cục bộ + ô tồn', () => {
  const items = [{ stock: 3 }, { stock: 0 }, { stock: null }];
  assert.equal(localStockFilter(items, 'inStock').length, 1);
  assert.equal(localStockFilter(items, 'outOfStock').length, 1);
  assert.equal(localStockFilter(items, 'all').length, 3);
  assert.deepEqual(stockText({ stock: null }), { text: 'Chưa TL tồn', kind: 'muted' });
  assert.equal(stockText({ stock: 5 }), null); // không có stockLabel → không vẽ gì
  assert.deepEqual(stockText({ stock: 24, stockLabel: '24' }), { text: '24', kind: 'normal' });
  assert.deepEqual(stockText({ stock: 0, stockLabel: '0 hộp' }), { text: 'Hết', kind: 'out' });
  assert.equal(cfDisplay('1500'), '1.500');
  assert.equal(cfDisplay('Viên nén'), 'Viên nén');
});

test('T2-F5: nhãn gợi ý giá gọn (pctShort) cả web lẫn iPhone', () => {
  assert.equal(pctShort(0.28 * 100), '28');
  assert.equal(pctShort(12.5), '12,5');
  assert.equal(pricePercentLabel('Giá niêm yết gợi ý', 0.28 * 100), 'Giá niêm yết gợi ý (+28%)');
  assert.equal(pricePercentLabel('Giá bán sàn gợi ý', 12.5), 'Giá bán sàn gợi ý (+12,5%)');
});

test('Bước tạo: số thứ tự, hasAnyData, gợi ý đơn vị', () => {
  assert.deepEqual(stepTitles([]).slice(-1), ['6. Ghi chú']);
  assert.deepEqual(stepTitles([{ name: 'Thông tin dược' }]).slice(5), ['6. Thông tin dược', '7. Ghi chú']);
  assert.equal(hasAnyData(createState('new')), false);
  assert.equal(hasAnyData({ ...createState('new'), lot: true }), false);
  assert.equal(hasAnyData(createState('name-error')), true);
  assert.deepEqual(matchUnits(['hộp', 'hũ', 'chai', 'lọ'], 'h'), ['hộp', 'hũ', 'chai']);
  assert.deepEqual(matchUnits(['hộp', 'lọ'], 'hop'), ['hộp']);
});

test('Mọi màn thuộc một đợt; mọi ca vẽ được ở cả hai khổ', () => {
  const groups = new Set(GROUPS.map((g) => g.id));
  for (const s of SCREENS) assert.ok(groups.has(s.group), s.id);
  for (const [screen, states] of Object.entries(CASES)) {
    for (const state of states) {
      for (const device of ['iphone', 'web']) {
        const html = render(screen, state, device);
        assert.ok(html.length > 500, `${screen}/${state}/${device}`);
        assert.ok(!html.includes('undefined'), `undefined trong ${screen}/${state}/${device}`);
        assert.ok(!html.includes('NaN'), `NaN trong ${screen}/${state}/${device}`);
      }
    }
  }
});

import { evaluate, statusBadge, priceBandSubtitle, profileStockText, valueLine, ctaLabel } from '../app/pcc.js';

test('ProductReadinessEvaluator + nhãn PCC', () => {
  const full = { unit: 'hộp', images: 3, basePrice: 1, band: {}, cfMissing: false };
  assert.deepEqual(evaluate(full), { ready: true, blockers: [] });
  const noImg = evaluate({ ...full, images: 0 });
  assert.equal(noImg.ready, true);
  assert.deepEqual(noImg.blockers, ['missing_image']); // vẫn đếm vào "Cần bổ sung (1)"
  assert.deepEqual(evaluate({ images: 0, basePrice: null }).blockers, ['missing_base_unit', 'missing_image', 'missing_price', 'missing_price_band']);
  assert.deepEqual(statusBadge({ deleted: false, ready: false }), ['Thiếu dữ liệu', 'danger']);
  assert.deepEqual(statusBadge({ inactive: true, ready: true }), ['Ngừng KD', 'neutral']);
  assert.equal(statusBadge({ ready: true, loaded: false }), null);
});

test('Chữ phụ thẻ PCC + lịch sử', () => {
  assert.equal(priceBandSubtitle({ list: 125000, floor: 110000, rule: 'Khung giá mặc định' }, 'hộp'), 'Niêm yết: 125.000 đ · Sàn: 110.000 đ · Đơn vị: hộp · Khung giá mặc định');
  assert.equal(priceBandSubtitle({ list: 18000, floor: 15000, custom: true, rule: 'X' }, 'lon'), 'Niêm yết: 18.000 đ · Sàn: 15.000 đ · Đơn vị: lon · Giá riêng');
  assert.equal(priceBandSubtitle(null, 'Hộp'), 'Thiếu khung giá bán');
  assert.equal(profileStockText(0, null), 'Tồn (cơ sở): 0 (Hết hàng)');
  assert.equal(profileStockText(24, 'hộp'), 'Tồn (hộp): 24');
  assert.equal(valueLine({ before: 'active', after: 'inactive' }), 'active — inactive');
  assert.equal(valueLine({ masked: true, before: 'a', after: 'b' }), '*** — ***');
  assert.equal(valueLine({}), '');
  assert.equal(ctaLabel('missing_price_band'), 'Thiết lập giá');
});

import { ratioText, unitsSaveEnabled, formatRate } from '../app/sub.js';

test('Màn con: tỉ lệ khung cửa hàng, nút lưu màn đơn vị', () => {
  assert.equal(ratioText(102400, 80000), '28%');
  assert.equal(ratioText(null, 80000), '—');
  assert.equal(ratioText(1, 0), '—');
  assert.equal(unitsSaveEnabled({ persisted: false, editingBase: false }), false);
  assert.equal(unitsSaveEnabled({ persisted: false, editingBase: true, input: 'Hộp', base: '' }), true);
  assert.equal(unitsSaveEnabled({ persisted: false, editingBase: true, input: 'HỘP', base: 'hộp' }), false);
  assert.equal(unitsSaveEnabled({ persisted: false, editingBase: false, adding: true, convName: ' ' }), false);
  assert.equal(unitsSaveEnabled({ persisted: false, editingBase: false, adding: true, convName: 'Thùng' }), true);
  assert.equal(formatRate(20), '20');
  assert.equal(formatRate(2.5), '2.5');
});

import { ruleValues, deltaText, fieldMeta } from '../app/settings.js';

test('Cài đặt: tỉ lệ khung giá cửa hàng, dòng phụ trường', () => {
  assert.deepEqual(ruleValues({ list: 0.28, floor: 0.14 }), ['+28.0%', '14.0%']);
  assert.deepEqual(ruleValues(null), ['—', '—']);
  assert.equal(deltaText(0.25, 0.28, '+'), '(+25.0% → +28.0%)');
  assert.equal(deltaText(null, 0.2), null);
  assert.equal(fieldMeta({ type: 'singleSelect', required: true, search: true, filter: true, list: true }), 'Single select • Bắt buộc • Tìm kiếm • Lọc • Hiển thị');
  assert.equal(fieldMeta({ type: 'text' }), 'Text');
});

test('Sửa 2026-12-06: trạng thái PCC, thử lại, nút lưu iPhone, ô đơn vị web, bỏ khôi phục', () => {
  for (const d of ['iphone', 'web']) {
    const inactive = render('pcc', 'inactive', d);
    assert.ok(inactive.includes('Ngừng KD') && inactive.includes('Kinh doanh lại · Xoá sản phẩm'), `inactive ${d}`);
    const ld = render('pcc', 'loading', d);
    const pane = d === 'web' ? ld.slice(ld.indexOf('t2d-pane')) : ld;
    assert.ok(!pane.includes('Thiếu dữ liệu') && pane.includes('t2-skel'), `loading ${d}`);
    assert.ok(render('pcc', 'error', d).includes('Thử lại'), `pcc error ${d}`);
    assert.ok(render('list', 'error', d).includes('Thử lại'), `list error ${d}`);
    assert.ok(!render('list', 'error-permission', d).includes('Thử lại'), `permission ${d}`);
    assert.ok(!/Khôi phục/.test(render('pcc', 'danger-open', d)), `no restore ${d}`);
  }
  assert.ok(!CASES.pcc.includes('deleted') && !CASES['pcc-sheet'].includes('restore'));
  assert.ok(render('list', 'loaded', 'web').includes('>Ngừng KD<'));
  const saveOff = (h) => /<button[^>]*disabled[^>]*><span>Lưu thay đổi/.test(h);
  for (const [s, st] of [['note', 'default'], ['custom-fields', 'default'], ['base-price', 'default'], ['images', 'default'], ['edit-band', 'store']]) {
    assert.ok(saveOff(render(s, st, 'iphone')), `${s}/${st} iPhone: Lưu phải mờ`);
  }
  const web = render('create', 'unit-dropdown', 'web');
  // T2-F5: web mỗi lần một mục → kiểm ở mục lục: bước giá vẫn "Cần đơn vị cơ sở" khi ô đơn vị còn đang gõ.
  assert.ok(!web.includes('Giá cơ sở (h)') && web.includes('Cần đơn vị cơ sở') && !web.includes('<small>h</small>'));
});

test('T2-F4 (2026-12-07): đơn vị / khung giá — thử lại, chờ giá cơ sở, lỗi sàn, hộp thoại từ 840', () => {
  for (const d of ['iphone', 'web']) {
    assert.ok(render('units', 'error', d).includes('Thử lại'), `units error ${d}`);
    assert.ok(render('price-bands', 'error', d).includes('Thử lại'), `price-bands error ${d}`);
    assert.ok(render('edit-band', 'floor-error', d).includes('Giá sàn không được lớn hơn giá niêm yết.'), `floor ${d}`);
    assert.ok(render('edit-band', 'store-unavailable', d).includes('Cần có Giá cơ sở trước khi áp dụng khung giá cửa hàng.'), `store ${d}`);
  }
  assert.ok(render('price-bands', 'pending', 'iphone').includes('Chờ giá cơ sở'));
  assert.ok(render('price-bands', 'pending', 'web').includes('Đã cấu hình – chờ Giá cơ sở'));
});

test('T2-F5 (2026-12-08): màn tạo web từ 840, câu giá cơ sở TH-02, Tiếp khoá khi khung cửa hàng chưa sẵn', () => {
  const at = (st, w, d = 'web') => { const v = caseView('create', st, d); v.width = w; return renderView(v); };
  assert.ok(at('new', 900).includes('t2cw-nav'), '900: bố cục web');
  assert.ok(!at('new', 839, 'iphone').includes('t2cw-nav'), '839: bố cục iPhone');
  assert.ok(render('create', 'cost', 'web').includes('Giá cơ sở dùng để tính giá bán gợi ý.'));
  assert.ok(render('create', 'price-store', 'web').includes('(+28%)'));
  assert.ok(!render('create', 'price-store', 'web').includes('000000'));
  // Người dùng chốt 2026-12-08: iPhone chân "Quay lại | Tiếp" (không "Bỏ qua", không màn "Các mục"); web mỗi lần một mục.
  const ip = (st) => render('create', st, 'iphone');
  assert.ok(!ip('new').includes('Bỏ qua') && !ip('new').includes('Quay lại</span>'), 'bước 1: không Bỏ qua, không Quay lại');
  assert.ok(ip('images').includes('Quay lại</span>') && ip('images').includes('>Tiếp<'), 'bước 2: Quay lại | Tiếp');
  assert.ok(ip('note').includes('Quay lại</span>') && ip('note').includes('Lưu sản phẩm'), 'bước cuối: Quay lại | Lưu sản phẩm');
  assert.ok(!CASES.create.includes('collapsed') && !ip('submitting').includes('Các mục</h2>'));
  const nextOff = (h) => /<button[^>]*t2cm-next[^>]*disabled/.test(h);
  assert.ok(nextOff(ip('price-store-missing')) && nextOff(ip('price-store-loading')), 'Tiếp mờ khi chưa có khung cửa hàng');
  assert.ok(!nextOff(ip('price-store')) && !nextOff(ip('price-custom')) && !nextOff(ip('price-no-unit')));
  const web = render('create', 'price-store', 'web');
  assert.equal((web.match(/class="t2cw-sec"/g) || []).length, 1, 'web: chỉ một thẻ mục');
  assert.ok(web.includes('Khung giá bán</h2>') && !web.includes('Nhận diện</h2>'));
  const iv = caseView('image-add', 'default', 'web'); iv.width = 900;
  assert.ok(renderView(iv).includes('Kéo thả ảnh vào đây'), 'image-add 900: hộp thoại web');
});

test('T2-F6 (2026-12-08): Cài đặt web từ 840 (← khi không thanh bên), tên kiểu tiếng Việt, thuộc tính theo BR-48, người làm là tên', () => {
  const at = (sc, st, w) => { const v = caseView(sc, st, 'web'); v.width = w; return renderView(v); };
  assert.ok(at('settings', 'default', 900).includes('t2st-nav'), '900: trang hai cột');
  assert.ok(at('settings', 'default', 900).includes('t2st-back'), '900: có ← (không thanh bên)');
  assert.ok(!at('settings', 'default', 1280).includes('t2st-back'), '1280: có thanh bên, không ←');
  assert.ok(!at('upsert-field', 'select', 839).includes('t2fd'), '839: bố cục iPhone');
  const g = render('cf-group', 'loaded', 'web');
  assert.ok(g.includes('Tuỳ chọn') && !g.includes('Single select') && !/>Text</.test(g), 'cột Kiểu tiếng Việt');
  for (const d of ['iphone', 'web']) {
    const f = render('upsert-field', 'select', d);
    assert.ok(!/readiness|field\./.test(f), `không chữ Anh ${d}`);
    assert.ok(!render('upsert-field', 'required-confirm', d).includes('blocker'), `hộp bắt buộc ${d}`);
  }
  assert.ok(render('store-rule-history', 'loaded', 'web').includes('Lan Anh'));
  for (const d of ['iphone', 'web']) for (const [sc, st] of [['upsert-group', 'create'], ['upsert-group', 'edit'], ['upsert-field', 'create'], ['upsert-field', 'edit']])
    assert.ok(!render(sc, st, d).includes('Mô tả'), `bỏ ô Mô tả ${sc}/${st} ${d} (H1 = A)`);
});
