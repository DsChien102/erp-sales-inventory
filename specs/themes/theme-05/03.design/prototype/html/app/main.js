// Prototype Theme 5 (TH-05) — 10-8. Không có ?screen= → trang xem (viewer.js); có → vẽ đúng một ca (URL chụp ảnh).
// Vẽ y nguyên Flutter hiện tại (không thiết kế lại) để người dùng rà bằng impeccable. Nguồn Dart ghi ở đầu từng file màn.
// Khung: /sales/drafts + /sales/compose nằm trong TypedShellRoute riêng của Sales (SalesDraftListScope), mọi /sales/* khác là GoRoute cấp gốc
// → đều NGOÀI StoreShell (không thanh bên / thanh dưới); chỉ /orders (SG-08, đợt 3) nằm trong khung (shared/shell.js insideShell). Sheet là showVBottomSheet / showModalBottomSheet
// (root navigator) → phủ cả màn; web: sheet đáy rộng ≤ 640 canh giữa.
import { DESKTOP, DEVICE, renderShell } from '../shared/shell.js';
import { SCREENS } from './cases.js';
import { adaptiveSheet, bottomSheet } from './ds.js';
import { SHEET_TITLES, einvoiceHistoryPage, issuanceBadge, materialSnack, confirmSheetMobile, preIssueSheetMobile, resendSheetMobile, sendSheetMobile, sheetContent } from './einvoice.js';
import { webConfirmDialog, webPostIssueDialog, webPreIssueDialog, webResendDialog, webSendDialog } from './einvoice-web.js';
import { DRAFTS } from './data.js';
import { discardSheet, draftListPage, draftToast } from './drafts.js';
import { webDiscardDialog, webDraftListPage, webDraftToast } from './drafts-web.js';
import { composePage, composeToast, leaveSheet, qtyKeypad } from './compose.js';
import { webComposePage, webComposeToast, webLeaveDialog, webUnitDialog } from './compose-web.js';
import { webCustomerDialog, webPriceDialog, webQuickCreateDialog } from './sheets-web.js';
import {
  customerSheet, customerSheetHeight, duplicateSheet, priceAdjustSheet, priceConfirmSheet, priceKeypad, quickCreateSheet, quickDiscardSheet,
  unitSheet, unitSheetHeight,
} from './sheets.js';
import { cashKeypad, checkoutInvalidPage, checkoutPage, finalizeSheetMobile } from './checkout.js';
import { webCheckoutInvalidPage, webCheckoutPage, webCheckoutToast, webFinalizeDialog } from './checkout-web.js';
import { receiptActionSheet, receiptPreviewPage, resultPage, resultToast } from './result.js';
import { webReceiptDialog, webResultPage, webResultToast } from './result-web.js';
import { filterSheet, orderListPage } from './orders.js';
import { webOrderFilterPanel, webOrderListPage } from './orders-web.js';
import { webCancelDialog, webDetailPage, webDetailToast } from './detail-web.js';
import { webHistoryDialog, webPaymentDialog, webReturnListDialog } from './subpages-web.js';
import { DETAIL_STATES, actionsSheet, cancelSheet, detailPage, detailStatusPage, detailToast } from './detail.js';
import { historyPage, paymentDebtPage, returnListPage } from './subpages.js';
import { confirmSheet, createPage, discardSheet as returnDiscardSheet, pickerSheet, receivableChangedDialog, settlePage } from './returns.js';
import { RETURN_SLIP_COPY } from './result.js';
import { webReturnDetailDialog, webReturnResultPage, webSlipDialog } from './returnview-web.js';
import { webCreatePage, webReturnDiscardDialog, webSettleConfirmDialog, webSettlePage } from './returns-web.js';
import { resultPage as returnResultPage, returnDetailPage, returnDetailToast, slipPreviewPage } from './returnview.js';

/** Trạng thái ban đầu của một ca. */
export function caseView(screen, state, device) {
  const scr = SCREENS.find((s) => s.id === screen) || SCREENS[0];
  const st = scr.states.some(([id]) => id === state) ? state : scr.states[0][0];
  const d = DEVICE[device] ? device : 'iphone';
  return { screen: scr.id, state: st, device: d, width: DEVICE[d].w, height: DEVICE[d].h, location: scr.route };
}

const DRAFT_TOASTS = {
  'toast-deleted': ['success', 'Đã xóa đơn nháp', 'Đơn nháp của Trần Thị Mai đã được xóa.'],
  'toast-delete-failed': ['danger', 'Không xóa được đơn nháp', 'Đơn nháp đã thay đổi. Vui lòng tải lại danh sách.'],
};
const COMPOSE_TOASTS = {
  'toast-saved': ['saved', 'success', 'Đã lưu đơn nháp.', ''],
  'toast-stock': ['filled', 'warning', 'Số lượng vượt quá tồn khả dụng', ''],
  'toast-blocked': ['filled', 'warning', 'Chưa thể thanh toán', 'Sản phẩm đã ngừng bán. Vui lòng quay lại đơn.'],
  'toast-price': ['filled', 'success', 'Đã lưu và áp dụng giá riêng', ''],
  'toast-draft-gone': ['new', 'warning', 'Đơn nháp không còn', 'Đơn nháp này đã bị xoá hoặc thay đổi ở nơi khác. Đã chuyển sang đơn mới.'],
};

const CHECKOUT_TOASTS = {
  'toast-blocked': ['danger', 'Chưa đủ điều kiện thanh toán', 'Sản phẩm đã ngừng bán. Vui lòng quay lại đơn.'],
  'toast-failure': ['danger', 'Chưa hoàn tất được đơn', 'Không thể hoàn tất đơn.'],
  'toast-conflict': ['danger', 'Yêu cầu bị xung đột', 'Vui lòng tải lại đơn.'],
};

/** Toast của SG-09: [ca nền, loại, tiêu đề (không hiện), thông điệp]. */
const DETAIL_TOASTS = {
  'toast-actions': ['paid', 'warning', 'Không thể tải thao tác', 'Vui lòng thử lại sau.'],
  'toast-precheck': ['paid', 'warning', 'Không thể tiếp tục', 'Đơn đang có phiếu đổi/trả chưa hoàn tất.'],
  'toast-receipt': ['paid-end', 'danger', 'Thao tác phiếu thất bại', 'Dịch vụ phiếu tạm thời không khả dụng. Vui lòng thử lại.'],
};

/** SG-02: web ≥ 1024 vẽ hai cột đã chốt (compose-web.js, 2026-12-01); iPhone / cửa sổ hẹp giữ compose.js. */
function composeFor(state, v, { toast: t } = {}) {
  if (v.width >= DESKTOP) return webComposePage(state, { toastHtml: t ? webComposeToast(...t) : '' });
  return composePage(state, v, { toastHtml: t ? composeToast(v, ...t) : '' });
}

function composeCase(v) {
  const t = COMPOSE_TOASTS[v.state];
  if (t) return composeFor(t[0], v, { toast: t.slice(1) });
  return composeFor(v.state, v);
}

export function renderView(v) {
  let page = '';
  let overlay = '';
  const filled = () => composeFor('filled', v);
  switch (v.screen) {
    case 'drafts': {
      // SG-01: web ≥ 1024 vẽ bảng đã chốt (drafts-web.js, 2026-12-01); iPhone / cửa sổ hẹp giữ drafts.js.
      const t = DRAFT_TOASTS[v.state];
      if (v.width >= DESKTOP) page = webDraftListPage(v.state, { toastHtml: t ? webDraftToast(t[0], t[1], t[2]) : '' });
      else page = t ? draftListPage(v.state === 'toast-deleted' ? v.state : 'loaded', v, { toastHtml: draftToast(v, t[0], t[1], t[2]) }) : draftListPage(v.state, v);
      break;
    }
    case 'draft-sheet':
      // Web: hộp xác nhận giữa màn trên bảng (drafts-web.js, chốt 2026-12-01); iPhone giữ sheet đáy.
      page = v.width >= DESKTOP ? webDraftListPage('loaded') : draftListPage('loaded', v);
      overlay = v.width >= DESKTOP ? webDiscardDialog(DRAFTS[3]) : bottomSheet(discardSheet(DRAFTS[3]), { label: 'Xóa đơn nháp' });
      break;
    case 'compose': page = composeCase(v); break;
    case 'compose-sheet':
      page = filled();
      // Web: "Đơn có thay đổi chưa lưu" là hộp giữa màn (compose-web.js, chốt 2026-12-01); iPhone giữ sheet đáy.
      if (v.state === 'leave') overlay = v.width >= DESKTOP ? webLeaveDialog() : bottomSheet(leaveSheet(), { label: 'Đơn có thay đổi chưa lưu' });
      // Web không có bàn phím số lượng (bỏ qua Live 2026-12-01): gõ thẳng vào ô số lượng của dòng pate (6 Lon).
      else if (v.width >= DESKTOP) page = webComposePage('filled', { editQty: 'l2' });
      else overlay = qtyKeypad();
      break;
    case 'unit':
      page = filled();
      // Web: hộp giữa màn (compose-web.js, chốt 2026-12-01); iPhone giữ sheet đáy cao 1/3 màn.
      overlay = v.width >= DESKTOP ? webUnitDialog(v.state === 'other' ? 1 : 0) : bottomSheet(unitSheet(v.state === 'other' ? 1 : 0), { label: 'Chọn đơn vị bán', height: unitSheetHeight(v) });
      break;
    case 'customer':
      page = filled();
      // Web: hộp 560 giữa màn (sheets-web.js, chốt 2026-12-01); iPhone giữ sheet đáy 72% màn.
      overlay = v.width >= DESKTOP ? webCustomerDialog(v.state) : bottomSheet(customerSheet(v.state), { label: 'Chọn khách hàng', height: customerSheetHeight(v) });
      break;
    case 'quick-create':
      page = filled();
      // Web: hộp 600 hai cột (sheets-web.js, chốt 2026-12-01); hộp "Bỏ thay đổi?" / "Trùng SĐT" chồng lên. iPhone giữ sheet đáy.
      if (v.width >= DESKTOP) { overlay = webQuickCreateDialog(v.state); break; }
      if (v.state === 'discard') overlay = bottomSheet(quickCreateSheet('filled'), { label: 'Tạo nhanh khách hàng' }) + bottomSheet(quickDiscardSheet(), { label: 'Bỏ thay đổi chưa lưu', tone: 'danger' });
      else if (v.state === 'duplicate') overlay = bottomSheet(quickCreateSheet('duplicate'), { label: 'Tạo nhanh khách hàng' }) + bottomSheet(duplicateSheet(), { label: 'Có thể khách hàng đã tồn tại' });
      else overlay = bottomSheet(quickCreateSheet(v.state), { label: 'Tạo nhanh khách hàng' });
      break;
    case 'price':
      // Ca Khách lẻ: nền là đơn Khách lẻ (rà luồng 2026-12-06 — trước vẽ trên đơn có khách).
      page = v.state === 'walk-in' ? composeFor('walk-in-all', v) : filled();
      // Web: hộp 520 (sheets-web.js, chốt 2026-12-01), không bàn phím số; xác nhận dưới sàn / ghi đè chồng lên. iPhone giữ sheet + bàn phím.
      if (v.width >= DESKTOP) { overlay = webPriceDialog(v.state); break; }
      if (v.state === 'keypad') overlay = bottomSheet(priceAdjustSheet('default')) + priceKeypad('money');
      else if (v.state === 'keypad-percent') overlay = bottomSheet(priceAdjustSheet('percent')) + priceKeypad('percent');
      else if (v.state === 'confirm-below') overlay = bottomSheet(priceConfirmSheet('below'), { label: 'Xác nhận giá dưới sàn' });
      else if (v.state === 'confirm-overwrite') overlay = bottomSheet(priceConfirmSheet('overwrite'), { label: 'Xác nhận ghi đè giá riêng' });
      else overlay = bottomSheet(priceAdjustSheet(v.state), { label: 'Điều chỉnh giá' });
      break;
    case 'checkout': {
      const t = CHECKOUT_TOASTS[v.state];
      // SG-06 web ≥ 1024: hai cột (checkout-web.js, chốt 2026-12-01); iPhone giữ checkout.js.
      if (v.width >= DESKTOP) {
        if (v.state === 'invalid') page = webCheckoutInvalidPage();
        else page = t ? webCheckoutPage('cash', { toastHtml: webCheckoutToast(t[0], t[1], t[2]) }) : webCheckoutPage(v.state);
        break;
      }
      if (v.state === 'invalid') page = checkoutInvalidPage(v);
      else page = t ? checkoutPage('cash', v, { toastHtml: composeToast(v, t[0], t[1], t[2]) }) : checkoutPage(v.state, v);
      break;
    }
    case 'checkout-sheet':
      // Web: "Hoàn tất đơn?" là hộp nhỏ giữa màn; không bàn phím số (ca keypad = ô tiền mặt đang gõ).
      if (v.width >= DESKTOP) {
        page = webCheckoutPage(v.state === 'finalize-debt' ? 'debt-dated' : 'cash', { focusCash: v.state === 'keypad' });
        overlay = v.state === 'keypad' ? '' : webFinalizeDialog();
        break;
      }
      page = checkoutPage(v.state === 'finalize-debt' ? 'debt-dated' : 'cash', v);
      overlay = v.state === 'keypad' ? cashKeypad() : bottomSheet(finalizeSheetMobile(), { label: 'Xác nhận hoàn tất đơn' });
      break;
    case 'result':
      // SG-07 web ≥ 1024: phiếu giữa trang (result-web.js, chốt 2026-12-01); iPhone giữ result.js.
      if (v.width >= DESKTOP) {
        page = v.state === 'toast-pdf-error' ? webResultPage('paid', { toastHtml: webResultToast('danger', 'Thao tác PDF thất bại', 'Không tạo được phiếu bán hàng. Vui lòng thử lại.') }) : webResultPage(v.state);
        break;
      }
      page = v.state === 'toast-pdf-error'
        ? resultPage('paid', v, { toastHtml: resultToast(v, 'danger', 'Thao tác PDF thất bại', 'Không tạo được phiếu bán hàng. Vui lòng thử lại.') })
        : resultPage(v.state, v);
      break;
    case 'result-sheet':
      // Web: không còn sheet "Phiếu bán hàng" — 3 nút Xem / In / Chia sẻ hiện sẵn trên dòng phiếu.
      if (v.width >= DESKTOP) { page = webResultPage('paid'); break; }
      page = resultPage('paid', v);
      overlay = bottomSheet(receiptActionSheet(), { label: 'Phiếu bán hàng' });
      break;
    case 'receipt':
      // Web: không có trang xem trước (chỉ điện thoại) — hộp 900 trên trang Kết quả (result-web.js, chốt 2026-12-01).
      if (v.width >= DESKTOP) { page = webResultPage(v.state === 'debt' || v.state === 'walk-in' ? v.state : 'paid'); overlay = webReceiptDialog(v.state); break; }
      page = receiptPreviewPage(v.state, v);
      break;
    // đợt 3 — SG-08 trong khung; sheet lọc nằm trong page (navigator lồng của ShellRoute), không phải overlay của khung.
    // SG-08 web ≥ 1024: bảng đủ ngang + bảng lọc nổi (orders-web.js, chốt 2026-12-01); iPhone giữ orders.js + sheet lọc.
    case 'orders': page = v.width >= DESKTOP ? webOrderListPage(v.state) : orderListPage(v.state, v); break;
    case 'orders-filter':
      if (v.width >= DESKTOP) { page = webOrderListPage('loaded', { panel: webOrderFilterPanel(v.state === 'selected' ? [1, 1, 2, 1, 1] : undefined) }); break; }
      page = orderListPage('loaded', v, { sheet: bottomSheet(filterSheet(v.state === 'selected' ? [1, 1, 2, 1, 1] : undefined), { label: 'Bộ lọc đơn hàng' }) });
      break;
    case 'detail': {
      const t = DETAIL_TOASTS[v.state];
      // SG-09 web ≥ 1024: hộp 900 trên bảng Đơn hàng (detail-web.js, chốt 2026-12-01); iPhone giữ trang detail.js.
      if (v.width >= DESKTOP) { page = t ? webDetailPage(t[0], { toastHtml: webDetailToast(t[1], t[2], t[3]) }) : webDetailPage(v.state); break; }
      if (t) page = detailPage(t[0], v, { toastHtml: detailToast(v, t[1], t[2], t[3]) });
      else if (DETAIL_STATES.includes(v.state)) page = detailPage(v.state, v);
      else page = detailStatusPage(v.state, v);
      break;
    }
    case 'detail-sheet':
      // Web: không còn sheet "Thao tác" (nút hiện sẵn ở chân hộp); "Phiếu bán hàng" → hộp xem phiếu chồng lên.
      if (v.width >= DESKTOP) { page = webDetailPage(v.state === 'actions-unpaid' ? 'unpaid' : 'paid', { over: v.state === 'receipt' ? webReceiptDialog('paid').replace('t5pv-scrim', 't5pv-scrim t5qc-scrim--top') : '' }); break; }
      page = detailPage(v.state === 'actions-unpaid' ? 'unpaid' : 'paid', v);
      if (v.state === 'receipt') overlay = bottomSheet(receiptActionSheet(), { label: 'Phiếu bán hàng' });
      else overlay = bottomSheet(actionsSheet({ canCancel: v.state === 'actions-unpaid' }), { title: 'Thao tác' });
      break;
    // HĐĐT trên đơn (HD-07…12, chuyển từ Theme 8 2026-12-03): showVAdaptiveSheet trên SG-09 đơn o1 — iPhone sheet đáy trên trang detail.js,
    // web hộp thoại 480 chồng lên hộp chi tiết (detail-web.js). Dòng HĐĐT ở trang nền mang trạng thái của ca. HD-13 là trang riêng.
    case 'hd-pre-issue': case 'hd-confirm': case 'hd-post-issue': case 'hd-documents': case 'hd-send': case 'hd-resend': {
      const c = sheetContent(v.screen, v.state);
      const [label, tone] = issuanceBadge(c.hd);
      const hd = { label, tone, buyerNotReady: c.buyerNotReady };
      const sheet = adaptiveSheet(v.width, c.body, { title: SHEET_TITLES[v.screen] });
      if (v.width >= DESKTOP) {
        // HD-07 "Ba bước", HD-08 "Lưới 2×2", HD-09 "tiếp nối Ba bước" (+ HD-10 gộp: PDF/XML là nút icon trên hộp HD-09) — einvoice-web.js,
        // chốt Impeccable Live 2026-12-03; HD-11 "Form chuẩn" + radio "Gửi đến"; HD-12 radio + bảng "Các lần gửi". Mọi sheet HĐĐT web đã thiết kế.
        // Rà luồng 2026-12-06: bỏ ca "Chưa có hình thức ký" — hình thức ký luôn suy ra từ mẫu (TH-08 BR-07).
        const signing = v.state === 'mtt' ? 'mtt' : 'hsm';
        const webSheet = v.screen === 'hd-pre-issue' ? webPreIssueDialog(v.state)
          : v.screen === 'hd-confirm' ? webConfirmDialog(signing)
            : v.screen === 'hd-post-issue' ? webPostIssueDialog(v.state)
              : v.screen === 'hd-documents' ? webPostIssueDialog('not-sent', { docs: v.state === 'idle' ? '' : v.state })
                : v.screen === 'hd-send' ? webSendDialog(v.state)
                  : v.screen === 'hd-resend' ? webResendDialog(v.state)
                    : sheet.replace('class="sh-scrim ', 'class="sh-scrim t5qc-scrim--top ');
        // HD-11 web: lỗi gửi là banner trong hộp (không SnackBar dưới lớp phủ).
        const snack = v.screen === 'hd-send' ? '' : c.snack;
        page = webDetailPage('paid', { hd, over: `${snack ? materialSnack(0, snack) : ''}${webSheet}` });
        break;
      }
      // SnackBar của màn chủ nằm trên thanh "Thao tác" iPhone (44 + đệm 10 × 2 + gạch 1 = 65) + vùng an toàn 34, dưới lớp phủ sheet.
      page = detailPage('paid-end', v, { hd, toastHtml: c.snack ? materialSnack(65 + 34, c.snack) : '' });
      // HD-07 iPhone: "danh sách nhóm" tự vẽ đầu (chốt Live 2026-12-04).
      // HD-08 iPhone: "lưới 2×2" (chốt Live 2026-12-04).
      if (v.screen === 'hd-pre-issue') overlay = adaptiveSheet(v.width, preIssueSheetMobile(v.state), { label: 'Hóa đơn điện tử' });
      else if (v.screen === 'hd-confirm') overlay = adaptiveSheet(v.width, confirmSheetMobile(v.state === 'mtt' ? 'mtt' : 'hsm'), { label: 'Phát hành hóa đơn điện tử?' });
      // HD-11 iPhone: "chọn người nhận" (chốt Live 2026-12-04); lỗi gửi là banner trong sheet, không SnackBar.
      else if (v.screen === 'hd-send') { overlay = adaptiveSheet(v.width, sendSheetMobile(v.state), { label: 'Gửi hóa đơn điện tử' }); page = detailPage('paid-end', v, { hd }); }
      else if (v.screen === 'hd-resend') overlay = adaptiveSheet(v.width, resendSheetMobile(v.state), { label: 'Gửi lại hóa đơn điện tử' });
      else overlay = sheet;
      break;
    }
    case 'hd-history':
      // HD-13 web: KHÔNG có trang riêng (người dùng chốt 2026-12-03) — bảng "Các lần gửi" đã nằm trong hộp "Gửi lại" (HD-12) → web vẽ hộp đó trên chi tiết đơn.
      if (v.width >= DESKTOP) {
        const [label, tone] = issuanceBadge('issued');
        page = webDetailPage('paid', { hd: { label, tone }, over: webResendDialog('default') });
        break;
      }
      page = einvoiceHistoryPage(v, v.state);
      break;
    case 'payment-debt':
      // SG-09b web: hộp 600 chồng lên hộp chi tiết (subpages-web.js, chốt 2026-12-01); iPhone giữ trang con.
      if (v.width >= DESKTOP) { page = webDetailPage({ debt: 'unpaid', partial: 'bg-partial', offset: 'bg-offset', returned: 'returned-after' }[v.state] || 'paid', { over: webPaymentDialog(v.state) }); break; }
      page = paymentDebtPage(v.state, v);
      break;
    case 'history':
      // SG-09c web: hộp 600 chồng lên chi tiết, mới nhất trước (subpages-web.js, chốt 2026-12-01); iPhone giữ trang con.
      if (v.width >= DESKTOP) { page = webDetailPage({ returned: 'returned-after', cancelled: 'cancelled' }[v.state] || 'paid', { over: webHistoryDialog(v.state) }); break; }
      page = historyPage(v.state, v);
      break;
    case 'returns-list':
      // SG-09d web: hộp 600 dạng bảng chồng lên chi tiết (subpages-web.js, chốt 2026-12-01); iPhone giữ trang con.
      if (v.width >= DESKTOP) { page = webDetailPage('returned-after', { over: webReturnListDialog(v.state) }); break; }
      page = returnListPage(v.state, v);
      break;
    case 'cancel': {
      if (v.width >= DESKTOP) {
        // SG-10 web: hộp "Hủy đơn hàng?" chồng lên hộp chi tiết. Rà luồng 2026-12-06: lỗi bị chặn là banner TRONG hộp (toast dưới lớp phủ không thấy) như iPhone.
        page = webDetailPage('unpaid', { over: webCancelDialog({ reason: v.state === 'default' ? '' : 'Khách đặt nhầm, sẽ lên đơn mới', submitting: v.state === 'submitting', error: v.state === 'toast-failed' ? 'Đơn đã có phiếu đổi/trả nên không thể hủy.' : '' }) });
        break;
      }
      // VToast = SnackBar của Scaffold trang chi tiết; route sheet không có Scaffold → toast nằm DƯỚI lớp phủ và sau sheet.
      // 2026-12-04 soát iPhone: toast dưới lớp phủ không thấy được → báo lỗi ngay trong sheet (banner cảnh báo trên nút).
      page = detailPage('unpaid', v);
      overlay = bottomSheet(cancelSheet({ reason: v.state === 'default' ? '' : 'Khách đặt nhầm, sẽ lên đơn mới', submitting: v.state === 'submitting', error: v.state === 'toast-failed' ? 'Đơn đã có phiếu đổi/trả nên không thể hủy.' : '' }), { label: 'Hủy đơn hàng' });
      break;
    }
    // đợt 4 — đổi / trả (mọi route ngoài khung)
    // SG-12 web ≥ 1024: hai cột (returns-web.js, chốt 2026-12-01); chọn hàng đổi = menu dưới ô tìm, "Bỏ thay đổi?" = hộp nhỏ. iPhone giữ returns.js.
    case 'return-create': page = v.width >= DESKTOP ? webCreatePage(v.state) : createPage(v.state, v); break;
    case 'return-create-sheet':
      if (v.width >= DESKTOP) {
        page = v.state === 'discard' ? webCreatePage('exchange', { over: webReturnDiscardDialog() }) : webCreatePage('return-only', { picker: v.state.replace('picker-', '').replace('picker', 'ready') });
        break;
      }
      page = createPage(v.state === 'discard' ? 'exchange' : 'return-only', v);
      overlay = v.state === 'discard'
        ? bottomSheet(returnDiscardSheet(), { label: 'Bỏ thay đổi?' })
        : bottomSheet(pickerSheet(v.state.replace('picker-', '').replace('picker', 'ready')), { label: 'Chọn hàng đổi', height: 480 });
      break;
    // SG-13 web ≥ 1024: hai cột (returns-web.js, chốt 2026-12-01); xác nhận / công nợ thay đổi là hộp chồng lên. iPhone giữ returns.js.
    case 'return-settle': page = v.width >= DESKTOP ? webSettlePage(v.state) : settlePage(v.state, v); break;
    case 'return-settle-sheet':
      if (v.width >= DESKTOP) {
        if (v.state === 'receivable-changed') { page = webSettlePage('refund-offset'); overlay = receivableChangedDialog(); }
        else page = webSettlePage(v.state === 'confirm-offset' ? 'refund-offset' : 'collect-dated', { over: webSettleConfirmDialog(v.state === 'confirm-offset' ? 'offset' : 'collect') });
        break;
      }
      if (v.state === 'receivable-changed') { page = settlePage('refund-offset', v); overlay = receivableChangedDialog(); }
      else {
        page = settlePage(v.state === 'confirm-offset' ? 'refund-offset' : 'collect-dated', v);
        overlay = bottomSheet(confirmSheet(v.state === 'confirm-offset' ? 'offset' : 'collect'), { label: 'Xác nhận đổi/trả' });
      }
      break;
    // SG-14 web ≥ 1024: phiếu giữa trang (returnview-web.js, chốt 2026-12-01); iPhone giữ returnview.js.
    case 'return-result': page = v.width >= DESKTOP ? webReturnResultPage(v.state) : returnResultPage(v.state, v); break;
    case 'return-detail':
      // SG-15 web: hộp 640 chồng lên chi tiết đơn trên bảng Đơn hàng (returnview-web.js, chốt 2026-12-01); iPhone giữ trang.
      if (v.width >= DESKTOP) { page = webDetailPage('returned-after', { over: webReturnDetailDialog(v.state === 'toast-pdf' ? 'collect' : v.state), toastHtml: v.state === 'toast-pdf' ? webDetailToast('danger', 'Xuất PDF thất bại', 'Không tạo được file PDF. Vui lòng thử lại.') : '' }); break; }
      page = v.state === 'toast-pdf' ? returnDetailPage('collect', v, { toastHtml: returnDetailToast(v) }) : returnDetailPage(v.state, v);
      break;
    case 'return-detail-sheet':
      // Web: không còn sheet "Phiếu đổi/trả" — 3 nút hiện sẵn ở chân hộp chi tiết phiếu.
      if (v.width >= DESKTOP) { page = webDetailPage('returned-after', { over: webReturnDetailDialog('collect') }); break; }
      page = returnDetailPage('collect', v);
      overlay = bottomSheet(receiptActionSheet(RETURN_SLIP_COPY, { title: 'Phiếu đổi/trả', sub: 'DT-000014 · 26/11/2026 · 14:02' }), { label: 'Phiếu đổi/trả' });
      break;
    case 'return-slip':
      // SG-16b web: không có trang xem trước (chỉ điện thoại) — hộp 900 chồng lên Chi tiết phiếu đổi/trả (returnview-web.js, chốt 2026-12-01).
      if (v.width >= DESKTOP) { page = webDetailPage('returned-after', { over: webReturnDetailDialog(v.state === 'refund' ? 'refund' : 'collect') + webSlipDialog(v.state) }); break; }
      page = slipPreviewPage(v.state, v);
      break;
    default: break;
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
    const root = document.getElementById('root');
    root.innerHTML = `<div class="sh-stage" data-device="${v.device}">${renderView(v)}</div>`;
    // Ca "cuối danh sách": cuộn tới cuối như người dùng đã kéo xuống.
    root.querySelectorAll('[data-scroll-end]').forEach((el) => { el.scrollTop = el.scrollHeight; });
  }
}
