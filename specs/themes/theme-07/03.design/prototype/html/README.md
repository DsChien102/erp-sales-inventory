# Prototype Theme 7 (Kho & Giá vốn)

Dựng lại ngày 2026-12-01 theo khung chung của Theme 2–5. Prototype viết bằng HTML/CSS/JS thuần (ES module, không cần build), dùng `shared/` chung (token, thanh bên web, thanh dưới iPhone). Nó vẽ **đúng Flutter hiện tại** (`apps/erp/lib/features/inventory`, các plan G5 đã xong), ở cả iPhone 390 và Web 1280. Người dùng sẽ chỉnh bản web từng màn qua Impeccable Live, giống T4/T5: màn nào chốt thì tách thành `app/*-web.js`.

Bản cũ (harness "UI/UX Review" v5.28, không dùng nền chung) đã xoá ngày 2026-12-03 — xem lịch sử git (`html-legacy/`, tới commit e645b5b52). Bản này chỉ lấy dữ liệu mẫu từ bản cũ; chữ, thứ tự và số đo lấy từ Dart.

## Khung (app_router.dart)

| Route | Thanh bên web | Thanh dưới iPhone |
|---|---|---|
| `/warehouse`, `/warehouse/area/:id` | có | có (nhánh "Thêm" của ErpTabScaffold) |
| mọi `/warehouse/*` khác | có (ShellRoute StoreShell) | **không**: ngoài StatefulShellRoute, `renderShell({ tabBar: false })` |

Web: StoreShell bọc mọi trang Kho trong `VContentWidth` 1120 (cả app bar), canh giữa (`.t7-cw` ở `main.js`). `showVAdaptiveSheet` trên iPhone là sheet đáy, trên web là hộp 480. Hộp phủ cả cửa sổ, kể cả thanh bên.

## Đợt

| Đợt | Màn | Trạng thái |
|---|---|---|
| 1 · Hub & Tồn kho | SCR-090 Kho, SCR-091…096 khu vực, SCR-001 Tồn kho & khả dụng, SCR-003 Chi tiết tồn (+ sheet lô, nguồn cập nhật), SCR-062 / 063 Chính sách tồn & cận hạn (+ sheet sửa ngưỡng, lưu thay đổi, thêm sản phẩm, hộp bỏ thay đổi), ngưỡng một sản phẩm | ✅ 63 ca × 2 khổ |
| 2 · Nhận hàng | SCR-007 / 008 / 009 / 084 / 010 / 012 + xem phiếu đã ghi, sheet chọn NCC / sản phẩm / đơn vị, bỏ phiếu, chi tiết dòng (`app/receipt.js`) | 🔄 vẽ đúng Flutter 37 ca × 2 khổ; web chưa thiết kế lại |
| 3 · Kiểm kê | SCR-042 / 043 / 044 / 045 / 047 + sheet chọn phạm vi, xác nhận, hủy phiên, hàng thực tế, mặt hàng khớp (`app/stocktake.js`) | 🔄 vẽ đúng Flutter 38 ca × 2 khổ; web chưa thiết kế lại |
| 4 · Giá vốn & Báo cáo | SCR-072 Giá vốn (+ sheet phương pháp), SCR-074 Chốt kỳ / cập nhật (+ sheet công bố, đối chiếu, theo sản phẩm, chi tiết tính), SCR-077 Kết quả, sheet Lịch sử giá vốn (từ SCR-003) (`app/costing.js`); SCR-055 Báo cáo NXT + thẻ kho, SCR-056 Chi tiết biến động, sheet Chọn kỳ (`app/report.js`) | 🔄 vẽ đúng Flutter 57 ca × 2 khổ; web chưa thiết kế lại (sau này nằm trong tab Giá trị kho / Báo cáo của trang Kho) |
| 5 · Nhà cung cấp & lãi gộp | P1 Chương trình NCC (+ sheet lọc NCC / sản phẩm), P2 Tạo / sửa (+ sheet chọn sản phẩm, kết thúc), P3 Chi tiết (+ Giá vốn dự kiến, Chiết khấu đã ghi nhận), P4 Ghi nhận chiết khấu (+ xác nhận) + kết quả, P5 So sánh NCC (`app/supplier.js`); Lãi gộp (+ sheet sản phẩm), Nhập hàng theo NCC (+ sheet NCC) (`app/profit.js`). Khối "Chương trình ưu đãi" trên chi tiết NCC thuộc trang đối tác Theme 3 — không vẽ ở đây | 🔄 vẽ đúng Flutter 66 ca × 2 khổ; web chưa thiết kế lại |

## Chạy

```bash
# xem chung với các prototype khác: python3 specs/prototype/serve.py → http://127.0.0.1:8760/ (mục lục)
cd specs/themes/theme-07/03.design/prototype/html
python3 tools/serve.py &    # cổng 8777, tắt cache
# trang xem: http://127.0.0.1:8777/   (cột trái chọn ca; iPhone / Web / Cả hai; Từng ca / Cả màn / Sửa trực tiếp)
# một ca trần (URL chụp ảnh): index.html?screen=stock&state=loaded&device=web
node --test                 # hàm thuần đối chiếu Dart + mọi ca vẽ được
node tools/capture.mjs      # mọi ca × 2 khổ → tools/proto-final/{iphone,web}/<màn>__<ca>.png (không vào git)
```

## Tệp

| Tệp | Vai trò |
|---|---|
| `app/cases.js` | Nhóm (đợt), màn, ca, kèm điều cần nhìn của từng ca |
| `app/ds.js` | Widget DS chép từ `theme-05/app/ds.js` (đổi `t5-` → `t7-`). Phần thêm cho Kho ở cuối tệp: `listRow` (VListRow), `quickAction`, `table` (VTable / K7Table), `stockRow`, `kvRow` / `kvGroup`, `editCell` (K7EditCell), `inventoryFooter`, `bottomBarBox`, `invLoading` / `invEmpty` / `invDenied` / `invStale` / `invLocked`, `filterChips` (K7FilterChips), `dotBadge`, `confirmDialog` |
| `app/data.js` | Sản phẩm mẫu, luật chỉ báo tồn (`stock_indicator_rules.dart`), lọc / sắp xếp (`stock_list_rules.dart`), định dạng số lượng và mốc giờ, tóm tắt Hub, chính sách |
| `app/hub.js` | SCR-090 + trang khu vực |
| `app/stock.js` | SCR-001 + SCR-003 + sheet lô / nguồn; `invPage` (khung trang Kho không dùng VPageScaffold). Sheet "Lịch sử giá vốn" ở `app/costing.js` (ca `cost-versions`) |
| `app/costing.js` | Đợt 4 Giá vốn: hàm thuần `costing_rules.dart` (`signedMoney`, `moneyWithSpace`, `runStatus`, `blockerView`…), lần tính mẫu 11/2026 cân bằng, 072 / 074 / 077 + sheet, sheet Lịch sử giá vốn |
| `app/report.js` | Đợt 4 Báo cáo: `movementLabel`, `signedQty`, kỳ báo cáo; `periodBar` + `periodSheet` (đợt 5 dùng lại); 055 NXT, thẻ kho, 056 |
| `app/supplier.js` | Đợt 5 Chương trình NCC: `formatProgramQuantity`, `formatPercent`, `programSummary`, `parseMoneyInput`; mẫu 6 chương trình (mỗi NCC tối đa một đang chạy / đạt mốc), phân bổ chiết khấu P4 |
| `app/profit.js` | Đợt 5 báo cáo: `marginText`, `unitCostText`, `rebateText`; lãi gộp tháng 11/2026 (khớp lần tính đợt 4), nhập theo NCC |
| `app/policy.js` | SCR-062 / 063 + sheet + trang ngưỡng một sản phẩm; `thresholdRowError` |
| `styles/t7.css` | DS chép từ `t5.css`, phần Kho ở cuối |
| `tools/capture.mjs` | Chụp ảnh. Không dùng `--virtual-time-budget` vì Chrome bị treo khi trang có kết nối mở; mở Chrome, chờ có ảnh rồi tắt |
