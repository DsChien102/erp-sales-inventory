# T7-F8 Tab Giá trị kho (SCR-072 + thẻ Chương trình NCC) + Chốt kỳ / cập nhật giá vốn (SCR-074) + Kết quả công bố (SCR-077, web hộp 560) — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-15, theo mặc định D1–D4, kể cả các mục "sửa kèm") | Làm ✅ | Review ✅ (2026-12-15, lần 3; chờ db_check)
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)" ("Rà luồng 2026-12-06": Chốt kỳ ca "Đã công bố" chỉ đọc; nút chốt kỳ có lần tính chờ → "Tiếp tục chốt kỳ", đã công bố → ẩn; số tab Giá trị kho = số việc trên dải); [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F2](T7-F2-chi-tiet-ton.md) (`InventorySubroutePage`, hộp Lịch sử giá vốn mở lần tính), [T7-F4](T7-F4-nhan-hang-danh-sach-phieu.md) (kết quả web = toast + hộp), [T7-F5](T7-F5-lap-phieu-nhan.md) (`InventoryFlowPage`, `InventoryFlowFooter`), [T7-F7](T7-F7-kiem-ke-dem-mu-dem-lai-ket-qua.md) (`InventorySlip`, `showInventoryCanvasSheet`, `InventoryRouterRefresh`, `InventoryTextLink`, `StocktakeCompactSegmented`, `StocktakeMoreMenu`, route kết quả `InventorySubroutePage(topInset: 72, centerWithinBounds: true)`, cờ `StocktakeFinished`) — áp nguyên.
> **Phụ thuộc:** làm sau F1–F7 (2026-12-15 cả bảy đã làm + review). Dùng: `warehouseUsesWebLayout`, `WarehouseWebFrame`, `WarehouseTabPage`, `WarehouseWebCard`, `WarehouseSegmented` (`presentation/hub/`), `InventoryFlowPage` / `InventoryFlowFooter`, `InventorySubroutePage` / `InventorySubrouteScope`, `showInventoryTopToast`, `InventorySlip` / `InventorySlipCut`, `showInventoryCanvasSheet`, `InventoryRouterRefresh`, `InventoryTextLink`, `InventoryStale`, `InventoryEmpty`, `InventoryLoading` (`patterns/`), `ReceiptBottomBar` (`goods_receipt/widgets/receipt_mobile_blocks.dart`), `StocktakeCompactSegmented`, `StocktakeMoreMenu` (`stocktake/widgets/` — Q7 chuyển về `patterns/`), `costing_rules.dart` (`periodLabel`, `runTitle`, `runSubtitle`, `signedMoney`, `moneyWithSpace`, `runStatus`, `blockerView`, `methodCopy`; hàm "Giá tạm" hiện ở `presentation/costing/cost_run_blocks.dart:8` — Q11 chuyển về `costing_rules.dart` thành `formatUnitCostOrTemp(num? unitCost, String uom)`), `SupplierProgramRepository.list()`, `supplier_program_rules.dart` (`formatProgramQuantity`, `formatPercent`, `programStatusLabel/Tone`, `programKindShort`, `programSummary`).
> **Không thuộc F8:** trang Chương trình NCC P1 / P2 / P3 (F9 — F8 chỉ dựng thẻ trên tab web và thanh viên iPhone, D4), Ghi nhận chiết khấu P4 (F10 — nút "Ghi nhận" mở route cũ), báo cáo tồn / lãi gộp (F11 / F12 — nút ở kết quả mở route cũ có `from` / `to`). Sheet / hộp Lịch sử giá vốn (F2) chỉ đổi đích bấm dòng nếu cần (B1).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024) tab "Giá trị kho" của trang Kho (bọc `WarehouseWebFrame`): dải "Cần bạn xử lý n" lưới 2 cột thẻ việc (Chốt kỳ đang bị chặn = thẻ lớn liệt kê việc chặn + nút, chiếm 2 hàng · Công bố giá vốn kỳ … → "Xem và công bố" · … cần tính lại → "Mở lần tính" · Ghi nhận chiết khấu đạt mốc → "Ghi nhận"); thẻ "Giá vốn" (Chính sách + "Đổi" khi chưa khoá; nút "Cập nhật giữa kỳ" / "Chốt kỳ MM/yyyy" / "Tiếp tục chốt kỳ MM/yyyy"; bảng Lần tính · Chênh lệch giá trị kho · Tình trạng · › gồm cả lần đã công bố); thẻ "Chương trình nhà cung cấp" (bảng chương trình đạt mốc / đang chạy + tiến độ, "+ Tạo chương trình", "Xem tất cả n chương trình ›"). Chốt kỳ web là trang toàn màn "‹ Kho · Giá trị kho": đầu tiêu đề + dòng phụ | badge; Sẵn sàng = dải 4 số + thẻ bảng (nút viên Tóm tắt · Chi tiết tính; Có điều chỉnh · Tất cả; "Đối chiếu Bình quân cuối kỳ" mở hộp 720), chân dính "Bỏ lần tính" đỏ · câu · "Công bố giá vốn" → hộp 560; Đã công bố = cùng khung chỉ đọc; Lần tính mới = thẻ 560 giữa trang; Bị chặn = dải vàng + khung mờ. Công bố xong web **không có trang kết quả**: về tab (dòng Đã công bố lên đầu, số tab giảm) + toast + hộp 560 "Đã công bố giá vốn MM/yyyy". iPhone: "Giá trị kho" có thanh viên Giá vốn | Chương trình NCC, phân đoạn Cần làm | Đã công bố, thẻ việc lớn; Chốt kỳ Sẵn sàng / Đã công bố (thẻ "Thay đổi sẽ ghi khi công bố"), Lần tính mới / Bị chặn (dải 3 bước), sheet nền canvas (Công bố, Theo sản phẩm, Chi tiết tính, Chọn phương pháp); Kết quả = biên lai. Đúng prototype Theme 7 đã chốt; sửa các lỗi logic làm màn hiện sai (mục "Bằng chứng").

**Architecture:** Route `/warehouse/costing` đổi `builder` → `pageBuilder: WarehouseTabPage` (khuôn F6 `warehouse.stocktakes`); `CostOverviewPage` rẽ `warehouseUsesWebLayout` → `ValuationWide` (trong `WarehouseWebFrame(active: WarehouseTab.valuation)`) / `CostOverviewNarrow`. `CostOverviewCubit` tải thêm danh sách chương trình (`SupplierProgramRepository.list()`, lỗi riêng thẻ). `new`, `runs/:runId` giữ `builder`; `CostRunPage` rẽ `CostRunWide` (trong `InventoryFlowPage`, không thanh bước) / `CostRunNarrow`. `runs/:runId/result` **tách thành route anh em** của `runs/:runId` (cùng URL) với `pageBuilder: InventorySubroutePage(maxWidth: 560, …)` ⇒ ngăn xếp sau công bố = tab + hộp (web) / tab + biên lai (iPhone); toast chỉ khi `extra is CostPublished`. Tab + khung tải lại khi ngăn xếp route đổi (`InventoryRouterRefresh`). SQL sửa thẳng migration gốc: `get_cost_overview` trả `blockers` cho lần BLOCKED; `get_warehouse_hub_summary` trả `cost_runs_todo`.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`; Postgres (Supabase) migration.

**Nguồn hình:** `specs/themes/theme-07/03.design/prototype/html/app/{valuation-web.js (webValuationPage), cost-run-web.js (webCostRunPage, webCostPublishDialog, webCostCompareDialog), cost-result-web.js (webCostResult), costing.js:12-103 (hàm thuần + mẫu), :138-166 (mobileCostOverview), :168-199 (costOverviewPage — chỉ ca iPhone loading / error), :201-215 (costMethodSheet — iPhone .t7pm; web adaptiveSheet cũ), :260-274 (mobileCostRunReady), :278-290 (runSteps, mobileCostRunDraft), :294-302 (mobileCostRunBlocked), :304-332 (costRunPage — chỉ ca iPhone calculating / error / superseded / stale khung cũ), :335-346 (mobilePublishSheet), :348-350 (costCompareSheet — iPhone khung cũ), :353-362 (mobileProductsSheet), :366-376 (mobileDetailSheet), :409-442 (mobileCostResult; costResultPage chỉ ca iPhone loading / error), main.js:155-171, ds.js:196, 201 (mobileSwitch, VALUE_TABS)}`, `styles/t7.css`. **Không** dựng theo nhánh web cũ trong `costing.js` (`costOverviewPage` web `:185-198` chip + `K7Table`, `costRunPage` web `:311-331` `K7Split` 7 | 5 + "Tóm tắt", `costPublishSheet` / `costProductsSheet` / `costDetailSheet` web, `costResultPage` web `:428-441` `K4ResultPage`), không theo câu "Flutter: …" / "Web: K7Table…" trong `cases.js`. Ca iPhone vẽ bằng **khung cũ** (`page()` / `scaffold` + `invLoading` / `invEmpty` / `invStale`) là bản chốt cho iPhone ở các ca đó: cost-run `calculating`, `error`, `stale`, `superseded`, sheet `compare-sheet`; cost-result `loading`, `error`; web giữ `adaptiveSheet` cũ cho `method-sheet`.

## Bằng chứng (đọc 2026-12-15)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `costing_routes.dart:35-38` `onOpenRun` | Dòng PUBLISHED → `/warehouse/costing/runs/<id>/result` | Rà luồng 2026-12-06 (`cases.js:233` cuối, `:246`): dòng "Đã công bố" mở **Chốt kỳ ca Đã công bố** (chỉ đọc). `stock_detail_page.dart:172` (Lịch sử giá vốn) đã mở `runs/<id>` ⇒ hai lối vào khác màn. **Sửa kèm** (Q1) |
| B2 | `cost_overview_page.dart:176-208` `_footerActions` | Có `periodToClose` → luôn "Chốt kỳ MM/yyyy" tạo lần tính **mới** | `create_cost_run` (`20261118001:570-580`) chuyển lần BLOCKED / STALE sang SUPERSEDED; có lần READY thì lần mới bị chặn `RUN_PENDING_REVIEW` ⇒ bấm "Chốt kỳ" khi kỳ đang có lần tính chờ / bị chặn tạo lần chặn mới thay vì mở lần đang làm. Prototype: "Tiếp tục chốt kỳ MM/yyyy" mở lần đó; kỳ đã công bố → ẩn (`valuation-web.js:73-75`, `costing.js:180-183`). **Sửa kèm** (Q3b) |
| B3 | `get_cost_overview` (`20261118001:777-883`) | Mỗi lần tính chỉ trả `blocker_count` | Thẻ "Chốt kỳ … đang bị chặn" web liệt kê từng việc chặn + nút (`valuation-web.js:43-44`) — app không có dữ liệu (D1). **Sửa kèm** SQL: trả `'blockers', cr.blockers` khi status `BLOCKED` (Q2) |
| B4 | `get_warehouse_hub_summary` (`20261110001:1140-1145`) + `warehouse_hub_view.dart:10-11` | Số tab Giá trị kho = `(programsReached > 0 ? 1 : 0) + (costRunsPending > 0 ? 1 : 0)`; `cost_runs_pending` chỉ đếm READY chưa lỗi thời | Luật "số tab = số việc trên dải" (rà luồng 2026-12-06, F1 Q7): ca Cần xử lý dải có 3 việc (bị chặn · cần tính lại · đạt mốc) mà tab hiện **1**. **Sửa kèm** SQL `cost_runs_todo` = lần tính `status in ('READY_FOR_REVIEW', 'BLOCKED', 'STALE')` (gồm READY đã lỗi thời — hiện là STALE); `discard_cost_run` (`:1165-1180`) đặt `SUPERSEDED` nên không lọt; số tab = `programsReached + costRunsTodo` (Q2, D2) |
| B5 | `costing_routes.dart:105-119` | `result` lồng dưới `runs/:runId`, công bố xong `context.go(.../result)` (`cost_run_page.dart:243-247`) | Đổi sang `InventorySubroutePage` mà giữ lồng thì hộp 560 nằm trên **trang Chốt kỳ**, không trên tab (prototype `cost-result-web.js:2`, `main.js:171`) (Q1) |
| B6 | `cost_run_cubit.dart:27-30` `load` | Đang tải phát `CostRunPhase.calculating` | Mở một lần tính bất kỳ (kể cả đã công bố từ Lịch sử giá vốn) thấy badge "Đang tính" + "Có thể rời màn hình…" (ca `calculating` chỉ dành cho lúc bấm Tính giá vốn). **Sửa kèm**: thêm `CostRunPhase.loading` (Q4) |
| B7 | `cost_run_page.dart:440-494` | Trạng thái PUBLISHED rơi vào nhánh Sẵn sàng (không badge, không giờ công bố, chữ "Thay đổi sẽ ghi…") | Ca "Đã công bố (chỉ đọc)" (`cases.js:246`): badge "Đã công bố" + giờ, "Đã ghi …", không chân / không ⋯ (Q8, Q9) |
| B8 | `cost_overview_page.dart`, `cost_run_page.dart`, `cost_result_page.dart` | `VPageScaffold` + `K6TaskList` / chip lọc / `K7Table` / `K7Split` / `K4ResultPage` ở mọi khổ | Viết lại hai khổ theo prototype đã chốt (Q5–Q12) |
| B9 | `cost_run_cubit.dart:144-152` | Lỗi công bố hiện `inventoryErrorMessage(...)` | Prototype hai khổ: toast đỏ "Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng." (`cost-run-web.js:88`, `costing.js:326`) ⇒ câu này khi lỗi mạng, lỗi khác giữ thông điệp server (khuôn F7 B10) |
| B10 | `valuation-web.js:70` | Tiêu đề việc Công bố = `runTitle(...).replace('Chốt kỳ ', '')` | Lần READY loại **Cập nhật giữa kỳ** ra "Công bố giá vốn kỳ Cập nhật giá vốn 12/2026". Flutter dùng `periodLabel` (Q3a) — mẫu prototype chỉ có Chốt kỳ nên ảnh không đổi |
| B11 | `costing_golden_test.dart` | Golden G5 SCR-072/074/077, ảnh `img/G5-6/`, thư mục `costing/failures/` | F8 thay ba màn ⇒ xoá test + ảnh + `failures/` (Q14) |
| B12 | `cost_run_sheets.dart`, `cost_run_detail_sheet.dart`, `cost_method_sheet.dart` | Sheet `VBottomSheet` cũ ở mọi khổ | iPhone: sheet nền canvas (`.t7pbm`, `.t7psm`, `.t7dtm`, `.t7pm`); web: hộp 560 Công bố, hộp 720 Đối chiếu, Chi tiết tính **trong thẻ** (không sheet), không có Theo sản phẩm (Q8, Q9) |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **Nguồn việc chặn cho thẻ "Chốt kỳ … đang bị chặn"** (tab web) | SQL `get_cost_overview` trả `blockers` cho lần BLOCKED (một lần gọi, như thẻ hiện mọi việc chặn) | (b) Tab gọi thêm `get_cost_run(<id lần bị chặn>)` |
| D2 | **Nhiều chương trình đạt mốc** — prototype chỉ có một ("Ghi nhận chiết khấu đạt mốc · An Việt 2026") | **Mỗi chương trình đạt mốc một thẻ việc** (nút "Ghi nhận" mở đúng chương trình); số tab = `programsReached + costRunsTodo` | (b) Một thẻ gộp "n chương trình đạt mốc" → mở danh sách Chương trình lọc Đạt mốc; số tab cộng 1 |
| D3 | **"Hệ thống tính giá vốn cho N sản phẩm"** ở Lần tính mới (chưa có lần tính nên chưa có số) | Lấy `WarehouseHubRepository.lastSummary?.productCount` (đã có từ khung Kho); `null` → "Hệ thống tính giá vốn đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố." | (b) Luôn bỏ số |
| D4 | **Thanh viên iPhone "Giá vốn \| Chương trình NCC"** (`.t7msw`) | Dựng `WarehouseMobileSwitch` (`hub/`, F11 dùng lại cho Báo cáo); đặt ở Giá trị kho **và** đầu trang danh sách Chương trình NCC cũ (`program_list_page.dart`, khổ hẹp) để chuyển qua lại được ngay | (b) Chỉ đặt ở Giá trị kho; trang Chương trình đợi F9 |

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của F2–F7 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, rule CSS không `font-weight` = w400, `<b>` không rule = w700, chữ không ghi `line-height` thì cao dòng **1.55** của body prototype (F7 R1), số mono `VTypography.monoFontFamily` + `tabularFigures`, ranh giới feature, test sửa file nào chạy cả file, golden viền `foreground`, review tự mở từng cặp ảnh). Thêm:

- Token CSS ↔ Flutter như F6 / F7 (`--sh-fs-xs/sm/md` = 12/13/14; `--c45-v2-surface-subtle` = `VColors.neutral200`; `--c45-v2-neutral-150` = `VColors.neutral150`; `--c45-v2-neutral-200` = `VColors.neutral200`; `--c45-v2-surface-warning` = `warningBg`; `--c45-v2-surface-brand` = `surfaceBrand`; `--c45-v2-text-info` = `info`; `--c45-v2-icon-warning` / `--c45-v2-text-warning` = `warning`; `--c45-v2-text-success` = `success`; `--c45-v2-text-inverse` = `surface`; `--c45-v2-action-primary-default` = `primary`; `--c45-v2-shadow-1` = `0 2px 8px rgba(14,17,22,.04)`; `--c45-v2-elevation-e4` = `kInventoryDialogShadow` (`patterns/inventory_subroute_page.dart:11`)). Icon prototype → DS: `calendar`, `refresh`, `coins`, `alert` = `VIcons.warning`, `check`, `checkCircle` = `VIcons.success`, `info`, `chevronRight`, `chevronLeft`, `close`, `moreVert`, `list`, `swapVert`, `error`, `plus` = `VIcons.add`, `arrowLeft` giữ tên (thiếu tên nào → dừng, báo).
- **SQL sửa thẳng migration gốc** (như F1 / F4): `20261118001_inventory_costing.sql`, `20261110001_inventory_core.sql`; thêm test vào `supabase/tests/`; **người dùng tự chạy** `tools/db_check.sh` (agent không chạy lệnh DB). Chữ ký RPC giữ nguyên, chỉ thêm khoá trả về.
- Không sửa `core/router/app_router.dart`, `store_shell.dart`. Không đụng trang P1–P4, báo cáo (trừ D4 nếu duyệt).
- Sửa widget dùng chung (Q7) thì chạy lại **không** `--update-goldens`: `test/features/inventory/presentation/golden/t7f1_golden_test.dart` … `t7f7_golden_test.dart` (7 file, `ls` 2026-12-15) — ảnh cũ không đổi. Riêng số tab F1 (B4): mẫu `t7f1_samples.dart` thêm `costRunsTodo: 1` để số tab giữ **2** (ảnh F1 không đổi).

## Quyết định

| # | Quyết định | Nguồn |
|---|---|---|
| Q1 | **Route** (`costing_routes.dart`): (a) `/warehouse/costing` `name: 'warehouse.costing'`, `pageBuilder: WarehouseTabPage(child: CostOverviewPage(...))`. (b) Con `new` và `runs/:runId` giữ `builder`. (c) **`runs/:runId/result` là route anh em** (con trực tiếp của `/warehouse/costing`, khai báo **trước** `runs/:runId`), `name: 'warehouse.costing.result'`, `pageBuilder: InventorySubroutePage(maxWidth: 560, topInset: 72 /* shell.css:112 (16) + t7.css:1427 (56) */, centerWithinBounds: true, background: context.vColors.background /* iPhone: biên lai nền canvas; web: hộp tự tô `surface` (Q7e bare) */, child: CostResultPage(runId, published: state.extra is CostPublished, onClose, onToCosting, onGrossProfit, onStockReport))`; kiểm đỉnh hộp **bằng ảnh** `proto-cost-result__published-1280.png` (đo px), lệch → chỉnh `topInset` / `centerWithinBounds` (F7 từng sai). (d) `onOpenRun(row)` **mọi trạng thái** → `context.push('/warehouse/costing/runs/<id>')` (B1). (e) Công bố xong (`CostRunPhase.published`) → `context.go('/warehouse/costing/runs/<id>/result', extra: const CostPublished())` ⇒ ngăn xếp tab + hộp / tab + biên lai. (f) Bỏ lần tính xong → `context.go('/warehouse/costing')`. (g) "‹ Kho · Giá trị kho" / ← "Quay về Giá vốn" → pop nếu được, không thì `go('/warehouse/costing')`. (h) `CostPublished` (`logic/costing/cost_result_view.dart`): `class CostPublished { const CostPublished(); }` | `main.js:161-171`, `cost-result-web.js:2-4` |
| Q2 | **SQL** (D1, B4): (a) `get_cost_overview` mỗi dòng thêm `'blockers', case when rr.status = 'BLOCKED' then rr.blockers else '[]'::jsonb end` (thêm `cr.blockers` vào CTE `run_rows`). (b) `get_warehouse_hub_summary` nhánh chủ: `v_cost_runs_todo := count(*) from inventory.cost_runs where tenant_id = p_tenant_id and status in ('READY_FOR_REVIEW', 'BLOCKED', 'STALE')`; trả `'cost_runs_todo'` trong `problems` (giữ `cost_runs_pending`). Nhánh chưa kích hoạt không có khoá → app đọc 0. (c) Model: `CostRunRow.blockers` (`List<CostBlocker>`, parse như `CostRunView`), `WarehouseHubSummary.costRunsTodo` (int, mặc định 0); `warehouseTabCount('valuation')` = `programsReached + costRunsTodo` (D2). Phụ đề thẻ Home iPhone `_valuationTileSubtitle` giữ | `20261118001:777-883`, `20261110001:1126-1163` |
| Q3 | **Hàm thuần tab** `logic/costing/valuation_view.dart`: (a) `List<ValuationTask> valuationTasks(CostOverview o, List<ProgramRow> programs)` theo thứ tự: mỗi lần `blocked` → `ValuationTask.blocked(run, blockers: run.blockers.map(blockerView))` tiêu đề `'${runTitle} đang bị chặn'`, mô tả `'Xử lý ${n} việc dưới đây rồi chốt kỳ'` (loại Cập nhật giữa kỳ: `'… rồi tính lại'`); mỗi lần `readyForReview` → `publish`: `'Công bố giá vốn kỳ ${periodLabel(month)}'` (B10), `'${productCount} sản phẩm · chênh lệch ${signedMoney(valueAdjust ?? 0)}'`, nút `'Xem và công bố'`, icon `calendar` tông thương hiệu; mỗi lần `stale` → `'${runTitle} cần tính lại'`, `'${productCount} sản phẩm · dữ liệu đã đổi sau lần tính'`, `'Mở lần tính'`, icon `refresh` vàng; mỗi chương trình `status == ProgramStatus.reached` (D2) → `'Ghi nhận chiết khấu đạt mốc'`, `'${name} · ${formatProgramQuantity(progressQty)} / ${formatProgramQuantity(targetQty)} ${commonUom}, ${formatPercent(rebatePercent)}%'` (`commonUom` null → bỏ " ${commonUom}"), `'Ghi nhận'`, icon `coins` vàng → `/warehouse/supplier-programs/<id>/rebate`. (b) `CostCloseAction? closePeriodAction(CostOverview o)`: `periodToClose == null` → `null`; có lần `kind == periodClose && periodMonth == periodToClose` trạng thái ∈ {ready, blocked, stale} → `continueRun(runId)`, nhãn `'Tiếp tục chốt kỳ ${periodLabel}'`; trạng thái published → `null`; không có → `create`, nhãn `'Chốt kỳ ${periodLabel}'` (B2). `showMidPeriod = !o.hasPendingRun`; `showChangeMethod = !o.methodLocked`. (c) `List<ProgramRow> liveProgramRows(programs)` = đạt mốc trước rồi đang chạy (giữ thứ tự server); `programProgress(ProgramRow)` → `(fraction: min(1, progress / target), label: '${q(progress)} / ${q(target)} ${uom}')` (`commonUom == null` → bỏ " ${uom}"; `targetQty` null / 0 → `fraction` 0) cho `ProgramKind.volumeRebate`, loại khác `programSummary`. (d) Tách lần tính iPhone: `todo` = status ≠ published, `done` = published (thứ tự server) | `valuation-web.js:36-80`, `costing.js:176-183` |
| Q4 | **Cubit** (B6, B9): (a) `CostRunPhase.loading` mới — `load()` phát `loading`; trang: web khung `InventoryFlowPage` + khung xương như `calculating` **không** badge / không chân; iPhone khung xương khung cũ. (b) Lỗi công bố: `AppException.code == AppErrorCode.network` (`core/errors/app_exception.dart:16`) → `'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.'`; khác giữ server. Trang hiện bằng `VToast` đỏ đáy (web cách đáy 88 trên chân dính, iPhone 96 — dùng cách F5 / F7 hiện lỗi nộp). (c) `CostOverviewCubit({required CostingRepository costing, SupplierProgramRepository? programs})`: `load()` chạy song song `overview()` và `programs.list()`; state thêm `programs` (`List<ProgramRow>`), `programsStatus` (`loading` / `ready` / `error`) — lỗi chương trình **không** làm hỏng thẻ Giá vốn; `reloadPrograms()`. (d) `CostRunPage(productCount:)` lấy từ `getIt<WarehouseHubRepository>().lastSummary?.productCount` ở route (D3) | `costing.js:312`, `cost-run-web.js:68-71, 88` |
| Q5 | **Web tab Giá trị kho** `presentation/costing/valuation_wide.dart` (`ValuationWide`) trong `WarehouseWebFrame(active: WarehouseTab.valuation)`: `Column(stretch)` — (a) dải (chỉ khi có việc): "Cần bạn xử lý" 14 w700 `textPrimary` + số `warning` cách 4 (`t7.css:1360`), khe 8, lưới 2 cột khe 12: có thẻ bị chặn → `Row(stretch)[Expanded(thẻ chặn), 12, Expanded(Column(các việc còn lại, khe 12))]`; không → từng cặp `IntrinsicHeight(Row(stretch))`. Thẻ việc `.t7vp1-task`: đệm 14/16, viền `borderDefault`, bo 12, `InventoryIconBox` 36 + khe 12 + (tiêu đề 13/20 w600 · mô tả 12/18 `textSecondary`) + nút phụ `VButton.secondary(size: small)`. Thẻ chặn `.t7ca1-block`: đệm 14/16/6, đầu ô icon vàng `calendar` + tiêu đề / mô tả, đệm dưới 6; danh sách `.t7ca-bl` mỗi dòng đệm 10/0, icon `warning` 18 vàng + khe 10 + (13 w600 · 12 `textSecondary`) + nút phụ nhỏ nếu có hành động; kẻ đứt giữa dòng (`InventoryDashedBorderPainter`). (b) khe 16, thẻ "Giá vốn" `WarehouseWebCard`: đầu `.t7vl-head` đệm 14/16: "Giá vốn" 18/26 w700 + dưới 2 dòng ⓘ 16 + "Chính sách: " 13 `textSecondary` + **Bình quân liên hoàn** w600 `textPrimary` (+ " · " + `InventoryTextLink('Đổi')` khi `showChangeMethod`) | phải: `VButton.tertiary('Cập nhật giữa kỳ')` khi `showMidPeriod`, khe 8, `VButton.secondary(closePeriodAction.label)` khi có. Thân: bảng (cột Lần tính 40 % · Chênh lệch giá trị kho phải · Tình trạng · ›; ô đầu đệm trái 16; tên 13/20 w600 + phụ 12/16 `textSecondary`; số mono `signedMoney` / "—"; badge `runStatus`) — bấm dòng `onOpenRun`; không lần tính → `.t7sd-center` (icon `coins` thương hiệu, "Không có công việc giá vốn", "Chưa có phạm vi cần cập nhật hoặc chốt kỳ."). (c) khe 16, thẻ "Chương trình nhà cung cấp": đầu như (b) với phụ `'${live.length} đang chạy hoặc đạt mốc'` + `VButton.secondary` icon `add` "Tạo chương trình" → `/warehouse/supplier-programs/new`; bảng (Chương trình 40 % · Ưu đãi / tiến độ · Trạng thái · ›): tên w600 + "NCC · loại ngắn"; tiến độ = thanh 140×6 bo 999 nền `neutral200` phần đầy `info` + khe 4 + số mono 12 `textSecondary` (loại khác: `programSummary` 12/16); badge `programStatusLabel/Tone`; bấm dòng → `/warehouse/supplier-programs/<id>`; chân `.t7vl-more` đệm 10/16 "Xem tất cả ${programs.length} chương trình ›" 13 w600 `textBrand` → `/warehouse/supplier-programs`. Đang tải chương trình: 3 khung xương 56; lỗi: `.t7sd-center` đỏ + "Thử lại" (câu lỗi lấy của `ProgramListPage` — grep `Không tải được`). (d) Ca tab tải / lỗi: một thẻ có đầu "Giá vốn" (không chính sách, không nút) + 3 khung xương 56 / `.t7sd-center` đỏ "Không tải được dữ liệu giá vốn" · "Kiểm tra kết nối rồi thử lại." · "Thử lại"; **không** dải, **không** thẻ chương trình (`valuation-web.js:61-62`). (e) Chưa có lần tính (`first`): "Đổi" mở sheet cũ `showCostMethodSheet` (web `adaptiveSheet`) | `valuation-web.js`, `t7.css:1101-1118, 1359-1374, 546-547, 684-686` |
| Q6 | **iPhone Giá trị kho** `presentation/costing/cost_overview_narrow.dart`: `Scaffold(background)`; `VAppBar('Giá trị kho', subtitle: 'Giá vốn: ${methodCopy(method).$1}', leading ← tooltip 'Quay về Kho' → go('/warehouse'))`; `WarehouseMobileSwitch(['Giá vốn', 'Chương trình NCC'], selected: 0)` (Q7a; 1 → `go('/warehouse/supplier-programs')`); có lần tính → dải trắng `.t7gv-tools` đệm 10/16/12 + vạch dưới, `InventoryCompactSegmented` 2 ô "Cần làm n" | "Đã công bố n". Thân cuộn đệm 16: Cần làm = thẻ `.t7gv-task` (đệm 16, bo 16, viền; badge + › 20 `textSecondary` cách dưới 8; tiêu đề 20/26 w700; phụ 13/18; vạch trên cách 14 + đệm 12: "Chênh lệch sẽ ghi" 13 `textSecondary` | số mono 20 w700 — "—" khi null), thẻ cách 12; có lần READY → câu ⓘ `.t7gv-note` "Mở lần tính để xem từng sản phẩm trước khi công bố." 12/16. Cần làm rỗng → `.t7gv-done` (✓ 32 `success`, "Không còn việc cần làm" 16/22 w700, "Chọn mục khác để xem thêm." 13/18) + "Công bố gần nhất" (`.t7gv-sec`) + nhóm 1 dòng + "Xem tất cả ›" (→ phân đoạn Đã công bố). Đã công bố = nhóm `.t7gv-group` (dòng ≥ 60, đệm 10/8/10/16: tên 15/20 w600 · "Công bố dd/mm/yyyy" 13/18 | số mono 15 w700 | › 18 `textMuted`). Chưa có lần tính = `.t7gv-first` (ô 48 bo 14 `neutral150` icon `coins` 24, "Không có công việc giá vốn", "Chưa có phạm vi cần cập nhật hoặc chốt kỳ.") + (chưa khoá) "Chính sách" + nút `.t7gv-pol` ("Phương pháp giá vốn" 12/16 w600 · tên 15/20 w700 · câu viết hoa đầu 13/18 | "Đổi ›" 13 w600 `textBrand`) + câu ⓘ "Chỉ đổi được trước lần công bố giá vốn đầu tiên.". Đáy `ReceiptBottomBar` (đệm 12/16/vùng an toàn, vạch trên) với `InventoryFooter` (Cập nhật giữa kỳ phụ · nút chốt kỳ chính, Q3b). Tải / lỗi: `mobileTabPage` — app bar + thanh viên + `InventoryLoading(['row','row','row'])` / `InventoryEmpty` "Không tải được dữ liệu giá vốn"; không thanh đáy. Sheet chọn phương pháp iPhone `.t7pm` (Q9e) | `costing.js:138-175, 201-210`, `t7.css:2067-2129, 2739-2743` |
| Q7 | **Dùng chung** (chạy lại golden F1–F7 không cờ): (a) `hub/warehouse_mobile_switch.dart` `WarehouseMobileSwitch({required List<String> items, required int selected, required ValueChanged<int> onSelected})` ← `.t7msw`: nền `surface`, đệm 10/16/12 + vạch dưới (`:has(+ .t7-scroll)`), cuộn ngang, viên cao 32 đệm 0/14 bo 16 viền `borderDefault` 13 w600 `textSecondary`; đang chọn nền `textPrimary` chữ `surface` không viền; khe 8; `Semantics(button, selected)`, `Key('warehouse_switch_<i>')`. (b) **Chuyển** `stocktake/widgets/stocktake_compact_segmented.dart` → `patterns/inventory_compact_segmented.dart` `InventoryCompactSegmented<T>` (đổi tên, sửa import F7; thêm số đếm `textMuted` cách 2 nếu chưa có — `.t7gv-seg b`). (c) **Chuyển** `StocktakeMoreMenu` → `patterns/inventory_more_menu.dart` `InventoryMoreMenu({required String label, required VoidCallback onSelected, String tooltip})` (F7 truyền "Hủy phiên"; F8 "Bỏ lần tính", tooltip "Thao tác khác: Bỏ lần tính"). (d) `patterns/inventory_icon_box.dart` `InventoryIconBox({required VIcons icon, InventoryIconTone tone = brand})` ← `.t7hw-ic` 36 bo 8, icon 20; `brand` = `surfaceBrand` / `primary`, `warn` = `warningBg` / `warning`, `danger` = `dangerBg` / `danger` — chỉ F8 + sau dùng; chỗ cũ (`stock_list_wide`, `stock_detail_wide`, `warehouse_web_blocks`, `receipt_dialog_frame`) **giữ** để ảnh F1–F7 không đổi. (e) `patterns/inventory_dialog_frame.dart` `InventoryDialogFrame({required String title, Widget? leading, String? subtitle, required Widget body, required List<Widget> footer, bool footerStart = false, required VoidCallback onClose, double width})` ← `.t7cp-d`: `surface` bo 16 bóng `kInventoryDialogShadow`, cao tối đa màn − 64; đầu `.t7cp-h` đệm 18/24/0, `crossAxisAlignment.start` (`t7.css:1427` không phạm vi → áp cả hộp Công bố / Đối chiếu), tiêu đề 18 w700 (cao dòng 1.55), × `VIconButton` 'Đóng'; có `leading` (hộp kết quả `.t7cs-t`: ô icon + khe 12 + cột tiêu đề / phụ 13 `textSecondary` khe 2); thân `.t7cp-b` đệm 10/24/20 cuộn, khe 10; chân `.t7cp-d > footer` đệm 14/24 vạch trên, khe 8, canh phải (`footerStart` = trái — chỉ `.t7cs-d`). Mở bằng `showDialog(useRootNavigator: true)` (hộp Công bố / Đối chiếu). Thêm `bool bare = false`: `bare: true` **không** vẽ bo / bóng (chỉ tô `surface`) — dùng cho hộp kết quả vì `InventorySubroutePage` (`inventory_subroute_page.dart:200-214`) đã vẽ bo 16 + `kInventoryDialogShadow` + clip; tránh hai lớp bóng. (f) `showInventoryCanvasSheet` thêm `Widget? subtitleTrailing` (badge ở Chi tiết tính) và `Widget? footer` (đệm 16/16/0 + vùng an toàn — nút Lưu / Công bố giá vốn) nếu chưa có; ca F7 không truyền → ảnh không đổi. (g) `patterns/inventory_inset_group.dart` `InventoryInsetGroup({required List<Widget> rows, double dividerIndent = 16})` ← nhóm iOS (`.t7gv-group`, `.t7crm-group`, `.t7cdm-group`, `.t7cbm-group` (indent 48), `.t7pbm-group`, `.t7psm-group`, `.t7dtm-group`, `.t7pm-group`): viền `borderDefault` bo 12 nền `surface`, vạch giữa dòng từ trái `dividerIndent`. Trước khi tạo, `grep -n "class _MatchedGroupList" stocktake/widgets/stocktake_matched_sheet.dart` — cùng khuôn thì chuyển nó dùng `InventoryInsetGroup` (ảnh F7 không đổi) | `t7.css:546-547, 572, 1399-1406, 1427-1431, 2739-2743` |
| Q8 | **Web Chốt kỳ** `presentation/costing/cost_run_wide.dart` trong `InventoryFlowPage(crumb: 'Kho · Giá trị kho', title: runTitle, subtitle: dòng phụ, headTrailing: badge, width: null /* .t7rn-wrap--wide t7.css:1212 = kín cột, đệm 24/32 — như stocktake_count_wide */, footer)`; dòng phụ `.t7cr-sub` 13 `textSecondary` cách trên 2 = `'${runSubtitle(run)} · ${methodCopy(method).$1}'` (+ `' · Công bố ${formatDateTimeDdMmYyyyHm(publishedAt)}'` khi đã công bố). (a) Sẵn sàng / Đã công bố (`.t7cr1` khe 16): dải 4 ô `.t7cr1-strip` (viền bo 12, 4 cột bằng nhau vạch trái giữa ô, đệm 14/20; nhãn 12 w600 `textSecondary`; số mono 20/30 w600): Giá trị tồn cuối · Giá vốn xuất (`moneyWithSpace`) · ô nền `background`: "Ghi khi công bố · giá vốn xuất" `signedMoney(cogsAdjust)` · "Ghi khi công bố · giá trị tồn" `signedMoney(valueAdjust)` (đã công bố: "Đã ghi · …"). Thẻ bảng: hàng công cụ `.t7k-tool` = `WarehouseSegmented` ["Tóm tắt", "Chi tiết tính"] (không số) + (Tóm tắt) `WarehouseSegmented` ["Có điều chỉnh" n, "Tất cả" N] | `VButton.tertiary('Đối chiếu Bình quân cuối kỳ')` → hộp 720 (Q8e). Tóm tắt: bảng `.t7cr-t` (đệm đầu / cuối 20; Sản phẩm (tên w600 + mã 12) · Giá vốn cũ (mono; `null` → "Giá tạm" `warning`) · Giá vốn mới (`moneyWithSpace/đvt`) · Tồn cuối (mono "n đvt") · Chênh lệch (mono w600 `signedMoney` hoặc badge nhỏ "Không đổi")), dòng `lineAdjust ≠ 0` nền `background`; lọc Có điều chỉnh = `lineAdjust ≠ 0`; chân `.t7sw-foot` `'${N - n} sản phẩm còn lại giữ giá vốn, không tạo điều chỉnh'` (chỉ khi lọc Có điều chỉnh). Chi tiết tính: bảng 10 cột cuộn ngang `.t7cd-t` (nhóm tiêu đề ĐẦU VÀO 3 · ĐẦU RA 3 · ĐƠN GIÁ 2, 11 hoa, gạch dưới 2 `borderDefault`; tiêu đề nền `background` 12 w600; ô số = số lượng mono + tiền 11 `textSecondary` dưới, canh phải; dòng Tổng đậm vạch trên 2 `textPrimary`; số lượng lẻ `toStringAsFixed(2)`) + chân `.t7cd-bal`: badge "Kiểm cân bằng: Khớp" (`balanceOk`; lệch → `'Kiểm cân bằng: Lệch ${signedMoney(sum balanceDiff)}'` vàng) + công thức 12. Chân (chỉ Sẵn sàng): `InventoryFlowFooter(leading: InventoryTextLink('Bỏ lần tính', danger: true), reason: 'Chỉ ghi phần chênh lệch; chứng từ lịch sử không bị sửa.', actions: [VButton('Công bố giá vốn')])` → hộp 560 (Q8d). Đã công bố: **không** chân. (b) Lần tính mới: thẻ 560 giữa (cách trên 24, đệm 28/32, khe 12): `InventoryIconBox(calendar)`, "Tính giá vốn kỳ MM/yyyy" 20 w700, câu 13 `textSecondary` (D3), ô 3 cột viền bo 10 (`auto 1fr auto`, đệm 10/14; nhãn 12 · giá trị 13 w600 một dòng): Kỳ (mono) · Phạm vi "Toàn bộ sản phẩm" · Thời điểm chốt (mono, **chỉ Chốt kỳ** = ngày cuối kỳ 23:59; Cập nhật giữa kỳ bỏ ô này → 2 cột), dòng ⓘ 12 "**Bình quân liên hoàn** — giá vốn tính lại sau mỗi lần nhập. Theo chính sách của cửa hàng." (theo `methodCopy`), `VButton('Tính giá vốn', fullWidth)`; **không** chân, không phụ đề, không badge. (c) Đang tính / đang tải: khung xương 84 bo 12 + thẻ (khung xương 36×280 + 4 × 56); đang tính có badge "Đang tính" (info) + chân `reason: 'Có thể rời màn hình. Kết quả được lưu trong cùng lần tính.'` + nút "Công bố giá vốn" mờ; đang tải (Q4a) không badge / chân. Bị chặn: dải `.t7cb3-w` (viền bo 12, nền `warningBg`, đệm 14/18, ô icon vàng `alert`; "Chưa công bố được — xử lý n việc rồi tính lại" 13 w600; một hàng khe 24: tiêu đề việc + " · " + `InventoryTextLink(action)` hoặc " · Liên hệ hỗ trợ") + dải 4 ô "—" và thẻ "Chưa có kết quả" (icon `coins`, "Kết quả theo sản phẩm hiện ở đây sau khi tính lại thành công.") **mờ 0.6**; badge "Cần xử lý" vàng; chân "Bỏ lần tính" · "Còn n việc chặn" · "Tính lại". Đã gỡ chặn: dải nền `surfaceBrand` icon `check` thương hiệu "Đã xử lý hết việc chặn" / "Tính lại để có kết quả mới.", badge "Chờ tính lại" info, chân không câu. Hành động việc chặn = `_handleBlockerAction` hiện có. Cần tính lại: badge "Cần tính lại" vàng + thẻ `.t7sd-center` (icon `refresh` vàng, "Dữ liệu đầu vào đã thay đổi", "Kết quả cũ được giữ để truy vết nhưng không còn đủ điều kiện công bố.", `VButton('Tạo lần tính kế tiếp')` → `calculate`); không chân. Đã được thay: badge "Đã được thay" xám + `.t7sd-center` icon `info` "Lần tính đã được thay" / "Lần tính này đã bị bỏ hoặc thay bằng lần tính kế tiếp." / `VButton.secondary('Về Giá trị kho')`. Lỗi tải: không badge, `.t7sd-center` đỏ "Không tải được lần tính giá vốn" · "Kiểm tra kết nối rồi thử lại." · "Thử lại". (d) Hộp Công bố 560 (`InventoryDialogFrame`): "Công bố giá vốn kỳ MM/yyyy?"; câu "Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử."; ô 2 cột `.t7cp-n` (Giá vốn xuất · Giá trị tồn, `signedMoney` mono 20/30 w600); chú `.t7cp-cap` HOA 12 w700 `'${n} sản phẩm đổi giá vốn · ${N - n} giữ nguyên'` (n = `lineAdjust ≠ 0`); danh sách `.t7cp-l` (tên w600 + "cũ → mới" 12 mono | số mono w600, kẻ đứt dưới); chân "Quay lại" phụ · "Công bố giá vốn" → `cubit.publish()` (nút bận khi `publishing`). (e) Hộp Đối chiếu 720: câu ⓘ "Chỉ để đối chiếu; không dùng để công bố. Giá vốn công bố theo chính sách của cửa hàng."; bảng tổng `.t7cc-t` (cột trống · "Bình quân liên hoàn" + badge nhỏ "Đang dùng" · "Bình quân cuối kỳ" · "Chênh lệch"; dòng Giá trị tồn cuối / Giá vốn xuất: số đang dùng **w600**, cuối kỳ = `alt.closingValue / cogsValue`, chênh `signedMoney(alt − hiện)`); "ĐƠN GIÁ THEO SẢN PHẨM" + bảng 8 dòng (Liên hoàn `movingAvgEnd/đvt` · Cuối kỳ `periodicAvg/đvt` hoặc "—" · Chênh lệch `signedMoney(periodic − moving)` hoặc "—"); tên cột theo `methodCopy(method)` / `methodCopy(alt.method)`; chân "Đóng". (f) Lỗi công bố: toast đỏ (Q4b) | `cost-run-web.js`, `t7.css:1175-1213, 1377-1431` |
| Q9 | **iPhone Chốt kỳ** `presentation/costing/cost_run_narrow.dart`: (a) Sẵn sàng / Đã công bố `.t7crm`: `VAppBar(runTitle, subtitle: runSubtitle, leading ← 'Quay về Giá vốn', actions: Sẵn sàng → InventoryMoreMenu('Bỏ lần tính'))`; thân đệm 16/16/24: thẻ `.t7crm-hero` (đệm 16 bo 16 viền): hàng badge ("Sẵn sàng công bố" / "Đã công bố", xanh) | 12 `textSecondary` (phương pháp / `'Công bố ${formatDateTimeDdMmYyyyHm(publishedAt)}'`); "Thay đổi sẽ ghi khi công bố" / "Đã ghi khi công bố" 13/18 w700 `textSecondary` (cách 14/8); 2 ô nền `neutral150` bo 10 đệm 10/12 khe 8: "Điều chỉnh giá vốn xuất" / "Điều chỉnh giá trị tồn" 12/16 + số mono 20/26 w700 (âm → `warning`); câu 12/16 cách 10 ("Chỉ phần chênh lệch dưới đây được ghi; chứng từ lịch sử không bị sửa." / `'${method} · chỉ phần chênh lệch được ghi; chứng từ lịch sử không bị sửa.'`). Ô đôi `.t7crm-two` (cách 12, viền bo 12, vạch giữa; 12/16 + mono 16/22 w700): Giá trị tồn cuối · Giá vốn xuất. `.t7crm-sec` "Theo sản phẩm" | `'${n} có điều chỉnh · ${N - n} không'` 12 w500; nhóm: dòng `lineAdjust ≠ 0` (tên 15/20 w600 + "cũ → mới" mono 12/18 | số mono 15 w700, âm `warning`), dòng cuối "Xem N sản phẩm" 13 w600 `textBrand` + › 18 → sheet Theo sản phẩm. Nhóm liên kết (cách 12; dòng 48: icon `list` / `swapVert` 18 `textSecondary` + chữ 14 w500 + ›): "Xem chi tiết tính" → sheet Chi tiết tính · `'Xem đối chiếu theo ${methodCopy(alt.method).$1}'` → sheet đối chiếu cũ. Đáy (Sẵn sàng) `ReceiptBottomBar(VButton('Công bố giá vốn', fullWidth))` → sheet Công bố; Đã công bố: không ⋯, không đáy. (b) Lần tính mới `.t7cdm`: app bar không phụ đề; dải 3 bước trắng (đệm 12/16, vạch dưới; vòng 22 viền 1.5 `borderStrong` số 11; nhãn 12 w600 `textMuted`; bước 1 sáng: vòng `primary` chữ `surface`, nhãn `textPrimary`; nối = đường 1.5 `borderDefault` co giãn); thân đệm 16/16/24: "Tính giá vốn kỳ MM/yyyy" 20/26 w700 (lề 4), câu 13/19 (lề 6/4/16), nhóm Kỳ · Phạm vi · Thời điểm chốt (dòng ≥ 48, nhãn 14 `textSecondary` | giá trị 15 w600, mono cho Kỳ / Thời điểm; giữa kỳ bỏ dòng thời điểm như Q8b), dòng ⓘ `.t7cdm-m` 12/17 (**tên** — câu + " Theo chính sách của cửa hàng; không đổi theo lần tính."); đáy "Tính giá vốn". (c) Bị chặn / Đã gỡ chặn `.t7cbm`: app bar phụ đề + ⋯ Bỏ lần tính; dải 3 bước — bước 1 `!` vàng (vòng `warning`, nhãn `warning`) khi còn chặn; "Chưa công bố được" + `'Xử lý ${n} việc dưới đây rồi tính lại.'` / "Đã xử lý hết việc chặn" + "Tính lại để có kết quả mới."; nhóm việc chặn (indent 48; dòng ≥ 60 đệm 12/12/12/14: icon `warning` 22 vàng · tiêu đề 14/20 w600 + chi tiết 13/18 · nút viên `.t7cbm-act` cao 34 bo 17 viền `borderStrong` 13 w600); dòng ⓘ phương pháp; đáy: `'Còn ${n} việc chặn'` 12/16 giữa (khi còn) + "Tính lại". (d) Ca khung cũ (giữ widget hiện có, chỉ bỏ nhánh web): đang tính / đang tải, lỗi tải, cần tính lại (`InventoryStale` + khối Phương pháp), đã được thay, sheet Đối chiếu (`showCostCompareSheet`). (e) Sheet nền canvas (`showInventoryCanvasSheet`): **Công bố giá vốn?** (phụ = câu; "SẼ GHI KHI CÔNG BỐ" nhóm 2 dòng (14 `textSecondary` | 15 w700 mono, âm `warning`) + "LẦN TÍNH" nhóm Kỳ ghi nhận (mono) · Phạm vi · Phương pháp; tiêu đề nhóm 12/16 w700 `textSecondary`; footer `VButton('Công bố giá vốn', fullWidth)`); **Theo sản phẩm** (phụ `'${N} sản phẩm'`; `InventoryCompactSegmented` "Có điều chỉnh n" | "Tất cả N" lề 0/16/12; dòng ≥ 56: tên 15/20 w600 + "cũ → mới" / `'Giữ ${cũ}'` mono 12/18 | số mono 15 w700 (âm `warning`) hoặc "Không đổi" 13 `textMuted`); **Chi tiết tính** (phụ `'${N} sản phẩm · '` + badge nhỏ cân bằng; câu ⓘ 14 công thức 12/16; mỗi SP: tiêu đề 15/20 w700 tên | điều chỉnh mono (âm `warning`) + nhóm 8 dòng ≥ 40 đệm 8/16 (13 `textSecondary` | 13 w600 mono): Tồn đầu · Nhập · Chiết khấu NCC · Xuất bán · Hao hụt · Tồn cuối (`'${q} ${uom} · ${moneyWithSpace}'`) · Bình quân liên hoàn · Bình quân cuối kỳ; nhóm cách 16); **Chọn phương pháp giá vốn** (phụ "Chỉ đổi được trước lần công bố giá vốn đầu tiên."; nhóm 2 dòng ≥ 64 (tên 15/20 w600 + câu viết hoa đầu 13/18 | ✓ 22 `primary`); footer `VButton('Lưu')` mờ khi chưa đổi) | `costing.js:201-210, 260-302, 335-376`, `t7.css:2115-2251` |
| Q10 | **Kết quả** `presentation/costing/cost_result_page.dart` (viết lại) rẽ `InventorySubrouteScope.isDialog`: (a) web hộp 560 (`InventoryDialogFrame(footerStart: true, bare: true)`) — đã công bố: ô ✓ thương hiệu, "Đã công bố giá vốn MM/yyyy" + "Phần chênh lệch đã được ghi; giá vốn chính thức mới đã có hiệu lực."; thân `.t7cp-n` "Điều chỉnh giá vốn xuất" · "Điều chỉnh giá trị tồn"; `.t7cs-dl` (2 cột, dòng đệm 9/0 kẻ đứt; nhãn `textSecondary` | giá trị w600 phải, mono khi số): Kỳ ghi nhận · Phương pháp · Sản phẩm có giá vốn mới (`changedCount`) · Công bố lúc (`formatDateTimeDdMmYyyyHm`); chân `VButton.tertiary('Xem báo cáo lãi gộp')` · `VButton.tertiary('Xem báo cáo tồn')` · khoảng giãn · `VButton('Đóng')`. Chưa công bố (status ≠ published): ô `alert` vàng, "Chưa công bố giá vốn" + "Không có điều chỉnh hoặc phiên bản giá vốn mới.", chỉ Kỳ ghi nhận, chân giãn + "Đóng". Đang tải: ô `coins`, "Kết quả công bố giá vốn", thân khung xương 76 bo 10 + 18 (70 %) + 18 (55 %), chân "Đóng". Lỗi: ô `error` đỏ, "Không tải được kết quả công bố giá vốn" + "Kiểm tra kết nối rồi thử lại.", không thân, chân giãn + "Đóng" phụ + "Thử lại". Toast (chỉ `published && status == published`): `showInventoryTopToast('Đã công bố giá vốn MM/yyyy · giá vốn mới đã có hiệu lực')`. (b) iPhone biên lai `.t7kq` + `.t7kgm`: app bar "Kết quả công bố giá vốn" × "Đóng"; `InventorySlip(icon ✓ / ! vàng, title, desc: 'Phần chênh lệch đã được ghi và giá vốn chính thức mới đã có hiệu lực.', amount: ô đôi `.t7kgm-two` (nền `neutral150` bo 10, 12/16 + mono 20/26 w700, âm `warning`), middle: cắt + "n sản phẩm có điều chỉnh" (dòng tên + "cũ → mới" mono 12 | số mono 15 w700), meta: Kỳ ghi nhận · Phương pháp · Sản phẩm có giá vốn mới · Công bố lúc)` (`InventorySlip` thiếu chỗ cho ô đôi → thêm tham số `Widget? amountWidget`, ảnh F7 không đổi); dưới phiếu nút chữ "Xem báo cáo lãi gộp ›" 13 w600 `textBrand` cao 44; đáy "Về giá vốn" phụ | "Xem báo cáo tồn" chính. Chưa công bố: ! vàng, chỉ Kỳ ghi nhận, đáy một nút "Về giá vốn". Tải / lỗi: khung cũ (`InventoryLoading(['heading','card','row'])` / `InventoryEmpty` + "Thử lại"). (c) Đích: "Xem báo cáo tồn" → `/warehouse/reports/stock?from=<đầu kỳ>&to=<cuối kỳ>`; "Xem báo cáo lãi gộp" → `/warehouse/reports/gross-profit?from=…&to=…` (`ReportPeriod(...).toQuery()`); "Về giá vốn" / "Đóng" / × → pop nếu được, không thì `go('/warehouse/costing')` | `cost-result-web.js`, `costing.js:409-423`, `t7.css:1427-1431, 2253-2261` |
| Q11 | **Hàm thuần lần tính / kết quả** `logic/costing/cost_run_view.dart`, `cost_result_view.dart` (+ chuyển `formatUnitCostOrTemp` từ `cost_run_blocks.dart` về `costing_rules.dart`): `CostRunBadge runBadge(CostRunState)` (Sẵn sàng công bố / Đã công bố xanh; Cần xử lý vàng; Chờ tính lại info; Cần tính lại vàng; Đã được thay neutral; Đang tính info; tải / lỗi / mới → null); `String runHeadSubtitle(CostRunView)`; `List<CostRunLineView> adjustedLines(lines)` (`lineAdjust ≠ 0`); `String productsCaption(lines)` (`'n sản phẩm đổi giá vốn · m giữ nguyên'`); `String oldToNew(line)` (`'${formatUnitCostOrTemp(old, uom)} → ${moneyWithSpace(new)}/${uom}'`); `String keepOld(line)` (`'Giữ …'`); `String fmtCalcQty(num)` (nguyên giữ nguyên, lẻ `toStringAsFixed(2)`); `({int closing, int cogs}) altTotals(run)`; `int balanceDiffSum(lines)`; `String draftSentence(int? productCount)` (D3); `String? draftCutOff(kind, period)` (Chốt kỳ → `'${dd/MM/yyyy} · 23:59'` ngày cuối tháng; giữa kỳ → null); `String publishedToast(run)`; `List<(String, String, bool mono)> resultMeta(run)` | `costing.js:12-52`, `cost-run-web.js:12-54` |
| Q12 | **Lệch có chủ đích**: số tab Giá trị kho theo dữ liệu thật (B4); tiêu đề việc Công bố dùng `periodLabel` (B10); ca đang tải lần tính không badge (B6); Lần tính mới giữa kỳ bỏ ô / dòng Thời điểm chốt (Q8b); thẻ chặn lần Cập nhật giữa kỳ dùng "… rồi tính lại" (câu của trang Bị chặn iPhone) thay "… rồi chốt kỳ" (Q3a); thanh trạng thái iOS; đáy iPhone theo vùng an toàn (`ReceiptBottomBar`) thay 30 cố định; số dương có "+" (`signedMoney`) như prototype | — |
| Q13 | **Mẫu test** `test/features/inventory/support/t7f8_samples.dart` — chép `costing.js:59-103` + `valuation-web.js:15-35` + `supplier.js` PROGRAMS: 8 dòng `CostRunLineView` (tên / mã / đvt / hằng sản phẩm của `t7f6_samples.dart`), tổng **tính như prototype**: Giá trị tồn cuối 40.549.100 đ, Giá vốn xuất 12.689.500 đ, `cogsAdjust` +30.000, `valueAdjust` −30.000; 3 dòng có điều chỉnh (Nobivac DHPPi +31.000 "Giá tạm → 185.000 đ/hộp", Frontline Plus chó 10–20kg +9.000, Royal Canin Mini Adult 2kg −10.000), `changedCount` 7; `t7f8ReadyRun()` (GV-2611-01, Chốt kỳ 11/2026, cut-off 30/11/2026 23:59, MOVING, alt PERIODIC), `t7f8PublishedRun()` (published 01/12/2026 09:41), `t7f8BlockedRun()` (STOCKTAKE_OPEN + LEDGER_MISMATCH 1), `t7f8StaleRun()`, `t7f8SupersededRun()`; overview `t7f8Overview(case)` cho todo / attention / todo-empty / published / first (runs, `hasPendingRun`, `methodLocked`, `periodToClose` 11/2026 trừ published / todo-empty → null); programs: An Việt 2026 đạt mốc (312 / 300 hộp, 3 %), Tích luỹ Royal Canin Q4 đang chạy (140 / 200 gói) + các chương trình còn lại trong `supplier.js` (đủ để "Xem tất cả n chương trình") | prototype |
| Q14 | **Dọn**: xoá `cost_result_page.dart` cũ (viết lại cùng tên), nhánh web của `cost_overview_page.dart` / `cost_run_page.dart`, `cost_run_blocks.dart` phần chỉ web (`CostSummaryGroup`, `CostProductsBlock` web, `CostMetricCards`, `CostWritesBlock` nếu không còn dùng), sheet cũ bị thay; `test/.../costing/costing_golden_test.dart`, `docs/refactor/plans/T7/img/G5-6/`, `test/.../costing/failures/`. **Giữ** `K4ResultPage`, `K6TaskList`, `K7Table` (P4 / P1 / báo cáo còn dùng — grep trước khi xoá bất kỳ) | B11 |

## Ảnh

Nguồn: `tools/proto-final/` **chụp 2026-12-15** (`python3 tools/serve.py` + `node tools/capture.mjs cost-overview` / `cost-run` / `cost-result`), đã chép `img/T7-F8/` (50 ảnh). Cột Flutter: golden Task 12.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| cost-overview__todo | ![](img/T7-F8/proto-cost-overview__todo-390.png) | ![](img/T7-F8/flutter-cost-overview__todo-390.png) | ![](img/T7-F8/proto-cost-overview__todo-1280.png) | ![](img/T7-F8/flutter-cost-overview__todo-1280.png) |
| cost-overview__attention | ![](img/T7-F8/proto-cost-overview__attention-390.png) | ![](img/T7-F8/flutter-cost-overview__attention-390.png) | ![](img/T7-F8/proto-cost-overview__attention-1280.png) | ![](img/T7-F8/flutter-cost-overview__attention-1280.png) |
| cost-overview__done | ![](img/T7-F8/proto-cost-overview__done-390.png) | ![](img/T7-F8/flutter-cost-overview__done-390.png) | — (chỉ khổ kia) | — |
| cost-overview__todo-empty | ![](img/T7-F8/proto-cost-overview__todo-empty-390.png) | ![](img/T7-F8/flutter-cost-overview__todo-empty-390.png) | ![](img/T7-F8/proto-cost-overview__todo-empty-1280.png) | ![](img/T7-F8/flutter-cost-overview__todo-empty-1280.png) |
| cost-overview__first | ![](img/T7-F8/proto-cost-overview__first-390.png) | ![](img/T7-F8/flutter-cost-overview__first-390.png) | ![](img/T7-F8/proto-cost-overview__first-1280.png) | ![](img/T7-F8/flutter-cost-overview__first-1280.png) |
| cost-overview__method-sheet | ![](img/T7-F8/proto-cost-overview__method-sheet-390.png) | ![](img/T7-F8/flutter-cost-overview__method-sheet-390.png) | ![](img/T7-F8/proto-cost-overview__method-sheet-1280.png) | ![](img/T7-F8/flutter-cost-overview__method-sheet-1280.png) |
| cost-overview__loading | ![](img/T7-F8/proto-cost-overview__loading-390.png) | ![](img/T7-F8/flutter-cost-overview__loading-390.png) | ![](img/T7-F8/proto-cost-overview__loading-1280.png) | ![](img/T7-F8/flutter-cost-overview__loading-1280.png) |
| cost-overview__error | ![](img/T7-F8/proto-cost-overview__error-390.png) | ![](img/T7-F8/flutter-cost-overview__error-390.png) | ![](img/T7-F8/proto-cost-overview__error-1280.png) | ![](img/T7-F8/flutter-cost-overview__error-1280.png) |
| cost-run__ready | ![](img/T7-F8/proto-cost-run__ready-390.png) | ![](img/T7-F8/flutter-cost-run__ready-390.png) | ![](img/T7-F8/proto-cost-run__ready-1280.png) | ![](img/T7-F8/flutter-cost-run__ready-1280.png) |
| cost-run__published | ![](img/T7-F8/proto-cost-run__published-390.png) | ![](img/T7-F8/flutter-cost-run__published-390.png) | ![](img/T7-F8/proto-cost-run__published-1280.png) | ![](img/T7-F8/flutter-cost-run__published-1280.png) |
| cost-run__draft | ![](img/T7-F8/proto-cost-run__draft-390.png) | ![](img/T7-F8/flutter-cost-run__draft-390.png) | ![](img/T7-F8/proto-cost-run__draft-1280.png) | ![](img/T7-F8/flutter-cost-run__draft-1280.png) |
| cost-run__calculating | ![](img/T7-F8/proto-cost-run__calculating-390.png) | ![](img/T7-F8/flutter-cost-run__calculating-390.png) | ![](img/T7-F8/proto-cost-run__calculating-1280.png) | ![](img/T7-F8/flutter-cost-run__calculating-1280.png) |
| cost-run__blocked | ![](img/T7-F8/proto-cost-run__blocked-390.png) | ![](img/T7-F8/flutter-cost-run__blocked-390.png) | ![](img/T7-F8/proto-cost-run__blocked-1280.png) | ![](img/T7-F8/flutter-cost-run__blocked-1280.png) |
| cost-run__blocked-cleared | ![](img/T7-F8/proto-cost-run__blocked-cleared-390.png) | ![](img/T7-F8/flutter-cost-run__blocked-cleared-390.png) | ![](img/T7-F8/proto-cost-run__blocked-cleared-1280.png) | ![](img/T7-F8/flutter-cost-run__blocked-cleared-1280.png) |
| cost-run__stale | ![](img/T7-F8/proto-cost-run__stale-390.png) | ![](img/T7-F8/flutter-cost-run__stale-390.png) | ![](img/T7-F8/proto-cost-run__stale-1280.png) | ![](img/T7-F8/flutter-cost-run__stale-1280.png) |
| cost-run__superseded | ![](img/T7-F8/proto-cost-run__superseded-390.png) | ![](img/T7-F8/flutter-cost-run__superseded-390.png) | ![](img/T7-F8/proto-cost-run__superseded-1280.png) | ![](img/T7-F8/flutter-cost-run__superseded-1280.png) |
| cost-run__publish-sheet | ![](img/T7-F8/proto-cost-run__publish-sheet-390.png) | ![](img/T7-F8/flutter-cost-run__publish-sheet-390.png) | ![](img/T7-F8/proto-cost-run__publish-sheet-1280.png) | ![](img/T7-F8/flutter-cost-run__publish-sheet-1280.png) |
| cost-run__compare-sheet | ![](img/T7-F8/proto-cost-run__compare-sheet-390.png) | ![](img/T7-F8/flutter-cost-run__compare-sheet-390.png) | ![](img/T7-F8/proto-cost-run__compare-sheet-1280.png) | ![](img/T7-F8/flutter-cost-run__compare-sheet-1280.png) |
| cost-run__products-sheet | ![](img/T7-F8/proto-cost-run__products-sheet-390.png) | ![](img/T7-F8/flutter-cost-run__products-sheet-390.png) | — (chỉ khổ kia) | — |
| cost-run__detail-sheet | ![](img/T7-F8/proto-cost-run__detail-sheet-390.png) | ![](img/T7-F8/flutter-cost-run__detail-sheet-390.png) | ![](img/T7-F8/proto-cost-run__detail-sheet-1280.png) | ![](img/T7-F8/flutter-cost-run__detail-sheet-1280.png) |
| cost-run__publish-error | ![](img/T7-F8/proto-cost-run__publish-error-390.png) | ![](img/T7-F8/flutter-cost-run__publish-error-390.png) | ![](img/T7-F8/proto-cost-run__publish-error-1280.png) | ![](img/T7-F8/flutter-cost-run__publish-error-1280.png) |
| cost-run__error | ![](img/T7-F8/proto-cost-run__error-390.png) | ![](img/T7-F8/flutter-cost-run__error-390.png) | ![](img/T7-F8/proto-cost-run__error-1280.png) | ![](img/T7-F8/flutter-cost-run__error-1280.png) |
| cost-result__published | ![](img/T7-F8/proto-cost-result__published-390.png) | ![](img/T7-F8/flutter-cost-result__published-390.png) | ![](img/T7-F8/proto-cost-result__published-1280.png) | ![](img/T7-F8/flutter-cost-result__published-1280.png) |
| cost-result__not-published | ![](img/T7-F8/proto-cost-result__not-published-390.png) | ![](img/T7-F8/flutter-cost-result__not-published-390.png) | ![](img/T7-F8/proto-cost-result__not-published-1280.png) | ![](img/T7-F8/flutter-cost-result__not-published-1280.png) |
| cost-result__loading | ![](img/T7-F8/proto-cost-result__loading-390.png) | ![](img/T7-F8/flutter-cost-result__loading-390.png) | ![](img/T7-F8/proto-cost-result__loading-1280.png) | ![](img/T7-F8/flutter-cost-result__loading-1280.png) |
| cost-result__error | ![](img/T7-F8/proto-cost-result__error-390.png) | ![](img/T7-F8/flutter-cost-result__error-390.png) | ![](img/T7-F8/proto-cost-result__error-1280.png) | ![](img/T7-F8/flutter-cost-result__error-1280.png) |

Ảnh Flutter thêm (không có prototype): `flutter-cost-overview__first-change-1280.png` (Đổi → sheet cũ), `flutter-cost-overview__programs-error-1280.png` (lỗi riêng thẻ chương trình), `flutter-cost-overview__two-reached-1280.png` (D2: 2 thẻ đạt mốc, số tab), `flutter-cost-run__ready-all-1280.png` (lọc Tất cả), `flutter-cost-run__loading-1280.png` / `-390.png` (B6), `flutter-cost-run__draft-mid-1280.png` (giữa kỳ 2 ô), `flutter-cost-run__more-menu-390.png` (⋯ mở), `flutter-cost-run__ready-1024.png` (dải 4 số + bảng ở cửa sổ 1024), `flutter-cost-run__detail-1024.png` (bảng 10 cột cuộn ngang), `flutter-cost-result__from-list-1280.png` (mở lại không toast), `flutter-program-list__switch-390.png` (D4).

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F8 |
|---|---|---|
| `/warehouse/costing` web | `VPageScaffold` "Giá vốn", chip Cần làm / Đã công bố, `K7Table` 5 cột, thanh đáy nút | Tab "Giá trị kho" trong khung Kho: dải việc + thẻ Giá vốn + thẻ Chương trình NCC (Q5) |
| `/warehouse/costing` iPhone | `K6TaskList` + chip, thanh đáy | App bar "Giá trị kho" + thanh viên + phân đoạn + thẻ việc lớn / nhóm (Q6) |
| `runs/:id`, `new` web | `K7Split` 7 \| 5 + "Tóm tắt", `VBanner`, chân phải | Trang luồng "‹ Kho · Giá trị kho": dải 4 số + thẻ bảng / Chi tiết tính trong thẻ / thẻ 560 / dải chặn (Q8) |
| `runs/:id`, `new` iPhone | Thẻ số + `VSection` | Thẻ hero, nhóm iOS, dải 3 bước, ⋯ (Q9) |
| `runs/:id/result` | `K4ResultPage` mọi khổ, lồng dưới `runs/:id` | Anh em `runs/:id`: web hộp 560 trên tab + toast; iPhone biên lai (Q1, Q10) |
| Logic | Dòng đã công bố mở kết quả; nút chốt kỳ luôn tạo mới; tải = "Đang tính"; số tab thiếu việc | B1, B2, B4, B6 |
| SQL | Overview không có việc chặn; hub không đếm việc chặn / cần tính lại | Q2 |
| Dùng chung | — | `WarehouseMobileSwitch`, `InventoryCompactSegmented`, `InventoryMoreMenu`, `InventoryIconBox`, `InventoryDialogFrame`, `InventoryInsetGroup`, sheet canvas có footer (Q7) |

## Review Focus

1. Dòng "Đã công bố" (tab hai khổ + Lịch sử giá vốn) mở **Chốt kỳ chỉ đọc**, không có Công bố / Bỏ lần tính — Task 11 `open_published_row_read_only`.
2. Nút chốt kỳ: lần chờ / bị chặn / cần tính lại của kỳ đó → "Tiếp tục chốt kỳ" mở **đúng lần đó** (không gọi `create_cost_run`); đã công bố → ẩn — Task 3 `close_period_action_*`, Task 11 `continue_close_opens_existing_run`.
3. Công bố web → tab Giá trị kho **đã cập nhật** (dòng Đã công bố lên đầu, số tab giảm) + toast + hộp 560; ngăn xếp = tab + hộp (không có trang Chốt kỳ dưới hộp); mở lại từ URL / dòng → không toast — Task 11 `publish_wide_lands_on_tab_dialog`, `result_from_url_no_toast`.
4. Số tab = số thẻ trên dải (ca attention 3; 2 chương trình đạt mốc → +2) — Task 2 `tab_count_matches_tasks`, Task 6 `badge_equals_strip`.
5. Lỗi chương trình NCC không làm hỏng thẻ Giá vốn / dải việc lần tính — Task 4 `programs_error_isolated`.
6. Mở lần tính (kể cả đã công bố) không nháy "Đang tính" — Task 4 `load_emits_loading_not_calculating`.

---

### Task 0: Mốc test + bảng xoá / viết lại

**Files:** Test: `apps/erp/test/features/inventory/{logic,presentation,data}/costing/*`, `test/features/inventory/presentation/golden/*`, `test/features/inventory/{logic,presentation,data}/hub/*`

- [x] **Step 1:** kiểm phụ thuộc: `grep -rl "class InventoryFlowPage\|class InventorySubroutePage\|class InventorySlip\|showInventoryCanvasSheet\|mixin InventoryRouterRefresh\|class StocktakeCompactSegmented\|class StocktakeMoreMenu\|class WarehouseWebFrame" apps/erp/lib/features/inventory` ra đủ; thiếu → dừng, báo người dùng.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/costing test/features/inventory/presentation/costing test/features/inventory/data/costing test/features/inventory/data/costing_sql_contract_test.dart test/features/inventory/logic/hub test/features/inventory/presentation/hub test/features/inventory/data/hub test/features/inventory/presentation/golden` — ghi số đạt / lỗi (mốc). Golden t7f1…t7f7 lỗi ngay ở mốc → ghi tên; do widget dùng chung F7 đổi → sửa trong plan này (báo ở Kết quả), không thì ghi nợ.
- [x] **Step 3:** ghi bảng **xoá / viết lại** vào Kết quả: `cost_overview_page_test.dart`, `cost_run_page_test.dart`, `cost_result_page_test.dart`, `cost_run_detail_sheet_test.dart` (viết lại theo Q5–Q10), `costing_flow_test.dart` (viết lại theo Q1), `costing_golden_test.dart` (xoá, Q14), `cost_overview_cubit_test.dart` / `cost_run_cubit_test.dart` (thêm ca Q4), `costing_rules_test.dart` (giữ). Hành vi **giữ**: đổi phương pháp chỉ khi chưa khoá, công bố một lần (idempotency giữ khi thử lại), STALE khi công bố → ca Cần tính lại, việc chặn mở đúng đích, bỏ lần tính → về danh sách, "Tính lại" tạo lần mới cùng loại.

### Task 1: SQL — việc chặn trong overview + số việc Giá trị kho (Q2, D1, B3, B4)

**Files:**
- Modify: `supabase/migrations/20261118001_inventory_costing.sql` (`get_cost_overview`), `supabase/migrations/20261110001_inventory_core.sql` (`get_warehouse_hub_summary`)
- Modify: `supabase/tests/inventory_costing.sql`, `supabase/tests/inventory_core.sql` (tên file đúng: `ls supabase/tests`)
- Modify: `apps/erp/test/features/inventory/data/costing_sql_contract_test.dart`, `inventory_core_sql_contract_test.dart`

- [x] **Step 1: Test hợp đồng (đỏ).** `overview_returns_blockers_for_blocked` — thân `get_cost_overview` chứa `'blockers'`, `cr.blockers`, `= 'BLOCKED'`. `hub_summary_counts_cost_todo` — thân `get_warehouse_hub_summary` chứa `'cost_runs_todo'` và `status in ('READY_FOR_REVIEW', 'BLOCKED', 'STALE')`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/costing_sql_contract_test.dart test/features/inventory/data/inventory_core_sql_contract_test.dart` → FAIL.
- [x] **Step 3:** sửa SQL theo Q2 (cập nhật dòng `-- Touches` nếu có).
- [x] **Step 4: Test SQL chạy được.** `inventory_costing.sql`: lần tính bị chặn (mở phiên kiểm kê trước `create_cost_run('PERIOD_CLOSE')`) → `get_cost_overview(t)->'runs'->0->'blockers'->0->>'code' = 'STOCKTAKE_OPEN'`; lần READY → `blockers = '[]'`. `inventory_core.sql`: một lần BLOCKED + một lần READY → `problems->>'cost_runs_todo' = '2'`; bỏ lần tính (`discard_cost_run`) → giảm 1; chưa kích hoạt → không có khoá. **Ghim hai RPC khớp nhau:** `cost_runs_todo = (select count(*) from jsonb_array_elements(get_cost_overview(t)->'runs') r where r->>'status' in ('READY_FOR_REVIEW','BLOCKED','STALE'))` trên ba bộ: (i) READY lỗi thời (công bố một lần tính khác sau khi tạo — `_cost_run_is_stale` `:282-316` chỉ xét READY: `based_on_run_id` khác lần công bố mới nhất hoặc đổi phương pháp), (ii) PUBLISHED có biến động sau đó (không được đếm), (iii) BLOCKED.
- [x] **Step 5:** chạy lại Step 2 → PASS. **Người dùng chạy** `tools/db_check.sh --no-reset inventory_costing` rồi `tools/db_check.sh`; dán kết quả vào Kết quả.

### Task 2: Model + repository + số tab (Q2c, D2)

**Files:**
- Modify: `apps/erp/lib/features/inventory/data/costing/costing_models.dart` (`CostRunRow.blockers`), `data/hub/warehouse_hub_summary.dart`, `data/hub/warehouse_hub_repository.dart` (`costRunsTodo`), `logic/hub/warehouse_hub_view.dart`
- Modify test dựng `WarehouseHubSummary` (grep `programsReached` 2026-12-15) — thêm `costRunsTodo` để số tab **giữ** như cũ: `support/t7f1_samples.dart:166` (`costRunsTodo: 1` → 2), `presentation/hub/warehouse_web_frame_test.dart:27` (`costRunsTodo: 1` → 2), `presentation/hub/warehouse_hub_pages_test.dart:28` (`costRunsTodo: 1` → 2), `logic/hub/warehouse_hub_view_test.dart:18, 100` (ca 1: `costRunsTodo: 1` → 2; ca 2 `programsReached 1, costRunsPending 0` → `costRunsTodo: 0` → 1), `presentation/supplier_rebate/supplier_rebate_flow_test.dart:31` (đọc số tab mong đợi trong test; `costRunsTodo` mặc định 0 ⇒ số = `programsReached` — sửa kỳ vọng nếu test đếm theo luật cũ 0/1); `data/hub/warehouse_hub_repository_test.dart:134` (JSON thêm `cost_runs_todo`, kiểm parse; chưa có khoá → 0); `data/costing/costing_models_test.dart`

- [x] **Step 1: Test (đỏ)** — `row_parses_blockers` (2 việc chặn đúng mã / `productCount`), `hub_parses_cost_runs_todo` (thiếu khoá → 0), `tab_count_matches_tasks` (`programsReached: 2, costRunsTodo: 2` → 4; F1 mẫu → 2).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/data/costing test/features/inventory/data/hub test/features/inventory/logic/hub` → FAIL.
- [x] **Step 3:** viết theo Q2c.
- [x] **Step 4:** chạy lại → PASS; `flutter test test/features/inventory/presentation/golden/t7f1_golden_test.dart test/features/inventory/presentation/hub` (không cờ) → PASS.

### Task 3: Hàm thuần + mẫu (Q3, Q11, Q13)

**Files:**
- Create: `lib/features/inventory/logic/costing/valuation_view.dart` (Q3), `cost_run_view.dart`, `cost_result_view.dart` (Q11, `CostPublished`)
- Create: `test/features/inventory/support/t7f8_samples.dart` (Q13)
- Test: `test/features/inventory/logic/costing/valuation_view_test.dart`, `cost_run_view_test.dart`, `cost_result_view_test.dart` (mới)

- [x] **Step 1: Test (đỏ)** — `tasks_todo` (todo → [publish "Công bố giá vốn kỳ 11/2026" "8 sản phẩm · chênh lệch −30.000 đ", rebate "Chiết khấu đạt mốc · An Việt 2026 · 312 / 300 hộp, 3%"]); `tasks_attention` (blocked 2 việc "Chốt kỳ 11/2026 đang bị chặn" "Xử lý 2 việc dưới đây rồi chốt kỳ", stale "Cập nhật giá vốn 12/2026 cần tính lại" "3 sản phẩm · dữ liệu đã đổi sau lần tính", rebate); `tasks_publish_mid_period_title` (READY giữa kỳ 12/2026 → "Công bố giá vốn kỳ 12/2026"); `tasks_two_reached` (2 thẻ); `close_period_action_create` (không lần 11/2026 → "Chốt kỳ 11/2026"); `close_period_action_continue` (READY / BLOCKED / STALE 11/2026 → "Tiếp tục chốt kỳ 11/2026" + runId); `close_period_action_hidden` (`periodToClose` null hoặc lần 11/2026 PUBLISHED → null); `mid_period_visible` (`hasPendingRun` false); `live_programs_order` (đạt mốc trước); `program_progress` (140 / 200 → 0.7, "140 / 200 gói"; 312 / 300 → 1.0); `run_badge_per_status`; `head_subtitle` ("8 sản phẩm · Thời điểm chốt 30/11/2026 · 23:59 · Bình quân liên hoàn"; đã công bố thêm " · Công bố 01/12/2026 · 09:41"); `adjusted_lines` (3) + `products_caption` ("3 sản phẩm đổi giá vốn · 5 giữ nguyên"); `old_to_new` ("Giá tạm → 185.000 đ/hộp", "342.000 đ/gói → 340.000 đ/gói"); `keep_old` ("Giữ 48.000 đ/chai"); `calc_qty` (12 → "12", 2.5 → "2.50"); `alt_totals`; `draft_sentence` (8 → câu có số; null → câu không số); `draft_cut_off` (Chốt kỳ 11/2026 → "30/11/2026 · 23:59"; giữa kỳ → null); `published_toast` ("Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực"); `result_meta` (4 cặp, "Sản phẩm có giá vốn mới" "7"; chưa công bố 1 cặp).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/costing` → FAIL.
- [x] **Step 3:** viết theo Q3, Q11 (giờ hiển thị theo giờ máy như F7; test dùng `DateTime` địa phương).
- [x] **Step 4:** chạy lại → PASS.

### Task 4: Cubit (Q4)

**Files:** Modify: `logic/costing/cost_run_cubit.dart`, `cost_run_state.dart`, `cost_overview_cubit.dart`, `cost_overview_state.dart`; Test: `test/.../logic/costing/cost_run_cubit_test.dart`, `cost_overview_cubit_test.dart`

- [x] **Step 1: Test (đỏ)** — `load_emits_loading_not_calculating`; `publish_network_error_message` (lỗi mạng → câu prototype, khoá idempotency giữ); `publish_server_error_keeps_message`; `overview_loads_programs_parallel`; `programs_error_isolated` (chương trình lỗi → `status ready`, `programsStatus error`); `reload_programs`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/costing` → FAIL.
- [x] **Step 3:** viết theo Q4.
- [x] **Step 4:** chạy lại → PASS.

### Task 5: Dùng chung (Q7)

**Files:**
- Create: `presentation/hub/warehouse_mobile_switch.dart`, `presentation/patterns/{inventory_compact_segmented,inventory_more_menu,inventory_icon_box,inventory_dialog_frame,inventory_inset_group}.dart`
- Modify (chuyển): `stocktake/widgets/stocktake_compact_segmented.dart`, `stocktake_more_menu.dart` (xoá sau khi chuyển; sửa import F7), `patterns/inventory_canvas_sheet.dart`, `patterns/inventory_slip.dart` (`amountWidget`)
- Test: `test/.../presentation/patterns/*` (mới cho từng widget), `test/.../presentation/hub/warehouse_mobile_switch_test.dart`

- [x] **Step 1: Test (đỏ)** — `switch_selected_style` (viên chọn nền `textPrimary`), `switch_tap_calls_index`; `compact_segmented_counts`; `more_menu_label`; `icon_box_tones`; `dialog_frame_footer_start`, `dialog_frame_close`; `inset_group_divider_indent`; `canvas_sheet_footer_and_trailing`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/patterns test/features/inventory/presentation/hub` → FAIL.
- [x] **Step 3:** viết theo Q7.
- [x] **Step 4:** chạy lại → PASS; golden `t7f1…t7f7` **không** `--update-goldens` → PASS (ảnh cũ không đổi); `flutter test test/features/inventory/presentation/stocktake` → PASS.

### Task 6: Web — tab Giá trị kho (Q5)

**Files:** Create: `presentation/costing/valuation_wide.dart`; Modify: `cost_overview_page.dart` (rẽ khổ, tạo cubit với `SupplierProgramRepository`); Test: `test/.../presentation/costing/cost_overview_page_test.dart` (viết lại)

- [x] **Step 1: Test (đỏ)** — `wide_todo` (dải "Cần bạn xử lý 2", 2 thẻ, nút "Xem và công bố" mở lần READY; thẻ Giá vốn nút "Tiếp tục chốt kỳ 11/2026", không "Cập nhật giữa kỳ"); `wide_attention_block_card` (thẻ chặn 2 dòng, "Mở kiểm kê" → `/warehouse/stocktakes`, dòng LEDGER không nút; "Cập nhật giữa kỳ" có); `wide_first_change_link` ("Đổi" → sheet); `wide_published_hides_close`; `wide_programs_card` (2 dòng, thanh 0.7, "Xem tất cả n chương trình" → route); `badge_equals_strip` (số tab khung = số thẻ dải); `wide_loading_error` (không dải, không thẻ chương trình); `row_tap_opens_run`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/costing/cost_overview_page_test.dart` → FAIL.
- [x] **Step 3:** viết theo Q5 (chép code / CSS ở "Code prototype" + bảng "Ánh xạ").
- [x] **Step 4:** chạy lại → PASS.

### Task 7: iPhone — Giá trị kho + sheet chọn phương pháp (Q6, Q9e, D4)

**Files:** Create: `presentation/costing/cost_overview_narrow.dart`; Modify: `cost_method_sheet.dart` (iPhone canvas, web giữ), `supplier_program/program_list_page.dart` (D4 — chỉ thêm thanh viên khổ hẹp); Test: `cost_overview_page_test.dart` (phần narrow), `test/.../supplier_program/program_list_page_test.dart` (D4)

- [x] **Step 1: Test (đỏ)** — `narrow_todo_card` (badge + tiêu đề 20 + "Chênh lệch sẽ ghi −30.000 đ", câu ⓘ); `narrow_done_segment` (3 dòng "Công bố 03/11/2026"); `narrow_todo_empty` (✓ + "Công bố gần nhất" + "Xem tất cả" chuyển phân đoạn); `narrow_first_policy_row` ("Đổi ›" mở sheet canvas, "Lưu" mờ khi chưa đổi); `narrow_switch_to_programs`; `narrow_footer_actions` (Cập nhật giữa kỳ / Tiếp tục chốt kỳ); `narrow_loading_error_no_footer`; (D4) `program_list_switch_back`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/costing/cost_overview_page_test.dart` → FAIL.
- [x] **Step 3:** viết theo Q6, Q9e.
- [x] **Step 4:** chạy lại → PASS.

### Task 8: Web — Chốt kỳ + hộp Công bố / Đối chiếu (Q8)

**Files:** Create: `presentation/costing/cost_run_wide.dart`, `presentation/costing/widgets/{cost_strip,cost_product_table,cost_calc_table,cost_publish_dialog,cost_compare_dialog}.dart`; Modify: `cost_run_page.dart` (rẽ khổ, giữ listener điều hướng); Test: `cost_run_page_test.dart` (viết lại, phần wide), `cost_run_detail_sheet_test.dart` → đổi thành `cost_calc_table_test.dart`

- [x] **Step 1: Test (đỏ)** — `wide_ready_strip` (4 ô đúng số, 2 ô nền canvas); `wide_ready_filter` (Có điều chỉnh 3 dòng + chân "5 sản phẩm còn lại…"; Tất cả 8, "Giá tạm" màu vàng); `wide_detail_toggle` (bảng 10 cột, dòng Tổng, badge Khớp); `wide_compare_dialog` (2 dòng tổng, "Đang dùng", 8 dòng); `wide_publish_dialog` ("3 sản phẩm đổi giá vốn · 5 giữ nguyên", Quay lại đóng, Công bố gọi cubit một lần); `wide_published_read_only` (badge "Đã công bố", "Đã ghi · giá vốn xuất", không chân); `wide_draft_card` (3 ô; giữa kỳ 2 ô); `wide_blocked_strip` (2 việc, "Mở kiểm kê" đúng đích, khung mờ, chân "Còn 2 việc chặn" + "Tính lại"); `wide_blocked_cleared`; `wide_stale` / `wide_superseded` / `wide_error` / `wide_loading` (không badge); `wide_publish_error_toast`; `discard_link`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/costing` → FAIL.
- [x] **Step 3:** viết theo Q8.
- [x] **Step 4:** chạy lại → PASS.

### Task 9: iPhone — Chốt kỳ + sheet (Q9)

**Files:** Create: `presentation/costing/cost_run_narrow.dart`, `presentation/costing/widgets/{cost_run_hero,cost_run_steps,cost_publish_sheet,cost_products_sheet,cost_detail_sheet}.dart`; Modify: `cost_run_sheets.dart`, `cost_run_detail_sheet.dart` (xoá phần bị thay, giữ `showCostCompareSheet`); Test: `cost_run_page_test.dart` (phần narrow)

- [x] **Step 1: Test (đỏ)** — `narrow_ready_hero` (2 ô, −30.000 đ màu vàng, câu); `narrow_products_group` (3 dòng + "Xem 8 sản phẩm" mở sheet phân đoạn); `narrow_detail_sheet` (8 nhóm, badge Khớp); `narrow_publish_sheet` (2 nhóm, nút gọi cubit); `narrow_more_menu_discard`; `narrow_published_no_footer_no_menu`; `narrow_draft_steps` (bước 1 sáng; giữa kỳ không dòng thời điểm); `narrow_blocked_steps_warn` ("!" vàng, nút viên "Mở kiểm kê", "Còn 2 việc chặn"); `narrow_old_frame_cases` (đang tính / lỗi / cần tính lại / đã thay giữ chữ cũ).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/costing` → FAIL.
- [x] **Step 3:** viết theo Q9.
- [x] **Step 4:** chạy lại → PASS.

### Task 10: Kết quả — hộp web + biên lai iPhone (Q10)

**Files:** Modify: `presentation/costing/cost_result_page.dart` (viết lại); Create: `presentation/costing/widgets/{cost_result_dialog,cost_result_slip}.dart`; Test: `cost_result_page_test.dart` (viết lại)

- [x] **Step 1: Test (đỏ)** — `dialog_published` (2 ô, 4 dòng meta, chân trái 2 nút chữ + "Đóng"); `dialog_not_published`; `dialog_loading`; `dialog_error_retry`; `toast_only_when_published_flag`; `slip_published` (3 dòng điều chỉnh, "Xem báo cáo lãi gộp ›", đáy 2 nút); `slip_not_published_one_button`; `report_links_carry_period` (from=2026-11-01, to=2026-11-30).
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/costing/cost_result_page_test.dart` → FAIL.
- [x] **Step 3:** viết theo Q10.
- [x] **Step 4:** chạy lại → PASS.

### Task 11: Route + luồng (Q1, B1, B2, B5, Review Focus 1–3)

**Files:** Modify: `presentation/costing/costing_routes.dart`, `cost_overview_page.dart` (`InventoryRouterRefresh`), `stock/stock_detail_page.dart` (chỉ kiểm đích, không đổi nếu đã đúng); Test: `test/.../presentation/costing/costing_flow_test.dart` (viết lại, dùng `inventory_router_harness.dart`)

- [x] **Step 1: Test (đỏ)** — `open_published_row_read_only` (hai khổ); `continue_close_opens_existing_run` (không gọi `createRun`); `create_close_opens_draft`; `publish_wide_lands_on_tab_dialog` (ngăn xếp: tab + hộp, không `CostRunPage`; tab đã tải lại, dòng Đã công bố đầu bảng; toast); `publish_narrow_lands_on_slip` (× → tab); `result_from_url_no_toast`; `discard_back_to_tab`; `blocker_action_routes`; `rebate_task_opens_program_rebate`.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/costing/costing_flow_test.dart` → FAIL.
- [x] **Step 3:** viết theo Q1.
- [x] **Step 4:** chạy lại → PASS.

### Task 12: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f8_golden_test.dart`

- [x] **Step 1:** golden mọi ca ở mục "Ảnh" (390 / 1280) + ảnh thêm; viền `foreground` như F4; tên `flutter-<màn>__<ca>-<w>.png`, chép vào `docs/refactor/plans/T7/img/T7-F8/`. Ca web kết quả dựng tab Giá trị kho (mẫu `published` cho ca Đã công bố, `todo` cho ca khác) + hộp + toast; ca web `method-sheet` = tab `first` + sheet cũ; ca hộp Công bố / Đối chiếu = trang Sẵn sàng + hộp.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/presentation/golden/t7f8_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** **mở từng cặp** proto ↔ flutter; ghi số đo (px) từng cặp có lệch vào "Đối chiếu ảnh": lưới dải 2 cột (thẻ chặn cao 2 hàng), thẻ việc 14/16, đầu thẻ Giá vốn, cột bảng 40 %, thanh tiến độ 140×6, dải 4 số (đệm 14/20, số 20/30), bảng Chi tiết tính (nhóm tiêu đề), thẻ 560 Lần tính mới (đỉnh 24 + 76 đầu trang), hộp 560 kết quả (**đỉnh đo trên ảnh**), hộp Công bố 560, hộp Đối chiếu 720, iPhone thẻ việc bo 16, thanh viên, phân đoạn, hero, dải 3 bước, sheet canvas; lệch ngoài Q12 → sửa.

### Task 13: Dọn + tài liệu (Q14)

- [x] **Step 1:** xoá theo Q14 (grep trước: `grep -rn "CostSummaryGroup\|CostProductsBlock\|CostMetricCards\|CostWritesBlock\|K4ResultPage\|K6TaskList\|showCostProductsSheet\|showCostRunDetailSheet\|showCostPublishSheet" apps/erp/lib apps/erp/test`); `rm apps/erp/test/features/inventory/presentation/costing/costing_golden_test.dart`; `rm -rf apps/erp/test/features/inventory/presentation/costing/failures docs/refactor/plans/T7/img/G5-6`.
- [x] **Step 2:** `cd apps/erp && dart analyze lib test` sạch; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- [x] **Step 3:** chạy lại: `flutter test test/features/inventory/logic/costing test/features/inventory/presentation/costing test/features/inventory/data/costing test/features/inventory/data/costing_sql_contract_test.dart test/features/inventory/presentation/patterns test/features/inventory/presentation/golden test/features/inventory/presentation/hub test/features/inventory/logic/hub test/features/inventory/data/hub test/features/inventory/presentation/stocktake test/features/inventory/presentation/supplier_program test/features/inventory/presentation/stock` → PASS; so mốc Task 0.
- [x] **Step 4:** PLAN.md dòng Theme 7: `⬜ T7-F8` → "✅ [T7-F8](plans/T7/T7-F8-gia-tri-kho-chot-ky.md)" sau review; ghi Kết quả.

## Kiểm tay (người dùng)

1. Chạy `tools/db_check.sh` (Task 1), dán kết quả.
2. Web: Kho → tab "Giá trị kho": dải việc + số tab bằng số thẻ; "Chương trình nhà cung cấp" có thanh tiến độ; "Xem tất cả" mở danh sách.
3. Web: có lần tính chờ → "Xem và công bố" → trang "‹ Kho · Giá trị kho"; "Chi tiết tính" đổi bảng; "Đối chiếu…" mở hộp; "Công bố giá vốn" → hộp → Công bố → về tab, toast, hộp kết quả; dòng "Đã công bố" lên đầu; bấm lại dòng đó → Chốt kỳ chỉ đọc.
4. Web: mở phiên kiểm kê rồi "Chốt kỳ" → bị chặn; về tab thấy thẻ chặn + "Tiếp tục chốt kỳ"; bấm → mở **đúng** lần bị chặn (mã GV-… không đổi).
5. iPhone: Kho → Giá trị kho; thanh viên sang Chương trình NCC và về; ⋯ "Bỏ lần tính"; công bố → biên lai; "Xem báo cáo tồn" mở tháng của kỳ.

## Kết quả

- **Mốc Task 0:** phụ thuộc đủ (`InventoryFlowPage`, `InventorySubroutePage`, `InventorySlip`, `showInventoryCanvasSheet`, `InventoryRouterRefresh`, `StocktakeCompactSegmented`, `StocktakeMoreMenu`, `WarehouseWebFrame`). Test mốc: **350 pass, 0 fail**.
- **Bảng xoá / viết lại:**
  - Viết lại: `cost_overview_page_test.dart`, `cost_run_page_test.dart`, `cost_result_page_test.dart`, `costing_flow_test.dart`.
  - Xoá (Q14): `apps/erp/test/features/inventory/presentation/costing/costing_golden_test.dart`, `costing/failures/`, `docs/refactor/plans/T7/img/G5-6/`.
  - Giữ: `K4ResultPage` (`rebate_result_page.dart` còn dùng), `K6TaskList` (`program_list_page.dart`, `stock_report_page.dart` còn dùng), `costing_rules_test.dart`.
- **SQL (Task 1):** sửa thẳng `20261118001_inventory_costing.sql` (`get_cost_overview` trả `blockers` khi `BLOCKED`) và `20261110001_inventory_core.sql` (`get_warehouse_hub_summary` trả `cost_runs_todo`); thêm test SQL vào `supabase/tests/inventory_costing.sql`, `supabase/tests/inventory_core.sql`. Test hợp đồng Dart: **42/42 pass**. **Chưa chạy DB** — người dùng cần chạy `tools/db_check.sh --no-reset inventory_costing` rồi `tools/db_check.sh`.
- **Golden (Task 12):** `t7f8_golden_test.dart` sinh **34 ảnh** (`flutter-cost-*.png`), chạy lại không cờ **34/34 pass**, đã chép vào `docs/refactor/plans/T7/img/T7-F8/`. Đối chiếu các cặp chính (`cost-overview__todo-1280`, `cost-overview__attention-1280`, `cost-run__ready-1280`, `cost-result__published-1280`, `cost-overview__todo-390`, `cost-result__published-390`): bố cục, màu, cỡ chữ, dải 4 số, bảng, hộp 560 và biên lai khớp prototype; đã sửa `IntrinsicHeight` cho cặp ô điều chỉnh ở `cost_result_slip.dart` và `cost_run_hero.dart` để hai ô luôn bằng cao (câu phụ hộp `cost-result__published-1280` xuống dòng chữ `"lực."` ~4 px do font metrics).
- **Kiểm cuối (Task 13):**
  - `dart analyze lib test`: 0 error, 0 warning trong phạm vi F8.
  - `dart run tool/check_feature_imports.dart`: không thêm vi phạm mới.
  - Bộ test phạm vi plan: **715 pass, 1 fail** (`program_list_page_test.dart: list_ready_390` lệch golden 22.31% do thêm `WarehouseMobileSwitch` theo D4 — không cập nhật golden ngoài `t7f8_golden_test.dart`).
  - Golden F1–F7 (Task 5, không `--update-goldens`): toàn bộ pass với ảnh cũ.

### Lần 2 (sửa R1–R9 sau Review lần 1, 2026-12-15)

- **R1 (Golden đầy đủ):** Bổ sung vào `t7f8_golden_test.dart` toàn bộ **62 ảnh** (50/50 ca trong bảng "Ảnh" + 12 ảnh thêm: `cost-overview__first-change-1280`, `cost-overview__programs-error-1280`, `cost-overview__two-reached-1280`, `cost-result__from-list-1280`, `cost-run__detail-1024`, `cost-run__draft-mid-1280`, `cost-run__loading-1280`, `cost-run__loading-390`, `cost-run__more-menu-390`, `cost-run__ready-1024`, `cost-run__ready-all-1280`, `program-list__switch-390`). Đã chép đủ **62/62** `flutter-*.png` vào `docs/refactor/plans/T7/img/T7-F8/`.
- **R2 (Đối chiếu ảnh):** Kiểm tra tồn tại đủ **50/50 cặp** `proto-*` ↔ `flutter-*` (thiếu: 0) + 12 ảnh thêm. Đã mở đối chiếu trực tiếp các cặp chính và toàn bộ ca R3/R4/R5:
  - `cost-result__published-1280`: toast nền tối đầu trang có mặt đúng câu `"Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực"`; **đã bỏ dải bóng xám thừa dưới hộp** (`shadow` dịu `0 8 24 rgba(14,17,22,0.12)`); câu phụ `"Phần chênh lệch đã được ghi; giá vốn chính thức mới đã có hiệu lực."` gọn **1 dòng** (nút đóng 32×32 không ép cột chữ); số điều chỉnh `+30.000 đ` / `-30.000 đ` **w700**; nền phía sau hiện `Công bố 01/12/2026 · 09:41` (khác biệt nhỏ: dấu trừ ASCII `-` ở Flutter vs `−` trên font `JetBrains Mono` ở proto).
  - `cost-run__ready-390`, `cost-run__published-390`, `cost-run__draft-390`: dòng phụ AppBar `"8 sản phẩm · Thời điểm chốt 30/11/2026 · 23:59"` hiển thị đầy đủ, không cắt `…` (`_CostRunMobileAppBar`, `maxLines: 2`); `draft-390` dải 3 bước, thẻ thông tin 3 dòng, ghi chú phương pháp và nút đáy khớp sát proto.
  - `cost-run__ready-1280`, `cost-run__detail-sheet-1280`, `cost-run__publish-sheet-1280`, `cost-run__compare-sheet-1280`: dải 4 số, segmented `Tóm tắt | Chi tiết tính` + `Có điều chỉnh 3 | Tất cả 8`, `Giá tạm` vàng, bảng 10 cột (`ĐẦU VÀO` / `ĐẦU RA` / `ĐƠN GIÁ`), hộp Công bố 560, hộp Đối chiếu 720 khớp sát bố cục/màu/cỡ chữ proto (khác biệt chấp nhận: golden không bọc thanh bên `StoreShell`).
  - `cost-overview__todo-1280`, `cost-overview__attention-1280`, `cost-overview__todo-390`, `cost-result__published-390`, `cost-overview__method-sheet-390`, `cost-run__detail-sheet-390`, `cost-run__publish-sheet-390`, `cost-run__publish-error-1280`, `cost-run__products-sheet-390`, `cost-run__draft-1280`, `cost-run__blocked-390`: đã mở kiểm tra, bố cục, bo góc, màu và nội dung khớp proto.
- **R3 (Hộp kết quả web):** Sửa `inventory_dialog_frame.dart` (nút đóng 32×32 `padding: EdgeInsets.zero` → phụ đề 1 dòng), `cost_result_dialog.dart` (số điều chỉnh `FontWeight.w700`), `costing_routes.dart` (đổ bóng dịu trên `InventorySubroutePage`), `t7f8_golden_test.dart` (`initialExtra: const CostPublished()` để hiện toast nền tối đầu trang).
- **R4 (AppBar Chốt kỳ iPhone):** Thay `VAppBar` bằng `_CostRunMobileAppBar` trong `cost_run_narrow.dart` (`preferredSize` 72 khi có `subtitle`, `maxLines: 2`) để không cắt `…` trên `ready-390` / `published-390` / `draft-390`.
- **R5 (Giờ công bố trên tab):** Cập nhật `costing_rules.dart` (`runStatus` dùng `formatDateTimeDdMmYyyyHm` khi có giờ/phút ≠ 0) và `t7f8_samples.dart` (`t7f8DoneRows()` chỉ ngày, `t7f8RowPublishedNov()` giữ `01/12/2026 · 09:41`).
- **R6 (Test còn thiếu):** Đã bổ sung đầy đủ trong `cost_overview_page_test.dart` (`row_tap_opens_run`, `badge_equals_strip`, `narrow_footer_actions`, `narrow_loading_error_no_footer`), `program_list_page_test.dart` (`program_list_switch_back`), `cost_run_page_test.dart` (`wide_publish_error_toast`, `discard_link`, `narrow_more_menu_discard`, `narrow_old_frame_cases`), `cost_result_page_test.dart` (`dialog_loading`, `toast_only_when_published_flag`, `report_links_carry_period`), `costing_flow_test.dart` (`create_close_opens_draft`, `publish_narrow_lands_on_slip`, `discard_back_to_tab`, `blocker_action_routes`, `narrow_switch_to_programs`).
- **R7 (`list_ready_390` D4):** Đã mở ảnh `masterImage` vs `testImage`, xác nhận lệch duy nhất do thêm `WarehouseMobileSwitch` (D4). Đã chạy `--update-goldens` riêng cho `program_list_page_test.dart --plain-name "list_ready_390"` → PASS.
- **R8 (`cost_calc_table_test.dart`):** Đã tách thành `cost_calc_table_test.dart` (test `CostCalcTable` 10 cột + `showCostDetailSheet`), xoá `cost_run_detail_sheet_test.dart`.
- **R9 (Checkbox):** Đã tick **54/55** checkbox đã hoàn thành trong plan (chừa `Task 13 Step 4` cập nhật `PLAN.md` cho Claude sau review).
- **Kiểm cuối Lần 2:**
  - `dart analyze lib test`: **0 error, 0 warning** (28 info cũ ngoài phạm vi F8, 1 info cũ ở `inventory_subroute_page.dart:189`).
  - `dart run tool/check_feature_imports.dart`: **0 vi phạm mới** trong F8.
  - Bộ test Task 13 Step 3 (+ `inventory_core_sql_contract_test.dart`, gồm golden `t7f1`…`t7f8` không `--update-goldens`): **792 pass, 0 fail**.

## Review

**Lần 1 (Claude, 2026-12-15) — chưa đạt, giao lại.** Logic chính đúng: SQL Q2 (`blockers` khi BLOCKED, `cost_runs_todo`), route kết quả là anh em của `runs/:runId` (Q1c) với `CostPublished`, `onOpenRun` mọi trạng thái → `runs/<id>`, "Tiếp tục chốt kỳ" mở đúng lần tính, `CostRunPhase.loading`, câu lỗi mạng khi công bố. Ảnh `cost-overview__attention-1280` khớp sát. Còn các điểm sau:

| # | Điểm | Cần làm |
|---|---|---|
| R1 | Thiếu golden cho **21 ca** trong bảng "Ảnh": `cost-overview__{loading,method-sheet}-{390,1280}`, `cost-result__{loading,error}-{390,1280}`, `cost-result__not-published-1280`, `cost-run__{calculating,error,publish-error}-{390,1280}`, `cost-run__{compare-sheet,detail-sheet,publish-sheet,products-sheet}-390`. Thiếu cả ảnh thêm: `first-change-1280`, `ready-all-1280`, `cost-run__loading-{1280,390}`, `draft-mid-1280`, `more-menu-390`, `detail-1024`, `cost-result__from-list-1280`, `program-list__switch-390` | Thêm vào `t7f8_golden_test.dart`, chép vào `img/T7-F8/` |
| R2 | Đối chiếu ảnh mới có **6/50 cặp** | Mở **từng cặp**, ghi số đo px vào "Đối chiếu ảnh" |
| R3 | `flutter-cost-result__published-1280`: **không có toast** (proto có toast nền tối đầu trang "Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực"); **có một dải bóng xám dưới hộp** (y ≈ 640–670, rộng bằng hộp), proto không có; số điều chỉnh "+30.000 đ" / "−30.000 đ" nhạt hơn proto (`t7cp-n b`/tương đương: 20/30 w600–700, đo lại theo CSS của hộp kết quả); đỉnh hộp 209 so với proto 218; câu phụ xuống dòng "lực." (proto một dòng) — kiểm bề rộng cột chữ | Sửa từng điểm, đo lại |
| R4 | `flutter-cost-run__ready-390`: dòng phụ AppBar "8 sản phẩm · Thời điểm chốt 30/11/2026 · 23:59" bị cắt "…", proto xuống 2 dòng | Cho xuống dòng như proto (kiểm cả `published-390`, `draft-390`) |
| R5 | Dòng "Chốt kỳ 11/2026" đã công bố trên tab: proto "Công bố 01/12/2026 · 09:41", Flutter chỉ "Công bố 01/12/2026" | Đối chiếu `costing.js:34` + mẫu; sửa mẫu hoặc hàm |
| R6 | Thiếu test plan nêu tên: T6 `badge_equals_strip`, `row_tap_opens_run`; T7 `narrow_switch_to_programs`, `narrow_footer_actions`, `narrow_loading_error_no_footer`, `program_list_switch_back`; T8 `wide_publish_error_toast`, `discard_link`; T9 `narrow_more_menu_discard`, `narrow_old_frame_cases`; T10 `dialog_loading`, `toast_only_when_published_flag`, `report_links_carry_period`; T11 `create_close_opens_draft`, `publish_narrow_lands_on_slip`, `discard_back_to_tab`, `blocker_action_routes` (gộp tên được nhưng phải có `expect` cho từng hành vi) | Viết bổ sung |
| R7 | `program_list_page_test.dart: list_ready_390` lỗi golden do D4 (đổi có chủ đích) | Mở ảnh mới, đúng thì `--update-goldens` **riêng test đó**, ghi lý do |
| R8 | `cost_run_detail_sheet_test.dart` chưa đổi thành `cost_calc_table_test.dart` (Task 8 Files) | Đổi tên / tách theo widget mới |
| R9 | 55 checkbox trong plan chưa tick | Tick các bước đã làm |

Claude chạy lại bộ test Task 13 Step 3 (+ `inventory_core_sql_contract_test.dart`): **750 đạt, 1 lỗi** (`program_list_page_test.dart: list_ready_390`, R7) — khớp báo cáo. `tools/db_check.sh` người dùng chưa chạy.

**Lần 2 (Claude, 2026-12-15) — chưa đạt, giao lại.** R1, R3–R9 đã sửa: đủ 62 ảnh golden; hộp kết quả web có toast, hết dải bóng, số w700, câu phụ một dòng; dòng phụ AppBar iPhone xuống 2 dòng; giờ công bố trên tab; test bổ sung; `cost_calc_table_test.dart`; còn 1 checkbox (Task 13 Step 4 — Claude tick khi đóng). Báo cáo ghi "50/50 cặp đã đối chiếu" nhưng chỉ liệt kê khoảng 20 cặp; Claude mở thêm và thấy:

| # | Điểm | Cần làm |
|---|---|---|
| R10 | **Khung xương không hiện ở mọi ca tải iPhone**: `flutter-cost-overview__loading-390` (proto 3 khối 64), `flutter-cost-run__calculating-390` (proto khối 24 + 2 khối 96, câu "Có thể rời…" ngay dưới; Flutter trống, câu trôi xuống y≈333), `flutter-cost-result__loading-390` (proto 3 khối). Web (`calculating-1280`) thấy khung xương. Cùng lỗi có sẵn ở F7 (`img/T7-F7/flutter-stocktake-count__loading-390.png` trống) ⇒ `InventoryLoading` (`patterns/inventory_states.dart`, `VSkeleton` có hoạt ảnh độ mờ) không vẽ ra trong golden khổ hẹp | Tìm nguyên nhân (hoạt ảnh / màu / ràng buộc kích thước — xem vì sao web thấy còn iPhone không), sửa cho khung xương hiện như proto (khối `neutral200`). Sửa ở `patterns/` thì cập nhật golden loading F1–F7 bị đổi, **mở từng ảnh** trước khi cập nhật và liệt kê trong báo cáo |
| R11 | `flutter-cost-overview__loading-390`: thanh viên "Giá vốn \| Chương trình NCC" bị co giữa (nền trắng x≈64–326), proto dải trắng full ngang, viên căn trái x=16 (như `todo-390` đã đúng) | Dùng cùng khung thanh viên của ca ready |
| R12 | `flutter-cost-result__error-1280`: icon ô đỏ là "x trong tròn", proto "! trong tròn" (`icon('error')` của prototype); thử `VIcons.error` / icon cảnh báo tròn đúng hình. Toast `published-1280`: icon proto là tròn xanh đặc + ✓ trắng (`.t7-toast__icon` nền `primary`), Flutter là vòng viền | Sửa icon cho khớp |
| R13 | Đối chiếu ảnh chưa đủ | Mở **từng cặp** còn lại (đặc biệt mọi ca 390 tải / lỗi / sheet); ghi **từng cặp một dòng** (tên + "khớp" hoặc số đo lệch) vào "Đối chiếu ảnh" và mục 4 báo cáo |

Claude chạy lại bộ test Task 13 Step 3: **792 đạt, 0 lỗi** (khớp báo cáo).

**Lần 3 (Claude tự sửa theo yêu cầu người dùng, 2026-12-15) — ✅ đạt.**

- **R10 (nguyên nhân gốc):** `InventoryLoading` dùng `VSkeleton` (nền `surfaceAlt` = `neutral100`, độ mờ 0.4–0.8) nên trên nền canvas gần như không thấy; web không lỗi vì `CostRunWide` tự vẽ khối. Sửa `patterns/inventory_states.dart`: khối đặc `borderDefault` theo `ds.js:164, 467-468`, `t7.css:165` (rộng 100 %, cao / bo heading 24/4, card 96/12, row 64/12, search 44/12, text 13/4). Bỏ hoạt ảnh nhấp nháy (`t7-pulse` 1 → .45) — lệch có chủ đích, ảnh proto chụp ở khung đặc. Golden ca tải iPhone F1–F7 đổi theo, Claude mở từng ảnh: `hub`, `stock`, `stock-detail`, `cost-versions`, `supplier-compare`, `policy`, `threshold-single`, `receipt-header`, `stocktake-count` (đều `__loading-390`). Lộ thêm 2 lệch có sẵn, sửa luôn: `stock_policy_narrow.dart` khối tải theo `policy.js:132` (card + 3 row, trước là heading + 2 card); `receipt_header_narrow.dart` thêm lề 16 hai bên như proto.
- **R11:** `cost_overview_narrow.dart` ca tải / lỗi `Column(crossAxisAlignment: stretch)` — thanh viên full ngang, căn trái 16.
- **R12:** không sửa. DS không có icon "! trong tròn" (`VIcons.error` = `circleX`) — theo Global Constraints "thiếu tên → dừng, báo": **báo người dùng**. Icon toast là của `VToast` DS (đã dùng ở F4 / F7), không tự vẽ lại.
- **R13 + lệch thêm Claude thấy khi mở ảnh:** AppBar Chốt kỳ iPhone (`_CostRunMobileAppBar`) tiêu đề ở x≈52 → ô leading 56 + khe 16 (tiêu đề x = 72 như `VAppBar` / proto), đệm dọc 4 để dòng phụ 2 dòng vừa 72 (trước tràn 3 px); badge đầu trang Chốt kỳ web căn **đỉnh** (`t7.css:121` `.t7-badge` `align-self: flex-start`) qua cờ mới `InventoryFlowPage.headTrailingTop` (mặc định `false`, các màn F5 / F7 không đổi). Cặp Claude đã mở (proto ↔ flutter): `cost-overview__{todo,attention}-1280`, `cost-overview__{todo,loading,error,method-sheet}-390`, `cost-run__{ready,calculating,blocked,products-sheet}-390`, `cost-run__{blocked,calculating}-1280`, `cost-result__{published,error}-1280`, `cost-result__loading-390` — khớp, trừ lệch đã ghi ở Q12 (thanh trạng thái, đáy sheet theo vùng an toàn).
- **Kiểm:** `flutter test test/features/inventory` **1535 đạt, 0 lỗi** (rộng hơn phạm vi plan vì sửa widget dùng chung); golden `t7f1…t7f8` không cờ PASS; `dart analyze lib test` 0 error / warning; `check_feature_imports` chỉ còn vi phạm cũ `data/reports/reports_repository.dart:3` (có từ trước F8).
- **Còn lại cho người dùng:** chạy `tools/db_check.sh --no-reset inventory_costing` rồi `tools/db_check.sh` (Task 1).

## Ánh xạ phần tử → Flutter

### Web tab Giá trị kho (`valuation-web.js:36-80`, `t7.css:1101-1118, 1359-1374`)

| Phần tử prototype | Flutter | Số / token |
|---|---|---|
| `.t7vp1-todo` h2 + `em` | `Text.rich` "Cần bạn xử lý" + " n" | 14 w700 `textPrimary`, số `warning` lề 4 (`:1360`), cao dòng 1.55 |
| `.t7vp1-list` | Q5a lưới 2 cột | khe 12 (`:1361`); `.t7ca1-block` `grid-row: span 2` (`:1373`) |
| `.t7vp1-task` | `Container` viền bo 12 | đệm 14/16, khe 12 (`:1362`); `.t7rn-t` b 13/20 w600, small 12/18 `textSecondary` (`:1204-1206`) |
| `.t7hw-ic` / `--warn` | `InventoryIconBox` | 36, bo 8, icon 20 (`:546-547`) |
| `.t7ca-bl li` | dòng việc chặn | đệm 10/0, khe 10, kẻ đứt trên (`:1370`); b 13 w600, small 12 (`:1371`); icon 18 `warning` (`:1372`) |
| `.t7vl-head` | đầu thẻ | đệm 14/16, khe 16 (`:1113`); h2 18/26 w700 lề dưới 2 (`:1114`) |
| `.t7vl-pol` | dòng chính sách | 13 `textSecondary`, khe 6, icon 16, `b` w600 `textPrimary` (`:1106-1108`) |
| `.t7ca-acts` | `Row` nút | khe 8 (`:1369`) |
| `.t7sw-table.t7vl-table` | bảng thẻ (khuôn bảng F4 / F6 `.t7sw-*`) | ô đầu đệm trái 16 (`:1102`), cột đầu 40 % (`:1366`); `.t7vl-b` w600 20 (`:1103`); `.t7vl-s` 12/16 (`:1104`) |
| `.t7vl-prog` | thanh tiến độ | cột khe 4; thanh 140×6 bo 999 nền `neutral200`, đầy `info`; chữ 12 `textSecondary` (`:1109-1112`) |
| `.t7vl-more a` | `InventoryTextLink` + › | đệm 10/16; 13 w600 `textBrand`, icon 16 khe 4 (`:1115-1117`) |
| `.t7sd-center` | khối giữa thẻ (khuôn F4 `ReceiptCenterMessage` / F2) | `t7.css:684-686` |

### Web Chốt kỳ (`cost-run-web.js`, `t7.css:1175-1213, 1377-1426`)

| Phần tử | Flutter | Số / token |
|---|---|---|
| `.t7rn` khung + `.t7rn-crumb` + `h1` | `InventoryFlowPage` (F5) | như F5 / F7 (`:1175-1209`) |
| `.t7cr-sub` | `subtitle` | 13 `textSecondary`, lề trên 2 (`:1377`) |
| `.t7rn-foot` + câu giữa | `InventoryFlowFooter(leading, reason)` | câu co giãn canh phải 13 `textSecondary` (`:1379`), dính đáy (`:1426`) |
| `.t7cr1-strip` | `CostStrip` | viền bo 12, 4 cột, đệm 14/20, khe 2; nhãn 12 w600; số 20/30 w600; `.is-w` nền `background` (`:1382-1384`) |
| `.t7k-tool` + `seg` | hàng công cụ + `WarehouseSegmented` | như F1 / F7 (`hub-web.js:58`) |
| `.t7cr-t` | `CostProductTable` | đệm đầu / cuối 20, số phải; dòng `.is-chg` nền `background`; `.t7cr-adj` w600; `.t7cr-temp` `warning` (`:1379-1380`) |
| `.t7sw-foot` | chân thẻ | như F4 |
| `.t7cd-*` | `CostCalcTable` | `:1415-1424` (nhóm 11 hoa letter-spacing .02em, gạch 2 inset; ô 8; qm small 11) |
| `.t7cd1` | thẻ khởi động | rộng 560, lề trên 24, đệm 28/32, khe 12; h2 20 w700 lề trên 4; p 13 (`:1387-1388`); facts `auto 1fr auto` viền bo 10, đệm 10/14 (`:1389-1391`); `.t7cd1-m` 12, icon 16, lề dưới 8 (`:1392`) |
| `.t7cb3-w` | dải chặn | khe 12, đệm 14/18, viền bo 12, nền `warningBg` / `.is-ok` `surfaceBrand`; b 13 w600; ul hàng khe 24 lề trên 4 13 `textSecondary` (`:1394-1396`); `.t7cb3-dim` mờ .6 (`:1397`) |
| `.t7cp-*` | `InventoryDialogFrame` + thân | `:1399-1406, 1427` |
| `.t7cc-*` | `CostCompareDialog` | `:1408-1413` |

### Web Kết quả (`cost-result-web.js`, `t7.css:1427-1431`)

| Phần tử | Flutter | Số / token |
|---|---|---|
| `.t7cs-d` | `InventorySubroutePage(maxWidth: 560)` + `InventoryDialogFrame(footerStart: true)` | lề trên 56 (đo ảnh), chân canh trái (`:1427`) |
| `.t7cs-t` | `leading` ô icon + cột | khe 12; small 13 `textSecondary` khe 2 (`:1428`) |
| `.t7cs-dl` | `CostResultFacts` | 2 cột, đệm 9/0, kẻ đứt dưới; dt `textSecondary`; dd w600 phải (`:1429`) |
| `.t7rd-toast` | `showInventoryTopToast` | như F4 / F7 |

### iPhone Giá trị kho (`costing.js:138-175`, `t7.css:2067-2108, 2739-2743`)

| Phần tử | Flutter | Số / token |
|---|---|---|
| `.t7msw` | `WarehouseMobileSwitch` | Q7a |
| `.t7gv-tools` + `.t7gv-seg` | dải trắng + `InventoryCompactSegmented` | đệm 10/16/12, vạch dưới (`:2068`); seg `:2069-2072` |
| `.t7gv-task` | thẻ việc | đệm 16, bo 16, khe 4 (`:2074`); `.t7gv-th` lề dưới 8, › 20 (`:2075`); `.t7gv-tt` 20/26 w700; `.t7gv-ts` 13/18; `.t7gv-adj` lề trên 14 đệm trên 12 vạch, b 20 w700 (`:2076-2079`); thẻ cách 12 (`:2082`) |
| `.t7gv-note` / `.t7gv-hint` | câu ⓘ | 12/16, khe 8, lề 12/4/0 (hint 10/4/0), icon 16 (`:2080-2081, 2107-2108`) |
| `.t7gv-group` | `InventoryInsetGroup` | dòng ≥ 60, đệm 10/8/10/16, khe 10; tên 15/20 w600; phụ 13/18; số 15 w700; › 18 `textMuted` (`:2084-2091`) |
| `.t7gv-done` / `.t7gv-first` | thẻ trạng thái | đệm 28/16, bo 16; ✓ 32 `success`; b 16/22; span 13/18; ô 48 bo 14 `neutral150` icon 24 (`:2093-2101`) |
| `.t7gv-sec` / `.t7gv-all` | tiêu đề nhóm / nút chữ | 13/18 w700 lề 20/4/8; nút cao 44 13 w600 `textBrand` (`:2096-2098`) |
| `.t7gv-pol` | nút chính sách | đệm 14/12/14/16, bo 12; small 12/16 w600; b 15/20 w700; em 13/18; "Đổi" 13 w600 `textBrand` icon 16 (`:2100-2106`) |
| `.t7gv-bottom` | `ReceiptBottomBar` + `InventoryFooter` | đệm 12/16/vùng an toàn (`:2067`) |

### iPhone Chốt kỳ + sheet (`costing.js:260-376`, `t7.css:2115-2251`)

| Phần tử | Flutter | Số / token |
|---|---|---|
| `.t7crm-more` / `.t7cbm-more` | `InventoryMoreMenu` | 40, icon 22, lề phải 4 (`:2131`, `:2184`) |
| `.t7crm-hero` | `CostRunHero` | `:2149-2157` |
| `.t7crm-two` | ô đôi | `:2158-2162` |
| `.t7crm-sec` | tiêu đề nhóm | 13/18 w700 lề 20/4/8; span 12 w500 (`:2163-2164`) |
| `.t7crm-group` / `-links` / `-all` | `InventoryInsetGroup` | dòng ≥ 56 đệm 10/16; links ≥ 48 14 w500, icon 18; all 13 w600 `textBrand` (`:2133-2147, 2165-2167`) |
| `.t7cdm-steps` | `CostRunSteps` | `:2177-2182`; `.is-warn` `:2187-2188` |
| `.t7cdm-h` / `-p` / `-group` / `-m` | khối Lần tính mới | `:2168-2176, 2182-2183` |
| `.t7cbm-group` / `-act` / `-why` | việc chặn | indent 48 (`:2191`); nút viên 34 bo 17 (`:2186`); why 12/16 giữa (`:2185`) |
| `.t7pbm` / `.t7psm` / `.t7dtm` / `.t7pm` | `showInventoryCanvasSheet` + nhóm | `:2115-2129, 2198-2251` |
| `.t7kq` + `.t7kgm` | `InventorySlip` + ô đôi | F7 `.t7kq` + `:2253-2261` |

## Code prototype (chép nguyên văn)

### Web — tab Giá trị kho — `valuation-web.js:1-81`

```js
// Tab "Giá trị kho" của trang Kho web (≥ 1024) — chốt Impeccable Live 2026-12-02 lần 2 (PA1 "Việc cần làm lên đầu"; thay PA2 hai thẻ cùng ngày).
// iPhone giữ trang khu vực + costing.js / supplier.js. Web không còn trang "Giá vốn" riêng: các ca SCR-072 vẽ trong tab này
// (ca "Cần xử lý" chốt Live 2026-12-02 PA1 "Việc chặn lên dải": thẻ lớn "Chốt kỳ … đang bị chặn" liệt kê việc chặn kèm nút, chiếm 2 hàng của lưới).
//   Trên: "Cần bạn xử lý n" — lưới 2 cột thẻ việc (biểu tượng, tiêu đề + mô tả, nút phụ làm ngay):
//     Công bố giá vốn kỳ 11/2026 (→ Xem và công bố) · Ghi nhận chiết khấu đạt mốc (→ Ghi nhận).
//   Dưới: hai thẻ xếp chồng (cạnh nhau quá chật ở cột 1120) — "Giá vốn" (chính sách + nút phụ "Chốt kỳ 11/2026"; bảng Lần tính + phụ đề · Chênh lệch giá trị kho · Tình trạng · ›,
//     gồm lần chờ công bố và 3 lần đã công bố) | "Chương trình nhà cung cấp" (nút phụ "+ Tạo chương trình"; bảng Chương trình (NCC · loại) ·
//     Ưu đãi / tiến độ · Trạng thái · ›; chân "Xem tất cả n chương trình ›").
import { badge, button, esc, icon, skeleton } from './ds.js';
import { kho } from './hub-web.js';
import { blockerView, runStatus, runTitle, signedMoney } from './costing.js';
import { KIND_SHORT, PROGRAMS, STATUS, SUPPLIERS, formatProgramQuantity, programSummary } from './supplier.js';

// Lần tính mẫu (như costing.js ROWS).
const R = {
  ready: { kind: 'PERIOD_CLOSE', month: [2026, 11], status: 'READY_FOR_REVIEW', productCount: 8, valueAdjust: -30000 },
  blocked: { kind: 'PERIOD_CLOSE', month: [2026, 11], status: 'BLOCKED', blockerCount: 2, valueAdjust: null },
  stale: { kind: 'MID_PERIOD', month: [2026, 12], status: 'STALE', productCount: 3, valueAdjust: -42000 },
};
const DONE = [
  { kind: 'PERIOD_CLOSE', month: [2026, 10], status: 'PUBLISHED', publishedAt: '03/11/2026', valueAdjust: 118500 },
  { kind: 'MID_PERIOD', month: [2026, 10], status: 'PUBLISHED', publishedAt: '16/10/2026', valueAdjust: -26000 },
  { kind: 'PERIOD_CLOSE', month: [2026, 9], status: 'PUBLISHED', publishedAt: '02/10/2026', valueAdjust: 0 },
];
const BLOCKERS = [{ code: 'STOCKTAKE_OPEN' }, { code: 'LEDGER_MISMATCH', productCount: 1 }].map(blockerView);
/** Ca SCR-072 (costing.js OVERVIEW): runs, pending (có lần tính chờ công bố → không "Cập nhật giữa kỳ"), locked (đã công bố lần đầu → không "Đổi"). */
const CASES = {
  todo: { runs: [R.ready, ...DONE], pending: true, locked: true },
  done: { runs: [R.ready, ...DONE], pending: true, locked: true },
  attention: { runs: [R.blocked, R.stale, ...DONE], pending: false, locked: true },
  'todo-empty': { runs: DONE, pending: false, locked: true },
  // Vừa công bố Chốt kỳ 11/2026 (cost-result-web.js): kỳ đã chốt → không còn nút chốt kỳ (rà luồng 2026-12-06).
  published: { runs: [{ kind: 'PERIOD_CLOSE', month: [2026, 11], status: 'PUBLISHED', publishedAt: '01/12/2026 · 09:41', valueAdjust: -30000 }, ...DONE], pending: false, locked: true },
  first: { runs: [], pending: false, locked: false },
};
const plus = (l, opt = {}) => button(l, opt).replace(`<span>${l}</span>`, `${icon('plus')}<span>${l}</span>`);
const chev = `<td class="t7sw-chev">${icon('chevronRight')}</td>`;
const small = (l, v = 'secondary') => button(l, { variant: v, size: 'small' });
const progress = (p) => (p.kind === 'REBATE'
  ? `<span class="t7vl-prog"><i><b style="width:${Math.round(Math.min(1, p.progress / p.target) * 100)}%"></b></i><small class="t7-mono">${formatProgramQuantity(p.progress)} / ${formatProgramQuantity(p.target)} ${esc(p.uom)}</small></span>`
  : `<small class="t7vl-s">${esc(programSummary(p))}</small>`);
const task = (ic, tone, t, d, act) => `<div class="t7vp1-task"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span class="t7rn-t"><b>${esc(t)}</b><small>${esc(d)}</small></span>${act}</div>`;
const blockCard = (r) => `<div class="t7ca1-block"><header><span class="t7hw-ic t7hw-ic--warn">${icon('calendar')}</span><span class="t7rn-t"><b>${esc(runTitle(r.kind, r.month))} đang bị chặn</b><small>Xử lý ${BLOCKERS.length} việc dưới đây rồi chốt kỳ</small></span></header>
  <ul class="t7ca-bl">${BLOCKERS.map((b) => `<li><span class="t7ca-bi">${icon('alert')}</span><span><b>${esc(b.title)}</b>${b.detail ? `<small>${esc(b.detail)}</small>` : ''}</span>${b.action ? small(b.action) : ''}</li>`).join('')}</ul></div>`;

/** Tab Giá trị kho (chỉ chủ cửa hàng — khu valuation ownerOnly). state = ca SCR-072: todo | done | attention | todo-empty | first | loading | denied | error. */
export function webValuationPage(state = 'todo') {
  let over = {};
  const wrap = (inner) => kho('loaded', 'valuation', true, inner, over);
  const head = (acts) => `<header class="t7vl-head"><div><h2>Giá vốn</h2><span class="t7vl-pol">${icon('info')}Chính sách: <b>Bình quân liên hoàn</b>${acts.change ? ' · <a class="t7hw-link">Đổi</a>' : ''}</span></div><span class="t7ca-acts">${acts.mid ? button('Cập nhật giữa kỳ', { variant: 'tertiary' }) : ''}${acts.close ? button(acts.close, { variant: 'secondary' }) : ''}</span></header>`;
  const center = (ic, tone, t, d, act = '') => `<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`;
  const live = [...PROGRAMS.filter((p) => p.status === 'REACHED'), ...PROGRAMS.filter((p) => p.status === 'ACTIVE')];
  const reached = PROGRAMS.find((p) => p.status === 'REACHED');
  const progRows = live.map((p) => `<tr><td><b class="t7vl-b">${esc(p.name)}</b><small class="t7vl-s">${esc(SUPPLIERS[p.sup])} · ${KIND_SHORT[p.kind]}</small></td><td>${progress(p)}</td><td>${badge(STATUS[p.status][0], { tone: STATUS[p.status][1] })}</td>${chev}</tr>`).join('');
  const prog = `<section class="t7hw-card"><header class="t7vl-head"><div><h2>Chương trình nhà cung cấp</h2><span class="t7vl-pol">${live.length} đang chạy hoặc đạt mốc</span></div>${plus('Tạo chương trình', { variant: 'secondary' })}</header>
    <table class="t7sw-table t7sw-table--click t7vl-table"><thead><tr><th>Chương trình</th><th>Ưu đãi / tiến độ</th><th>Trạng thái</th><th></th></tr></thead><tbody>${progRows}</tbody></table>
    <footer class="t7vl-more"><a>Xem tất cả ${PROGRAMS.length} chương trình ${icon('chevronRight')}</a></footer></section>`;
  const reachedTask = task('coins', 'warn', 'Ghi nhận chiết khấu đạt mốc', `${reached.name} · ${formatProgramQuantity(reached.progress)} / ${formatProgramQuantity(reached.target)} ${reached.uom}, ${reached.pct}%`, small('Ghi nhận'));
  const page = (tasks, cost, listCls = '') => wrap(`${tasks.length ? `<section class="t7vp1-todo"><h2>Cần bạn xử lý <em>${tasks.length}</em></h2><div class="t7vp1-list${listCls}">${tasks.join('')}</div></section>` : ''}<div class="t7vp1-2">${cost}${prog}</div>`);

  if (state === 'loading') return wrap(`<section class="t7hw-card">${head({})}${skeleton(56, { radius: 0 }).repeat(3)}</section>`);
  if (state === 'error') return wrap(`<section class="t7hw-card">${center('error', 'danger', 'Không tải được dữ liệu giá vốn', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))}</section>`);

  const d = CASES[state] || CASES.todo;
  const tasks = [];
  const ready = d.runs.find((r) => r.status === 'READY_FOR_REVIEW');
  const blocked = d.runs.find((r) => r.status === 'BLOCKED');
  const stale = d.runs.find((r) => r.status === 'STALE');
  if (blocked) tasks.push(blockCard(blocked));
  if (ready) tasks.push(task('calendar', '', `Công bố giá vốn kỳ ${runTitle(ready.kind, ready.month).replace('Chốt kỳ ', '')}`, `${ready.productCount} sản phẩm · chênh lệch ${signedMoney(ready.valueAdjust)}`, small('Xem và công bố')));
  if (stale) tasks.push(task('refresh', 'warn', `${runTitle(stale.kind, stale.month)} cần tính lại`, `${stale.productCount} sản phẩm · dữ liệu đã đổi sau lần tính`, small('Mở lần tính')));
  tasks.push(reachedTask);
  // Nút chốt kỳ (rà luồng 2026-12-06): kỳ 11/2026 đang có lần tính chưa công bố → mở lần tính đó; đã công bố → ẩn.
  const run11 = d.runs.find((r) => r.kind === 'PERIOD_CLOSE' && r.month[0] === 2026 && r.month[1] === 11);
  const acts = { mid: !d.pending, close: !run11 ? 'Chốt kỳ 11/2026' : run11.status === 'PUBLISHED' ? '' : 'Tiếp tục chốt kỳ 11/2026', change: !d.locked };
  over = { valuation: tasks.length };
  let table;
  if (!d.runs.length) table = center('coins', '', 'Không có công việc giá vốn', 'Chưa có phạm vi cần cập nhật hoặc chốt kỳ.');
  else table = `<table class="t7sw-table t7sw-table--click t7vl-table"><thead><tr><th>Lần tính</th><th class="is-num">Chênh lệch giá trị kho</th><th>Tình trạng</th><th></th></tr></thead><tbody>${d.runs.map((r) => { const m = runStatus(r); return `<tr><td><b class="t7vl-b">${esc(runTitle(r.kind, r.month))}</b><small class="t7vl-s">${esc(m.subtitle)}</small></td><td class="is-num"><span class="t7-mono">${r.valueAdjust != null ? esc(signedMoney(r.valueAdjust)) : '—'}</span></td><td>${badge(m.label, { tone: m.tone })}</td>${chev}</tr>`; }).join('')}</tbody></table>`;
  return page(tasks, `<section class="t7hw-card">${head(acts)}${table}</section>`, blocked ? ' t7ca1-list' : '');
}
```

### Web — Chốt kỳ + hộp Công bố / Đối chiếu — `cost-run-web.js:1-117`

```js
// SCR-074 Chốt kỳ / cập nhật giá vốn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Dải 4 số + bảng sản phẩm"). iPhone giữ costing.js.
// Trang toàn màn "‹ Kho · Giá trị kho" (khung t7rn như luồng nhận hàng / kiểm kê), xong quay về tab Giá trị kho.
// Đầu: tiêu đề "Chốt kỳ 11/2026" + dòng "8 sản phẩm · Thời điểm chốt … · Bình quân liên hoàn" | badge tình trạng (bỏ cột phụ "Tóm tắt" và khối "Phương pháp").
// Sẵn sàng: dải 4 số (Giá trị tồn cuối · Giá vốn xuất | nền nhạt: Ghi khi công bố · giá vốn xuất / giá trị tồn); thẻ bảng — nhóm nút viên Có điều chỉnh · Tất cả |
//   (chốt lần 2, Live 2026-12-02 PA2 "Chi tiết tính ngay trong thẻ") nhóm nút viên Tóm tắt · Chi tiết tính đứng đầu; nút chữ "Đối chiếu Bình quân cuối kỳ" (mở hộp); bảng Sản phẩm · Giá vốn cũ ("Giá tạm" vàng) · Giá vốn mới · Tồn cuối · Chênh lệch
//   (dòng có điều chỉnh nền nhạt; còn lại badge "Không đổi"); chân thẻ "n sản phẩm còn lại giữ giá vốn".
// Chân trang: "Bỏ lần tính" chữ đỏ trái · câu nhắc · nút chính ("Công bố giá vốn" / "Tính lại" / "Tính giá vốn").
import { badge, button, esc, icon, skeleton, toast } from './ds.js';
import { seg } from './hub-web.js';
import { RUN_LINES, TOTALS, blockerView, moneyWithSpace, signedMoney, unitOrTemp } from './costing.js';

const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Giá trị kho</a>`;
const TITLE = 'Chốt kỳ 11/2026';
const SUB = `${RUN_LINES.length} sản phẩm · Thời điểm chốt 30/11/2026 · 23:59 · Bình quân liên hoàn`;
const changed = RUN_LINES.filter((l) => l.lineAdjust !== 0);
const discard = '<a class="t7hw-link t7ln-del t7cn-cancel">Bỏ lần tính</a>';
const flow = (tag, body, foot, sub = SUB) => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--wide"><header class="t7rn-head"><div>${crumb}<h1>${esc(TITLE)}</h1>${sub ? `<p class="t7cr-sub">${esc(sub)}</p>` : ''}</div>${tag}</header>${body}</div>${foot ? `<footer class="t7rn-foot">${foot}</footer>` : ''}</div>`;
const card = (inner, cls = '') => `<section class="t7hw-card${cls}">${inner}</section>`;
const center = (ic, tone, t, d, act = '') => card(`<div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b><p>${esc(d)}</p>${act}</div>`);
const adjCell = (l) => (l.lineAdjust !== 0 ? `<span class="t7-mono t7cr-adj">${esc(signedMoney(l.lineAdjust))}</span>` : badge('Không đổi', { small: true }));
const prodRows = (rows) => rows.map((l) => `<tr class="${l.lineAdjust !== 0 ? 'is-chg' : ''}"><td><b class="t7vl-b">${esc(l.name)}</b><small class="t7vl-s">${esc(l.code)}</small></td>
  <td class="is-num"><span class="t7-mono${l.oldOfficial == null ? ' t7cr-temp' : ''}">${esc(unitOrTemp(l.oldOfficial, l.uom))}</span></td><td class="is-num"><span class="t7-mono">${esc(`${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</span></td>
  <td class="is-num t7-mono">${l.closingQty} ${esc(l.uom)}</td><td class="is-num">${adjCell(l)}</td></tr>`).join('');

/** Thân ca Sẵn sàng (dùng lại làm nền cho hộp Công bố / Đối chiếu / Chi tiết tính). */
function readyBody(view = 'summary', published = false) {
  const w = published ? 'Đã ghi' : 'Ghi khi công bố';
  const strip = `<div class="t7cr1-strip"><div><span>Giá trị tồn cuối</span><b class="t7-mono">${esc(moneyWithSpace(TOTALS.closingValue))}</b></div><div><span>Giá vốn xuất</span><b class="t7-mono">${esc(moneyWithSpace(TOTALS.cogsValue))}</b></div>
    <div class="is-w"><span>${w} · giá vốn xuất</span><b class="t7-mono">${esc(signedMoney(TOTALS.cogsAdjust))}</b></div><div class="is-w"><span>${w} · giá trị tồn</span><b class="t7-mono">${esc(signedMoney(TOTALS.valueAdjust))}</b></div></div>`;
  const detail = view === 'detail';
  const views = seg([['Tóm tắt', null, !detail], ['Chi tiết tính', null, detail]]);
  const tool = `<div class="t7k-tool"><div class="t7sl-left">${views}${detail ? '' : seg([['Có điều chỉnh', changed.length, true], ['Tất cả', RUN_LINES.length]])}</div>${button('Đối chiếu Bình quân cuối kỳ', { variant: 'tertiary' })}</div>`;
  const body = detail
    ? `${detailTable()}<footer class="t7sw-foot t7cd-ff"><div class="t7cd-bal">${badge('Kiểm cân bằng: Khớp', { tone: 'success' })}<span>Tồn đầu + Nhập − Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối</span></div></footer>`
    : `<table class="t7sw-table t7vl-table t7cr-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Giá vốn cũ</th><th class="is-num">Giá vốn mới</th><th class="is-num">Tồn cuối</th><th class="is-num">Chênh lệch</th></tr></thead><tbody>${prodRows(changed)}</tbody></table>
    <footer class="t7sw-foot">${RUN_LINES.length - changed.length} sản phẩm còn lại giữ giá vốn, không tạo điều chỉnh</footer>`;
  return `<div class="t7cr1">${strip}${card(`${tool}${body}`)}</div>`;
}

/** Bảng "Chi tiết tính" (chốt Live 2026-12-02 PA2 — thay hộp): 10 cột, nhóm tiêu đề Đầu vào (Tồn đầu · Nhập · CK NCC) | Đầu ra (Xuất bán · Hao hụt · Tồn cuối)
 *  | Đơn giá (Liên hoàn · Cuối kỳ) | Điều chỉnh; ô số lượng + tiền xám dưới; dòng Tổng đậm. Số lượng lẻ in dấu chấm như Flutter (toStringAsFixed). */
function detailTable() {
  const total = (f) => RUN_LINES.reduce((a, l) => a + f(l), 0);
  const m = (v) => esc(moneyWithSpace(v));
  const fq = (q) => (Number.isInteger(q) ? String(q) : q.toFixed(2));
  const sale = (l) => l.saleValueRecorded + l.cogsTrueUp; const loss = (l) => l.lossValueRecorded + l.lossTrueUp;
  const qm = (q, v) => `<span class="t7cd-qm"><span class="t7-mono">${fq(q)}</span><small class="t7-mono">${m(v)}</small></span>`;
  const rows = RUN_LINES.map((l) => `<tr><td><b>${esc(l.name)}</b><small>${esc(l.uom)}</small></td><td class="is-num">${qm(l.openingQty, l.openingValue)}</td><td class="is-num">${qm(l.inboundQty, l.inboundValue)}</td><td class="is-num t7-mono">${m(l.rebateValue)}</td>
    <td class="is-num">${qm(l.saleQty, sale(l))}</td><td class="is-num">${qm(l.lossQty, loss(l))}</td><td class="is-num">${qm(l.closingQty, l.closingValueAfter)}</td><td class="is-num t7-mono">${m(l.movingAvgEnd)}</td><td class="is-num t7-mono">${l.periodicAvg != null ? m(l.periodicAvg) : '—'}</td><td class="is-num t7-mono">${esc(signedMoney(l.lineAdjust))}</td></tr>`).join('');
  const tot = `<tr><td>Tổng</td><td class="is-num t7-mono">${m(total((l) => l.openingValue))}</td><td class="is-num t7-mono">${m(total((l) => l.inboundValue))}</td><td class="is-num t7-mono">${m(total((l) => l.rebateValue))}</td><td class="is-num t7-mono">${m(TOTALS.cogsValue)}</td><td class="is-num t7-mono">${m(total(loss))}</td><td class="is-num t7-mono">${m(TOTALS.closingValue)}</td><td>—</td><td>—</td><td class="is-num t7-mono">${esc(signedMoney(total((l) => l.lineAdjust)))}</td></tr>`;
  return `<div class="t7cd-scroll"><table class="t7cd-t"><thead><tr class="t7cd-grp"><th></th><th colspan="3">Đầu vào</th><th colspan="3">Đầu ra</th><th colspan="2">Đơn giá</th><th></th></tr>
    <tr><th>Sản phẩm</th><th class="is-num">Tồn đầu</th><th class="is-num">Nhập</th><th class="is-num">CK NCC</th><th class="is-num">Xuất bán</th><th class="is-num">Hao hụt</th><th class="is-num">Tồn cuối</th><th class="is-num">Liên hoàn</th><th class="is-num">Cuối kỳ</th><th class="is-num">Điều chỉnh</th></tr></thead>
    <tbody>${rows}</tbody><tfoot>${tot}</tfoot></table></div>`;
}

/** state: ready | detail (Chi tiết tính trong thẻ) | publish-error | published | draft | calculating | blocked | blocked-cleared | stale | superseded | error. Trả { page, overlay }. */
export function webCostRunPage(state) {
  const out = (page, overlay = '') => ({ page, overlay });
  if (state === 'error') return out(flow('', center('error', 'danger', 'Không tải được lần tính giá vốn', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' })), '', ''));
  if (state === 'draft') {
    // Lần tính mới (chốt Live 2026-12-02 PA1 "Thẻ khởi động giữa trang"): thẻ 560 — biểu tượng, "Tính giá vốn kỳ 11/2026" + câu; 3 ô Kỳ · Phạm vi · Thời điểm chốt;
    // dòng ⓘ phương pháp; nút chính "Tính giá vốn" trong thẻ; không chân trang.
    const body = `<section class="t7hw-card t7cd1"><span class="t7hw-ic">${icon('calendar')}</span><h2>Tính giá vốn kỳ 11/2026</h2><p>Hệ thống tính giá vốn cho ${RUN_LINES.length} sản phẩm đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.</p>
      <div class="t7cd1-facts"><div><span>Kỳ</span><b class="t7-mono">11/2026</b></div><div><span>Phạm vi</span><b>Toàn bộ sản phẩm</b></div><div><span>Thời điểm chốt</span><b class="t7-mono">30/11/2026 · 23:59</b></div></div>
      <p class="t7cd1-m">${icon('info')}<span><b>Bình quân liên hoàn</b> — giá vốn tính lại sau mỗi lần nhập. Theo chính sách của cửa hàng.</span></p>${button('Tính giá vốn', { full: true })}</section>`;
    return out(flow('', body, '', ''));
  }
  if (state === 'calculating') {
    const body = `<div class="t7cr1">${skeleton(84, { radius: 12 })}${card(`<div class="t7k-tool">${skeleton(36, { radius: 8, w: '280px' })}</div>${skeleton(56, { radius: 0 }).repeat(4)}`)}</div>`;
    return out(flow(badge('Đang tính', { tone: 'info' }), body, `<span></span><span>Có thể rời màn hình. Kết quả được lưu trong cùng lần tính.</span>${button('Công bố giá vốn', { disabled: true })}`));
  }
  if (state === 'blocked' || state === 'blocked-cleared') {
    // Bị chặn (chốt Live 2026-12-02 PA3 "Giữ khung ca Sẵn sàng"): dải cảnh báo vàng trên cùng — tiêu đề + việc chặn trên một hàng (link hành động / "Liên hệ hỗ trợ");
    // dải 4 số và thẻ bảng mờ "—" / "Chưa có kết quả" để thấy trang chờ gì. Đã gỡ chặn: dải xanh nhạt "Đã xử lý hết việc chặn — tính lại để có kết quả mới".
    const blockers = state === 'blocked' ? [{ code: 'STOCKTAKE_OPEN' }, { code: 'LEDGER_MISMATCH', productCount: 1 }].map(blockerView) : [];
    const warn = blockers.length
      ? `<div class="t7cb3-w"><span class="t7hw-ic t7hw-ic--warn">${icon('alert')}</span><div><b>Chưa công bố được — xử lý ${blockers.length} việc rồi tính lại</b><ul>${blockers.map((b) => `<li>${esc(b.title)}${b.action ? ` · <a class="t7hw-link">${esc(b.action)}</a>` : ' · <span>Liên hệ hỗ trợ</span>'}</li>`).join('')}</ul></div></div>`
      : `<div class="t7cb3-w is-ok"><span class="t7hw-ic">${icon('check')}</span><div><b>Đã xử lý hết việc chặn</b><ul><li>Tính lại để có kết quả mới.</li></ul></div></div>`;
    const strip = `<div class="t7cr1-strip t7cb3-dim">${['Giá trị tồn cuối', 'Giá vốn xuất', 'Ghi khi công bố · giá vốn xuất', 'Ghi khi công bố · giá trị tồn'].map((k, n) => `<div class="${n > 1 ? 'is-w' : ''}"><span>${k}</span><b class="t7-mono">—</b></div>`).join('')}</div>`;
    const empty = `<section class="t7hw-card t7cb3-dim"><div class="t7sd-center"><span class="t7hw-ic">${icon('coins')}</span><b>Chưa có kết quả</b><p>Kết quả theo sản phẩm hiện ở đây sau khi tính lại thành công.</p></div></section>`;
    return out(flow(badge(blockers.length ? 'Cần xử lý' : 'Chờ tính lại', { tone: blockers.length ? 'warning' : 'info' }), `<div class="t7cr1">${warn}${strip}${empty}</div>`, `${discard}<span>${blockers.length ? `Còn ${blockers.length} việc chặn` : ''}</span>${button('Tính lại')}`));
  }
  if (state === 'stale') return out(flow(badge('Cần tính lại', { tone: 'warning' }), center('refresh', 'warn', 'Dữ liệu đầu vào đã thay đổi', 'Kết quả cũ được giữ để truy vết nhưng không còn đủ điều kiện công bố.', button('Tạo lần tính kế tiếp')), ''));
  if (state === 'superseded') return out(flow(badge('Đã được thay', { tone: 'neutral' }), center('info', '', 'Lần tính đã được thay', 'Lần tính này đã bị bỏ hoặc thay bằng lần tính kế tiếp.', button('Về Giá trị kho', { variant: 'secondary' })), ''));
  // Đã công bố (rà luồng 2026-12-06): mở từ dòng "Đã công bố" của tab Giá trị kho / hộp Lịch sử giá vốn — chỉ đọc, cùng khung ca Sẵn sàng; dòng phụ có giờ công bố, không chân trang.
  if (state === 'published') return out(flow(badge('Đã công bố', { tone: 'success' }), readyBody('summary', true), '', `${SUB} · Công bố 01/12/2026 · 09:41`));
  const page = flow(badge('Sẵn sàng công bố', { tone: 'success' }), readyBody(state === 'detail' ? 'detail' : 'summary'), `${discard}<span>Chỉ ghi phần chênh lệch; chứng từ lịch sử không bị sửa.</span>${button('Công bố giá vốn')}`);
  const overlay = state === 'publish-error' ? toast('danger', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', '', { bottom: 88 }) : '';
  return out(page, overlay);
}

/** Hộp "Công bố giá vốn?" web (chốt Live 2026-12-02 PA2 "Hộp 560 có danh sách sản phẩm"): tiêu đề "Công bố giá vốn kỳ 11/2026?" + ×; câu; 2 ô số điều chỉnh
 *  (Giá vốn xuất · Giá trị tồn); "n sản phẩm đổi giá vốn · m giữ nguyên" + danh sách (tên, cũ → mới, chênh lệch) để kiểm lần cuối; chân Quay lại | Công bố giá vốn. */
export function webCostPublishDialog() {
  const list = `<ul class="t7cp-l">${changed.map((l) => `<li><span><b>${esc(l.name)}</b><small class="t7-mono">${esc(unitOrTemp(l.oldOfficial, l.uom))} → ${esc(`${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</small></span><b class="t7-mono">${esc(signedMoney(l.lineAdjust))}</b></li>`).join('')}</ul>`;
  const nums = `<div class="t7cp-n"><div><span>Giá vốn xuất</span><b class="t7-mono">${esc(signedMoney(TOTALS.cogsAdjust))}</b></div><div><span>Giá trị tồn</span><b class="t7-mono">${esc(signedMoney(TOTALS.valueAdjust))}</b></div></div>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d" style="width:560px" role="dialog" aria-modal="true" aria-label="Công bố giá vốn kỳ 11/2026?">
    <header class="t7cp-h"><h2>Công bố giá vốn kỳ 11/2026?</h2><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7cp-b"><p>Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.</p>${nums}<span class="t7cp-cap">${changed.length} sản phẩm đổi giá vốn · ${RUN_LINES.length - changed.length} giữ nguyên</span>${list}</div>
    <footer>${button('Quay lại', { variant: 'secondary' })}${button('Công bố giá vốn')}</footer></section></div>`;
}

/** Hộp "Đối chiếu theo Bình quân cuối kỳ" web (chốt Live 2026-12-02 PA2, 720): câu ⓘ "Chỉ để đối chiếu…"; bảng tổng Giá trị tồn cuối · Giá vốn xuất ×
 *  Bình quân liên hoàn (Đang dùng) · Bình quân cuối kỳ · Chênh lệch; "Đơn giá theo sản phẩm" — 8 dòng Liên hoàn · Cuối kỳ · Chênh lệch/đvt; chân "Đóng". */
export function webCostCompareDialog() {
  const total = (f) => RUN_LINES.reduce((s, l) => s + f(l), 0);
  const alt = { closing: total((l) => l.closingQty * (l.periodicAvg ?? 0)), cogs: total((l) => l.saleQty * (l.periodicAvg ?? 0)) };
  const sums = [['Giá trị tồn cuối', TOTALS.closingValue, alt.closing], ['Giá vốn xuất', TOTALS.cogsValue, alt.cogs]];
  const sumTable = `<table class="t7cc-t"><thead><tr><th></th><th class="is-num">Bình quân liên hoàn ${badge('Đang dùng', { tone: 'success', small: true })}</th><th class="is-num">Bình quân cuối kỳ</th><th class="is-num">Chênh lệch</th></tr></thead>
    <tbody>${sums.map(([k, a, b]) => `<tr><td>${k}</td><td class="is-num t7-mono"><b>${esc(moneyWithSpace(a))}</b></td><td class="is-num t7-mono">${esc(moneyWithSpace(b))}</td><td class="is-num t7-mono">${esc(signedMoney(b - a))}</td></tr>`).join('')}</tbody></table>`;
  const rows = RUN_LINES.map((l) => { const d = l.periodicAvg != null ? l.periodicAvg - l.movingAvgEnd : null; return `<tr><td><b>${esc(l.name)}</b></td><td class="is-num t7-mono">${esc(moneyWithSpace(l.movingAvgEnd))}/${esc(l.uom)}</td><td class="is-num t7-mono">${l.periodicAvg != null ? `${esc(moneyWithSpace(l.periodicAvg))}/${esc(l.uom)}` : '—'}</td><td class="is-num t7-mono">${d == null ? '—' : esc(signedMoney(d))}</td></tr>`; }).join('');
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d" style="width:720px" role="dialog" aria-modal="true" aria-label="Đối chiếu theo Bình quân cuối kỳ">
    <header class="t7cp-h"><h2>Đối chiếu theo Bình quân cuối kỳ</h2><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t7cp-b t7cc-b"><p class="t7cc-note">${icon('info')}Chỉ để đối chiếu; không dùng để công bố. Giá vốn công bố theo chính sách của cửa hàng.</p>${sumTable}
      <span class="t7cp-cap">Đơn giá theo sản phẩm</span><table class="t7cc-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Liên hoàn</th><th class="is-num">Cuối kỳ</th><th class="is-num">Chênh lệch</th></tr></thead><tbody>${rows}</tbody></table></div>
    <footer>${button('Đóng', { variant: 'secondary' })}</footer></section></div>`;
}
```

### Web — Kết quả (toast + hộp 560) — `cost-result-web.js:1-29`

```js
// SCR-077 Kết quả công bố giá vốn — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Toast + hộp 560", cùng kiểu phiếu nhận / biên bản kiểm kê). iPhone giữ costing.js.
// Web không có trang kết quả (quy tắc 2026-12-02): công bố xong về tab Giá trị kho — dòng "Chốt kỳ 11/2026 · Đã công bố" lên đầu bảng Giá vốn — toast giữa phía trên,
// mở sẵn hộp 560: ✓ "Đã công bố giá vốn 11/2026" + câu; 2 ô số điều chỉnh (Giá vốn xuất · Giá trị tồn); Kỳ ghi nhận · Phương pháp · Sản phẩm có giá vốn mới · Công bố lúc;
// chân Xem báo cáo lãi gộp | Xem báo cáo tồn (nút chữ) · Đóng. Chưa công bố: hộp vàng chỉ Kỳ ghi nhận; tải / không quyền / lỗi: nội dung trong hộp.
import { badge, button, esc, icon, skeleton } from './ds.js';
import { TOTALS, signedMoney } from './costing.js';
import { webValuationPage } from './valuation-web.js';

const toastHtml = (tone, msg) => `<div class="t7-toast t7-toast--${tone} t7rd-toast" role="status"><span class="t7-toast__icon">${icon(tone === 'success' ? 'check' : 'alert')}</span><span class="t7-toast__msg">${esc(msg)}</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
const dl = (rows) => `<dl class="t7cs-dl">${rows.map(([k, v, mono]) => `<dt>${esc(k)}</dt><dd${mono ? ' class="t7-mono"' : ''}>${esc(v)}</dd>`).join('')}</dl>`;
const dialog = ({ ic = 'check', tone = '', title, sub = '', body, foot }) => `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:560px" role="dialog" aria-modal="true" aria-label="${esc(title)}">
  <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span><h2>${esc(title)}</h2>${sub ? `<small>${esc(sub)}</small>` : ''}</span></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
  ${body ? `<div class="t7cp-b">${body}</div>` : ''}<footer>${foot}</footer></section></div>`;
const close = `<span class="t7-grow"></span>${button('Đóng')}`;

/** state: published | not-published | loading | denied | error → { page, overlay } */
export function webCostResult(state) {
  if (state === 'published') {
    const page = webValuationPage('published');
    const nums = `<div class="t7cp-n"><div><span>Điều chỉnh giá vốn xuất</span><b class="t7-mono">${esc(signedMoney(TOTALS.cogsAdjust))}</b></div><div><span>Điều chỉnh giá trị tồn</span><b class="t7-mono">${esc(signedMoney(TOTALS.valueAdjust))}</b></div></div>`;
    const body = `${nums}${dl([['Kỳ ghi nhận', '11/2026', true], ['Phương pháp', 'Bình quân liên hoàn'], ['Sản phẩm có giá vốn mới', '7', true], ['Công bố lúc', '01/12/2026 · 09:41', true]])}`;
    const foot = `${button('Xem báo cáo lãi gộp', { variant: 'tertiary' })}${button('Xem báo cáo tồn', { variant: 'tertiary' })}${close}`;
    return { page, overlay: dialog({ title: 'Đã công bố giá vốn 11/2026', sub: 'Phần chênh lệch đã được ghi; giá vốn chính thức mới đã có hiệu lực.', body, foot }) + toastHtml('success', 'Đã công bố giá vốn 11/2026 · giá vốn mới đã có hiệu lực') };
  }
  const page = webValuationPage('todo');
  if (state === 'not-published') return { page, overlay: dialog({ ic: 'alert', tone: 'warn', title: 'Chưa công bố giá vốn', sub: 'Không có điều chỉnh hoặc phiên bản giá vốn mới.', body: dl([['Kỳ ghi nhận', '11/2026', true]]), foot: close }) };
  if (state === 'loading') return { page, overlay: dialog({ ic: 'coins', title: 'Kết quả công bố giá vốn', body: `${skeleton(76, { radius: 10 })}${skeleton(18, { radius: 4, w: '70%' })}${skeleton(18, { radius: 4, w: '55%' })}`, foot: close }) };
  return { page, overlay: dialog({ ic: 'error', tone: 'danger', title: 'Không tải được kết quả công bố giá vốn', sub: 'Kiểm tra kết nối rồi thử lại.', foot: `<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}${button('Thử lại')}` }) };
}
```

### Hàm thuần + dữ liệu mẫu — `costing.js:12-103`

```js
// ---------------------------------------------------------------- hàm thuần (costing_rules.dart)
const pad2 = (n) => String(n).padStart(2, '0');
/** MoneyFormatter.formatMinorPlain: nhóm 3 bằng dấu chấm, âm → "-". */
export const groupPlain = (v) => `${v < 0 ? '-' : ''}${String(Math.abs(Math.round(v))).replace(/\B(?=(\d{3})+(?!\d))/g, '.')}`;
/** periodLabel: "MM/yyyy". month = [năm, tháng]. */
export const periodLabel = ([y, m]) => `${pad2(m)}/${y}`;
/** runTitle */
export const runTitle = (kind, month) => (kind === 'PERIOD_CLOSE' ? `Chốt kỳ ${periodLabel(month)}` : `Cập nhật giá vốn ${periodLabel(month)}`);
/** signedMoney: 0 → "0 đ"; dương "+1.234 đ"; âm "−1.234 đ" (U+2212). */
export const signedMoney = (v) => (v === 0 ? '0 đ' : `${v > 0 ? '+' : '−'}${groupPlain(Math.abs(v))} đ`);
/** moneyWithSpace: "1.234 đ" / "−1.234 đ". */
export const moneyWithSpace = (v) => `${v < 0 ? '−' : ''}${groupPlain(Math.abs(v))} đ`;
/** formatUnitCostOrTemp */
export const unitOrTemp = (u, uom) => (u == null ? 'Giá tạm' : `${moneyWithSpace(Math.round(u))}/${uom}`);
/** methodCopy → [nhãn, câu]. */
export const methodCopy = (m) => (m === 'PERIODIC'
  ? ['Bình quân cuối kỳ', 'giá vốn mỗi sản phẩm là giá trung bình của tồn đầu kỳ và hàng nhập cả kỳ.']
  : ['Bình quân liên hoàn', 'giá vốn tính lại sau mỗi lần nhập.']);
/** runStatus(CostRunRow) → { label, tone, subtitle }. */
export function runStatus(r) {
  switch (r.status) {
    case 'READY_FOR_REVIEW': return { label: 'Sẵn sàng công bố', tone: 'success', subtitle: `${r.productCount} sản phẩm · đã tính, chờ công bố` };
    case 'PUBLISHED': return { label: 'Đã công bố', tone: 'success', subtitle: r.publishedAt ? `Công bố ${r.publishedAt}` : 'Đã công bố' };
    case 'STALE': return { label: 'Cần tính lại', tone: 'warning', subtitle: `${r.productCount} sản phẩm · dữ liệu đã đổi` };
    default: return { label: 'Cần xử lý', tone: 'warning', subtitle: `${r.blockerCount} việc cần xử lý` };
  }
}
/** blockerView(CostBlocker) → { title, detail, action }. */
export function blockerView(b) {
  const p = b.period ? periodLabel(b.period) : '';
  switch (b.code) {
    case 'PREVIOUS_PERIOD_OPEN': return { title: `Kỳ ${p} chưa chốt`, action: `Chốt kỳ ${p}` };
    case 'PERIOD_NOT_ENDED': return { title: `Tháng ${p} chưa kết thúc`, action: 'Cập nhật giữa kỳ' };
    case 'STOCKTAKE_OPEN': return { title: 'Có phiên kiểm kê chưa ghi nhận', action: 'Mở kiểm kê' };
    case 'RUN_PENDING_REVIEW': return { title: 'Đã có lần tính chờ công bố', action: 'Mở lần tính' };
    case 'LEDGER_MISMATCH': return { title: `Sổ số lượng và sổ giá trị không khớp (${b.productCount ?? 0} sản phẩm)`, detail: 'Liên hệ hỗ trợ; không tự sửa.' };
    default: return { title: 'Không có biến động mới từ lần công bố trước' };
  }
}
/** _fmtQty của sheet Chi tiết tính: số nguyên giữ nguyên, lẻ → toStringAsFixed(2) (dấu chấm — khác formatQuantity). */
const fmtQty = (q) => (Number.isInteger(q) ? String(q) : q.toFixed(2));

// ---------------------------------------------------------------- dữ liệu mẫu
const NOV = [2026, 11];
const CUTOFF = '30/11/2026 · 23:59';
/** Dòng lần tính "Chốt kỳ 11/2026" (phương pháp Bình quân liên hoàn như cost.method ở data.js):
 *  [id, tồn đầu (sl, đơn giá), nhập (sl, đơn giá), chiết khấu NCC, xuất bán sl, hao hụt sl, giá tạm đã ghi khi xuất, bình quân liên hoàn cuối kỳ, giá chính thức cũ]. */
const RAW = [
  ['nob', 80, 182000, 71, 188000, 0, 31, 0, 184000, 185000, null],
  ['amx', 50, 95000, 24, 96500, 0, 33, 0, 95500, 95500, 96000],
  ['enro', 6, 61000, 0, 0, 0, 6, 0, 61000, 61000, 62000],
  ['tylo', 14, 73500, 0, 0, 0, 0, 0, 73500, 73500, 74000],
  ['oxy', 0, 0, 31, 49200, 37200, 20, 0, 48000, 48000, 48000],
  ['fro', 18, 127000, 24, 131000, 0, 6, 0, 128000, 129500, 128000],
  ['rc', 25, 342000, 0, 0, 0, 5, 0, 342000, 340000, 342000],
  ['wk', 0, 0, 96, 14600, 0, 0, 0, 14600, 14600, 14500],
];
/** CostRunLineView: chênh lệch dòng = (bình quân cuối − giá tạm) × số xuất; giá trị tồn cuối = phần còn lại để kiểm cân bằng khớp. */
export const RUN_LINES = RAW.map(([id, oq, ou, iq, iu, rebate, sq, lq, prov, mov, old]) => {
  const p = byId(id);
  const openingValue = oq * ou; const inboundValue = iq * iu;
  const saleRec = sq * prov; const lossRec = lq * prov;
  const cogsTrueUp = sq * (mov - prov); const lossTrueUp = lq * (mov - prov);
  const closingQty = oq + iq - sq - lq;
  const closingValueAfter = openingValue + inboundValue - rebate - saleRec - cogsTrueUp - lossRec - lossTrueUp;
  const periodicAvg = oq + iq ? Math.round((openingValue + inboundValue - rebate) / (oq + iq)) : null;
  return { id, name: p.name, code: p.code, uom: p.uom, openingQty: oq, openingValue, inboundQty: iq, inboundValue, rebateValue: rebate, saleQty: sq, saleValueRecorded: saleRec, cogsTrueUp,
    lossQty: lq, lossValueRecorded: lossRec, lossTrueUp, closingQty, closingValueAfter, movingAvgEnd: mov, periodicAvg,
    oldOfficial: old, newUnitCost: mov, changed: old !== mov, lineAdjust: cogsTrueUp + lossTrueUp, balanceDiff: 0 };
});
const sum = (f) => RUN_LINES.reduce((s, l) => s + f(l), 0);
export const TOTALS = {
  closingValue: sum((l) => l.closingValueAfter),
  cogsValue: sum((l) => l.saleValueRecorded + l.cogsTrueUp),
  cogsAdjust: sum((l) => l.cogsTrueUp),
  valueAdjust: -sum((l) => l.lossTrueUp + l.cogsTrueUp),
};
/** Đối chiếu theo phương pháp còn lại (Bình quân cuối kỳ). */
const ALT = { method: 'PERIODIC', closingValue: sum((l) => l.closingQty * (l.periodicAvg ?? 0)), cogsValue: sum((l) => l.saleQty * (l.periodicAvg ?? 0)) };
const METHOD = 'MOVING';
const CHANGED = RUN_LINES.filter((l) => l.changed).length;

/** CostRunRow của SCR-072. */
const ROWS = {
  ready: { kind: 'PERIOD_CLOSE', month: NOV, status: 'READY_FOR_REVIEW', productCount: 8, valueAdjust: TOTALS.valueAdjust },
  blocked: { kind: 'PERIOD_CLOSE', month: NOV, status: 'BLOCKED', blockerCount: 2, valueAdjust: null },
  stale: { kind: 'MID_PERIOD', month: [2026, 12], status: 'STALE', productCount: 3, valueAdjust: -42000 },
  p10: { kind: 'PERIOD_CLOSE', month: [2026, 10], status: 'PUBLISHED', publishedAt: '03/11/2026', valueAdjust: 118500 },
  m10: { kind: 'MID_PERIOD', month: [2026, 10], status: 'PUBLISHED', publishedAt: '16/10/2026', valueAdjust: -26000 },
  p09: { kind: 'PERIOD_CLOSE', month: [2026, 9], status: 'PUBLISHED', publishedAt: '02/10/2026', valueAdjust: 0 },
};
const DONE = [ROWS.p10, ROWS.m10, ROWS.p09];
```

### iPhone — Giá trị kho + ca tải / lỗi + sheet Chọn phương pháp — `costing.js:135-215`

```js
// SCR-072 iPhone (chốt Impeccable Live 2026-12-05, PA1 "Việc cần làm nổi lên" — CSS .t7gv): dải trắng phân đoạn Cần làm n | Đã công bố n;
// Cần làm: mỗi lần tính một thẻ lớn (badge + ›, tiêu đề 20, phụ đề, kẻ ngang "Chênh lệch sẽ ghi" số mono lớn) + câu ⓘ khi có lần chờ công bố;
// Đã công bố: nhóm dòng tên | "Công bố dd/mm" + số chênh lệch phải; chưa có lần tính: không phân đoạn, trạng thái trống; đáy nút như cũ.
function mobileCostOverview(d, todo, done, acts) {
  // "Đổi" phương pháp (khi chưa công bố lần đầu) nằm ở dòng Phương pháp giá vốn trong trang, không trên app bar (chốt Live 2026-12-05 PA1).
  const bar = appBar('Giá trị kho', { subtitle: `Giá vốn: ${methodCopy(METHOD)[0]}`, leading: back('Quay về Kho') });
  const adj = (r) => (r.valueAdjust != null ? signedMoney(r.valueAdjust) : '—');
  let tools = '';
  let body;
  const [mLabel, mSentence] = methodCopy(METHOD);
  const policy = d.locked ? '' : `<h3 class="t7gv-sec">Chính sách</h3><button type="button" class="t7gv-pol"><span><small>Phương pháp giá vốn</small><b>${mLabel}</b><em>${esc(mSentence[0].toUpperCase() + mSentence.slice(1))}</em></span><i>Đổi ${icon('chevronRight')}</i></button>
    <p class="t7gv-hint">${icon('info')}<span>Chỉ đổi được trước lần công bố giá vốn đầu tiên.</span></p>`;
  // Chưa có lần tính (chốt Live 2026-12-05 PA1 "Trống trước, phương pháp sau"): thẻ trống + nhóm Chính sách có dòng Đổi ›.
  if (todo.length + done.length === 0) body = `<div class="t7gv-first"><span class="t7gv-fic">${icon('coins')}</span><b>Không có công việc giá vốn</b><span>Chưa có phạm vi cần cập nhật hoặc chốt kỳ.</span></div>${policy}`;
  else {
    const segs = [['todo', 'Cần làm', todo.length], ['done', 'Đã công bố', done.length]];
    tools = `<div class="t7gv-tools"><div class="t7gv-seg" role="tablist">${segs.map(([k, t, n]) => `<button type="button" role="tab" aria-selected="${k === d.filter}"${k === d.filter ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`).join('')}</div></div>`;
    const rows = d.filter === 'done' ? done : todo;
    const group = (list) => `<ul class="t7gv-group">${list.map((r) => { const m = runStatus(r); return `<li role="button"><div class="t7gv-t"><b>${esc(runTitle(r.kind, r.month))}</b><span>${esc(m.subtitle)}</span></div><b class="t7-mono t7gv-n">${esc(adj(r))}</b>${icon('chevronRight')}</li>`; }).join('')}</ul>`;
    // Hết việc (chốt Live 2026-12-05 PA1): thẻ ✓ + "Công bố gần nhất" (một dòng bấm được) + "Xem tất cả ›".
    if (!rows.length && d.filter === 'todo') body = `<div class="t7gv-done">${icon('checkCircle')}<b>Không còn việc cần làm</b><span>Chọn mục khác để xem thêm.</span></div>
      ${done.length ? `<h3 class="t7gv-sec">Công bố gần nhất</h3>${group(done.slice(0, 1))}` : ''}<button type="button" class="t7gv-all">Xem tất cả ${icon('chevronRight')}</button>`;
    else if (!rows.length) body = `<div class="t7gv-empty">${invEmpty({ title: 'Chưa có kỳ nào được công bố', desc: 'Chọn mục khác để xem thêm.', action: 'Xem tất cả', fill: false })}</div>`;
    else if (d.filter === 'done') body = group(rows);
    else {
      body = rows.map((r) => { const m = runStatus(r); return `<button type="button" class="t7gv-task"><div class="t7gv-th">${badge(m.label, { tone: m.tone })}${icon('chevronRight')}</div>
        <b class="t7gv-tt">${esc(runTitle(r.kind, r.month))}</b><span class="t7gv-ts">${esc(m.subtitle)}</span><div class="t7gv-adj"><span>Chênh lệch sẽ ghi</span><b class="t7-mono">${esc(adj(r))}</b></div></button>`; }).join('');
      if (rows.some((r) => r.status === 'READY_FOR_REVIEW')) body += `<p class="t7gv-note">${icon('info')}<span>Mở lần tính để xem từng sản phẩm trước khi công bố.</span></p>`;
    }
  }
  return `<div class="t7-page t7gv">${bar}${mobileSwitch(VALUE_TABS, 0)}${tools}<div class="t7-scroll t7gv-scroll">${body}</div><div class="t7gv-bottom">${footer(acts, false)}</div></div>`;
}
/** state: todo | attention | done | todo-empty | first | loading | denied | error (+ method-sheet ở main.js) */
export function costOverviewPage(state, v) {
  const wide = v.width >= 1024;
  const base = { title: 'Giá vốn', leading: back('Quay về Kho') };
  if (!wide && state === 'loading') return mobileTabPage('Giá trị kho', mobileSwitch(VALUE_TABS, 0), scroll(invLoading(['row', 'row', 'row'])));
  if (!wide && state === 'error') return mobileTabPage('Giá trị kho', mobileSwitch(VALUE_TABS, 0), center(invEmpty({ title: 'Không tải được dữ liệu giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
  if (state === 'loading') return page(v, { ...base, body: `<div class="t7-pad16">${invLoading(['row', 'row', 'row'])}</div>` });
  if (state === 'error') return page(v, { ...base, body: center(invEmpty({ title: 'Không tải được dữ liệu giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  const d = OVERVIEW[state] || OVERVIEW.todo;
  const todo = d.runs.filter((r) => r.status !== 'PUBLISHED' && r.status !== 'SUPERSEDED');
  const done = d.runs.filter((r) => r.status === 'PUBLISHED');
  const acts = [];
  if (!d.pending) acts.push({ label: 'Cập nhật giữa kỳ' });
  // Nút chốt kỳ (rà luồng 2026-12-06): kỳ 11/2026 đang có lần tính chưa công bố → "Tiếp tục chốt kỳ" mở lần tính đó; đã công bố → ẩn.
  const run11 = d.runs.find((r) => r.kind === 'PERIOD_CLOSE' && r.month[0] === NOV[0] && r.month[1] === NOV[1]);
  if (!run11) acts.push({ label: 'Chốt kỳ 11/2026', primary: true });
  else if (run11.status !== 'PUBLISHED') acts.push({ label: 'Tiếp tục chốt kỳ 11/2026', primary: true });
  if (!wide) return mobileCostOverview(d, todo, done, acts);
  const rows = d.filter === 'done' ? done : todo;
  let content;
  if (todo.length + done.length === 0) content = invEmpty({ title: 'Không có công việc giá vốn', desc: 'Chưa có phạm vi cần cập nhật hoặc chốt kỳ.', fill: false });
  else {
    const chips = filterChips([['todo', 'Cần làm', todo.length], ['done', 'Đã công bố', done.length]], d.filter);
    let list;
    if (!rows.length) list = invEmpty({ title: d.filter === 'done' ? 'Chưa có kỳ nào được công bố' : 'Không còn việc cần làm', desc: 'Chọn mục khác để xem thêm.', action: 'Xem tất cả', fill: false });
    else if (wide) list = table([{ label: 'Lần tính' }, { label: 'Kỳ' }, { label: 'Phạm vi' }, { label: 'Chênh lệch sẽ ghi', numeric: true }, { label: 'Tình trạng' }],
      rows.map((r) => { const m = runStatus(r); return [`<span class="t7cg-c500">${esc(runTitle(r.kind, r.month))}</span>`, `<span class="t7-mono">${periodLabel(r.month)}</span>`, '<span class="t7cg-c2">Toàn bộ sản phẩm</span>',
        `<span class="t7-mono">${r.valueAdjust != null ? esc(signedMoney(r.valueAdjust)) : '—'}</span>`, badge(m.label, { tone: m.tone })]; }), { cls: 't7-table--click' });
    else list = `<div class="t7-stack8">${rows.map((r) => { const m = runStatus(r); return listRow({ title: runTitle(r.kind, r.month), subtitle: m.subtitle, trailing: badge(m.label, { tone: m.tone }) }); }).join('')}</div>`;
    content = `${chips}${gap(12)}${list}`;
  }
  return page(v, { ...base, subtitle: `Chính sách: ${methodCopy(METHOD)[0]}`, actions: d.locked ? '' : button('Đổi', { variant: 'tertiary' }), body: scroll(content), bottom: footer(acts, wide) });
}
/** Sheet "Chọn phương pháp giá vốn" (VChoiceList + câu + Quay lại | Lưu — Lưu mờ khi chưa đổi). */
export function costMethodSheet(w, { selected = 'MOVING' } = {}) {
  const cap = (s) => s[0].toUpperCase() + s.slice(1);
  // iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS + ✓" — CSS .t7pm, cùng khung sheet Mặt hàng khớp / Lịch sử giá vốn):
  // nền canvas, tiêu đề + phụ đề "Chỉ đổi được…" + nút × tròn; nhóm 2 dòng tên + câu, ✓ phải ở dòng đang chọn; một nút Lưu (mờ khi chưa đổi).
  if (w < 1024) {
    const rows = ['MOVING', 'PERIODIC'].map((m) => `<li role="radio" aria-checked="${m === selected}"><div><b>${methodCopy(m)[0]}</b><span>${esc(cap(methodCopy(m)[1]))}</span></div><i>${m === selected ? icon('check') : ''}</i></li>`).join('');
    return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7pm" role="dialog" aria-modal="true" aria-label="Chọn phương pháp giá vốn"><div class="sh-sheet__handle" aria-hidden="true"></div>
      <div class="t7pm-head"><div><h2>Chọn phương pháp giá vốn</h2><p>Chỉ đổi được trước lần công bố giá vốn đầu tiên.</p></div><button type="button" class="t7pm-x" aria-label="Đóng">${icon('close')}</button></div>
      <div class="t7pm-body"><ul class="t7pm-group" role="radiogroup">${rows}</ul></div><div class="t7pm-act">${button('Lưu', { full: true, disabled: selected === METHOD })}</div></section></div>`;
  }
  const choices = ['MOVING', 'PERIODIC'].map((m) => `<div class="t7st-choice" role="radio" aria-checked="${m === selected}"><span class="t7-choice__hit"><span class="t7-radio${m === selected ? ' is-on' : ''}"></span></span><span><b>${methodCopy(m)[0]}</b><small>${esc(cap(methodCopy(m)[1]))}</small></span></div>`).join('');
  const body = `<div class="t7-pad16all"><div class="t7st-choices">${choices}</div>${gap(12)}<p class="t7-small">Chỉ đổi được trước lần công bố giá vốn đầu tiên.</p>${gap(16)}
    <div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${button('Lưu', { full: true, disabled: selected === METHOD })}</div></div>`;
  return adaptiveSheet(w, body, { title: 'Chọn phương pháp giá vốn' });
}
```

### iPhone — Chốt kỳ Sẵn sàng / Đã công bố / Lần tính mới / Bị chặn + costRunPage (ca khung cũ) — `costing.js:216-332`

```js

// ---------------------------------------------------------------- SCR-074 Chốt kỳ / Cập nhật giá vốn
/** CostMethodBlock: VSection "Phương pháp" — nhãn w600 + " — câu"; câu nhỏ; (nút secondary "Xem đối chiếu theo …"). */
function methodBlock(method, alt = null) {
  const [label, sentence] = methodCopy(method);
  return section('Phương pháp', `<p class="t7cg-method"><b>${label}</b> — ${esc(sentence)}</p>${gap(8)}<p class="t7-small">Theo chính sách của cửa hàng; không đổi theo lần tính.</p>
    ${alt ? `${gap(12)}<div class="t7-start">${button(`Xem đối chiếu theo ${methodCopy(alt)[0]}`, { variant: 'secondary' })}</div>` : ''}`);
}
const metricCards = () => `<div class="t7cg-metrics">${[['Giá trị tồn cuối', TOTALS.closingValue], ['Giá vốn xuất', TOTALS.cogsValue]].map(([k, val]) => `<div><small>${k}</small><b class="t7-mono">${esc(moneyWithSpace(val))}</b></div>`).join('')}</div>`;
const writesBlock = () => section('Thay đổi sẽ ghi khi công bố', `<p class="t7-small">Chỉ phần chênh lệch dưới đây được ghi; chứng từ lịch sử không bị sửa.</p>${gap(12)}
  ${kvGroup([kvRow('Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), { mono: true }), kvRow('Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), { mono: true })])}`);
/** CostProductMobileRow: VListRow (không chevron) "cũ → mới" / "Giữ …"; trailing số điều chỉnh hoặc badge "Không đổi". */
const productRow = (l) => listRow({
  title: l.name, nav: false,
  subtitle: l.changed ? `${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}` : `Giữ ${unitOrTemp(l.oldOfficial, l.uom)}`,
  trailing: l.lineAdjust !== 0 ? `<b class="t7-mono t7cg-adj">${esc(signedMoney(l.lineAdjust))}</b>` : badge('Không đổi'),
});
function productsBlock(wide) {
  let inner;
  if (wide) inner = table([{ label: 'Sản phẩm' }, { label: 'Giá vốn cũ', numeric: true }, { label: 'Giá vốn mới', numeric: true }, { label: 'Chênh lệch', numeric: true }],
    RUN_LINES.map((l) => [`<div class="t7-cellname"><b>${esc(l.name)}</b><small>${esc(l.code)}</small></div>`, `<span class="t7-mono">${esc(unitOrTemp(l.oldOfficial, l.uom))}</span>`,
      `<span class="t7-mono">${l.changed ? esc(`${moneyWithSpace(l.newUnitCost)}/${l.uom}`) : '—'}</span>`, l.lineAdjust !== 0 ? `<span class="t7-mono">${esc(signedMoney(l.lineAdjust))}</span>` : badge('Không đổi')]));
  else {
    const top = RUN_LINES.filter((l) => l.lineAdjust !== 0).slice(0, 3);
    inner = `<div class="t7cg-rows">${(top.length ? top : RUN_LINES.slice(0, 3)).map(productRow).join('<hr>')}</div>${gap(12)}${button(`Xem ${RUN_LINES.length} sản phẩm`, { variant: 'secondary', full: true })}`;
  }
  return section('Theo sản phẩm', `${inner}${gap(12)}<div class="${wide ? 't7-start' : ''}">${button('Xem chi tiết tính', { variant: 'secondary', full: !wide })}</div>`);
}
/** CostBlockerList: hộp viền bo 12; mỗi dòng icon cảnh báo 20 vàng + tiêu đề 14 w600 (+ chi tiết 13) + nút secondary (web bên phải, iPhone dưới). */
function blockerList(blockers, wide) {
  const row = (b) => { const bv = blockerView(b); const act = bv.action ? button(bv.action, { variant: 'secondary' }) : '';
    return `<div class="t7cg-blk${wide ? ' t7cg-blk--web' : ''}"><i class="t7cg-blk__ic">${icon('alert')}</i><div class="t7cg-blk__t"><b>${esc(bv.title)}</b>${bv.detail ? `<small>${esc(bv.detail)}</small>` : ''}${!wide && act ? `<span>${act}</span>` : ''}</div>${wide && act ? act : ''}</div>`; };
  return `<div class="t7cg-blks">${blockers.map(row).join('<hr>')}</div>`;
}
/** Thanh đáy có "Bỏ lần tính" (tertiary đỏ) + nút chính (web canh phải; iPhone nút chính giãn). */
const discardBar = (wide, label) => (wide
  ? `<div class="t7-foot t7-foot--web">${button('Bỏ lần tính', { variant: 'tertiary', tone: 'danger' })}${button(label)}</div>`
  : `<div class="t7cg-dbar">${button('Bỏ lần tính', { variant: 'tertiary', tone: 'danger' })}${button(label, { full: true })}</div>`);

// SCR-074 iPhone · Sẵn sàng (chốt Impeccable Live 2026-12-05, PA1 "Ghi gì khi công bố lên đầu" — CSS .t7crm): app bar + ⋯ (Bỏ lần tính trong menu);
// thẻ đầu: badge Sẵn sàng công bố | phương pháp, "Thay đổi sẽ ghi khi công bố" 2 ô số lớn (âm màu vàng) + câu; 2 ô Giá trị tồn cuối · Giá vốn xuất;
// "Theo sản phẩm" n có điều chỉnh · n không: nhóm dòng có điều chỉnh (cũ → mới mono) + "Xem n sản phẩm ›" (sheet Theo sản phẩm);
// nhóm dòng Xem chi tiết tính · Xem đối chiếu theo …; đáy một nút Công bố giá vốn.
// Đã công bố (rà luồng 2026-12-06, published = true): mở từ dòng "Đã công bố" / sheet Lịch sử giá vốn — chỉ đọc: badge Đã công bố + giờ công bố, "Đã ghi khi công bố", không ⋯, không thanh đáy.
function mobileCostRunReady(subtitle, published = false) {
  const more = published ? '' : `<button type="button" class="t7crm-more" aria-label="Thao tác khác: Bỏ lần tính">${icon('moreVert')}</button>`;
  const bar = appBar(runTitle('PERIOD_CLOSE', NOV), { subtitle, leading: back('Quay về Giá vốn'), actions: more });
  const adj = RUN_LINES.filter((l) => l.lineAdjust !== 0);
  const neg = (v) => (v < 0 ? ' is-neg' : '');
  const row = (l) => `<li><div class="t7crm-t"><b>${esc(l.name)}</b><span class="t7-mono">${esc(`${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</span></div><b class="t7-mono t7crm-adj${neg(l.lineAdjust)}">${esc(signedMoney(l.lineAdjust))}</b></li>`;
  const body = `<section class="t7crm-hero"><div class="t7crm-hh">${badge(published ? 'Đã công bố' : 'Sẵn sàng công bố', { tone: 'success' })}<span>${published ? 'Công bố 01/12/2026 · 09:41' : methodCopy(METHOD)[0]}</span></div><h3>${published ? 'Đã ghi khi công bố' : 'Thay đổi sẽ ghi khi công bố'}</h3>
    <dl><div><dt>Điều chỉnh giá vốn xuất</dt><dd class="t7-mono${neg(TOTALS.cogsAdjust)}">${esc(signedMoney(TOTALS.cogsAdjust))}</dd></div><div><dt>Điều chỉnh giá trị tồn</dt><dd class="t7-mono${neg(TOTALS.valueAdjust)}">${esc(signedMoney(TOTALS.valueAdjust))}</dd></div></dl>
    <p>${published ? `${methodCopy(METHOD)[0]} · chỉ phần chênh lệch được ghi; chứng từ lịch sử không bị sửa.` : 'Chỉ phần chênh lệch dưới đây được ghi; chứng từ lịch sử không bị sửa.'}</p></section>
    <div class="t7crm-two"><div><small>Giá trị tồn cuối</small><b class="t7-mono">${esc(moneyWithSpace(TOTALS.closingValue))}</b></div><div><small>Giá vốn xuất</small><b class="t7-mono">${esc(moneyWithSpace(TOTALS.cogsValue))}</b></div></div>
    <h3 class="t7crm-sec">Theo sản phẩm <span>${adj.length} có điều chỉnh · ${RUN_LINES.length - adj.length} không</span></h3>
    <ul class="t7crm-group">${adj.map(row).join('')}<li role="button" class="t7crm-all"><span>Xem ${RUN_LINES.length} sản phẩm</span>${icon('chevronRight')}</li></ul>
    <ul class="t7crm-links"><li role="button">${icon('list')}<span>Xem chi tiết tính</span>${icon('chevronRight')}</li><li role="button">${icon('swapVert')}<span>Xem đối chiếu theo ${methodCopy(ALT.method)[0]}</span>${icon('chevronRight')}</li></ul>`;
  return `<div class="t7-page t7crm">${bar}<div class="t7-scroll t7crm-scroll">${body}</div>${published ? '' : `<div class="t7crm-bottom">${button('Công bố giá vốn', { full: true })}</div>`}</div>`;
}
// SCR-074 iPhone · Lần tính mới (chốt Impeccable Live 2026-12-05, PA2 "Ba bước" — CSS .t7cdm): dải trắng ① Tính giá vốn — ② Rà soát — ③ Công bố (bước 1 sáng);
// tiêu đề "Tính giá vốn kỳ 11/2026" + câu (chữ như web draft); nhóm Kỳ · Phạm vi · Thời điểm chốt; dòng ⓘ phương pháp; đáy "Tính giá vốn".
/** Dải ba bước iPhone SCR-074 (Tính giá vốn → Rà soát → Công bố); first = 'on' | 'warn' (bước 1 dấu ! vàng khi bị chặn). */
const runSteps = (first = 'on') => `<div class="t7cdm-steps">${['Tính giá vốn', 'Rà soát', 'Công bố'].map((t, i) => (i === 0
  ? `<div class="is-${first}" aria-current="step"><i>${first === 'warn' ? '!' : 1}</i><span>${t}</span></div>`
  : `<div><i>${i + 1}</i><span>${t}</span></div>`)).join('<b aria-hidden="true"></b>')}</div>`;
const methodLine = () => { const [l, sen] = methodCopy(METHOD); return `<p class="t7cdm-m">${icon('info')}<span><b>${l}</b> — ${esc(sen)} Theo chính sách của cửa hàng; không đổi theo lần tính.</span></p>`; };
function mobileCostRunDraft() {
  const bar = appBar(runTitle('PERIOD_CLOSE', NOV), { leading: back('Quay về Giá vốn') });
  const facts = [['Kỳ', periodLabel(NOV), true], ['Phạm vi', 'Toàn bộ sản phẩm'], ['Thời điểm chốt', CUTOFF, true]];
  const [mLabel, mSentence] = methodCopy(METHOD);
  const body = `<h2 class="t7cdm-h">Tính giá vốn kỳ ${periodLabel(NOV)}</h2><p class="t7cdm-p">Hệ thống tính giá vốn cho ${RUN_LINES.length} sản phẩm đến thời điểm chốt. Bạn rà soát kết quả trước khi công bố.</p>
    <ul class="t7cdm-group">${facts.map(([k, val, m]) => `<li><span>${k}</span><b${m ? ' class="t7-mono"' : ''}>${esc(val)}</b></li>`).join('')}</ul>
    <p class="t7cdm-m">${icon('info')}<span><b>${mLabel}</b> — ${esc(mSentence)} Theo chính sách của cửa hàng; không đổi theo lần tính.</span></p>`;
  return `<div class="t7-page t7cdm">${bar}${runSteps()}<div class="t7-scroll t7cdm-scroll">${body}</div><div class="t7cdm-bottom">${button('Tính giá vốn', { full: true })}</div></div>`;
}
// SCR-074 iPhone · Bị chặn / Đã gỡ chặn (chốt Impeccable Live 2026-12-05, PA1 "Ba bước + việc chặn" — CSS .t7cdm + .t7cbm): app bar + ⋯ (Bỏ lần tính trong menu);
// dải ba bước, bước 1 dấu ! vàng khi còn chặn; tiêu đề "Chưa công bố được" + câu; nhóm việc chặn (icon vàng, tiêu đề, chi tiết, nút viên hành động phải);
// dòng ⓘ phương pháp; đáy "Còn n việc chặn" + Tính lại. Đã gỡ chặn: bước 1 thường, "Đã xử lý hết việc chặn" + "Tính lại để có kết quả mới.", không nhóm.
function mobileCostRunBlocked(subtitle, blockers) {
  const more = `<button type="button" class="t7cbm-more" aria-label="Thao tác khác: Bỏ lần tính">${icon('moreVert')}</button>`;
  const bar = appBar(runTitle('PERIOD_CLOSE', NOV), { subtitle, leading: back('Quay về Giá vốn'), actions: more });
  const n = blockers.length;
  const head = n ? `<h2 class="t7cdm-h">Chưa công bố được</h2><p class="t7cdm-p">Xử lý ${n} việc dưới đây rồi tính lại.</p>` : '<h2 class="t7cdm-h">Đã xử lý hết việc chặn</h2><p class="t7cdm-p">Tính lại để có kết quả mới.</p>';
  const list = n ? `<ul class="t7cbm-group">${blockers.map((b) => { const bv = blockerView(b); return `<li><i class="t7cbm-ic">${icon('alert')}</i><div><b>${esc(bv.title)}</b>${bv.detail ? `<span>${esc(bv.detail)}</span>` : ''}</div>${bv.action ? `<button type="button" class="t7cbm-act">${esc(bv.action)}</button>` : ''}</li>`; }).join('')}</ul>` : '';
  const bottom = `${n ? `<p class="t7cbm-why">Còn ${n} việc chặn</p>` : ''}${button('Tính lại', { full: true })}`;
  return `<div class="t7-page t7cdm t7cbm">${bar}${runSteps(n ? 'warn' : 'on')}<div class="t7-scroll t7cdm-scroll">${head}${list}${methodLine()}</div><div class="t7cdm-bottom">${bottom}</div></div>`;
}
/** state: draft | calculating | ready | published | blocked | blocked-cleared | stale | superseded | publish-error | error (+ sheet ở main.js) */
export function costRunPage(state, v) {
  const wide = v.width >= 1024;
  const title = runTitle('PERIOD_CLOSE', NOV);
  const subtitle = `${RUN_LINES.length} sản phẩm · Thời điểm chốt ${CUTOFF}`;
  const base = { title, leading: back('Quay về Giá vốn') };
  if (state === 'draft' && !wide) return mobileCostRunDraft();
  if (state === 'published' && !wide) return mobileCostRunReady(subtitle, true);
  if (state === 'draft') return page(v, { ...base, body: scroll(`${kvGroup([kvRow('Kỳ', periodLabel(NOV), { mono: true }), kvRow('Phạm vi', 'Toàn bộ sản phẩm')])}${gap(16)}${methodBlock('MOVING')}`), bottom: footer([{ label: 'Tính giá vốn', primary: true }], wide) });
  if (state === 'calculating') return page(v, { ...base, body: `<div class="t7-pad16">${invLoading(['heading', 'card', 'card'])}${gap(12)}<p class="t7-small">Có thể rời màn hình. Kết quả được lưu trong cùng lần tính.</p></div>` });
  if (state === 'error') return page(v, { ...base, body: center(invEmpty({ title: 'Không tải được lần tính giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (state === 'superseded') return page(v, { ...base, subtitle, body: scroll(invStale('Lần tính đã được thay', 'Lần tính này đã bị bỏ hoặc thay bằng lần tính kế tiếp.', 'Về giá vốn')) });
  if (state === 'stale') return page(v, { ...base, subtitle, body: scroll(`${invStale('Dữ liệu đầu vào đã thay đổi', 'Kết quả cũ được giữ để truy vết nhưng không còn đủ điều kiện công bố.', 'Tạo lần tính kế tiếp')}${gap(16)}${methodBlock(METHOD)}`) });
  if (state === 'blocked' || state === 'blocked-cleared') {
    const blockers = state === 'blocked' ? [{ code: 'STOCKTAKE_OPEN' }, { code: 'LEDGER_MISMATCH', productCount: 1 }] : [];
    if (!wide) return mobileCostRunBlocked(subtitle, blockers);
    const head = blockers.length ? banner('warning', 'Chưa công bố được', `Xử lý ${blockers.length} việc dưới đây rồi tính lại.`) : banner('info', 'Đã xử lý hết việc chặn', 'Tính lại để có kết quả mới.');
    return page(v, { ...base, subtitle, body: scroll(`${head}${blockers.length ? `${gap(12)}${blockerList(blockers, wide)}` : ''}${gap(16)}${methodBlock(METHOD)}`), bottom: discardBar(wide, 'Tính lại') });
  }
  // ready (READY_FOR_REVIEW): iPhone mobileCostRunReady; web K7Split wideMain (7 | 5).
  if (!wide) {
    const html = mobileCostRunReady(subtitle);
    return state === 'publish-error' ? { html, toastHtml: toast('danger', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', '', { bottom: 96 }) } : html;
  }
  const main = `${metricCards()}${gap(16)}${writesBlock()}${gap(16)}${productsBlock(wide)}${gap(16)}${methodBlock(METHOD, ALT.method)}`;
  const aside = kvTitled('Tóm tắt', [kvRow('Kỳ', periodLabel(NOV), { mono: true }), kvRow('Phạm vi', 'Toàn bộ sản phẩm'), kvRow('Thời điểm chốt', CUTOFF, { mono: true }), kvRow('Phương pháp', methodCopy(METHOD)[0])]);
  const body = wide ? `<div class="t7-split75"><div class="t7-split75__main">${main}</div><div class="t7-split75__aside">${aside}</div></div>` : main;
  const html = page(v, { ...base, subtitle, body: scroll(body), bottom: discardBar(wide, 'Công bố giá vốn') });
  return state === 'publish-error' ? { html, toastHtml: toast('danger', 'Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.', '', { bottom: wide ? 88 : 96 }) } : html;
}
```

### iPhone — sheet Công bố / Đối chiếu / Theo sản phẩm / Chi tiết tính — `costing.js:333-401`

```js
/** Sheet "Công bố giá vốn?". iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7pbm, cùng khung sheet Chọn phương pháp):
 * nền canvas, tiêu đề + câu làm phụ đề + nút × tròn; nhóm "Sẽ ghi khi công bố" (2 dòng điều chỉnh, âm màu vàng) + nhóm "Lần tính" (Kỳ ghi nhận · Phạm vi · Phương pháp); một nút Công bố giá vốn. */
function mobilePublishSheet() {
  const rows = (list) => `<ul class="t7pbm-group">${list.map(([k, val, cls]) => `<li><span>${k}</span><b class="${cls}">${esc(val)}</b></li>`).join('')}</ul>`;
  const neg = (v) => `t7-mono${v < 0 ? ' is-neg' : ''}`;
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7pbm" role="dialog" aria-modal="true" aria-label="Công bố giá vốn?"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7pbm-head"><div><h2>Công bố giá vốn?</h2><p>Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.</p></div><button type="button" class="t7pbm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7pbm-body"><h3 class="t7pbm-sec">Sẽ ghi khi công bố</h3>${rows([['Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), neg(TOTALS.cogsAdjust)], ['Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), neg(TOTALS.valueAdjust)]])}
    <h3 class="t7pbm-sec">Lần tính</h3>${rows([['Kỳ ghi nhận', periodLabel(NOV), 't7-mono'], ['Phạm vi', 'Toàn bộ sản phẩm', ''], ['Phương pháp', methodCopy(METHOD)[0], '']])}</div>
    <div class="t7pbm-act">${button('Công bố giá vốn', { full: true })}</div></section></div>`;
}
export const costPublishSheet = (w) => (w < 1024 ? mobilePublishSheet() : adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7-body2 t7cg-p">Kết quả đã rà soát sẽ có hiệu lực. Hệ thống chỉ ghi phần chênh lệch, không sửa chứng từ lịch sử.</p>${gap(12)}
  ${kvGroup([kvRow('Kỳ ghi nhận', periodLabel(NOV), { mono: true }), kvRow('Phạm vi', 'Toàn bộ sản phẩm'), kvRow('Phương pháp', methodCopy(METHOD)[0]), kvRow('Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), { mono: true }), kvRow('Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), { mono: true })])}
  ${gap(16)}<div class="t7-row2 t7-row2--8">${button('Quay lại', { variant: 'secondary', full: true })}${button('Công bố giá vốn', { full: true })}</div></div>`, { title: 'Công bố giá vốn?' }));
/** Sheet "Đối chiếu theo …". */
export const costCompareSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7-small">Chỉ để đối chiếu; không dùng để công bố.</p>${gap(12)}
  ${kvGroup([kvRow('Giá trị tồn cuối', moneyWithSpace(ALT.closingValue), { mono: true }), kvRow('Giá vốn xuất', moneyWithSpace(ALT.cogsValue), { mono: true })])}${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`,
{ title: `Đối chiếu theo ${methodCopy(ALT.method)[0]}` });
/** Sheet "Theo sản phẩm" (chỉ iPhone mở được — web có bảng đủ dòng). iPhone (chốt Impeccable Live 2026-12-05, PA2 "Phân đoạn" — CSS .t7psm):
 * nền canvas, tiêu đề + "n sản phẩm" + nút × tròn; phân đoạn Có điều chỉnh n | Tất cả n; nhóm dòng tên | cũ → mới (mono nhỏ), phải số chênh lệch (âm vàng) hoặc "Không đổi" xám; bỏ nút Đóng. */
function mobileProductsSheet(filter = 'adj') {
  const adj = RUN_LINES.filter((l) => l.lineAdjust !== 0);
  const list = filter === 'adj' ? adj : RUN_LINES;
  const sub = (l) => (l.changed ? `${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}` : `Giữ ${unitOrTemp(l.oldOfficial, l.uom)}`);
  const right = (l) => (l.lineAdjust !== 0 ? `<b class="t7-mono${l.lineAdjust < 0 ? ' is-neg' : ''}">${esc(signedMoney(l.lineAdjust))}</b>` : '<em>Không đổi</em>');
  const segs = [['adj', 'Có điều chỉnh', adj.length], ['all', 'Tất cả', RUN_LINES.length]].map(([k, t, n]) => `<button type="button" role="tab" aria-selected="${k === filter}"${k === filter ? ' class="is-on"' : ''}>${t} <b>${n}</b></button>`).join('');
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7psm" role="dialog" aria-modal="true" aria-label="Theo sản phẩm"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7psm-head"><div><h2>Theo sản phẩm</h2><p>${RUN_LINES.length} sản phẩm</p></div><button type="button" class="t7psm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7psm-seg" role="tablist">${segs}</div><div class="t7psm-body"><ul class="t7psm-group">${list.map((l) => `<li><div><b>${esc(l.name)}</b><span class="t7-mono">${esc(sub(l))}</span></div>${right(l)}</li>`).join('')}</ul></div></section></div>`;
}
export const costProductsSheet = (w) => (w < 1024 ? mobileProductsSheet() : adaptiveSheet(w, `<div class="t7-pad16all"><div class="t7cg-rows">${RUN_LINES.map(productRow).join('<hr>')}</div>${gap(16)}${button('Đóng', { variant: 'secondary', full: true })}</div>`, { title: 'Theo sản phẩm' }));
/** Sheet "Chi tiết tính" iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS" — CSS .t7dtm): nền canvas, tiêu đề + "n sản phẩm · badge Kiểm cân bằng" + nút × tròn;
 * công thức cân bằng (ⓘ) trên cùng; mỗi sản phẩm một nhóm có tiêu đề tên | điều chỉnh (âm vàng) và 8 dòng Tồn đầu…Bình quân cuối kỳ; bỏ nút Đóng; thân cuộn trong sheet. */
function mobileDetailSheet() {
  const diff = sum((l) => l.balanceDiff);
  const qm = (q, m, uom) => `${fmtQty(q)} ${uom} · ${moneyWithSpace(m)}`;
  const rows = (l) => [['Tồn đầu', qm(l.openingQty, l.openingValue, l.uom)], ['Nhập', qm(l.inboundQty, l.inboundValue, l.uom)], ['Chiết khấu NCC', moneyWithSpace(l.rebateValue)],
    ['Xuất bán', qm(l.saleQty, l.saleValueRecorded + l.cogsTrueUp, l.uom)], ['Hao hụt', qm(l.lossQty, l.lossValueRecorded + l.lossTrueUp, l.uom)], ['Tồn cuối', qm(l.closingQty, l.closingValueAfter, l.uom)],
    ['Bình quân liên hoàn', `${moneyWithSpace(l.movingAvgEnd)}/${l.uom}`], ['Bình quân cuối kỳ', l.periodicAvg != null ? `${moneyWithSpace(l.periodicAvg)}/${l.uom}` : '—']];
  const groups = RUN_LINES.map((l) => `<div class="t7dtm-g"><h3><span>${esc(l.name)}</span><b class="t7-mono${l.lineAdjust < 0 ? ' is-neg' : ''}">${esc(signedMoney(l.lineAdjust))}</b></h3><ul class="t7dtm-group">${rows(l).map(([k, v]) => `<li><span>${k}</span><b class="t7-mono">${esc(v)}</b></li>`).join('')}</ul></div>`).join('');
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t7-sheet t7dtm" role="dialog" aria-modal="true" aria-label="Chi tiết tính"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <div class="t7dtm-head"><div><h2>Chi tiết tính</h2><p>${RUN_LINES.length} sản phẩm · ${badge(diff === 0 ? 'Kiểm cân bằng: Khớp' : `Kiểm cân bằng: Lệch ${signedMoney(diff)}`, { tone: diff === 0 ? 'success' : 'warning', small: true })}</p></div><button type="button" class="t7dtm-x" aria-label="Đóng">${icon('close')}</button></div>
    <div class="t7dtm-body"><p class="t7dtm-form">${icon('info')}<span>Tồn đầu + Nhập − Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối</span></p>${groups}</div></section></div>`;
}
/** Sheet "Chi tiết tính": web bảng 10 cột cuộn ngang (dòng Tổng); iPhone mỗi sản phẩm một VKeyValueGroup có title. Badge cân bằng + công thức. */
export function costDetailSheet(w) {
  const wide = w >= 1024;
  if (!wide) return mobileDetailSheet();
  const qm = (q, m) => `<span class="t7cg-qm"><span class="t7-mono">${fmtQty(q)}</span><small class="t7-mono">${esc(moneyWithSpace(m))}</small></span>`;
  const mc = (m, bold = false) => `<span class="t7-mono${bold ? ' t7cg-b' : ''}">${esc(moneyWithSpace(m))}</span>`;
  const tot = { o: sum((l) => l.openingValue), i: sum((l) => l.inboundValue), r: sum((l) => l.rebateValue), s: TOTALS.cogsValue, x: sum((l) => l.lossValueRecorded + l.lossTrueUp), c: TOTALS.closingValue, a: sum((l) => l.lineAdjust) };
  let inner;
  if (wide) {
    const rows = RUN_LINES.map((l) => [`<b class="t7cg-pn">${esc(l.name)}</b>`, qm(l.openingQty, l.openingValue), qm(l.inboundQty, l.inboundValue), mc(l.rebateValue), qm(l.saleQty, l.saleValueRecorded + l.cogsTrueUp),
      qm(l.lossQty, l.lossValueRecorded + l.lossTrueUp), qm(l.closingQty, l.closingValueAfter), mc(l.movingAvgEnd), l.periodicAvg != null ? mc(l.periodicAvg) : '—', `<span class="t7-mono">${esc(signedMoney(l.lineAdjust))}</span>`]);
    rows.push(['<b class="t7cg-pn t7cg-tot">Tổng</b>', mc(tot.o, true), mc(tot.i, true), mc(tot.r, true), mc(tot.s, true), mc(tot.x, true), mc(tot.c, true), '—', '—', `<span class="t7-mono t7cg-b">${esc(signedMoney(tot.a))}</span>`]);
    inner = `<div class="t7cg-hscroll">${table(['Sản phẩm', 'Tồn đầu', 'Nhập', 'Chiết khấu NCC', 'Xuất bán', 'Hao hụt', 'Tồn cuối', 'Bình quân liên hoàn', 'Bình quân cuối kỳ', 'Điều chỉnh'].map((label, i) => ({ label, numeric: i > 0 })), rows, { cls: 't7cg-dtable' })}</div>`;
  } else {
    const kv = (l) => [kvRow('Tồn đầu', `${fmtQty(l.openingQty)} ${l.uom} · ${moneyWithSpace(l.openingValue)}`, { mono: true }), kvRow('Nhập', `${fmtQty(l.inboundQty)} ${l.uom} · ${moneyWithSpace(l.inboundValue)}`, { mono: true }),
      kvRow('Chiết khấu NCC', moneyWithSpace(l.rebateValue), { mono: true }), kvRow('Xuất bán', `${fmtQty(l.saleQty)} ${l.uom} · ${moneyWithSpace(l.saleValueRecorded + l.cogsTrueUp)}`, { mono: true }),
      kvRow('Hao hụt', `${fmtQty(l.lossQty)} ${l.uom} · ${moneyWithSpace(l.lossValueRecorded + l.lossTrueUp)}`, { mono: true }), kvRow('Tồn cuối', `${fmtQty(l.closingQty)} ${l.uom} · ${moneyWithSpace(l.closingValueAfter)}`, { mono: true }),
      kvRow('Bình quân liên hoàn', `${moneyWithSpace(l.movingAvgEnd)}/${l.uom}`, { mono: true }), kvRow('Bình quân cuối kỳ', l.periodicAvg != null ? `${moneyWithSpace(l.periodicAvg)}/${l.uom}` : '—', { mono: true }), kvRow('Điều chỉnh', signedMoney(l.lineAdjust), { mono: true })];
    inner = `<div class="t7-stack12">${RUN_LINES.map((l) => kvTitled(l.name, kv(l))).join('')}</div>`;
  }
  const diff = sum((l) => l.balanceDiff);
  const body = `<div class="t7-pad16all">${inner}${gap(12)}<div class="t7-start">${badge(diff === 0 ? 'Kiểm cân bằng: Khớp' : `Kiểm cân bằng: Lệch ${signedMoney(diff)}`, { tone: diff === 0 ? 'success' : 'warning' })}</div>${gap(8)}
    <p class="t7-small">Tồn đầu + Nhập − Chiết khấu NCC = Giá vốn xuất + Hao hụt + Tồn cuối</p>${gap(16)}<div class="${wide ? 't7-start' : ''}">${button('Đóng', { variant: 'secondary', full: !wide })}</div></div>`;
  return adaptiveSheet(w, body, { title: 'Chi tiết tính' });
}
```

### iPhone — Kết quả (biên lai) + ca khung cũ — `costing.js:403-442`

```js
// ---------------------------------------------------------------- SCR-077 Kết quả công bố (K4ResultPage)
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Biên lai" — cùng kiểu Kết quả kiểm kê .t7kq; CSS thêm .t7kgm): phiếu trắng trên nền canvas —
 * ✓ tròn xanh (Chưa công bố: ! vàng), tiêu đề + câu; 2 ô Điều chỉnh giá vốn xuất | giá trị tồn (âm vàng); đường cắt; "n sản phẩm có điều chỉnh" (tên, cũ → mới, số chênh);
 * meta Kỳ ghi nhận · Phương pháp · Sản phẩm có giá vốn mới · Công bố lúc. Dưới phiếu link "Xem báo cáo lãi gộp ›"; đáy Về giá vốn | Xem báo cáo tồn (Chưa công bố: chỉ Về giá vốn).
 */
function mobileCostResult(state) {
  const warn = state === 'not-published';
  const neg = (x) => (x < 0 ? ' is-neg' : '');
  const adj = RUN_LINES.filter((l) => l.lineAdjust !== 0);
  const title = warn ? 'Chưa công bố giá vốn' : `Đã công bố giá vốn ${periodLabel(NOV)}`;
  const desc = warn ? 'Không có điều chỉnh hoặc phiên bản giá vốn mới.' : 'Phần chênh lệch đã được ghi và giá vốn chính thức mới đã có hiệu lực.';
  const two = warn ? '' : `<dl class="t7kgm-two"><div><dt>Điều chỉnh giá vốn xuất</dt><dd class="t7-mono${neg(TOTALS.cogsAdjust)}">${esc(signedMoney(TOTALS.cogsAdjust))}</dd></div><div><dt>Điều chỉnh giá trị tồn</dt><dd class="t7-mono${neg(TOTALS.valueAdjust)}">${esc(signedMoney(TOTALS.valueAdjust))}</dd></div></dl>`;
  const mid = warn ? '' : `<div class="t7kq-cut" aria-hidden="true"></div><div class="t7kq-mid"><h3>${adj.length} sản phẩm có điều chỉnh</h3><ul>${adj.map((l) => `<li><div class="t7kq-ct"><b>${esc(l.name)}</b><span class="t7-mono t7kgm-sub">${esc(`${unitOrTemp(l.oldOfficial, l.uom)} → ${moneyWithSpace(l.newUnitCost)}/${l.uom}`)}</span></div><b class="t7-mono t7kgm-n${neg(l.lineAdjust)}">${esc(signedMoney(l.lineAdjust))}</b></li>`).join('')}</ul></div>`;
  const meta = warn ? [['Kỳ ghi nhận', periodLabel(NOV), true]] : [['Kỳ ghi nhận', periodLabel(NOV), true], ['Phương pháp', methodCopy(METHOD)[0]], ['Sản phẩm có giá vốn mới', String(CHANGED), true], ['Công bố lúc', '01/12/2026 · 09:41', true]];
  const slip = `<article class="t7kq-slip"><div class="t7kq-top"><span class="t7kq-ic${warn ? ' is-warn' : ''}">${icon(warn ? 'alert' : 'check')}</span><h2>${esc(title)}</h2><p>${esc(desc)}</p>${two}</div>${mid}
    <dl class="t7kq-meta">${meta.map(([k, val, m]) => `<div><dt>${k}</dt><dd${m ? ' class="t7-mono"' : ''}>${esc(val)}</dd></div>`).join('')}</dl></article>`;
  const link = warn ? '' : `<button type="button" class="t7kgm-link">Xem báo cáo lãi gộp ${icon('chevronRight')}</button>`;
  const acts = warn ? button('Về giá vốn', { full: true }) : `<div class="t7kq-acts">${button('Về giá vốn', { variant: 'secondary', full: true })}${button('Xem báo cáo tồn', { full: true })}</div>`;
  return `<div class="t7-page t7kq t7kgm">${appBar('Kết quả công bố giá vốn', { leading: closeBtn() })}<div class="t7-scroll t7kq-scroll">${slip}${link}</div><div class="t7kq-bottom">${acts}</div></div>`;
}
/** state: published | not-published | loading | denied | error */
export function costResultPage(state, v) {
  const wide = v.width >= 1024;
  if (!wide && (state === 'published' || state === 'not-published')) return mobileCostResult(state);
  const T = 'Kết quả công bố giá vốn';
  const k4page = (body) => scaffold({ appbar: appBar(T, { leading: wide ? back() : closeBtn() }), body, placeWidth: wide ? 1120 : v.width, windowWidth: v.width });
  if (state === 'loading') return k4page(`<div class="t7-pad16">${invLoading(['heading', 'card', 'row'])}</div>`);
  if (state === 'error') return k4page(center(invEmpty({ title: 'Không tải được kết quả công bố giá vốn', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })));
  const warn = state === 'not-published';
  const title = warn ? 'Chưa công bố giá vốn' : `Đã công bố giá vốn ${periodLabel(NOV)}`;
  const desc = warn ? 'Không có điều chỉnh hoặc phiên bản giá vốn mới.' : 'Phần chênh lệch đã được ghi và giá vốn chính thức mới đã có hiệu lực.';
  const facts = warn ? [kvRow('Kỳ ghi nhận', periodLabel(NOV), { mono: true })]
    : [kvRow('Kỳ ghi nhận', periodLabel(NOV), { mono: true }), kvRow('Phương pháp', methodCopy(METHOD)[0]), kvRow('Sản phẩm có giá vốn mới', String(CHANGED), { mono: true }),
      kvRow('Điều chỉnh giá vốn xuất', signedMoney(TOTALS.cogsAdjust), { mono: true }), kvRow('Điều chỉnh giá trị tồn', signedMoney(TOTALS.valueAdjust), { mono: true }), kvRow('Công bố lúc', '01/12/2026 · 09:41', { mono: true })];
  const next = warn ? [{ label: 'Về giá vốn', primary: true }] : [{ label: 'Về giá vốn' }, { label: 'Xem báo cáo lãi gộp' }, { label: 'Xem báo cáo tồn', primary: true }];
  const body = `${gap(16)}<div class="t7rc-k4icon${warn ? ' t7st-k4warn' : ''}">${icon(warn ? 'alert' : 'checkCircle')}</div>${gap(12)}<h2 class="t7rc-k4t">${esc(title)}</h2>${gap(4)}<p class="t7-body2 t7-center">${esc(desc)}</p>
    ${gap(16)}${kvGroup(facts)}${gap(16)}${footer(next, wide)}`;
  return k4page(scroll(body));
}
```

### Điều hướng ca — `main.js:154-171`

```js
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
```

### Nhóm nút viên seg — `hub-web.js:57-58`

```js
/** Nhóm nút viên lọc cấp 2 trong thẻ (chốt PA1): items = [[nhãn, số | null, đang chọn]]. Dùng ở Tồn kho, Chính sách tồn. */
export const seg = (items) => `<div class="t7k-seg" role="tablist">${items.map(([l, n, on]) => `<a class="t7k-pill${on ? ' is-on' : ''}" role="tab" aria-selected="${!!on}">${esc(l)}${n != null ? `<em>${n}</em>` : ''}</a>`).join('')}</div>`;
```

### Thanh viên iPhone — `ds.js:196-201`

```js
export const mobileSwitch = (items, on) => `<nav class="t7msw" role="tablist">${items.map((t, i) => `<button type="button" role="tab" aria-selected="${i === on}"${i === on ? ' class="is-on"' : ''}>${esc(t)}</button>`).join('')}</nav>`;
/** Trang iPhone của mục có thanh chuyển, ca đang tải / lỗi / trống: app bar tên mục + ← "Quay về Kho" + thanh viên + thân (+ đáy). */
export const mobileTabPage = (title, sw, body, { cls = '', bottom = '' } = {}) => `<div class="t7-page${cls ? ` ${cls}` : ''}">${appBar(title, { leading: `<button type="button" class="t7-appbar__back" aria-label="Quay về Kho">${icon('arrowLeft')}</button>` })}${sw}${body}${bottom}</div>`;
export const closeBtn = () => `<button type="button" class="t7-appbar__back" aria-label="Đóng">${icon('close')}</button>`;
export const REPORT_TABS = ['Nhập – xuất – tồn', 'Lãi gộp', 'Nhập hàng theo NCC'];
export const VALUE_TABS = ['Giá vốn', 'Chương trình NCC'];
```

### CSS ô icon thẻ web — `styles/t7.css:546-547`

```css
.t7hw-ic { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; border-radius: 8px; background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); font-size: 20px; }
.t7hw-ic--warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
```

### CSS ô icon đỏ — `styles/t7.css:572-572`

```css
.t7hw-ic--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
```

### CSS khối giữa thẻ — `styles/t7.css:684-686`

```css
.t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
.t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS tab Giá trị kho (.t7vl-) — `styles/t7.css:1100-1118`

```css

/* ================================================ Tab Giá trị kho web — chốt Impeccable Live 2026-12-02 (PA2 hai thẻ, valuation-web.js, tiền tố t7vl-) */
.t7vl-head .t7-btn .icon { font-size: 18px; }
.t7vl-table th:first-child, .t7vl-table td:first-child { padding-left: 16px; }
.t7vl-b { display: block; font-weight: 600; line-height: 20px; }
.t7vl-s { display: block; font-size: 12px; line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7vl-s2 { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7vl-pol { display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7vl-pol b { color: var(--c45-v2-text-primary); font-weight: 600; }
.t7vl-pol .icon { font-size: 16px; }
.t7vl-prog { display: flex; flex-direction: column; gap: 4px; }
.t7vl-prog i { display: block; width: 140px; height: 6px; border-radius: 999px; background: var(--c45-v2-surface-subtle); overflow: hidden; }
.t7vl-prog i b { display: block; height: 100%; background: var(--c45-v2-text-info); }
.t7vl-prog small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7vl-head { display: flex; align-items: center; justify-content: space-between; gap: 16px; padding: 14px 16px; }
.t7vl-head h2 { margin: 0 0 2px; font-size: 18px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7vl-more { padding: 10px 16px; }
.t7vl-more a { display: inline-flex; align-items: center; gap: 4px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7vl-more .icon { font-size: 16px; }
```

### CSS trang luồng (.t7rn-) — `styles/t7.css:1175-1213`

```css
.t7rn { display: flex; flex-direction: column; }
.t7rn-wrap { flex: 1; display: flex; flex-direction: column; gap: 16px; padding: 24px 32px; }
.t7rn-wrap--center { align-items: center; }
.t7rn-wrap--center > * { width: 720px; }
.t7rn-head { display: flex; align-items: flex-end; justify-content: space-between; gap: 24px; }
.t7rn-head h1 { margin: 2px 0 0; font-size: 22px; line-height: 32px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rn-crumb { display: inline-flex; align-items: center; gap: 2px; margin-left: -4px; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7rn-crumb .icon { font-size: 18px; }
.t7rn-steps { display: flex; align-items: center; gap: 8px; margin: 0 0 4px; padding: 0; list-style: none; }
.t7rn-steps li { display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t7rn-steps li i { display: grid; place-items: center; width: 22px; height: 22px; border-radius: 50%; border: 1px solid var(--c45-v2-border-strong); font-size: 12px; font-style: normal; font-weight: 700; }
.t7rn-steps li i .icon { font-size: 14px; }
.t7rn-steps li.is-on { color: var(--c45-v2-text-primary); font-weight: 600; }
.t7rn-steps li.is-on i { background: var(--c45-v2-action-primary-default); border-color: var(--c45-v2-action-primary-default); color: #fff; }
.t7rn-steps li.is-done i { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); color: var(--c45-v2-action-primary-default); }
.t7rn-steps .t7rn-sep { width: 24px; height: 1px; background: var(--c45-v2-border-strong); }
.t7rn-card { padding: 0; }
.t7rn-sec { display: flex; flex-direction: column; gap: 10px; padding: 20px 24px; }
.t7rn-sec + .t7rn-sec { border-top: 1px solid var(--c45-v2-border-default); }
.t7rn-sec h2 { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rn-sec h2 i { font-style: normal; color: var(--c45-v2-text-danger); }
.t7rn-sub { margin: 4px 0 0; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rn-list { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
.t7rn-opt { display: flex; align-items: center; gap: 10px; padding: 12px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 10px; text-align: left; cursor: pointer; font: inherit; }
.t7rn-opt:hover { border-color: var(--c45-v2-border-brand); }
.t7rn-opt.is-on { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-surface-brand); }
.t7rn-sec.is-invalid .t7rn-opt { border-color: var(--c45-v2-border-danger); }
.t7rn-radio { flex: 0 0 18px; width: 18px; height: 18px; border: 1.5px solid var(--c45-v2-border-input); border-radius: 50%; }
.t7rn-radio.is-on { border: 5px solid var(--c45-v2-action-primary-default); }
.t7rn-t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.t7rn-t b { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rn-t small { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7rn-opt .t7-badge { align-self: center; }
.t7rn-foot { display: flex; align-items: center; gap: 8px; padding: 12px 32px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7rn-foot > span { flex: 1; margin-right: 8px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); text-align: right; }

/* Hàng thực nhận web — "Như tờ hoá đơn" + ngăn sửa dòng (receipt-lines-web.js, chốt Live 2026-12-02 PA1) */
.t7rn-wrap--wide > * { width: auto; }
.t7rn-wrap--wide .t7rn-head { width: 100%; }
```

### CSS dải việc / thẻ chặn / Chốt kỳ / hộp / Chi tiết tính / kết quả web — `styles/t7.css:1358-1431`

```css
/* Tab Giá trị kho web lần 2 — "Việc cần làm lên đầu" (valuation-web.js, chốt Live 2026-12-02 PA1) */
.t7vp1-todo { display: flex; flex-direction: column; gap: 8px; }
.t7vp1-todo h2 { margin: 0; font-size: var(--sh-fs-md); font-weight: 700; color: var(--c45-v2-text-primary); } .t7vp1-todo h2 em { font-style: normal; margin-left: 4px; color: var(--c45-v2-text-warning); }
.t7vp1-list { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; }
.t7vp1-task { display: flex; align-items: center; gap: 12px; padding: 14px 16px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7vp1-task .t7rn-t { flex: 1; min-width: 0; }
.t7vp1-2 { display: flex; flex-direction: column; gap: 16px; }

.t7vp1-2 .t7vl-table td:first-child { width: 40%; }

/* Giá vốn web ca Cần xử lý — "Việc chặn lên dải" (valuation-web.js, chốt Live 2026-12-02 PA1) */
.t7ca-acts { display: inline-flex; gap: 8px; }
.t7ca-bl { list-style: none; margin: 0; padding: 0; } .t7ca-bl li { display: flex; align-items: center; gap: 10px; padding: 10px 0; } .t7ca-bl li + li { border-top: 1px dashed var(--c45-v2-border-default); }
.t7ca-bl li > span:nth-child(2) { flex: 1; display: flex; flex-direction: column; } .t7ca-bl b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7ca-bl small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7ca-bi { color: var(--c45-v2-text-warning); } .t7ca-bi .icon { font-size: 18px; }
.t7ca1-block { grid-row: span 2; padding: 14px 16px 6px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; }
.t7ca1-block header { display: flex; align-items: center; gap: 12px; padding-bottom: 6px; }

/* Chốt kỳ / cập nhật giá vốn web — "Dải 4 số + bảng sản phẩm" (cost-run-web.js, chốt Live 2026-12-02 PA1) */
.t7cr-sub { margin: 2px 0 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rn-foot > .t7cn-cancel + span, .t7rn-foot > span:first-child + span { flex: 1; text-align: right; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cr-t td:first-child, .t7cr-t th:first-child { padding-left: 20px; } .t7cr-t td:last-child, .t7cr-t th:last-child { padding-right: 20px; } .t7cr-t .is-num { text-align: right; }
.t7cr-t tr.is-chg td { background: var(--c45-v2-surface-canvas); } .t7cr-adj { font-weight: 600; } .t7cr-temp { color: var(--c45-v2-text-warning); }
.t7cr1 { display: flex; flex-direction: column; gap: 16px; }
.t7cr1-strip { display: grid; grid-template-columns: repeat(4, 1fr); background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
.t7cr1-strip > div { display: flex; flex-direction: column; gap: 2px; padding: 14px 20px; } .t7cr1-strip > div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t7cr1-strip span { font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); } .t7cr1-strip b { font-size: 20px; line-height: 30px; font-weight: 600; } .t7cr1-strip .is-w { background: var(--c45-v2-surface-canvas); }
.t7cr-narrow { max-width: 720px; }
/* Chốt kỳ web ca Lần tính mới — "Thẻ khởi động giữa trang" (cost-run-web.js, chốt Live 2026-12-02 PA1) */
.t7cd1 { width: 560px; margin: 24px auto 0; padding: 28px 32px; display: flex; flex-direction: column; align-items: flex-start; gap: 12px; }
.t7cd1 h2 { margin: 4px 0 0; font-size: 20px; font-weight: 700; color: var(--c45-v2-text-primary); } .t7cd1 > p { margin: 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cd1-facts { align-self: stretch; display: grid; grid-template-columns: auto 1fr auto; margin-top: 4px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; }
.t7cd1-facts > div { display: flex; flex-direction: column; gap: 2px; padding: 10px 14px; } .t7cd1-facts > div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t7cd1-facts span { font-size: 12px; color: var(--c45-v2-text-secondary); } .t7cd1-facts b { font-size: var(--sh-fs-sm); font-weight: 600; white-space: nowrap; }
.t7cd1-m { display: flex; gap: 8px; margin: 0 0 8px; font-size: 12px; color: var(--c45-v2-text-secondary); } .t7cd1-m .icon { flex: 0 0 auto; font-size: 16px; } .t7cd1-m b { color: var(--c45-v2-text-primary); }
/* Chốt kỳ web ca Bị chặn — "Giữ khung ca Sẵn sàng" (cost-run-web.js, chốt Live 2026-12-02 PA3) */
.t7cb3-w { display: flex; gap: 12px; padding: 14px 18px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-warning); }
.t7cb3-w.is-ok { background: var(--c45-v2-surface-brand); }
.t7cb3-w b { font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); } .t7cb3-w ul { display: flex; gap: 24px; margin: 4px 0 0; padding: 0; list-style: none; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cb3-dim { opacity: .6; }
/* Hộp Công bố giá vốn web (cost-run-web.js webCostPublishDialog, chốt Live 2026-12-02 PA2) */
.t7cp-d { display: flex; flex-direction: column; max-height: calc(100% - 64px); background: var(--c45-v2-surface-default); border-radius: 16px; box-shadow: var(--c45-v2-elevation-e4); overflow: hidden; }
.t7cp-d > footer { display: flex; justify-content: flex-end; gap: 8px; padding: 14px 24px; border-top: 1px solid var(--c45-v2-border-default); }
.t7cp-h { display: flex; justify-content: space-between; align-items: center; padding: 18px 24px 0; } .t7cp-h h2 { margin: 0; font-size: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7cp-b { display: flex; flex-direction: column; align-items: flex-start; gap: 10px; padding: 10px 24px 20px; overflow: auto; } .t7cp-b > p { margin: 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cp-n { align-self: stretch; display: grid; grid-template-columns: 1fr 1fr; margin-top: 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; }
.t7cp-n > div { display: flex; flex-direction: column; gap: 2px; padding: 12px 16px; } .t7cp-n > div + div { border-left: 1px solid var(--c45-v2-border-default); } .t7cp-n span { font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); } .t7cp-n b { font-size: 20px; line-height: 30px; font-weight: 600; }
.t7cp-cap { margin-top: 8px; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; }
.t7cp-l { align-self: stretch; list-style: none; margin: 0; padding: 0; } .t7cp-l li { display: flex; justify-content: space-between; align-items: center; padding: 10px 0; border-bottom: 1px dashed var(--c45-v2-border-default); } .t7cp-l li > span { display: flex; flex-direction: column; } .t7cp-l b { font-size: var(--sh-fs-sm); font-weight: 600; } .t7cp-l small { font-size: 12px; color: var(--c45-v2-text-secondary); }
/* Hộp Đối chiếu web (cost-run-web.js webCostCompareDialog, chốt Live 2026-12-02 PA2) */
.t7cc-b { align-items: stretch; gap: 12px; }
.t7cc-note { display: flex; gap: 8px; margin: 0; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); } .t7cc-note .icon { flex: 0 0 auto; margin-top: 2px; font-size: 16px; }
.t7cc-t { width: 100%; border-collapse: collapse; font-size: var(--sh-fs-sm); }
.t7cc-t th { padding: 8px 0 8px 12px; border-bottom: 1px solid var(--c45-v2-border-default); font-size: 12px; font-weight: 600; text-align: left; white-space: nowrap; color: var(--c45-v2-text-secondary); }
.t7cc-t td { padding: 10px 0 10px 12px; border-bottom: 1px dashed var(--c45-v2-border-default); } .t7cc-t th:first-child, .t7cc-t td:first-child { padding-left: 0; } .t7cc-t .is-num { text-align: right; } .t7cc-t td b { font-weight: 600; }
.t7cc-t th .t7-badge { margin-left: 4px; vertical-align: 1px; }
/* Chi tiết tính web trong thẻ (cost-run-web.js detailTable, chốt Live 2026-12-02 PA2) */
.t7cd-bal { display: flex; align-items: center; gap: 10px; font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7cd-scroll { overflow-x: auto; }
.t7cd-t { width: 100%; border-collapse: collapse; font-size: var(--sh-fs-sm); }
.t7cd-t th { padding: 8px; border-bottom: 1px solid var(--c45-v2-border-default); background: var(--c45-v2-surface-canvas); font-size: 12px; font-weight: 600; text-align: left; white-space: nowrap; color: var(--c45-v2-text-secondary); }
.t7cd-grp th { padding-bottom: 0; border-bottom: 0; font-size: 11px; text-align: center; text-transform: uppercase; letter-spacing: .02em; } .t7cd-grp th[colspan] { box-shadow: inset 0 -2px 0 var(--c45-v2-border-default); }
.t7cd-t th:first-child, .t7cd-t td:first-child { padding-left: 20px; } .t7cd-t th:last-child, .t7cd-t td:last-child { padding-right: 20px; }
.t7cd-t td { padding: 8px; border-bottom: 1px dashed var(--c45-v2-border-default); vertical-align: top; white-space: nowrap; } .t7cd-t td > b { display: block; font-weight: 600; } .t7cd-t td > small { font-size: 12px; color: var(--c45-v2-text-secondary); }
.t7cd-t .is-num { text-align: right; } .t7cd-qm { display: inline-flex; flex-direction: column; align-items: flex-end; } .t7cd-qm small { font-size: 11px; color: var(--c45-v2-text-secondary); }
.t7cd-t tfoot td { border-top: 2px solid var(--c45-v2-text-primary); border-bottom: 0; font-weight: 700; }
.t7cd-ff { display: flex; }
/* Trang toàn màn web: chân trang dính đáy khi nội dung dài (soát 2026-12-02, phát hiện ở Chi tiết tính) */
.t7rn-foot { position: sticky; bottom: 0; z-index: 3; }
/* Kết quả công bố giá vốn web — hộp 560 (cost-result-web.js, chốt Live 2026-12-02 PA1); dùng lại .t7cp-* */
.t7cs-d { margin-top: 56px; } .t7cs-d > footer { justify-content: flex-start; } .t7cp-h { align-items: flex-start; }
.t7cs-t { display: flex; gap: 12px; align-items: flex-start; } .t7cs-t > span:last-child { display: flex; flex-direction: column; gap: 2px; } .t7cs-t small { font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7cs-dl { display: grid; grid-template-columns: 1fr auto; margin: 0; font-size: var(--sh-fs-sm); } .t7cs-dl dt, .t7cs-dl dd { padding: 9px 0; border-bottom: 1px dashed var(--c45-v2-border-default); } .t7cs-dl dt { color: var(--c45-v2-text-secondary); } .t7cs-dl dd { margin: 0; text-align: right; font-weight: 600; }
.t7cs-d .t7cp-b { align-items: stretch; }
```

### CSS iPhone Giá trị kho / sheet / Chốt kỳ / kết quả — `styles/t7.css:2067-2261`

```css
.t7gv .t7gv-bottom { flex: 0 0 auto; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7gv .t7gv-tools { flex: 0 0 auto; padding: 10px 16px 12px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7gv .t7gv-seg { display: grid; grid-template-columns: 1fr 1fr; padding: 2px; border-radius: 9px; background: var(--c45-v2-neutral-150); }
.t7gv .t7gv-seg button { height: 32px; border: 0; border-radius: 7px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t7gv .t7gv-seg .is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-shadow-1); }
.t7gv .t7gv-seg b { margin-left: 2px; color: var(--c45-v2-text-muted); }
.t7gv .t7gv-scroll { padding: 16px; }
.t7gv .t7gv-task { display: flex; flex-direction: column; align-items: stretch; gap: 4px; width: 100%; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; text-align: left; cursor: pointer; }
.t7gv .t7gv-th { display: flex; justify-content: space-between; align-items: center; margin-bottom: 8px; color: var(--c45-v2-text-secondary); font-size: 20px; }
.t7gv .t7gv-tt { font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7gv .t7gv-ts { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-adj { display: flex; justify-content: space-between; align-items: baseline; margin-top: 14px; padding-top: 12px; border-top: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-adj b { font-size: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7gv .t7gv-note { display: flex; gap: 8px; margin: 12px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-note svg { flex: 0 0 16px; font-size: 16px; }
.t7gv .t7gv-task + .t7gv-task { margin-top: 12px; }
.t7gv .t7gv-empty { padding-top: 32px; }
.t7gv .t7gv-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7gv .t7gv-group li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 60px; padding: 10px 8px 10px 16px; cursor: pointer; }
.t7gv .t7gv-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7gv .t7gv-group li > svg { flex: none; font-size: 18px; color: var(--c45-v2-text-muted); }
.t7gv .t7gv-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7gv .t7gv-t b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7gv .t7gv-t span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-n { flex: none; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
/* Giá vốn iPhone · Hết việc (chốt Impeccable Live 2026-12-05, PA1 "Thẻ xong việc + lần công bố gần nhất") */
.t7gv .t7gv-done { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 28px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); text-align: center; font-size: 32px; color: var(--c45-v2-text-success); }
.t7gv .t7gv-done b { font-size: 16px; line-height: 22px; color: var(--c45-v2-text-primary); }
.t7gv .t7gv-done span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-sec { display: flex; align-items: center; gap: 6px; margin: 20px 4px 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7gv .t7gv-all { display: flex; align-items: center; justify-content: center; gap: 2px; width: 100%; height: 44px; margin-top: 4px; border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7gv .t7gv-all svg { font-size: 16px; }
/* Giá vốn iPhone · Chưa có lần tính (chốt Impeccable Live 2026-12-05, PA1 "Trống trước, phương pháp sau") */
.t7gv .t7gv-first { display: flex; flex-direction: column; align-items: center; gap: 4px; padding: 28px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); text-align: center; }
.t7gv .t7gv-fic { display: grid; place-items: center; width: 48px; height: 48px; margin-bottom: 8px; border-radius: 14px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-fic svg { width: 24px; height: 24px; }
.t7gv .t7gv-first > b { font-size: 16px; line-height: 22px; color: var(--c45-v2-text-primary); }
.t7gv .t7gv-first > span:last-child { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-pol { display: flex; align-items: center; gap: 12px; width: 100%; padding: 14px 12px 14px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); font: inherit; text-align: left; cursor: pointer; }
.t7gv .t7gv-pol > span { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7gv .t7gv-pol small { font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-pol b { font-size: 15px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7gv .t7gv-pol em { font-style: normal; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-pol i { flex: none; display: inline-flex; align-items: center; gap: 2px; font-style: normal; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); }
.t7gv .t7gv-pol i svg { width: 16px; height: 16px; }
.t7gv .t7gv-hint { display: flex; gap: 8px; margin: 10px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7gv .t7gv-hint svg { flex: 0 0 16px; width: 16px; height: 16px; }
/* ---------------------------------------------------------------- Sheet Chọn phương pháp giá vốn iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS + ✓") — costing.js costMethodSheet */
.t7pm.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7pm .t7pm-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7pm .t7pm-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pm .t7pm-head p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7pm .t7pm-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7pm .t7pm-body { padding: 0 16px; }
.t7pm .t7pm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7pm .t7pm-group li { position: relative; display: flex; align-items: center; gap: 12px; min-height: 64px; padding: 12px 16px; cursor: pointer; }
.t7pm .t7pm-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7pm .t7pm-group li > div { flex: 1; display: flex; flex-direction: column; gap: 2px; }
.t7pm .t7pm-group b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7pm .t7pm-group span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7pm .t7pm-group i { flex: 0 0 22px; color: var(--c45-v2-action-primary-default); }
.t7pm .t7pm-group i svg { width: 22px; height: 22px; }
.t7pm .t7pm-act { padding: 16px 16px 0; }
/* ---------------------------------------------------------------- Chốt kỳ / cập nhật giá vốn iPhone · Sẵn sàng (chốt Impeccable Live 2026-12-05, PA1 "Ghi gì khi công bố lên đầu") — costing.js mobileCostRunReady */
.t7crm .t7crm-more { display: grid; place-items: center; width: 40px; height: 40px; margin-right: 4px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
.t7crm .t7crm-bottom { flex: 0 0 auto; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7crm .t7crm-group, .t7crm .t7crm-links { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7crm .t7crm-group li, .t7crm .t7crm-links li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 56px; padding: 10px 16px; }
.t7crm .t7crm-group li + li::before, .t7crm .t7crm-links li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7crm .t7crm-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7crm .t7crm-t b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7crm .t7crm-t span { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-adj { flex: none; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7crm .t7crm-adj.is-neg { color: var(--c45-v2-text-warning); }
.t7crm .t7crm-links { margin-top: 12px; }
.t7crm .t7crm-links li { min-height: 48px; cursor: pointer; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); }
.t7crm .t7crm-links li > span { flex: 1; }
.t7crm .t7crm-links svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-scroll { padding: 16px 16px 24px; }
.t7crm .t7crm-hero { padding: 16px; border-radius: 16px; background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); }
.t7crm .t7crm-hh { display: flex; justify-content: space-between; align-items: center; gap: 8px; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-hero h3 { margin: 14px 0 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-hero dl { margin: 0; display: grid; grid-template-columns: 1fr 1fr; gap: 8px; }
.t7crm .t7crm-hero dl div { display: flex; flex-direction: column; gap: 2px; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-neutral-150); }
.t7crm .t7crm-hero dt { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-hero dd { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7crm .t7crm-hero dd.is-neg { color: var(--c45-v2-text-warning); }
.t7crm .t7crm-hero p { margin: 10px 0 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-two { display: grid; grid-template-columns: 1fr 1fr; margin-top: 12px; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); }
.t7crm .t7crm-two div { display: flex; flex-direction: column; gap: 2px; padding: 10px 14px; }
.t7crm .t7crm-two div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t7crm .t7crm-two small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-two b { font-size: 16px; line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7crm .t7crm-sec { display: flex; justify-content: space-between; align-items: baseline; margin: 20px 4px 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7crm .t7crm-sec span { font-size: var(--sh-fs-xs); font-weight: 500; color: var(--c45-v2-text-secondary); }
.t7crm .t7crm-all { min-height: 48px !important; cursor: pointer; color: var(--c45-v2-text-brand); font-weight: 600; font-size: var(--sh-fs-sm); }
.t7crm .t7crm-all span { flex: 1; }
.t7crm .t7crm-all svg { width: 18px; height: 18px; }
/* ---------------------------------------------------------------- Chốt kỳ iPhone · Lần tính mới (chốt Impeccable Live 2026-12-05, PA2 "Ba bước") — costing.js mobileCostRunDraft */
.t7cdm .t7cdm-bottom { flex: 0 0 auto; display: flex; flex-direction: column; gap: 8px; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7cdm .t7cdm-scroll { padding: 16px 16px 24px; }
.t7cdm .t7cdm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; text-align: left; }
.t7cdm .t7cdm-group li { position: relative; display: flex; justify-content: space-between; align-items: center; gap: 12px; min-height: 48px; padding: 10px 16px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t7cdm .t7cdm-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7cdm .t7cdm-group b { font-size: 15px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cdm .t7cdm-m { display: flex; gap: 8px; margin: 12px 4px 0; font-size: var(--sh-fs-xs); line-height: 17px; color: var(--c45-v2-text-secondary); text-align: left; }
.t7cdm .t7cdm-m svg { flex: 0 0 16px; width: 16px; height: 16px; margin-top: 1px; }
.t7cdm .t7cdm-m b { color: var(--c45-v2-text-primary); }
.t7cdm .t7cdm-steps { flex: 0 0 auto; display: flex; align-items: center; gap: 6px; padding: 12px 16px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t7cdm .t7cdm-steps > div { display: flex; align-items: center; gap: 6px; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-muted); white-space: nowrap; }
.t7cdm .t7cdm-steps i { display: grid; place-items: center; width: 22px; height: 22px; border-radius: 50%; border: 1.5px solid var(--c45-v2-border-strong); font-style: normal; font-size: 11px; }
.t7cdm .t7cdm-steps .is-on { color: var(--c45-v2-text-primary); }
.t7cdm .t7cdm-steps .is-on i { border-color: var(--c45-v2-action-primary-default); background: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); }
.t7cdm .t7cdm-steps > b { flex: 1; height: 1.5px; background: var(--c45-v2-border-default); }
.t7cdm .t7cdm-h { margin: 4px 4px 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7cdm .t7cdm-p { margin: 6px 4px 16px; font-size: var(--sh-fs-sm); line-height: 19px; color: var(--c45-v2-text-secondary); }
/* Chốt kỳ iPhone · Bị chặn (chốt Impeccable Live 2026-12-05, PA1 "Ba bước + việc chặn") — costing.js mobileCostRunBlocked, dùng chung .t7cdm */
.t7cbm .t7cbm-more { display: grid; place-items: center; width: 40px; height: 40px; margin-right: 4px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
.t7cbm .t7cbm-why { margin: 0; text-align: center; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7cbm .t7cbm-act { flex: none; height: 34px; padding: 0 12px; border: 1px solid var(--c45-v2-border-strong); border-radius: 17px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; white-space: nowrap; }
.t7cbm .t7cdm-steps .is-warn { color: var(--c45-v2-text-warning); }
.t7cbm .t7cdm-steps .is-warn i { border-color: var(--c45-v2-icon-warning); background: var(--c45-v2-icon-warning); color: var(--c45-v2-text-inverse); }
.t7cbm .t7cbm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7cbm .t7cbm-group li { position: relative; display: flex; align-items: center; gap: 12px; min-height: 60px; padding: 12px 12px 12px 14px; }
.t7cbm .t7cbm-group li + li::before { content: ''; position: absolute; top: 0; left: 48px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7cbm .t7cbm-group li > div { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7cbm .t7cbm-group b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7cbm .t7cbm-group span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7cbm .t7cbm-ic { flex: 0 0 22px; color: var(--c45-v2-icon-warning); }
.t7cbm .t7cbm-ic svg { width: 22px; height: 22px; }
/* ---------------------------------------------------------------- Sheet Công bố giá vốn iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS") — costing.js mobilePublishSheet */
.t7pbm.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7pbm .t7pbm-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7pbm .t7pbm-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pbm .t7pbm-head p { margin: 4px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7pbm .t7pbm-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7pbm .t7pbm-body { min-height: 0; overflow: auto; padding: 0 16px; }
.t7pbm .t7pbm-sec { margin: 12px 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7pbm .t7pbm-sec:first-child { margin-top: 0; }
.t7pbm .t7pbm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7pbm .t7pbm-group li { position: relative; display: flex; justify-content: space-between; align-items: center; gap: 12px; min-height: 46px; padding: 10px 16px; font-size: var(--sh-fs-md); color: var(--c45-v2-text-secondary); }
.t7pbm .t7pbm-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7pbm .t7pbm-group b { font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7pbm .t7pbm-group .is-neg { color: var(--c45-v2-text-warning); }
.t7pbm .t7pbm-act { padding: 16px 16px 0; }
/* ---------------------------------------------------------------- Sheet Theo sản phẩm iPhone (chốt Impeccable Live 2026-12-05, PA2 "Phân đoạn") — costing.js mobileProductsSheet */
.t7psm.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7psm .t7psm-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7psm .t7psm-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7psm .t7psm-head p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7psm .t7psm-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7psm .t7psm-body { min-height: 0; overflow: auto; padding: 0 16px 8px; }
.t7psm .t7psm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7psm .t7psm-group li { position: relative; display: flex; align-items: center; gap: 10px; min-height: 56px; padding: 10px 16px; }
.t7psm .t7psm-group li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7psm .t7psm-group li > div { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t7psm .t7psm-group li > div b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7psm .t7psm-group li > div span { font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7psm .t7psm-group li > b { flex: none; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7psm .t7psm-group li > em { flex: none; font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-muted); }
.t7psm .is-neg { color: var(--c45-v2-text-warning) !important; }
.t7psm .t7psm-seg { display: grid; grid-template-columns: 1fr 1fr; margin: 0 16px 12px; padding: 2px; border-radius: 9px; background: var(--c45-v2-neutral-150); }
.t7psm .t7psm-seg button { height: 32px; border: 0; border-radius: 7px; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7psm .t7psm-seg .is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: var(--c45-v2-shadow-1); }
.t7psm .t7psm-seg b { margin-left: 2px; color: var(--c45-v2-text-muted); }
/* ---------------------------------------------------------------- Sheet Chi tiết tính iPhone (chốt Impeccable Live 2026-12-05, PA1 "Nhóm iOS") — costing.js mobileDetailSheet */
.t7dtm.t7-sheet { background: var(--c45-v2-surface-canvas); }
.t7dtm .t7dtm-head { display: flex; justify-content: space-between; gap: 12px; padding: 4px 16px 12px; }
.t7dtm .t7dtm-head h2 { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7dtm .t7dtm-head p { display: flex; align-items: center; gap: 6px; margin: 4px 0 0; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t7dtm .t7dtm-x { flex: 0 0 36px; display: grid; place-items: center; width: 36px; height: 36px; margin: -4px -8px 0 0; padding: 0; border: 0; border-radius: 50%; background: var(--c45-v2-neutral-200); color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t7dtm .t7dtm-body { min-height: 0; overflow: auto; padding: 0 16px 8px; }
.t7dtm .t7dtm-form { display: flex; gap: 8px; margin: 0 4px 12px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7dtm .t7dtm-form svg { flex: 0 0 14px; width: 14px; height: 14px; margin-top: 1px; }
.t7dtm .t7dtm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7dtm .t7dtm-group > li { position: relative; display: flex; justify-content: space-between; align-items: center; gap: 12px; min-height: 40px; padding: 8px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7dtm .t7dtm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7dtm .t7dtm-group > li > b { font-size: 13px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7dtm .is-neg { color: var(--c45-v2-text-warning) !important; }
.t7dtm .t7dtm-g + .t7dtm-g { margin-top: 16px; }
.t7dtm .t7dtm-g h3 { display: flex; justify-content: space-between; align-items: baseline; gap: 8px; margin: 0 4px 8px; font-size: 15px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7dtm .t7dtm-g h3 b { font-size: 15px; }
.t7dtm .t7dtm-body { flex: 1 1 auto; }
.t7dtm.t7-sheet { overflow: hidden; }
.t7dtm.t7-sheet > .t7dtm-body { flex: 1 1 auto; min-height: 0; overflow-y: auto; }
/* ---------------------------------------------------------------- SCR-077 Kết quả công bố giá vốn iPhone (chốt Impeccable Live 2026-12-05, PA1 "Biên lai") — costing.js mobileCostResult; dùng chung .t7kq */
.t7kgm .is-neg { color: var(--c45-v2-text-warning) !important; }
.t7kgm .t7kgm-two { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; align-self: stretch; margin: 16px 0 0; }
.t7kgm .t7kgm-two div { display: flex; flex-direction: column; gap: 2px; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-neutral-150); text-align: left; }
.t7kgm .t7kgm-two dt { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7kgm .t7kgm-two dd { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7kgm .t7kq-ct .t7kgm-sub { font-size: 12px; }
.t7kgm .t7kgm-n { flex: none; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7kgm .t7kgm-link { display: flex; align-items: center; justify-content: center; gap: 2px; width: 100%; height: 44px; margin-top: 8px; border: 0; background: transparent; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t7kgm .t7kgm-link svg { font-size: 16px; }
```

### CSS thanh viên iPhone (.t7msw) — `styles/t7.css:2739-2743`

```css
.t7msw { flex: 0 0 auto; display: flex; gap: 8px; padding: 10px 16px 2px; overflow-x: auto; scrollbar-width: none; background: var(--c45-v2-surface-default); }
.t7msw::-webkit-scrollbar { display: none; }
.t7msw button { flex: none; height: 32px; padding: 0 14px; border: 1px solid var(--c45-v2-border-default); border-radius: 16px; background: var(--c45-v2-surface-default); font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t7msw .is-on { border-color: transparent; background: var(--c45-v2-text-primary); color: var(--c45-v2-surface-default); }
.t7msw:has(+ .t7-scroll) { padding-bottom: 12px; border-bottom: 1px solid var(--c45-v2-border-default); }
```
