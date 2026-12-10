// SP-04 PCC trên web (khung ≥ 1024, đã chọn một sản phẩm) — bố cục chốt qua Impeccable Live 2026-11-30, thay 2 cột danh sách 360 | PCC của Flutter.
// Trái: bảng danh sách web (list-web.js) thu hẹp còn 3 cột Sản phẩm · Giá bán · Tồn kho, dòng chọn tô nền thương hiệu.
// Phải: ngăn chi tiết 560 — đầu ngăn (ảnh, tên, nhãn trạng thái, "Giá niêm yết · Tồn (…)", nút Đóng), banner "Cần bổ sung", nhóm
// "Thông tin sản phẩm" (Hồ sơ, Ảnh, Đơn vị, nhóm thông tin bổ sung, Ghi chú), nhóm "Giá & tồn kho" (Giá cơ sở, Khung giá, Tồn kho),
// Lịch sử thay đổi, khối Nâng cao. Chữ từng mục giữ như pcc.js. iPhone / cửa sổ hẹp giữ pccPage.
import { icon } from '../shared/icons.js';
import { badge, button, esc, input, skeleton } from './ds.js';
import { money, photo } from './data.js';
import { webListPage } from './list-web.js';
import { BLOCKER_MSG, HISTORY, ctaLabel, evaluate, historyDate, valueLine, priceBandSubtitle, profileStockText, readinessBanner, statusBadge, dangerSubtitle } from './pcc.js';

/** Bề ngang ngăn chi tiết (tham số "Cột chi tiết" = Nửa khi chốt). */
export const DETAIL_WIDTH = 560;

const thumb = (img) => (img != null
  ? `<img class="t2d-thumb" src="${photo(img)}" alt="">`
  : `<span class="t2d-thumb t2d-thumb--empty">${icon('image')}</span>`);

/** Một dòng mục: hộp icon 32 (hoặc emoji nhóm) + tiêu đề / phụ + nút chữ. */
function row({ ic = '', emoji = '', title, sub, action = 'Sửa', error = false, disabled = false }) {
  const mark = emoji
    ? `<span class="t2d-mark t2d-mark--emoji${error ? ' is-error' : ''}" aria-hidden="true">${emoji}</span>`
    : `<span class="t2d-mark" aria-hidden="true">${icon(ic)}</span>`;
  return `<div class="t2d-row${disabled ? '' : ' is-tap'}">${mark}<span class="t2d-row__t"><b>${esc(title)}</b><span>${esc(sub)}</span>${error ? '<em>Thiếu thông tin bắt buộc</em>' : ''}</span><button type="button" class="t2d-link"${disabled ? ' disabled' : ''}>${esc(action)}</button></div>`;
}
const group = (title, rows) => `<section class="t2d-group">${title ? `<h2>${title}</h2>` : ''}${rows.join('')}</section>`;

/**
 * Khối Nâng cao trên web (chốt Impeccable Live 2026-11-30): dòng chân 48 không khung, kẻ mảnh phía trên — "Nâng cao" + dòng phụ + mũi tên.
 * Mở: các hành động thành dòng 44 (icon 18 + nhãn) chữ đỏ như Flutter, kẻ mảnh giữa các dòng. Chữ giữ như dangerSection (pcc.js).
 */
function webDanger(p, open) {
  const sub = dangerSubtitle(p);
  const item = (ic, l) => `<button type="button" class="t2dz-item">${icon(ic)}<span>${esc(l)}</span></button>`;
  const items = [p.status === 'active' ? item('ban', 'Ngừng kinh doanh') : item('play', 'Kinh doanh lại'), item('trash', 'Xoá sản phẩm')];
  return `<div class="t2dz${open ? ' is-open' : ''}"><button type="button" class="t2dz-head" aria-expanded="${!!open}"><b>Nâng cao</b><small>${esc(sub)}</small>${icon(open ? 'chevronUp' : 'chevronDown')}</button>${open ? `<div class="t2dz-body">${items.join('')}</div>` : ''}</div>`;
}

/** Ngăn chi tiết. o: { p, loading, noTitle, error, dangerOpen, scrollEnd }. */
export function pccPane(o, toastHtml = '') {
  const p = o.p;
  const r = evaluate({ unit: p.unit, images: p.images, basePrice: p.basePrice, band: p.band, cfMissing: p.cfMissing });
  const loaded = !o.loading && !o.error;
  const st = statusBadge({ inactive: p.status === 'inactive', ready: r.ready, loaded });
  const name = o.noTitle ? '' : p.name;
  const facts = loaded
    ? `<p><span>${esc(p.band ? `Giá niêm yết: ${money(p.band.list)}` : 'Giá niêm yết: --')}</span><i>·</i><span>${esc(profileStockText(p.stock, p.unit))}</span></p>`
    : '';
  const head = `<header class="t2d-head">${loaded ? thumb(p.img) : ''}<div class="t2d-head__t"><div class="t2d-head__name"><h1>${esc(name)}</h1>${st ? badge(st[0], { tone: st[1], small: true }) : ''}</div>${facts}</div><button type="button" class="t2d-close" aria-label="Đóng">${icon('close')}</button></header>`;

  let body;
  // P-07 lỗi: thông báo + "Thử lại"; P-01 đang tải: khung xương (sửa 2026-12-06).
  if (o.error) body = `<div class="t2d-center"><div class="t2-retry"><p class="t2-centertext">${esc(o.error)}</p>${button('Thử lại', { variant: 'secondary' })}</div></div>`;
  else if (o.loading) body = `<div class="t2d-scroll" aria-busy="true">${[['35%', '70%', '60%', '65%', '55%'], ['35%', '60%', '70%', '50%'], ['45%']].map((rows) => `<div class="t2-skelcard">${rows.map((w) => skeleton(14, { w, radius: 4 })).join('')}</div>`).join('')}</div>`;
  else {
    const hist = p.history ? `${p.history.summary} · ${p.history.at.slice(0, 10)}` : 'Chưa có lịch sử';
    const info = [
      row({ ic: 'clipboard', title: 'Hồ sơ sản phẩm', sub: `${p.sku ?? 'Chưa có mã SKU'} · ${p.barcode ?? 'Chưa có mã vạch'}` }),
      row({ ic: 'camera', title: 'Ảnh sản phẩm', sub: `${p.images} ảnh` }),
      row({ ic: 'ruler', title: 'Đơn vị đo lường', sub: p.unit || 'Thiếu đơn vị cơ sở' }),
      ...p.groups.map((g) => row({ emoji: g.emoji, title: g.name, sub: `${g.filled}/${g.total} trường đã điền`, error: !!g.missing })),
      row({ ic: 'fileText', title: 'Ghi chú', sub: p.note ? 'Đã điền ghi chú' : 'Chưa có ghi chú' }),
    ];
    const price = [
      row({ ic: 'coins', title: 'Giá cơ sở', sub: p.basePrice != null ? money(p.basePrice) : 'Thiếu Giá cơ sở định giá' }),
      row({ ic: 'tag', title: 'Khung giá', sub: priceBandSubtitle(p.band, p.unit) }),
      row({ ic: 'inventory', title: 'Tồn kho', sub: `${p.stock ?? 0}${p.unit ? ` ${p.unit}` : ''}`, action: 'Xem tồn kho' }),
    ];
    body = `<div class="t2d-scroll"${o.scrollEnd ? ' data-scroll-end' : ''}>
      ${r.blockers.length ? readinessBanner(r.blockers.length) : ''}
      ${group('Thông tin sản phẩm', info)}
      ${group('Giá &amp; tồn kho', price)}
      ${group('', [row({ ic: 'history', title: 'Lịch sử thay đổi', sub: hist, action: 'Xem' })])}
      ${webDanger(p, o.dangerOpen)}
    </div>`;
  }
  return `<section class="t2d-pane" style="--t2d-w:${DETAIL_WIDTH}px" aria-label="Chi tiết sản phẩm">${head}${body}${toastHtml}</section>`;
}

/** Khu Sản phẩm web khi đã chọn: bảng thu hẹp | ngăn chi tiết. lv: trạng thái danh sách (có selectedId). */
export const webPccArea = (lv, paneHtml) => `<div class="t2d"><div class="t2d-table">${webListPage(lv)}</div>${paneHtml}</div>`;

// ---------------------------------------------------------------- hộp thoại vòng đời trên web (chốt Impeccable Live 2026-11-30)
// Thay VSheetDialog có thanh tiêu đề: hộp icon 40 (tone) + tiêu đề + câu, nút Đóng; thẻ sản phẩm đang thao tác (ảnh 36, tên, SKU);
// phần thêm (hộp cảnh báo / lý do / vòng tải / lỗi); chân nút canh phải. Chữ lấy từ pcc.js (LC_TEXT, nhãn nút giữ nguyên).

const lcButtons = (primary, danger) => `<button type="button" class="t2-btn t2-btn--secondary"><span>Huỷ</span></button><button type="button" class="t2-btn t2-btn--primary${danger ? ' t2-btn--danger' : ''}"><span>${esc(primary)}</span></button>`;

/**
 * o: { title, p, ic, tone: 'danger' | 'brand', text, extra, primary: [nhãn, đỏ?] | null, closeOnly, loading }
 * loading: chuỗi "Đang …" → vòng tải + chữ nằm bên phải thẻ sản phẩm (chốt Live 2026-11-30); cancelable → chân chỉ có "Huỷ", không thì không có chân.
 */
export function lifecycleDialog(o) {
  const p = o.p;
  const busy = o.loading ? `<span class="t2lc-state"><span class="t2-spin t2-spin--material"></span><em>${esc(o.loading)}</em></span>` : '';
  const prod = `<div class="t2lc-prod">${thumb(p.img)}<span><b>${esc(p.name)}</b>${p.sku ? `<small>${esc(p.sku)}</small>` : ''}</span>${busy}</div>`;
  const text = o.text && !o.loading ? `<p>${esc(o.text)}</p>` : '';
  let foot = '';
  if (o.loading) foot = o.cancelable ? '<button type="button" class="t2-btn t2-btn--secondary"><span>Huỷ</span></button>' : '';
  else if (o.closeOnly) foot = '<button type="button" class="t2-btn t2-btn--secondary"><span>Đóng</span></button>';
  else if (o.primary) foot = lcButtons(o.primary[0], o.primary[1]);
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2lc${o.loading ? ' is-busy' : ''}" role="dialog" aria-modal="true" aria-label="${esc(o.title)}"${o.loading ? ' aria-busy="true"' : ''}>
    <div class="t2lc-top"><span class="t2lc-ic t2lc-ic--${o.tone || 'danger'}" aria-hidden="true">${icon(o.ic)}</span><div class="t2lc-t"><h2>${esc(o.title)}</h2>${text}</div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    ${prod}${o.extra ? `<div class="t2lc-extra">${o.extra}</div>` : ''}
    ${foot ? `<div class="t2lc-foot">${foot}</div>` : '<i class="t2-gap" style="height:24px"></i>'}
  </section></div>`;
}

// ---------------------------------------------------------------- SP-21 checklist trên web (chốt Impeccable Live 2026-11-30)
// Không rời khu Sản phẩm: hộp thoại 560 trên bảng + ngăn chi tiết. Đầu: "Sẵn sàng vận hành" + "<tên> · Cần bổ sung (n)" + nút Đóng.
// Mỗi mục: hộp icon cảnh báo 32 + câu + nút viền có › (chữ CTA như checklistPage). Không còn mục → câu giữa hộp.
export function checklistDialog(p, blockers) {
  const sub = blockers.length ? `${esc(p.name)} · Cần bổ sung (${blockers.length})` : esc(p.name);
  const rows = blockers.map((c) => `<div class="t2cl-row"><span class="t2cl-ic" aria-hidden="true">${icon('error')}</span><span class="t2cl-msg">${esc(BLOCKER_MSG[c])}</span>${ctaLabel(c) ? `<button type="button" class="t2-btn t2-btn--secondary t2cl-cta"><span>${esc(ctaLabel(c))}</span>${icon('chevronRight')}</button>` : ''}</div>`).join('');
  const body = blockers.length ? `<div class="t2cl-list">${rows}</div>` : '<p class="t2cl-empty">Sản phẩm đã sẵn sàng vận hành.</p>';
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2cl" role="dialog" aria-modal="true" aria-label="Sẵn sàng vận hành">
    <div class="t2cl-head"><div><h2>Sẵn sàng vận hành</h2><p>${sub}</p></div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    ${body}</section></div>`;
}

// ---------------------------------------------------------------- SP-22 lịch sử thay đổi trên web (chốt Impeccable Live 2026-11-30)
// Hộp thoại 880 trên khu Sản phẩm, dạng bảng Thời gian · Thay đổi · Chi tiết · Người làm. Chữ từng mục như historyItem (pcc.js).
const histTitle = (e) => (e.kind === 'band' ? e.title : e.summary);
function histDetail(e) {
  if (e.kind === 'band') return `<dl class="t2hs-kv">${e.rows.map(([l, v]) => `<dt>${esc(l)}</dt><dd>${esc(v)}</dd>`).join('')}</dl><small class="t2hs-meta">Nguyên nhân: ${esc(e.cause)}</small>`;
  const v = valueLine(e);
  const reason = e.reason ? `<small class="t2hs-meta"><i>Lý do: ${esc(e.reason)}</i></small>` : '';
  return v || reason ? `${v ? `<p class="t2hs-val">${esc(v)}</p>` : ''}${reason}` : '<i class="t2hs-none">—</i>';
}
const histRow = (e) => `<div class="t2hs-tr"><time>${esc(historyDate(e.at))}</time><b>${esc(histTitle(e))}</b><div>${histDetail(e)}</div><span class="t2hs-actor">${esc(e.actor)}</span></div>`;

/** kind: loaded | more | loading | error | empty. */
export function historyDialog(kind, name) {
  let body;
  const spin = '<span class="t2-spin t2-spin--material"></span>';
  if (kind === 'loading') body = `<div class="t2hs-state">${spin}</div>`;
  else if (kind === 'error') body = `<div class="t2hs-state is-error">${icon('error')}<p>Đã xảy ra lỗi. Vui lòng thử lại.</p><button type="button" class="t2-btn t2-btn--secondary"><span>Thử lại</span></button></div>`;
  else if (kind === 'empty') body = `<div class="t2hs-state is-empty">${icon('history')}<p>Chưa có lịch sử thay đổi nào</p></div>`;
  else {
    const more = kind === 'more' ? `<div class="t2hs-more">${spin}</div>` : '';
    body = `<div class="t2hs-tr t2hs-tr--head" role="row"><span>Thời gian</span><span>Thay đổi</span><span>Chi tiết</span><span>Người làm</span></div><div class="t2hs-rows"${kind === 'more' ? ' data-scroll-end' : ''}>${HISTORY.map(histRow).join('')}${more}</div>`;
  }
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2hs" role="dialog" aria-modal="true" aria-label="Lịch sử thay đổi">
    <div class="t2cl-head"><div><h2>Lịch sử thay đổi</h2><p>${esc(name)}</p></div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    ${body}</section></div>`;
}

// ---------------------------------------------------------------- màn con dạng biểu mẫu trên web (chốt Impeccable Live 2026-11-30, SP-05 hồ sơ)
// Hộp thoại 560 trên khu Sản phẩm: đầu "<tiêu đề>" + tên sản phẩm + Đóng; thân cuộn (các nhóm ô cách nhau bằng đường kẻ); chân "Huỷ | <lưu>" canh phải.
export function formDialog({ title, name, groups, save = 'Lưu thay đổi', enabled = true, loading = false, noFoot = false, cls = '' }) {
  const saveBtn = loading
    ? `<button type="button" class="t2-btn t2-btn--primary" aria-busy="true" aria-label="${esc(save)}"><span class="t2-spin"></span></button>`
    : `<button type="button" class="t2-btn t2-btn--primary"${enabled ? '' : ' disabled'}><span>${esc(save)}</span></button>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t2-dialog t2fd${cls ? ` ${cls}` : ''}" role="dialog" aria-modal="true" aria-label="${esc(title)}">
    <div class="t2cl-head"><div><h2>${esc(title)}</h2>${name ? `<p>${esc(name)}</p>` : ''}</div><button type="button" class="t2lc-close" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t2fd-body">${groups.join('<hr class="t2fd-hr">')}</div>
    ${noFoot ? '<i class="t2-gap" style="height:16px"></i>' : `<div class="t2fd-foot"><button type="button" class="t2-btn t2-btn--secondary"><span>Huỷ</span></button>${saveBtn}</div>`}
  </section></div>`;
}

// ---------------------------------------------------------------- SP-06 ảnh trên web (chốt Impeccable Live 2026-11-30): thân của formDialog
// Vùng kéo thả (chữ như hộp "Thêm ảnh sản phẩm" web) ở trên, lưới 4 cột ở dưới (ảnh mặc định viền xanh + nhãn; rê chuột hiện ✕),
// đang tải lên → thêm ô vòng tải cuối lưới; đủ 8 ảnh → vùng kéo thả mờ, câu gợi ý đổi sang "Đã đạt tối đa 8 ảnh." chữ vàng đậm.
export function imagesBody(s) {
  const full = s.images.length >= 8;
  const tile = (im) => `<span class="t2im-tile${im.cover ? ' is-cover' : ''}"><img src="${photo(im.hue)}" alt="">${im.cover ? '<b class="t2im-tag">Mặc định</b>' : ''}<button type="button" class="t2im-x" aria-label="Xóa ảnh">${icon('close')}</button></span>`;
  const busy = s.uploading ? '<span class="t2im-tile t2im-busy"><span class="t2-spin t2-spin--material"></span></span>' : '';
  const drop = `<label class="t2im-drop${full ? ' is-disabled' : ''}"><span class="t2im-drop__ic">${icon('cloudUpload')}</span><span class="t2im-drop__t"><b>Kéo thả ảnh vào đây</b><small>Tối đa 8 ảnh cho mỗi sản phẩm.</small></span><button type="button" class="t2-btn t2-btn--secondary"${full ? ' disabled' : ''}><span>Chọn ảnh từ máy</span></button></label>`;
  const hint = full
    ? '<p class="t2im-hint"><b class="t2-warn-b">Đã đạt tối đa 8 ảnh. </b>Xóa bớt ảnh nếu muốn thêm ảnh mới.</p>'
    : '<p class="t2im-hint">Chạm vào ảnh để đặt làm ảnh mặc định. Tối đa 8 ảnh.</p>';
  const grid = s.images.length || s.uploading ? `<div class="t2im-grid">${s.images.map(tile).join('')}${busy}</div>` : '';
  return `${drop}${grid}<div class="t2im-meta">${hint}${s.images.length ? '<button type="button" class="t2im-link">Xem trước ảnh</button>' : ''}</div>`;
}

// ---------------------------------------------------------------- SP-09 đơn vị trên web (chốt Impeccable Live 2026-12-01, thay "giữ để mở" của iPhone)
// ĐVT cơ sở là chip xanh + câu "không đổi được"; quy đổi là danh sách gọn (icon, tên + "Đã tắt", "n x <cơ sở>", nút ⋮);
// ⋮ mở menu "Tắt đơn vị | Bật đơn vị" + "Xoá" (đỏ); thêm / nhập ĐVT cơ sở giữ biểu mẫu như iPhone. Chữ như unitsCards (sub.js).
export function unitsBody(s) {
  const has = !!s.base;
  const line = (label) => `<button type="button" class="t2-addline">${icon('plus')}<span>${esc(label)}</span></button>`;
  const save = (label) => `<div class="t2-inlinesave"><button type="button" class="t2-skipbtn">Huỷ</button><button type="button" class="t2-btn t2-btn--primary"><span>${esc(label)}</span></button></div>`;
  let base;
  if (s.editBase) base = `<p class="t2-small">Tên đơn vị cơ sở</p><i class="t2-gap" style="height:8px"></i>${input({ value: s.baseInput, hint: 'hộp, chai, gói, lọ, kg...' })}<i class="t2-gap" style="height:8px"></i><p class="t2-small">Sẽ lưu ở dạng chữ thường: ${esc(s.baseInput.toLowerCase())}</p><i class="t2-gap" style="height:16px"></i>${save('Lưu')}`;
  else if (!has) base = `<p class="t2-body1">Chưa thiết lập (không bắt buộc).</p><i class="t2-gap" style="height:12px"></i>${line('Thiết lập đơn vị cơ sở')}`;
  else base = `<span class="t2un-chip">${esc(s.base)}</span><p class="t2un-note">Đơn vị cơ sở không đổi được sau khi đã đặt.</p>`;
  let conv;
  if (!has) conv = '<p class="t2-body1">Cần đặt đơn vị cơ sở trước khi thêm đơn vị quy đổi.</p>';
  else {
    const row = (u, i) => {
      const menu = s.openIndex === i ? `<div class="t2un-menu" role="menu"><button type="button" role="menuitem">${u.active ? 'Tắt đơn vị' : 'Bật đơn vị'}</button><button type="button" role="menuitem" class="is-danger">Xoá</button></div>` : '';
      return `<div class="t2un-row${u.active ? '' : ' is-off'}"><span class="t2un-ic" aria-hidden="true">${icon('inventory')}</span><span class="t2un-name"><b>${esc(u.name)}</b>${u.active ? '' : '<i>Đã tắt</i>'}</span><span class="t2un-rate">${u.rate} x ${esc(s.base)}</span><button type="button" class="t2un-more${s.openIndex === i ? ' is-on' : ''}" aria-label="Thao tác ${esc(u.name)}" aria-haspopup="menu" aria-expanded="${s.openIndex === i}">${icon('moreVert')}</button>${menu}</div>`;
    };
    const list = s.units.length ? `<div class="t2un-list">${s.units.map(row).join('')}</div>` : (!s.adding ? '<p class="t2-body1">Chưa có đơn vị quy đổi.</p>' : '');
    const form = s.adding
      ? `<div class="t2-row2 t2-row2--16 t2-row2--start"><span class="t2-colfield"><p class="t2-small">Tên đơn vị</p><i class="t2-gap" style="height:8px"></i>${input({ value: s.convName, hint: 'hộp, thùng...' })}</span><span class="t2-colfield"><p class="t2-small">Tỉ lệ (x ${esc(s.base)})</p><i class="t2-gap" style="height:8px"></i>${input({ value: s.convRate, hint: '10' })}</span></div><i class="t2-gap" style="height:8px"></i><p class="t2-small">Sẽ lưu ở dạng chữ thường: ${s.convName.trim() ? esc(s.convName.trim().toLowerCase()) : '—'}</p><i class="t2-gap" style="height:16px"></i>${save('Thêm')}`
      : line('Thêm đơn vị quy đổi');
    conv = `${list}<i class="t2-gap" style="height:12px"></i>${form}`;
  }
  return `<div class="t2un"><section class="t2un-base"><h3>ĐƠN VỊ CƠ SỞ</h3>${base}</section><section><h3>ĐƠN VỊ QUY ĐỔI (${s.units.length})</h3>${conv}</section></div>`;
}

// ---------------------------------------------------------------- SP-11 giá cơ sở trên web (chốt Impeccable Live 2026-12-01): thân của formDialog
// Hai cột so sánh: "Giá cơ sở hiện tại" chỉ đọc (nền xám) → "Giá cơ sở mới (đ / 1 <ĐVT>)" ô tiền có hậu tố; câu ghi chú dưới.
// Chưa có ĐVT cơ sở: khung viền đứt như iPhone. Chữ như basePricePage (sub.js).
export function basePriceBody(s) {
  if (!s.unit) return '<div class="t2-dashed"><p class="t2-body1">Cần thiết lập <b>đơn vị cơ sở</b> cho sản phẩm trước khi nhập giá cơ sở.</p><i class="t2-gap" style="height:8px"></i><p class="t2-small">Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm.</p></div>';
  const cur = s.current != null ? money(s.current) : '—';
  const box = input({ value: s.value, hint: 'Ví dụ: 45,000', suffix: `<span class="t2-input__suffix">${esc(`đ / ${s.unit}`)}</span>` });
  return `<div class="t2bp"><div><p class="t2bp-lbl">Giá cơ sở hiện tại</p><div class="t2bp-ro">${esc(cur)}</div></div><span class="t2bp-arrow" aria-hidden="true">${icon('arrowRight')}</span><div><p class="t2bp-lbl">Giá cơ sở mới (đ / 1 ${esc(s.unit)})</p>${box}</div></div><p class="t2-small t2bp-note">Giá cơ sở luôn gắn với đơn vị cơ sở của sản phẩm (${esc(s.unit)}).</p>`;
}

// ---------------------------------------------------------------- SP-12 khung giá bán trên web (chốt Impeccable Live 2026-12-01): thân của formDialog (chỉ xem, không chân)
// Bảng Đơn vị · Giá cơ sở · Giá niêm yết (đậm) · Giá sàn · nút "Sửa" (viền) / "Thiết lập" (xanh nhạt); đơn vị tắt: nền xám + "Không hoạt động".
export function priceBandsBody(s) {
  if (s.loading) return '<div class="t2fd-loading"><span class="t2-spin t2-spin--material"></span></div>';
  if (s.error) return `<div class="t2pb-err"><p>${esc(s.error)}</p><i class="t2-gap" style="height:16px"></i><button type="button" class="t2-btn t2-btn--secondary"><span>Thử lại</span></button></div>`; // T2-F4: thêm "Thử lại"
  if (s.noUnit) return '<div class="t2-dashed"><p class="t2-body1">Cần thiết lập <b>đơn vị cơ sở</b> cho sản phẩm trước khi thiết lập khung giá bán.</p><i class="t2-gap" style="height:8px"></i><p class="t2-small">Khung giá bán được tính theo đơn vị cơ sở của sản phẩm.</p></div>';
  const m = (p) => (p != null ? esc(money(p)) : '<i class="t2pb-none">—</i>');
  // T2-F4: khung đã cấu hình chờ giá cơ sở → dòng phụ "Đã cấu hình – chờ Giá cơ sở", nút "Sửa".
  const unit = (r) => `<span class="t2pb-unit"><b>${esc(r.unit)}</b>${r.isBase ? '<small>Đơn vị cơ sở</small>' : ''}${r.pending ? '<small>Đã cấu hình – chờ Giá cơ sở</small>' : ''}${r.active === false ? '<small>Đơn vị ngừng hoạt động</small>' : ''}</span>`;
  const has = (r) => r.list != null || r.pending;
  const act = (r) => `<button type="button" class="t2pb-act${has(r) ? '' : ' is-setup'}">${has(r) ? 'Sửa' : 'Thiết lập'}</button>`;
  const rows = s.rows.map((r) => (r.active === false
    ? `<div class="t2pb-tr is-off">${unit(r)}<span class="t2pb-offcell">${badge('Không hoạt động', { tone: 'neutral', small: true })}</span></div>`
    : `<div class="t2pb-tr">${unit(r)}<span class="is-num">${m(r.base)}</span><span class="is-num"><b>${m(r.list)}</b></span><span class="is-num">${m(r.floor)}</span>${act(r)}</div>`)).join('');
  return `<p class="t2-caps t2pb-caps">ĐƠN VỊ &amp; KHUNG GIÁ BÁN</p><div class="t2pb-table"><div class="t2pb-tr t2pb-tr--head"><span>Đơn vị</span><span class="is-num">Giá cơ sở</span><span class="is-num">Giá niêm yết</span><span class="is-num">Giá sàn</span><span></span></div>${rows}</div>`;
}

// ---------------------------------------------------------------- SP-13 sửa khung giá một đơn vị trên web (chốt Impeccable Live 2026-12-01): thân của formDialog
// Ô "Giá cơ sở / 1 <ĐVT>" | giá; "Cách tính" là nút phân đoạn 3 lựa chọn + mô tả của lựa chọn đang bật; khối chi tiết (editBandParts.detail).
export function editBandBody(parts, type, unit = 'hộp') {
  const seg = parts.choices.map(([k, l]) => `<button type="button" class="t2eb-seg__o${type === k ? ' is-on' : ''}" aria-pressed="${type === k}">${esc(l)}</button>`).join('');
  const desc = parts.choices.find(([k]) => k === type)[2];
  return `<div class="t2eb-base"><span><b>Giá cơ sở</b><small>1 ${esc(unit)}</small></span><strong>${esc(money(parts.base))}</strong></div><span class="t2-label t2eb-lbl">Cách tính</span><div class="t2eb-seg" role="group" aria-label="Cách tính">${seg}</div><p class="t2eb-desc">${esc(desc)}</p><div class="t2eb-box">${parts.detail}</div>`;
}
