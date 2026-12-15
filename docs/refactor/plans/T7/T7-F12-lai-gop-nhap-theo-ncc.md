# T7-F12 Lãi gộp + Nhập hàng theo NCC (SCR-055 · lãi gộp, SCR-055 · nhập NCC) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-15, theo mặc định D1–D7) | Làm ⬜ | Review ⬜
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)"; `cases.js:387-406` (Lãi gộp 7 ca, Nhập theo NCC 5 ca); `profit-web.js` (web chốt Live 2026-12-02 PA2 "Từ doanh thu đến lãi", hộp 520 Live 2026-12-03 PA1 "Phép tính có dấu"); `supplier-purchase-web.js` (web chốt Live 2026-12-03 PA2 "Mở tại chỗ"); `profit.js` (`mobileGrossProfit`, `mobileSupplierPurchase` — iPhone chốt Live 2026-12-05 PA1 "Phép tính"; `grossProfitSheet`, `supplierPurchaseSheet` = sheet Flutter đang có); `main.js:229-241`; [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F11](T7-F11-bao-cao-nxt-the-kho.md) (tab Báo cáo web, `ReportPeriodButton`, `showReportPeriodSheetNarrow`, `reportAsOfShort`, D4 thanh viên tạm, D5 bỏ ca quyền) — áp nguyên.
> **Phụ thuộc:** làm **sau F11** (làm + review ✅ 2026-12-15). Dùng: `warehouseUsesWebLayout`, `WarehouseWebFrame`, `WarehouseTabPage`, `WarehouseWebCard`, `WarehouseSegmented`, `WarehouseNoResult`, `WarehouseMobileSwitch` (`presentation/hub/`), `InventoryDialogFrame`, `InventoryIconBox`, `InventoryCompactSegmented`, `InventoryLoading`, `InventoryEmpty`, `InventoryDashedBorderPainter` (`presentation/patterns/`), `ReportPeriodButton` (`report_period_dropdown.dart`), `showReportPeriodSheetNarrow`, `ReportStatStrip` (không dùng — F12 không có dải số), `reportAsOfShort`, `moneyNoSpace` (`logic/reports/report_view.dart`), `signedMoney` / `moneyWithSpace` (`logic/costing/costing_rules.dart`), `marginText`, `unitCostText`, `asOfText` (`reports_rules.dart`).
> **Không thuộc F12:** NXT / Thẻ kho / Biến động (F11, chỉ đổi chỗ gọi thanh công cụ dùng chung — Q2, không đổi ảnh). Trang đơn bán `/sales/orders/:id` (Theme 5). SQL báo cáo (không đổi — D6).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024): nút viên **Lãi gộp** và **Nhập hàng theo NCC** của tab "Báo cáo" mở báo cáo **ngay trong thẻ trắng của tab** (không trang riêng, không ←), cùng hàng công cụ với NXT (nút viên 3 báo cáo · nút kỳ thả xuống 320, không ô tìm). **Lãi gộp**: khối cầu nối `.t7gp2` (số lớn "Lãi sau hao hụt" + câu "trên doanh thu thuần … · tỷ lệ lãi gộp …" | phân đoạn Theo sản phẩm / Theo đơn; thanh chia đoạn Giá vốn · Hao hụt · Lãi sau hao hụt + chú thích + "Lãi gộp …" phải); bảng 5 cột + › (Theo đơn: 6 cột + ›, badge "Giá tạm"); chân "kỳ · Số liệu đến …" | câu phụ; bấm dòng sản phẩm mở **hộp 520 "Phép tính có dấu"**. **Nhập hàng theo NCC**: đầu thẻ số lớn "Tổng giá gốc" + Tiền mua | Chi phí thu mua | Chiết khấu thương mại; bảng NCC (caret · tên + "n phiếu · n sản phẩm" · thanh tỷ trọng 180 + % · Chi phí − chiết khấu · Giá gốc đậm · Chiết khấu đạt mốc xanh / —); bấm dòng **mở bảng sản phẩm ngay dưới dòng**. iPhone (< 1024): app bar "Báo cáo" + ← "Quay về Kho", thanh viên 3 báo cáo, dải trắng `.t7gpm-top` (nút kỳ viên + "khoảng ngày · đến …" [+ phân đoạn]), thẻ số lớn + phép tính (dl gạch đứt), nhóm iOS dòng ›; sheet chi tiết SP / NCC giữ sheet Flutter đang có.

**Architecture:** Hai route đổi `builder` → `pageBuilder: WarehouseTabPage` (như `/warehouse/reports/stock` F11) ⇒ đổi qua lại 3 báo cáo không hiệu ứng. `GrossProfitPage` / `SupplierPurchasePage` giữ tạo cubit, rẽ `warehouseUsesWebLayout` → `GrossProfitWide` / `GrossProfitNarrow`, `SupplierPurchaseWide` / `SupplierPurchaseNarrow` (file mới, như `stock_report_wide/narrow.dart`). Hàng công cụ web tách `ReportWebToolbar` (nút viên + kỳ + `trailing` tuỳ chọn) dùng cho cả NXT; điều hướng giữa 3 báo cáo gom vào `goToReport(context, index, period)`. Dải trên iPhone tách `ReportNarrowTop` (nút kỳ viên `.t7gpm-period` + dòng ngày [+ `InventoryCompactSegmented`]), thẻ phép tính `ReportCalcHero`, nhóm iOS `ReportInsetGroup` (`reports/widgets/`). Hộp chi tiết SP web = `showDialog(useRootNavigator: true)` + `InventoryDialogFrame(width: 520)` (D1, như `cost_compare_dialog.dart`). Dòng NCC mở tại chỗ = state cục bộ `_openSupplierId` của `SupplierPurchaseWide` (D4). Không đổi cubit / repository / SQL.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`. Không migration.

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **Hộp chi tiết sản phẩm web (520)** có giữ route không | `showDialog(useRootNavigator: true)` + `InventoryDialogFrame(width: 520)` (như `cost_compare_dialog.dart:13`) — dữ liệu dòng đã có trong cubit, không cần tải lại; dòng đang mở tô `surfaceBrand` (`.t7gp-t tr.is-sel`) tới khi đóng hộp | (b) Route `InventorySubroutePage` `/warehouse/reports/gross-profit/:productId` (mở lại được bằng link, nhưng phải tải lại báo cáo hoặc truyền `extra`) |
| D2 | **Lãi âm tô màu gì** (B3) — prototype luôn tô xanh (web số lớn `textBrand`, iPhone số lớn + số dòng `success`) nên lỗ cũng xanh | Âm ⇒ `danger` ở: số lớn web `.t7gp2-h b`, số lớn iPhone `.t7gpm-hero > b`, số dòng iPhone `.t7gpm-n b`, dải kết quả hộp 520 `.t7gq-end b`; dương / 0 giữ như ảnh. Hàm thuần `profitTone(int v)`. **Sửa prototype** `profit-web.js:36, 62`, `profit.js:76, 79, 84` thêm class `is-neg` + rule CSS `t7.css` (ảnh mẫu không có số âm ⇒ không chụp lại) | (b) Giữ màu như prototype mọi dấu |
| D3 | **Tiền iPhone trộn hai kiểu** (B4) — ảnh 390: số có dấu "+4.569.500 đ" (có cách, `costing.js signedMoney`) cạnh "16.955.000đ" (không cách, `data.js money`) trong cùng thẻ | Thống nhất **không cách** trên iPhone (theo F11 B15): thêm `signedMoneyNoSpace` (`report_view.dart`) — "+4.569.500đ", "−368.000đ", "0đ". **Sửa prototype** `profit.js:76, 79, 84` dùng hàm không cách; chụp lại `gross-profit__product/order/product-sheet/period-sheet` 390. Web giữ có cách (`signedMoney`). D3 chỉ áp cho **số tiền**; đơn giá gốc "188.000 đ/hộp" (`unitCostText`) giữ có cách như ảnh | (b) Vẽ đúng ảnh (trộn) |
| D4 | **NCC web mở tại chỗ** — mấy dòng mở cùng lúc | Một dòng (accordion): bấm dòng đang đóng ⇒ mở nó, đóng dòng khác; bấm dòng đang mở ⇒ đóng. Vào trang / đổi kỳ ⇒ đóng hết (ảnh `list` đóng hết, `supplier-sheet` mở Minh Dũng) | (b) Mở nhiều dòng |
| D5 | **Không có quyền** | Như F11 D5: bỏ nhánh `InventoryDenied` ở hai trang; `denied` vẽ như `error` (tiêu đề = câu lỗi tải, mô tả = `state.message ?? 'Kiểm tra kết nối rồi thử lại.'`) | (b) Giữ thẻ "Không có quyền" (không có trong prototype) |
| D6 | **Thứ tự dòng** — SQL xếp Lãi gộp theo lãi giảm dần (`20261122003:247`), đơn mới nhất trước (`:61`); prototype xếp theo `GP_RAW` / ngày tăng dần | Giữ SQL (đúng nghiệp vụ hơn: lãi lớn lên đầu, đơn mới lên đầu); dữ liệu golden xếp đúng thứ tự prototype để so ảnh; ghi chú ở "Đối chiếu ảnh". NCC + sản phẩm trong NCC: SQL đã xếp giá gốc giảm dần = prototype | (b) Sửa prototype xếp theo SQL rồi chụp lại · (c) Sửa SQL theo prototype |
| D7 | **Bấm dòng Theo đơn** (cả hai khổ có ›) | Giữ hành vi đang có: `context.push('/sales/orders/<orderId>')` (rời Kho sang Theme 5, ← về lại báo cáo) | (b) Bỏ › và không cho bấm |

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của F2–F11 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, **rule CSS không `font-weight` = w400 — ghi `fontWeight` tường minh ở mọi `VTypography.*.copyWith`** (bẫy F9 R1: `bodySmall` mặc định w500, `caption` w600, `monoNumeric` w500), `<b>` không rule = w700, **chữ không ghi line-height ⇒ 1.55** (body proto — bẫy F7 R1 / F11), dấu trừ U+2212, golden 1280 + 390 có font thật). Riêng F12:

- **Dữ liệu golden lấy từ `profit.js`** (chạy `node` in `GP_ROWS`, `GP_TOTALS`, `ORDER_ROWS`, `PURCHASES` — đã chạy khi viết plan, số ở mục "Dữ liệu mẫu"), không tự bịa mã / số (bài học F11). `cases.js:401` "189.383,71 đ/hộp" là câu cũ — sai, sửa kèm (B6).
- Tiền theo khổ (F11 B15 + D3): web "16.955.000 đ" (`moneyWithSpace`), có dấu "+4.937.500 đ" (`signedMoney`); iPhone "16.955.000đ" (`moneyNoSpace`), có dấu "+4.569.500đ" (`signedMoneyNoSpace` — D3). `0` có dấu ⇒ "0 đ" / "0đ" (không "−0", không "+0" — B2).
- Chữ ô bảng web 14 (`.t7sw-table td` đặt `font-size` thẳng trên `td` ⇒ đè 13 của `.t7gp-t` / `.t7np-t`); **bảng con NCC** `.t7np-pt td` nằm trong `.t7sw-table` ⇒ cũng 14 (đo trên PNG `supplier-sheet-1280`), tiêu đề `.t7np-pt th` 12 w700 cao 34, ô cao 48.
- Màu: `--c45-v2-text-brand` = `textBrand`, `--c45-v2-action-primary-default` = `actionPrimary`, `--c45-v2-text-success` = `success` (#2F7A3A), `--c45-v2-text-muted` = `textMuted` (#6B7480), `--c45-v2-neutral-150` = `VColors.neutral150` (#F1F3F5), `--c45-v2-primary-100` = `VColors.primary100` (#E8F6EC, đã có trong DS), `--c45-v2-surface-brand` = `surfaceBrand`, `--c45-v2-shadow-1` = `0 2 8 rgba(14,17,22,.04)`. `--sh-fs-xs/sm/md/lg` = 12/13/14/16.
- Không đổi: `core/router/app_router.dart`, `store_shell.dart`, cubit / state Lãi gộp + NCC, `ReportsRepository`, `reports_models.dart`, `ReportPeriodBar` (thẻ kho iPhone còn dùng — F11 Q8e), `ReportPeriodButton`, `showReportPeriodSheetNarrow`, SQL.
- Sửa widget dùng chung (`StockReportWide` dùng `ReportWebToolbar`, `stock_report_narrow.dart` dùng `goToReport`) thì chạy lại **không** `--update-goldens`: `t7f11_golden_test.dart` (và `t7f1`…`t7f10`) — ảnh không đổi.
- Không ô nhập mới (F12 không có ô tìm).

## Quyết định

| # | Nội dung |
|---|---|
| Q1 | **Route:** `reports_routes.dart` — `/warehouse/reports/gross-profit` và `/supplier-purchases` đổi `builder` → `pageBuilder: (context, state) => WarehouseTabPage(key: state.pageKey, name: state.name, child: …)`, thêm `name: 'warehouse.reports.grossProfit'` / `'warehouse.reports.supplierPurchases'`. `?mode=ORDER` giữ. |
| Q2 | **Thanh công cụ web dùng chung** `ReportWebToolbar({required int selected, required ReportPeriod period, required DateTime today, required ValueChanged<ReportPeriod> onPeriod, Widget? trailing, bool initiallyOpen, bool initialCustomExpanded})` (`reports/widgets/report_web_toolbar.dart`): chép nguyên khối `toolbar` của `stock_report_wide.dart:96-140` (padding 16/12 `t7.css:1058`, `WarehouseSegmented(items: kStockReportSegments, showCounts: false)`, khe 16, `ReportPeriodButton`, khe 12 + `trailing`). `StockReportWide` đổi sang dùng (truyền ô tìm làm `trailing`) — golden F11 không đổi. Bấm nút viên → `goToReport`. |
| Q3 | **`goToReport(BuildContext, int index, ReportPeriod)`** (`reports_ui.dart`): 0 → `/warehouse/reports/stock?from&to`, 1 → `/gross-profit?…`, 2 → `/supplier-purchases?…` (`context.go`). Thay 4 chỗ đang chép tay: `stock_report_wide.dart:66`, `stock_report_narrow.dart:~56`, `gross_profit_page.dart:116`, `supplier_purchase_page.dart:98`. |
| Q4 | **Trang** `GrossProfitPage` / `SupplierPurchasePage`: giữ `BlocProvider` tạo cubit + `..load()`, thêm `clock` (như `StockReportPage`) và cờ golden `initiallyOpenPeriod`; build rẽ `warehouseUsesWebLayout(MediaQuery.sizeOf(ctx))` (bỏ `inventoryIsWide` — cùng 1024 nhưng thống nhất với F1). Bỏ `VPageScaffold` "Lãi gộp" / "Nhập hàng theo NCC", bỏ `WarehouseMobileSwitch` tạm của F11 D4. |
| Q5 | **Web Lãi gộp — thân** (`gross_profit_wide.dart`, `profit-web.js:20-51`): `WarehouseWebFrame(active: WarehouseTab.reports, child: WarehouseWebCard(Column[ReportWebToolbar(selected: 1), …]))`. Ca: **loading** — `.t7gp2` chứa 3 `VSkeleton` (cao 34 r6 rộng 30% · cao 16 r8 · cao 14 r4 rộng 60%, khe 12) + `.t7gp-sk` 5 `VSkeleton` cao 14 r4 khe 14, đệm 0 16 20; **error / denied** — `WarehouseNoResult(title: 'Không tải được báo cáo lãi gộp.', description: …, actionLabel: 'Thử lại', onReset: cubit.load)`; **empty** (rows rỗng) — `WarehouseNoResult('Chưa có đơn bán trong kỳ', 'Đổi khoảng ngày để xem dữ liệu khác.')` không nút; **có dữ liệu** — `_GpBridge` + bảng + `_ReportFoot`. |
| Q6 | **Khối cầu nối `_GpBridge`** (`t7.css:1543-1547`): viền `borderDefault` r12, margin 0 16 16, đệm 16/18, khe 12. Hàng đầu: trái cột — nhãn 12 `textSecondary` w400 (1.55), số 28/34 w700 mono `textBrand` (âm `danger` — D2), câu 12 `textSecondary` w400; phải `WarehouseSegmented(['Theo sản phẩm','Theo đơn'], showCounts: false)` → `cubit.setMode`. Thanh cao 16 r8 `ClipRRect`, các đoạn cách 2 (`Row` + `Flexible(flex: …)` theo `grossProfitBarShares` — B1): Giá vốn `textMuted`, Hao hụt `danger`, Lãi sau hao hụt `actionPrimary`; `null` ⇒ không vẽ thanh. Chú thích `Wrap(spacing: 20)` 13 `textSecondary`: ô màu 10×10 r3 + nhãn + khe 6 + số mono w700 `textPrimary`; "Lãi gộp +…" đẩy phải (`Spacer` trong `Row` nếu đủ chỗ — `margin-left:auto`). **Theo sản phẩm:** nhãn "Lãi sau hao hụt", số `signedMoney(totals.profitAfterLoss)`, câu "trên doanh thu thuần ${moneyWithSpace(netRevenue)} · tỷ lệ lãi gộp ${marginText(totals.marginPct)}", 3 đoạn + chú thích "Giá vốn / Hao hụt / huỷ / Lãi sau hao hụt" + "Lãi gộp ${signedMoney(grossProfit)}". **Theo đơn:** nhãn "Lãi gộp", số `signedMoney(totals.grossProfit)`, câu "trên doanh thu ${money(revenue)} · ${rows.length} đơn · tỷ lệ ${marginText(totals.marginPct)}", 2 đoạn (Giá vốn lúc bán · Lãi gộp), chú thích 2 mục, không "Lãi gộp" phải. |
| Q7 | **Bảng web** (`profit-web.js:39, 48`): `.t7sw-table` như NXT F11 (tiêu đề 40 nền `surfaceCanvas` viền trên/dưới, 12/18 w700 `textSecondary`; ô cao 56 đệm 8/12, 14; cột số canh phải, mono). Theo sản phẩm: Sản phẩm (`.t7sw-name`: tên w600 20 + "mã · ĐVT" 12/16) · Doanh thu thuần · Giá vốn sau điều chỉnh · Lãi gộp (**w700** — `<b>`) · Tỷ lệ · › (cột 32, `chevronRight` 18 `textMuted`). Theo đơn: Đơn (mã mono + khe 8 + `VBadge('Giá tạm', warning)` khi `hasProvisional`) · Ngày (`dd/MM/yyyy` mono) · Doanh thu · Giá vốn lúc bán · Lãi gộp (w700) · Tỷ lệ · ›. Hover dòng `surfaceCanvas`, bấm: sản phẩm → hộp (D1), đơn → D7. Độ rộng cột: đo `proto-…-1280.png` (tên ~ 330, số ~ 236/236/186/98 ở 1280) — dùng `Table` + `FlexColumnWidth` tỉ lệ theo ảnh; ở 1024 không cắt chữ (ảnh `proto-gross-profit__order-1024.png`). |
| Q8 | **Chân `ReportWebFoot`** (`t7.css:1127`): đệm 12/16, `Row(spaceBetween)`, 13 `textSecondary` w400 1.55: trái "`reportPeriodRange(period)` · Số liệu đến `asOfText(asOf)`", phải: Theo sản phẩm "Hao hụt / huỷ ${moneyWithSpace(lossVnd)} không chia theo sản phẩm"; Theo đơn "Điều chỉnh giá vốn không chia xuống từng đơn."; NCC "Bấm một nhà cung cấp để xem sản phẩm đã nhập". **Không** viền trên (`t7.css:1127` không có `border-top`; nét ngăn là viền dưới ô dòng cuối bảng). Không viết widget mới: tách `_StockReportFooter` (`stock_report_wide.dart:243`) thành `ReportWebFoot` trong `reports/widgets/`, NXT dùng lại (golden F11 không đổi). |
| Q9 | **Hộp 520** `showGrossProfitDetailDialog(context, row, period)` (`gross_profit_detail_dialog.dart`, `profit-web.js:53-64`, `t7.css:1552-1562`): `InventoryDialogFrame(width: 520, leading: InventoryIconBox(VIcons.coins, tone: brand), title: row.name, subtitle: '${row.code} · ${row.uom} · ${reportPeriodLabel(period)}', body: …, footer: [VButton.primary('Đóng')])` (`button('Đóng')` mặc định `primary` — `ds.js:61`). Thân khe 16, đệm trên 16: nhóm "Doanh thu" (h3 12/16 w700 `textSecondary`, khe 4) dòng `_CalcLine(op, label, value)` lưới 16 · 1fr · auto khe 8, đệm 7/0, 13 `textSecondary`, dấu w600 `textMuted` canh giữa, số mono w600 `textPrimary`: "" Doanh thu · "−" Giảm trừ (trả / huỷ) · "=" Doanh thu thuần (**is-sum**: viền trên `borderDefault`, đệm trên 9, margin trên 2, nhãn + số w700 `textPrimary`); nhóm "Giá vốn": Giá vốn lúc bán · (`adj<0` ? "−" : "+") Điều chỉnh `moneyWithSpace(adj.abs())` · "−" Chiết khấu NCC · "=" Giá vốn sau điều chỉnh. Dải kết quả: nền `surfaceBrand` r12 đệm 14/16, trái "Lãi gộp" 15 w700 + "Doanh thu thuần − Giá vốn sau điều chỉnh" 12 w400 `textSecondary`; phải số 22/28 w700 mono `textBrand` (âm `danger`) + "Tỷ lệ ${marginText}" 12. Đóng (× / nút / scrim) ⇒ bỏ tô dòng. |
| Q10 | **Web NCC** (`supplier_purchase_wide.dart`, `supplier-purchase-web.js:19-40`, `t7.css:1565-1584`): loading — `.t7np-head` một `VSkeleton` cao 34 r6 rộng 240 + `.t7gp-sk` 4 dòng; error / empty như Q5 ("Không tải được báo cáo nhập hàng theo NCC." / "Chưa nhập hàng trong kỳ"). **Đầu thẻ** `.t7np-head` đệm 4 16 16, `Row(crossAxis: end)` khe 28: cột "Tổng giá gốc" 12 `textSecondary` + số 28/34 w700 mono `textBrand`; dòng (margin dưới 6) 13 `textSecondary` khe 10: "Tiền mua **x**" · vạch 1×14 `borderDefault` · "Chi phí thu mua **${signedMoney(freight)}**" · vạch · "Chiết khấu thương mại **${signedMoney(-tradeDiscount)}**" (số w600 `textPrimary` mono; 0 ⇒ "0 đ" — B2). **Bảng** 5 cột: Nhà cung cấp (caret `chevronRight`/`chevronDown` 18 `textMuted`, mở = `textBrand`, khe 8, `.t7sw-name` tên + "n phiếu · n sản phẩm") · Tỷ trọng giá gốc (thanh 180×8 r4 nền `surfaceCanvas`, phần đầy `actionPrimary` rộng `landed / max`, khe 10, "%" 12 mono `textSecondary` = `round(landed/total*100)` — B1) · Chi phí − chiết khấu (`signedMoney(freight − trade)`) · Giá gốc (w700) · Chiết khấu đạt mốc (`rebateVnd > 0` ⇒ `moneyWithSpace` `success` w600; không ⇒ "—" `textMuted`). Dòng mở: nền `surfaceBrand`, không viền dưới. |
| Q11 | **Bảng sản phẩm mở dưới dòng** (`.t7np-sub` + `.t7np-pt`): ô `colspan=5` đệm 0 16 16 44 nền `surfaceBrand`; bảng con nền `surface` viền `borderDefault` r10 `ClipRRect`: tiêu đề cao 34 đệm 0/12 12 w700 `textSecondary` viền dưới; ô cao 48 đệm 0/12 14, viền dưới trừ dòng cuối; cột Sản phẩm (`.t7sw-name`) · SL mua (`formatQuantity`) · SL tặng (0 ⇒ "—") · Tiền mua · Giá gốc (w700) · Đơn giá gốc (`avgLandedUnitCost == null ? '—' : '${unitCostText(v)}/${uom}'`). Không hover. |
| Q12 | **iPhone Lãi gộp** (`gross_profit_narrow.dart`, `profit.js:67-87`, `t7.css:2560-2591`): `Scaffold` nền `surfaceCanvas`, `VAppBar(title: 'Báo cáo', leading: ← 'Quay về Kho' → onBack)` như `stock_report_narrow.dart:92`; `WarehouseMobileSwitch(items: 3 báo cáo, selected: 1, onSelected: goToReport)`. **loading / error / denied** (như `mobileTabPage`, `profit.js:94`): không dải trên; loading `InventoryLoading(rows: 3)` trong cuộn đệm 16; error `InventoryEmpty` canh giữa dọc (tiêu đề lỗi, "Kiểm tra kết nối rồi thử lại.", nút "Thử lại"). **Còn lại:** `ReportNarrowTop` + cuộn (đệm 16 16 24 nền `surfaceCanvas`). Empty: khối `InventoryEmpty('Chưa có đơn bán trong kỳ', 'Đổi khoảng ngày để xem dữ liệu khác.')` đệm 32/8. Có dữ liệu: `ReportCalcHero` + tiêu đề nhóm "Theo sản phẩm n" / "Theo đơn n" + `ReportInsetGroup` + (Theo đơn) chú thích "Điều chỉnh giá vốn không chia xuống từng đơn." 12/16 `textMuted` margin 10 4 0. |
| Q13 | **`ReportNarrowTop`** (`.t7gpm-top`): nền `surface` viền dưới, đệm 8 16 12, khe 10. Hàng: nút kỳ viên (cao 34 r17 viền `borderDefault`, đệm ngang 10, khe 6, `calendar` 16 `textSecondary`, nhãn `reportPeriodLabel` 13 w600 `textPrimary`, `chevronDown` 16) + khe 10 + "`reportPeriodRange` · đến `reportAsOfShort(period, asOf, today)`" 12/16 `textSecondary` (một dòng, `ellipsis`) — **không** dùng `_PeriodPill` NXT (đệm 8/4 đã chỉnh riêng). Bấm nút → `showReportPeriodSheetNarrow`. Lãi gộp thêm `InventoryCompactSegmented` (nền `neutral150` đệm 2 r9, nút cao 32 r7 13 w600, chọn = nền `surface` + `shadow-1` chữ `textPrimary`, chưa chọn `textSecondary`) — kiểm số đo widget có sẵn với `t7.css:2565-2567`, lệch thì thêm tham số, không sửa mặc định. Khi loading lần đầu không có `asOf` ⇒ chỉ khoảng ngày. |
| Q14 | **`ReportCalcHero`** (`.t7gpm-hero` + `.t7gpm-calc`): thẻ `surface` viền r16 đệm 16; nhãn 13 `textSecondary` (1.55); số 30/38 w700 mono (`success` Lãi gộp, `textPrimary` NCC — `.t7spm`; âm `danger` — D2), margin trên 2; phép tính: margin trên 12, đệm trên 10, **viền trên gạch đứt** (`InventoryDashedBorderPainter`); mỗi dòng `Row(spaceBetween)` cao tối thiểu 30, 13 `textSecondary` / số mono `textPrimary`; dòng tổng (is-sum) w700 `textPrimary`. Dòng "= Lãi gộp" có viên tỷ lệ (`.t7gpm-pct`: margin trái 4, đệm 1/6, r8, nền `primary100`, 11 `textBrand`). Lãi gộp Theo SP: nhãn "Lãi sau hao hụt", dòng Doanh thu thuần · − Giá vốn · **= Lãi gộp [tỷ lệ]** · − Hao hụt / huỷ; Theo đơn: nhãn "Lãi gộp", dòng Doanh thu · − Giá vốn · **= Lãi gộp [tỷ lệ]**. NCC: nhãn "Tổng giá gốc · n phiếu" (n = Σ `receiptCount`), dòng Tiền mua · + Chi phí thu mua · − Chiết khấu thương mại · **= Giá gốc**. Giá trị dương dùng `moneyNoSpace`, có dấu `signedMoneyNoSpace` (D3). |
| Q15 | **`ReportInsetGroup`** (`.t7gpm-sec` + `.t7gpm-group`): tiêu đề margin 20 4 8, 12/16 w700 `textSecondary` + viên số (đệm 0/6 r8 nền `neutral150`); nhóm `surface` viền r12 `ClipRRect`; dòng cao tối thiểu 58 đệm 10 8 10 16 khe 10, vạch ngăn từ trái 16; cột trái (khe 3): tên 15/20 w600 `textPrimary` + các dòng phụ 12/16 mono `textSecondary`; cột phải canh phải khe 2: số 15 w700 mono (`success`; NCC `textPrimary`; âm `danger`) + tỷ lệ 12 mono `textSecondary`; `chevronRight` 18 `textMuted`. Lãi gộp SP: tên, "DT x" / "GV y"; đơn: mã mono + khe 6 + `VBadge('Giá tạm')`, "dd/MM · DT x" / "GV y"; NCC: tên, "n phiếu" (+ " · Chiết khấu đạt mốc **x**" khi `rebateVnd > 0`, không mono riêng phần chữ), phải giá gốc, không tỷ lệ. |
| Q16 | **Sheet iPhone** giữ `showGrossProfitProductSheet` / `showSupplierPurchaseSheet` (Flutter đang có, prototype vẽ đúng — `profit.js:122, 187`); xoá nhánh web (bảng) trong `supplier_purchase_sheet.dart` và mọi lời gọi sheet ở khổ rộng. Kiểm tiền trong sheet khớp ảnh 390 (đang "5.640.000đ" không cách, "Đơn giá gốc 188.000 đ/hộp" có cách theo `unitCostText` — giữ như ảnh). |
| Q17 | **Hàm thuần** (`logic/reports/report_view.dart`): `GrossProfitBarShares? grossProfitBarShares({required int net, required int cogs, required int loss, required int after})` (B1); `double supplierShareOfMax(int landed, int max)` + `int supplierSharePct(int landed, int total)` (B1); `String signedMoneyNoSpace(int v)` (D3); `bool profitIsNegative(int v)` (D2); dòng ngày iPhone dùng `reportPeriodRange` (`report_period.dart:78`, như `stock_report_narrow.dart:194`), nhãn kỳ `reportPeriodLabel` (`:91`) — không viết hàm mới. |
| Q18 | **Dọn:** xoá `report_period_sheet.dart` (`ReportPeriodSheet` cũ — sau F12 không còn ai gọi; `ReportPeriodBar` nằm file nào thì giữ lại / chuyển sang `reports_ui.dart` nếu cùng file) + `report_period_sheet_test.dart`; xoá `ReportTotalLine`, `ReportNote`, `reportBackButton` nếu hết người dùng (grep); `reports_golden_test.dart` bỏ ca `GROSS_PROFIT_PRODUCT`, `SUPPLIER_PURCHASES` + PNG (như F11 B11); `InventoryDenied` giữ (stock list còn dùng). |

### Sửa kèm (lỗi thấy khi viết plan)

| # | Lỗi | Sửa |
|---|---|---|
| B1 | Web thanh chia đoạn `profit-web.js:35-37` chia cho `T.net` và đặt `width` âm khi lãi < 0 hoặc hao hụt > lãi gộp; `net = 0` ⇒ `NaN%`. Thanh tỷ trọng NCC `:30, 36` chia cho `max` / `T.landed` = 0 khi toàn hàng tặng ⇒ `NaN` | `grossProfitBarShares` trả `null` khi `net <= 0` hoặc một phần < 0 ⇒ không vẽ thanh (chú thích vẫn hiện); `supplierShareOfMax` / `supplierSharePct` trả 0 khi mẫu ≤ 0. Test đơn vị đủ ca. Prototype thêm chặn tương tự (`Math.max(0, …)`, mẫu 0 ⇒ 0) — ảnh mẫu không đổi |
| B2 | Web đầu thẻ NCC in "**−0 đ**" (ảnh `proto-supplier-purchase__list-1280.png`: "Chiết khấu thương mại −0 đ"); "+0 đ" nếu không có chi phí (`supplier-purchase-web.js:32` ghép tay "+"/"−") | Flutter dùng `signedMoney(freight)` / `signedMoney(-trade)` (0 ⇒ "0 đ"); **sửa prototype** `:32` dùng `sgn(T.freight)` / `sgn(-T.trade)`; chụp lại `supplier-purchase__list` + `__supplier-sheet` 1280 |
| B3 | Lãi âm tô xanh (D2) | theo D2 |
| B4 | iPhone trộn hai kiểu tiền trong một thẻ (D3) | theo D3 |
| B5 | `GrossProfitPage` / `SupplierPurchasePage` dùng `inventoryIsWide` và route `builder` (có hiệu ứng khi đổi báo cáo) | Q1, Q4 |
| B6 | `cases.js:401` mô tả "Đơn giá gốc (189.383,71 đ/hộp)" không khớp dữ liệu (Minh Dũng Nobivac 188.000 đ/hộp) | Sửa câu ca thành "188.000 đ/hộp" (không đổi ảnh) |

## Ảnh

Nguồn: `specs/themes/theme-07/03.design/prototype/html/tools/proto-final/{iphone,web}/{gross-profit,supplier-purchase}__*.png` **chụp lại 2026-12-15** (`python3 tools/serve.py` + `node tools/capture.mjs gross-profit|supplier-purchase`), đã chép `img/T7-F12/` (24 ảnh) + 3 ảnh 1024 chụp riêng (Chrome headless `--window-size=1024,800`): `proto-gross-profit__product-1024`, `__order-1024`, `proto-supplier-purchase__supplier-sheet-1024`. Task 0 chụp lại các ca đổi theo D3 (390) và B2 (1280).

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| gross-profit__product | ![](img/T7-F12/proto-gross-profit__product-390.png) | ![](img/T7-F12/flutter-gross-profit__product-390.png) | ![](img/T7-F12/proto-gross-profit__product-1280.png) | ![](img/T7-F12/flutter-gross-profit__product-1280.png) |
| gross-profit__order | ![](img/T7-F12/proto-gross-profit__order-390.png) | ![](img/T7-F12/flutter-gross-profit__order-390.png) | ![](img/T7-F12/proto-gross-profit__order-1280.png) | ![](img/T7-F12/flutter-gross-profit__order-1280.png) |
| gross-profit__product-sheet | ![](img/T7-F12/proto-gross-profit__product-sheet-390.png) | ![](img/T7-F12/flutter-gross-profit__product-sheet-390.png) | ![](img/T7-F12/proto-gross-profit__product-sheet-1280.png) | ![](img/T7-F12/flutter-gross-profit__product-sheet-1280.png) |
| gross-profit__period-sheet | ![](img/T7-F12/proto-gross-profit__period-sheet-390.png) | ![](img/T7-F12/flutter-gross-profit__period-sheet-390.png) | ![](img/T7-F12/proto-gross-profit__period-sheet-1280.png) | ![](img/T7-F12/flutter-gross-profit__period-sheet-1280.png) |
| gross-profit__empty | ![](img/T7-F12/proto-gross-profit__empty-390.png) | ![](img/T7-F12/flutter-gross-profit__empty-390.png) | ![](img/T7-F12/proto-gross-profit__empty-1280.png) | ![](img/T7-F12/flutter-gross-profit__empty-1280.png) |
| gross-profit__loading | ![](img/T7-F12/proto-gross-profit__loading-390.png) | ![](img/T7-F12/flutter-gross-profit__loading-390.png) | ![](img/T7-F12/proto-gross-profit__loading-1280.png) | ![](img/T7-F12/flutter-gross-profit__loading-1280.png) |
| gross-profit__error | ![](img/T7-F12/proto-gross-profit__error-390.png) | ![](img/T7-F12/flutter-gross-profit__error-390.png) | ![](img/T7-F12/proto-gross-profit__error-1280.png) | ![](img/T7-F12/flutter-gross-profit__error-1280.png) |
| supplier-purchase__list | ![](img/T7-F12/proto-supplier-purchase__list-390.png) | ![](img/T7-F12/flutter-supplier-purchase__list-390.png) | ![](img/T7-F12/proto-supplier-purchase__list-1280.png) | ![](img/T7-F12/flutter-supplier-purchase__list-1280.png) |
| supplier-purchase__supplier-sheet | ![](img/T7-F12/proto-supplier-purchase__supplier-sheet-390.png) | ![](img/T7-F12/flutter-supplier-purchase__supplier-sheet-390.png) | ![](img/T7-F12/proto-supplier-purchase__supplier-sheet-1280.png) | ![](img/T7-F12/flutter-supplier-purchase__supplier-sheet-1280.png) |
| supplier-purchase__empty | ![](img/T7-F12/proto-supplier-purchase__empty-390.png) | ![](img/T7-F12/flutter-supplier-purchase__empty-390.png) | ![](img/T7-F12/proto-supplier-purchase__empty-1280.png) | ![](img/T7-F12/flutter-supplier-purchase__empty-1280.png) |
| supplier-purchase__loading | ![](img/T7-F12/proto-supplier-purchase__loading-390.png) | ![](img/T7-F12/flutter-supplier-purchase__loading-390.png) | ![](img/T7-F12/proto-supplier-purchase__loading-1280.png) | ![](img/T7-F12/flutter-supplier-purchase__loading-1280.png) |
| supplier-purchase__error | ![](img/T7-F12/proto-supplier-purchase__error-390.png) | ![](img/T7-F12/flutter-supplier-purchase__error-390.png) | ![](img/T7-F12/proto-supplier-purchase__error-1280.png) | ![](img/T7-F12/flutter-supplier-purchase__error-1280.png) |

Ảnh 1024: ![](img/T7-F12/proto-gross-profit__product-1024.png) ![](img/T7-F12/proto-gross-profit__order-1024.png) ![](img/T7-F12/proto-supplier-purchase__supplier-sheet-1024.png) ↔ `flutter-…-1024.png` cùng tên (bảng không cắt chữ, thanh tỷ trọng 180 không tràn).

Ảnh thêm (không có proto): `flutter-gross-profit__negative-1280.png` + `-390.png` (D2: lãi âm đỏ, thanh ẩn — B1), `flutter-supplier-purchase__two-open-1280.png` (D4: bấm dòng thứ hai ⇒ dòng đầu đóng).

### Đối chiếu ảnh

Mỗi cặp ghi ✅ / lệch (vị trí, số đo trên PNG) ở mục Kết quả. Lệch chấp nhận được: thứ tự dòng (D6 — golden đã xếp theo prototype nên không lệch); khác 1 px khử răng cưa. Ca `period-sheet` 390 so với sheet F11 (`showReportPeriodSheetNarrow`, ô "Tháng trước" chọn); 1280 so với thả xuống F11 (`initiallyOpenPeriod`, "Tháng trước" ✓).

### Dữ liệu mẫu (chạy `profit.js`, 2026-12-15)

- Kỳ: Tháng 11/2026 (01/11 – 30/11/2026), `asOf` 01/12/2026 09:41, `today` = 01/12/2026 09:41 ⇒ iPhone "đến 01/12".
- `GP_ROWS` (id · tên · mã · ĐVT · doanh thu · giảm trừ · thuần · GV lúc bán · ĐC · CK NCC · GV sau ĐC · lãi · tỷ lệ): nob Nobivac DHPPi SP-000184 hộp 7.540.000 · 260.000 · 7.280.000 · 5.152.000 · +31.000 · 0 · 5.183.000 · 2.097.000 · 28,8 — amx Amox 500 SP-000066 hộp 4.455.000 · 0 · 4.455.000 · 3.151.500 · 0 · 120.000 · 3.031.500 · 1.423.500 · 32,0 — enro Enrofloxacin 10% SP-000091 chai 570.000 · 0 · 570.000 · 366.000 · 0 · 0 · 366.000 · 204.000 · 35,8 — oxy Oxytetracycline LA SP-000147 chai 1.440.000 · 0 · 1.440.000 · 960.000 · 0 · 0 · 960.000 · 480.000 · 33,3 — fro Frontline Plus chó 10–20kg SP-000203 tuýp 1.110.000 · 0 · 1.110.000 · 768.000 · +9.000 · 0 · 777.000 · 333.000 · 30,0 — rc Royal Canin Mini Adult 2kg SP-000031 gói 2.100.000 · 0 · 2.100.000 · 1.710.000 · −10.000 · 0 · 1.700.000 · 400.000 · 19,0.
- `GP_TOTALS`: thuần 16.955.000 · GV 12.017.500 · lãi gộp 4.937.500 (29,1%) · hao hụt 368.000 · lãi sau hao hụt 4.569.500.
- `ORDER_ROWS` (mã · ngày · DT · GV · lãi · tỷ lệ · giá tạm): DH-261103-0012 03/11 1.560.000 1.104.000 456.000 29,2 ✓ · DH-261105-0018 05/11 1.620.000 1.146.000 474.000 29,3 · DH-261108-0022 08/11 1.146.000 750.000 396.000 34,6 · DH-261112-0031 12/11 2.600.000 1.840.000 760.000 29,2 ✓ · DH-261114-0026 14/11 1.215.000 859.500 355.500 29,3 · DH-261118-0035 18/11 1.974.000 1.344.000 630.000 31,9 · DH-261121-0040 21/11 1.215.000 859.500 355.500 29,3 · DH-261125-0047 25/11 3.380.000 2.392.000 988.000 29,2 ✓ · DH-261127-0051 27/11 2.100.000 1.710.000 390.000 18,6 · DH-261130-0058 30/11 405.000 286.500 118.500 29,3. Tổng: DT 17.215.000 · GV 12.291.500 · lãi 4.923.500 (ảnh web "tỷ lệ 28,6%" — fixture `marginPct` 28.6).
- `PURCHASES` (NCC · phiếu · tiền mua · chi phí · CK TM · giá gốc · CK đạt mốc · sản phẩm [SL mua, tặng, tiền mua, giá gốc, đơn giá gốc]): Đại lý Thuốc thú y Minh Dũng 1 · 7.460.000 · 0 · 0 · 7.460.000 · 0 · [Nobivac 30, 0, 5.640.000, 5.640.000, 188.000 · Frontline 14, 0, 1.820.000, 1.820.000, 130.000] — Công ty TNHH Thú y An Việt 1 · 4.636.000 · 26.000 · 0 · 4.662.000 · 0 · [Frontline 24, 0, 3.072.000, 3.089.229, 128.717,875 · Amox 500 17, 0, 1.564.000, 1.572.771, 92.515,94] — Công ty CP Dược thú y Phương Nam 1 · 1.488.000 · 0 · 0 · 1.488.000 · 176.700 · [Oxytetracycline LA 31, 0, 1.488.000, 1.488.000, 48.000] — Mua lẻ / khác (`isSystem`) 1 · 1.392.000 · 0 · 0 · 1.392.000 · 0 · [Pate Whiskas cá ngừ 85g SP-000045 lon 96, 0, 1.392.000, 1.392.000, 14.500]. Tổng: tiền mua 14.976.000 · chi phí 26.000 · CK TM 0 · giá gốc 15.002.000 · 4 phiếu.

## Bảng "Đang làm gì"

| Task | Trạng thái | Ghi chú |
|---|---|---|
| 0 Mốc test + prototype | ⬜ | |
| 1 Hàm thuần | ⬜ | |
| 2 Dùng chung (toolbar, goToReport, top/hero/group) | ⬜ | |
| 3 Web Lãi gộp + hộp 520 | ⬜ | |
| 4 Web NCC | ⬜ | |
| 5 iPhone Lãi gộp | ⬜ | |
| 6 iPhone NCC | ⬜ | |
| 7 Route + trang | ⬜ | |
| 8 Golden + đối chiếu ảnh | ⬜ | |
| 9 Dọn + tài liệu | ⬜ | |

## Review Focus

- Chữ phụ không bị đậm (mọi `copyWith` có `fontWeight`), chữ không line-height = 1.55.
- Tiền web có cách / iPhone không cách (D3), không còn "−0" / "+0" (B2), dấu trừ U+2212.
- Thanh chia đoạn / thanh tỷ trọng không vỡ khi số âm hoặc 0 (B1) — có test.
- Hộp 520: dòng tô xanh khi mở, hết tô khi đóng; nút "Đóng" primary; tiêu đề có icon coins.
- NCC: một dòng mở (D4); bảng con đúng cỡ (14 ô, 12 tiêu đề, cao 34/48), "—" cho SL tặng 0.
- iPhone loading / error không có dải trên; empty có dải trên.
- `t7f11_golden_test` chạy lại không `--update-goldens` vẫn đạt (Q2, Q3).
- Không còn import `ReportPeriodSheet`, `InventoryDenied` ở hai trang; `check_feature_imports` sạch.

### Task 0: Mốc test + prototype (D2, D3, B1, B2, B6)

- [ ] **Step 1:** chạy mốc: `cd apps/erp && flutter test test/features/inventory/presentation/reports test/features/inventory/logic/reports test/features/inventory/presentation/golden/t7f11_golden_test.dart` — ghi số đạt / lỗi vào Kết quả.
- [ ] **Step 2:** sửa prototype (theo D2/D3 đã duyệt — phương án (b) thì bỏ phần tương ứng): `profit.js` thêm `signedMoneyNoSpace` (hoặc `money` có dấu) cho iPhone `:76, 79, 84` (D3); class `is-neg` + CSS `danger` cho số âm (D2, `profit-web.js:36, 62`, `profit.js:76, 79, 84`, `t7.css` cạnh `:1544, 1562, 2571, 2585`); chặn thanh (B1, `profit-web.js:35-37`, `supplier-purchase-web.js:30, 36`); `supplier-purchase-web.js:32` dùng `sgn` (B2); `cases.js:401` câu đơn giá (B6).
- [ ] **Step 3:** `python3 tools/serve.py` (nền) + `node tools/capture.mjs gross-profit` + `node tools/capture.mjs supplier-purchase`; chép đè `img/T7-F12/proto-…` (390 / 1280); mở `gross-profit__product-390` ("+4.569.500đ") và `supplier-purchase__list-1280` ("0 đ") xác nhận; tắt server.

### Task 1: Hàm thuần (Q17, B1, D2, D3)

- [ ] Viết test trước `test/features/inventory/logic/reports/report_view_test.dart` (thêm nhóm): `grossProfitBarShares` (mẫu 16.955.000 / 12.017.500 / 368.000 / 4.569.500 ⇒ phần ≈ 0,7088 / 0,0217 / 0,2695 (so `closeTo(…, 1e-4)`); `net = 0` ⇒ null; `after < 0` ⇒ null), `supplierShareOfMax(0, 0) == 0`, `supplierSharePct(7460000, 15002000) == 50`, `signedMoneyNoSpace(4569500) == '+4.569.500đ'`, `(-368000)` ⇒ `'−368.000đ'`, `0` ⇒ `'0đ'`.
- [ ] Viết hàm trong `report_view.dart`; chạy test.

### Task 2: Dùng chung (Q2, Q3, Q13–Q15)

- [ ] `reports_ui.dart`: `goToReport`; thay 4 chỗ (Q3).
- [ ] `widgets/report_web_toolbar.dart` (`ReportWebToolbar`); `StockReportWide` dùng; chạy `t7f11_golden_test.dart` **không** update — phải đạt.
- [ ] `widgets/report_narrow_top.dart` (`ReportNarrowTop`), `widgets/report_calc_hero.dart` (`ReportCalcHero`, `ReportCalcLine`), `widgets/report_inset_group.dart` (`ReportInsetGroup`, `ReportInsetRow`) + test widget nhỏ (chữ, màu âm).

### Task 3: Web Lãi gộp + hộp 520 (Q5–Q9, D1, D2, D7)

- [ ] `gross_profit_wide.dart` (`GrossProfitWide`, `_GpBridge`, `_GpProductTable`, `_GpOrderTable`), `widgets/report_web_foot.dart` (`ReportWebFoot` tách từ `_StockReportFooter`, NXT dùng lại), `gross_profit_detail_dialog.dart`.
- [ ] Test `gross_profit_page_test.dart` (1280): bấm "Theo đơn" gọi `setMode`; bấm dòng Amox mở hộp "Amox 500" + "SP-000066 · hộp · Tháng 11/2026", dòng tô `surfaceBrand`; "Đóng" đóng hộp, bỏ tô; bấm dòng đơn push `/sales/orders/<id>`; lỗi / denied hiện "Không tải được báo cáo lãi gộp." + "Thử lại"; số âm màu `danger`, thanh ẩn.

### Task 4: Web NCC (Q10, Q11, D4, B2)

- [ ] `supplier_purchase_wide.dart` (`SupplierPurchaseWide`, `_NpHead`, `_NpTable`, `_NpProducts`).
- [ ] Test `supplier_purchase_page_test.dart` (1280): bấm Minh Dũng mở bảng con (Nobivac DHPPi · 30 · — · 5.640.000 đ · **5.640.000 đ** · 188.000 đ/hộp); bấm An Việt ⇒ Minh Dũng đóng; bấm lại An Việt ⇒ đóng; đổi kỳ ⇒ đóng hết; "Chiết khấu thương mại 0 đ"; Phương Nam "176.700 đ" màu `success`.

### Task 5: iPhone Lãi gộp (Q12–Q15, D2, D3, D5)

- [ ] `gross_profit_narrow.dart`; `GrossProfitPage` rẽ khổ.
- [ ] Test 390: app bar "Báo cáo"; thanh viên "Lãi gộp" chọn, bấm "Nhập – xuất – tồn" `go('/warehouse/reports/stock?from=2026-11-01&to=2026-11-30')`; nút kỳ mở sheet F11; "01/11 – 30/11/2026 · đến 01/12"; hero "+4.569.500đ"; dòng Amox mở sheet cũ; Theo đơn: badge "Giá tạm" ở 3 đơn, chú thích chân; loading / error không có nút kỳ.

### Task 6: iPhone NCC (Q12–Q16, D3)

- [ ] `supplier_purchase_narrow.dart`; `SupplierPurchasePage` rẽ khổ; xoá nhánh web trong `supplier_purchase_sheet.dart`.
- [ ] Test 390: "Tổng giá gốc · 4 phiếu", "15.002.000đ", 4 dòng phép tính; Phương Nam "1 phiếu · Chiết khấu đạt mốc 176.700đ"; bấm Minh Dũng mở sheet cũ.

### Task 7: Route + trang (Q1, Q4)

- [ ] `reports_routes.dart` hai route `WarehouseTabPage`; test `reports_flow_test.dart`: từ NXT web bấm "Lãi gộp" → không hiệu ứng (route `WarehouseTabPage`), giữ kỳ; bấm "Nhập hàng theo NCC" → trang NCC giữ kỳ; iPhone ← về `/warehouse`.

### Task 8: Golden + đối chiếu ảnh

- [ ] `test/features/inventory/presentation/golden/t7f12_golden_test.dart` (khung theo `t7f11_golden_test.dart`, font thật, dữ liệu mục "Dữ liệu mẫu"): 12 ca × 390 + 1280 = 24, thêm 3 ảnh 1024 + 3 ảnh thêm ⇒ 30 PNG `img/T7-F12/flutter-…`.
- [ ] Đối chiếu từng cặp, ghi bảng ở Kết quả (số đo bằng mặt cắt PNG nếu lệch).

### Task 9: Dọn + tài liệu (Q18)

- [ ] Xoá `report_period_sheet.dart` (giữ `ReportPeriodBar`) + test; xoá helper hết người dùng; bỏ 2 ca + PNG cũ ở `reports_golden_test.dart`.
- [ ] `dart analyze lib test`, `dart run tool/check_feature_imports.dart`, chạy lại test Task 0 Step 1 + `t7f1…t7f11` golden không update.
- [ ] PLAN.md: T7-F12 ✅ làm; CHECKLIST Theme 7 (nếu có dòng SCR-055 lãi gộp / NCC).

## Kiểm tay (người dùng)

- Web 1280: Kho → Báo cáo → Lãi gộp → đổi Theo đơn → bấm đơn (sang Đơn hàng, ← về) → bấm Nhập hàng theo NCC → mở / đóng dòng; đổi kỳ Tháng trước.
- iPhone: Kho → Báo cáo → thanh viên Lãi gộp / NCC, sheet kỳ, sheet SP / NCC.
- Dữ liệu dev thật: kỳ có lãi âm (nếu có) hiện đỏ.

## Kết quả

_(điền khi làm)_

## Review

_(điền khi review)_

## Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `kho('loaded','history',true, …)` | `WarehouseWebFrame(active: WarehouseTab.reports)` + `WarehouseWebCard` |
| `.t7k-tool` + `seg(REPORTS)` + `.t7rr-right` nút kỳ | `ReportWebToolbar(selected: 1 / 2)` (Q2) |
| `periodMenu('last')` | `ReportPeriodButton(initiallyOpen)` F11 |
| `.t7gp2` | `_GpBridge` (Q6) |
| `seg([['Theo sản phẩm'],['Theo đơn']])` | `WarehouseSegmented(showCounts: false)` |
| `.t7sw-table.t7gp-t` | `_GpProductTable` / `_GpOrderTable` (Q7) |
| `badge('Giá tạm', warning)` | `VBadge(tone: warning)` |
| `.t7rr-foot` | `ReportWebFoot` (tách từ `_StockReportFooter` — Q8) |
| `.t7cp-d.t7cs-d` 520 + `.t7gq` | `InventoryDialogFrame(width: 520)` + `_CalcGroup` / `_CalcLine` / `_CalcEnd` (Q9) |
| `.t7hw-ic` coins | `InventoryIconBox(VIcons.coins)` |
| `.t7np-head` | `_NpHead` (Q10) |
| `.t7np-row` / `.t7np-track` / `.t7np-reb` | `_NpTable` dòng + `_ShareTrack` |
| `.t7np-sub` + `.t7np-pt` | `_NpProducts` (Q11) |
| `.t7sw-none` | `WarehouseNoResult` |
| `appBar('Báo cáo', ← 'Quay về Kho')` | `VAppBar` như `stock_report_narrow.dart:92` |
| `mobileSwitch(REPORT_TABS, i)` | `WarehouseMobileSwitch(selected: i)` |
| `.t7gpm-top` / `.t7gpm-period` / `.t7gpm-asof` / `.t7gpm-seg` | `ReportNarrowTop` + `InventoryCompactSegmented` (Q13) |
| `.t7gpm-hero` / `.t7gpm-calc` / `.t7gpm-pct` | `ReportCalcHero` (Q14) |
| `.t7gpm-sec` / `.t7gpm-group` | `ReportInsetGroup` (Q15) |
| `invEmpty` / `invLoading` | `InventoryEmpty` / `InventoryLoading` |
| `grossProfitSheet` / `supplierPurchaseSheet` | `showGrossProfitProductSheet` / `showSupplierPurchaseSheet` (giữ — Q16) |

## Code prototype (chép nguyên văn)


### Web — Lãi gộp + hộp 520 — `profit-web.js:1-67`

```js
// SCR-055 · Lãi gộp — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA2 "Từ doanh thu đến lãi"). iPhone giữ profit.js.
// Nằm trong tab "Báo cáo" của trang Kho (nút "Lãi gộp" của nhóm chọn báo cáo; không còn trang riêng có ←). Hàng công cụ: nhóm chọn báo cáo | nút kỳ (thả xuống như NXT).
// Khối cầu nối: số lớn "Lãi sau hao hụt" + câu doanh thu thuần · tỷ lệ | "Theo sản phẩm | Theo đơn"; thanh ngang chia đoạn trên 100% doanh thu thuần
// (Giá vốn xám · Hao hụt đỏ · Lãi sau hao hụt xanh) + chú thích số và "Lãi gộp …". Bảng gọn 5 cột (Sản phẩm · Doanh thu thuần · Giá vốn sau điều chỉnh · Lãi gộp · Tỷ lệ ›);
// bấm dòng mở hộp 520 "Phép tính có dấu" (Live 2026-12-03 PA1: nhóm Doanh thu / Giá vốn có − + =, dải Lãi gộp + tỷ lệ; Điều chỉnh, Chiết khấu NCC ở đây). Theo đơn: thanh Giá vốn | Lãi gộp, bảng đơn + badge "Giá tạm".
// Đưa vào tab, tỷ lệ tổng, thanh chia đoạn là thêm cho web.
import { badge, button, esc, icon, skeleton } from './ds.js';
import { kho, seg } from './hub-web.js';
import { LAST_MONTH, reportPeriodLabel, reportPeriodRange } from './report.js';
import { periodMenu } from './report-web.js';
import { GP_ROWS, GP_TOTALS as T, ORDER_ROWS, marginText } from './profit.js';

const AS_OF = '01/12/2026 · 09:41';
const REPORTS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const sm = (n) => (n === 0 ? '0 đ' : `${n < 0 ? '−' : '+'}${Math.abs(Math.round(n)).toLocaleString('de-DE')} đ`);
const name = (r) => `<span class="t7sw-name"><b>${esc(r.name)}</b><small>${esc(r.code)} · ${esc(r.uom)}</small></span>`;

/** state: product | order | product-sheet | period-sheet | empty | loading | error | denied → { page, overlay } */
export function webGrossProfitPage(state) {
  const wrap = (inner) => kho('loaded', 'history', true, inner);
  const open = state === 'period-sheet';
  const period = `<span class="t7nxp-w"><button type="button" class="t7-btn t7-btn--secondary t7rr-period${open ? ' is-open' : ''}">${icon('calendar')}<span>${reportPeriodLabel(LAST_MONTH)}</span>${icon('chevronDown')}</button>${open ? periodMenu('last') : ''}</span>`;
  const tool = `<div class="t7k-tool">${seg(REPORTS.map((l, i) => [l, null, i === 1]))}<div class="t7rr-right">${period}</div></div>`;
  const none = (t, d, a = '') => `<div class="t7sw-none"><b>${esc(t)}</b><span>${esc(d)}</span>${a}</div>`;
  if (state === 'loading') return { page: wrap(`<section class="t7hw-card">${tool}<div class="t7gp2">${skeleton(34, { radius: 6, w: '30%' })}${skeleton(16, { radius: 8 })}${skeleton(14, { radius: 4, w: '60%' })}</div><div class="t7gp-sk">${skeleton(14, { radius: 4 }).repeat(5)}</div></section>`) };
  if (state === 'error') return { page: wrap(`<section class="t7hw-card">${tool}${none('Không tải được báo cáo lãi gộp.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))}</section>`) };
  if (state === 'empty') return { page: wrap(`<section class="t7hw-card">${tool}${none('Chưa có đơn bán trong kỳ', 'Đổi khoảng ngày để xem dữ liệu khác.')}</section>`) };

  const byOrder = state === 'order';
  const view = seg([['Theo sản phẩm', null, !byOrder], ['Theo đơn', null, byOrder]]);
  const foot = (extra) => `<footer class="t7rr-foot"><span>${reportPeriodRange(LAST_MONTH)} · Số liệu đến ${AS_OF}</span><span>${extra}</span></footer>`;
  let bridge; let table; let note;
  if (!byOrder) {
    const w = (v) => `${(v / T.net * 100).toFixed(1)}%`;
    bridge = `<div class="t7gp2"><div class="t7gp2-h"><div><span>Lãi sau hao hụt</span><b class="t7-mono">${sm(T.after)}</b><small>trên doanh thu thuần ${money(T.net)} · tỷ lệ lãi gộp ${marginText(T.gp / T.net * 100)}</small></div>${view}</div>
      <div class="t7gp2-bar"><b class="is-cogs" style="width:${w(T.cogs)}"></b><b class="is-loss" style="width:${w(T.loss)}"></b><b class="is-gp" style="width:${w(T.after)}"></b></div>
      <div class="t7gp2-leg"><span><em class="is-cogs"></em>Giá vốn <b class="t7-mono">${money(T.cogs)}</b></span><span><em class="is-loss"></em>Hao hụt / huỷ <b class="t7-mono">${money(T.loss)}</b></span><span><em class="is-gp"></em>Lãi sau hao hụt <b class="t7-mono">${money(T.after)}</b></span><span class="t7gp2-gp">Lãi gộp <b class="t7-mono">${sm(T.gp)}</b></span></div></div>`;
    table = `<table class="t7sw-table t7sw-table--click t7rr-table t7gp-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Doanh thu thuần</th><th class="is-num">Giá vốn sau điều chỉnh</th><th class="is-num">Lãi gộp</th><th class="is-num">Tỷ lệ</th><th></th></tr></thead><tbody>${GP_ROWS.map((r) => `<tr class="${state === 'product-sheet' && r.id === 'amx' ? 'is-sel' : ''}"><td>${name(r)}</td><td class="is-num t7-mono">${money(r.net)}</td><td class="is-num t7-mono">${money(r.cogsAfter)}</td><td class="is-num t7-mono"><b>${sm(r.gp)}</b></td><td class="is-num t7-mono">${marginText(r.margin)}</td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}</tbody></table>`;
    note = foot(`Hao hụt / huỷ ${money(T.loss)} không chia theo sản phẩm`);
  } else {
    const r = ORDER_ROWS.reduce((s, o) => s + o.revenue, 0); const c = ORDER_ROWS.reduce((s, o) => s + o.cogs, 0);
    const w = (v) => `${(v / r * 100).toFixed(1)}%`;
    bridge = `<div class="t7gp2"><div class="t7gp2-h"><div><span>Lãi gộp</span><b class="t7-mono">${sm(r - c)}</b><small>trên doanh thu ${money(r)} · ${ORDER_ROWS.length} đơn · tỷ lệ ${marginText((r - c) / r * 100)}</small></div>${view}</div>
      <div class="t7gp2-bar"><b class="is-cogs" style="width:${w(c)}"></b><b class="is-gp" style="width:${w(r - c)}"></b></div>
      <div class="t7gp2-leg"><span><em class="is-cogs"></em>Giá vốn lúc bán <b class="t7-mono">${money(c)}</b></span><span><em class="is-gp"></em>Lãi gộp <b class="t7-mono">${money(r - c)}</b></span></div></div>`;
    const prov = badge('Giá tạm', { tone: 'warning' });
    table = `<table class="t7sw-table t7sw-table--click t7rr-table t7gp-t"><thead><tr><th>Đơn</th><th>Ngày</th><th class="is-num">Doanh thu</th><th class="is-num">Giá vốn lúc bán</th><th class="is-num">Lãi gộp</th><th class="is-num">Tỷ lệ</th><th></th></tr></thead><tbody>${ORDER_ROWS.map((o) => `<tr><td><span class="t7pf-order"><span class="t7-mono">${o.code}</span>${o.prov ? prov : ''}</span></td><td class="t7-mono">${o.date}</td><td class="is-num t7-mono">${money(o.revenue)}</td><td class="is-num t7-mono">${money(o.cogs)}</td><td class="is-num t7-mono"><b>${sm(o.gp)}</b></td><td class="is-num t7-mono">${marginText(o.margin)}</td><td class="t7sw-chev">${icon('chevronRight')}</td></tr>`).join('')}</tbody></table>`;
    note = foot('Điều chỉnh giá vốn không chia xuống từng đơn.');
  }
  const page = wrap(`<section class="t7hw-card">${tool}${bridge}${table}${note}</section>`);
  let overlay = '';
  if (state === 'product-sheet') {
    const r = GP_ROWS.find((x) => x.id === 'amx');
    // Hộp chi tiết (Live 2026-12-03 PA1 "Phép tính có dấu"): hai nhóm Doanh thu / Giá vốn, dòng có dấu − + =, dải kết quả Lãi gộp + tỷ lệ ở đáy thân hộp.
    const ln = (op, k, v, cls = '') => `<div class="t7gq-l${cls ? ` ${cls}` : ''}"><i>${op}</i><span>${esc(k)}</span><b class="t7-mono">${esc(v)}</b></div>`;
    overlay = `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:520px" role="dialog" aria-modal="true" aria-label="${esc(r.name)}">
      <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic">${icon('coins')}</span><span><h2>${esc(r.name)}</h2><small>${esc(r.code)} · ${esc(r.uom)} · ${reportPeriodLabel(LAST_MONTH)}</small></span></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
      <div class="t7cp-b t7gq">
        <div class="t7gq-g"><h3>Doanh thu</h3>${ln('', 'Doanh thu', money(r.revenue))}${ln('−', 'Giảm trừ (trả / huỷ)', money(r.deduction))}${ln('=', 'Doanh thu thuần', money(r.net), 'is-sum')}</div>
        <div class="t7gq-g"><h3>Giá vốn</h3>${ln('', 'Giá vốn lúc bán', money(r.cogsAtSale))}${ln(r.adj < 0 ? '−' : '+', 'Điều chỉnh', money(Math.abs(r.adj)))}${ln('−', 'Chiết khấu NCC', money(r.rebate))}${ln('=', 'Giá vốn sau điều chỉnh', money(r.cogsAfter), 'is-sum')}</div>
        <div class="t7gq-end"><span>Lãi gộp<small>Doanh thu thuần − Giá vốn sau điều chỉnh</small></span><span><b class="t7-mono">${sm(r.gp)}</b><small>Tỷ lệ ${marginText(r.margin)}</small></span></div>
      </div>
      <footer><span class="t7-grow"></span>${button('Đóng')}</footer></section></div>`;
  }
  return { page, overlay };
}
```

### Web — Nhập hàng theo NCC — `supplier-purchase-web.js:1-41`

```js
// SCR-055 · Nhập hàng theo NCC — bản web (≥ 1024), chốt Impeccable Live 2026-12-03 (PA2 "Mở tại chỗ"). iPhone giữ profit.js.
// Nằm trong tab "Báo cáo" của trang Kho (nút "Nhập hàng theo NCC" của nhóm chọn báo cáo sáng; không còn trang riêng có ←). Hàng công cụ: nhóm chọn báo cáo | nút kỳ.
// Đầu thẻ: số lớn "Tổng giá gốc" + Tiền mua · Chi phí thu mua (+) · Chiết khấu thương mại (−). Bảng NCC: tên + "n phiếu · n sản phẩm", thanh tỷ trọng giá gốc,
// Chi phí − chiết khấu (có dấu), Giá gốc (đậm), Chiết khấu đạt mốc (xanh / —). Bấm dòng mở bảng sản phẩm ngay dưới dòng (thay sheet "Chi tiết NCC"):
// Sản phẩm · SL mua · SL tặng · Tiền mua · Giá gốc · Đơn giá gốc. Đưa vào tab, đầu thẻ, thanh tỷ trọng, mở tại chỗ là thêm cho web.
import { button, esc, icon, skeleton } from './ds.js';
import { formatQuantity } from './data.js';
import { kho, seg } from './hub-web.js';
import { LAST_MONTH, reportPeriodLabel, reportPeriodRange } from './report.js';
import { PURCHASES, unitCostText } from './profit.js';

const AS_OF = '01/12/2026 · 09:41';
const REPORTS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
const money = (n) => `${Math.round(n).toLocaleString('de-DE')} đ`;
const sgn = (n) => (n === 0 ? '0 đ' : `${n < 0 ? '−' : '+'}${money(Math.abs(n))}`);
const reb = (v) => (v > 0 ? `<span class="t7np-reb t7-mono">${money(v)}</span>` : '<span class="t7sw-muted">—</span>');

/** state: list | supplier-sheet (dòng Minh Dũng mở) | empty | loading | error | denied → { page, overlay } */
export function webSupplierPurchasePage(state) {
  const wrap = (inner) => kho('loaded', 'history', true, inner);
  const period = `<span class="t7nxp-w"><button type="button" class="t7-btn t7-btn--secondary t7rr-period">${icon('calendar')}<span>${reportPeriodLabel(LAST_MONTH)}</span>${icon('chevronDown')}</button></span>`;
  const tool = `<div class="t7k-tool">${seg(REPORTS.map((l, i) => [l, null, i === 2]))}<div class="t7rr-right">${period}</div></div>`;
  const none = (t, d, a = '') => `<div class="t7sw-none"><b>${esc(t)}</b><span>${esc(d)}</span>${a}</div>`;
  if (state === 'loading') return { page: wrap(`<section class="t7hw-card">${tool}<div class="t7np-head">${skeleton(34, { radius: 6, w: '240px' })}</div><div class="t7gp-sk">${skeleton(14, { radius: 4 }).repeat(4)}</div></section>`) };
  if (state === 'error') return { page: wrap(`<section class="t7hw-card">${tool}${none('Không tải được báo cáo nhập hàng theo NCC.', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))}</section>`) };
  if (state === 'empty') return { page: wrap(`<section class="t7hw-card">${tool}${none('Chưa nhập hàng trong kỳ', 'Đổi khoảng ngày để xem dữ liệu khác.')}</section>`) };

  const sum = (f) => PURCHASES.reduce((s, x) => s + f(x), 0);
  const T = { landed: sum((x) => x.landed), purchase: sum((x) => x.purchase), freight: sum((x) => x.freight), trade: sum((x) => x.trade) };
  const max = Math.max(...PURCHASES.map((s) => s.landed));
  const openIdx = state === 'supplier-sheet' ? 0 : -1;
  const head = `<div class="t7np-head"><div><span>Tổng giá gốc</span><b class="t7-mono">${money(T.landed)}</b></div><p>Tiền mua <b class="t7-mono">${money(T.purchase)}</b><i></i>Chi phí thu mua <b class="t7-mono">+${money(T.freight)}</b><i></i>Chiết khấu thương mại <b class="t7-mono">−${money(T.trade)}</b></p></div>`;
  const products = (s) => `<tr class="t7np-sub"><td colspan="5"><table class="t7np-pt"><thead><tr><th>Sản phẩm</th><th class="is-num">SL mua</th><th class="is-num">SL tặng</th><th class="is-num">Tiền mua</th><th class="is-num">Giá gốc</th><th class="is-num">Đơn giá gốc</th></tr></thead><tbody>${s.products.map((p) => `<tr><td><span class="t7sw-name"><b>${esc(p.name)}</b><small>${esc(p.code)} · ${esc(p.uom)}</small></span></td><td class="is-num t7-mono">${formatQuantity(p.paid)}</td><td class="is-num t7-mono">${p.free ? formatQuantity(p.free) : '—'}</td><td class="is-num t7-mono">${money(p.purchase)}</td><td class="is-num t7-mono"><b>${money(p.landed)}</b></td><td class="is-num t7-mono">${esc(unitCostText(p.unit))}/${esc(p.uom)}</td></tr>`).join('')}</tbody></table></td></tr>`;
  const rows = PURCHASES.map((s, i) => {
    const open = i === openIdx;
    return `<tr class="t7np-row${open ? ' is-open' : ''}" aria-expanded="${open}"><td><span class="t7np-cell"><span class="t7np-caret">${icon(open ? 'chevronDown' : 'chevronRight')}</span><span class="t7sw-name"><b>${esc(s.name)}</b><small>${s.receipts} phiếu · ${s.products.length} sản phẩm</small></span></span></td><td class="t7np-share"><span class="t7np-track"><i style="width:${(s.landed / max * 100).toFixed(1)}%"></i></span><span class="t7-mono">${Math.round(s.landed / T.landed * 100)}%</span></td><td class="is-num t7-mono">${sgn(s.freight - s.trade)}</td><td class="is-num t7-mono"><b>${money(s.landed)}</b></td><td class="is-num">${reb(s.rebate)}</td></tr>${open ? products(s) : ''}`;
  }).join('');
  const table = `<table class="t7sw-table t7sw-table--click t7rr-table t7np-t"><thead><tr><th>Nhà cung cấp</th><th>Tỷ trọng giá gốc</th><th class="is-num">Chi phí − chiết khấu</th><th class="is-num">Giá gốc</th><th class="is-num">Chiết khấu đạt mốc</th></tr></thead><tbody>${rows}</tbody></table>`;
  const foot = `<footer class="t7rr-foot"><span>${reportPeriodRange(LAST_MONTH)} · Số liệu đến ${AS_OF}</span><span>Bấm một nhà cung cấp để xem sản phẩm đã nhập</span></footer>`;
  return { page: wrap(`<section class="t7hw-card">${tool}${head}${table}${foot}</section>`), overlay: '' };
}
```

### Hàm thuần + dữ liệu mẫu Lãi gộp — `profit.js:12-44`

```js
// ---------------------------------------------------------------- hàm thuần (reports_rules.dart)
/** marginText: null → "—"; 35.2 → "35,2%". */
export const marginText = (pct) => (pct == null ? '—' : `${pct.toFixed(1).replace('.', ',')}%`);
/** unitCostText: "103.000 đ" · "93,64 đ" (tối đa 2 chữ số lẻ). */
export function unitCostText(v) {
  const r = Math.round(v * 100) / 100; const whole = Math.trunc(r); const cents = Math.round(Math.abs(r - whole) * 100);
  return cents === 0 ? `${groupPlain(whole)} đ` : `${groupPlain(whole)},${String(cents).padStart(2, '0').replace(/0$/, '')} đ`;
}
/** rebateText: > 0 → "−x đ"; không → "—". */
export const rebateText = (v) => (v > 0 ? signedMoney(-v) : '—');

// ---------------------------------------------------------------- dữ liệu mẫu lãi gộp tháng 11/2026
/** [id, sl bán, giá bán, sl trả, giá vốn lúc bán / đvt, điều chỉnh (lần tính 11/2026), chiết khấu NCC phần giá vốn]. */
const GP_RAW = [['nob', 29, 260000, 1, 184000, 31000, 0], ['amx', 33, 135000, 0, 95500, 0, 120000], ['enro', 6, 95000, 0, 61000, 0, 0],
  ['oxy', 20, 72000, 0, 48000, 0, 0], ['fro', 6, 185000, 0, 128000, 9000, 0], ['rc', 5, 420000, 0, 342000, -10000, 0]];
export const GP_ROWS = GP_RAW.map(([id, q, price, ret, cost, adj, rebate]) => {
  const p = byId(id);
  const revenue = q * price; const deduction = ret * price; const net = revenue - deduction;
  const cogsAtSale = (q - ret) * cost; const cogsAfter = cogsAtSale + adj - rebate; const gp = net - cogsAfter;
  return { id, name: p.name, code: p.code, uom: p.uom, revenue, deduction, net, cogsAtSale, adj, rebate, cogsAfter, gp, margin: net ? Math.round(gp / net * 1000) / 10 : null };
});
const LOSS = 2 * 184000; // Kiểm kê thiếu 2 hộp Nobivac (KK-261115-01)
const gsum = (f) => GP_ROWS.reduce((s, r) => s + f(r), 0);
export const GP_TOTALS = { net: gsum((r) => r.net), cogs: gsum((r) => r.cogsAfter), gp: gsum((r) => r.gp), loss: LOSS, after: gsum((r) => r.gp) - LOSS };
/** Đơn hoàn tất tháng 11: [mã, ngày, [[id, sl]…], có giá tạm]. */
const ORDERS = [['DH-261103-0012', '03/11/2026', [['nob', 6]], true], ['DH-261105-0018', '05/11/2026', [['amx', 12]], false], ['DH-261108-0022', '08/11/2026', [['enro', 6], ['oxy', 8]], false],
  ['DH-261112-0031', '12/11/2026', [['nob', 10]], true], ['DH-261114-0026', '14/11/2026', [['amx', 9]], false], ['DH-261118-0035', '18/11/2026', [['oxy', 12], ['fro', 6]], false],
  ['DH-261121-0040', '21/11/2026', [['amx', 9]], false], ['DH-261125-0047', '25/11/2026', [['nob', 13]], true], ['DH-261127-0051', '27/11/2026', [['rc', 5]], false], ['DH-261130-0058', '30/11/2026', [['amx', 3]], false]];
export const ORDER_ROWS = ORDERS.map(([code, date, lines, prov]) => {
  const revenue = lines.reduce((s, [id, q]) => s + q * GP_RAW.find((x) => x[0] === id)[2], 0);
  const cogs = lines.reduce((s, [id, q]) => s + q * GP_RAW.find((x) => x[0] === id)[4], 0);
  return { code, date, revenue, cogs, gp: revenue - cogs, margin: Math.round((revenue - cogs) / revenue * 1000) / 10, prov };
});
```

### iPhone Lãi gộp — `profit.js:61-94`

```js
// ---------------------------------------------------------------- Lãi gộp
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phép tính" — CSS .t7gpm): dải trắng trên nút kỳ viên + "khoảng ngày · đến 01/12", phân đoạn Theo sản phẩm | Theo đơn.
 * Thẻ đầu số lớn xanh (Theo sản phẩm: Lãi sau hao hụt; Theo đơn: Lãi gộp) + phép tính Doanh thu (thuần) · − Giá vốn · = Lãi gộp [tỷ lệ] · − Hao hụt / huỷ (chỉ theo sản phẩm).
 * Nhóm iOS: sản phẩm (tên; DT / GV hai dòng mono | lãi xanh + tỷ lệ ›) hoặc đơn (mã mono + "Giá tạm"; ngày · DT · GV | lãi + tỷ lệ ›). Không có đơn → khối rỗng dưới dải trên.
 */
function mobileGrossProfit(state) {
  const isProduct = state !== 'order';
  const top = `<div class="t7gpm-top"><div class="t7gpm-prow"><button type="button" class="t7gpm-period">${icon('calendar')}<span>Tháng 11/2026</span>${icon('chevronDown')}</button><span class="t7gpm-asof">01/11 – 30/11/2026 · đến 01/12</span></div>
    <div class="t7gpm-seg" role="tablist"><button type="button" role="tab" aria-selected="${isProduct}"${isProduct ? ' class="is-on"' : ''}>Theo sản phẩm</button><button type="button" role="tab" aria-selected="${!isProduct}"${isProduct ? '' : ' class="is-on"'}>Theo đơn</button></div></div>`;
  const pageOf = (inner) => `<div class="t7-page t7gpm">${appBar('Báo cáo', { leading: back('Quay về Kho') })}${mobileSwitch(REPORT_TABS, 1)}${top}<div class="t7-scroll t7gpm-scroll">${inner}</div></div>`;
  if (state === 'empty') return pageOf(`<div class="t7gpm-empty">${invEmpty({ title: 'Chưa có đơn bán trong kỳ', desc: 'Đổi khoảng ngày để xem dữ liệu khác.', fill: false })}</div>`);
  const hero = (label, big, rows) => `<div class="t7gpm-hero"><small>${label}</small><b class="t7-mono">${big}</b><dl class="t7gpm-calc">${rows.map(([k, val, sum]) => `<div${sum ? ' class="is-sum"' : ''}><dt>${k}</dt><dd class="t7-mono">${val}</dd></div>`).join('')}</dl></div>`;
  const pct = (gp, net) => `<span class="t7gpm-pct">${marginText(Math.round(gp / net * 1000) / 10)}</span>`;
  const sec = (t, n) => `<h3 class="t7gpm-sec">${t} <span>${n}</span></h3>`;
  const row = (title, subs, gp, margin) => `<li role="button"><div class="t7gpm-t">${title}${subs.map((x) => `<span class="t7-mono">${x}</span>`).join('')}</div><div class="t7gpm-n"><b class="t7-mono">${signedMoney(gp)}</b><small class="t7-mono">${marginText(margin)}</small></div>${icon('chevronRight')}</li>`;
  if (isProduct) {
    const T = GP_TOTALS;
    return pageOf(`${hero('Lãi sau hao hụt', signedMoney(T.after), [['Doanh thu thuần', money(T.net)], ['− Giá vốn', money(T.cogs)], [`= Lãi gộp ${pct(T.gp, T.net)}`, signedMoney(T.gp), true], ['− Hao hụt / huỷ', money(T.loss)]])}
      ${sec('Theo sản phẩm', GP_ROWS.length)}<ul class="t7gpm-group">${GP_ROWS.map((r) => row(`<b>${esc(r.name)}</b>`, [`DT ${money(r.net)}`, `GV ${money(r.cogsAfter)}`], r.gp, r.margin)).join('')}</ul>`);
  }
  const t = { r: ORDER_ROWS.reduce((x, o) => x + o.revenue, 0), c: ORDER_ROWS.reduce((x, o) => x + o.cogs, 0) };
  const prov = badge('Giá tạm', { tone: 'warning' });
  return pageOf(`${hero('Lãi gộp', signedMoney(t.r - t.c), [['Doanh thu', money(t.r)], ['− Giá vốn', money(t.c)], [`= Lãi gộp ${pct(t.r - t.c, t.r)}`, signedMoney(t.r - t.c), true]])}
    ${sec('Theo đơn', ORDER_ROWS.length)}<ul class="t7gpm-group">${ORDER_ROWS.map((o) => row(`<b class="t7gpm-order"><span class="t7-mono">${o.code}</span>${o.prov ? prov : ''}</b>`, [`${o.date.slice(0, 5)} · DT ${money(o.revenue)}`, `GV ${money(o.cogs)}`], o.gp, o.margin)).join('')}</ul>
    <p class="t7gpm-foot">Điều chỉnh giá vốn không chia xuống từng đơn.</p>`);
}
/** state: product | order | empty | loading | error | denied (+ product-sheet / period-sheet ở main.js) */
export function grossProfitPage(state, v) {
  const wide = v.width >= 1024;
  const title = 'Lãi gộp';
  const isProduct = state !== 'order';
  if (!wide && ['product', 'order', 'empty'].includes(state)) return mobileGrossProfit(state);
  if (!wide) return mobileTabPage('Báo cáo', mobileSwitch(REPORT_TABS, 1), state === 'loading' ? scroll(invLoading(['row', 'row', 'row'])) : center(invEmpty({ title: 'Không tải được báo cáo lãi gộp.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
```

### Sheet SP iPhone (giữ) — `profit.js:122-128`

```js
/** Sheet chi tiết lãi gộp một sản phẩm: 9 dòng số + "Đóng". Thân sheet không đệm (gross_profit_product_sheet.dart) — vẽ đúng như vậy. */
export function grossProfitSheet(w, id = 'amx') {
  const r = GP_ROWS.find((x) => x.id === id);
  const rows = [['Doanh thu', money(r.revenue)], ['Giảm trừ (trả / huỷ)', money(r.deduction)], ['Doanh thu thuần', money(r.net)], ['Giá vốn lúc bán', money(r.cogsAtSale)], ['Điều chỉnh', signedMoney(r.adj)],
    ['Chiết khấu NCC', rebateText(r.rebate)], ['Giá vốn sau điều chỉnh', money(r.cogsAfter)], ['Lãi gộp', signedMoney(r.gp), true], ['Tỷ lệ', marginText(r.margin)]];
  return adaptiveSheet(w, `<div class="t7pf-sheet">${rows.map(([l, v, em]) => kvRow(l, v, { mono: true, strong: em })).join('')}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: r.name });
}
```

### Dữ liệu NCC + iPhone NCC — `profit.js:130-171`

```js
// ---------------------------------------------------------------- Nhập hàng theo NCC (tháng 11/2026)
/**
 * SupplierPurchaseRow + sản phẩm. Rà luồng 2026-12-06 (người dùng chốt): tính lại từ đúng 4 phiếu tháng 11 trong danh sách Phiếu nhận —
 * Dòng khớp biến động tồn (Frontline +24 ngày 20/11, Oxytetracycline +31 ngày 24/11, Whiskas +96 ngày 15/11); hàng không theo lô không tính lô.
 * PN-261128-02 Minh Dũng 7.460.000 · PN-261124-01 Phương Nam 1.488.000 · PN-261120-03 An Việt 4.662.000 · PN-261115-01 Mua lẻ 1.392.000 (tổng 15.002.000, 4 phiếu).
 */
export const PURCHASES = (() => {
  const mk = (name, receipts, lines, freight, trade, rebate) => {
    const purchase = lines.reduce((s, l) => s + l.paid * l.price, 0);
    const products = lines.map((l) => { const p = byId(l.id); const pv = l.paid * l.price; const landed = Math.round(pv + (freight - trade) * pv / purchase);
      return { name: p.name, code: p.code, uom: p.uom, paid: l.paid, free: l.free || 0, purchase: pv, landed, unit: landed / (l.paid + (l.free || 0)) }; });
    return { name, receipts, purchase, freight, trade, landed: purchase + freight - trade, rebate, products };
  };
  return [
    mk('Đại lý Thuốc thú y Minh Dũng', 1, [{ id: 'nob', paid: 30, price: 188000 }, { id: 'fro', paid: 14, price: 130000 }], 0, 0, 0),
    mk('Công ty TNHH Thú y An Việt', 1, [{ id: 'fro', paid: 24, price: 128000 }, { id: 'amx', paid: 17, price: 92000 }], 26000, 0, 0),
    mk('Công ty CP Dược thú y Phương Nam', 1, [{ id: 'oxy', paid: 31, price: 48000 }], 0, 0, 176700),
    mk('Mua lẻ / khác', 1, [{ id: 'wk', paid: 96, price: 14500 }], 0, 0, 0),
  ];
})();
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phép tính" — cùng khung Lãi gộp .t7gpm + .t7spm): dải trên nút kỳ viên + "khoảng ngày · đến 01/12";
 * thẻ số lớn "Tổng giá gốc · n phiếu" + phép tính Tiền mua · + Chi phí thu mua · − Chiết khấu thương mại · = Giá gốc;
 * nhóm iOS nhà cung cấp: tên, "n phiếu (· Chiết khấu đạt mốc x)" | giá gốc ›. Chưa nhập → khối rỗng dưới dải trên.
 */
function mobileSupplierPurchase(state) {
  const top = `<div class="t7gpm-top"><div class="t7gpm-prow"><button type="button" class="t7gpm-period">${icon('calendar')}<span>Tháng 11/2026</span>${icon('chevronDown')}</button><span class="t7gpm-asof">01/11 – 30/11/2026 · đến 01/12</span></div></div>`;
  const pageOf = (inner) => `<div class="t7-page t7gpm t7spm">${appBar('Báo cáo', { leading: back('Quay về Kho') })}${mobileSwitch(REPORT_TABS, 2)}${top}<div class="t7-scroll t7gpm-scroll">${inner}</div></div>`;
  if (state === 'empty') return pageOf(`<div class="t7gpm-empty">${invEmpty({ title: 'Chưa nhập hàng trong kỳ', desc: 'Đổi khoảng ngày để xem dữ liệu khác.', fill: false })}</div>`);
  const sum = (f) => PURCHASES.reduce((t, x) => t + f(x), 0);
  const T = { purchase: sum((x) => x.purchase), freight: sum((x) => x.freight), trade: sum((x) => x.trade), landed: sum((x) => x.landed), receipts: sum((x) => x.receipts) };
  const calc = [['Tiền mua', T.purchase], ['+ Chi phí thu mua', T.freight], ['− Chiết khấu thương mại', T.trade], ['= Giá gốc', T.landed, true]];
  const hero = `<div class="t7gpm-hero"><small>Tổng giá gốc · ${T.receipts} phiếu</small><b class="t7-mono">${money(T.landed)}</b><dl class="t7gpm-calc">${calc.map(([k, val, em]) => `<div${em ? ' class="is-sum"' : ''}><dt>${k}</dt><dd class="t7-mono">${money(val)}</dd></div>`).join('')}</dl></div>`;
  const rows = PURCHASES.map((x) => `<li role="button"><div class="t7gpm-t"><b>${esc(x.name)}</b><span>${x.receipts} phiếu${x.rebate > 0 ? ` · Chiết khấu đạt mốc <span class="t7-mono">${money(x.rebate)}</span>` : ''}</span></div><div class="t7gpm-n"><b class="t7-mono">${money(x.landed)}</b></div>${icon('chevronRight')}</li>`).join('');
  return pageOf(`${hero}<h3 class="t7gpm-sec">Nhà cung cấp <span>${PURCHASES.length}</span></h3><ul class="t7gpm-group">${rows}</ul>`);
}
/** state: list | empty | loading | error | denied (+ supplier-sheet / period-sheet ở main.js) */
export function supplierPurchasePage(state, v) {
  const wide = v.width >= 1024;
  const title = 'Nhập hàng theo NCC';
  if (!wide && (state === 'list' || state === 'empty')) return mobileSupplierPurchase(state);
  if (!wide) return mobileTabPage('Báo cáo', mobileSwitch(REPORT_TABS, 2), state === 'loading' ? scroll(invLoading(['row', 'row', 'row'])) : center(invEmpty({ title: 'Không tải được báo cáo nhập hàng theo NCC.', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
```

### Sheet NCC iPhone (giữ) — `profit.js:187-197`

```js
/** Sheet một NCC: (Chiết khấu đạt mốc) + sản phẩm nhập (web bảng, iPhone VListRow plain) + "Đóng". Thân sheet không đệm — Flutter đang vậy. */
export function supplierPurchaseSheet(w, idx = 0) {
  const s = PURCHASES[idx];
  const wide = w >= 1024;
  const list = wide
    ? table([{ label: 'Sản phẩm' }, { label: 'SL mua', numeric: true }, { label: 'SL tặng', numeric: true }, { label: 'Tiền mua', numeric: true }, { label: 'Giá gốc', numeric: true }, { label: 'Đơn giá gốc', numeric: true }],
      s.products.map((p) => [productCell(p.name, `${p.code} · ${p.uom}`), num(formatQuantity(p.paid)), num(formatQuantity(p.free)), num(money(p.purchase)), num(money(p.landed)), num(`${unitCostText(p.unit)}/${p.uom}`)]))
    : `<div class="t7-stack8">${s.products.map((p) => listRow({ title: p.name, subtitle: `Mua ${formatQuantity(p.paid)} · Tặng ${formatQuantity(p.free)} ${p.uom}`, below: `<small class="t7sp-c13">Đơn giá gốc ${esc(unitCostText(p.unit))}/${esc(p.uom)}</small>`, nav: false, trailing: `<b class="t7-mono t7rp-tq">${esc(money(p.landed))}</b>` })).join('')}</div>`;
  const reb = s.rebate > 0 ? `${kvRow('Chiết khấu đạt mốc', money(s.rebate), { mono: true })}${gap(8)}` : '';
  return adaptiveSheet(w, `<div class="t7pf-sheet">${reb}${list}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: s.name });
}
```

### Điều hướng ca — `main.js:229-241`

```js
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
```

### Tiền — `costing.js:21-23`, `data.js:23`

```js
export const signedMoney = (v) => (v === 0 ? '0 đ' : `${v > 0 ? '+' : '−'}${groupPlain(Math.abs(v))} đ`);
/** moneyWithSpace: "1.234 đ" / "−1.234 đ". */
export const moneyWithSpace = (v) => `${v < 0 ? '−' : ''}${groupPlain(Math.abs(v))} đ`;
export const money = (n) => `${Math.round(n).toLocaleString('de-DE')}đ`;
```

### CSS thẻ + bảng web chung — `t7.css:540`, `:608-632`

```css
.t7hw-card { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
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

### CSS hàng công cụ + chân — `t7.css:1058`, `:1069`, `:1121-1128`

```css
.t7k-tool { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 12px 16px; }
.t7k-tool .t7-btn .icon { font-size: 18px; }
.t7rr-right { display: flex; align-items: center; gap: 12px; margin-left: auto; }
.t7rr-search { width: 260px; height: 40px; }
.t7rr-period { height: 40px; gap: 6px; }
.t7rr-period .icon { font-size: 16px; }
.t7rr-sub { padding: 0 16px 10px; font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rr-table th:first-child, .t7rr-table td:first-child { padding-left: 16px; }
.t7rr-foot { display: flex; justify-content: space-between; gap: 16px; padding: 12px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rr-foot b { margin-left: 8px; font-size: 15px; color: var(--c45-v2-text-primary); }
```

### CSS Lãi gộp web + hộp 520 + NCC web — `t7.css:1543-1584`

```css
.t7gp2 { display: flex; flex-direction: column; gap: 12px; margin: 0 16px 16px; padding: 16px 18px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7gp2-h { display: flex; justify-content: space-between; align-items: flex-start; gap: 16px; } .t7gp2-h > div:first-child { display: flex; flex-direction: column; } .t7gp2-h span { font-size: 12px; color: var(--c45-v2-text-secondary); } .t7gp2-h b { font-size: 28px; line-height: 34px; font-weight: 700; color: var(--c45-v2-text-brand); } .t7gp2-h small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7gp2-bar { display: flex; gap: 2px; height: 16px; border-radius: 8px; overflow: hidden; }
.t7gp2-bar .is-cogs, .t7gp2-leg em.is-cogs { background: var(--c45-v2-text-muted); } .t7gp2-bar .is-loss, .t7gp2-leg em.is-loss { background: var(--c45-v2-text-danger); } .t7gp2-bar .is-gp, .t7gp2-leg em.is-gp { background: var(--c45-v2-action-primary-default); }
.t7gp2-leg { display: flex; gap: 20px; flex-wrap: wrap; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); } .t7gp2-leg span { display: inline-flex; align-items: center; gap: 6px; } .t7gp2-leg em { width: 10px; height: 10px; border-radius: 3px; } .t7gp2-leg b { color: var(--c45-v2-text-primary); } .t7gp2-gp { margin-left: auto; }
.t7gp-t { font-size: var(--sh-fs-sm); } .t7gp-t tr.is-sel td { background: var(--c45-v2-surface-brand); }
.t7gp-sk { display: flex; flex-direction: column; gap: 14px; padding: 0 16px 20px; }

/* Lãi gộp web — hộp chi tiết sản phẩm 520 "Phép tính có dấu" (Live 2026-12-03 PA1, profit-web.js) */
.t7gq { gap: 16px; padding-top: 16px; }
.t7gq-g h3 { margin: 0 0 4px; font-size: 12px; line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7gq-l { display: grid; grid-template-columns: 16px 1fr auto; align-items: baseline; gap: 8px; padding: 7px 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7gq-l i { font-style: normal; font-weight: 600; color: var(--c45-v2-text-muted); text-align: center; }
.t7gq-l b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t7gq-l.is-sum { margin-top: 2px; padding-top: 9px; border-top: 1px solid var(--c45-v2-border-default); } .t7gq-l.is-sum span, .t7gq-l.is-sum b { font-weight: 700; color: var(--c45-v2-text-primary); }
.t7gq-end { display: flex; justify-content: space-between; align-items: center; padding: 14px 16px; border-radius: 12px; background: var(--c45-v2-surface-brand); }
.t7gq-end > span { display: flex; flex-direction: column; gap: 2px; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7gq-end > span:last-child { align-items: flex-end; }
.t7gq-end small { font-size: 12px; font-weight: 400; color: var(--c45-v2-text-secondary); }
.t7gq-end b { font-size: 22px; line-height: 28px; color: var(--c45-v2-text-brand); }

/* Nhập hàng theo NCC web — tab Báo cáo, "Mở tại chỗ" (Live 2026-12-03 PA2, supplier-purchase-web.js) */
.t7np-reb { color: var(--c45-v2-text-success); font-weight: 600; }
.t7np-head { display: flex; align-items: flex-end; gap: 28px; padding: 4px 16px 16px; }
.t7np-head > div { display: flex; flex-direction: column; } .t7np-head > div span { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7np-head > div b { font-size: 28px; line-height: 34px; font-weight: 700; color: var(--c45-v2-text-brand); }
.t7np-head p { display: flex; align-items: center; gap: 10px; margin: 0 0 6px; font-size: 13px; color: var(--c45-v2-text-secondary); }
.t7np-head p b { font-weight: 600; color: var(--c45-v2-text-primary); } .t7np-head p i { width: 1px; height: 14px; background: var(--c45-v2-border-default); }
.t7np-t { font-size: var(--sh-fs-sm); }
.t7np-cell { display: flex; align-items: center; gap: 8px; }
.t7np-caret { display: inline-flex; font-size: 18px; color: var(--c45-v2-text-muted); }
.t7np-row.is-open td { background: var(--c45-v2-surface-brand); border-bottom-color: transparent; } .t7np-row.is-open .t7np-caret { color: var(--c45-v2-text-brand); }
.t7np-share { white-space: nowrap; }
.t7np-track { display: inline-block; vertical-align: middle; width: 180px; height: 8px; margin-right: 10px; border-radius: 4px; background: var(--c45-v2-surface-canvas); overflow: hidden; }
.t7np-track i { display: block; height: 100%; border-radius: 4px; background: var(--c45-v2-action-primary-default); }
.t7np-share > span.t7-mono { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7sw-table .t7np-sub > td { height: auto; padding: 0 16px 16px 44px; background: var(--c45-v2-surface-brand); }
.t7sw-table tbody tr.t7np-sub:hover > td { background: var(--c45-v2-surface-brand); }
.t7np-pt { width: 100%; border-collapse: separate; border-spacing: 0; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; overflow: hidden; }
.t7np-pt th { height: 34px; padding: 0 12px; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-align: left; border-bottom: 1px solid var(--c45-v2-border-default); } .t7np-pt th.is-num { text-align: right; }
.t7np-pt td { height: 48px; padding: 0 12px; border-bottom: 1px solid var(--c45-v2-border-default); } .t7np-pt tr:last-child td { border-bottom: none; }
.t7sw-table .t7np-pt tbody tr:hover td { background: none; }
```

### CSS iPhone Lãi gộp + NCC — `t7.css:2560-2593`

```css
.t7gpm .t7gpm-top { flex: 0 0 auto; display: flex; flex-direction: column; gap: 10px; padding: 8px 16px 12px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7gpm .t7gpm-prow { display: flex; align-items: center; gap: 10px; }
.t7gpm .t7gpm-period { flex: none; display: inline-flex; align-items: center; gap: 6px; height: 34px; padding: 0 10px; border: 1px solid var(--c45-v2-border-default); border-radius: 17px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7gpm .t7gpm-period svg { width: 16px; height: 16px; color: var(--c45-v2-text-secondary); }
.t7gpm .t7gpm-asof { min-width: 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7gpm .t7gpm-seg { display: grid; grid-template-columns: 1fr 1fr; padding: 2px; border-radius: 9px; background: var(--c45-v2-neutral-150); }
.t7gpm .t7gpm-seg button { height: 32px; border: 0; border-radius: 7px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7gpm .t7gpm-seg .is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-shadow-1); }
.t7gpm .t7gpm-scroll { padding: 16px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7gpm .t7gpm-hero { padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); }
.t7gpm .t7gpm-hero > small { display: block; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7gpm .t7gpm-hero > b { display: block; margin-top: 2px; font-size: 30px; line-height: 38px; font-weight: 700; color: var(--c45-v2-text-success); }
.t7gpm .t7gpm-calc { margin: 12px 0 0; padding-top: 10px; border-top: 1px dashed var(--c45-v2-border-default); }
.t7gpm .t7gpm-calc > div { display: flex; justify-content: space-between; align-items: center; gap: 8px; min-height: 30px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7gpm .t7gpm-calc dd { margin: 0; color: var(--c45-v2-text-primary); }
.t7gpm .t7gpm-calc .is-sum { font-weight: 700; color: var(--c45-v2-text-primary); }
.t7gpm .t7gpm-pct { margin-left: 4px; padding: 1px 6px; border-radius: 8px; background: var(--c45-v2-primary-100); font-size: 11px; color: var(--c45-v2-text-brand); }
.t7gpm .t7gpm-sec { margin: 20px 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7gpm .t7gpm-sec span { padding: 0 6px; border-radius: 8px; background: var(--c45-v2-neutral-150); }
.t7gpm .t7gpm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7gpm .t7gpm-group > li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 58px; padding: 10px 8px 10px 16px; cursor: pointer; }
.t7gpm .t7gpm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7gpm .t7gpm-group > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7gpm .t7gpm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 3px; }
.t7gpm .t7gpm-n { flex: none; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t7gpm .t7gpm-n b { font-size: 15px; font-weight: 700; color: var(--c45-v2-text-success); }
.t7gpm .t7gpm-n small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7gpm .t7gpm-t > b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7gpm .t7gpm-order { display: flex; align-items: center; gap: 6px; flex-wrap: wrap; }
.t7gpm .t7gpm-foot { margin: 10px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
.t7gpm .t7gpm-empty { padding: 32px 8px; }
.t7gpm .t7gpm-t > span { font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
/* Nhập hàng theo NCC iPhone (chốt Impeccable Live 2026-12-05, PA1 "Phép tính") — profit.js mobileSupplierPurchase, dùng khung .t7gpm */
.t7spm .t7gpm-hero > b, .t7spm .t7gpm-n b { color: var(--c45-v2-text-primary); }
```

### Token — `shell.css:7`, `tokens.css:15, 25, 87, 100, 154`

```css
  --sh-fs-xs: 12px; --sh-fs-sm: 13px; --sh-fs-md: 14px; --sh-fs-lg: 16px; --sh-fs-h3: 18px; --sh-fs-xl: 20px; --sh-fs-label-sm: 11px;
  --c45-v2-neutral-150: #F1F3F5;
  --c45-v2-primary-100: #E8F6EC;
  --c45-v2-surface-canvas: #F6F8F9;
  --c45-v2-text-muted: #6B7480;
  --c45-v2-shadow-1: 0 2px 8px rgba(14, 17, 22, 0.04);
```

### CSS còn lại — `t7.css:1040` (`.t7pf-order`), `:546` (`.t7hw-ic`), `:675-676`

```css
.t7pf-order { display: inline-flex; align-items: center; gap: 8px; }
.t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

Hộp (`.t7cp-d`, `.t7cp-h`, `.t7cs-t`, `.t7cp-b`, footer) — xem [T7-F11](T7-F11-bao-cao-nxt-the-kho.md) "CSS hộp — `t7.css:1399-1405`, `:1428-1431`, `:1466`, `:1484-1488`". Nút kỳ mở + thả xuống (`.t7nxp-w`, `.t7rr-period.is-open`, `.t7nxp1`) — xem F11 "CSS NXT web, thả xuống … — `t7.css:1510-1540`" (widget `ReportPeriodButton` dùng lại, không vẽ lại).
