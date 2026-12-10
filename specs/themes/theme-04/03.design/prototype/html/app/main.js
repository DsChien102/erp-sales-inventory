// Prototype Theme 4 (TH-04) — 10-8. Không có ?screen= → trang xem (viewer.js); có → vẽ đúng một ca (URL chụp ảnh).
// Vẽ y nguyên Flutter hiện tại (không thiết kế lại) để người dùng rà bằng impeccable. Nguồn Dart ghi ở đầu từng file màn.
// Khung: mọi route /pricing/* là GoRoute cấp gốc, nằm NGOÀI ShellRoute(StoreShell) → không thanh bên (web) / thanh dưới (iPhone);
// shared/shell.js insideShell('/pricing…') = false. Sheet là showVBottomSheet (root navigator) → phủ cả màn ở cả hai khổ.
import { DESKTOP, DEVICE, renderShell } from '../shared/shell.js';
import { SCREENS } from './cases.js';
import { bottomSheet } from './ds.js';
import { filterSheet, filterSheetMatches, filterSheetState, listPage, listState, sortMenu } from './list.js';
import { webFilterPanel, webListPage, webSortMenu } from './list-web.js';
import { webDetailPage, webDetailToast, webDisableDialog, webReenableDialog, webReenableError, webReenableLoading } from './detail-web.js';
import { webHistoryFilterPanel, webHistoryPage } from './history-web.js';
import { webCustomerPick, webProductPick, webUnitPick } from './pick-web.js';
import { webEffectiveToDialog, webLeaveDialog, webOverwriteDialog, webSaveConfirmDialog, webFormNoPermission, webFormPage, webFormStateChanged, webSaveErrorToast } from './form-web.js';
import {
  customerPickBackground, customerPickSheet, effectiveToSheet, formNoPermission, formPage, formPage as formPageFlutter, formState, formStateChanged, leaveSheet, overwriteSheet,
  productUnitPickBackground, productUnitPickSheet, saveConfirmSheet, saveErrorToast,
} from './form.js';
import { actionSheet, detailPage, detailState, detailToast, disableSheet, reenableError, reenableLoading, reenableSheet } from './detail.js';
import { activitySheet, historyFilterSheet, historyPage } from './history.js';
import { ACTIVITIES } from './data.js';

/** Trạng thái ban đầu của một ca. */
export function caseView(screen, state, device) {
  const scr = SCREENS.find((s) => s.id === screen) || SCREENS[0];
  const st = scr.states.some(([id]) => id === state) ? state : scr.states[0][0];
  const d = DEVICE[device] ? device : 'iphone';
  return { screen: scr.id, state: st, device: d, width: DEVICE[d].w, height: DEVICE[d].h, location: scr.route };
}

/** "Lưu thay đổi?": web hộp 2 thẻ (form-web.js, chốt 2026-12-01); iPhone sheet đáy. */
const saveConfirmFor = (v, d) => (v.width >= DESKTOP ? webSaveConfirmDialog(d) : bottomSheet(saveConfirmSheet(d), { label: 'Xác nhận lưu thay đổi giá riêng' }));

function formSheetCase(v) {
  // Web ≥ 1024: trang nền là hộp thoại form (form-web.js); sheet giữ như Flutter.
  const formPage = v.width >= DESKTOP ? (f) => webFormPage(f) : (f, vv) => formPageFlutter(f, vv);
  switch (v.state) {
    case 'effective-to': return { page: formPage(formState('filled'), v), overlay: v.width >= DESKTOP ? webEffectiveToDialog() : bottomSheet(effectiveToSheet()) };
    case 'overwrite': return { page: formPage(formState('filled'), v), overlay: v.width >= DESKTOP ? webOverwriteDialog() : bottomSheet(overwriteSheet(), { label: 'Xác nhận tự động ghi đè giá riêng' }) };
    case 'leave': return { page: formPage(formState('filled'), v), overlay: v.width >= DESKTOP ? webLeaveDialog() : bottomSheet(leaveSheet(), { title: 'Rời khỏi màn hình?' }) };
    case 'save-confirm': return { page: formPage({ ...formState('edit'), price: 99000, dirty: true }, v), overlay: saveConfirmFor(v, { oldPrice: '105.000đ', newPrice: '99.000đ', oldTo: 'Không giới hạn', newTo: 'Không giới hạn' }) };
    case 'save-confirm-dates': return { page: formPage(formState('edit-dates'), v), overlay: saveConfirmFor(v, { oldPrice: '105.000đ', newPrice: '99.000đ', oldTo: 'Không giới hạn', newTo: '31/12/2026', reason: 'Điều chỉnh theo phụ lục HĐ' }) };
    default: return { page: '', overlay: '' };
  }
}

/** PR-01: web ≥ 1024 vẽ bảng đã chốt (list-web.js, 2026-12-01); iPhone / cửa sổ hẹp giữ list.js. */
const listFor = (state, v) => (v.width >= DESKTOP ? webListPage(listState(state)) : listPage(listState(state), v));

export function renderView(v) {
  const web = v.width >= DESKTOP;
  let page = '';
  let overlay = '';
  switch (v.screen) {
    case 'list': page = listFor(v.state, v); break;
    case 'filter':
      page = listFor('loaded', v);
      // Web ≥ 1024: bảng nổi dưới nút "Bộ lọc" (list-web.js, chốt 2026-12-01); iPhone giữ sheet đáy.
      // iPhone: sheet thanh phân đoạn tự vẽ đầu sheet (list.js filterSheet, chốt 2026-12-04).
      overlay = v.width >= DESKTOP ? webFilterPanel(filterSheetState(v.state)) : filterSheet(filterSheetState(v.state), { matches: filterSheetMatches(v.state) });
      break;
    case 'sort': page = listFor('loaded', v); overlay = v.width >= DESKTOP ? webSortMenu() : sortMenu(); break; // iPhone: menu thả xuống dưới nút sắp xếp (list.js sortMenu, chốt 2026-12-04) // web: menu dưới nút (list-web.js, chốt 2026-12-01)
    // Web ≥ 1024: Tạo / sửa là hộp thoại trên bảng (form-web.js, chốt 2026-12-01); iPhone giữ form.js.
    case 'form':
      if (web) page = v.state === 'no-permission' ? webFormNoPermission(false) : webFormPage(formState(v.state), { toastHtml: v.state === 'save-error' ? webSaveErrorToast() : '' });
      else if (v.state === 'no-permission') page = formNoPermission(v, false);
      else page = formPage(formState(v.state), v, { toastHtml: v.state === 'save-error' ? saveErrorToast(v) : '' });
      break;
    case 'form-edit':
      if (web) page = v.state === 'no-permission' ? webFormNoPermission(true) : v.state === 'state-changed' ? webFormStateChanged() : webFormPage(formState(v.state));
      else if (v.state === 'no-permission') page = formNoPermission(v, true);
      else if (v.state === 'state-changed') page = formStateChanged(v);
      else page = formPage(formState(v.state), v);
      break;
    case 'form-sheet': ({ page, overlay } = formSheetCase(v)); break;
    case 'pick-customer': // iPhone: sheet đè lên form (form.js customerPickSheet, chốt 2026-12-04)
      if (web) page = webCustomerPick(v.state);
      else { page = formPage(customerPickBackground(v.state), v); overlay = customerPickSheet(v.state); }
      break; // web: hộp chọn trên form (pick-web.js, chốt 2026-12-01)
    // iPhone: PR-06 và PR-07 gộp thành một sheet "Chọn sản phẩm & đơn vị" đè lên form (form.js productUnitPickSheet, chốt 2026-12-04).
    case 'pick-product':
      if (web) page = webProductPick(v.state);
      else { page = formPage(productUnitPickBackground(v.state), v); overlay = productUnitPickSheet(v.state); }
      break;
    case 'pick-unit':
      if (web) page = webUnitPick(v.state);
      else { page = formPage(productUnitPickBackground(v.state), v); overlay = productUnitPickSheet(v.state); }
      break; // web: hộp chọn trên form (pick-web.js, chốt 2026-12-01)
    case 'detail': {
      const t = { 'toast-created': ['success', 'Đã tạo giá riêng thành công'], 'toast-disabled': ['success', 'Giá riêng sẽ không áp dụng cho đơn hàng mới.'], 'toast-reenable-error': ['danger', 'Vui lòng thử lại sau.'] }[v.state];
      const st = v.state === 'toast-created' ? 'applying' : v.state === 'toast-reenable-error' ? 'disabled' : v.state;
      // Web ≥ 1024: hộp chi tiết trên bảng (detail-web.js, chốt 2026-12-01); iPhone giữ detail.js.
      page = web ? webDetailPage(st, { toastHtml: t ? webDetailToast(t[0], t[1]) : '' }) : detailPage(st, v, { toastHtml: t ? detailToast(v, t[0], t[1], { bar: st === 'disabled' }) : '' });
      break;
    }
    case 'detail-sheet': {
      const off = detailState('disabled');
      const on = detailState('applying');
      const sheets = {
        actions: () => [on, bottomSheet(actionSheet(on.actions), { title: 'Thao tác' })],
        'actions-disabled': () => [off, bottomSheet(actionSheet(off.actions), { title: 'Thao tác' })],
        disable: () => [on, web ? webDisableDialog(on) : bottomSheet(disableSheet(on), { title: 'Tắt giá riêng' })],
        'disable-submitting': () => [on, web ? webDisableDialog(on, { submitting: true, reason: 'Khách tạm ngưng nhập hàng' }) : bottomSheet(disableSheet(on, { submitting: true, reason: 'Khách tạm ngưng nhập hàng' }), { title: 'Tắt giá riêng' })],
        'reenable-loading': () => [off, web ? webReenableLoading() : bottomSheet(reenableLoading(), { title: 'Bật lại giá riêng' })],
        reenable: () => [off, web ? webReenableDialog(off) : bottomSheet(reenableSheet(off), { title: 'Bật lại giá riêng' })],
        'reenable-below': () => [off, web ? webReenableDialog(off, { mode: 'below' }) : bottomSheet(reenableSheet(off, { mode: 'below' }), { title: 'Bật lại giá riêng' })],
        'reenable-below-ack': () => [off, web ? webReenableDialog(off, { mode: 'below', ack: true }) : bottomSheet(reenableSheet(off, { mode: 'below', ack: true }), { title: 'Bật lại giá riêng' })],
        // Bị chặn vì đã hết hiệu lực (01/03 – 30/09/2026): sheet có lối "Sửa giá riêng" (rà luồng 2026-12-06).
        'reenable-blocked': () => { const ex = detailState('disabled-expired'); return [off, web ? webReenableDialog(ex, { mode: 'blocked' }) : bottomSheet(reenableSheet(ex, { mode: 'blocked' }), { title: 'Bật lại giá riêng' })]; },
        'reenable-error': () => [off, web ? webReenableError() : bottomSheet(reenableError(), { title: 'Bật lại giá riêng' })],
      };
      const [rule, sheet0] = sheets[v.state]();
      // Web ≥ 1024: không có sheet "Thao tác" — thao tác đã hiện sẵn ở chân hộp chi tiết (detail-web.js, chốt 2026-12-01).
      // iPhone (chốt 2026-12-04): cũng không còn sheet "Thao tác" — "Sửa" ở thanh trên, "Tắt" trong "Nâng cao" (ca actions: mở sẵn), "Bật lại" ở chân.
      const isActions = v.state === 'actions' || v.state === 'actions-disabled';
      const sheet = isActions ? '' : sheet0;
      const bg = v.state === 'reenable-blocked' ? 'disabled-expired' : rule === off ? 'disabled' : 'applying';
      page = web ? webDetailPage(bg) : detailPage(bg, v, { advOpen: v.state === 'actions' });
      overlay = sheet;
      break;
    }
    case 'history': page = web ? webHistoryPage(v.state) : historyPage(v.state, v); break; // web: hộp lịch sử trên bảng (history-web.js, chốt 2026-12-01)
    case 'history-sheet':
      page = web ? webHistoryPage('loaded') : historyPage('loaded', v);
      // Web ≥ 1024: bảng nổi dưới nút Bộ lọc, không có nhóm "Người thực hiện" (history-web.js, chốt 2026-12-01).
      if (v.state === 'filter') overlay = web ? webHistoryFilterPanel() : bottomSheet(historyFilterSheet(), { label: 'Bộ lọc lịch sử giá riêng' });
      else if (v.state === 'filter-selected') overlay = web ? webHistoryFilterPanel({ type: 'Sửa giá', time: '30 ngày gần đây' }) : bottomSheet(historyFilterSheet({ type: 'Sửa giá', time: '30 ngày gần đây' }), { label: 'Bộ lọc lịch sử giá riêng' });
      // Web ≥ 1024: không có sheet "Chi tiết hoạt động" — bảng lịch sử đã hiện đủ (history-web.js, chốt 2026-12-01).
      else if (!web) overlay = bottomSheet(activitySheet(v.state === 'activity' ? ACTIVITIES[0] : ACTIVITIES[4]), { title: 'Chi tiết hoạt động' });
      break;
    default: break;
  }
  // Rà luồng 2026-12-06 (người dùng chốt): web vào khung — có thanh bên, mục "Giá riêng" sáng (thực tế /pricing nằm trong ShellRoute,
  // xem ghi chú insideShell); iPhone vẫn ngoài khung (không thanh dưới), danh sách có "‹ Khác" để quay về.
  return renderShell({ device: v.device, width: v.width, height: v.height, location: v.location, orgName: 'Mosaic Retail Demo', overlay, inShell: web ? true : undefined }, page);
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
    const root = document.getElementById('root');
    root.innerHTML = `<div class="sh-stage" data-device="${v.device}">${renderView(v)}</div>`;
    // Ca "cuối danh sách": cuộn tới cuối như người dùng đã kéo xuống.
    root.querySelectorAll('[data-scroll-end]').forEach((el) => { el.scrollTop = el.scrollHeight; });
  }
}
