// Prototype Theme 2 (TH-02) — 10-8. Không có ?screen= → trang xem (viewer.js); có → vẽ đúng một ca (URL chụp ảnh).
// Vẽ y nguyên Flutter hiện tại để người dùng rà bằng impeccable; riêng SP-01 web (list-web.js) và SP-04 web (pcc-web.js) đã thiết kế lại 2026-11-30. Nguồn Dart ghi ở đầu từng file màn.
// Khung: /products/items và /products/items/:id nằm trong ShellRoute(StoreShell) → thanh bên (web ≥ 1024) / thanh dưới;
// /products/items/new và các màn con /products/items/:id/<x> ngoài khung (shared/shell.js insideShell).
import { DEVICE, DESKTOP, SIDE_WIDTH, renderShell } from '../shared/shell.js';
import { SCREENS } from './cases.js';
import { icon } from '../shared/icons.js';
import { adaptiveSheet } from './ds.js';
import { detailPlaceholder, listPage, listState, stockSheet } from './list.js';
import { webListPage } from './list-web.js';
import { groupDetailWebBody, groupsWebBody, propChips, ruleHistoryDialog, settingsWebPage, storeRuleEditWebBody, storeRuleWebBody, upsertGroupWebBody } from './settings-web.js';
import { basePriceBody, checklistDialog, editBandBody, priceBandsBody, formDialog, historyDialog, imagesBody, lifecycleDialog, unitsBody, pccPane, webPccArea } from './pcc-web.js';
import { createPage, createState, imageAddSheet } from './create.js';
import {
  LC_TEXT, PCC, checklistPage, withProduct, warnList, deactivateSheet, deleteBlockedSheet, deleteSheet, evaluate, historyPage, loadingRow, pccPage, reactivateSheet, BLOCKER_MSG,
} from './pcc.js';
import { toast } from './ds.js';
import {
  UNIT_SHEETS, retryBody, basePricePage, customFieldInputs, editBandParts, unitsSaveEnabled, noteFields, profileFields, basePriceState, customFieldsPage, customFieldsState, editBandPage, editBandState, galleryPage, imageDeleteDialog,
  imagesPage, imagesState, notePage, noteState, overwriteSheet, priceBandsPage, priceBandsState, profilePage, profileState, unitsPage, unitsState,
} from './sub.js';
import {
  confirmDialog, fieldDeactivateSheet, upsertFieldParts, upsertGroupParts, groupDeactivateSheet, groupDetailPage, groupsPage, ruleHistoryPage, ruleSaveSheet, settingsPage, storeRuleEditPage,
  storeRulePage, unsavedSheet, upsertFieldPage, upsertGroupPage,
} from './settings.js';

/** VListDetailLayout: listWidth 360, minSplitWidth 840 (tính trên bề ngang vùng nội dung của khung). */
export const LIST_WIDTH = 360;
/** isWideLayout (core/config/wide_layout.dart): bề ngang cửa sổ ≥ 840 → bố cục web. */
export const WIDE = 840;
export const contentWidth = (width) => (width >= DESKTOP ? width - SIDE_WIDTH : width);
export const isSplit = (width) => contentWidth(width) >= 840;

/** Trạng thái ban đầu của một ca. */
export function caseView(screen, state, device) {
  const scr = SCREENS.find((s) => s.id === screen) || SCREENS[0];
  const st = scr.states.some(([id]) => id === state) ? state : scr.states[0][0];
  const d = DEVICE[device] ? device : 'iphone';
  return { screen: scr.id, state: st, device: d, width: DEVICE[d].w, height: DEVICE[d].h, location: scr.route };
}

/**
 * Khu Sản phẩm (ProductAreaShell → VListDetailLayout). Sheet mở từ danh sách:
 *   web (≥ 1024) → showVAdaptiveSheet → hộp thoại ở root navigator → phủ cả cửa sổ, kể cả thanh bên → overlay của khung;
 *   hẹp → bottom sheet trong navigator lồng của ShellRoute → chỉ phủ vùng tab, thanh dưới vẫn hiện.
 * PCC (/products/items/:id) là route con: web → cột phải; hẹp → thay danh sách (đợt 2).
 */
function productArea(v, lv, { sheet = '', detail = null, webDetail = null, toastHtml = '' } = {}) {
  // T2-F1 (chốt 2026-12-07): bố cục web từ 840 như Flutter isWideLayout; 840–1023 không thanh bên, bỏ hẳn 2 cột cũ.
  const wide = v.width >= WIDE;
  const local = !wide && sheet ? sheet : '';
  let content;
  // Web chưa chọn sản phẩm: trang bảng đủ bề ngang (list-web.js).
  if (wide && !detail) content = `${webListPage(lv)}${toastHtml}`;
  // Web đã chọn sản phẩm: bảng thu hẹp | ngăn chi tiết 560 (pcc-web.js, chốt 2026-11-30); toast trong ngăn.
  // Vùng nội dung < 920: ngăn đè lên bên phải bảng, có bóng + nền mờ (chốt 2026-12-07, CSS .t2d container query).
  else if (wide && webDetail) content = webPccArea(lv, webDetail(toastHtml));
  else if (isSplit(v.width)) {
    const detailWidth = contentWidth(v.width) - LIST_WIDTH - 1;
    const right = `${detail ? detail(detailWidth, true) : detailPlaceholder()}${toastHtml}`;
    content = `<div class="t2-split"><div class="t2-split__list" style="width:${LIST_WIDTH}px">${listPage({ ...lv, width: v.width }, LIST_WIDTH)}</div><i class="t2-vdivider"></i><div class="t2-split__detail">${right}</div></div>`;
  } else content = `${detail ? detail(v.width, false) : listPage({ ...lv, width: v.width }, v.width)}${toastHtml}`;
  return { page: `<div class="t2-area">${content}${local}</div>`, overlay: wide && sheet ? sheet : '' };
}

/** Ca PCC → (sản phẩm, tuỳ chọn, sheet, toast). Toast VToast: iPhone trên thanh dưới (đáy vùng tab), web trong cột phải. */
const PCC_STATES = {
  ready: ['sp1'], 'ready-no-image': ['sp8'], incomplete: ['sp3'], 'no-unit': ['sp5'], inactive: ['sp6'],
  loading: ['sp1', { loading: true }], 'loading-deeplink': ['sp1', { loading: true, noTitle: true }],
  error: ['sp1', { error: 'Sản phẩm không tồn tại hoặc đã bị xoá.' }],
  'danger-open': ['sp1', { dangerOpen: true, scrollEnd: true }], 'danger-open-inactive': ['sp6', { dangerOpen: true, scrollEnd: true }],
  'toast-status': ['sp6', {}, ['success', 'Đã cập nhật trạng thái kinh doanh của sản phẩm.']],
  'toast-created': ['sp1', {}, ['success', 'Sản phẩm đã được khởi tạo!']],
};
const STOCK_WARN = ['Sản phẩm vẫn còn tồn kho hiện hành.'];
const PCC_SHEETS = {
  deactivate: ['sp1', 'Ngừng kinh doanh sản phẩm này?', () => deactivateSheet()],
  'deactivate-warning': ['sp1', 'Ngừng kinh doanh sản phẩm này?', () => deactivateSheet(STOCK_WARN)],
  reactivate: ['sp6', 'Kinh doanh lại sản phẩm này?', () => reactivateSheet()],
  'delete-checking': ['sp1', 'Xoá sản phẩm này?', () => loadingRow('Đang kiểm tra điều kiện...')],
  delete: ['sp3', 'Xoá sản phẩm này?', () => deleteSheet()],
  'delete-warning': ['sp1', 'Xoá sản phẩm này?', () => deleteSheet(STOCK_WARN)],
  'delete-blocked': ['sp1', 'Xoá sản phẩm này?', () => deleteBlockedSheet(PCC.sp1.name, ['Sản phẩm đang có trong đơn hàng chưa hoàn tất.'])],
  deleting: ['sp1', 'Xoá sản phẩm này?', () => loadingRow('Đang xóa...')],
};

/** Hộp thoại vòng đời trên web (pcc-web.js lifecycleDialog): [icon, tone, câu, phần thêm, nút chính | null, chỉ "Đóng", đang tải]. */
const issueList = (items) => items.map((m) => `<span class="t2-issue">${icon('error')}<span>${m}</span></span>`).join('');
const WEB_LC = {
  deactivate: (p) => ({ ic: 'ban', text: LC_TEXT.deactivate, primary: ['Ngừng kinh doanh', true] }),
  'deactivate-warning': (p) => ({ ic: 'ban', text: LC_TEXT.deactivate, extra: warnList('Cần xác nhận', STOCK_WARN), primary: ['Ngừng kinh doanh', true] }),
  reactivate: (p) => ({ ic: 'play', text: LC_TEXT.reactivate, primary: ['Kinh doanh lại', true] }),
  'delete-checking': (p) => ({ ic: 'trash', loading: 'Đang kiểm tra điều kiện...', cancelable: true }),
  delete: (p) => ({ ic: 'trash', text: LC_TEXT.delete, primary: ['Xoá sản phẩm', true] }),
  'delete-warning': (p) => ({ ic: 'trash', text: LC_TEXT.delete, extra: warnList('Lưu ý', STOCK_WARN), primary: ['Xoá sản phẩm', true] }),
  'delete-blocked': (p) => ({ ic: 'trash', text: LC_TEXT.blocked(p.name), extra: issueList(['Sản phẩm đang có trong đơn hàng chưa hoàn tất.']), closeOnly: true }),
  deleting: (p) => ({ ic: 'trash', loading: 'Đang xóa...' }),
};

function pccArea(v, sheet) {
  const lv = listState('loaded');
  if (v.screen === 'pcc-sheet' && v.state === 'toast-deleted') {
    return productArea(v, lv, { toastHtml: toast('success', 'Xóa sản phẩm', 'Sản phẩm đã được xóa thành công.') });
  }
  let id; let opts = {}; let t = null; let sh = '';
  if (v.screen === 'pcc') [id, opts = {}, t = null] = PCC_STATES[v.state];
  else {
    const [sid, title, make] = PCC_SHEETS[v.state];
    id = sid;
    // Web ≥ 1024: hộp thoại vòng đời mới (có thẻ sản phẩm); hẹp: sheet như Flutter.
    // T2-F2 (2026-12-07): web từ 840 (isWideLayout) như khu Sản phẩm — trước đây 1024.
    sh = v.width >= WIDE ? lifecycleDialog({ title, p: PCC[sid], ...WEB_LC[v.state](PCC[sid]) }) : sheet(withProduct(make(PCC[sid]), PCC[sid]), { title });
  }
  const o = { p: PCC[id], ...opts };
  return productArea(v, { ...lv, selectedId: id }, {
    sheet: sh,
    toastHtml: t ? toast(t[0], 'Thành công', t[1]) : '',
    detail: (w, split) => pccPage(o, v, w, split),
    webDetail: (t) => pccPane(o, t),
  });
}

export function renderView(v) {
  let page = '';
  let overlay = '';
  const sheet = (body, opts) => adaptiveSheet(v.width, body, opts);
  if (v.screen === 'list' && v.state === 'stock-sheet') {
    // T2-F1: sheet "Lọc theo tồn kho" (iPhone); web vẽ như ca có dữ liệu.
    const lv = { ...listState('end'), scrollEnd: false };
    ({ page, overlay } = productArea(v, lv, { sheet: v.width >= WIDE ? '' : sheet(stockSheet(lv), { title: 'Lọc theo tồn kho' }) }));
  } else if (v.screen === 'list') {
    ({ page, overlay } = productArea(v, listState(v.state)));
  } else if (v.screen === 'pcc' || v.screen === 'pcc-sheet') {
    ({ page, overlay } = pccArea(v, sheet));
  } else if (v.screen === 'checklist' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): checklist là hộp thoại trên khu Sản phẩm (bảng + ngăn chi tiết của sản phẩm đó), không rời trang.
    const p = v.state === 'empty' ? PCC.sp1 : v.state === 'no-unit-toast' ? PCC.sp5 : { ...PCC.sp3, images: 0 };
    const b = v.state === 'empty' ? [] : evaluate(p).blockers;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = v.state === 'no-unit-toast' ? toast('warning', 'Yêu cầu', 'Vui lòng thiết lập đơn vị cơ sở trước.', { bottom: 24, left: v.width - 460, width: 460 }) : '';
    overlay = `${checklistDialog(p, b)}${t}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'checklist') {
    const b = v.state === 'empty' ? [] : evaluate(v.state === 'no-unit-toast' ? PCC.sp5 : { ...PCC.sp3, images: 0 }).blockers;
    page = checklistPage(b, v, v.state === 'no-unit-toast' ? 'Vui lòng thiết lập đơn vị cơ sở trước.' : '');
  } else if (v.screen === 'history' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): lịch sử là hộp thoại bảng 880 trên khu Sản phẩm (bảng + ngăn chi tiết sp1 ở sau).
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay: historyDialog(v.state, p.name) }, page);
  } else if (v.screen === 'history') {
    page = historyPage(v.state, v);
  } else if (v.screen === 'profile' && v.width >= WIDE) {
    // T2-F3 (2026-12-07): hộp thoại từ 840 (isWideLayout) như khu Sản phẩm — trước đây 1024.
    // Web (chốt Live 2026-11-30): hồ sơ là hộp thoại 560 trên khu Sản phẩm; toast ở góc phải dưới, trên hộp thoại.
    const s = profileState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    overlay = `${formDialog({ title: 'Hồ sơ sản phẩm', name: p.name, groups: profileFields(s), enabled: !!s.dirty, loading: s.saving })}${t}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'profile') page = profilePage(profileState(v.state), v);
  else if (v.screen === 'images' && v.width >= WIDE && v.state !== 'gallery') {
    // Web (chốt Live 2026-11-30): hộp thoại 560 trên khu Sản phẩm, vùng kéo thả + lưới ảnh; hộp xoá ảnh chồng lên trên.
    const s = imagesState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    overlay = `${formDialog({ title: 'Ảnh sản phẩm', name: p.name, groups: [imagesBody(s)], enabled: !!s.dirty })}${v.state === 'delete-dialog' ? imageDeleteDialog() : ''}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'images') {
    if (v.state === 'gallery') page = galleryPage(v);
    else page = imagesPage(imagesState(v.state), v);
    if (v.state === 'delete-dialog') overlay = imageDeleteDialog();
  } else if (v.screen === 'note' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): ghi chú là hộp thoại 560 trên khu Sản phẩm (formDialog).
    const s = noteState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    overlay = formDialog({ title: 'Ghi chú', name: p.name, groups: [noteFields(s)], enabled: !!s.dirty });
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'note') page = notePage(noteState(v.state), v);
  else if (v.screen === 'custom-fields' && v.width >= WIDE) {
    // Web (chốt Live 2026-11-30): hộp thoại 560 trên khu Sản phẩm, trường xếp dọc; đang tải → tiêu đề "Trường thông tin" + vòng; mọi trường tắt → không chân.
    const s = customFieldsState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    const groups = s.loading ? ['<div class="t2fd-loading"><span class="t2-spin t2-spin--material"></span></div>'] : [`<div class="t2fd-cf">${customFieldInputs(s).join('')}</div>`];
    // T2-F3 (2026-12-07): đã sửa mà đóng / Huỷ / ← → hỏi "Thoát mà không lưu?" (CHECKLIST SP-08 "hỏi khi rời").
    const leave = v.state === 'leave' ? sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' }) : '';
    overlay = `${formDialog({ title: s.loading ? 'Trường thông tin' : s.group, name: p.name, groups, enabled: !!s.dirty, noFoot: s.loading || s.inactive })}${t}${leave}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'custom-fields') {
    page = customFieldsPage(customFieldsState(v.state), v);
    if (v.state === 'leave') overlay = sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' });
  }
  else if ((v.screen === 'units' || v.screen === 'units-sheet') && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên khu Sản phẩm, danh sách gọn có menu ⋮ (pcc-web.js unitsBody); sheet xác nhận chồng lên trên.
    const s = unitsState(v.screen === 'units' ? v.state : 'default');
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    if (s.error) { // T2-F4: lỗi tải đơn vị → câu + "Thử lại", không chân
      overlay = formDialog({ title: 'Đơn vị đo lường', name: p.name, groups: [retryBody(s.error)], noFoot: true, cls: 't2fd--600' });
      return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
    }
    const en = unitsSaveEnabled({ persisted: s.persisted, editingBase: s.editBase, input: s.baseInput || '', base: s.base || '', adding: s.adding, convName: s.convName || '' });
    const conf = v.screen === 'units-sheet' ? sheet(UNIT_SHEETS[v.state][1](), { title: UNIT_SHEETS[v.state][0] }) : '';
    overlay = `${formDialog({ title: 'Đơn vị đo lường', name: p.name, groups: [unitsBody(s)], enabled: !!en, cls: 't2fd--600 t2fd--units' })}${t}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'units') page = unitsPage(unitsState(v.state), v);
  else if (v.screen === 'units-sheet') {
    page = unitsPage(unitsState('default'), v);
    const [title, make] = UNIT_SHEETS[v.state];
    overlay = sheet(make(), { title });
  } else if (v.screen === 'base-price' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên khu Sản phẩm, so sánh "hiện tại → mới" (pcc-web.js basePriceBody).
    const s = basePriceState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const t = s.toast ? toast(s.toast[0], '', s.toast[1], { bottom: 24, left: v.width - 460, width: 460 }) : '';
    overlay = `${formDialog({ title: 'Giá cơ sở', name: p.name, groups: [basePriceBody(s)], enabled: !!(s.unit && s.dirty), loading: !!s.saving, cls: 't2fd--600' })}${t}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'base-price') page = basePricePage(basePriceState(v.state), v);
  else if (v.screen === 'price-bands' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại bảng 760 trên khu Sản phẩm, chỉ xem (pcc-web.js priceBandsBody); đóng bằng ✕.
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    overlay = formDialog({ title: 'Khung giá bán', name: p.name, groups: [priceBandsBody(priceBandsState(v.state))], noFoot: true, cls: 't2fd--760' });
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'price-bands') page = priceBandsPage(priceBandsState(v.state), v);
  else if (v.screen === 'edit-band' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 680 trên khu Sản phẩm, "Cách tính" là nút phân đoạn; hộp "Ghi đè" chồng lên trên.
    const s = editBandState(v.state);
    const p = PCC.sp1;
    ({ page } = productArea(v, { ...listState('loaded'), selectedId: p.id }, { webDetail: (t) => pccPane({ p }, t), detail: () => '' }));
    const ow = v.state === 'overwrite' ? sheet(overwriteSheet(), { label: 'Ghi đè khung giá' }) : '';
    overlay = `${formDialog({ title: 'Khung giá bán', name: `${p.name} · ${p.unit}`, groups: [editBandBody(editBandParts(s), s.type, p.unit)], enabled: !!s.dirty && !s.saveOff, cls: 't2fd--680' })}${ow}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: `/products/items/${p.id}`, orgName: 'Mosaic Retail Demo', overlay }, page);
  } else if (v.screen === 'edit-band') {
    page = editBandPage(editBandState(v.state), v);
    if (v.state === 'overwrite') overlay = sheet(overwriteSheet(), { label: 'Ghi đè khung giá' });
  } else if (['settings', 'store-rule', 'cf-groups', 'cf-group'].includes(v.screen) && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): trang thiết lập hai cột trong khung (thanh bên); cột phải mở nội dung mục, không nút ‹.
    const right = v.screen === 'cf-groups' ? groupsWebBody(v.state) : v.screen === 'cf-group' ? groupDetailWebBody(v.state) : storeRuleWebBody(v.screen === 'store-rule' ? v.state : 'default');
    const t = v.screen === 'store-rule' && v.state === 'error' ? toast('danger', 'Lỗi', 'Đã xảy ra lỗi. Vui lòng thử lại.', { bottom: 24, left: v.width - 460, width: 460 }) : '';
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay: t }, `<div class="t2-area">${settingsWebPage(v.screen.startsWith('cf-') ? 1 : 0, right, v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'settings') page = settingsPage(v);
  else if (v.screen === 'cf-groups') page = groupsPage(v.state, v);
  else if (v.screen === 'cf-group') page = groupDetailPage(v.state, v);
  else if (v.screen === 'upsert-group' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên trang thiết lập (danh sách nhóm khi tạo, chi tiết nhóm khi sửa); sheet xác nhận chồng lên trên.
    const kind = v.state === 'create' ? 'create' : v.state === 'leave' ? 'create-dirty' : 'edit';
    const P = upsertGroupParts(kind);
    const back = kind === 'edit' ? groupDetailWebBody('loaded') : groupsWebBody('loaded');
    const conf = v.state === 'deactivate' ? sheet(groupDeactivateSheet(), { label: 'Tạm tắt nhóm này?' }) : v.state === 'leave' ? sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' }) : '';
    overlay = `${formDialog({ title: P.edit ? 'Sửa nhóm thông tin' : 'Tạo nhóm thông tin', name: '', groups: [upsertGroupWebBody(P)], enabled: kind === 'create-dirty', cls: 't2fd--600' })}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay }, `<div class="t2-area">${settingsWebPage(1, back, v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'upsert-group') {
    page = upsertGroupPage(v.state === 'create' ? 'create' : v.state === 'leave' ? 'create-dirty' : 'edit', v);
    if (v.state === 'deactivate') overlay = sheet(groupDeactivateSheet(), { label: 'Tạm tắt nhóm này?' });
    if (v.state === 'leave') overlay = sheet(unsavedSheet(), { title: 'Thoát mà không lưu?' });
  } else if (v.screen === 'upsert-field' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 xếp dọc trên chi tiết nhóm (dòng phụ = tên nhóm); hộp xác nhận chồng lên trên.
    const kind = v.state === 'required-confirm' ? 'select' : v.state === 'deactivate' ? 'edit' : v.state;
    const P = upsertFieldParts(kind);
    const conf = v.state === 'required-confirm' ? confirmDialog() : v.state === 'deactivate' ? sheet(fieldDeactivateSheet(), { label: 'Tạm tắt trường này?' }) : '';
    const body = `<div class="t2uf">${P.info}${P.opts}<div class="t2uf-sec">${propChips(P.propItems)}</div>${P.status ? `<div class="t2uf-sec">${P.status}</div>` : ''}</div>`;
    overlay = `${formDialog({ title: P.edit ? 'Cấu hình trường' : 'Tạo trường thông tin', name: 'Thông tin dược', groups: [body], enabled: kind === 'select', cls: 't2fd--600' })}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay }, `<div class="t2-area">${settingsWebPage(1, groupDetailWebBody('loaded'), v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'upsert-field') {
    page = upsertFieldPage(v.state === 'required-confirm' ? 'select' : v.state === 'deactivate' ? 'edit' : v.state, v);
    if (v.state === 'required-confirm') overlay = confirmDialog();
    if (v.state === 'deactivate') overlay = sheet(fieldDeactivateSheet(), { label: 'Tạm tắt trường này?' });
  } else if (v.screen === 'store-rule') {
    page = storeRulePage(v.state, v);
    if (v.state === 'error') page = `<div class="t2-area">${page}${toast('danger', 'Lỗi', 'Đã xảy ra lỗi. Vui lòng thử lại.', { bottom: 14 + (v.device === 'iphone' ? 34 : 0) })}</div>`;
  } else if (v.screen === 'store-rule-edit' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại 600 trên SP-18 (cột phải trang thiết lập); hộp "Áp dụng quy tắc…" chồng lên trên.
    const kind = v.state === 'confirm' ? 'dirty' : v.state;
    const conf = v.state === 'confirm' ? sheet(ruleSaveSheet(), { label: 'Áp dụng quy tắc' }) : '';
    overlay = `${formDialog({ title: 'Chỉnh sửa khung giá', name: '', groups: [storeRuleEditWebBody(kind)], enabled: kind !== 'error' && kind !== 'default', cls: 't2fd--600' })}${conf}`;
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay }, `<div class="t2-area">${settingsWebPage(0, storeRuleWebBody('default'), v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'store-rule-edit') {
    page = storeRuleEditPage(v.state === 'confirm' ? 'dirty' : v.state, v);
    if (v.state === 'confirm') overlay = sheet(ruleSaveSheet(), { label: 'Áp dụng quy tắc' });
  } else if (v.screen === 'store-rule-history' && v.width >= WIDE) {
    // Web (chốt Live 2026-12-01): hộp thoại bảng 760 trên SP-18 (cột phải trang thiết lập).
    return renderShell({ device: v.device, width: v.width, height: v.height, location: '/more/product-settings', inShell: true, tabBar: false, orgName: 'Mosaic Retail Demo', overlay: ruleHistoryDialog(v.state) }, `<div class="t2-area">${settingsWebPage(0, storeRuleWebBody('default'), v.width < DESKTOP)}</div>`);
  } else if (v.screen === 'store-rule-history') page = ruleHistoryPage(v.state, v);
  else if (v.screen === 'create') {
    page = createPage(createState(v.state), v);
  } else if (v.screen === 'image-add') {
    page = createPage(createState('images'), v);
    // iPhone (chốt Live 2026-12-03): action sheet gốc của iOS (imageAddSheet trả cả lớp phủ); web giữ hộp thoại kéo thả.
    overlay = v.width >= WIDE ? sheet(imageAddSheet(true), { title: 'Thêm ảnh sản phẩm' }) : imageAddSheet(false); // T2-F5: từ 840 như màn tạo
  }
  return renderShell({ device: v.device, width: v.width, height: v.height, location: v.location, orgName: 'Mosaic Retail Demo', overlay }, page);
}

export function render(screen, state, device) {
  return renderView(caseView(screen, state, device));
}

// ---------------------------------------------------------------- chạy trong trình duyệt
if (typeof document !== 'undefined') {
  const q = new URLSearchParams(location.search);
  if (!q.get('screen')) {
    import('./viewer.js').then((m) => m.mountViewer(document.getElementById('root')));
  } else {
    const v = caseView(q.get('screen'), q.get('state'), q.get('device') === 'web' ? 'web' : 'iphone');
    // &w=900: xem ca ở bề ngang cửa sổ khác (chỉ để rà, không phải ca chốt).
    if (Number(q.get('w')) > 0) v.width = Number(q.get('w'));
    const root = document.getElementById('root');
    root.innerHTML = `<div class="sh-stage" data-device="${v.device}">${renderView(v)}</div>`;
    // Ca "cuối danh sách" / "ghi chú": cuộn tới cuối như người dùng đã kéo xuống.
    root.querySelectorAll('[data-scroll-end], [data-scroll-to="end"]').forEach((el) => { el.scrollTop = el.scrollHeight; });
    // Màn tạo: bước đang mở (trừ bước 1) cuộn lên đầu vùng cuộn như người dùng vừa chạm tiêu đề bước.
    const step = root.querySelector('.t2-scrollhere');
    if (step) { const sc = step.closest('.t2-create__scroll, .t2cw-main'); sc.scrollTop = step.offsetTop - sc.offsetTop - 16; }
  }
}
