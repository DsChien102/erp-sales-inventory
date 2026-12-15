# T7-F4 Nhận hàng: danh sách (SCR-007) + phiếu đã ghi (SCR-011) + kết quả (SCR-012) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-14, D1 dựng PDF + D2 sheet dòng theo đề xuất, kể cả các mục "Mặc định Claude chọn" / "sửa kèm") | Làm ✅ | Review ✅ (2026-12-14, lượt 2; chờ người dùng chạy `db_check.sh`)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06": phiếu An Việt, PN-261201-01 nội dung riêng, "Xem phiếu" từ kết quả mở phiếu vừa ghi, hàng không theo lô không tính lô); [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F2](T7-F2-chi-tiet-ton.md) "Thay đổi so với Thiết kế chung" (`InventorySubroutePage`); [T7-F3](T7-F3-chinh-sach-ton.md) "Thay đổi so với T7-F2 Q1" (hộp chồng hộp vẫn vẽ hộp dưới) — áp nguyên.
> **Phụ thuộc:** làm sau F1, F2, F3 (dùng `WarehouseTabPage`, `WarehouseWebFrame`, `WarehouseTab.receipts`, `WarehouseWebSearchField`, `InventorySubroutePage` có luật hộp chồng hộp, `kInventoryDialogShadow`, mẫu `t7f1_samples.dart`, `inventory_router_harness.dart`). 2026-12-14 cả ba đã làm + review.
> **Không thuộc F4:** các bước lập phiếu SCR-008 → 009 → 084 → 010 (F5). F4 **không** sửa `ReceiptReviewPage.onSuccess` (`go('/warehouse/receipts/<id>/result', extra: result)` giữ nguyên) — chỉ đổi thứ route `:id/result` dựng ra.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) có tab **Nhận hàng** trong khung Kho: thẻ chia hai — cột trái 240 "Nhà cung cấp" (Tất cả NCC + từng NCC kèm số phiếu, bấm để lọc), phải ô tìm + nút duy nhất "+ Lập phiếu nhận" + bảng Số phiếu · Ngày nhận · Dòng / Lô · Người nhận · Tổng giá gốc · ›; bấm dòng mở **hộp 960 "tờ phiếu như hoá đơn"** chỉ đọc; ghi phiếu xong (F5) về tab, phiếu mới đầu bảng nền xanh nhạt, **toast giữa phía trên**, mở sẵn hộp phiếu vừa ghi (dải "Chương trình đạt mốc" nếu có, chân In phiếu | Xem tồn kho · Nhận tiếp). iPhone có **sổ nhận hàng** (app bar + nút tròn "+", ô tìm, danh sách ô ngày), **phiếu đã ghi "Tóm tắt trước"** (thẻ tổng, dải chi phí, nhóm Hàng nhận, Thông tin phiếu, In phiếu | Chia sẻ) và **màn "Đã nhận hàng"** đóng bằng × — đúng prototype Theme 7 đã chốt. Sửa ba lỗi backend / logic làm màn hiện sai số (mục "Bằng chứng").

**Architecture:** Route `/warehouse/receipts` dùng `WarehouseTabPage`; `ReceiptListPage` giữ `ReceiptListCubit`, rẽ `warehouseUsesWebLayout` → `WarehouseWebFrame(active: WarehouseTab.receipts, child: ReceiptListWide)` / `ReceiptListNarrow`. Route con `:id` và `:id/result` dùng `InventorySubroutePage(maxWidth: 960)` — khổ rộng là hộp trên tab (mở bằng `go` → tab + hộp; `push` từ hộp Chi tiết tồn F2 → hộp 960 chồng trên hộp 900), khổ hẹp là trang. Cubit danh sách tải **toàn bộ** phiếu một lần (lọc NCC ở client để có số phiếu từng NCC) và tự làm mới khi repository báo vừa ghi phiếu. Hộp kết quả lấy tờ phiếu bằng `get_goods_receipt`, lấy "tồn trước → sau" / chương trình đạt mốc từ `extra` (`RecordReceiptResult`). Toast kết quả web vẽ ở Overlay gốc (trên hộp).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration; `pdf` + `printing` (đã có trong `pubspec.yaml`) nếu D1 duyệt.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{receipt-web.js (webReceiptListPage), receipt-view-web.js (webReceiptResult, webReceiptDetail, paper), receipt.js (SUPPLIERS, RECEIPTS, DETAIL_LINES, DETAIL_COST, LINE_SETS.done, offerText, costBreakdown, mobileReceiptList, shortSupplier), receipt-mobile.js (mReceiptResult, mReceiptDetail, khung page/sec), main.js:104-126}`, `styles/t7.css`. **Không** dựng theo `receiptListPage` nhánh ≥ 1024 (`recordTable`, dropdown, nút nổi), `receiptResultPage` (K4ResultPage), `receiptDetailPage` (thẻ khoá–giá trị) — đó là app cũ; không theo các câu "Flutter: …" trong `cases.js`.

## Bằng chứng (đọc 2026-12-14)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `20261114001_inventory_goods_receipts.sql:810-850` `list_goods_receipts` | Không trả `lot_count`, `created_by_name`, `supplier_is_system`; `ReceiptListRow.fromJson` đọc thiếu → `0` / `''` / `false` | Cột "Dòng / Lô" luôn "n / 0", "Người nhận" trống (web + iPhone); golden khớp nhờ fake nhưng app thật sai |
| B2 | cùng tệp `:406-414` `record_goods_receipt` | `v_lot_count := v_lot_count + 1` cho **mọi** phần tử `lots`, kể cả sản phẩm `tracking_mode = 'none'` (luôn có đúng 1 phần tử không mã lô) | Trái rà luồng "hàng không theo lô không tính lô": phiếu Nobivac 2 lô + Amox + Tylosin 1 lô ra "3 / 4" thay vì "3 / 3" (`lot_count` lưu trong `goods_receipts`, cả `get_goods_receipt` lẫn kết quả ghi đều sai) |
| B3 | `:877-879` `get_goods_receipt` + `logic/goods_receipt/receipt_detail_cubit.dart:23` | SQL ném `CONTEXT_INVALID` khi không thấy phiếu; cubit chỉ bắt `NOT_FOUND` / `RECEIPT_NOT_FOUND` | Ca "Không tìm thấy phiếu nhận hàng." không bao giờ hiện — luôn ra "lỗi tải" + "Thử lại" vô ích. Mẫu đúng: `logic/supplier_program/program_detail_cubit.dart:45` |
| B4 | `goods_receipt_lines` (`:50-62`, `:593-596`) | `paid_qty`, `free_qty`, `goods_receipt_lots.quantity` theo **đơn vị nhập** (`unit_name`); `landed_unit_cost` = giá gốc / (tổng SL × hệ số) = theo **đơn vị cơ sở** (`base_uom`) | SL nhận / lô hiện "<n> <unit_name>", đơn giá gốc hiện "/ <base_uom>" (Q9). Mẫu prototype đơn vị nhập = cơ sở nên không thấy khác |
| B5 | `partner.partners` (`20260714001_partner_v2_schema.sql:96-112`) | Không có cột mã NCC; `get_goods_receipt_form_options` cũng không trả mã | Đầu tờ phiếu web không có dòng "NCC-0012" (Q9 — lệch có chủ đích) |
| B6 | `VToast.show` (`packages/c45_design_system/.../v_toast.dart:26-48`) | `SnackBar` nổi trong `ScaffoldMessenger` của StoreShell; hộp `InventorySubroutePage` vẽ ở Overlay gốc (`OverlayPortal.targetsRootOverlay`) | Toast kết quả web sẽ bị hộp + nền chắn che ⇒ cần toast ở Overlay gốc (Q12) |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **"In phiếu" (web, iPhone) và "Chia sẻ" (iPhone)** — feature Kho chưa có PDF; không được import `features/sales/presentation/support/*` (SCOPE 3.1) | Dựng PDF phiếu nhận A4 trong Kho: `presentation/goods_receipt/receipt_pdf.dart` (sinh bằng gói `pdf`, nội dung = tờ phiếu Q9: đầu phiếu, bảng, khối tổng) + `receipt_pdf_runner.dart` (chép khuôn `sales_pdf_runner.dart` 47 dòng: chờ 250 ms, `Printing.layoutPdf` / `Printing.sharePdf` có `bounds`). Web "In phiếu" → `layoutPdf`; iPhone "In phiếu" → `layoutPdf`, "Chia sẻ" → `sharePdf` (tên tệp `<số phiếu>.pdf`). Phông chữ: dùng lại cách nạp phông của Sales nếu nằm ở `core/` (grep `PdfGoogleFonts\|pw.Font.ttf` trước); nằm ở `sales/` thì chép phần nạp phông vào Kho. Task 8 | Nút hiện nhưng mờ (`onPressed: null`) + tooltip "Chưa hỗ trợ in phiếu" — bỏ Task 8 |
| D2 | **Dòng hàng iPhone có ›** (prototype vẽ `role="button"` nhưng không có ca nào mở gì) | Chạm dòng → sheet **"Chi tiết dòng hàng"** (Q15) — không có sheet thì iPhone không xem được mã lô / HSD / phân bổ của phiếu | Bỏ › và không cho chạm |

---

## Global Constraints

Áp nguyên Global Constraints của T7-F1, phần thêm của T7-F2, T7-F3 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, `<b>` không rule = w700, số mono `VTypography` mono + `tabularFigures`, `VAppBar` có `subtitle`, ranh giới feature, SQL sửa thẳng migration gốc + **người dùng tự chạy** `tools/db_check.sh`, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh, `kInventoryDialogShadow` = e4). Thêm:

- Token tra 2026-12-14 (`specs/prototype/shared/tokens.css`, `t7.css`): `surface-warning` = `warningBg`; `border-warning` / `text-warning` = `warning`; `surface-success` = `successBg`; `text-success` = `success`; `text-info` = `info`; `text-brand` = `textBrand`; `surface-brand` = `surfaceBrand`; `border-strong` = `borderStrong`; `surface-toast` = `toastSurface`; `icon-muted` = `textMuted`; `neutral-150` = `VColors.neutral150`; `surface-canvas` = `background`; `action-on-primary` = `surface`.
- `--sh-fs-xs` 12 · `--sh-fs-sm` 13 · `--sh-fs-md` 14 (`specs/prototype/shared/shell.css:7`).
- Tiền: `MoneyFormatter` (`core/formatting/money_formatter.dart`) — "9.845.000 đ" (dấu chấm nghìn, "đ" cách một). Số trong bảng tờ phiếu **không** có "đ" (như prototype `g()`); khối tổng + iPhone có "đ".
- Không đổi chữ ký RPC (chỉ thêm khoá trả về). Không sửa `core/router/app_router.dart` (hồ sơ NCC Theme 3 vẫn `push('/warehouse/receipts?supplier_id=…')` và `push('/warehouse/receipts/<id>')` — phải chạy đúng với route mới).

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **SQL `list_goods_receipts`** (sửa thẳng `20261114001_inventory_goods_receipts.sql:830-842`): thêm `'lot_count', r.lot_count`, `'created_by_name', coalesce(iam._member_display_name(r.created_by), '')`, `'supplier_is_system', coalesce(p.is_system, false)`. Giữ `order by r.created_at desc`, `limit`, quyền `inventory.read`. Model đã đọc ba khoá này — không đổi | B1 |
| Q2 | **SQL đếm lô** (`record_goods_receipt` `:406-414`): chuyển `v_lot_count := v_lot_count + 1` vào nhánh `elsif v_prod.tracking_mode = 'lot'` (`catalog.products.tracking_mode` chỉ có `'none'` / `'lot'` — `20260709001_catalog_guided_create.sql:66`) — hàng không theo lô **không** tính lô. Dữ liệu Dev cũ giữ số sai tới lần reset Dev (PLAN.md: còn việc "reset Dev") — **không** viết migration sửa dữ liệu. **Sửa kèm** (memory "thay-loi-bao-va-sua-luon") | B2, rà luồng 2026-12-06 |
| Q3 | **Không tìm thấy phiếu** (`ReceiptDetailCubit.load`): bắt `appEx.code == InventoryErrorCode.contextInvalid \|\| appEx.code == AppErrorCode.notFound` → `notFound` (như `program_detail_cubit.dart:45`); id không phải uuid (`RegExp(r'^[0-9a-f]{8}-([0-9a-f]{4}-){3}[0-9a-f]{12}$', caseSensitive: false)`) → `notFound` **không** gọi RPC (Postgres ném lỗi ép kiểu thành "lỗi tải"). Thêm `retry()` = `load(lastId)`. **Sửa kèm** | B3 |
| Q4 | **Model / hàm thuần** (`logic/goods_receipt/receipt_view.dart`, mới): `String receiptDateLabel(String iso)` "2026-12-01" → "01/12/2026" (sai dạng → trả nguyên chuỗi); `({String day, String month}) receiptDateBox(String iso)` → ("01", "Th12") (`Th${month}` không đệm 0 — `receipt.js:154`); `String shortSupplierName(String s)` = `s.replaceFirst(RegExp(r'^Công ty (TNHH\|CP) '), '').replaceFirst(RegExp(r'^Đại lý '), '')` (nguyên văn `receipt.js:138`); `String receiptLotsLabel(int lines, int lots)` → "3 dòng · 2 lô" / "1 dòng · không theo lô" (lots 0); `String receiptOfferText(ReceiptDetailLine l)` = các phần theo thứ tự `offerText` (`receipt.js:60`): `tierDiscountPercent > 0` → "Giảm <pct>%" (pct `formatQuantity`), `freeQty > 0` → "tặng <free> <unitName>", `programKind == volumeRebate` → "Tính vào <programName>"; nối " · "; rỗng → `null`; `String signedAmount(int v, String sign)` → `v == 0 ? '0' : '$sign${MoneyFormatter.formatMinorPlain(v)}'` (**sửa kèm**: prototype in "−0" khi chiết khấu 0 — ảnh `receipt-detail__loaded-1280`; Flutter in "0"). `ReceiptDetailLot` thêm `final String? expiryPrecision` (đọc `expiry_precision` — SQL đã trả) và getter `String? expiryLabel` (DAY → "dd/MM/yyyy", MONTH → "MM/yyyy", YEAR → "yyyy" — dùng lại `LotDate.format()` ở `data/models/lot_date.dart` bằng cách dựng `LotDate` từ chuỗi + độ chính xác). `ReceiptDetailLine` thêm getter `double get receivedQty => paidQty + freeQty`, `bool get isLotTracked => lots.any((x) => x.lotCode != null && x.lotCode!.isNotEmpty)`. `ReceiptDetail` thêm `int get lotCount` = tổng `lots` của dòng `isLotTracked` (iPhone thẻ đầu đếm lại từ dòng — không tin `header.lotCount` của dữ liệu Dev cũ) | `receipt.js:60, 138, 154`; B2, B4 |
| Q5 | **Route tab** (`goods_receipt_routes.dart`): `GoRoute('/warehouse/receipts', name: 'warehouse.receipts')` đổi `builder` → `pageBuilder: (c, s) => WarehouseTabPage(key: s.pageKey, name: s.name, child: BlocProvider(create: (_) => ReceiptListCubit(repository: resolveRepo(c), initialSupplierId: s.uri.queryParameters['supplier_id'])..load(), child: const ReceiptListPage()))`. `ReceiptListPage` (viết lại) rẽ `warehouseUsesWebLayout(MediaQuery.sizeOf(context))` → `WarehouseWebFrame(active: WarehouseTab.receipts, child: ReceiptListWide())` / `ReceiptListNarrow()`; ô tìm + controller ở `State` của `ReceiptListPage` (đổi khổ không mất chữ). Nhánh `ShellRoute` lập phiếu (`new/…`) giữ nguyên — F5 | F1 Q2 |
| Q6 | **Route `:id`** (tên `warehouse.receipts.detail`): `pageBuilder: (c, s) => InventorySubroutePage<void>(key: s.pageKey, name: s.name, maxWidth: 960, background: c.vColors.background, child: ReceiptDetailPage(receiptId: id, initialNo: s.extra is String ? s.extra as String : null))` (`.t7sd-dialog` nền canvas, đầu / chân tự vẽ `surface` — `t7.css:672-683`). `ReceiptDetailPage` tạo `ReceiptDetailCubit(..)..load(id)`, rẽ `InventorySubrouteScope.maybeOf(context)?.isDialog == true` → `ReceiptDetailDialog` / `ReceiptDetailNarrow`. Đường mở: bảng tab (`push`, `extra: receiptNo`) → hộp trên tab; hồ sơ NCC (`app_router.dart:696`, `push` không extra) → hộp trên trang NCC; hộp Chi tiết tồn F2 (`stock_detail_page.dart:144`) → hộp 960 chồng trên hộp 900 (luật F3); Chi tiết biến động F11 (`reports_models.dart:381`) — giữ | F2 Q1, F3 "Thay đổi so với F2 Q1" |
| Q7 | **Route `:id/result`** (tên `warehouse.receipts.result`): `redirect`: `state.extra is! RecordReceiptResult` → `'/warehouse/receipts/<id>'` (tải lại trang / mở thẳng URL mất `extra` ⇒ xem phiếu thường; bỏ `FutureBuilder` dựng kết quả giả của bản cũ). Có `extra`: `pageBuilder` → `InventorySubroutePage<void>(maxWidth: 960, background: canvas, topInset: 56, child: ReceiptResultPage(result: extra))` — khổ rộng `ReceiptResultDialog`, khổ hẹp `ReceiptResultNarrow`. **Thêm tham số `double? topInset` cho `InventorySubroutePage`** (mặc định `null` = canh giữa như cũ): có giá trị → hộp canh **trên**, lề trên `topInset`, `maxHeight = cao màn − topInset − 32` (`.t7rd--result { margin-top: 56px; max-height: calc(100% - 88px) }`, `t7.css:1305`) — chừa chỗ cho toast. **Mặc định Claude chọn** | `receipt-view-web.js:2-5`, `main.js:125` |
| Q8 | **Cubit danh sách** (`ReceiptListCubit` viết lại): `load()` gọi `list(limit: 200)` **không** truyền `supplierId` (lọc ở client để đếm số phiếu từng NCC); bỏ `formOptions()` khỏi đường tải thường. State: `status` (`loading`/`ready`/`empty`/`loadError`), `all`, `supplierId`, `query`, `supplierNameFallback` (tên NCC khi `supplierId` không có trong `all` — chỉ khi đó gọi `formOptions()` một lần để lấy tên; lỗi → `null`). Getter: `suppliers` = NCC xuất hiện trong `all` theo **thứ tự lần đầu gặp** (danh sách đã mới nhất trước — khớp prototype An Việt, Minh Dũng, Phương Nam, Mua lẻ) kèm số phiếu; `supplierId` ngoài danh sách → thêm cuối với số 0; `visible` = lọc NCC + tìm (số phiếu, chứng từ, tên NCC — `VTextNormalizer.normalizeForSearch`, giữ hành vi cũ); `selectedSupplierName`. `setSupplier(String?)` **không** tải lại (chỉ lọc). `refreshKeepingView()` tải lại không phát `loading`, giữ lọc / tìm; lỗi → giữ dữ liệu cũ. **Tự làm mới khi vừa ghi phiếu:** `GoodsReceiptRepository` thêm `Stream<String> get recorded` (`StreamController<String>.broadcast()`, `record()` thành công → `add(result.receiptId)`; bỏ `const` ở constructor — chỉ định nghĩa dùng `const`); cubit nghe trong constructor → `refreshKeepingView()`; `close()` huỷ đăng ký. Repo đăng ký `registerLazySingleton` (`core/di/injection.dart:106`) ⇒ cubit danh sách và `ReceiptDraftCubit` (F5) cùng một instance — stream tới được. Mọi fake `extends Fake implements GoodsReceiptRepository` (7 tệp test + `inventory_router_harness.dart:101`, `test/features/partner/support/partner_router_harness.dart:50`, `partner_detail_golden_test.dart:285`) phải thêm `Stream<String> get recorded => const Stream.empty();` (không thì `Fake` ném khi cubit đăng ký) — sửa các tệp support / partner chỉ thêm getter này. **Giới hạn biết trước:** RPC chặn 200 phiếu ⇒ quá 200 phiếu thì số theo NCC và "Hiển thị n / N" chỉ tính 200 phiếu mới nhất (đủ cho demo, không sửa). Lý do: `go('/warehouse/receipts/<id>/result')` từ `/warehouse/receipts/new/review` **giữ nguyên** trang tab (cùng `pageKey`) nên cubit không tạo lại — không có luồng này phiếu mới không lên đầu bảng | `receipt-web.js:15-19`; bẫy route |
| Q9 | **Tờ phiếu web `ReceiptPaper`** (`presentation/goods_receipt/receipt_paper.dart`, dùng chung hộp phiếu + hộp kết quả) ← `paper()` (`receipt-view-web.js:30-40`), `.t7ln4-paper.t7rd-paper` nền `surface` viền 1 `borderDefault` bo 12 đệm 20/24. **Đầu `.t7ln4-top`** `Row(spaceBetween, khe 24)` đệm dưới 16 vạch dưới **2 `textPrimary`**: trái tên NCC 18/26 w700 (B5: không dòng mã NCC — lệch có chủ đích); phải lưới `.t7rd-paper dl` 4 cột (nhãn, giá trị, nhãn, giá trị) khe dọc 2 ngang 16, 13: nhãn `textSecondary` w400, giá trị w600 `textPrimary` canh phải: hàng 1 "Số phiếu" mono · "Số chứng từ" mono (null → "—"); hàng 2 "Ngày nhập" mono · "Kho" (`warehouseName`); hàng 3 "Người nhận" (dựng bằng `Table` 4 cột `IntrinsicColumnWidth`). **Bảng `.t7ln4-t.t7rv-t`** lề trên 8: đầu đệm 10/8, 12 w700 `textSecondary`, vạch dưới 1 `borderStrong`: "Hàng hoá · Lô" · "SL nhận" · "Giá mua" · "Chi phí" · "Chiết khấu" · "Giá gốc" · "Đơn giá gốc" (6 cột sau canh phải). Dòng đệm 12/8, 13 `textPrimary`, canh trên, vạch dưới **gạch đứt** 1 `borderDefault` (`CustomPaint`, nét 3 khe 3 — đo ảnh, lệch ghi Kết quả), không rê / không bấm. Độ rộng đo ảnh `receipt-result__reached-1280` (nội dung 864): "Hàng hoá · Lô" `Expanded`, SL nhận 66, Giá mua 96, Chi phí 80, Chiết khấu 82, Giá gốc 96, Đơn giá gốc 89 — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả. Ô 1: tên w600 · dòng nhỏ 12 `textSecondary` "<mã>" + (có ưu đãi) " · " + `receiptOfferText` 12/18 w600 `info` (`.t7ln-offer`) · mỗi lô `.t7rv-lot` 12/18 w400 `textSecondary` lề trên 2: "<mã mono> · HSD <HSD mono> · <SL mono> <unitName>" (HSD null → bỏ " · HSD …"); không theo lô → "Không theo lô". SL nhận: mono "<receivedQty> <unitName>" + (tặng > 0) dòng nhỏ 12 "gồm <free> tặng". Giá mua: mono `purchaseAmountVnd` (không "đ"). Chi phí: `signedAmount(allocatedFreightVnd, '+')`. Chiết khấu: `signedAmount(allocatedDiscountVnd, '−')` màu `success` (`.t7rv-minus`; giá trị 0 vẫn `success`). Giá gốc: mono w700 `landedAmountVnd`. Đơn giá gốc: mono `landedUnitCost.round()` + dòng nhỏ 12 "/ <baseUom>" (B4). **Khối tổng `.t7ln4-tot.t7rd-tot`** rộng 320 canh phải, lề trên 12, khe 6: dòng 13 `textSecondary` + số mono w600 `textPrimary`: "Giá mua" "<purchaseTotal> đ" · "Chi phí thu mua" `signedAmount(freight,'+')` + " đ" · "Chiết khấu thương mại" `signedAmount(discount,'−')` + " đ" · dòng tổng đệm trên 8 vạch trên **2 `textPrimary`**: "Tổng giá gốc" 13 `textPrimary` + số mono **18 w700** (`.t7ln4-tot .is-total b`, `t7.css:1251`). Ảnh 1280 (`.t7rd-paper .t7rv-bottom`) khối tổng nằm ngay dưới bảng, bên phải | `receipt-view-web.js:30-40`, `t7.css:1224, 1232-1251, 1287-1288, 1301-1302` |
| Q10 | **Hộp phiếu web `ReceiptDetailDialog`** ← `webReceiptDetail` + `.t7sd-dialog`: `Column(min)`: **đầu** `.t7sd-dialog__h` nền `surface` đệm `24/20/24/16` vạch dưới 1, `Row(crossStart, spaceBetween, khe 12)`: tiêu đề "Phiếu nhận " + số phiếu mono 22/30 w700 (`.t7sd-title h2`) + phụ 14/20 w400 `textSecondary` "<NCC> · <số chứng từ mono> · <ngày>" (chứng từ null → bỏ đoạn giữa) \| `IconButton` 40 `VIcons.close` 20 tooltip "Đóng" → `maybePop`. **Thân** `.t7sd-dialog__b` `Flexible(SingleChildScrollView(padding 20/24, Column(stretch, khe 16)))` nền canvas: `ReceiptPaper`. **Chân** `.t7sd-dialog__f` nền `surface` vạch trên 1 đệm 14/24 `Row(khe 8)`: `VButton.tertiary` "In phiếu" (D1; mờ khi chưa `ready`) · `Spacer` · `VButton.secondary` "Đóng" → `maybePop`. Ca khác (cùng tiêu đề "Phiếu nhận <initialNo>"; không có `initialNo` → "Phiếu nhận hàng", không phụ đề): **đang tải** thân hai khung xương cao 120 và 220 bo 12 khe 16; **không tìm thấy** `.t7sd-center` (đệm 40/16, khe 6, giữa): ô icon 36 bo 8 nền `surfaceBrand` `VIcons.inbox` 20 `primary` · "Không tìm thấy phiếu nhận hàng." 16/24 w700 · "Phiếu có thể đã bị xoá hoặc đường dẫn không đúng." 14/20 w400 `textSecondary` lề dưới 10; **lỗi** ô icon nền `dangerBg` `VIcons.error` `danger` · "Đã có lỗi xảy ra khi tải phiếu nhận." · "Kiểm tra kết nối rồi thử lại." · `VButton.secondary` "Thử lại" → `retry()`. Bóng / bo / nền chắn do `InventorySubroutePage` (bo 16, e4) | `receipt-view-web.js:22-27, 56-69`, `t7.css:649-650, 672-686` |
| Q11 | **Web — tab Nhận hàng `ReceiptListWide`** ← `webReceiptListPage`. **Thẻ chia hai** `.t7hw-card.t7rl-split` (nền `surface`, viền 1 bo 12 cắt góc): `Row(crossStretch)` — trái `.t7rl-side` rộng 240 đệm 12/8 khe 2 vạch phải 1 `borderDefault`: tiêu đề "Nhà cung cấp" 12/18 w700 `textSecondary` lề `4/8/8/8`; mục (`InkWell` bo 8, cao ≥ 40, đệm 8, `Row(khe 8)`): tên `Expanded` 13/18 w600 `textSecondary` (xuống dòng được — ảnh "Công ty CP Dược thú y / Phương Nam") + số 12 w400 `textMuted`; rê: nền `background` chữ `textPrimary`; chọn: nền `surfaceBrand` chữ + số `textBrand`, `Semantics(selected: true)`; mục đầu "Tất cả NCC" + `all.length`, rồi Q8 `suppliers`. `Key('receipt_supplier_all')`, `Key('receipt_supplier_<id>')`. Phải `.t7rl-main` `Expanded`: hàng công cụ `.t7k-tool` (đệm 12/16, `Row(spaceBetween, khe 16)`): `WarehouseWebSearchField(width: 380, hint: 'Tìm theo số phiếu, chứng từ, NCC...')` (F3 — đã cao 40, `warehouse_web_search_field.dart:32`; phím "/" focus; có chữ → nút × "Xóa tìm kiếm") · `VButton.primary` icon `VIcons.plus` 18 "Lập phiếu nhận" → `context.push('/warehouse/receipts/new')`. **Bảng** `.t7sw-table.t7sw-table--click.t7rl-table` (tự dựng `Row` như F1 Q20): đầu 40 nền `background` vạch trên + dưới, 12/18 w700 `textSecondary`: "Số phiếu" · "Ngày nhận" · "Dòng / Lô" (phải) · "Người nhận" · "Tổng giá gốc" (phải) · (›); dòng cao 56 đệm 8/12 (ô đầu trái 16) vạch dưới; rê nền `background`; con trỏ tay; Enter / Space mở. Ô: `.t7rl-no` số phiếu mono 14 **w600** + tên NCC 12/16 w400 `textSecondary`; ngày mono 14 w400 (`receiptDateLabel`); "Dòng / Lô" mono "<lines> / <lots>"; người nhận 14 w400; tổng mono **w700** "<x> đ"; › `chevronRight` 18 `textMuted` cột 38. Độ rộng đo ảnh `receipts__loaded-1280` (bảng 814): Số phiếu `Expanded`, Ngày nhận 125, Dòng / Lô 100, Người nhận 140, Tổng giá gốc 132, › 38 — **Mặc định Claude chọn**, lệch ≤ 12 px ghi Kết quả. **Dòng đang mở** (id lấy từ `GoRouter.of(context).routerDelegate.currentConfiguration.uri` khớp `^/warehouse/receipts/<id>(/result)?$`, bỏ `new`) nền `surfaceBrand` (= `.t7rd-new` của ca kết quả và dòng đang xem). Bấm dòng → `context.push('/warehouse/receipts/<id>', extra: receiptNo)`. `Key('receipt_row_<id>')`. **Chân** `.t7sw-foot` đệm 12/16 13 w400 `textSecondary` "Hiển thị <visible> / <all> phiếu nhận". **Không ra dòng** (tìm / lọc) → dưới hàng công cụ `.t7sw-none` (vạch trên, đệm 48/16, giữa, khe 4): "Không tìm thấy phiếu nhận phù hợp." 16/24 w700 · (dòng phụ trống, lề dưới 12 — `<span></span>`) · `VButton.secondary` "Xóa tìm kiếm và bộ lọc" → xoá ô tìm + `setSupplier(null)` | `receipt-web.js:1-43`, `t7.css:536-539, 608-632, 1058, 1070-1084` |
| Q12 | **Web — ca kết quả `ReceiptResultDialog`** ← `webReceiptResult`: như Q10 với: tiêu đề "Phiếu nhận <receiptNo>" + phụ từ `result` (`supplierName` · `supplierDocNo` · `receiptDateLabel(businessDate)`) ngay khung đầu (không chờ tải); thân: mỗi `reachedPrograms` một dải `.t7rd-reached` (viền 1 `warning`, bo 12, nền `warningBg`, đệm 12/16, `Row(khe 12)`: `VIcons.warning` 20 `warning` · `Expanded(Column)` "Chương trình đạt mốc" 13 **w700** `warning` + "<tên> — có thể ghi nhận chiết khấu." 13 w400 `textPrimary` · `VButton.secondary.small` "Xem chương trình" → `context.push('/warehouse/supplier-programs/<programId>')`) rồi `ReceiptPaper` (dữ liệu từ `ReceiptDetailCubit.load(result.receiptId)`; đang tải → khung xương như Q10; lỗi → `.t7sd-center` lỗi + "Thử lại"); chân: "In phiếu" `tertiary` · `Spacer` · "Xem tồn kho" `secondary` → `context.go('/warehouse/stock')` · "Nhận tiếp" `primary` → `context.go('/warehouse/receipts/new')`. × / Esc / nền chắn → `maybePop` (về `/warehouse/receipts`). **Toast** `showInventoryTopToast(context, message: 'Đã ghi nhận phiếu <receiptNo> · tồn kho đã tăng')` (`presentation/patterns/inventory_top_toast.dart`, mới): `OverlayEntry` chèn vào `Overlay.of(context, rootOverlay: true)` **sau** khi hộp đã vẽ (`addPostFrameCallback`) ⇒ nằm trên hộp + nền chắn; `Positioned(top: 12, left/right canh giữa)` rộng 580; nội dung widget `VToast(title: '', message: …, type: success, onClose: remove)` (kiểm `VToast` vẽ được tiêu đề rỗng — không thì dùng `title: message, message: ''`, ghi Kết quả); tự gỡ sau 4 s; gỡ khi route kết quả bị pop. Hiện **một lần** cho mỗi route (cờ trong `State` của `ReceiptResultPage`; đổi khổ không hiện lại; khổ hẹp không toast). `ScaffoldMessenger`/`VToast.show` không dùng được ở đây (B6). **Mặc định Claude chọn** | `receipt-view-web.js:42-53`, `t7.css:203-210, 1300-1309` |
| Q13 | **iPhone — sổ nhận hàng `ReceiptListNarrow`** ← `mobileReceiptList` (`.t7rcm`): `Scaffold(background)`; `VAppBar(title 'Phiếu nhận hàng', subtitle: supplierId != null ? 'Nhà cung cấp: <selectedSupplierName ?? supplierNameFallback ?? ''>' : null, leading ← tooltip 'Quay về Kho' (pop được → `pop`, không → `go('/warehouse')`), actions: nút tròn 40 nền `primary` icon `VIcons.plus` 22 `surface` lề phải 4, tooltip / semantics "Nhận hàng" → `push('/warehouse/receipts/new')`)`. **Dải công cụ** `.t7rcm-tools` nền `surface` vạch dưới 1 đệm 12/16: ô tìm `.t7rcm-search` cao 40 đệm `0/2/0/12` bo 10 nền `VColors.neutral150` viền 1 trong suốt (focus: viền `primary` nền `surface`), `VIcons.search` 18 `textSecondary` khe 8, `TextField` 14/20 w500 `textPrimary` gợi ý "Số phiếu, chứng từ, nhà cung cấp" `textMuted`; có chữ → nút × 36 icon 18 `textSecondary` "Xóa tìm kiếm". **Không** có bộ lọc NCC (chỉ qua `?supplier_id=`). Thân cuộn đệm dưới 32: câu `.t7rcm-cap` "<n> phiếu · mới nhất trước" 12/16 w400 `textSecondary` lề `14/16/8/16`; danh sách `.t7rcm-list` nền `surface` vạch trên + dưới 1; dòng `InkWell` đệm 12/16 `Row(crossStart, khe 12)`, vạch giữa dòng lùi trái 68: ô ngày `.t7rcm-date` rộng 40 đệm 4/0 bo 8 nền `VColors.neutral150` `Column(center)`: ngày mono 17/20 w700 + "Th<m>" 11/14 w600 `textSecondary`; giữa `Expanded(Column(khe 1))`: `shortSupplierName` 15/20 w600 ellipsis · số phiếu mono 13/18 w400 `textSecondary` · `receiptLotsLabel` + " · <người nhận>" 13/18 w400 `textSecondary`; phải tổng mono 15/20 w700 "<x> đ". Chạm → `push('/warehouse/receipts/<id>', extra: receiptNo)`; `Key('receipt_row_<id>')`. Ca: **đang tải** `.t7rcm-msg` (đệm 32/16, giữa) vòng quay (widget vòng quay DS nếu có — grep `VSpinner\|VLoadingIndicator` trong `c45_design_system`; không có → `CircularProgressIndicator(strokeWidth: 3)`); **lỗi** "Không tải được danh sách phiếu nhận." 14/20 `textSecondary` + khe 8 + `VButton.primary.small` "Thử lại"; **chưa có phiếu** "Chưa có phiếu nhận hàng nào."; **không ra** "Không tìm thấy phiếu nhận phù hợp." (không nút) | `receipt.js:132-160`, `t7.css:1747-1767` |
| Q14 | **iPhone — phiếu đã ghi `ReceiptDetailNarrow`** ← `mReceiptDetail` (`.t7rf`, "Tóm tắt trước"): `Scaffold(background)` + `VAppBar(title: receiptNo (đang tải / lỗi: initialNo ?? 'Phiếu nhận hàng'), subtitle: supplierName, leading ← 'Quay lại')`; thân `ListView` đệm `12/16/24`: **thẻ đầu** `.t7rf-hero` (đệm 16, viền 1 bo 12 `surface`, `Column(crossStart, khe 2)`): badge sm success "Đã ghi nhận · tồn đã tăng" (`VBadge` cỡ nhỏ 12/18 đệm 2/8 — lề dưới 10) · "Tổng giá gốc" 12/16 w600 `textSecondary` · số mono 28/34 w700 "<x> đ" · "<n> mặt hàng · <ReceiptDetail.lotCount> lô · <warehouseName>" 13/18 w400 `textSecondary`. **Mục** `.t7rf-sec` (13/18 w600 `textSecondary`, lề `18/4/8/4`, phần phải w500): "Chi phí" → dải `.t7rf-strip` 3 cột bằng nhau khe 8: ô đệm 10 viền 1 bo 10 `surface` `Column(khe 2)`: nhãn 11/14 w600 `textSecondary` + số mono 12/16 w700 không xuống dòng — "Giá mua" `purchaseTotalVnd` · "Chi phí (+)" `freightCostVnd` · "Chiết khấu (−)" `tradeDiscountVnd` (có "đ"). "Hàng nhận" + phải "<n> mặt hàng" → nhóm `.t7rf-group` (viền 1 bo 12 `surface` cắt góc; dòng ≥ 52 đệm `16/10/8/10` khe 10; vạch giữa lùi 16): `Expanded(Column(khe 2))` tên 15/20 w600 · "<receivedQty> <unitName> · <k lô \| Không theo lô> · <round(landedUnitCost)> đ/<baseUom>" 13/18 w400 `textSecondary` · ưu đãi `.t7rf-off` 12/16 w600 `textBrand` · giá gốc mono 15 w700 "<x> đ" · `chevronRight` 18 `textMuted` → sheet Q15 (D2). "Thông tin phiếu" → nhóm khoá–giá trị (`.t7rf-kv`: dòng ≥ 52 đệm phải 16, nhãn 14 `textSecondary` \| giá trị 14 w600 `textPrimary`): "Số chứng từ NCC" (null → "—") · "Ngày nhập" · "Người nhận" · "Kho nhập". **Thanh đáy** `.t7rf-bottom` (nền `surface` vạch trên 1, đệm `12/16` + an toàn đáy, lưới 2 cột khe 8): `VButton.secondary` đầy "In phiếu" \| `VButton.secondary` đầy "Chia sẻ" (D1). Ca: **đang tải** vòng quay giữa (như Q13), không thanh đáy; **không tìm thấy** `InventoryEmpty(fill: false, icon inbox, 'Không tìm thấy phiếu nhận hàng.', 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.')` giữa màn; **lỗi** `InventoryEmpty(fill: false, 'Đã có lỗi xảy ra khi tải phiếu nhận.', 'Vui lòng kiểm tra lại kết nối và thử lại.', action 'Thử lại' → retry)` | `receipt-mobile.js:138-160`, `t7.css:1777-1858` |
| Q15 | **iPhone — sheet "Chi tiết dòng hàng"** (D2, `receipt_line_detail_sheet.dart`, mới; thay `widgets/receipt_line_sheet.dart` **chỉ** ở phiếu đã ghi — sheet đó còn dùng cho Rà soát F5, giữ): khung như F3 Q23 (`showModalBottomSheet(isScrollControlled, useSafeArea, backgroundColor: background, showDragHandle)`; đầu đệm `16/4/16/12`: tên 20/26 w700 + "<mã> · <receivedQty> <unitName>" 13/18 `textSecondary` \| nút × tròn 36 "Đóng"); thân đệm ngang 16 + an toàn đáy: nhóm khoá–giá trị Q14: "Đơn giá mua" "<unitPrice> đ/<unitName>" · "SL mua" · "SL tặng" (khi > 0) · "Giảm bậc (<pct>%)" `−<tier> đ` (khi > 0) · "Thành tiền mua" · "Chi phí phân bổ" `+…` · "Chiết khấu phân bổ" `−…` · "Giá gốc" (w700) · "Đơn giá gốc" "<x> đ/<baseUom>"; ưu đãi (khi có) câu `.t7rf-off` lề `8/4`; theo lô: mục "Các lô (<n>)" + nhóm: mỗi lô `Expanded(Column)` mã mono 15 w600 + "HSD <HSD>" 13 `textSecondary` \| "<SL> <unitName>" mono 15 w700 + giá gốc lô "<allocatedLandedCostVnd> đ" 12 `textSecondary`. **Mặc định Claude chọn** (prototype không vẽ) | D2 |
| Q16 | **iPhone — "Đã nhận hàng" `ReceiptResultNarrow`** ← `mReceiptResult`: `VAppBar(title 'Đã nhận hàng', leading VIcons.close tooltip 'Đóng' → go('/warehouse/receipts'))`, không phụ đề; thân `ListView` đệm `12/16/24`: khối `.t7rf-res` (giữa, đệm trên 8): tròn 64 nền `successBg` `VIcons.checkCircle` 34 `success` · "Đã ghi nhận " + số phiếu mono — 20/26 w700 lề `12/0/4` · "<NCC> · giá gốc <x> đ" 13/18 `textSecondary`; mỗi `reachedPrograms` một dải `.t7rf-reach` (lề trên 16, đệm 10/12, bo 12, nền `warningBg`, `Wrap(khe 4/8, center)`): badge sm warning "Đạt mốc" · tên 13 w600 `textPrimary` (`Expanded` trong `Row` khi đủ chỗ) · nút chữ "Xem chương trình" 13 w600 `textBrand` (≥ 44 chạm) → push `/warehouse/supplier-programs/<id>`; mục "Tồn kho đã tăng" (ẩn khi `stockChanges` rỗng) → nhóm: tên 15/20 w600 \| mono 15 w700 "<before> → <after> <baseUom>" (`formatQuantity`); mục "Phiếu" → nhóm khoá–giá trị: "Số chứng từ" (null → "—") · "Người nhận" · "Ngày nhập" · "Số dòng hàng" "<lines> dòng (<lots> lô)" (lots 0 → "<lines> dòng (không theo lô)") · dòng cuối chữ "Xem phiếu <số phiếu>" 15/20 w600 `textBrand` + `chevronRight` → `context.push('/warehouse/receipts/<id>', extra: receiptNo)` (← quay lại màn kết quả — **Mặc định Claude chọn**; bản cũ `go`). Thanh đáy lưới 2 cột: "Xem tồn kho" `secondary` → `go('/warehouse/stock')` \| "Nhận tiếp" `primary` → `go('/warehouse/receipts/new')`. Bỏ `K4ResultPage` ở màn này (widget giữ — costing / stocktake / rebate còn dùng) | `receipt-mobile.js:124-136`, rà luồng 2026-12-06 |
| Q17 | **Web — ca khác của tab**: **đang tải** thẻ **không chia** (không cột NCC): hàng công cụ (ô tìm + nút) + đầu bảng + 5 dòng khung xương cao 14 bo 4 rộng 120 / 80 / 50 / 100 / 90 (cột › trống), dòng cao 56; **chưa có phiếu** thẻ `.t7hw1-start` (đệm 20/16, `Row(crossStart, khe 12)`): ô icon 36 bo 8 nền `surfaceBrand` `VIcons.inbox` 20 `primary` · `Column`: "Chưa có phiếu nhận hàng nào." 16/24 w600 + khe 12 + nút "Lập phiếu nhận" (icon plus); **lỗi tải** ô icon nền `dangerBg` `VIcons.error` `danger` · "Không tải được danh sách phiếu nhận." · "Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng." 14/20 w400 `textSecondary` lề `4/0/12` → thay bằng `e.userMessage()` (prototype ghi cứng câu mạng — golden dùng lỗi mạng cho khớp, như F3) · `VButton.secondary` "Thử lại" → `load()`. Nếu F1 đã có widget riêng cho `.t7hw1-start` / `.t7sw-none` (`stock_list_wide.dart` `_StartCard`, `_NoResultBlock`) → tách thành `WarehouseStartCard` / `WarehouseNoResult` ở `presentation/hub/warehouse_web_blocks.dart` và cho F1 dùng lại (chạy lại test F1) — không chép đôi | `receipt-web.js:23-33`, `t7.css:546-547, 572-575, 630-632` |
| Q18 | **Bỏ vai trò** (F1): màn Nhận hàng không có nhánh `isOwner`; server không che số ở ba RPC này — không đổi | Thiết kế chung F1 |
| Q19 | **Nơi gọi**: thêm `extra: <số phiếu>` ở mọi `push('/warehouse/receipts/<id>')` **trong `features/inventory`** có sẵn số phiếu (bảng web, sổ iPhone, "Xem phiếu" kết quả; `stock_detail_page.dart:_openReceipt` nếu `StockMovement` có số chứng từ — grep `docCode\|receiptNo` ở `stock_models.dart`, không có thì giữ). `app_router.dart` (hồ sơ NCC) không sửa — tiêu đề lúc tải "Phiếu nhận hàng". Grep `grep -rn "warehouse/receipts" apps/erp/lib` trước / sau | Rà luồng "mọi ca một màn cùng tiêu đề" |
| Q20 | **Dọn:** xoá `widgets/receipt_record_card.dart` (chỉ `receipt_list_page.dart` dùng); viết lại `receipt_list_page.dart`, `receipt_detail_page.dart`, `receipt_result_page.dart`; **giữ** `receipt_history_section.dart` (Theme 3), `widgets/receipt_allocation_block.dart`, `widgets/receipt_line_sheet.dart` (F5), `patterns/k4_result_page.dart`. Ảnh cũ `img/G5-*` của SCR-007 / 011 / 012 (grep `SCR-007\|SCR-011\|SCR-012\|receipt` trong `plans/T7/*.md` để tìm thư mục) xoá | Không giữ code cũ |

## Ảnh

Nguồn: `tools/proto-final/` **chụp 2026-12-14** (`python3 tools/serve.py` + `node tools/capture.mjs receipts` / `receipt-detail` / `receipt-result`), đã chép `img/T7-F4/` (27 ảnh). Ca `receipt-detail__saved` chỉ-iPhone (web: hộp kết quả đã là phiếu vừa ghi). Cột Flutter: golden Task 9.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| receipts__loaded | ![](img/T7-F4/proto-receipts__loaded-390.png) | ![](img/T7-F4/flutter-receipts__loaded-390.png) | ![](img/T7-F4/proto-receipts__loaded-1280.png) | ![](img/T7-F4/flutter-receipts__loaded-1280.png) |
| receipts__supplier (An Việt) | ![](img/T7-F4/proto-receipts__supplier-390.png) | ![](img/T7-F4/flutter-receipts__supplier-390.png) | ![](img/T7-F4/proto-receipts__supplier-1280.png) | ![](img/T7-F4/flutter-receipts__supplier-1280.png) |
| receipts__search ("1128") | ![](img/T7-F4/proto-receipts__search-390.png) | ![](img/T7-F4/flutter-receipts__search-390.png) | ![](img/T7-F4/proto-receipts__search-1280.png) | ![](img/T7-F4/flutter-receipts__search-1280.png) |
| receipts__no-result ("xyz") | ![](img/T7-F4/proto-receipts__no-result-390.png) | ![](img/T7-F4/flutter-receipts__no-result-390.png) | ![](img/T7-F4/proto-receipts__no-result-1280.png) | ![](img/T7-F4/flutter-receipts__no-result-1280.png) |
| receipts__empty | ![](img/T7-F4/proto-receipts__empty-390.png) | ![](img/T7-F4/flutter-receipts__empty-390.png) | ![](img/T7-F4/proto-receipts__empty-1280.png) | ![](img/T7-F4/flutter-receipts__empty-1280.png) |
| receipts__loading | ![](img/T7-F4/proto-receipts__loading-390.png) | ![](img/T7-F4/flutter-receipts__loading-390.png) | ![](img/T7-F4/proto-receipts__loading-1280.png) | ![](img/T7-F4/flutter-receipts__loading-1280.png) |
| receipts__error | ![](img/T7-F4/proto-receipts__error-390.png) | ![](img/T7-F4/flutter-receipts__error-390.png) | ![](img/T7-F4/proto-receipts__error-1280.png) | ![](img/T7-F4/flutter-receipts__error-1280.png) |
| receipt-detail__loaded (PN-261201-01) | ![](img/T7-F4/proto-receipt-detail__loaded-390.png) | ![](img/T7-F4/flutter-receipt-detail__loaded-390.png) | ![](img/T7-F4/proto-receipt-detail__loaded-1280.png) | ![](img/T7-F4/flutter-receipt-detail__loaded-1280.png) |
| receipt-detail__saved (PN-261201-02) | ![](img/T7-F4/proto-receipt-detail__saved-390.png) | ![](img/T7-F4/flutter-receipt-detail__saved-390.png) | — | — |
| receipt-detail__loading | ![](img/T7-F4/proto-receipt-detail__loading-390.png) | ![](img/T7-F4/flutter-receipt-detail__loading-390.png) | ![](img/T7-F4/proto-receipt-detail__loading-1280.png) | ![](img/T7-F4/flutter-receipt-detail__loading-1280.png) |
| receipt-detail__not-found | ![](img/T7-F4/proto-receipt-detail__not-found-390.png) | ![](img/T7-F4/flutter-receipt-detail__not-found-390.png) | ![](img/T7-F4/proto-receipt-detail__not-found-1280.png) | ![](img/T7-F4/flutter-receipt-detail__not-found-1280.png) |
| receipt-detail__error | ![](img/T7-F4/proto-receipt-detail__error-390.png) | ![](img/T7-F4/flutter-receipt-detail__error-390.png) | ![](img/T7-F4/proto-receipt-detail__error-1280.png) | ![](img/T7-F4/flutter-receipt-detail__error-1280.png) |
| receipt-result__success | ![](img/T7-F4/proto-receipt-result__success-390.png) | ![](img/T7-F4/flutter-receipt-result__success-390.png) | ![](img/T7-F4/proto-receipt-result__success-1280.png) | ![](img/T7-F4/flutter-receipt-result__success-1280.png) |
| receipt-result__reached | ![](img/T7-F4/proto-receipt-result__reached-390.png) | ![](img/T7-F4/flutter-receipt-result__reached-390.png) | ![](img/T7-F4/proto-receipt-result__reached-1280.png) | ![](img/T7-F4/flutter-receipt-result__reached-1280.png) |

Ảnh Flutter thêm (không có prototype): `flutter-receipt-from-stock-detail-1280.png` (hộp 960 PN-261201-01 chồng trên hộp Chi tiết tồn Nobivac — `push` từ F2), `flutter-receipt-line-sheet-390.png` (sheet Q15 dòng Nobivac của PN-261201-02, 2 lô), `flutter-receipts__loaded-1024.png` (tab ở cửa sổ 1024).

**Lệch có chủ đích (biết trước):** đầu tờ phiếu web không có dòng mã NCC (B5); "−0" → "0" (Q4); `receipts__error` / `receipt-detail__error` web chữ phụ = `e.userMessage()` (golden dùng lỗi mạng); số liệu "Dòng / Lô" của ca kết quả web "3 / 3" (prototype cũng 3 / 3 — khớp sau Q2); thanh trạng thái iOS.

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F4 |
|---|---|---|
| `/warehouse/receipts` web | `VPageScaffold` bó 1200, nút "Nhận hàng" app bar + nút nổi trùng, dropdown "Tất cả NCC", `Table` 6 cột | Tab "Nhận hàng" trong khung Kho: cột NCC 240 có số, ô tìm + "+ Lập phiếu nhận", bảng 6 cột, chân "Hiển thị n / N" (Q11, Q17) |
| `/warehouse/receipts` iPhone | `VCard` từng phiếu + nút nổi | Sổ nhận hàng: app bar "+" tròn, ô tìm xám, ô ngày, tên NCC rút gọn (Q13) |
| `/warehouse/receipts/:id` | Trang `VPageScaffold` thẻ khoá–giá trị dài | Web hộp 960 tờ phiếu (Q9, Q10); iPhone "Tóm tắt trước" + sheet dòng (Q14, Q15) |
| `/warehouse/receipts/:id/result` | `K4ResultPage` hai khổ; mất `extra` → `FutureBuilder` dựng kết quả thiếu | Web: tab + phiếu mới đầu bảng tô xanh + toast trên + hộp 960 (đạt mốc, Xem tồn kho · Nhận tiếp); iPhone "Đã nhận hàng" ×; mất `extra` → chuyển về `:id` (Q7, Q12, Q16) |
| SQL | List thiếu lô / người nhận; đếm lô cả hàng không theo lô; không thấy phiếu → lỗi tải | Q1, Q2, Q3 |
| Cubit danh sách | Lọc NCC ở server, mỗi lần tải gọi cả `formOptions` | Tải một lần, lọc ở client, đếm theo NCC, tự làm mới khi vừa ghi (Q8) |
| In / chia sẻ | Không có | D1 |

## Review Focus

1. Số "Dòng / Lô" và "Người nhận" đúng **từ SQL thật**, không chỉ từ fake: hàng không theo lô không tính lô — Task 1 test SQL `record_lot_count_skips_untracked`, `list_returns_lots_and_receiver`.
2. Ghi phiếu (F5) xong ở web: phiếu mới **đầu bảng + tô xanh** dù trang tab không tạo lại; toast nằm **trên** hộp (không bị nền chắn che); toast không lặp khi đổi khổ — Task 6 `result_new_row_on_top_highlighted`, `result_toast_above_dialog_once`.
3. Mở thẳng / tải lại `/warehouse/receipts/<id>/result` (mất `extra`) → hộp / trang phiếu thường, không màn kết quả rỗng — Task 4 `result_without_extra_redirects_detail`.
4. `?supplier_id=` từ hồ sơ NCC (không sửa `app_router.dart`) chọn sẵn đúng NCC ở web, phụ đề đúng ở iPhone, kể cả NCC chưa có phiếu — Task 2 `supplier_without_receipts_fetches_name`, Task 5 `web_query_supplier_preselected`.
5. Phiếu không tồn tại / id hỏng → "Không tìm thấy phiếu nhận hàng." (không "Thử lại") — Task 2 `detail_context_invalid_is_not_found`, `detail_bad_uuid_no_rpc`.
6. Đơn vị: SL theo đơn vị nhập, đơn giá gốc theo đơn vị cơ sở (phiếu nhập "thùng" hệ số 20) — Task 3 `paper_unit_vs_base_uom`.

---

### Task 0: Mốc test + bảng xoá / viết lại

**Files:** Test: `apps/erp/test/features/inventory/presentation/goods_receipt/*`, `test/features/inventory/logic/goods_receipt/*`, `test/features/inventory/data/goods_receipt/*`, `test/features/inventory/data/goods_receipt_sql_contract_test.dart`, `test/features/inventory/presentation/hub/warehouse_hub_receipt_entry_test.dart`

- [x] **Step 1:** kiểm phụ thuộc: `grep -rl "class WarehouseWebFrame\|class InventorySubroutePage\|class WarehouseWebSearchField" apps/erp/lib/features/inventory` ra đủ ba; `InventorySubroutePage` có luật "hộp chồng hộp vẫn vẽ hộp dưới" (F3) — thiếu → dừng, báo người dùng.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt test/features/inventory/logic/goods_receipt test/features/inventory/data/goods_receipt test/features/inventory/data/goods_receipt_sql_contract_test.dart test/features/inventory/presentation/hub/warehouse_hub_receipt_entry_test.dart` — ghi số đạt / lỗi (mốc).
- [x] **Step 3:** ghi bảng **xoá / viết lại** vào Kết quả: `receipt_list_page_test.dart` (viết lại theo Q11 / Q13 — bỏ dropdown, nút nổi, `ReceiptRecordCard`, `Table` cũ) · `receipt_detail_page_test.dart` (viết lại Q10 / Q14) · `receipt_result_page_test.dart` (viết lại Q12 / Q16 — bỏ `K4ResultPage`) · `goods_receipt_routes_test.dart` (viết lại: tab, hộp, redirect) · `goods_receipt_golden_test.dart` (xoá phần danh sách / phiếu / kết quả — thay bằng `t7f4_golden_test.dart`; phần lập phiếu giữ cho F5) · `goods_receipt_flow_test.dart` (**chỉ** sửa đoạn sau "Ghi nhận" — bước 1–3 là F5) · `warehouse_hub_receipt_entry_test.dart` (đọc rồi quyết: còn kiểm lối vào hợp lệ thì sửa theo tab mới, chỉ kiểm Home cũ thì xoá). Hành vi **giữ** (viết lại theo widget mới): tải / lỗi + thử lại, tìm theo số phiếu / chứng từ / NCC, lọc NCC, mở phiếu, không tìm thấy, kết quả có tồn trước → sau + chương trình đạt mốc, "Xem tồn kho" / "Nhận tiếp" / "Xem phiếu". **Giữ đạt** (không sửa): `receipt_history_section_test.dart`, `test/features/partner/presentation/partner_detail_golden_test.dart`, F1 `partner_push_receipt_back_returns_caller`.

### Task 1: SQL — list trả lô + người nhận, đếm lô bỏ hàng không theo lô (Q1, Q2)

**Files:**
- Modify: `supabase/migrations/20261114001_inventory_goods_receipts.sql` (`record_goods_receipt` `:406-414`, `list_goods_receipts` `:830-842`)
- Modify: `supabase/tests/inventory_goods_receipts.sql` (tên thật: `ls supabase/tests | grep -i receipt`)
- Modify: `apps/erp/test/features/inventory/data/goods_receipt_sql_contract_test.dart`

- [x] **Step 1: Test hợp đồng (đỏ):** `list_returns_lots_and_receiver` — thân `list_goods_receipts` chứa `'lot_count'`, `'created_by_name'`, `_member_display_name(`, `'supplier_is_system'`; `record_lot_count_skips_untracked` — trong `record_goods_receipt`, câu `v_lot_count := v_lot_count + 1` xuất hiện **sau** `elsif v_prod.tracking_mode = 'lot' then` và **trước** `end if` kế tiếp của khối đó, và **không** còn ngay sau `v_sum_qty := v_sum_qty + v_l_qty;` (code hiện tại để hai dòng liền nhau ⇒ test đỏ thật). Test SQL Step 4 là chốt chính.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/goods_receipt_sql_contract_test.dart` → FAIL.
- [x] **Step 3:** sửa SQL theo Q1, Q2 (giữ chữ ký, quyền, thứ tự; không đổi `get_goods_receipt` ngoài việc nó đọc `lot_count` đã đúng).
- [x] **Step 4: Test SQL chạy được:** ghi phiếu có Nobivac (theo lô, 2 lô) + Amox (không theo lô) + Tylosin (theo lô, 1 lô) → kết quả `lot_count = 3`, `goods_receipts.lot_count = 3`, `get_goods_receipt` `lot_count = 3`; phiếu chỉ Amox → `0`; `list_goods_receipts` trả `lot_count`, `created_by_name` = tên người ghi (khác rỗng), `supplier_is_system` true với "Mua lẻ / khác"; thứ tự mới nhất trước giữ.
- [x] **Step 5:** chạy lại Step 2 → PASS. **Người dùng chạy** `tools/db_check.sh --no-reset inventory_goods_receipts` rồi `tools/db_check.sh` đủ; dán kết quả vào Kết quả.

### Task 2: Model + hàm thuần + cubit (Q3, Q4, Q8)

**Files:**
- Modify: `apps/erp/lib/features/inventory/data/goods_receipt/goods_receipt_models.dart` (`ReceiptDetailLot.expiryPrecision` + `expiryLabel`, getter `receivedQty`, `isLotTracked`, `ReceiptDetail.lotCount`)
- Modify: `data/goods_receipt/goods_receipt_repository.dart` (`recorded` stream; `record()` phát; `dispose()` đóng controller nếu repo có vòng đời — không có thì để GC, ghi Kết quả)
- Create: `apps/erp/lib/features/inventory/logic/goods_receipt/receipt_view.dart`
- Modify (viết lại): `logic/goods_receipt/receipt_list_cubit.dart`, `receipt_list_state.dart`; Modify: `receipt_detail_cubit.dart`, `receipt_detail_state.dart` (`retry`, giữ `lastId`)
- Modify: `test/features/inventory/support/inventory_router_harness.dart`, `test/features/partner/support/partner_router_harness.dart`, `test/features/partner/presentation/partner_detail_golden_test.dart` (chỉ thêm `recorded`, Q8)
- Create: `apps/erp/test/features/inventory/support/t7f4_samples.dart` (**id phiếu là uuid hợp lệ** — Q3 coi id không phải uuid là không tìm thấy: `kReceiptPn01 = '00000000-0000-4000-8000-000000000001'` (PN-261201-01), `kReceiptPn02 = '…0002'` (PN-261201-02, phiếu vừa ghi), `kReceiptR2…R5` cho bốn phiếu còn lại, NCC `kSupAv` / `kSupMd` / `kSupPn` / `kSupLe`; mọi test / golden / `Key` dưới đây viết `r1` = `kReceiptPn01`, `r2` = `kReceiptR2` (PN-261128-02), `r_new` = `kReceiptPn02`, `av` = `kSupAv` — thay khi viết code; mẫu `receipt.js`: `RECEIPTS` 5 phiếu, chi tiết PN-261201-01 = `DETAIL_LINES` + `DETAIL_COST`, PN-261201-02 = `LINE_SETS.done` + F 300.000 / D 150.000; **số phân bổ chép đúng số in trên ảnh** — `+233.969`, `−116.984`, `10.916.985`, `181.950` … — tính bằng `costBreakdown` của prototype rồi ghi cứng, vì Flutter hiện số máy chủ, không tự tính; `RecordReceiptResult` PN-261201-02 có `stockChanges` Nobivac 120 → 180, Amox 41 → 65, Tylosin 14 → 26 và ca `reached` có một chương trình "Chiết khấu đạt mốc · An Việt 2026"; `FakeGoodsReceiptRepository` ghi lại tham số + đếm lần gọi)
- Test: `test/features/inventory/logic/goods_receipt/receipt_view_test.dart` (mới), `receipt_list_cubit_test.dart` (mới), `receipt_detail_cubit_test.dart` (mới), `test/features/inventory/data/goods_receipt/goods_receipt_models_test.dart` (tên thật: `ls`; chưa có thì tạo)

**Interfaces — Produces:**
- `String receiptDateLabel(String iso)`; `({String day, String month}) receiptDateBox(String iso)`; `String shortSupplierName(String name)`; `String receiptLotsLabel(int lines, int lots)`; `String? receiptOfferText(ReceiptDetailLine l)`; `String signedAmount(int v, String sign)`
- `ReceiptDetailLot.expiryPrecision`, `.expiryLabel`; `ReceiptDetailLine.receivedQty`, `.isLotTracked`; `ReceiptDetail.lotCount`
- `GoodsReceiptRepository.recorded` (`Stream<String>`)
- `ReceiptListState`: `status`, `all`, `supplierId`, `query`, `supplierNameFallback`; getter `suppliers` (`List<({String id, String name, int count})>`), `visible`, `selectedSupplierName`, `openCount`; `ReceiptListCubit`: `load()`, `refreshKeepingView()`, `setSupplier(String?)`, `setQuery(String)`, `clearFilters()`
- `ReceiptDetailCubit`: `load(String id)`, `retry()`

- [x] **Step 1: Test (đỏ)** — hàm thuần: `date_label` ("2026-12-01" → "01/12/2026"; "x" → "x"); `date_box` (→ "01", "Th12"; "2026-11-20" → "20", "Th11"); `short_supplier` ("Công ty TNHH Thú y An Việt" → "Thú y An Việt"; "Công ty CP Dược thú y Phương Nam" → "Dược thú y Phương Nam"; "Đại lý Thuốc thú y Minh Dũng" → "Thuốc thú y Minh Dũng"; "Mua lẻ / khác" giữ); `lots_label` ("3 dòng · 2 lô"; "1 dòng · không theo lô"); `offer_text` (rebate → "Tính vào Chiết khấu đạt mốc · An Việt 2026"; tier 3 + tặng 2 tuýp → "Giảm 3% · tặng 2 tuýp"; không → null); `signed_amount_zero_no_sign` (0 → "0"; 116984 '−' → "−116.984"); `lot_expiry_label` (DAY "2027-11-30" → "30/11/2027"; MONTH → "11/2027"); `line_received_and_tracked` (paid 10 free 2 → 12; lô không mã → không theo lô); `detail_lot_count_skips_untracked` (PN-261201-02 → 3; PN-261201-01 → 2).
  Cubit danh sách: `load_all_once_no_supplier_param` (repo `list` gọi một lần, `supplierId` null, `limit` 200; không gọi `formOptions`); `suppliers_in_first_seen_order_with_counts` (An Việt 2, Minh Dũng 1, Phương Nam 1, Mua lẻ 1); `set_supplier_filters_client_side` (không gọi repo lần 2; `visible` 2 phiếu An Việt; `openCount` vẫn 5); `search_no_doc_supplier` ("1128" → PN-261128-02; "minh dung" → Minh Dũng; số chứng từ "0001498" → PN-261201-01); `initial_supplier_preselected` (`initialSupplierId: 'av'` → `visible` 2, `selectedSupplierName` "Công ty TNHH Thú y An Việt"); `supplier_without_receipts_fetches_name` (`initialSupplierId` không có trong `all` → gọi `formOptions` một lần → `supplierNameFallback`; `suppliers` thêm mục số 0 cuối; lỗi `formOptions` → fallback null, không lỗi trang); `empty_status` (repo rỗng → `empty`); `load_error` ; `recorded_triggers_refresh_keeping_view` (repo phát `recorded` → `list` gọi lần 2, **không** phát `loading`, giữ `query` / `supplierId`); `close_cancels_subscription`.
  Cubit phiếu: `detail_context_invalid_is_not_found` (`AppException(code: InventoryErrorCode.contextInvalid)` → `notFound`); `detail_not_found_code` (`AppErrorCode.notFound` → `notFound`); `detail_network_error_is_load_error`; `detail_bad_uuid_no_rpc` ("abc" → `notFound`, repo `get` không gọi); `detail_retry_reloads_same_id`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/goods_receipt test/features/inventory/data/goods_receipt` → FAIL.
- [x] **Step 3:** viết theo Interfaces / Q (grep nơi dùng `ReceiptListState.suppliers` cũ (`ReceiptSupplierOption`) và `setSupplier` gọi `load` trước khi đổi).
- [x] **Step 4:** chạy lại → PASS; chạy cả `test/features/inventory/presentation/goods_receipt/receipt_history_section_test.dart` (Theme 3 dùng repo).

### Task 3: Widget tờ phiếu + khung hộp + toast trên (Q9, Q10, Q12 phần toast)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/goods_receipt/receipt_paper.dart` (`ReceiptPaper`, `_DashedDivider`)
- Create: `presentation/goods_receipt/receipt_dialog_frame.dart` (`ReceiptDialogFrame({required Widget title, String? subtitle, required List<Widget> body, required Widget footer, required VoidCallback onClose})`, `ReceiptCenterMessage({required IconData icon, required bool danger, required String title, required String message, Widget? action})`)
- Create: `presentation/patterns/inventory_top_toast.dart` (`void showInventoryTopToast(BuildContext, {required String message})`)
- Test: `test/features/inventory/presentation/goods_receipt/receipt_paper_test.dart` (mới), `test/features/inventory/presentation/patterns/inventory_top_toast_test.dart` (mới)

- [x] **Step 1: Test (đỏ)** (rộng 912 — thân hộp 960): `paper_head_pn01` ("Công ty TNHH Thú y An Việt"; "Số phiếu" "PN-261201-01"; "Số chứng từ" "HĐ 0001498"; "Ngày nhập" "01/12/2026"; "Kho" "Kho chính"; "Người nhận" "Phạm Thu Hà"; vạch dưới đầu dày 2 màu `textPrimary`); `paper_rows_pn01` (Nobivac "35 hộp", "6.300.000", "+168.867", "0" màu `success`, "6.468.867" w700, "184.825" + "/ hộp", "Tính vào Chiết khấu đạt mốc · An Việt 2026" màu `info`, "DH2507 · HSD 30/11/2027 · 35 hộp"; Royal Canin "Không theo lô"; Tylosin "TY2511 · HSD 11/2027 · 3 lọ"); `paper_totals_pn01` ("9.588.000 đ", "+257.000 đ", "0 đ", "Tổng giá gốc" "9.845.000 đ" cỡ 18 w700); `paper_pn02_two_lots` (Nobivac hai dòng lô DH2602 / DH2604, "−116.984"); `paper_free_qty_note` (dòng có tặng 2 → "gồm 2 tặng"); `paper_unit_vs_base_uom` (dòng `unitName` "thùng" hệ số 20, paid 2 → "2 thùng"; đơn giá gốc "/ hộp"); `paper_no_doc_dash` (chứng từ null → "—"); `dialog_frame_layout` (đầu nền `surface` đệm 24/20/24/16, nút "Đóng"; thân nền canvas đệm 20/24; chân vạch trên); `top_toast_above_root_overlay_entry` (đã có một `OverlayEntry` phủ màn hình → toast vẫn hit-test được, ở `top` 12, rộng 580, chữ đúng); `top_toast_auto_dismiss` (4 s sau biến mất); `top_toast_close_button`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_paper_test.dart test/features/inventory/presentation/patterns/inventory_top_toast_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q9, Q10, Q12 + bảng ánh xạ "Tờ phiếu web", "Hộp phiếu web".
- [x] **Step 4:** chạy lại → PASS.

### Task 4: Route + `topInset` + trang phiếu / kết quả hai khổ (Q5–Q7, Q10, Q12, Q14, Q16, Q19)

**Files:**
- Modify: `presentation/goods_receipt/goods_receipt_routes.dart`; `presentation/patterns/inventory_subroute_page.dart` (`topInset`)
- Modify (viết lại): `presentation/goods_receipt/receipt_detail_page.dart` (rẽ khổ), `receipt_result_page.dart` (rẽ khổ, cờ toast)
- Create: `presentation/goods_receipt/receipt_detail_dialog.dart`, `receipt_detail_narrow.dart`, `receipt_result_dialog.dart`, `receipt_result_narrow.dart`, `receipt_line_detail_sheet.dart` (Q15)
- Modify: nơi gọi Q19 (`stock_detail_page.dart` nếu có số phiếu)
- Test: `test/features/inventory/presentation/goods_receipt/goods_receipt_routes_test.dart` (viết lại), `receipt_detail_page_test.dart`, `receipt_result_page_test.dart` (viết lại), `test/features/inventory/presentation/patterns/inventory_subroute_page_test.dart` (thêm `top_inset_aligns_top`)

- [x] **Step 1: Test (đỏ)** — router thật thu gọn như F3 Task 4 (`ShellRoute(StoreShell)` + `stockRoutes()` + `goodsReceiptRoutes()` + `supplierProgramRoutes()`, fake repo Task 2): `tab_route_wide_in_frame` (1280 `go('/warehouse/receipts')` → `WarehouseWebFrame`, tab "Nhận hàng" sáng, không `VAppBar`); `tab_route_narrow_app_bar` (390 → `VAppBar` "Phiếu nhận hàng"); `go_detail_opens_tab_and_box` (1280 `go('/warehouse/receipts/r1')` → `InventorySubrouteScope.isDialog`, bảng tab dựng dưới nền chắn); `push_detail_from_stock_detail_stacks_960` (ở hộp Chi tiết tồn Nobivac → `_openReceipt` → hộp 960 trên cùng, hộp 900 **được vẽ** (không `Offstage`, không hit-test); Esc đóng 960, hộp 900 còn); `partner_style_push_detail` (`push('/warehouse/receipts/r1')` không extra → tiêu đề lúc tải "Phiếu nhận hàng", tải xong "Phiếu nhận PN-261201-01"); `detail_dialog_pn01` (đầu "Phiếu nhận" + "PN-261201-01", phụ "Công ty TNHH Thú y An Việt · HĐ 0001498 · 01/12/2026", tờ phiếu, chân "In phiếu" · "Đóng"; "Đóng" → về tab); `detail_dialog_loading_title_from_extra`; `detail_dialog_not_found` ("Không tìm thấy phiếu nhận hàng." + câu phụ, không "Thử lại", "In phiếu" mờ); `detail_dialog_error_retry` ("Đã có lỗi xảy ra khi tải phiếu nhận." + "Thử lại" → repo `get` lần 2); `detail_narrow_pn01` (390: app bar "PN-261201-01" / "Công ty TNHH Thú y An Việt"; "Đã ghi nhận · tồn đã tăng"; "Tổng giá gốc" "9.845.000 đ"; "3 mặt hàng · 2 lô · Kho chính"; dải "Giá mua" "9.588.000 đ" / "Chi phí (+)" "257.000 đ" / "Chiết khấu (−)" "0 đ"; "Hàng nhận" + "3 mặt hàng"; Nobivac "35 hộp · 1 lô · 184.825 đ/hộp" + "Tính vào Chiết khấu đạt mốc · An Việt 2026" + "6.468.867 đ"; Royal Canin "9 gói · Không theo lô · 351.167 đ/gói"; "Thông tin phiếu" 4 dòng; đáy "In phiếu" · "Chia sẻ"); `detail_narrow_line_sheet` (chạm Nobivac PN-261201-02 → sheet "Nobivac DHPPi" / "SP-000184 · 60 hộp", "Các lô (2)", "DH2602" "40 hộp"; × đóng); `detail_narrow_not_found` / `detail_narrow_error_retry` (không thanh đáy); `result_without_extra_redirects_detail` (`go('/warehouse/receipts/r2/result')` không extra → uri `/warehouse/receipts/r2`, hộp phiếu thường, không toast); `result_dialog_success` (1280 `go('/warehouse/receipts/r_new/result', extra: kết quả PN-261201-02)` → hộp tiêu đề có ngay khung đầu, tờ phiếu sau khi tải, chân "In phiếu" · "Xem tồn kho" · "Nhận tiếp", không dải đạt mốc; hộp cách đỉnh 56); `result_dialog_reached` (dải "Chương trình đạt mốc" + "Chiết khấu đạt mốc · An Việt 2026 — có thể ghi nhận chiết khấu." + "Xem chương trình" → uri `/warehouse/supplier-programs/<id>`); `result_actions` ("Xem tồn kho" → `/warehouse/stock`; "Nhận tiếp" → `/warehouse/receipts/new`; × → `/warehouse/receipts`); `result_narrow_success` (390: app bar "Đã nhận hàng" + nút "Đóng" (×); "Đã ghi nhận PN-261201-02"; "Công ty TNHH Thú y An Việt · giá gốc 13.998.000 đ"; "Tồn kho đã tăng" + "120 → 180 hộp", "41 → 65 hộp", "14 → 26 lọ"; "Phiếu": "HĐ 0001523", "Phạm Thu Hà", "01/12/2026", "3 dòng (3 lô)", "Xem phiếu PN-261201-02"; đáy "Xem tồn kho" · "Nhận tiếp"; không toast); `result_narrow_reached` ("Đạt mốc" + tên + "Xem chương trình"); `result_narrow_view_receipt_push_back` ("Xem phiếu PN-261201-02" → trang phiếu; ← về lại "Đã nhận hàng"); `result_narrow_no_stock_changes_hides_section`; `result_close_narrow_goes_list`; `resize_detail_dialog_to_page` (1280 hộp → kéo 390 → trang phiếu, không tải lại); `top_inset_aligns_top` (`InventorySubroutePage(topInset: 56)` → đỉnh hộp y = 56, cao tối đa = cao màn − 88; không `topInset` → canh giữa như cũ).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/goods_receipt_routes_test.dart test/features/inventory/presentation/goods_receipt/receipt_detail_page_test.dart test/features/inventory/presentation/goods_receipt/receipt_result_page_test.dart test/features/inventory/presentation/patterns/inventory_subroute_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q5–Q7, Q10, Q12, Q14–Q16, Q19 + bảng ánh xạ.
- [x] **Step 4:** chạy lại → PASS; chạy cả `test/features/inventory/presentation/stock` (F2 mở phiếu) và `test/features/inventory/presentation/stock_policy/stock_policy_routes_test.dart` (F3 dùng `InventorySubroutePage`).

### Task 5: Web — tab Nhận hàng (Q8, Q11, Q17)

**Files:**
- Modify (viết lại): `apps/erp/lib/features/inventory/presentation/goods_receipt/receipt_list_page.dart` (rẽ khổ, giữ ô tìm)
- Create: `presentation/goods_receipt/receipt_list_wide.dart`
- Create (nếu tách được, Q17): `presentation/hub/warehouse_web_blocks.dart` + sửa `stock/stock_list_wide.dart` dùng lại
- Delete: `presentation/goods_receipt/widgets/receipt_record_card.dart` (Q20, grep trước)
- Test: `test/features/inventory/presentation/goods_receipt/receipt_list_page_test.dart` (phần 1280, viết lại)

- [x] **Step 1: Test (đỏ)** 1280 × 800 router thật: `web_side_column` ("Nhà cung cấp"; "Tất cả NCC" "5" chọn nền `surfaceBrand`; "Công ty TNHH Thú y An Việt" "2"; "Đại lý Thuốc thú y Minh Dũng" "1"; "Công ty CP Dược thú y Phương Nam" "1"; "Mua lẻ / khác" "1"); `web_tool_row` (ô tìm gợi ý "Tìm theo số phiếu, chứng từ, NCC..." có "/", nút "Lập phiếu nhận" → uri `/warehouse/receipts/new`; **không** nút nổi, không dropdown); `web_table` (đầu "Số phiếu" "Ngày nhận" "Dòng / Lô" "Người nhận" "Tổng giá gốc"; PN-261201-01 + "Công ty TNHH Thú y An Việt" + "01/12/2026" + "3 / 2" + "Phạm Thu Hà" + "9.845.000 đ"; PN-261124-01 "1 / 0"; chân "Hiển thị 5 / 5 phiếu nhận"); `web_filter_supplier` (bấm An Việt → 2 dòng, "Hiển thị 2 / 5 phiếu nhận", mục An Việt chọn); `web_query_supplier_preselected` (`go('/warehouse/receipts?supplier_id=av')` → mục An Việt chọn, 2 dòng); `web_search` (gõ "1128" → một dòng PN-261128-02, × xoá → 5; "/" focus); `web_no_result` ("xyz" → "Không tìm thấy phiếu nhận phù hợp." + "Xóa tìm kiếm và bộ lọc" → 5 dòng, "Tất cả NCC" chọn); `web_row_opens_dialog_highlight` (bấm PN-261201-01 → uri `/warehouse/receipts/r1`, dòng nền `surfaceBrand`; "Đóng" → dòng hết tô); `web_empty_start_card` ("Chưa có phiếu nhận hàng nào." + "Lập phiếu nhận", không cột NCC); `web_loading_skeleton` (hàng công cụ + đầu bảng + 5 dòng khung xương, không cột NCC); `web_error_retry` ("Không tải được danh sách phiếu nhận." + "Thử lại" → repo `list` lần 2); `web_1024_no_overflow`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_list_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q11, Q17 + bảng ánh xạ "Web tab Nhận hàng".
- [x] **Step 4:** chạy lại → PASS; nếu tách khối Q17: chạy cả `test/features/inventory/presentation/stock` + `test/features/inventory/presentation/stock_policy`.

### Task 6: Web — luồng kết quả trên tab (Q8 làm mới, Q11 tô dòng, Q12 toast)

**Files:**
- Modify: `receipt_result_page.dart`, `receipt_result_dialog.dart`, `receipt_list_wide.dart`
- Test: `test/features/inventory/presentation/goods_receipt/receipt_result_flow_test.dart` (mới)

- [x] **Step 1: Test (đỏ)** 1280 router thật, đi đúng đường F5 để lại: dựng ở `/warehouse/receipts` (5 phiếu) → `push('/warehouse/receipts/new')` (trang lập phiếu cũ, không cần thao tác) → fake repo `record()` thật (phát `recorded`, danh sách sau đó 6 phiếu, PN-261201-02 đầu) → `go('/warehouse/receipts/r_new/result', extra: kết quả)`: `result_new_row_on_top_highlighted` (dòng đầu bảng PN-261201-02 nền `surfaceBrand`, "3 / 3", "13.998.000 đ"; "Hiển thị 6 / 6 phiếu nhận"; repo `list` gọi lần 2 mà **không** có khung xương); `result_toast_above_dialog_once` (toast "Đã ghi nhận phiếu PN-261201-02 · tồn kho đã tăng" hit-test được (trên nền chắn), ở trên hộp; kéo 1280 → 1100 → không toast thứ hai; 4 s sau mất); `result_close_returns_tab_row_unhighlighted`; `result_narrow_has_no_toast` (390 cùng đường → màn "Đã nhận hàng", không toast).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_result_flow_test.dart` → FAIL.
- [x] **Step 3:** nối Q8 (`recorded`), Q11 (id dòng đang mở gồm `/result`), Q12 (cờ toast trong `State`).
- [x] **Step 4:** chạy lại → PASS; chạy cả `test/features/inventory/presentation/goods_receipt`.

### Task 7: iPhone — sổ nhận hàng (Q13)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/goods_receipt/receipt_list_narrow.dart`
- Test: `receipt_list_page_test.dart` (phần 390)

- [x] **Step 1: Test (đỏ)** 390 × 844: `narrow_app_bar` ("Phiếu nhận hàng", ← "Quay về Kho", nút tròn "Nhận hàng" → uri `/warehouse/receipts/new`; không nút nổi; không thanh dưới); `narrow_search_band` (gợi ý "Số phiếu, chứng từ, nhà cung cấp"; không bộ lọc NCC); `narrow_rows` ("5 phiếu · mới nhất trước"; dòng đầu "01" "Th12" "Thú y An Việt" "PN-261201-01" "3 dòng · 2 lô · Phạm Thu Hà" "9.845.000 đ"; PN-261124-01 "1 dòng · không theo lô · Lê Quốc Bảo"; "Mua lẻ / khác" giữ nguyên); `narrow_supplier_subtitle` (`?supplier_id=av` → phụ đề "Nhà cung cấp: Công ty TNHH Thú y An Việt", "2 phiếu · mới nhất trước"); `narrow_supplier_without_receipts` (phụ đề lấy tên từ `formOptions`, "Không tìm thấy phiếu nhận phù hợp."); `narrow_search_clear` ("1128" → một dòng; nút "Xóa tìm kiếm" → 5); `narrow_no_result`; `narrow_empty` ("Chưa có phiếu nhận hàng nào."); `narrow_loading_spinner`; `narrow_error_retry` ("Không tải được danh sách phiếu nhận." + "Thử lại"); `narrow_row_opens_detail` (chạm → trang phiếu, tiêu đề "PN-261201-01" ngay khi tải); `narrow_back_from_hub` (Home Kho → thẻ Nhận hàng → ← về Home).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_list_page_test.dart` → FAIL.
- [x] **Step 3:** dựng theo Q13 + bảng ánh xạ "iPhone sổ nhận hàng".
- [x] **Step 4:** chạy lại → PASS.

### Task 8: In phiếu / chia sẻ (D1 — bỏ nếu người dùng chọn phương án khác)

**Files:**
- Create: `apps/erp/lib/features/inventory/presentation/goods_receipt/receipt_pdf.dart` (`Future<Uint8List> buildReceiptPdf(ReceiptDetail d)`), `receipt_pdf_runner.dart` (`ReceiptPdfRunner.print / share`)
- Modify: `receipt_detail_dialog.dart`, `receipt_result_dialog.dart`, `receipt_detail_narrow.dart` (nối nút)
- Test: `test/features/inventory/presentation/goods_receipt/receipt_pdf_test.dart` (mới)

- [x] **Step 1:** grep cách Sales nạp phông PDF (`grep -rn "pw.Font\|PdfGoogleFonts\|rootBundle.load" apps/erp/lib/features/sales/presentation/support`) — phông ở `core/` → dùng lại; ở `sales/` → chép phần nạp phông vào `receipt_pdf.dart` (không import chéo feature).
- [x] **Step 2: Test (đỏ):** `pdf_builds_bytes` (PN-261201-01 → bytes bắt đầu `%PDF`, không ném); `pdf_contains_texts` (giải nén chữ bằng `pdf` không làm được dễ → kiểm hàm dựng nội dung thuần `receiptPdfRows(ReceiptDetail)` trả đúng 3 dòng + tổng "9.845.000 đ"); `print_button_calls_runner` (thay runner bằng tham số `onPrint` trong test → bấm "In phiếu" gọi với tên "PN-261201-01"); `share_button_calls_runner` (390).
- [x] **Step 3:** `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt/receipt_pdf_test.dart` → FAIL; dựng; chạy lại → PASS.

### Task 9: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f4_golden_test.dart`; Modify: `test/features/inventory/support/t7f4_samples.dart`; Modify: `test/features/inventory/presentation/goods_receipt/goods_receipt_golden_test.dart` (bỏ phần F4 — Task 0)

- [x] **Step 1:** golden theo khuôn `t7f3_golden_test.dart` (router thật có `StoreShell` + khung Kho F1, giờ ghim 01/12/2026 09:41): 7 ca `receipts__*` × 390 / 1280, 4 ca `receipt-detail__*` × 390 / 1280 + `saved` 390, 2 ca `receipt-result__*` × 390 / 1280 (1280 dựng bằng đường Task 6 để có dòng tô + toast), + 3 ảnh thêm (bảng Ảnh) → `docs/refactor/plans/T7/img/T7-F4/flutter-<ca>-<w>.png`. Ca có hộp / sheet dựng bằng thao tác thật (bấm dòng, `go` có `extra`), không dựng widget lẻ.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f4_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** mở **từng cặp** proto / flutter (bảng Ảnh), ghi mỗi lệch (vị trí, px, lý do / đã sửa) vào "Đối chiếu ảnh"; sửa tới khi chỉ còn lệch có chủ đích.

### Task 10: Dọn + tài liệu

- [x] **Step 1:** grep không còn: `ReceiptRecordCard`, `K4ResultPage` trong `presentation/goods_receipt`, `FutureBuilder<ReceiptDetail>` trong `goods_receipt_routes.dart`, `VPageScaffold` trong `receipt_list_page.dart` / `receipt_detail_page.dart` / `receipt_result_page.dart`, `DropdownButton` trong `presentation/goods_receipt`. Xoá ảnh `img/G5-*` của SCR-007 / 011 / 012 (Q20).
- [x] **Step 2:** chạy `cd apps/erp && flutter test test/features/inventory` (ghi bảng đỏ do màn khác + lý do) + `flutter test test/features/partner/presentation/partner_detail_golden_test.dart` + `dart analyze lib test` + `dart run tool/check_feature_imports.dart`.
- [x] **Step 3:** PLAN.md dòng Theme 7: đổi dấu F4; F1 "Rà luồng → plan" dòng F4 ghi "đã làm ở F4 (Q2, Q16)"; ghi Kết quả.

## Kiểm tay (người dùng)

1. `supabase db reset` local → web 1280: Kho → Nhận hàng: cột NCC có số; bấm An Việt → lọc; gõ số phiếu; bấm một dòng → hộp 960 tờ phiếu, "Đóng".
2. "+ Lập phiếu nhận" → lập một phiếu có hàng theo lô + không theo lô (F5 cũ vẫn chạy) → về tab: phiếu mới đầu bảng tô xanh, toast trên cùng, hộp kết quả; cột "Dòng / Lô" không tính hàng không theo lô; "Người nhận" có tên.
3. Kho → Tồn kho → Nobivac → "Nhận hàng gần nhất" → hộp phiếu chồng trên hộp Chi tiết tồn.
4. Đối tác → một NCC → "Xem tất cả" lịch sử nhập → tab Nhận hàng lọc sẵn NCC đó (web) / phụ đề "Nhà cung cấp: …" (iPhone).
5. iPhone: Thêm → Kho → Nhận hàng: chạm phiếu → "Tóm tắt trước", chạm dòng hàng → sheet lô; "In phiếu" / "Chia sẻ" (D1).
6. Mở thẳng `/warehouse/receipts/<id>/result` trên trình duyệt → hộp phiếu thường.

## Kết quả

### Mốc test (Task 0)
- Lệnh: `cd apps/erp && flutter test test/features/inventory/presentation/goods_receipt test/features/inventory/logic/goods_receipt test/features/inventory/data/goods_receipt test/features/inventory/data/goods_receipt_sql_contract_test.dart test/features/inventory/presentation/hub/warehouse_hub_receipt_entry_test.dart` → **105 passed, 0 failed**.
- Phụ thuộc: đủ `WarehouseWebFrame`, `InventorySubroutePage` (có `_nextRouteIsSubroute`), `WarehouseWebSearchField`.

### Bảng xoá / viết lại (Task 0)
| Tệp | Hành động | Ghi chú |
|---|---|---|
| `widgets/receipt_record_card.dart` | Xoá (Task 5) | Chỉ `receipt_list_page.dart` dùng |
| `receipt_list_page.dart`, `receipt_detail_page.dart`, `receipt_result_page.dart` | Viết lại | Theo Q5, Q6, Q7 |
| `receipt_list_page_test.dart`, `receipt_detail_page_test.dart`, `receipt_result_page_test.dart`, `goods_receipt_routes_test.dart` | Viết lại | Theo Q10–Q16 |
| `goods_receipt_golden_test.dart` | Bỏ phần F4 | Giữ phần lập phiếu (F5); thay bằng `t7f4_golden_test.dart` |
| `goods_receipt_flow_test.dart` | Sửa đoạn sau "Ghi nhận" | Bước 1–3 là F5 |
| `warehouse_hub_receipt_entry_test.dart` | Giữ nguyên | Đã dùng `WarehouseHubPage` (F1) |
| `receipt_history_section_test.dart`, `partner_detail_golden_test.dart`, `partner_push_receipt_back_returns_caller` | Giữ đạt | Không sửa (`partner_push_receipt_back_returns_caller` cập nhật tiêu đề `'Phiếu nhận hàng'` ở 390 và `tab_tap_goes_route` kỳ vọng `WarehouseWebFrame` ở 1280) |

### Kết quả thực hiện (Task 1 → Task 10)

- **SQL (Task 1):**
  - Sửa `supabase/migrations/20261114001_inventory_goods_receipts.sql`: chỉ tăng `v_lot_count` khi `v_prod.tracking_mode = 'lot'`; `list_goods_receipts` trả thêm `lot_count`, `created_by_name`, `supplier_is_system`.
  - Sửa `supabase/tests/inventory_goods_receipts.sql` và `apps/erp/test/features/inventory/data/goods_receipt_sql_contract_test.dart` (12/12 passed).
  - *Lưu ý:* chưa chạy `tools/db_check.sh` theo ràng buộc; người dùng tự chạy `tools/db_check.sh --no-reset inventory_goods_receipts` và `tools/db_check.sh`.
- **Logic & Data (Task 2):**
  - Sửa `goods_receipt_models.dart`, `goods_receipt_repository.dart` (thêm broadcast stream `recorded` — `GoodsReceiptRepository` là `registerLazySingleton` trong `injection.dart` nên không có `dispose` hook, để GC thu hồi), `receipt_list_state.dart`, `receipt_list_cubit.dart`, `receipt_detail_cubit.dart`.
  - Tạo `apps/erp/lib/features/inventory/logic/goods_receipt/receipt_view.dart`.
  - Tạo test & mẫu: `t7f4_samples.dart`, `goods_receipt_models_test.dart`, `receipt_view_test.dart`, `receipt_list_cubit_test.dart`, `receipt_detail_cubit_test.dart`.
- **UI & Routes (Task 3 → Task 7):**
  - Tạo: `receipt_paper.dart`, `receipt_dialog_frame.dart`, `inventory_top_toast.dart`, `receipt_detail_dialog.dart`, `receipt_detail_narrow.dart`, `receipt_line_detail_sheet.dart`, `receipt_result_dialog.dart`, `receipt_result_narrow.dart`, `warehouse_web_blocks.dart`, `receipt_list_wide.dart`, `receipt_list_narrow.dart`.
  - Sửa: `inventory_subroute_page.dart` (`topInset`), `goods_receipt_routes.dart`, `receipt_detail_page.dart`, `receipt_result_page.dart`, `receipt_list_page.dart`.
  - Xoá: `apps/erp/lib/features/inventory/presentation/goods_receipt/widgets/receipt_record_card.dart`.
  - Test UI & route: `receipt_paper_test.dart`, `inventory_top_toast_test.dart`, `receipt_result_flow_test.dart`, cập nhật `inventory_subroute_page_test.dart`, `goods_receipt_routes_test.dart`, `receipt_detail_page_test.dart`, `receipt_result_page_test.dart`, `receipt_list_page_test.dart`, `goods_receipt_flow_test.dart`, `warehouse_hub_routes_test.dart`.
- **PDF In / Chia sẻ (Task 8, D1):**
  - Tạo `receipt_pdf.dart` (tự nạp phông DejaVuSans/Inter/JetBrainsMono, không import `features/sales/**`), `receipt_pdf_runner.dart`, `receipt_pdf_test.dart` (4/4 passed). Gắn `onPrint` / `onShare` vào `ReceiptDetailPage` và `ReceiptResultPage`.
- **Golden & Dọn dẹp (Task 9 → Task 10):**
  - Tạo `apps/erp/test/features/inventory/presentation/golden/t7f4_golden_test.dart` (30/30 passed), cập nhật `goods_receipt_golden_test.dart` (bỏ phần F4).
  - Xoá 8 ảnh `docs/refactor/plans/T7/img/G5-3/*SCR-007*.png` và `*SCR-012*.png`.
  - Kiểm tra cuối (Task 10):
    - `cd apps/erp && flutter test test/features/inventory`: **1096 passed, 0 failed**.
    - `cd apps/erp && flutter test test/features/partner/presentation/partner_detail_golden_test.dart`: **70 passed, 0 failed**.
    - `cd apps/erp && dart analyze lib test`: **exit 0, 28 infos** (1 pre-existing tại `inventory_subroute_page.dart:187`, 27 pre-existing ở `sales`, 0 lỗi/cảnh báo ở file T7-F4).
    - `cd apps/erp && dart run tool/check_feature_imports.dart | grep inventory`: chỉ còn 1 dòng pre-existing `lib/features/inventory/data/reports/reports_repository.dart:3`.

### Đối chiếu ảnh prototype ↔ Flutter

Đã sinh 30 ảnh `docs/refactor/plans/T7/img/T7-F4/flutter-<ca>-<w>.png` qua `t7f4_golden_test.dart --update-goldens` và mở đối chiếu trực tiếp các cặp `proto-*` ↔ `flutter-*`:

| Nhóm cặp | Khổ | Kết quả đối chiếu & lệch có chủ đích |
|---|---|---|
| `receipts__loaded`, `empty`, `loading`, `error`, `filtered`, `search`, `no-result` | 1280 & 390 | Khớp bố cục khung Kho F1 (`WarehouseWebFrame`), cột trái 240 NCC, ô tìm 380 + `+ Lập phiếu nhận`, bảng 6 cột, thẻ ngày iPhone (`Tóm tắt` / `Sổ nhận hàng`). Lệch có chủ đích: (1) bỏ dòng mã phụ `NCC-0012` (theo B5); (2) trạng thái lỗi hiển thị `e.userMessage()` chuẩn hoá; (3) iPhone bỏ thanh trạng thái iOS. |
| `receipts__loaded-1024` | 1024 | Bảng tự cuộn ngang trong vùng chính khi bề rộng bảng < 660 px (hành vi có chủ đích tránh tràn cột). |
| `receipt-detail__loaded`, `loading`, `error`, `not-found` (`1280` & `390`), `saved` (`390`) | 1280 & 390 | Hộp 960 "tờ phiếu như hoá đơn" (`ReceiptPaper`), dải tổng & phân tích giá gốc khớp prototype; iPhone "Tóm tắt trước" có thẻ tổng, dải chi phí, Hàng nhận, Thông tin phiếu, chân `In phiếu \| Chia sẻ`. Lệch có chủ đích: giá trị chiết khấu `−0` hiển thị `0 đ` (theo Q4); lỗi hiển thị `e.userMessage()`. |
| `receipt-line-sheet-390` | 390 | Sheet "Chi tiết dòng hàng" (D2) hiển thị đủ số lượng, lô, hạn dùng, đơn giá gốc và ưu đãi áp dụng. |
| `receipt-result__reached`, `no-prog` | 1280 & 390 | Web 1280 (`receipt-result__reached-1280`, `receipt-result__success-1280`): mở trên tab Nhận hàng với phiếu mới đầu bảng tô nền xanh nhạt + `InventoryTopToast` nổi giữa phía trên nền chắn + hộp 960 có dải "Chương trình đạt mốc" (khi có) và chân `In phiếu \| Xem tồn kho · Nhận tiếp`. **Số đo px (1280×800, sau R3–R4):** hộp kết quả đỉnh `88 px`, đáy `768 px`, cao `680 px` (trước R3: đỉnh `56 px`, cao `712 px`); toast trên rộng `580 px` (`x: 350..930`), đỉnh `12 px` (trước R4: rộng `548 px` `x: 366..914`, đỉnh `16 px` do `VToast` có `margin: symmetric(horizontal: 16, vertical: 4)`) — khớp tuyệt đối với ảnh prototype. iPhone 390: màn "Đã nhận hàng" đóng bằng `×`. |
| `receipt-from-stock-detail-1280` | 1280 | Hộp phiếu 960 chồng trên hộp Chi tiết tồn (`InventorySubroutePage` giữ hộp dưới theo luật F3). |

## Review

**Lượt 1 (2026-12-14, Claude) — còn điểm sửa.** Tự chạy lại: `flutter test` goods_receipt + logic + data + patterns + stock + stock_policy + hub + `t7f4_golden_test` → 576 đạt; `dart analyze lib test` 0 lỗi; `check_feature_imports` không dòng mới. Đọc diff cubit / state / repo / route / trang kết quả: đúng Q3, Q7, Q8, Q12. So ảnh: danh sách web 1280, phiếu 1280 / 390 khớp (lệch có chủ đích như đã ghi).

| # | Mức | Chỗ | Lỗi | Sửa | Trạng thái |
|---|---|---|---|---|---|
| R1 | Chặn | `supabase/tests/inventory_goods_receipts.sql` (khối T7-F4) | `update iam.memberships set display_name = …` — bảng `iam.memberships` **không có** cột `display_name` ⇒ test SQL ném lỗi. `iam._member_display_name` đọc `platform_user_profiles` → `auth.users.raw_user_meta_data` (`last_name` + `first_name`) → email | Bỏ câu đó; thay bằng `update auth.users set raw_user_meta_data = '{"last_name":"Phạm Thu","first_name":"Hà"}'::jsonb where id = v_owner_id;` và kiểm `created_by_name = 'Phạm Thu Hà'` (không chỉ khác rỗng) | ✅ Đã sửa |
| R2 | Chặn | cùng khối | Cả khối `do $$` là một giao dịch ⇒ mọi phiếu có `created_at` = `now()` như nhau; kiểm `receipts->0` / `->1` dựa vào thứ tự là ngẫu nhiên (còn lẫn phiếu các ca trước) | Tìm dòng theo `receipt_id` (`jsonb_path_query_first` hoặc `select … from jsonb_array_elements(...) e where e->>'receipt_id' = …`) cho phiếu hỗn hợp (lot_count 2, is_system false) và phiếu Mua lẻ (lot_count 0, is_system true) | ✅ Đã sửa |
| R3 | Lệch ảnh | `goods_receipt_routes.dart` `:id/result` + `inventory_subroute_page.dart` | Hộp kết quả 1280 đỉnh y = 56; prototype y = 88 (nền chắn đệm 32 + `margin-top: 56`), đáy y = 768 cả hai ⇒ hộp Flutter cao hơn 32 | Đỉnh = 88, cao tối đa = màn − 88 − 32 (đáy 768). Sửa test `top_inset_aligns_top` theo số mới, chụp lại golden `receipt-result__*-1280` | ✅ Đã sửa |
| R4 | Lệch ảnh | `inventory_top_toast.dart` | Ảnh Flutter toast x 366…914 (rộng 548), đỉnh 16; prototype x 350…930 (rộng 580), đỉnh 12 — code ghi `width: 580`, `top: 12` nhưng ảnh không ra số đó (bị ép bởi ràng buộc / đệm ngoài) | Tìm chỗ ép (`VToast` margin `16`/`4`), bù ở `inventory_top_toast.dart` (`top: 8`, `width: 612`) để hộp toast hiển thị đúng rộng 580, đỉnh 12; thêm kiểm kích thước `getRect` vào `inventory_top_toast_test` | ✅ Đã sửa |

Ghi chú: Task 9 báo "đã mở so từng cặp" nhưng không ghi R3, R4 — lượt sau ghi số đo (px) từng cặp có lệch vào "Đối chiếu ảnh".

**Lượt 2 (2026-12-14, Claude) — đạt.** R1, R2: khối T7-F4 test SQL đặt tên qua `auth.users.raw_user_meta_data`, kiểm `created_by_name = 'Phạm Thu Hà'`, tìm dòng theo `receipt_id` (khối `declare … begin … end;` lồng đúng cú pháp) — **chưa chạy thật**, người dùng chạy `tools/db_check.sh --no-reset inventory_goods_receipts` rồi `tools/db_check.sh`. R3: `topInset: 88`, golden hộp kết quả 88…768 khớp proto. R4: bù lề `VToast` trong `inventory_top_toast.dart`, toast 350…930 đỉnh 12 khớp proto, test `getRect` có. Tự chạy lại goods_receipt + patterns + stock_policy + `t7f4_golden_test` + SQL contract → 249 đạt; analyze inventory 0 lỗi.

## Ánh xạ phần tử → Flutter

### Web tab Nhận hàng (`receipt-web.js:11-43`, `t7.css:536-539, 573-575, 608-632, 1058, 1070-1084`)

| Phần tử prototype | Flutter | CSS |
|---|---|---|
| `.t7hw-card.t7rl-split` | `Container(surface, viền 1 borderDefault, bo 12, clip)` + `Row(crossStretch)` | `:1075` |
| `.t7rl-side` | `SizedBox(240)` đệm 12/8 khe 2, vạch phải 1 | `:1076` |
| `.t7rl-side p` "Nhà cung cấp" | 12/18 w700 `textSecondary`, lề 4/8/8/8 | `:1077` |
| `.t7rl-side a` | `InkWell` bo 8, ≥ 40, đệm 8, khe 8; 13/18 w600 `textSecondary`; rê nền `background` chữ `textPrimary` | `:1078, 1081` |
| `.t7rl-side a em` | 12 w400 `textMuted` (chọn: `textBrand`) | `:1080, 1083` |
| `.t7rl-side a.is-on` | nền `surfaceBrand`, chữ `textBrand` | `:1082` |
| `.t7k-tool` | đệm 12/16, `Row(spaceBetween, khe 16)` | `:1058` |
| `.t7hw-search.t7rl-search` | `WarehouseWebSearchField(width 380)` (cao 40 sẵn) — viền 1 `borderInput`, bo input, icon 20, chữ 14/22, `kbd` "/" mono 12/18 w600 `textMuted` viền 1 bo 4 đệm 0/6 | `:536-539, 1070` |
| nút "Lập phiếu nhận" | `VButton.primary(icon: VIcons.plus 18)` | `:1069` |
| `.t7sw-table th` | đầu 40 nền `background` vạch trên + dưới, đệm 0/12, 12/18 w700 `textSecondary` | `:609` |
| `.t7sw-table td` | cao 56, đệm 8/12, vạch dưới, 14 `textPrimary` | `:610` |
| `.t7rl-table td:first-child` | đệm trái 16 | `:1071` |
| `.t7rl-no b` / `small` | mono 14 w600 / 12/16 w400 `textSecondary` | `:1072-1074` |
| `.t7sw-chev` | cột 38, `chevronRight` 18 `textMuted` | `:625` |
| rê / `.t7rd-new` | nền `background` / `surfaceBrand` | `:612, 1303` |
| `.t7sw-foot` | đệm 12/16, 13 w400 `textSecondary` | `:626` |
| `.t7sw-none` | vạch trên, đệm 48/16, khe 4; b 16/24 w700; span 14 `textSecondary` lề dưới 12 | `:630-632` |
| `.t7hw1-start` | đệm 20/16, khe 12; h2 16/24 **w600**; p 14/20 w400 lề 4/0/12 | `:573-575` |
| `.t7hw-ic` / `--danger` | 36 bo 8; `surfaceBrand`/`primary` · `dangerBg`/`danger`; icon 20 | `:546, 572` |
| khung xương | cao 14 bo 4 rộng 120/80/50/100/90 | `receipt-web.js:31` |

### Hộp phiếu web + tờ phiếu (`receipt-view-web.js:11-69`, `t7.css:649-650, 672-686, 1224, 1232-1251, 1287-1309`)

| Phần tử prototype | Flutter | CSS |
|---|---|---|
| `.t7sd-dialog.t7rd` | `InventorySubroutePage(maxWidth 960, background canvas)` (bo 16, e4, nền chắn) | `:672-673, 1300` |
| `.t7rd--result` | `topInset: 56`, cao tối đa màn − 88 | `:1305` |
| `.t7sd-dialog__h` | nền `surface`, đệm 24/20/24/16, vạch dưới 1, `Row(crossStart, khe 12)` | `:674` |
| `.t7sd-title h2` / `small` | 22/30 w700 (số phiếu mono) / 14/20 w400 `textSecondary` | `:649-650` |
| `.t7-icon-btn` "Đóng" | `IconButton` 40, `VIcons.close` 20 | — |
| `.t7sd-dialog__b` | nền canvas, đệm 20/24, khe 16, cuộn | `:675` |
| `.t7sd-dialog__f` | nền `surface`, vạch trên 1, đệm 14/24, khe 8 | `:683` |
| `.t7sd-center` | đệm 40/16, khe 6, giữa; b 16/24 w700; p 14/20 `textSecondary` lề dưới 10 | `:684-686` |
| `.t7rd-reached` | viền 1 `warning`, bo 12, nền `warningBg`, đệm 12/16, khe 12; icon 20 `warning`; b 13 w700 `warning`; câu 13 `textPrimary` | `:1306-1309` |
| `.t7ln4-paper.t7rd-paper` | nền `surface`, viền 1, bo 12, đệm 20/24 | `:1232, 1301` |
| `.t7ln4-top` | `Row(spaceBetween, khe 24)`, đệm dưới 16, vạch dưới 2 `textPrimary`; b 18/26 w700 | `:1233-1236` |
| `.t7rd-paper .t7ln4-top dl` | `Table` 4 cột `IntrinsicColumnWidth`, khe 2/16, 13; dt `textSecondary`; dd w600 phải | `:1237-1238, 1301` |
| `.t7ln4-t th` | đệm 10/8, 12 w700 `textSecondary`, vạch dưới 1 `borderStrong` | `:1240` |
| `.t7ln4-t td` | đệm 12/8, 13 `textPrimary`, canh trên, vạch dưới gạch đứt 1 `borderDefault` | `:1241` |
| `.t7ln4-t td > b` / `small` | w600 / 12 `textSecondary` | `:1243` |
| `.t7ln-offer` | 12/18 w600 `info` | `:1224` |
| `.t7rv-lot` | 12/18 w400 `textSecondary`, lề trên 2 | `:1287` |
| `.t7rv-minus` | `success` | `:1288` |
| `.t7ln4-tot.t7rd-tot` | rộng 320, canh phải, lề trên 12, khe 6; dòng 13 `textSecondary`, b w600 `textPrimary` | `:1248-1250, 1302` |
| `.is-total` | đệm trên 8, vạch trên 2 `textPrimary`, b 18 w700 | `:1251` |
| `.t7rd-toast` | `showInventoryTopToast`: top 12, rộng 580, giữa | `:1304` |
| `.t7-toast` | `VToast` success (nền `toastSurface`, icon tròn 26 `primary`, chữ 14/22 w600 `surface`, × 44) | `:203-210` |

### iPhone sổ nhận hàng (`receipt.js:132-160`, `t7.css:1747-1767`)

| Phần tử prototype | Flutter | CSS |
|---|---|---|
| `.t7rcm-add` | nút tròn 40 nền `primary`, icon plus 22 `surface`, lề phải 4 | `:1747` |
| `.t7rcm-tools` | nền `surface`, vạch dưới 1, đệm 12/16 | `:1748` |
| `.t7rcm-search` | cao 40, đệm 0/2/0/12, bo 10, nền `neutral150`, viền 1 trong suốt; focus viền `primary` nền `surface`; icon 18 `textSecondary` khe 8 | `:1749-1750` |
| input | 14/20 w500 `textPrimary` | `:1751` |
| `.t7rcm-clear` | 36, icon 18 `textSecondary` | `:1753` |
| `.t7rcm-scroll` | đệm dưới 32 | `:1754` |
| `.t7rcm-cap` | 12/16 w400 `textSecondary`, lề 14/16/8 | `:1755` |
| `.t7rcm-list` | nền `surface`, vạch trên + dưới 1 | `:1756` |
| `li` | đệm 12/16, `Row(crossStart, khe 12)`; vạch giữa lùi 68 | `:1757-1758` |
| `.t7rcm-date` | rộng 40, đệm 4/0, bo 8, nền `neutral150`; b mono 17/20 w700; small 11/14 w600 `textSecondary` | `:1759-1761` |
| `.t7rcm-txt` | `Column(khe 1)`; b 15/20 w600 ellipsis; span 13/18 w400 `textSecondary` | `:1762-1764` |
| `.t7rcm-amt` | mono 15/20 w700 | `:1765` |
| `.t7rcm-msg` | đệm 32/16, khe 8, giữa; p 14/20 `textSecondary` | `:1766-1767` |

### iPhone phiếu + kết quả (`receipt-mobile.js:20-36, 124-160`, `t7.css:1777-1858`)

| Phần tử prototype | Flutter | CSS |
|---|---|---|
| `.t7rf-scroll` | đệm 12/16/24 | `:1777` |
| `.t7rf-bottom` | nền `surface`, vạch trên 1, đệm 12/16 + an toàn đáy (prototype 30), khe 8 | `:1778` |
| `.t7rf-row2` | lưới 2 cột khe 8 | `:1782` |
| `.t7rf-sec` | 13/18 w600 `textSecondary`, lề 18/4/8/4; span w500 | `:1783-1784` |
| `.t7rf-group` | viền 1, bo 12, nền `surface`, cắt góc | `:1789` |
| `.t7rf-group li` | ≥ 52, đệm 10/8/10/16, khe 10; vạch giữa lùi 16 | `:1791-1793` |
| `li > b` | 15 w700 `textPrimary` | `:1795` |
| `.t7rf-gl` | `Expanded(Column(khe 2))`; b 15/20 w600; span 13/18 w400 `textSecondary` | `:1796-1798` |
| `.t7rf-off` | 12/16 w600 `textBrand` | `:1858` |
| `.t7rf-kv` | đệm phải 16; nhãn 14 `textSecondary`; giá trị 14 w600 | `:1801-1803` |
| `.t7rf-linkt` | `textBrand` | `:1804` |
| `.t7rf-chev` | 18 `textMuted` | `:1788` |
| `.t7rf-strip` | lưới 3 cột khe 8; ô đệm 10 viền 1 bo 10 `surface` khe 2; small 11/14 w600; b mono 12/16 w700 | `:1841-1844` |
| `.t7rf-hero` | đệm 16, viền 1, bo 12, `surface`, khe 2; badge lề dưới 10; small 12/16 w600; b mono 28/34 w700; span 13/18 | `:1853-1857` |
| `.t7-badge--sm` | đệm 2/8, 12/18 w600, bo pill | `t7.css:121-122` |
| `.t7rf-res` | giữa, đệm trên 8; h2 20/26 w700 lề 12/0/4; p 13/18 `textSecondary` | `:1845, 1847-1848` |
| `.t7rf-okic` | tròn 64 `successBg`, icon 34 `success` | `:1846` |
| `.t7rf-reach` | lề trên 16, đệm 10/12, bo 12, `warningBg`, wrap khe 4/8; b 13 w600; nút chữ 13 w600 `textBrand` | `:1849-1851`, `t7.css:477` |

## Code prototype (chép nguyên văn)

### Web — tab Nhận hàng — `app/receipt-web.js:1-43`

```js
// SCR-007 Phiếu nhận hàng — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA3 "Cột nhà cung cấp bên trái"). iPhone giữ receipt.js.
// Là tab "Nhận hàng" của trang Kho web (hub-web.js kho()): bấm tab hiện thẳng danh sách, không có bước bấm thêm.
// Thẻ chia hai: cột trái 240 "Nhà cung cấp" (Tất cả NCC + từng NCC kèm số phiếu, bấm để lọc — thay dropdown "Tất cả NCC" của Flutter);
// phải: hàng công cụ ô tìm + nút chính DUY NHẤT "+ Lập phiếu nhận" (bỏ nút "+ Nhận hàng" đầu trang Kho, nút nhỏ app bar và nút nổi trùng của Flutter);
// bảng Số phiếu (tên NCC nhỏ bên dưới) · Ngày nhận · Dòng / Lô · Người nhận · Tổng giá gốc · ›; bấm dòng mở chi tiết phiếu (SCR-010).
import { button, esc, icon, skeleton } from './ds.js';
import { kho } from './hub-web.js';
import { RECEIPTS, SUPPLIERS } from './receipt.js';

const vnd = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const addBtn = () => button('Lập phiếu nhận').replace('<span>Lập phiếu nhận</span>', `${icon('plus')}<span>Lập phiếu nhận</span>`);
const search = (value = '') => `<label class="t7hw-search t7rl-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="Tìm theo số phiếu, chứng từ, NCC...">${value ? `<button type="button" class="t7sw-x" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '<kbd>/</kbd>'}</label>`;
const head = '<thead><tr><th>Số phiếu</th><th>Ngày nhận</th><th class="is-num">Dòng / Lô</th><th>Người nhận</th><th class="is-num">Tổng giá gốc</th><th></th></tr></thead>';

/** Cột NCC: Tất cả + từng NCC (số phiếu); sel = id NCC đang lọc hoặc null. */
function side(sel) {
  const n = (s) => RECEIPTS.filter((r) => r.supplier === s.name).length;
  const item = (label, count, on) => `<a class="${on ? 'is-on' : ''}"${on ? ' aria-current="true"' : ''}><span>${esc(label)}</span><em>${count}</em></a>`;
  return `<nav class="t7rl-side" aria-label="Lọc theo nhà cung cấp"><p>Nhà cung cấp</p>${item('Tất cả NCC', RECEIPTS.length, !sel)}${SUPPLIERS.map((s) => item(s.name, n(s), s.id === sel)).join('')}</nav>`;
}
const row = (r) => `<tr><td><span class="t7rl-no"><b class="t7-mono">${esc(r.no)}</b><small>${esc(r.supplier)}</small></span></td><td><span class="t7-mono">${esc(r.date)}</span></td><td class="is-num"><span class="t7-mono">${r.lines} / ${r.lots}</span></td><td>${esc(r.by)}</td><td class="is-num"><b class="t7-mono">${vnd(r.total)}</b></td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`;

/** state: loaded | supplier | search | no-result | empty | loading | error (như receiptListPage). */
export function webReceiptListPage(state, { staff = false } = {}) {
  const wrap = (inner) => kho(staff ? 'staff' : 'loaded', 'movement', !staff, inner);
  const start = (ic, tone, title, desc, action) => wrap(`<section class="t7hw-card t7hw1-start"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><div><h2>${esc(title)}</h2>${desc ? `<p>${esc(desc)}</p>` : ''}${action}</div></section>`);
  if (state === 'empty') return start('inbox', '', 'Chưa có phiếu nhận hàng nào.', '', addBtn());
  if (state === 'error') return start('error', 'danger', 'Không tải được danh sách phiếu nhận.', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', button('Thử lại', { variant: 'secondary' }));
  const card = (sel, query, body) => wrap(`<section class="t7hw-card t7rl-split">${side(sel)}<div class="t7rl-main"><div class="t7k-tool">${search(query)}${addBtn()}</div>${body}</div></section>`);
  if (state === 'loading') {
    const sk = `<tr>${[120, 80, 50, 100, 90, 0].map((w) => `<td>${w ? skeleton(14, { radius: 4, w: `${w}px` }) : ''}</td>`).join('')}</tr>`;
    return wrap(`<section class="t7hw-card"><div class="t7k-tool">${search()}${addBtn()}</div><table class="t7sw-table t7rl-table">${head}<tbody>${sk.repeat(5)}</tbody></table></section>`);
  }
  const sup = state === 'supplier' ? SUPPLIERS[0] : null;
  const query = { search: '1128', 'no-result': 'xyz' }[state] || '';
  let rows = RECEIPTS;
  if (sup) rows = rows.filter((r) => r.supplier === sup.name);
  if (query) rows = rows.filter((r) => `${r.no} ${r.supplier}`.toLowerCase().includes(query));
  const body = rows.length
    ? `<table class="t7sw-table t7sw-table--click t7rl-table">${head}<tbody>${rows.map(row).join('')}</tbody></table><footer class="t7sw-foot">Hiển thị ${rows.length} / ${RECEIPTS.length} phiếu nhận</footer>`
    : `<div class="t7sw-none"><b>Không tìm thấy phiếu nhận phù hợp.</b><span></span>${button('Xóa tìm kiếm và bộ lọc', { variant: 'secondary' })}</div>`;
  return card(sup?.id || null, query, body);
}
```

### Web — hộp phiếu / kết quả, tờ phiếu — `app/receipt-view-web.js:1-69`

```js
// SCR-012 Kết quả nhận hàng + SCR-011 Phiếu nhận đã ghi — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Tờ phiếu như hoá đơn"). iPhone giữ receipt.js.
// Web không có trang kết quả (quy tắc 2026-12-02): ghi xong về tab "Nhận hàng" — phiếu vừa ghi đứng đầu bảng (nền xanh nhạt), toast giữa phía trên (hộp lùi xuống dưới toast),
// mở sẵn hộp 960 phiếu vừa ghi. Hộp = tờ phiếu như bước 2/3 (chỉ đọc): đầu phiếu NCC + mã | Số phiếu, Số chứng từ, Ngày nhập, Kho, Người nhận;
// bảng Hàng hoá · Lô · SL nhận · Giá mua · Chi phí · Chiết khấu · Giá gốc · Đơn giá gốc; khối tổng Giá mua / Chi phí / Chiết khấu / Tổng giá gốc.
// Chân kết quả: In phiếu | Xem tồn kho · Nhận tiếp. Đạt mốc: dải vàng "Chương trình đạt mốc" + "Xem chương trình" (🆕 Flutter chưa có lối).
// Mở từ bảng phiếu (SCR-011): cùng hộp, không toast, chân In phiếu | Đóng.
import { button, esc, icon, skeleton } from './ds.js';
import { DETAIL_COST, DETAIL_LINES, LINE_SETS, RECEIPTS, SUPPLIERS, costBreakdown, offerText } from './receipt.js';
import { webReceiptListPage } from './receipt-web.js';

const g = (n) => Math.round(n).toLocaleString('de-DE');
const tot = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const offerOf = offerText;
const lotsOf = (l) => (l.lotTracked
  ? l.lots.map((z) => `<span class="t7rv-lot"><span class="t7-mono">${esc(z.code)}</span> · HSD <span class="t7-mono">${esc(z.exp)}</span> · <span class="t7-mono">${z.qty}</span> ${esc(l.unit)}</span>`).join('')
  : '<span class="t7rv-lot">Không theo lô</span>');
const F = 300000; const D = 150000;
const lines = LINE_SETS.done;
const lotCount = lines.reduce((a, l) => a + (l.lotTracked ? l.lots.length : 0), 0);
const s = SUPPLIERS[0];

const dialog = (no, head, body, foot, cls = '') => `<div class="sh-scrim sh-scrim--dialog"><section class="t7sd-dialog t7rd${cls}" role="dialog" aria-modal="true" aria-label="Phiếu nhận ${esc(no)}">
  <header class="t7sd-dialog__h">${head}<button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
  <div class="t7sd-dialog__b">${body}</div><footer class="t7sd-dialog__f">${foot}</footer></section></div>`;
// PN-261201-02 = phiếu vừa ghi (LINE_SETS.done, HĐ 0001523); PN-261201-01 = phiếu sáng 01/12 mở từ bảng (DETAIL_LINES, HĐ 0001498, 9.845.000 đ) — rà luồng 2026-12-06.
const SLIP = { 'PN-261201-02': { lines, F, D, doc: 'HĐ 0001523' }, 'PN-261201-01': { lines: DETAIL_LINES, F: DETAIL_COST.freight, D: DETAIL_COST.discount, doc: 'HĐ 0001498' } };
const title = (no) => `<div class="t7sd-title"><h2>Phiếu nhận <span class="t7-mono">${esc(no)}</span></h2><small>${esc(s.name)} · <span class="t7-mono">${SLIP[no].doc}</span> · 01/12/2026</small></div>`;

/** Tờ phiếu chỉ đọc. */
function paper(no, by) {
  const { lines, F, D, doc } = SLIP[no];
  const b = costBreakdown(lines, F, D);
  const rows = b.rows.map((r) => `<tr><td><b>${esc(r.l.name)}</b><small>${esc(r.l.code)}${offerOf(r.l) ? ` · <span class="t7ln-offer">${esc(offerOf(r.l))}</span>` : ''}</small>${lotsOf(r.l)}</td>
    <td class="is-num t7-mono">${tot(r.l)} ${esc(r.l.unit)}${r.l.free ? `<small>gồm ${r.l.free} tặng</small>` : ''}</td><td class="is-num t7-mono">${g(r.purchase)}</td>
    <td class="is-num t7-mono">+${g(r.freight)}</td><td class="is-num t7-mono t7rv-minus">−${g(r.discount)}</td><td class="is-num t7-mono"><b>${g(r.landed)}</b></td><td class="is-num t7-mono">${g(r.unit)}<small>/ ${esc(r.l.unit)}</small></td></tr>`).join('');
  return `<section class="t7ln4-paper t7rd-paper">
    <header class="t7ln4-top"><div><b>${esc(s.name)}</b><small class="t7-mono">${esc(s.code)}</small></div><dl><dt>Số phiếu</dt><dd class="t7-mono">${esc(no)}</dd><dt>Số chứng từ</dt><dd class="t7-mono">${doc}</dd><dt>Ngày nhập</dt><dd class="t7-mono">01/12/2026</dd><dt>Kho</dt><dd>Kho chính</dd><dt>Người nhận</dt><dd>${esc(by)}</dd></dl></header>
    <table class="t7ln4-t t7rv-t"><thead><tr><th>Hàng hoá · Lô</th><th class="is-num">SL nhận</th><th class="is-num">Giá mua</th><th class="is-num">Chi phí</th><th class="is-num">Chiết khấu</th><th class="is-num">Giá gốc</th><th class="is-num">Đơn giá gốc</th></tr></thead><tbody>${rows}</tbody></table>
    <div class="t7ln4-tot t7rd-tot"><div><span>Giá mua</span><b class="t7-mono">${g(b.purchaseTotal)} đ</b></div><div><span>Chi phí thu mua</span><b class="t7-mono">+${g(F)} đ</b></div><div><span>Chiết khấu thương mại</span><b class="t7-mono">−${g(D)} đ</b></div><div class="is-total"><span>Tổng giá gốc</span><b class="t7-mono">${g(b.landedTotal)} đ</b></div></div></section>`;
}

/** SCR-012 web. state: success | reached */
export function webReceiptResult(state) {
  const no = 'PN-261201-02';
  const landed = costBreakdown(lines, F, D).landedTotal;
  const newRow = `<tr class="t7rd-new"><td><span class="t7rl-no"><b class="t7-mono">${no}</b><small>${esc(s.name)}</small></span></td><td><span class="t7-mono">01/12/2026</span></td><td class="is-num"><span class="t7-mono">${lines.length} / ${lotCount}</span></td><td>Phạm Thu Hà</td><td class="is-num"><b class="t7-mono">${g(landed)} đ</b></td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`;
  const page = webReceiptListPage('loaded').replace('<tbody>', `<tbody>${newRow}`).replace(/Hiển thị (\d+) \/ (\d+)/, (m, a, c) => `Hiển thị ${+a + 1} / ${+c + 1}`);
  const reached = state === 'reached'
    ? `<div class="t7rd-reached">${icon('alert')}<span><b>Chương trình đạt mốc</b>Chiết khấu đạt mốc · An Việt 2026 — có thể ghi nhận chiết khấu.</span>${button('Xem chương trình', { variant: 'secondary', size: 'small' })}</div>` : '';
  const foot = `${button('In phiếu', { variant: 'tertiary' })}<span class="t7-grow"></span>${button('Xem tồn kho', { variant: 'secondary' })}${button('Nhận tiếp')}`;
  const toast = `<div class="t7-toast t7-toast--success t7rd-toast" role="status"><span class="t7-toast__icon">${icon('check')}</span><span class="t7-toast__msg">Đã ghi nhận phiếu ${no} · tồn kho đã tăng</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
  return { page, overlay: dialog(no, title(no), `${reached}${paper(no, 'Phạm Thu Hà')}`, foot, ' t7rd--result') + toast };
}

/** SCR-011 web (mở từ bảng phiếu). state: loaded | loading | not-found | error */
export function webReceiptDetail(state) {
  const r = RECEIPTS[0];
  const page = webReceiptListPage('loaded');
  const close = `${button('In phiếu', { variant: 'tertiary', disabled: state !== 'loaded' })}<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}`;
  if (state === 'loaded') return { page, overlay: dialog(r.no, title(r.no), paper(r.no, r.by), close) };
  const head = `<div class="t7sd-title"><h2>Phiếu nhận <span class="t7-mono">${esc(r.no)}</span></h2></div>`; // cùng tiêu đề ca Phiếu (rà luồng 2026-12-06)
  const center = (ic, tone, t, d, act = '') => `<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`;
  const body = {
    loading: `${skeleton(120, { radius: 12 })}${skeleton(220, { radius: 12 })}`,
    'not-found': center('inbox', '', 'Không tìm thấy phiếu nhận hàng.', 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.'),
    error: center('error', 'danger', 'Đã có lỗi xảy ra khi tải phiếu nhận.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })),
  }[state];
  return { page, overlay: dialog(r.no, head, body, close) };
}
```

### Dữ liệu mẫu + luật (SUPPLIERS, RECEIPTS, DETAIL_LINES, offerText, costBreakdown) — `app/receipt.js:10-86`

```js
// ---------------------------------------------------------------- dữ liệu mẫu (nhà cung cấp, sản phẩm như prototype cũ / Theme 3)
export const SUPPLIERS = [
  { id: 'av', name: 'Công ty TNHH Thú y An Việt', code: 'NCC-0012' },
  { id: 'md', name: 'Đại lý Thuốc thú y Minh Dũng', code: 'NCC-0007' },
  { id: 'pn', name: 'Công ty CP Dược thú y Phương Nam', code: 'NCC-0021' },
  { id: 'le', name: 'Mua lẻ / khác', code: null },
];
export const RECEIPTS = [
  { id: 'r1', no: 'PN-261201-01', supplier: 'Công ty TNHH Thú y An Việt', lines: 3, lots: 2, total: 9845000, date: '01/12/2026', by: 'Phạm Thu Hà' },
  { id: 'r2', no: 'PN-261128-02', supplier: 'Đại lý Thuốc thú y Minh Dũng', lines: 2, lots: 2, total: 7460000, date: '28/11/2026', by: 'Phạm Thu Hà' },
  { id: 'r3', no: 'PN-261124-01', supplier: 'Công ty CP Dược thú y Phương Nam', lines: 1, lots: 0, total: 1488000, date: '24/11/2026', by: 'Lê Quốc Bảo' },
  { id: 'r4', no: 'PN-261120-03', supplier: 'Công ty TNHH Thú y An Việt', lines: 2, lots: 1, total: 4662000, date: '20/11/2026', by: 'Phạm Thu Hà' },
  { id: 'r5', no: 'PN-261115-01', supplier: 'Mua lẻ / khác', lines: 1, lots: 1, total: 1392000, date: '15/11/2026', by: 'Lê Quốc Bảo' },
];
const plain = (n) => Math.round(n).toLocaleString('de-DE');
const vnd = (n) => `${plain(n)} đ`;

/**
 * Dòng phiếu nháp. lots: [{code, exp, mfg, qty}] (qty gồm hàng tặng); paid = tổng − tặng. hint: ưu đãi NCC. rebate: chương trình đạt mốc mà dòng được tính vào.
 * Rà luồng 2026-12-06 (người dùng chốt): An Việt mỗi lúc chỉ một chương trình → phiếu An Việt chỉ có "Chiết khấu đạt mốc · An Việt 2026" (không giảm bậc, không tặng);
 * các ca giảm bậc / tặng của màn sửa dòng vẽ bằng NCC khác (EDITOR_CASES).
 */
const AV_REBATE = { kind: 'rebate', name: 'Chiết khấu đạt mốc · An Việt 2026', lines: ['Số lượng nhập lần này được tính vào tiến độ chương trình; giá mua không đổi.'] };
export const DRAFT_LINES = [
  { key: 'l1', name: 'Nobivac DHPPi', code: 'SP-000184', unit: 'hộp', lotTracked: true, expiryRequired: true, price: 180000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026',
    lots: [{ code: 'DH2602', exp: '28/02/2028', qty: 40 }, { code: 'DH2604', exp: '30/04/2028', qty: 20 }], hint: AV_REBATE },
  { key: 'l2', name: 'Amox 500', code: 'SP-000066', unit: 'hộp', lotTracked: false, price: 92000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026', lots: [{ code: '', exp: '', qty: 24 }], hint: AV_REBATE },
  { key: 'l3', name: 'Tylosin 20%', code: 'SP-000122', unit: 'lọ', lotTracked: true, expiryRequired: true, price: 70000, free: 0, tier: null, lots: [{ code: 'TY2610', exp: '', qty: 12 }], hint: null },
];
/** Ca ưu đãi của màn sửa dòng (SCR-084) — NCC khác An Việt. sup: id trong SUPPLIERS. */
export const EDITOR_CASES = {
  lots: { sup: 'pn', line: { key: 'e1', name: 'Frontline Plus chó 10–20kg', code: 'SP-000203', unit: 'tuýp', lotTracked: true, expiryRequired: true, price: 125000, free: 2, tier: null,
    lots: [{ code: 'FP2611', exp: '30/11/2028', qty: 12 }, { code: 'FP2612', exp: '31/12/2028', qty: 10 }], hint: { kind: 'free', name: 'Mua 10 tặng 1 Frontline · Phương Nam', lines: ['Tặng 2 tuýp (mua 10 tặng 1)'] } } },
  untracked: { sup: 'md', line: { key: 'e2', name: 'Amox 500', code: 'SP-000066', unit: 'hộp', lotTracked: false, price: 95000, free: 0, tier: 3, lots: [{ code: '', exp: '', qty: 120 }],
    hint: { kind: 'tier', name: 'Giảm theo bậc Amox · Minh Dũng', lines: ['Đang áp bậc từ 100: giảm 3%', 'Nhập thêm 180 hộp để được giảm 5%'] } } },
};
EDITOR_CASES['free-error'] = EDITOR_CASES.lots;
EDITOR_CASES['offer-loading'] = { sup: 'av', line: DRAFT_LINES[0] };
/**
 * PN-261201-01 (phiếu An Việt ghi sáng 01/12, trước 09:41 — đã có trong tồn, thẻ kho, báo cáo và tiến độ chương trình; mở từ danh sách): 3 dòng, 2 lô;
 * giá mua 9.588.000 + chi phí 257.000 = giá gốc 9.845.000 (khớp RECEIPTS r1). Rà luồng 2026-12-07 (người dùng chốt): Nobivac một lô DH2507, Royal Canin thay Amox (Amox 41 hộp không đổi).
 */
export const DETAIL_LINES = [
  { key: 'd1', name: 'Nobivac DHPPi', code: 'SP-000184', unit: 'hộp', lotTracked: true, expiryRequired: true, price: 180000, free: 0, tier: null, rebate: 'Chiết khấu đạt mốc · An Việt 2026',
    lots: [{ code: 'DH2507', exp: '30/11/2027', qty: 35 }] },
  { key: 'd2', name: 'Royal Canin Mini Adult 2kg', code: 'SP-000031', unit: 'gói', lotTracked: false, price: 342000, free: 0, tier: null, lots: [{ code: '', exp: '', qty: 9 }] },
  { key: 'd3', name: 'Tylosin 20%', code: 'SP-000122', unit: 'lọ', lotTracked: true, expiryRequired: true, price: 70000, free: 0, tier: null, lots: [{ code: 'TY2511', exp: '11/2027', qty: 3 }] },
];
export const DETAIL_COST = { freight: 257000, discount: 0 };
/** "Giảm 5% · tặng 2 hộp" / "Tính vào Chiết khấu đạt mốc · An Việt 2026" — dùng chung các bản. */
export const offerText = (l) => { const p = []; if (l.tier) p.push(`Giảm ${l.tier}%`); if (l.free) p.push(`tặng ${l.free} ${l.unit}`); if (l.rebate) p.push(`Tính vào ${l.rebate}`); return p.join(' · '); };
const totalQty = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const paidQty = (l) => totalQty(l) - l.free;
export const purchaseOf = (l) => { const g = paidQty(l) * l.price; return g - (l.tier ? Math.round(g * l.tier / 100) : 0); };
const tierOf = (l) => (l.tier ? Math.round(paidQty(l) * l.price * l.tier / 100) : 0);
/** lineInvalidReason (receipt_line_rules.dart) — rút gọn cho dữ liệu mẫu. */
export function invalidReason(l) {
  if (!l.lots.length || totalQty(l) === 0) return 'Nhập số lượng nhận.';
  if (l.lotTracked) for (const x of l.lots) {
    if (!x.code.trim()) return 'Nhập mã lô';
    if (l.expiryRequired && !x.exp.trim()) return 'Nhập hạn dùng';
  }
  if (!l.price) return 'Nhập giá mua';
  return null;
}
/** offerSummary: "Giảm 5% · tặng 2 hộp". */
const offerSummary = (l) => offerText(l) || null;
/** computeReceiptCost: phân bổ chi phí / chiết khấu theo giá mua dòng. */
export function costBreakdown(lines, freight, discount) {
  const purchaseTotal = lines.reduce((s, l) => s + purchaseOf(l), 0);
  const rows = lines.map((l) => {
    const p = purchaseOf(l); const share = purchaseTotal ? p / purchaseTotal : 0;
    const f = Math.round(freight * share); const d = Math.round(discount * share);
    return { l, purchase: p, tier: tierOf(l), freight: f, discount: d, landed: p + f - d, unit: (p + f - d) / totalQty(l) };
  });
  return { purchaseTotal, landedTotal: purchaseTotal + freight - discount, rows, tooLarge: discount > purchaseTotal + freight };
}
```

### Dữ liệu mẫu — LINE_SETS.done (PN-261201-02) — `app/receipt.js:220-225`

```js
export const LINE_SETS = {
  first: [{ ...DRAFT_LINES[2], lots: [{ code: '', exp: '', qty: 0 }], price: 0 }],
  several: DRAFT_LINES,
  done: DRAFT_LINES.map((l) => (l.key === 'l3' ? { ...l, lots: [{ code: 'TY2610', exp: '31/10/2028', qty: 12 }] } : l)),
  empty: [],
};
```

### iPhone — sổ nhận hàng — `app/receipt.js:132-160`

```js
/**
 * SCR-007 iPhone (chốt Impeccable Live 2026-12-04, PA3 "Sổ nhận hàng"). App bar "Phiếu nhận hàng" (+ phụ đề "Nhà cung cấp: …" khi lọc)
 * + nút tròn xanh "+" (Nhận hàng) — bỏ nút nổi. Dải trắng: chỉ ô tìm nền xám (người dùng bỏ bộ lọc NCC; lọc theo NCC chỉ khi mở từ hồ sơ NCC).
 * Tên NCC rút gọn (bỏ "Công ty TNHH / CP", "Đại lý").
 * Câu "n phiếu · mới nhất trước"; danh sách liền hết bề ngang: ô ngày (ngày mono 17 + "Th12") · NCC (tên rút gọn) / số phiếu mono / "n dòng · n lô · người nhận" · tổng mono.
 */
const shortSupplier = (s) => s.replace(/^Công ty (TNHH|CP) /, '').replace(/^Đại lý /, '');
function mobileReceiptList(state) {
  const sup = state === 'supplier' ? SUPPLIERS[0] : null;
  let rows = RECEIPTS;
  if (sup) rows = rows.filter((r) => r.supplier === sup.name);
  if (state === 'search') rows = rows.filter((r) => r.no.includes('1128'));
  if (state === 'no-result') rows = [];
  const query = state === 'search' ? '1128' : state === 'no-result' ? 'xyz' : '';
  const clear = query ? `<button type="button" class="t7rcm-clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
  const tools = `<div class="t7rcm-tools"><label class="t7rcm-search">${icon('search')}<input type="search" value="${esc(query)}" placeholder="Số phiếu, chứng từ, nhà cung cấp">${clear}</label></div>`;
  const msg = (t, extra = '') => `<div class="t7rcm-msg"><p>${esc(t)}</p>${extra}</div>`;
  let content;
  if (state === 'loading') content = '<div class="t7rcm-msg"><span class="t7-spin t7-spin--material"></span></div>';
  else if (state === 'error') content = msg('Không tải được danh sách phiếu nhận.', button('Thử lại', { size: 'small' }));
  else if (state === 'empty') content = msg('Chưa có phiếu nhận hàng nào.');
  else if (!rows.length) content = msg('Không tìm thấy phiếu nhận phù hợp.');
  else content = `<p class="t7rcm-cap">${rows.length} phiếu · mới nhất trước</p><ul class="t7rcm-list">${rows.map((r) => `<li role="button"><span class="t7rcm-date"><b class="t7-mono">${r.date.slice(0, 2)}</b><small>Th${+r.date.slice(3, 5)}</small></span>
      <div class="t7rcm-txt"><b>${esc(shortSupplier(r.supplier))}</b><span class="t7-mono">${esc(r.no)}</span><span>${r.lines} dòng · ${r.lots ? `${r.lots} lô` : 'không theo lô'} · ${esc(r.by)}</span></div>
      <b class="t7rcm-amt t7-mono">${vnd(r.total)}</b></li>`).join('')}</ul>`;
  const add = `<button type="button" class="t7rcm-add" aria-label="Nhận hàng">${icon('plus')}</button>`;
  return `<div class="t7-page t7rcm">${appBar('Phiếu nhận hàng', { subtitle: sup ? `Nhà cung cấp: ${sup.name}` : '', leading: backArrow('Quay về Kho'), actions: add })}
    ${tools}<div class="t7-scroll t7rcm-scroll">${content}</div></div>`;
}
```

### iPhone — khung trang .t7rf — `app/receipt-mobile.js:10-36`

```js
const vnd = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const plain = (n) => Math.round(n).toLocaleString('de-DE');
const tq = (l) => l.lots.reduce((s, x) => s + x.qty, 0);
const paid = (l) => tq(l) - l.free;
const offerOf = offerText;
const S = SUPPLIERS[0];
const DOC = 'HĐ 0001523';
const SUB = `${S.name} · ${DOC}`;

// ---------------------------------------------------------------- khung
const backBtn = (ic = 'arrowLeft', label = 'Quay lại') => `<button type="button" class="t7-appbar__back" aria-label="${label}">${icon(ic)}</button>`;
const STEPS = ['Nhà cung cấp', 'Hàng nhận', 'Rà soát'];
const stepper = (n) => `<div class="t7rf-steps" role="list">${STEPS.map((t, i) => `<span role="listitem" class="${i < n ? 'is-done' : i === n ? 'is-on' : ''}"${i === n ? ' aria-current="step"' : ''}><i>${i < n ? icon('check') : i + 1}</i>${t}</span>`).join('')}</div>`;
function page({ title, sub = '', lead = backBtn(), step = null, body, bottom = '' }) {
  return `<div class="t7-page t7rf">${appBar(title, { subtitle: sub, leading: lead })}${step == null ? '' : stepper(step)}
    <div class="t7-scroll t7rf-scroll">${body}</div>${bottom ? `<div class="t7rf-bottom">${bottom}</div>` : ''}</div>`;
}
const sec = (t, trail = '') => `<h3 class="t7rf-sec">${t}${trail ? `<span>${trail}</span>` : ''}</h3>`;
const search = (hint, value = '') => `<label class="t7rf-search">${icon('search')}<input type="search" value="${esc(value)}" placeholder="${esc(hint)}"></label>`;
const chev = `<i class="t7rf-chev">${icon('chevronRight')}</i>`;
const why = (t) => (t ? `<p class="t7rf-why">${esc(t)}</p>` : '');
const total = (label, n) => `<div class="t7rf-tot"><span>${label}</span><b class="t7-mono">${vnd(n)}</b></div>`;
function field(label, value, { suffix = '', req = false, hint = '', mono = false, error = '', desc = '' } = {}) {
  return `<label class="t7rf-field${error ? ' is-invalid' : ''}"><span class="t7rf-lbl">${esc(label)}${req ? '<i> *</i>' : ''}</span>
    <span class="t7rf-input${mono ? ' t7-mono' : ''}"><input type="text" value="${esc(String(value ?? ''))}" placeholder="${esc(hint)}">${suffix ? `<em>${esc(suffix)}</em>` : ''}</span>
    ${error ? `<small class="t7rf-err">${esc(error)}</small>` : desc ? `<small class="t7rf-desc">${esc(desc)}</small>` : ''}</label>`;
}
```

### iPhone — Đã nhận hàng + phiếu đã ghi — `app/receipt-mobile.js:124-160`

```js
// ---------------------------------------------------------------- xong · SCR-012
/** state: success | reached */
export function mReceiptResult(state) {
  const b = costBreakdown(LINE_SETS.done, 300000, 150000);
  const facts = [['Số chứng từ', DOC], ['Người nhận', 'Phạm Thu Hà'], ['Ngày nhập', '01/12/2026'], ['Số dòng hàng', '3 dòng (3 lô)']];
  const stock = [['Nobivac DHPPi', '120 → 180 hộp'], ['Amox 500', '41 → 65 hộp'], ['Tylosin 20%', '14 → 26 lọ']];
  const reached = state === 'reached' ? `<div class="t7rf-reach"><span class="t7-badge t7-badge--sm t7-badge--warning">Đạt mốc</span><b>Chiết khấu đạt mốc · An Việt 2026</b><button type="button" class="t7-linkbtn">Xem chương trình</button></div>` : '';
  const body = `<div class="t7rf-res"><i class="t7rf-okic">${icon('checkCircle')}</i><h2>Đã ghi nhận <span class="t7-mono">PN-261201-02</span></h2><p>${esc(S.name)} · giá gốc ${vnd(b.landedTotal)}</p></div>
    ${reached}
    ${sec('Tồn kho đã tăng')}<ul class="t7rf-group">${stock.map(([a, c]) => `<li><div class="t7rf-gl"><b>${a}</b></div><b class="t7-mono">${c}</b></li>`).join('')}</ul>
    ${sec('Phiếu')}<ul class="t7rf-group">${facts.map(([k, val]) => `<li class="t7rf-kv"><span>${k}</span><b>${esc(val)}</b></li>`).join('')}<li role="button"><div class="t7rf-gl"><b class="t7rf-linkt">Xem phiếu PN-261201-02</b></div>${chev}</li></ul>`;
  return page({ title: 'Đã nhận hàng', lead: backBtn('close', 'Đóng'), body, bottom: `<div class="t7rf-row2">${button('Xem tồn kho', { variant: 'secondary', full: true })}${button('Nhận tiếp', { full: true })}</div>` });
}

// ---------------------------------------------------------------- phiếu đã ghi · SCR-011 (chốt Live 2026-12-05, PA1 "Tóm tắt trước")
/**
 * state: loaded (PN-261201-01, mở từ danh sách) | saved (PN-261201-02, mở từ "Xem phiếu" ở kết quả — rà luồng 2026-12-06) | loading | not-found | error.
 * Hàng không theo lô không tính là lô.
 */
export function mReceiptDetail(state) {
  if (state !== 'loaded' && state !== 'saved') {
    const msg = { loading: '<span class="t7-spin t7-spin--material"></span>', 'not-found': invEmpty({ title: 'Không tìm thấy phiếu nhận hàng.', desc: 'Phiếu có thể đã bị xoá hoặc đường dẫn không đúng.', fill: false }), error: invEmpty({ title: 'Đã có lỗi xảy ra khi tải phiếu nhận.', desc: 'Vui lòng kiểm tra lại kết nối và thử lại.', action: 'Thử lại', fill: false }) }[state];
    return `<div class="t7-page t7rf">${appBar('PN-261201-01', { leading: backBtn() })}<div class="t7-scroll t7-vcenter">${msg}</div></div>`;
  }
  const saved = state === 'saved';
  const F = saved ? 300000 : DETAIL_COST.freight; const D = saved ? 150000 : DETAIL_COST.discount;
  const b = costBreakdown(saved ? LINE_SETS.done : DETAIL_LINES, F, D);
  const lots = b.rows.reduce((s, r) => s + (r.l.lotTracked ? r.l.lots.length : 0), 0);
  const hero = `<div class="t7rf-hero"><span class="t7-badge t7-badge--sm t7-badge--success">Đã ghi nhận · tồn đã tăng</span>
    <small>Tổng giá gốc</small><b class="t7-mono">${vnd(b.landedTotal)}</b><span>${b.rows.length} mặt hàng · ${lots} lô · Kho chính</span></div>`;
  const strip = `<div class="t7rf-strip">${[['Giá mua', b.purchaseTotal], ['Chi phí (+)', F], ['Chiết khấu (−)', D]].map(([k, n]) => `<div><small>${k}</small><b class="t7-mono">${vnd(n)}</b></div>`).join('')}</div>`;
  const rows = b.rows.map((r) => `<li role="button"><div class="t7rf-gl"><b>${esc(r.l.name)}</b><span>${tq(r.l)} ${esc(r.l.unit)} · ${r.l.lotTracked ? `${r.l.lots.length} lô` : 'Không theo lô'} · ${vnd(r.unit)}/${esc(r.l.unit)}</span>${offerOf(r.l) ? `<span class="t7rf-off">${esc(offerOf(r.l))}</span>` : ''}</div><b class="t7-mono">${vnd(r.landed)}</b>${chev}</li>`).join('');
  const facts = [['Số chứng từ NCC', saved ? DOC : 'HĐ 0001498'], ['Ngày nhập', '01/12/2026'], ['Người nhận', 'Phạm Thu Hà'], ['Kho nhập', 'Kho chính']];
  const body = `${hero}${sec('Chi phí')}${strip}${sec('Hàng nhận', `${b.rows.length} mặt hàng`)}<ul class="t7rf-group">${rows}</ul>
    ${sec('Thông tin phiếu')}<ul class="t7rf-group">${facts.map(([k, val]) => `<li class="t7rf-kv"><span>${k}</span><b>${esc(val)}</b></li>`).join('')}</ul>`;
  return page({ title: saved ? 'PN-261201-02' : 'PN-261201-01', sub: S.name, body, bottom: `<div class="t7rf-row2">${button('In phiếu', { variant: 'secondary', full: true })}${button('Chia sẻ', { variant: 'secondary', full: true })}</div>` });
}
```

### Điều hướng prototype — `app/main.js:104-126`

```js
    // đợt 2 — Nhận hàng (vẽ đúng Flutter)
    // SCR-007 web ≥ 1024: tab "Nhận hàng" của trang Kho (receipt-web.js, chốt Live 2026-12-02 PA3); iPhone giữ receipt.js.
    case 'receipts': page = wide ? webReceiptListPage(v.state) : receiptListPage(v.state, v); break;
    case 'receipt-header':
      // SCR-008 web: trang toàn màn "‹ Kho · Nhận hàng" (receipt-new-web.js, chốt Live 2026-12-02 PA2); iPhone giữ receipt.js.
      if (wide) { ({ page, overlay } = webReceiptHeaderPage(v.state)); break; }
      // iPhone: luồng Nhận hàng "Từng bước" (receipt-mobile.js, chốt Live 2026-12-05 PA2) — chọn NCC ngay trong trang, không sheet.
      page = mReceiptHeader(v.state);
      if (v.state === 'discard') overlay = discardSheet(v.width);
      break;
    // SCR-009 / 084 web: tờ phiếu như hoá đơn + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1); iPhone giữ receipt.js.
    case 'receipt-lines': if (wide) { ({ page, overlay } = webReceiptLinesPage(v.state)); break; } page = mReceiptLines(v.state); break;
    case 'receipt-editor': if (wide) { ({ page, overlay } = webReceiptEditor(v.state)); break; } page = mReceiptEditor(v.state); break;
    case 'receipt-sheet': if (wide) { ({ page, overlay } = webReceiptPicker(v.state)); break; } page = mReceiptLines('several'); overlay = v.state === 'unit' ? unitSheet(v.width) : productSheet(v.width); break;
    case 'receipt-review':
      // SCR-010 web: bước 3 "Tờ phiếu đầy đủ" (receipt-review-web.js, chốt Live 2026-12-02 PA1); web không sheet chi tiết dòng. iPhone giữ receipt.js.
      if (wide) { ({ page, overlay } = webReceiptReviewPage(v.state)); break; }
      if (v.state === 'line-sheet') { page = mReceiptReview('default'); overlay = reviewLineSheet(v.width); break; }
      page = mReceiptReview(v.state);
      break;
    // SCR-012 / 011 web: không trang kết quả — tab Nhận hàng + toast + hộp "Tờ phiếu như hoá đơn" (receipt-view-web.js, chốt Live 2026-12-02 PA1); iPhone giữ receipt.js.
    case 'receipt-result': if (wide) { ({ page, overlay } = webReceiptResult(v.state)); location = '/warehouse/receipts'; break; } page = mReceiptResult(v.state); break;
    case 'receipt-detail': if (wide) { ({ page, overlay } = webReceiptDetail(v.state)); location = '/warehouse/receipts'; break; } page = mReceiptDetail(v.state); break;
```

### CSS — toast — `styles/t7.css:203-210`

```css
.t7-toast { position: absolute; z-index: 95; left: 31px; right: 31px; display: flex; align-items: center; gap: 12px; padding: 4px 4px 4px 16px; border-radius: var(--c45-v2-radius-5); background: var(--c45-v2-surface-toast); box-shadow: var(--c45-v2-elevation-e2); }
.t7-toast__icon { display: grid; place-items: center; width: 26px; height: 26px; flex: 0 0 26px; border-radius: var(--c45-v2-radius-pill); color: var(--c45-v2-surface-default); font-size: 16px; }
.t7-toast--success .t7-toast__icon { background: var(--c45-v2-action-primary-default); }
.t7-toast--danger .t7-toast__icon { background: var(--c45-v2-text-danger); }
.t7-toast--info .t7-toast__icon { background: var(--c45-v2-text-info); }
.t7-toast--warning .t7-toast__icon { background: var(--c45-v2-text-warning); }
.t7-toast__msg { flex: 1; min-width: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-surface-default); }
.t7-toast__close { display: grid; place-items: center; width: 44px; height: 44px; flex: 0 0 44px; border: 0; background: transparent; color: var(--c45-v2-surface-default); font-size: 20px; cursor: pointer; }
```

### CSS — ô tìm web, ô icon, thẻ bắt đầu — `styles/t7.css:536-547`

```css
.t7hw-search { display: flex; align-items: center; gap: 8px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
.t7hw-search input { flex: 1; min-width: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; color: var(--c45-v2-text-primary); }
.t7hw-search input::placeholder { color: var(--c45-v2-text-muted); }
.t7hw-search kbd { padding: 0 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 4px; font: 600 12px/18px var(--c45-v2-font-mono); color: var(--c45-v2-text-muted); }
.t7hw-card { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
.t7hw-card__h { display: flex; align-items: center; gap: 8px; padding: 14px 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t7hw-card__h h2 { flex: 1; margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7hw-n { min-width: 22px; padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-surface-canvas); font-size: 12px; line-height: 18px; font-weight: 700; text-align: center; color: var(--c45-v2-text-primary); }
.t7hw-link { display: inline-flex; align-items: center; gap: 2px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand) !important; }
.t7hw-link .icon { font-size: 16px; }
.t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

### — `styles/t7.css:572-575`

```css
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t7hw1-start { display: flex; align-items: flex-start; gap: 12px; padding: 20px 16px; }
.t7hw1-start h2 { margin: 0; font-size: 16px; line-height: 24px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7hw1-start p { margin: 4px 0 12px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS — bảng web .t7sw-* — `styles/t7.css:608-632`

```css
.t7sw-table { width: 100%; border-collapse: collapse; }
.t7sw-table th { height: 40px; padding: 0 12px; background: var(--c45-v2-surface-canvas); border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); font-size: 12px; line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); text-align: left; white-space: nowrap; }
.t7sw-table td { height: 56px; padding: 8px 12px; border-bottom: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); vertical-align: middle; }
.t7sw-table .is-num { text-align: right; }
.t7sw-table tbody tr:hover td { background: var(--c45-v2-surface-canvas); }
.t7sw-table tr.is-selected td { background: var(--c45-v2-surface-brand); }
.t7sw-name { display: flex; flex-direction: column; }
.t7sw-name b { font-weight: 600; line-height: 20px; }
.t7sw-name small, .t7sw-lot small { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7sw-q { font-size: 15px; font-weight: 700; }
.t7sw-q.is-danger { color: var(--c45-v2-text-danger); }
.t7sw-uom { margin-left: 4px; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7sw-muted { color: var(--c45-v2-text-muted); }
.t7sw-lot { display: flex; flex-direction: column; }
.t7sw-lot b { font-size: var(--sh-fs-md); font-weight: 500; }
.t7sw-lot.is-danger b { color: var(--c45-v2-text-danger); }
.t7sw-lot.is-warn b { color: var(--c45-v2-text-warning); }
.t7sw-chev { width: 32px; color: var(--c45-v2-text-muted); font-size: 18px; }
.t7sw-foot { padding: 12px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7sw-table tr.is-hover td { background: var(--c45-v2-surface-canvas); }
.t7sw-table--click tbody tr { cursor: pointer; }
.t7sw-x { display: grid; place-items: center; width: 28px; height: 28px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7sw-none { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 48px 16px; text-align: center; border-top: 1px solid var(--c45-v2-border-default); }
.t7sw-none b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sw-none > span { margin-bottom: 12px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
```

### CSS — hộp .t7sd-* — `styles/t7.css:649-650`

```css
.t7sd-title h2 { margin: 0; font-size: 22px; line-height: 30px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7sd-title small { font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### — `styles/t7.css:672-686`

```css
.t7sd-dialog, .t7sd-drawer { display: flex; flex-direction: column; background: var(--c45-v2-surface-canvas); box-shadow: var(--c45-v2-elevation-e4); }
.t7sd-dialog { width: 900px; max-height: calc(100% - 48px); border-radius: 16px; overflow: hidden; }
.t7sd-dialog__h { display: flex; align-items: flex-start; justify-content: space-between; gap: 12px; padding: 20px 24px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7sd-dialog__b { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 16px; padding: 20px 24px; }
.t7sd-dialog__b h3 { margin: 4px 0 -8px; font-size: 12px; line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; }
.t7sd-dialog__b .t7sd-lots { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; border-collapse: separate; border-spacing: 0; overflow: hidden; }
.t7sd-dialog__b .t7sd-lots th { border-top: 0; }
.t7sd-dialog__b .t7sd-lots tr:last-child td { border-bottom: 0; }
.t7sd-2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
.t7sd-2 > section { display: flex; flex-direction: column; gap: 12px; padding: 16px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7sd-2 h3 { margin: 0 !important; }
.t7sd-dialog__f { display: flex; align-items: center; gap: 8px; padding: 14px 24px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
.t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS — hàng công cụ + cột NCC .t7rl-* — `styles/t7.css:1058-1084`

```css
.t7k-tool { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; }
.t7k-seg { display: inline-flex; gap: 2px; padding: 3px; border-radius: 10px; background: var(--c45-v2-surface-canvas); border: 1px solid var(--c45-v2-border-default); }
.t7k-pill { display: inline-flex; align-items: center; gap: 6px; height: 32px; padding: 0 12px; border-radius: 7px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7k-pill:hover { color: var(--c45-v2-text-primary); }
.t7k-pill em { font-style: normal; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-muted); }
.t7k-pill.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: 0 1px 2px rgb(14 17 22 / 10%); }
.t7k-pill.is-on em { color: var(--c45-v2-text-brand); }
.t7k-search { width: 320px; height: 40px; }
.t7pw-bar--chips { padding-top: 0; }

/* ================================================ SCR-007 Phiếu nhận hàng web — chốt Impeccable Live 2026-12-02 (PA3 cột NCC trái, receipt-web.js, tiền tố t7rl-) */
.t7k-tool .t7-btn .icon { font-size: 18px; }
.t7rl-search { width: 380px; height: 40px; }
.t7rl-table th:first-child, .t7rl-table td:first-child { padding-left: 16px; }
.t7rl-no { display: flex; flex-direction: column; }
.t7rl-no b { font-weight: 600; }
.t7rl-no small { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7rl-split { display: grid; grid-template-columns: 240px 1fr; }
.t7rl-side { display: flex; flex-direction: column; gap: 2px; padding: 12px 8px; border-right: 1px solid var(--c45-v2-border-default); }
.t7rl-side p { margin: 4px 8px 8px; font-size: 12px; line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7rl-side a { display: flex; align-items: center; gap: 8px; min-height: 40px; padding: 8px; border-radius: 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t7rl-side a span { flex: 1; }
.t7rl-side a em { font-style: normal; font-size: 12px; color: var(--c45-v2-text-muted); }
.t7rl-side a:hover { background: var(--c45-v2-surface-canvas); color: var(--c45-v2-text-primary); }
.t7rl-side a.is-on { background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t7rl-side a.is-on em { color: var(--c45-v2-text-brand); }
.t7rl-main { min-width: 0; }
```

### CSS — tờ phiếu .t7ln4-* / .t7ln-offer — `styles/t7.css:1224-1251`

```css
.t7ln-offer { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-info); font-weight: 600; }
.t7ln-err { display: block; margin-top: 4px; font-size: 12px; color: var(--c45-v2-text-danger); }
.t7ln-del { color: var(--c45-v2-text-danger); }
.t7ln-prod { display: inline-flex; align-items: center; gap: 10px; }
.t7ln-prod > span:last-child { display: flex; flex-direction: column; }
.t7ln-prod b { font-size: var(--sh-fs-sm); font-weight: 600; }
.t7ln-prod small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7ln4 { display: grid; grid-template-columns: 1fr 360px; gap: 16px; align-items: start; }
.t7ln4-paper { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; padding: 24px 28px; }
.t7ln4-top { display: flex; justify-content: space-between; gap: 24px; padding-bottom: 16px; border-bottom: 2px solid var(--c45-v2-text-primary); }
.t7ln4-top > div { display: flex; flex-direction: column; }
.t7ln4-top b { font-size: 18px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7ln4-top small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7ln4-top dl { display: grid; grid-template-columns: auto auto; gap: 2px 16px; margin: 0; font-size: var(--sh-fs-sm); }
.t7ln4-top dt { color: var(--c45-v2-text-secondary); } .t7ln4-top dd { margin: 0; text-align: right; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7ln4-t { width: 100%; border-collapse: collapse; margin-top: 8px; }
.t7ln4-t th { padding: 10px 8px; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-align: left; border-bottom: 1px solid var(--c45-v2-border-strong); }
.t7ln4-t td { padding: 12px 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-primary); border-bottom: 1px dashed var(--c45-v2-border-default); vertical-align: top; }
.t7ln4-t .is-num { text-align: right; }
.t7ln4-t td > b { display: block; font-weight: 600; } .t7ln4-t td small { display: block; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7ln4-t tr.is-on td { background: var(--c45-v2-surface-danger); }
.t7ln4-t tr { cursor: pointer; }
.t7ln4-lot { display: block; } .t7ln4-lot em { font-style: normal; font-weight: 600; color: var(--c45-v2-text-danger); }
.t7ln4-addrow td { border-bottom: 0; padding-top: 16px; } .t7ln4-addrow .t7ln-add { max-width: none; }
.t7ln4-tot { margin-left: auto; width: 300px; margin-top: 12px; display: flex; flex-direction: column; gap: 6px; }
.t7ln4-tot div { display: flex; justify-content: space-between; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7ln4-tot b { color: var(--c45-v2-text-primary); font-weight: 600; }
.t7ln4-tot .is-total { padding-top: 8px; border-top: 2px solid var(--c45-v2-text-primary); } .t7ln4-tot .is-total b { font-size: 18px; font-weight: 700; }
```

### CSS — .t7rv-* / .t7rd-* — `styles/t7.css:1282-1309`

```css
.t7rv, .t7rv-banners { max-width: 1056px; }
.t7rv-banners { display: flex; flex-direction: column; gap: 8px; }
.t7rv-cap { display: flex; justify-content: space-between; align-items: center; padding: 12px 0 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rv-cap .icon { font-size: 16px; }
.t7rv-t tr { cursor: default; }
.t7rv-lot { display: block; margin-top: 2px; font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rv-minus { color: var(--c45-v2-text-success); }
.t7rv-money { width: 160px; } .t7rv-money input { text-align: right; }
.t7rv-bottom { display: flex; justify-content: space-between; align-items: flex-start; gap: 24px; margin-top: 16px; }
.t7rv-tot { width: 380px; display: flex; flex-direction: column; gap: 8px; }
.t7rv-tot > div, .t7rv-tot > label { display: flex; justify-content: space-between; align-items: center; gap: 12px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rv-tot label > span:first-child { display: flex; flex-direction: column; } .t7rv-tot label small { font-size: 12px; }
.t7rv-tot > .t7ln-err { margin-top: -4px; text-align: right; }
.t7rv-tot b { color: var(--c45-v2-text-primary); font-weight: 600; }
.t7rv-tot .is-total { padding-top: 10px; border-top: 2px solid var(--c45-v2-text-primary); color: var(--c45-v2-text-primary); font-weight: 600; }
.t7rv-tot .is-total b { font-size: 20px; font-weight: 700; }

/* Kết quả nhận hàng + phiếu đã ghi web — hộp "Tờ phiếu như hoá đơn" (receipt-view-web.js, chốt Live 2026-12-02 PA1) */
.t7rd { width: 960px; }
.t7rd-paper { padding: 20px 24px; } .t7rd-paper .t7ln4-top dl { grid-template-columns: auto auto auto auto; }
.t7rd-tot { width: 320px; }
.t7rd-new td { background: var(--c45-v2-surface-brand); }
.t7rd-toast { left: 50% !important; right: auto; top: 12px; bottom: auto !important; width: 580px; transform: translateX(-50%); z-index: 96; }
.t7rd--result { margin-top: 56px; max-height: calc(100% - 88px); }
.t7rd-reached { display: flex; align-items: center; gap: 12px; padding: 12px 16px; border: 1px solid var(--c45-v2-border-warning, var(--c45-v2-text-warning)); border-radius: 12px; background: var(--c45-v2-surface-warning); }
.t7rd-reached > .icon { flex: 0 0 auto; font-size: 20px; color: var(--c45-v2-text-warning); }
.t7rd-reached > span { flex: 1; display: flex; flex-direction: column; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-primary); }
.t7rd-reached b { font-weight: 700; color: var(--c45-v2-text-warning); }
```

### CSS — iPhone .t7rcm-* — `styles/t7.css:1747-1767`

```css
.t7rcm .t7rcm-add { display: grid; place-items: center; width: 40px; height: 40px; margin-right: 4px; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-action-primary-default); color: var(--c45-v2-action-on-primary); font-size: 22px; cursor: pointer; }
.t7rcm .t7rcm-tools { flex: 0 0 auto; display: flex; flex-direction: column; gap: 10px; padding: 12px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7rcm .t7rcm-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 2px 0 12px; border: 1px solid transparent; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; }
.t7rcm .t7rcm-search:focus-within { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-default); }
.t7rcm .t7rcm-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t7rcm .t7rcm-search input::-webkit-search-cancel-button { display: none; }
.t7rcm .t7rcm-clear { display: grid; place-items: center; width: 36px; height: 36px; padding: 0; border: 0; background: transparent; color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7rcm .t7rcm-scroll { padding: 0 0 32px; }
.t7rcm .t7rcm-cap { margin: 14px 16px 8px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7rcm .t7rcm-list { margin: 0; padding: 0; list-style: none; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7rcm .t7rcm-list li { position: relative; display: flex; align-items: flex-start; gap: 12px; padding: 12px 16px; cursor: pointer; }
.t7rcm .t7rcm-list li + li::before { content: ''; position: absolute; top: 0; left: 68px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7rcm .t7rcm-date { flex: 0 0 40px; display: flex; flex-direction: column; align-items: center; padding: 4px 0; border-radius: 8px; background: var(--c45-v2-neutral-150); }
.t7rcm .t7rcm-date b { font-size: 17px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rcm .t7rcm-date small { font-size: 11px; line-height: 14px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rcm .t7rcm-txt { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 1px; }
.t7rcm .t7rcm-txt b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rcm .t7rcm-txt span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rcm .t7rcm-amt { font-size: 15px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rcm .t7rcm-msg { display: flex; flex-direction: column; align-items: center; gap: 8px; padding: 32px 16px; text-align: center; }
.t7rcm .t7rcm-msg p { margin: 0; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS — iPhone .t7rf-* — `styles/t7.css:1777-1858`

```css
.t7rf .t7rf-scroll { padding: 12px 16px 24px; }
.t7rf .t7rf-bottom { flex: 0 0 auto; display: flex; flex-direction: column; gap: 8px; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7rf .t7rf-why { margin: 0; text-align: center; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-tot { display: flex; justify-content: space-between; align-items: baseline; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-tot b { font-size: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-row2 { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
.t7rf .t7rf-sec { display: flex; justify-content: space-between; margin: 18px 4px 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-sec span { font-weight: 500; }
.t7rf .t7rf-search { display: flex; align-items: center; gap: 8px; height: 40px; padding: 0 12px; border: 1px solid transparent; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; }
.t7rf .t7rf-search:focus-within { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-default); }
.t7rf .t7rf-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-chev { display: grid; color: var(--c45-v2-icon-muted); font-size: 18px; }
.t7rf .t7rf-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7rf .t7rf-group.is-invalid { border-color: var(--c45-v2-border-danger); }
.t7rf .t7rf-group li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 52px; padding: 10px 8px 10px 16px; }
.t7rf .t7rf-group li[role="button"] { cursor: pointer; }
.t7rf .t7rf-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7rf .t7rf-group li.is-sel { background: var(--c45-v2-surface-brand); }
.t7rf .t7rf-group li > b { flex: 0 0 auto; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-gl { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7rf .t7rf-gl b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-gl > span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-gl .t7rf-warn { display: inline-flex; align-items: center; gap: 4px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-warning); }
.t7rf .t7rf-check { display: grid; margin-right: 8px; color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t7rf .t7rf-kv { justify-content: space-between; padding-right: 16px !important; font-size: var(--sh-fs-md); }
.t7rf .t7rf-kv span { color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-kv b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-linkt { color: var(--c45-v2-text-brand) !important; }
.t7rf .t7rf-errline { margin: -2px 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-danger); }
.t7rf .t7rf-empty { display: flex; flex-direction: column; align-items: center; gap: 4px; margin-top: 16px; padding: 32px 16px; border: 1px dashed var(--c45-v2-border-strong); border-radius: 12px; text-align: center; font-size: 28px; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-empty b { font-size: 15px; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-empty span { font-size: var(--sh-fs-sm); }
.t7rf .t7rf-field { display: flex; flex-direction: column; gap: 4px; min-width: 0; }
.t7rf .t7rf-lbl { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-lbl i { font-style: normal; color: var(--c45-v2-text-danger); }
.t7rf .t7rf-input { display: flex; align-items: center; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); }
.t7rf .t7rf-input:focus-within { border-color: var(--c45-v2-action-primary-default); }
.t7rf .t7rf-input input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-input em { font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-field.is-invalid .t7rf-input { border-color: var(--c45-v2-border-danger); }
.t7rf .t7rf-err { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
.t7rf .t7rf-desc { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-grid2 { display: grid; grid-template-columns: 1fr 1fr; gap: 10px; align-items: start; }
.t7rf .t7rf-mt { margin-top: 12px; }
.t7rf .t7rf-block { margin-bottom: 12px; }
.t7rf .t7rf-cmp { display: flex; align-items: center; gap: 10px; width: 100%; min-height: 44px; padding: 0 8px 0 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); text-align: left; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
.t7rf .t7rf-cmp > svg { font-size: 18px; color: var(--c45-v2-action-primary-default); }
.t7rf .t7rf-cmp span { flex: 1; }
.t7rf .t7rf-lots { display: flex; flex-direction: column; gap: 8px; }
.t7rf .t7rf-lot { display: flex; flex-direction: column; gap: 10px; padding: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7rf .t7rf-lot__h { display: flex; justify-content: space-between; align-items: center; margin-bottom: -4px; }
.t7rf .t7rf-lot__h b { font-size: var(--sh-fs-sm); font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-lotx { display: grid; place-items: center; width: 32px; height: 32px; margin: -6px -6px -6px 0; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-danger); font-size: 18px; cursor: pointer; }
.t7rf .t7rf-link { align-self: flex-start; display: inline-flex; align-items: center; gap: 4px; min-height: 32px; margin: -6px 0; padding: 0; border: 0; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7rf .t7rf-add { display: flex; align-items: center; justify-content: center; gap: 6px; height: 44px; border: 1px dashed var(--c45-v2-border-strong); border-radius: 12px; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7rf .t7rf-hint { display: flex; gap: 8px; margin: 12px 0 0; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-surface-info); font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-info); }
.t7rf .t7rf-hint svg { flex: 0 0 16px; font-size: 16px; }
.t7rf .t7rf-field + .t7rf-hint, .t7rf .t7rf-grid2 + .t7rf-field { margin-top: 12px; }
.t7rf .t7-skel { display: block; margin-top: 12px; }
.t7rf .t7rf-sum { display: flex; flex-direction: column; gap: 6px; margin-top: 16px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7rf .t7rf-sum div { display: flex; justify-content: space-between; align-items: baseline; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-sum div + div b { font-size: 18px; }
.t7rf .t7rf-sum b { font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-del { display: block; margin: 16px auto 0; min-height: 44px; padding: 0 12px; border: 0; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-danger); cursor: pointer; }
.t7rf .t7rf-strip { display: grid; grid-template-columns: repeat(3, 1fr); gap: 8px; }
.t7rf .t7rf-strip div { display: flex; flex-direction: column; gap: 2px; padding: 10px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; background: var(--c45-v2-surface-default); }
.t7rf .t7rf-strip small { font-size: 11px; line-height: 14px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-strip b { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; white-space: nowrap; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-res { display: flex; flex-direction: column; align-items: center; text-align: center; padding-top: 8px; }
.t7rf .t7rf-okic { display: grid; place-items: center; width: 64px; height: 64px; border-radius: 50%; background: var(--c45-v2-surface-success); color: var(--c45-v2-text-success); font-size: 34px; }
.t7rf .t7rf-res h2 { margin: 12px 0 4px; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-res p { margin: 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-reach { display: flex; flex-wrap: wrap; align-items: center; gap: 4px 8px; margin-top: 16px; padding: 10px 12px; border-radius: 12px; background: var(--c45-v2-surface-warning); }
.t7rf .t7rf-reach b { flex: 1; min-width: 0; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-reach .t7-linkbtn { font-size: var(--sh-fs-sm); }
/* Phiếu nhận đã ghi iPhone (chốt Live 2026-12-05, PA1 "Tóm tắt trước") — receipt-mobile.js mReceiptDetail */
.t7rf .t7rf-hero { display: flex; flex-direction: column; gap: 2px; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7rf .t7rf-hero .t7-badge { align-self: flex-start; margin-bottom: 10px; }
.t7rf .t7rf-hero small { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-hero > b { font-size: 28px; line-height: 34px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rf .t7rf-hero > span:last-child { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rf .t7rf-gl .t7rf-off { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-brand); }
```

### CSS — badge, nút chữ — `styles/t7.css:121-122`

```css
.t7-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: var(--c45-v2-radius-pill); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; white-space: nowrap; }
.t7-badge--sm { padding: 2px 8px; font-size: var(--sh-fs-xs); line-height: 18px; }
```

### — `styles/t7.css:477-477`

```css
.t7-linkbtn { min-width: 44px; min-height: 44px; margin: -12px 0; padding: 0; border: 0; background: transparent; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
```

