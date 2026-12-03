// Prototype Theme 7 (Kho & Giá vốn) — dựng lại 2026-12-01 theo khung Theme 5. Không có ?screen= → trang xem (viewer.js); có → vẽ đúng một ca (URL chụp ảnh).
// Vẽ y nguyên Flutter hiện tại (apps/erp/lib/features/inventory, G5 xong) để người dùng rà bằng Impeccable Live; bản web từng màn sửa sau qua Live (*-web.js).
// Khung (app_router.dart): /warehouse và /warehouse/area/:id nằm trong nhánh "Thêm" của ErpTabScaffold → iPhone thanh dưới, web thanh bên.
// Mọi /warehouse/* khác (stockRoutes, stockPolicyRoutes, …) nằm trong ShellRoute(StoreShell) nhưng NGOÀI StatefulShellRoute
// → web vẫn có thanh bên (StoreShell._buildLayout), iPhone không có thanh dưới (renderShell tabBar: false).
// showVAdaptiveSheet: iPhone sheet đáy, web hộp 480 — phủ cả cửa sổ (root navigator), kể cả thanh bên.
import { DEVICE, renderShell } from '../shared/shell.js';
import { SCREENS } from './cases.js';
import { byId } from './data.js';
import { areaPage, hubPage } from './hub.js';
import { webAreaPage, webHubPage } from './hub-web.js';
import { webValuationPage } from './valuation-web.js';
import { webCostResult } from './cost-result-web.js';
import { webProgramsPage } from './programs-web.js';
import { webProgramFormPage } from './program-form-web.js';
import { webProgramDetailPage } from './program-detail-web.js';
import { webRebatePage } from './rebate-web.js';
import { webRebateResult } from './rebate-result-web.js';
import { webStockCardPage } from './stock-card-web.js';
import { webMovementPage } from './movement-web.js';
import { webGrossProfitPage } from './profit-web.js';
import { webSupplierPurchasePage } from './supplier-purchase-web.js';
import { webCostCompareDialog, webCostPublishDialog, webCostRunPage } from './cost-run-web.js';
import { webStockListPage } from './stock-web.js';
import { webReceiptListPage } from './receipt-web.js';
import { webReceiptHeaderPage } from './receipt-new-web.js';
import { webReceiptEditor, webReceiptLinesPage, webReceiptPicker } from './receipt-lines-web.js';
import { webReceiptReviewPage } from './receipt-review-web.js';
import { webReceiptDetail, webReceiptResult } from './receipt-view-web.js';
import { webStocktakeListPage } from './stocktake-web.js';
import { webStocktakeCreatePage } from './stocktake-new-web.js';
import { webStocktakeCountPage } from './stocktake-count-web.js';
import { webStocktakeRecountPage } from './stocktake-recount-web.js';
import { webStocktakeResult } from './stocktake-result-web.js';
import { webReportPage } from './report-web.js';
import { webCostVersionsDialog, webStockDetail, webSupplierCompare } from './stock-detail-web.js';
import { webPolicyPage, webThresholdSingle } from './policy-web.js';
import { lotSheet, provenanceSheet, stockDetailPage, stockListPage } from './stock.js';
import { addProductSheet, impactSheet, leaveDialog, policyPage, singlePage, thresholdEditSheet } from './policy.js';
import { confirmSheet, matchedSheet, scopeSheet, stocktakeCountPage, stocktakeCreatePage, stocktakeListPage, stocktakeRecountPage, stocktakeResultPage, unexpectedSheet } from './stocktake.js';
import { costCompareSheet, costDetailSheet, costMethodSheet, costOverviewPage, costProductsSheet, costPublishSheet, costResultPage, costRunPage, costVersionsSheet } from './costing.js';
import { movementDetailPage, periodSheet, stockCardPage, stockReportPage } from './report.js';
import { productPickerSheet, programDetailPage, programEndSheet, programFilterSheet, programFormPage, programListPage, rebateConfirmSheet, rebateRecordPage, rebateResultPage, supplierComparePage } from './supplier.js';
import { grossProfitPage, grossProfitSheet, supplierPurchasePage, supplierPurchaseSheet } from './profit.js';
import { discardSheet, productSheet, receiptDetailPage, receiptEditorPage, receiptHeaderPage, receiptLinesPage, receiptListPage, receiptResultPage, receiptReviewPage, reviewLineSheet, supplierSheet, unitSheet } from './receipt.js';

/** Trạng thái ban đầu của một ca. */
export function caseView(screen, state, device) {
  const scr = SCREENS.find((s) => s.id === screen) || SCREENS[0];
  const st = scr.states.some(([id]) => id === state) ? state : scr.states[0][0];
  const d = DEVICE[device] ? device : 'iphone';
  return { screen: scr.id, state: st, device: d, width: DEVICE[d].w, height: DEVICE[d].h, location: scr.route };
}

/** Route trong nhánh tab (có thanh dưới trên iPhone). */
const inTab = (loc) => loc === '/warehouse' || loc.startsWith('/warehouse/area/');

export function renderView(v) {
  let page = '';
  let overlay = '';
  let location = v.location;
  const wide = v.width >= 1024;
  switch (v.screen) {
    // SCR-090 web ≥ 1024: chốt Impeccable Live 2026-12-01 (hub-web.js); iPhone giữ hub.js.
    case 'hub': page = wide ? webHubPage(v.state) : hubPage(v.state, v); break;
    case 'area':
      location = `/warehouse/area/${v.state.replace('-staff', '')}`;
      // web ≥ 1024: chốt Impeccable Live 2026-12-01 (hub-web.js webAreaPage — tab khu + bảng); iPhone giữ areaPage.
      page = wide ? webAreaPage(v.state.replace('-staff', ''), { staff: v.state.endsWith('-staff') }) : areaPage(v.state.replace('-staff', ''), v, { staff: v.state.endsWith('-staff') });
      break;
    // SCR-001 web ≥ 1024: chốt Impeccable Live 2026-12-02 (stock-web.js, bảng đủ ngang); iPhone giữ stock.js.
    // staff: chuyển từ ca Nhân viên của Kho web (soát 2026-12-02) — web thanh tab không có Giá trị kho; iPhone như Danh sách.
    case 'stock':
      if (v.state === 'staff') { page = wide ? webStockListPage('loaded', { staff: true }) : stockListPage('loaded', v); break; }
      page = wide ? webStockListPage(v.state) : stockListPage(v.state, v);
      break;
    case 'stock-detail':
      // SCR-003 web ≥ 1024: hộp 900 trên bảng Tồn kho (stock-detail-web.js, chốt 2026-12-02); iPhone giữ trang stock.js.
      if (wide) { ({ page, overlay } = webStockDetail(v.state)); break; }
      page = stockDetailPage(v.state, v);
      break;
    case 'stock-sheet':
      // Web không có sheet lô / nguồn: thông tin nằm sẵn trong hộp chi tiết (bảng lô có HSD, số ngày, nút Điều chỉnh; thẻ Nguồn cập nhật).
      if (wide) { ({ page, overlay } = webStockDetail(v.state === 'lot-expired' ? 'expired' : 'lots')); break; }
      if (v.state === 'provenance') { page = stockDetailPage('lots', v); overlay = provenanceSheet(byId('nob'), v.width); break; }
      if (v.state === 'lot-expired') { page = stockDetailPage('expired', v); overlay = lotSheet(byId('tylo'), byId('tylo').lots[0], v.width); break; }
      page = stockDetailPage('lots', v);
      overlay = lotSheet(byId('nob'), byId('nob').lots.find((l) => l.near), v.width);
      break;
    // SCR-062 / 063 web ≥ 1024: tab "Chính sách tồn" của trang Kho (policy-web.js, chốt 2026-12-02); iPhone giữ policy.js.
    case 'policy':
      if (wide) { ({ page, overlay } = webPolicyPage(v.state)); break; }
      page = policyPage(v.state === 'expiry-product' ? 'expiry' : v.state, v); // expiry-product: ca chỉ web (hộp số ngày riêng), iPhone vẽ tab Cận hạn
      break;
    case 'policy-sheet':
      // Web: sửa tại ô (không sheet sửa), không hộp "Lưu n thay đổi?" (tác động nằm trên thanh lưu); còn Bỏ thay đổi?. Thêm sản phẩm chỉ iPhone (web chọn ngay trên bảng Cận hạn, Live 2026-12-03 PA2).
      if (wide) { ({ page, overlay } = webPolicyPage({ edit: 'edit', impact: 'impact', leave: 'leave' }[v.state])); break; }
      if (v.state === 'edit') { page = policyPage('thresholds', v); overlay = thresholdEditSheet(v.width); break; }
      if (v.state === 'impact') { page = policyPage('thresholds-dirty', v); overlay = impactSheet(v.width); break; }
      if (v.state === 'add-product') { page = policyPage('expiry', v); overlay = addProductSheet(v.width); break; }
      page = policyPage(wide ? 'thresholds-dirty' : 'expiry-dirty', v);
      overlay = leaveDialog(wide);
      break;
    case 'threshold-single':
      // Web: không có trang riêng — "Sửa ngưỡng" mở tab Chính sách tồn lọc sẵn sản phẩm (người dùng chốt 2026-12-02). iPhone giữ trang.
      if (wide) { ({ page, overlay } = webThresholdSingle(v.state)); break; }
      page = singlePage(v.state, v);
      break;
    // đợt 2 — Nhận hàng (vẽ đúng Flutter)
    // SCR-007 web ≥ 1024: tab "Nhận hàng" của trang Kho (receipt-web.js, chốt Live 2026-12-02 PA3); iPhone giữ receipt.js.
    case 'receipts': page = wide ? webReceiptListPage(v.state) : receiptListPage(v.state, v); break;
    case 'receipt-header':
      // SCR-008 web: trang toàn màn "‹ Kho · Nhận hàng" (receipt-new-web.js, chốt Live 2026-12-02 PA2); iPhone giữ receipt.js.
      if (wide) { ({ page, overlay } = webReceiptHeaderPage(v.state)); break; }
      if (v.state === 'supplier-sheet') { page = receiptHeaderPage('empty', v); overlay = supplierSheet(v.width); break; }
      page = receiptHeaderPage(v.state, v);
      if (v.state === 'discard') overlay = discardSheet(v.width);
      break;
    // SCR-009 / 084 web: tờ phiếu như hoá đơn + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1); iPhone giữ receipt.js.
    case 'receipt-lines': if (wide) { ({ page, overlay } = webReceiptLinesPage(v.state)); break; } page = receiptLinesPage(v.state, v); break;
    case 'receipt-editor': if (wide) { ({ page, overlay } = webReceiptEditor(v.state)); break; } page = receiptEditorPage(v.state, v); break;
    case 'receipt-sheet': if (wide) { ({ page, overlay } = webReceiptPicker(v.state)); break; } page = receiptLinesPage('several', v); overlay = v.state === 'unit' ? unitSheet(v.width) : productSheet(v.width); break;
    case 'receipt-review':
      // SCR-010 web: bước 3 "Tờ phiếu đầy đủ" (receipt-review-web.js, chốt Live 2026-12-02 PA1); web không sheet chi tiết dòng. iPhone giữ receipt.js.
      if (wide) { ({ page, overlay } = webReceiptReviewPage(v.state)); break; }
      if (v.state === 'line-sheet') { page = receiptReviewPage('default', v); overlay = reviewLineSheet(v.width); break; }
      page = receiptReviewPage(v.state, v);
      break;
    // SCR-012 / 011 web: không trang kết quả — tab Nhận hàng + toast + hộp "Tờ phiếu như hoá đơn" (receipt-view-web.js, chốt Live 2026-12-02 PA1); iPhone giữ receipt.js.
    case 'receipt-result': if (wide) { ({ page, overlay } = webReceiptResult(v.state)); location = '/warehouse/receipts'; break; } page = receiptResultPage(v.state, v); break;
    case 'receipt-detail': if (wide) { ({ page, overlay } = webReceiptDetail(v.state)); location = '/warehouse/receipts'; break; } page = receiptDetailPage(v.state, v); break;
    // đợt 3 — Kiểm kê (vẽ đúng Flutter)
    // SCR-042 web ≥ 1024: tab "Kiểm kê" của trang Kho (stocktake-web.js, chốt Live 2026-12-02 lần 2 PA3 — nhóm Cần làm / Đã kết thúc, nút làm ngay); iPhone giữ stocktake.js.
    case 'stocktakes': page = wide ? webStocktakeListPage(v.state) : stocktakeListPage(v.state, v); break;
    case 'stocktake-create':
      // SCR-043 web: trang toàn màn "‹ Kho · Kiểm kê" + thanh bước (stocktake-new-web.js, chốt Live 2026-12-02 PA1); web không sheet chọn phạm vi. iPhone giữ stocktake.js.
      if (wide) { ({ page, overlay } = webStocktakeCreatePage(v.state)); break; }
      if (v.state === 'scope-sheet') { page = stocktakeCreatePage('product', v); overlay = scopeSheet(v.width); break; }
      if (v.state === 'confirm') { page = stocktakeCreatePage('all', v); overlay = confirmSheet(v.width, { title: 'Mở phiên kiểm kê?', desc: 'Phiên sẽ đếm 10 mặt hàng. Hàng vẫn bán, nhận bình thường trong lúc kiểm.', confirm: 'Mở phiên' }); break; }
      page = stocktakeCreatePage(v.state, v);
      break;
    case 'stocktake-count':
      // SCR-044 web: bước 2 "Bảng đếm liền" (stocktake-count-web.js, chốt Live 2026-12-02 PA1); web không sheet thêm hàng thực tế. iPhone giữ stocktake.js.
      if (wide) { ({ page, overlay } = webStocktakeCountPage(v.state)); break; }
      if (v.state === 'unexpected-sheet') { page = stocktakeCountPage('partial', v); overlay = unexpectedSheet(v.width); break; }
      if (v.state === 'confirm') { page = stocktakeCountPage('all-counted', v); overlay = confirmSheet(v.width, { title: 'Nộp lần đếm đầu?', desc: 'Sau khi nộp, số sổ và chênh lệch mới được hiển thị. Không sửa được lần đếm này.', confirm: 'Nộp kết quả' }); break; }
      if (v.state === 'cancel') { page = stocktakeCountPage('partial', v); overlay = confirmSheet(v.width, { title: 'Hủy phiên kiểm kê?', desc: 'Không tạo điều chỉnh; toàn bộ lịch sử đếm được giữ.', confirm: 'Hủy phiên', danger: true, reason: true }); break; }
      page = stocktakeCountPage(v.state, v);
      break;
    case 'stocktake-recount':
      // SCR-045 web: bước 3 "Nối tiếp bảng Đếm mù" (stocktake-recount-web.js, chốt Live 2026-12-02 PA1); web không sheet Mặt hàng khớp (lọc "Khớp"). iPhone giữ stocktake.js.
      if (wide) { ({ page, overlay } = webStocktakeRecountPage(v.state)); break; }
      if (v.state === 'matched-sheet') { page = stocktakeRecountPage('default', v); overlay = matchedSheet(v.width); break; }
      if (v.state === 'confirm') { page = stocktakeRecountPage('filled', v); overlay = confirmSheet(v.width, { title: 'Ghi nhận điều chỉnh?', desc: 'Kết quả đếm lại được lưu, không sửa được. Dòng còn lệch được điều chỉnh vào tồn kho theo số đếm.', confirm: 'Ghi nhận' }); break; }
      page = stocktakeRecountPage(v.state, v);
      break;
    // SCR-047 web: không trang kết quả — tab Kiểm kê + toast + hộp "Biên bản kiểm kê" (stocktake-result-web.js, chốt Live 2026-12-02 PA1); iPhone giữ stocktake.js.
    case 'stocktake-result': if (wide) { ({ page, overlay } = webStocktakeResult(v.state)); location = '/warehouse'; break; } page = stocktakeResultPage(v.state, v); break;
    // đợt 4 — Giá vốn & Báo cáo (vẽ đúng Flutter)
    case 'cost-overview':
      // Web: không trang Giá vốn riêng — mọi ca SCR-072 vẽ trong tab Giá trị kho (valuation-web.js; tab chốt Live 2026-12-02 lần 2 PA1, ca Cần xử lý PA1 "Việc chặn lên dải").
      if (v.state === 'method-sheet') { page = wide ? webValuationPage('first') : costOverviewPage('first', v); overlay = costMethodSheet(v.width); break; }
      if (wide) { page = webValuationPage(v.state); location = '/warehouse'; break; }
      page = costOverviewPage(v.state, v);
      break;
    case 'cost-run': {
      const sheets = { 'publish-sheet': costPublishSheet, 'compare-sheet': costCompareSheet, 'detail-sheet': costDetailSheet, 'products-sheet': costProductsSheet };
      // Web: trang toàn màn "‹ Kho · Giá trị kho" (cost-run-web.js, chốt Live 2026-12-02 PA1 "Dải 4 số + bảng"); hộp Công bố / Đối chiếu / Chi tiết tính đè lên. iPhone giữ costing.js.
      if (wide) { ({ page, overlay } = webCostRunPage(v.state === 'detail-sheet' ? 'detail' : sheets[v.state] ? 'ready' : v.state)); if (v.state === 'detail-sheet') break; if (v.state === 'publish-sheet') overlay = webCostPublishDialog(); else if (v.state === 'compare-sheet') overlay = webCostCompareDialog(); else if (sheets[v.state] && v.state !== 'products-sheet') overlay = sheets[v.state](v.width); break; }
      if (sheets[v.state]) { page = costRunPage('ready', v); overlay = sheets[v.state](v.width); break; }
      const r = costRunPage(v.state, v);
      if (typeof r === 'string') page = r; else { page = r.html; overlay = r.toastHtml; }
      break;
    }
    // SCR-077 web: không trang — tab Giá trị kho + toast + hộp 560 (cost-result-web.js, chốt Live 2026-12-02 PA1); iPhone giữ costing.js.
    case 'cost-result': if (wide) { ({ page, overlay } = webCostResult(v.state)); location = '/warehouse'; break; } page = costResultPage(v.state, v); break;
    case 'cost-versions': {
      // Sheet mở từ thẻ Giá vốn của SCR-003: iPhone trang chi tiết (stock.js), web hộp 900 (stock-detail-web.js) — sheet đè lên.
      const host = v.state === 'empty' ? 'lots' : 'normal';
      const sheet = costVersionsSheet(v.width, v.state, v.state === 'empty' ? 'hộp' : 'gói');
      location = `/warehouse/stock/${v.state === 'empty' ? 'nob' : 'rc'}`;
      // Web: hộp 640 "Bảng so sánh" (stock-detail-web.js webCostVersionsDialog, chốt Live 2026-12-02 PA1) đè lên hộp Chi tiết tồn.
      if (wide) { const d = webStockDetail(host); page = d.page; overlay = d.overlay + webCostVersionsDialog(v.state, byId(v.state === 'empty' ? 'nob' : 'rc')); break; }
      page = stockDetailPage(host, v); overlay = sheet;
      break;
    }
    case 'stock-report': {
      const sheet = { 'period-sheet': 'this', 'period-custom': 'custom', 'period-error': 'custom-error' }[v.state];
      // web ≥ 1024: tab "Báo cáo" của trang Kho (report-web.js, chốt Live 2026-12-02 PA1); iPhone giữ report.js.
      // web: Chọn kỳ là thả xuống dưới nút kỳ (report-web.js periodMenu, chốt Live 2026-12-02 PA1), không sheet.
      if (wide) { page = webReportPage(sheet ? 'this-month' : v.state, { periodMode: sheet || '' }); break; }
      page = stockReportPage(sheet ? 'this-month' : v.state, v);
      if (sheet) overlay = periodSheet(v.width, sheet);
      break;
    }
    // Thẻ kho web: trang toàn màn "‹ Kho · Báo cáo" (stock-card-web.js, chốt Live 2026-12-02 PA1); iPhone giữ report.js.
    case 'stock-card': if (wide) { page = webStockCardPage(v.state); location = '/warehouse/reports/stock/nob'; break; } page = stockCardPage(v.state, v); break;
    // SCR-056 web: hộp 640 trên Thẻ kho (movement-web.js, chốt Live 2026-12-02 PA1); iPhone giữ report.js.
    case 'movement': if (wide) { ({ page, overlay } = webMovementPage(v.state)); location = '/warehouse/reports/stock/nob'; break; } page = movementDetailPage(v.state, v); break;
    // đợt 5 — Nhà cung cấp & lãi gộp (vẽ đúng Flutter)
    case 'programs':
      // P1 web: trang toàn màn "‹ Kho · Giá trị kho" (programs-web.js, chốt Live 2026-12-02 PA1 "Một thẻ bảng"); sheet lọc → danh sách thả xuống. iPhone giữ supplier.js.
      if (wide) { page = webProgramsPage(v.state); location = '/warehouse/supplier-programs'; break; }
      if (v.state === 'supplier-sheet') { page = programListPage('active', v); overlay = programFilterSheet(v.width, 'supplier'); break; }
      if (v.state === 'product-sheet') { page = programListPage('active', v); overlay = programFilterSheet(v.width, 'product'); break; }
      page = programListPage(v.state, v);
      break;
    case 'program-form':
      // P2 web: trang toàn màn, thẻ 720 chia 4 khối (program-form-web.js, chốt Live 2026-12-02 PA1); sheet → thả xuống / hộp. iPhone giữ supplier.js.
      if (wide) { ({ page, overlay } = webProgramFormPage(v.state)); location = '/warehouse/supplier-programs/new'; break; }
      if (v.state === 'product-sheet') { page = programFormPage('rebate', v); overlay = productPickerSheet(v.width); break; }
      if (v.state === 'end-sheet') { page = programFormPage('locked', v); overlay = programEndSheet(v.width, 'Mua 10 tặng 1 Frontline'); break; }
      page = programFormPage(v.state, v);
      break;
    case 'program-detail':
      // P3 web: trang toàn màn hai cột (program-detail-web.js, chốt Live 2026-12-02 PA1); nút ở đầu trang, Kết thúc? là hộp. iPhone giữ supplier.js.
      if (wide) { ({ page, overlay } = webProgramDetailPage(v.state)); location = '/warehouse/supplier-programs/rcv-rebate'; break; }
      if (v.state === 'end-sheet') { page = programDetailPage('tier', v); overlay = programEndSheet(v.width, 'Giảm theo bậc Amox · Minh Dũng'); break; }
      page = programDetailPage(v.state, v);
      break;
    case 'rebate':
      // P4 web: trang toàn màn một cột 960 có dải số (rebate-web.js, chốt Live 2026-12-02 PA2); Xác nhận là hộp. iPhone giữ supplier.js.
      if (wide) { ({ page, overlay } = webRebatePage(v.state)); location = '/warehouse/supplier-programs/av-rebate/rebate'; break; }
      if (v.state === 'confirm-sheet') { page = rebateRecordPage('default', v); overlay = rebateConfirmSheet(v.width); break; }
      page = rebateRecordPage(v.state, v);
      break;
    // P4 kết quả web: không trang — Chi tiết chương trình Đã ghi nhận + toast + hộp 600 (rebate-result-web.js, chốt Live 2026-12-02 PA1); iPhone giữ supplier.js.
    case 'rebate-result': if (wide) { ({ page, overlay } = webRebateResult(v.state)); location = '/warehouse/supplier-programs/av-rebate'; break; } page = rebateResultPage(v.state, v); break;
    // P5 web: hộp Chi tiết tồn đổi nội dung (stock-detail-web.js webSupplierCompare, chốt Live 2026-12-02 PA1); iPhone giữ supplier.js.
    case 'supplier-compare':
      if (wide) { ({ page, overlay } = webSupplierCompare(v.state)); break; }
      page = supplierComparePage(v.state, v);
      break;
    case 'gross-profit':
      // Lãi gộp web: trong tab Báo cáo (profit-web.js, chốt Live 2026-12-02 PA2 "Từ doanh thu đến lãi"); sheet → hộp / thả xuống. iPhone giữ profit.js.
      if (wide) { ({ page, overlay } = webGrossProfitPage(v.state)); location = '/warehouse'; break; }
      if (v.state === 'product-sheet') { page = grossProfitPage('product', v); overlay = grossProfitSheet(v.width); break; }
      if (v.state === 'period-sheet') { page = grossProfitPage('product', v); overlay = periodSheet(v.width, 'last'); break; }
      page = grossProfitPage(v.state, v);
      break;
    case 'supplier-purchase':
      // Nhập hàng theo NCC web: trong tab Báo cáo (supplier-purchase-web.js, chốt Live 2026-12-03 PA2 "Mở tại chỗ"); sheet NCC → bảng sản phẩm mở dưới dòng. iPhone giữ profit.js.
      if (wide) { ({ page, overlay } = webSupplierPurchasePage(v.state)); location = '/warehouse'; break; }
      if (v.state === 'supplier-sheet') { page = supplierPurchasePage('list', v); overlay = supplierPurchaseSheet(v.width); break; }
      page = supplierPurchasePage(v.state, v);
      break;
    default: break;
  }
  // StoreShell._buildLayout (web ≥ 1024): mọi route Kho (không thuộc shellRouteIsUnbounded) bọc VContentWidth 1120 — cả app bar — canh giữa.
  const content = wide ? `<div class="t7-cw">${page}</div>` : page;
  return renderShell({ device: v.device, width: v.width, height: v.height, location, orgName: 'Mosaic Retail Demo', overlay, tabBar: inTab(location) }, content);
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
    root.querySelectorAll('[data-scroll-end]').forEach((el) => { el.scrollTop = el.scrollHeight; });
  }
}
