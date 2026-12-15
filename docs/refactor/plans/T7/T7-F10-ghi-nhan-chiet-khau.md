# T7-F10 Ghi nhận chiết khấu (P4) + kết quả — Implementation Plan

> Phase: 10-8 (Theme 7 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-15, theo mặc định D1–D3) | Làm ✅ | Review ✅
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 7 (Kho & Giá vốn)"; `cases.js:359-377` (P4 9 ca, kết quả 4 ca); `rebate-web.js`, `rebate-result-web.js` (web chốt Live 2026-12-02); `supplier.js:347-463` (`REBATE`, `mobileRebateRecord`, `rebateRecordPage`, `rebateConfirmSheet`, `mobileRebateResult`, `rebateResultPage` — iPhone chốt Live 2026-12-05); `main.js:216-224`; [T7-F1](T7-F1-khung-kho-ton-kho.md) "Thiết kế chung cho T7-F1…F12" + Global Constraints; [T7-F7](T7-F7-kiem-ke-dem-mu-dem-lai-ket-qua.md) (route kết quả = `InventorySubroutePage` hộp trên trang dưới + cờ `StocktakeFinished` cho toast; `InventorySlip`, `InventoryRouterRefresh`, `showInventoryCanvasSheet`); [T7-F8](T7-F8-gia-tri-kho-chot-ky.md) (`InventoryDialogFrame`, `InventoryIconBox`, hộp kết quả `runs/:runId/result`); [T7-F9](T7-F9-chuong-trinh-ncc.md) (`InventoryFlowPage`, `InventoryCenterCard`, P3 hai khổ) — áp nguyên.
> **Phụ thuộc:** làm sau F1–F9 (2026-12-15 cả chín đã làm + review). Dùng: `warehouseUsesWebLayout`, `WarehouseWebCard` (`presentation/hub/`), `InventoryFlowPage` / `InventoryFlowFooter`, `InventoryDialogFrame` (`showClose`), `InventoryIconBox`, `InventoryCenterCard`, `InventorySubroutePage` / `InventorySubrouteScope`, `InventorySlip` / `InventorySlipCut`, `InventoryRouterRefresh`, `InventoryLoading` / `InventoryEmpty` / `InventoryLocked` / `InventoryStale`, `showInventoryTopToast`, `InventoryTextLink` (`patterns/`), `RebateRecordCubit` (giữ hành vi), `ProgramDetailCubit` (`detail.rebate` = `RecordedRebate`), `rebate_rules.dart` (`parseMoneyInput`, `needsOverrideReason`, `stockChangedSincePreview`, …), `formatPercent` / `formatProgramQuantity` (`supplier_program_rules.dart`), `formatDateDdMmYyyy` (`costing_rules.dart`).
> **Không thuộc F10:** P1–P3 (F9), So sánh NCC P5 (F2), báo cáo (F11 / F12). Không đổi SQL: `preview_supplier_rebate` (`20261117001:280-384`) lấy `v_amount := coalesce(p_amount_vnd, v_proposed)` rồi `_rebate_allocation(…, v_amount)` (`:329`, `:363`) — phân bổ theo số tiền nhập, lỗi "luôn dùng đề xuất" chỉ ở prototype; `record_supplier_rebate` cũng dùng `v_amount` (`:543`).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Web (≥ 1024): **P4** trang toàn màn "‹ Kho · Chương trình nhà cung cấp", thân 960 căn giữa, h1 "Ghi nhận chiết khấu" + dòng phụ "<chương trình> · <NCC>"; thẻ dải 4 số (Đã mua · Tổng tiền mua · Mức chiết khấu · Đề xuất xanh); thẻ "Chứng từ chiết khấu" một hàng 3 ô (Số chứng từ * | Ngày chứng từ * 200 | Số tiền ghi nhận * + "✓ Bằng đề xuất" / "Khác đề xuất …"), khác đề xuất thêm "Lý do khác đề xuất *" (ô nhiều dòng); thẻ "Phân bổ (xem trước)" bảng 6 cột tràn mép + dòng Tổng nền canvas; ghi chú ⚠ nền canvas; chân dính "Hủy" | "Ghi nhận <số tiền> đ"; Xác nhận = hộp 520; lỗi ghi = banner đỏ trên chân; chưa đạt / đã ghi nhận nơi khác / lỗi tải = thẻ giữa. **Kết quả web**: không trang riêng — route `rebate/result` vẽ thành hộp 600 trên Chi tiết chương trình (đã ghi nhận) + toast đỉnh "Đã ghi nhận chiết khấu … · bình quân n sản phẩm đã giảm" (chỉ khi vừa ghi): ✓ tiêu đề + câu, 2 ô số, "TỒN KHO ĐÃ ĐỔI" bảng (cũ · mới · Giảm), dl Chứng từ, chân "Về Kho" | "Đóng"; tải / lỗi trong hộp. iPhone: **P4** "Số tiền lên đầu": nền canvas, thẻ đầu ô số tiền chữ 28 viền xanh + Đề xuất | Chênh + dòng căn cứ; nhóm "Chứng từ" (Số chứng từ ô phải, Ngày chứng từ ›, Lý do khi khác đề xuất); "Phân bổ <số tiền> (xem trước)" + chú giải; mỗi sản phẩm thanh hai màu + hai số + bình quân; dòng Tổng; câu ⓘ; đáy một nút "Ghi nhận <số tiền> đ"; Xác nhận = sheet; **Kết quả** "Biên lai" (`InventorySlip`): ✓, "NCC · chương trình", số tiền lớn, 2 ô, đường cắt, "Giá vốn đã đổi" (cũ gạch → mới), meta Chứng từ · Ngày chứng từ, đáy "Về Kho" | "Xem chương trình". Đúng prototype Theme 7 đã chốt.

**Architecture:** Giữ route (`supplier_program_routes.dart`): `:programId/rebate` (P4, `builder`) và `:programId/rebate/result` — đổi sang `pageBuilder` → `InventorySubroutePage` (khổ rộng = hộp 600 trên P3 nằm dưới; hẹp = trang thường), như `stocktakes/:id/result` (F7) và `costing/runs/:runId/result` (F8). Ghi xong (mọi khổ) `context.go('…/rebate/result', extra: RebateRecorded(previewInventoryTotal))` — mở P4 từ P1 hay P3 đều về đúng P3 + hộp. P3 tải lại khi ngăn xếp đổi (`InventoryRouterRefresh`). `RebateRecordPage` / `RebateResultPage` rẽ `warehouseUsesWebLayout` (P4) / `InventorySubrouteScope.isDialog` (kết quả) → `*Wide` / `*Narrow`. Hàm thuần mới `logic/supplier_rebate/rebate_view.dart`. Cubit giữ, chỉ bỏ trạng thái `notOwner` (D3).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system`.

## Bằng chứng (đọc 2026-12-15)

| # | Chỗ | Thấy | Hậu quả nếu không sửa |
|---|---|---|---|
| B1 | `rebate-web.js:36` ca `amount-changed` | Bảng phân bổ web vẫn dùng `R.alloc` (theo **đề xuất** 1.543.500: 1.366.800 + 176.700) khi số tiền là 1.400.000; iPhone (`supplier.js:375-379`) đã sửa "phân bổ theo số tiền đã nhập (bản cũ luôn dùng đề xuất — sai)" | Ảnh web `proto-rebate__amount-changed-1280` sai số; app (`preview(amountVnd:)`) đúng. **Sửa kèm** prototype: tính `alloc` theo `amt` như iPhone, chụp lại (Task 0) |
| B2 | `rebate-web.js:42` hộp Xác nhận | Tiêu đề luôn `vnd(R.proposed)` | Số tiền khác đề xuất vẫn hỏi "Ghi nhận 1.543.500 đ?". App dùng số tiền nhập (`rebate_record_page.dart:88`) — **giữ app**, sửa prototype dùng `amount` (không đổi ảnh: ca `confirm-sheet` = đề xuất) |
| B3 | `rebate-web.js:31` | "Khác đề xuất ${vnd(R.proposed - amt)}" — không dấu; nhập **lớn hơn** đề xuất ra "Khác đề xuất -50.000 đ" (dấu gạch nối ASCII) | Lệch iPhone (`supplier.js:382` "−143.500 đ" / "+…"). D1 |
| B4 | `rebate_record_page.dart:121-124` | Ghi xong `go('…/rebate/result', extra: int?)`; route kết quả `builder` → `RebateResultPage` (`K4ResultPage` "Kết quả") mọi khổ | Web phải là hộp 600 trên P3 + toast (`rebate-result-web.js:2`). Đổi route sang `InventorySubroutePage` + cờ `RebateRecorded` (Q1) |
| B5 | `program_detail_page.dart:68-76` `_onRecordRebate` | `await context.push(rebate)` rồi `cubit.refresh()` | Ghi xong P4 `go` sang kết quả: P3 nằm dưới hộp vẫn trạng thái cũ (Đạt mốc) tới khi `push` trả về; prototype dưới hộp là "Đã ghi nhận". P3 dùng `InventoryRouterRefresh` (Q1d) |
| B6 | `RebateRecordStatus.notOwner` (`rebate_record_state.dart:7`), `rebate_record_page.dart` `_LockedStateBody` | Ca "Không có quyền" | Rà luồng 2026-12-06 bỏ phân vai trò (memory `khong-phan-vai-tro`; `cases.js` không còn ca `not-owner`, chỉ sót trong chú thích `rebate-web.js:19`). D3 |
| B7 | `rebate_record_page.dart`, `rebate_result_page.dart`, `rebate_allocation_view.dart` | `VPageScaffold` + `VField` / `VDatePicker` / `VKeyValueRow` / `K4ResultPage` mọi khổ | Viết lại hai khổ theo prototype đã chốt (Q4–Q8) |
| B8 | `K4ResultPage` (`patterns/k4_result_page.dart`) | Chỉ `rebate_result_page.dart` dùng (`grep -rln K4ResultPage lib`) | F10 thay ⇒ xoá widget + `test/.../patterns/k4_result_page_test.dart` (Q11) |
| B9 | `supplier_rebate_golden_test.dart:327, 336` | Golden G5 `capture_P4_READY_*`, `capture_P4_RESULT_*` (`img/G5-5b/flutter-P4-{READY,RESULT}-{390,1280}.png`) | F10 vẽ lại ⇒ xoá 2 ca + 4 ảnh (như F9 R6); P4 / kết quả mới ở `t7f10_golden_test` |
| B10 | `rebate-result-web.js:11` toast | "Đã ghi nhận chiết khấu 1.543.500 đ · bình quân 2 sản phẩm đã giảm" | n = số sản phẩm có bình quân đổi (`avgCostAfter != avgCostBefore`) — hàm thuần Q3c |
| B11 | `rebate-web.js:13` (`.t7rb-960`), `t7.css:1491` | Thân 960 (không 720 như P2) | `InventoryFlowPage(width: 960)` |

## Cần người dùng duyệt

| # | Câu hỏi | Mặc định Claude chọn | Phương án khác |
|---|---|---|---|
| D1 | **Chữ "Khác đề xuất" web** (B3) | Có dấu như iPhone: nhập ít hơn → "Khác đề xuất −143.500 đ", nhiều hơn → "Khác đề xuất +50.000 đ" (dấu trừ U+2212). **Sửa prototype** `rebate-web.js:31` (`diff = amt − proposed`, dấu như `supplier.js:382`), chụp lại `rebate__amount-changed-1280` | (b) Giữ prototype: số tuyệt đối không dấu "Khác đề xuất 143.500 đ" |
| D2 | **Nút "Về Kho"** (hộp web, biên lai iPhone) | `go('/warehouse')` cả hai khổ (iPhone = Home Kho; web = tab Tồn kho) — như kết quả F4 / F7 | (b) Web về `/warehouse/costing` (tab Giá trị kho, nơi có thẻ Chương trình) |
| D3 | **Không có quyền** (B6) | Bỏ `RebateRecordStatus.notOwner` + `_LockedStateBody` ca quyền; `PERMISSION_DENIED` lúc tải → thẻ lỗi tải (chữ `e.userMessage()`), lúc ghi → banner đỏ trên chân như ca `submit-error` nhưng chữ `e.userMessage()` | (b) Giữ thẻ khoá "Bạn không có quyền ghi nhận chiết khấu" (không có trong prototype) |

## Global Constraints

Áp nguyên Global Constraints của T7-F1 và phần thêm của F2–F9 (chữ nguyên văn, màu `context.vColors`, cỡ chữ ra đúng số + comment dòng CSS, **rule CSS không `font-weight` = w400 — ghi `fontWeight` tường minh ở mọi `VTypography.*.copyWith`** (bẫy F9 R1: `bodySmall` mặc định w500, `caption` w600, `monoNumeric` w500), `<b>` không rule = w700, chữ không ghi `line-height` thì cao dòng **1.55** (F7 R1), số mono `VTypography.monoFontFamily` + `tabularFigures`, ranh giới feature, test sửa file nào chạy cả file, golden viền `foreground`, golden bật `debugDisableShadows = false` khi có bóng (F9 R10), review tự mở từng cặp ảnh). Thêm:

- Token CSS ↔ Flutter như F1 + F8 + F9 (`--sh-fs-xs/sm/md` = 12/13/14; `--c45-v2-surface-canvas` = `background`; `--c45-v2-neutral-150` = `VColors.neutral150`; `--c45-v2-text-brand` = `textBrand`; `--c45-v2-text-danger` = `danger`; `--c45-v2-text-warning` = `warning`; `--c45-v2-action-primary-default` = `primary`; `--c45-v2-border-strong` = `borderStrong`; `--c45-v2-text-muted` = `textMuted`). Icon prototype → DS: `chevronLeft`, `chevronRight`, `check`, `close`, `calendar`, `alert` = `VIcons.warning`, `info`, `error`, `lock`, `coins`, `arrowRight`, `arrowLeft`.
- Không đổi SQL, không sửa `core/router/app_router.dart`, `store_shell.dart`, P1 / P2 (`program_list_*`, `program_form_*`), Theme 3 (`supplier_programs_section.dart`, `program_row_below.dart`).
- P3 không sửa, trừ Q1d (chỉ khi test đỏ). Không đổi bố cục P3.
- Sửa widget dùng chung thì chạy lại **không** `--update-goldens`: `t7f1_golden_test.dart` … `t7f9_golden_test.dart`, `partner_detail_golden_test.dart`, `supplier_rebate_golden_test.dart` (đã bỏ ca P4 — B9) — ảnh cũ không đổi.
- Ô nhập thật (không phải hộp giả như prototype): số tiền iPhone là `TextField` vẽ theo `.t7rbm-big`; số chứng từ iPhone theo `.t7rbm-in`; lý do iPhone theo `.t7rbm-area`; ngày dùng `showDatePicker` (`firstDate` = ngày bắt đầu chương trình, `lastDate` = hôm nay — giữ `documentDateError`).
- Số tiền: ô nhập định dạng nhóm nghìn khi gõ (giữ `parseMoneyInput` + formatter hiện có của `rebate_record_page.dart`); chân / nút / tiêu đề dùng số đã nhập (B2).

## Quyết định

| # | Quyết định | Nguồn |
|---|---|---|
| Q1 | **Route + luồng** (`supplier_program_routes.dart`): (a) `rebate` giữ `builder` → `RebateRecordPage`. (b) `rebate/result` đổi `pageBuilder` → `InventorySubroutePage<void>(key: state.pageKey, name: state.name, maxWidth: 600, topInset: 72 /* shell.css:112 (16) + t7.css:1427 (56), như F8 */, centerWithinBounds: true, background: context.vColors.background, child: RebateResultPage(programId, recorded: state.extra is RebateRecorded ? state.extra : null))`. (c) Ghi xong (cubit `recorded`) mọi khổ: `context.go('/warehouse/supplier-programs/$id/rebate/result', extra: RebateRecorded(previewInventoryTotal: previewMatchesResult ? preview.inventoryPartTotal : null))` — ngăn xếp thành P1 → P3 → kết quả. (d) **Chỉ khi** test `record_from_detail_refreshes_underlay` (Task 8) đỏ — tức P3 dưới hộp vẫn trạng thái cũ sau `go` (go_router 17 có thể dựng lại P3 với cubit mới, khi đó không cần sửa): `ProgramDetailPage` thêm `InventoryRouterRefresh` → `onRouteStackChanged` = `cubit.refresh()` khi URI thành `…/rebate/result`; ghi vào Kết quả đã cần hay không. Không thì giữ nguyên P3 (F9 vừa review xong). (e) Hộp / biên lai: "Đóng" (web) / "Xem chương trình" (iPhone) → `canPop` ? `pop` : `go('/warehouse/supplier-programs/$id')`; "Về Kho" → D2; iPhone ✕ app bar = "Xem chương trình". (f) P4 web "Hủy" / crumb, iPhone ←: `canPop` ? `pop` : `go('/warehouse/supplier-programs/$id')` (giữ `_back`). (g) Thẻ giữa "Về chương trình" / "Xem chương trình" → như (f). (h) Mở thẳng `…/rebate/result` không `extra` (tải lại trang) → hộp / biên lai không toast, không câu "Tồn đã đổi" | `cases.js:372-377`, `rebate-result-web.js:2`, F7 Q, F8 Q1c |
| Q2 | **Cờ + cubit**: `class RebateRecorded { const RebateRecorded({this.previewInventoryTotal}); final int? previewInventoryTotal; }` ở `logic/supplier_rebate/rebate_view.dart`. Cubit giữ nguyên luồng `submit` → `confirming` → `confirm`; D3: bỏ `RebateRecordStatus.notOwner`; `permissionDenied` lúc tải → `loadError` (giữ `errorCode`), lúc ghi → `ready` + `errorCode` (banner chữ `AppException.userMessage()`) | B6, D3 |
| Q3 | **Hàm thuần** `logic/supplier_rebate/rebate_view.dart`: (a) `String rebateAmountDiffText(int amount, int proposed)` → `amount == proposed` ⇒ `'Bằng đề xuất'`; khác ⇒ `'${amount < proposed ? '−' : '+'}${formatVnd((amount - proposed).abs())}'` (iPhone ô Chênh; web "Khác đề xuất " + chuỗi — D1). (b) `String rebateBasisLine(RebatePreview p)` → `'${formatPercent(p.rebatePercent)}% × ${formatVnd(p.baseAmountVnd)} tiền mua · đã mua ${formatProgramQuantity(p.progressQty)} / ${formatProgramQuantity(p.targetQty)} ${p.uom} · ${p.supplierName}'` (`supplier.js:383`). (c) `int rebateAvgChangedCount(List<RebateAllocation> a)` → số dòng `avgCostBefore != null && avgCostAfter != null && avgCostAfter != avgCostBefore`; `String rebateRecordedToast(RecordedRebate r)` → `'Đã ghi nhận chiết khấu ${formatVnd(r.rebateAmountVnd)} · bình quân $n sản phẩm đã giảm'` (B10; n = 0 ⇒ bỏ đoạn sau "·"). (d) `String rebateResultSentence(String supplier, String program, int amount)` → `'${formatVnd(amount)} từ $supplier cho chương trình "$program".'` (`rebate-result-web.js:26`). (e) `String rebateAvgText(num before, num after)` → `'${groupPlain(before)} → ${groupPlain(after)}'` (web bảng) và `rebateAvgLine(..., uom)` → `'Bình quân … → … đ/$uom'` (iPhone). (f) `int rebateConfirmProductCount(RebatePreview p)` → số phân bổ `inventoryPartVnd > 0` (`rebate-web.js:42`). `formatVnd` = `'${groupPlain(v)} đ'`, `null` → `'—'` (server che số) | `rebate-web.js`, `supplier.js:368-403` |
| Q4 | **Web P4** `presentation/supplier_rebate/rebate_record_wide.dart` (`RebateRecordWide`) trong `InventoryFlowPage(crumb: 'Kho · Chương trình nhà cung cấp', title: 'Ghi nhận chiết khấu', subtitle: '${p.programName} · ${p.supplierName}', width: 960 /* t7.css:1491 */)`; thân cột gap 12 (`.t7pf1`, `t7.css:1445`): (a) **dải số** `WarehouseWebCard` + lưới 4 cột bằng nhau, vạch dọc 1 `borderDefault` giữa ô (`.t7cr1-strip`, `t7.css:1382-1384`; `.t7rb2-n { border: 0 }` — viền là của thẻ); ô đệm 14/20, khe 2; nhãn 12 w600 `textSecondary`; số mono 20/28 w600 không xuống dòng (`t7.css:1501` đè 1384); ô 4 số `textBrand`. Số: "312 / 300 hộp", `formatVnd(base)`, "3%", `formatVnd(proposed)`. (b) **thẻ Chứng từ** (`.t7pd-c`, `t7.css:1478`): đầu đệm 16/20/0 h2 14 w700; thân đệm 12/20/18 gap 12; hàng lưới `1fr 200 1fr` khe 12 căn trên (`.t7rb2-3`); mỗi ô (`.t7pd-f` gap 6): nhãn `.t7-label` + " *" `danger` (`.t7rb-req`), ô `.t7-input` cao 44 (F9 `_Field` khuôn), lỗi `.t7-error` đỏ dưới ô (margin-top 0). Ô Số chứng từ gợi ý "VD: CK-2026-11"; ô Ngày mono + `VIcons.calendar` 18 bên phải, bấm mở `showDatePicker`; ô Số tiền mono + hậu tố "đ"; dưới ô số tiền: bằng → `VIcons.check` 14 + "Bằng đề xuất" 12 w600 `textBrand` khe 4 (`.t7rb-eq`), khác → "Khác đề xuất " + Q3a 12 w600 `warning` (`.t7rb-diff`), lỗi số tiền thay dòng này. Khác đề xuất → hàng mới "Lý do khác đề xuất *" ô nhiều dòng (`.t7rb-ta`: đệm 8/12, `minLines: 2`), gợi ý "VD: NCC trừ phần hàng trả lại". (c) **thẻ "Phân bổ (xem trước)"**: bảng tràn mép (`.t7pd-rt`: lề −20, ô đầu / cuối đệm 20) chữ 13 (`.t7rb-t`), ô đệm ngang 8, cột Sản phẩm `min-width 140` chữ đậm (`.t7vl-b`), cột số phải mono không xuống dòng, tiêu đề số được xuống dòng (`t7.css:1503`); cột: Sản phẩm · Tồn / mua · Chiết khấu (đ) · Giảm giá trị tồn (đ) · Giảm giá vốn (đ) · Bình quân (đ/<đơn vị>); `tfoot` "Tổng" w700 nền `background` (Chiết khấu / tồn / giá vốn tổng). Đang tính lại xem trước (`previewLoading`) → thân bảng mờ 0.5 (không khung xương). Lỗi xem trước → `VBanner` đỏ chữ `userMessage` thay bảng. (d) **ghi chú** `.t7rb-note`: đệm 10/12 bo 8 nền `background`, `VIcons.warning` 16 `warning`, chữ 12/18 `textSecondary` "Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được." (e) **chân** `InventoryFlowFooter`: trái `InventoryTextLink('Hủy')`, phải `VButton('Ghi nhận ${formatVnd(amount)}')` (số chưa hợp lệ → "Ghi nhận"); đang ghi → nút xoay; `submit-error` / lỗi khác → `VBanner(tone: VComponentTone.danger, title: 'Không ghi nhận được chiết khấu. Thử lại.')` chiếm cả hàng trên qua `InventoryFlowFooter.banner` (Q9c). (f) **ca khác**: `loading` → 3 thẻ khung xương như `rebate-web.js:21` (48 / 18+40 / 140, đệm 20 gap 12 — `.t7pf-sk`); `error` → `InventoryCenterCard(VIcons.error, danger, 'Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')`; `notReached` → `(VIcons.lock, warn, 'Chương trình chưa đạt mốc hoặc đã ghi nhận.', action 'Về chương trình')`; `stale` → `(VIcons.warning, warn, 'Chương trình đã được ghi nhận chiết khấu', 'Có người vừa ghi nhận chiết khấu cho chương trình này.', 'Xem chương trình')` — các ca này không chân | `rebate-web.js:11-40`, `t7.css:1382-1503` |
| Q5 | **Web hộp Xác nhận** `showRebateConfirmDialog` (`rebate_confirm_dialog.dart`): `InventoryDialogFrame(width: 520, showClose: false, leading: InventoryIconBox(icon: VIcons.warning, tone: InventoryIconTone.warn), title: 'Ghi nhận chiết khấu ${formatVnd(amount)}?', subtitle: 'Giá trị tồn và bình quân của $n sản phẩm sẽ giảm. Không hoàn tác được.', body: null, footer: [Spacer, VButton(variant: VButtonVariant.secondary, 'Huỷ'), VButton('Ghi nhận')])`, đầu đệm đáy 20 (`.t7pf-endd .t7cp-h`, `t7.css:1468`); nền mờ như hộp Kết thúc F9 (`neutral900` 0.48) | `rebate-web.js:41-43` |
| Q6 | **iPhone P4** `rebate_record_narrow.dart`: `Scaffold(background)`, `VAppBar('Ghi nhận chiết khấu', leading ←)`; cuộn đệm 12/16/24 (`.t7rbm-scroll`): (a) **thẻ đầu** `.t7rbm-hero` (đệm 16, viền 1 `borderDefault`, bo 14, nền `surface`): nhãn "Số tiền ghi nhận *" 12 w700 `textSecondary` (* `danger`); ô `.t7rbm-big` (margin-top 8, đệm 6/12, viền 1.5 `primary`, bo 10, `Row` căn baseline): `TextField` mono 28/38 w700 + "đ" 15 `textSecondary`; lưới 2 ô khe 8 margin-top 10 (`.t7rbm-cmp`): ô đệm 8/10 bo 8 nền `neutral150`, dt 12 `textSecondary`, dd mono 15 w700 — "Đề xuất" = `formatVnd(proposed)`, "Chênh" = Q3a (khác → `warning`; bằng → "Bằng đề xuất" 13 w600 `textSecondary`, không mono); dòng căn cứ Q3b 12/16 `textSecondary` margin-top 10 (số mono). Lỗi số tiền → viền ô đỏ + câu `.t7rbm-err` dưới thẻ. (b) **"Chứng từ"** nhãn mục `.t7rbm-sec` (margin 20/4/8, 12/16 w700 `textSecondary`); nhóm `.t7rbm-group` (viền 1, bo 12, nền `surface`; dòng đệm 10/12/10/16, vạch giữa dòng thụt trái 16; dòng `.t7rbm-form` cao tối thiểu 52 gap 10 chữ 13): "Số chứng từ *" nhãn 120 `textPrimary` + ô `.t7rbm-in` (cao 38, đệm 0/10, viền 1 `borderStrong`, bo 8; giá trị mono 14 w600, gợi ý "VD: CK-2026-11" 14 `textMuted`); "Ngày chứng từ *" + giá trị mono 14 w600 phải + `chevronRight` 18 `textMuted`, bấm mở `showDatePicker`; khác đề xuất → "Lý do khác đề xuất *" nhãn cả hàng + ô `.t7rbm-area` cao 72 đệm trên 8, gợi ý "VD: NCC trừ hàng trả lại". Có lỗi → viền nhóm + ô lỗi đỏ, câu lỗi 12/16 `danger` dưới nhóm (margin 6/4/0; nhiều lỗi → mỗi câu một dòng theo thứ tự trường). (c) **"Phân bổ <số tiền> (xem trước)"** nhãn mục, phải chú giải 500: ô 8×8 bo 2 `primary` "tồn", khe 6, ô `warning` "giá vốn" (`.t7rbm-lg`); nhóm `.t7rbm-alloc`: mỗi sản phẩm — hàng tên 15/20 w600 | số phần mono 15 w600 (`.t7rbm-ah`); thanh cao 8 bo 4 margin-top 10, hai đoạn `flex` theo `inventoryPartVnd` / `cogsPartVnd` khe 2 (đoạn = 0 thì bỏ); hàng hai số mono 12 `textSecondary` hai đầu margin-top 4; "Bình quân … → … đ/<đvt>" mono 12 `textSecondary` margin-top 6; dòng cuối "Tổng" | "tồn … · giá vốn …" 12 w700 nền `neutral150` (`.t7rbm-tot`). (d) câu ⓘ `.t7rbm-note` (margin 12/4/0, `VIcons.info` 14, 12/16 `textSecondary`) chữ như Q4d. (e) **đáy** `.t7rbm-bottom` (đệm 12/16/30 → `SafeArea` đáy thay 30, nền `surface`, vạch trên): lỗi ghi → `VBanner(tone: danger)` margin-bottom 8; `VButton('Ghi nhận ${formatVnd(amount)}', full)`. (f) ca khác giữ khung cũ (`supplier.js:403-411`): `loading` → `InventoryLoading([card, row, card])`; `error` → `InventoryEmpty('Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', 'Thử lại')`; `notReached` → `InventoryLocked('Chương trình chưa đạt mốc hoặc đã ghi nhận.')` + 12 + `VButton(variant: VButtonVariant.secondary, 'Về chương trình')` căn trái; `stale` → `InventoryStale('Chương trình đã được ghi nhận chiết khấu', action 'Xem chương trình')` | `supplier.js:361-403`, `t7.css:2387-2436` |
| Q7 | **iPhone sheet Xác nhận**: giữ `showRebateConfirmSheet` (đổi sang `showInventoryCanvasSheet` nếu ảnh lệch): tiêu đề "Ghi nhận chiết khấu <số tiền>?", câu Q5, hai nút full "Huỷ" (secondary) | "Ghi nhận" khe 8 | `supplier.js:437-438` |
| Q8 | **Kết quả**: `RebateResultPage` giữ `ProgramDetailCubit` (đọc `detail.rebate`); rẽ `InventorySubrouteScope.maybeOf(context)?.isDialog`. (a) **Web** `rebate_result_dialog.dart` (`RebateResultDialog`): `InventoryDialogFrame(width: 600, leading: InventoryIconBox(icon: VIcons.check, tone: InventoryIconTone.brand), title: 'Đã ghi nhận chiết khấu', subtitle: Q3d, showClose: true, footerStart: true, footer: [VButton(variant: VButtonVariant.tertiary, 'Về Kho'), Spacer, VButton('Đóng')])`; thân: `InventoryStatPair` 2 ô (`.t7cp-n`, `t7.css:1403-1404`: margin-top 6, viền 1 bo 10, ô đệm 12/16 gap 2, vạch dọc giữa; nhãn 12 w600 `textSecondary`; số mono 20/30 **w600**) "Giảm giá trị tồn" | "Giảm giá vốn hàng đã bán"; ca tồn đã đổi (`stockChangedSincePreview`) → câu `.t7rx-note` (`VIcons.info` 16, 12 `textSecondary`, gap 8) "Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại."; nhãn mục "TỒN KHO ĐÃ ĐỔI" (`.t7cp-cap`: margin-top 8, 12 w700 `textSecondary` chữ hoa); bảng `.t7rx-t` (13, viền 1 bo 8, dòng cuối không vạch) cột Sản phẩm (đậm) · Bình quân cũ (đ/<đvt>) · Bình quân mới (số **w700**) · Giảm (`−…` `textBrand` w600, `.t7rx-dn`); dl "Chứng từ" | "CK-… · dd/MM/yyyy" mono (`.t7cs-dl`, như F8). Toast: `recorded != null` → `showInventoryTopToast(Q3c)` một lần sau khung đầu khi dữ liệu sẵn (khuôn `StocktakeResultPage._maybeShowToast`). Tải → `InventoryDialogFrame(leading: InventoryIconBox(icon: VIcons.coins, tone: InventoryIconTone.neutral), title: 'Kết quả ghi nhận chiết khấu', body: khung xương 76 bo 10 + 96 bo 8, footer: [Spacer, VButton('Đóng')])`; lỗi → `(VIcons.error danger, 'Không tải được kết quả chiết khấu', subtitle 'Kiểm tra kết nối rồi thử lại.', footer [Spacer, VButton(variant: VButtonVariant.secondary, 'Đóng'), VButton('Thử lại')])`. (b) **iPhone** `rebate_result_narrow.dart`: `Scaffold`, `VAppBar('Kết quả', leading: ✕)` (`closeBtn`), cuộn `.t7kq-scroll` + `InventorySlip(icon: check, title: 'Đã ghi nhận chiết khấu', desc: '<NCC> · <chương trình>', amount: InventorySlipAmount('Số tiền ghi nhận', formatVnd(amount)) + `InventorySlipStatPair` (`.t7kgm-two`, `t7.css:2254-2257`: margin-top 16, khe 8; ô đệm 10/12 bo 10 nền `neutral150`; dt 12/16 `textSecondary`; dd mono 20/26 w700) "Giảm giá trị tồn" | "Giảm giá vốn đã bán", middle: "Giá vốn đã đổi" + mỗi sản phẩm (tên đậm + "Bình quân · <đvt>"; phải mono `before` gạch → `arrowRight` → `after` đậm — khuôn `.t7kq-ct/.t7kq-cn` F7), meta: [('Chứng từ', doc, mono), ('Ngày chứng từ', dd/MM/yyyy, mono)])`; tồn đã đổi → câu `.t7kgm-chg` (margin-top 8, 12/16 `textSecondary`) cuối meta qua `InventorySlip.metaFooter` (Q9d); đáy `.t7kq-bottom` hai nút full "Về Kho" (secondary) | "Xem chương trình". Tải → app bar "Kết quả" **không ✕**, `InventoryLoading([text, card, row])`; lỗi → `InventoryEmpty('Không tải được kết quả chiết khấu', …, 'Thử lại')` | `rebate-result-web.js`, `supplier.js:440-463` |
| Q9 | **Dùng chung**: (a) `InventoryStatPair` (`patterns/inventory_stat_pair.dart`, `.t7cp-n`) — mới; **không** đổi `cost_result_dialog.dart` (F8 giữ, tránh đổi golden). (b) `InventorySlipStatPair` — tách `_SlipAdjBox` (`costing/widgets/cost_result_slip.dart:260`) thành widget công khai trong `inventory_slip.dart`, tham số `label`, `value` (chuỗi), `warn`; `CostResultSlip` dùng lại (ảnh F8 không đổi). (c) `InventoryFlowFooter` thêm `banner` (Widget?, vẽ cả hàng trên hàng nút, cách 8 — `.t7rb-ferr`): `warning` hiện chỉ là dòng chữ vàng có icon (`inventory_flow_page.dart:328-365`), không vẽ được banner đỏ; mặc định `null`, ảnh F5–F9 không đổi. (d) `InventorySlip` thêm `metaFooter` (Widget?, dưới hàng meta) cho câu "Tồn đã đổi…"; mặc định `null`, ảnh F7 / F8 không đổi | — |
| Q10 | **Giữ hành vi**: debounce xem trước theo số tiền, khoá idempotency khi thử lại, `documentDateError` (không trước ngày bắt đầu, không sau hôm nay), `rebateAmountError` (≤ tổng tiền mua), `overrideReasonError`, `stale` khi `PROGRAM_NOT_REACHED` lúc ghi | `rebate_record_cubit.dart` |
| Q11 | **Xoá / viết lại**: xoá `rebate_allocation_view.dart`, `patterns/k4_result_page.dart` + `test/.../patterns/k4_result_page_test.dart`, `_LockedStateBody` ca quyền, 2 ca golden + 4 ảnh G5-5b P4 (B9), thư mục `test/.../supplier_rebate/failures/`; viết lại `rebate_record_page.dart` (khung rẽ khổ), `rebate_result_page.dart`, `rebate_record_page_test.dart`, `rebate_result_page_test.dart`, ca P4 trong `supplier_rebate_flow_test.dart`; giữ `rebate_confirm_sheet.dart` (iPhone) | B7–B9 |

## Ảnh

Nguồn: `specs/themes/theme-07/03.design/prototype/html/tools/proto-final/{iphone,web}/rebate*.png` **chụp 2026-12-15 09:27–09:31**, đã chép `img/T7-F10/` (26 ảnh). Task 0 chụp lại `rebate__amount-changed` web sau khi sửa prototype (B1, D1). Cột Flutter: golden Task 9.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| rebate__default | ![](img/T7-F10/proto-rebate__default-390.png) | ![](img/T7-F10/flutter-rebate__default-390.png) | ![](img/T7-F10/proto-rebate__default-1280.png) | ![](img/T7-F10/flutter-rebate__default-1280.png) |
| rebate__amount-changed | ![](img/T7-F10/proto-rebate__amount-changed-390.png) | ![](img/T7-F10/flutter-rebate__amount-changed-390.png) | ![](img/T7-F10/proto-rebate__amount-changed-1280.png) | ![](img/T7-F10/flutter-rebate__amount-changed-1280.png) |
| rebate__errors | ![](img/T7-F10/proto-rebate__errors-390.png) | ![](img/T7-F10/flutter-rebate__errors-390.png) | ![](img/T7-F10/proto-rebate__errors-1280.png) | ![](img/T7-F10/flutter-rebate__errors-1280.png) |
| rebate__confirm-sheet | ![](img/T7-F10/proto-rebate__confirm-sheet-390.png) | ![](img/T7-F10/flutter-rebate__confirm-sheet-390.png) | ![](img/T7-F10/proto-rebate__confirm-sheet-1280.png) | ![](img/T7-F10/flutter-rebate__confirm-sheet-1280.png) |
| rebate__submit-error | ![](img/T7-F10/proto-rebate__submit-error-390.png) | ![](img/T7-F10/flutter-rebate__submit-error-390.png) | ![](img/T7-F10/proto-rebate__submit-error-1280.png) | ![](img/T7-F10/flutter-rebate__submit-error-1280.png) |
| rebate__not-reached | ![](img/T7-F10/proto-rebate__not-reached-390.png) | ![](img/T7-F10/flutter-rebate__not-reached-390.png) | ![](img/T7-F10/proto-rebate__not-reached-1280.png) | ![](img/T7-F10/flutter-rebate__not-reached-1280.png) |
| rebate__stale | ![](img/T7-F10/proto-rebate__stale-390.png) | ![](img/T7-F10/flutter-rebate__stale-390.png) | ![](img/T7-F10/proto-rebate__stale-1280.png) | ![](img/T7-F10/flutter-rebate__stale-1280.png) |
| rebate__loading | ![](img/T7-F10/proto-rebate__loading-390.png) | ![](img/T7-F10/flutter-rebate__loading-390.png) | ![](img/T7-F10/proto-rebate__loading-1280.png) | ![](img/T7-F10/flutter-rebate__loading-1280.png) |
| rebate__error | ![](img/T7-F10/proto-rebate__error-390.png) | ![](img/T7-F10/flutter-rebate__error-390.png) | ![](img/T7-F10/proto-rebate__error-1280.png) | ![](img/T7-F10/flutter-rebate__error-1280.png) |
| rebate-result__done | ![](img/T7-F10/proto-rebate-result__done-390.png) | ![](img/T7-F10/flutter-rebate-result__done-390.png) | ![](img/T7-F10/proto-rebate-result__done-1280.png) | ![](img/T7-F10/flutter-rebate-result__done-1280.png) |
| rebate-result__stock-changed | ![](img/T7-F10/proto-rebate-result__stock-changed-390.png) | ![](img/T7-F10/flutter-rebate-result__stock-changed-390.png) | ![](img/T7-F10/proto-rebate-result__stock-changed-1280.png) | ![](img/T7-F10/flutter-rebate-result__stock-changed-1280.png) |
| rebate-result__loading | ![](img/T7-F10/proto-rebate-result__loading-390.png) | ![](img/T7-F10/flutter-rebate-result__loading-390.png) | ![](img/T7-F10/proto-rebate-result__loading-1280.png) | ![](img/T7-F10/flutter-rebate-result__loading-1280.png) |
| rebate-result__error | ![](img/T7-F10/proto-rebate-result__error-390.png) | ![](img/T7-F10/flutter-rebate-result__error-390.png) | ![](img/T7-F10/proto-rebate-result__error-1280.png) | ![](img/T7-F10/flutter-rebate-result__error-1280.png) |

Ảnh thêm (không có proto): `flutter-rebate__default-1024.png` (bảng 6 cột ở 1024 — cột không cắt chữ), `flutter-rebate-result__done-1024.png`.

### Đối chiếu ảnh

Số đo thật trích từ PNG (lần 2, sau khi sửa R1–R3):

| Cặp | Bề rộng thẻ / vị trí hộp | Cao dòng đầu / thân / Tổng bảng (px) | Ghi chú |
|---|---|---|---|
| `rebate__default-1280` | proto 718 (viền 720) · flutter **718** (viền **720**) | proto 40 / 56 / 56 / 56 · flutter **51 / 56 / 56 / 56** | Strip đủ chữ (`312 / 300 hộp`, `51.450.000 đ`); nhãn `Mức chiết khấu` xuống 2 dòng; đầu bảng 51 (pad 8+8 + chữ 2 dòng); chữ ô thân 14 |
| `rebate__amount-changed-1280` | proto 718 · flutter **718** | flutter **51 / 56 / 56 / 56** | Đủ số Nobivac `1.239.728 / 595.069 / 644.659 / 185.000 → 180.041`, `"Khác đề xuất −143.500 đ"`, ô Lý do, nút `Ghi nhận 1.400.000 đ` |
| `rebate__errors-1280` | proto 718 · flutter **718** | flutter **51 / 56 / 56 / 56** | Viền đỏ ô Số chứng từ + lỗi `"Nhập số chứng từ"` dưới ô |
| `rebate__confirm-sheet-1280` | proto 718 (hộp 520) · flutter **718** (hộp **520**) | — | Không nút ×, icon cảnh báo vàng, tiêu đề dùng số tiền nhập |
| `rebate__submit-error-1280` | proto 718 · flutter **718** | flutter **51 / 56 / 56 / 56** | Banner đỏ cả hàng trên chân (mẫu golden dùng mã `periodClosed`) |
| `rebate__not-reached-1280` | proto 718 · flutter **718** | — | Thẻ giữa khoá vàng + `"Về chương trình"` |
| `rebate__stale-1280` | proto 718 · flutter **718** | — | Thẻ giữa cảnh báo vàng + `"Xem chương trình"` |
| `rebate__loading-1280` | proto 718 · flutter **718** | — | 3 thẻ khung xương (48 / 18+40 / 140) |
| `rebate__error-1280` | proto 718 · flutter **718** | — | Thẻ giữa lỗi đỏ + `"Thử lại"` |
| `rebate__default-1024` | flutter **718** (viền **720**) | flutter **51 / 56 / 56 / 56** | Bảng 6 cột không cắt chữ, không tràn ở 1024 |
| `rebate-result__done-1280` | hộp 600: proto `top_y = 166` · flutter **`top_y = 166`** (lệch 0 px) | flutter **45 / 56 / 56** | Toast đỉnh 580; 2 ô số; chữ ô thân 14; cột Giảm xanh; dl Chứng từ; Về Kho \| Đóng |
| `rebate-result__stock-changed-1280` | hộp 600: flutter **`top_y = 150`** | flutter **45 / 56 / 56** | Canh giữa trong vùng `72…800−16`; có câu ⓘ tồn đã đổi |
| `rebate-result__loading-1280` | hộp 600: flutter **`top_y = 256`** | — | Canh giữa trong vùng `72…800−16`; icon coins xám, 2 khung xương |
| `rebate-result__error-1280` | hộp 600: flutter **`top_y = 346`** | — | Canh giữa trong vùng `72…800−16`; icon lỗi đỏ, Đóng \| Thử lại |
| `rebate-result__done-1024` | hộp 600: flutter **`top_y = 166`** | flutter **45 / 56 / 56** | Toast + hộp gọn trong 1024 |
| iPhone `rebate__*-390` (9 ca) | 390 | — | Không đổi từ lần 1 (đã bỏ viền trong `TextField`) |
| iPhone `rebate-result__*-390` (4 ca) | 390 | — | Không đổi từ lần 1 (`loading-390` theo Q8b không ✕; `done-390` 2 nút đáy ngang) |

## Bảng "Đang làm gì"

| Chỗ | Hiện tại | Sau F10 |
|---|---|---|
| `:id/rebate` web | `VPageScaffold` 720: nhóm Căn cứ, `VField` dọc, bảng phân bổ, đáy Huỷ \| Ghi nhận | Trang luồng 960: dải 4 số, thẻ Chứng từ một hàng 3 ô, bảng phân bổ + Tổng, ghi chú, chân "Ghi nhận <số tiền>", hộp 520 (Q4, Q5) |
| `:id/rebate` iPhone | Như web, thẻ mỗi sản phẩm | Thẻ số tiền lên đầu, nhóm Chứng từ, thanh hai màu, một nút (Q6) |
| `:id/rebate/result` web | Trang `K4ResultPage` "Kết quả" | Hộp 600 trên P3 (đã ghi nhận) + toast (Q8a) |
| `:id/rebate/result` iPhone | `K4ResultPage` | Biên lai `InventorySlip` (Q8b) |
| P3 | Tải lại sau khi `push` trả về | Giữ; chỉ thêm tải lại theo ngăn xếp nếu test Q1d đỏ |
| Dùng chung | — | `InventoryStatPair`, `InventorySlipStatPair`, `InventoryFlowFooter.banner`, `InventorySlip.metaFooter` (Q9) |

## Review Focus

1. Số tiền khác đề xuất: bảng / thanh phân bổ, dòng Tổng, nút "Ghi nhận <số>", tiêu đề hộp / sheet Xác nhận đều theo **số đã nhập** (B1, B2) — Task 2 `amount_change_reprices_preview`, Task 4 `wide_button_shows_entered_amount`.
2. Ghi xong mở từ **P1** ("Ghi nhận" ở dòng Đạt mốc) và từ **P3** đều ra hộp trên P3 đã "Đã ghi nhận" + toast một lần; "Đóng" về P3; tải lại trang kết quả không toast — Task 8 `record_from_list_lands_on_detail_dialog`, `record_from_detail_refreshes_underlay`, `direct_result_no_toast`.
3. Lý do bắt buộc khi khác đề xuất; mất khi về bằng đề xuất — Task 2.
4. Thử lại sau lỗi ghi dùng cùng khoá idempotency (giữ) — Task 2 `retry_reuses_key`.
5. Golden F1–F9 / Theme 3 không đổi — Task 3.

---

### Task 0: Mốc test + prototype (B1, B2, D1)

**Files:** Test: `apps/erp/test/features/inventory/{logic,presentation}/supplier_rebate/*`, `test/features/inventory/presentation/supplier_program/*`, `test/features/inventory/presentation/patterns/*`, `test/features/inventory/presentation/golden/*`; Modify: `specs/themes/theme-07/03.design/prototype/html/app/rebate-web.js`

- [x] **Step 1:** kiểm phụ thuộc: `grep -rl "class InventoryFlowPage\|class InventoryDialogFrame\|class InventoryCenterCard\|class InventorySlip\|mixin InventoryRouterRefresh\|class InventorySubroutePage" apps/erp/lib/features/inventory` ra đủ; thiếu → dừng, báo người dùng.
- [x] **Step 2:** `cd apps/erp && flutter test test/features/inventory/logic/supplier_rebate test/features/inventory/presentation/supplier_rebate test/features/inventory/presentation/supplier_program test/features/inventory/presentation/patterns test/features/inventory/presentation/golden` — ghi số đạt / lỗi (mốc).
- [x] **Step 3:** sửa `rebate-web.js`: (B1) tính `alloc` theo `amt` đúng công thức `supplier.js:375-379` (part = round(amt × part / proposed); inv = round(part × min(onHand, paid) / paid); cogs = part − inv; after = round((onHand × before − inv) / onHand)) cho bảng + dòng Tổng; (B2) tiêu đề hộp dùng `amount`; (D1 mặc định) dòng khác đề xuất `Khác đề xuất ${diff < 0 ? '−' : '+'}${vnd(Math.abs(diff))}` với `diff = amt − R.proposed`. `python3 tools/serve.py` + `node tools/capture.mjs rebate__` → chép lại `img/T7-F10/proto-rebate__*-1280.png`; mở `amount-changed-1280` kiểm số khớp iPhone (Nobivac 1.239.728 / 595.069 / 644.659).

### Task 1: Hàm thuần (Q3)

**Files:** Create: `apps/erp/lib/features/inventory/logic/supplier_rebate/rebate_view.dart`, `apps/erp/test/features/inventory/logic/supplier_rebate/rebate_view_test.dart`

- [x] **Step 1:** test trước: `diff_equal_is_bang_de_xuat`, `diff_less_has_minus_u2212`, `diff_more_has_plus`, `basis_line_matches_proto` ("3% × 51.450.000 đ tiền mua · đã mua 312 / 300 hộp · Công ty TNHH Thú y An Việt"), `avg_changed_count_skips_null_and_equal`, `toast_text_two_products`, `toast_text_zero_products_drops_tail`, `result_sentence`, `confirm_count_only_inventory_part`, `money_null_is_dash`.
- [x] **Step 2:** chạy → FAIL; viết `rebate_view.dart` (+ `RebateRecorded`) → PASS.

### Task 2: Cubit (Q2, Q10, D3)

**Files:** Modify: `rebate_record_cubit.dart`, `rebate_record_state.dart`; Test: `rebate_record_cubit_test.dart`

- [x] **Step 1:** test: `permission_denied_on_load_is_load_error`, `permission_denied_on_record_keeps_form_with_error_code`, `amount_change_reprices_preview` (preview gọi với `amountVnd` mới, sau debounce), `reason_required_only_when_diff`, `retry_reuses_key` (giữ ca cũ nếu đã có).
- [x] **Step 2:** bỏ `notOwner`; sửa nhánh `permissionDenied`; chạy cả file → PASS.

### Task 3: Dùng chung (Q9)

**Files:** Create: `patterns/inventory_stat_pair.dart`; Modify: `patterns/inventory_slip.dart`, `costing/widgets/cost_result_slip.dart`, `patterns/inventory_flow_page.dart`

- [x] **Step 1:** viết `InventoryStatPair`, tách `InventorySlipStatPair` (giữ đúng số đo `_SlipAdjBox`), thêm `InventoryFlowFooter.banner`, `InventorySlip.metaFooter`.
- [x] **Step 2:** chạy **không** `--update-goldens`: `t7f1…t7f9_golden_test.dart`, `partner_detail_golden_test.dart`, `test/features/inventory/presentation/costing` → ảnh cũ không đổi.

### Task 4: Web — P4 (Q4)

**Files:** Create: `presentation/supplier_rebate/rebate_record_wide.dart`; Modify: `rebate_record_page.dart` (khung: `BlocProvider`, controller, listener `confirming` / `recorded`, rẽ khổ); Test: `rebate_record_page_test.dart` (viết lại)

- [x] **Step 1:** test 1280: `wide_strip_four_numbers` (số 4 màu `textBrand`), `wide_doc_row_three_fields` (ô Ngày rộng 200), `wide_equal_shows_check_bang_de_xuat`, `wide_diff_shows_reason_and_signed_text`, `wide_errors_red_under_field` ("Nhập số chứng từ"), `wide_table_six_cols_and_total`, `wide_button_shows_entered_amount`, `wide_submit_error_banner_above_footer`, `wide_cancel_pops`, `wide_not_reached_center_card`, `wide_stale_center_card_view_program`, `wide_loading_skeleton`, `wide_load_error_retry`; 1024: `wide_1024_table_no_clip`.
- [x] **Step 2:** viết `RebateRecordWide` theo Q4 + "Ánh xạ"; chạy cả file → PASS.

### Task 5: Web — hộp Xác nhận (Q5)

**Files:** Create: `presentation/supplier_rebate/rebate_confirm_dialog.dart`; Test: `rebate_record_page_test.dart`

- [x] **Step 1:** test: `wide_submit_opens_dialog_520_no_close`, `dialog_title_uses_entered_amount`, `dialog_cancel_keeps_form`, `dialog_confirm_calls_record`.
- [x] **Step 2:** viết; listener `confirming` rẽ: rộng → dialog, hẹp → sheet. PASS.

### Task 6: iPhone — P4 + sheet (Q6, Q7)

**Files:** Create: `presentation/supplier_rebate/rebate_record_narrow.dart`; Modify: `rebate_confirm_sheet.dart` (nếu ảnh lệch); Test: `rebate_record_page_test.dart`

- [x] **Step 1:** test 390: `narrow_hero_amount_and_compare`, `narrow_diff_warn_and_reason_row`, `narrow_errors_under_group`, `narrow_date_row_opens_picker`, `narrow_alloc_bar_two_segments` (flex theo hai phần), `narrow_total_row`, `narrow_single_button_with_amount` (không có "Huỷ"), `narrow_submit_error_banner_above_button`, `narrow_confirm_sheet`, `narrow_not_reached_locked`, `narrow_stale`, `narrow_loading`, `narrow_load_error`.
- [x] **Step 2:** viết; PASS.

### Task 7: Kết quả hai khổ (Q8)

**Files:** Create: `presentation/supplier_rebate/rebate_result_dialog.dart`, `rebate_result_narrow.dart`; Modify: `rebate_result_page.dart`; Test: `rebate_result_page_test.dart` (viết lại)

- [x] **Step 1:** test: rộng (bọc `InventorySubrouteScope(isDialog: true)`) `dialog_600_title_sentence`, `dialog_two_numbers`, `dialog_table_cols_with_decrease`, `dialog_stock_changed_note`, `dialog_doc_row`, `dialog_close_pops`, `dialog_ve_kho_goes_warehouse`, `dialog_loading`, `dialog_error_retry`, `toast_once_when_recorded`, `no_toast_without_flag`; hẹp `slip_amount_and_two_boxes`, `slip_avg_strike_to_new`, `slip_meta_doc_date`, `slip_stock_changed_line`, `slip_buttons`, `narrow_loading_no_close`, `narrow_error`.
- [x] **Step 2:** viết; PASS.

### Task 8: Route + luồng (Q1)

**Files:** Modify: `supplier_program_routes.dart`, `program_detail_page.dart`, `rebate_record_page.dart`; Test: `supplier_rebate_flow_test.dart` (ca P4 viết lại), `supplier_program_flow_test.dart` (thêm)

- [x] **Step 1:** test (router thật như F9 Task 12): `record_from_list_lands_on_detail_dialog` (1280: P1 → "Ghi nhận" → P4 → Ghi nhận → hộp; `find.byType(ProgramDetailPage)` dưới hộp có badge "Đã ghi nhận"; "Đóng" → P3), `record_from_detail_refreshes_underlay`, `direct_result_no_toast`, `narrow_record_to_slip_and_view_program` (390: P3 → P4 → sheet → biên lai → "Xem chương trình" → P3 đã ghi nhận), `result_ve_kho`.
- [x] **Step 2:** sửa route / P3 / P4 theo Q1; PASS cả hai file.

### Task 9: Golden + đối chiếu ảnh

**Files:** Create: `apps/erp/test/features/inventory/presentation/golden/t7f10_golden_test.dart`; Modify: `supplier_rebate_golden_test.dart` (bỏ 2 ca P4 — B9)

- [x] **Step 1:** golden 13 ca × (390, 1280) + 2 ảnh 1024; `debugDisableShadows = false` trong lúc chụp (trả `true` ở `finally`); ca `confirm-sheet` web = trang + hộp 520, iPhone = trang + sheet; ca kết quả web = P3 "Đã ghi nhận" (mẫu An Việt) + hộp 600 + toast. Mẫu theo `supplier.js:347-360` / `data.js` (An Việt 312 / 300 hộp, base 51.450.000, đề xuất 1.543.500, Nobivac 120 / 250, Amox 41 / 62, bình quân 185.000 / 95.500). Tên `flutter-<màn>__<ca>-<w>.png`, chép `docs/refactor/plans/T7/img/T7-F10/`.
- [x] **Step 2:** `flutter test …/t7f10_golden_test.dart --update-goldens` rồi chạy lại không cờ → PASS.
- [x] **Step 3:** **mở từng cặp** proto ↔ flutter (26 cặp + 2 ảnh 1024), ghi vào "Đối chiếu ảnh": đầu trang luồng (crumb, h1, dòng phụ), dải số (ô 14/20, số 20/28 w600, vạch dọc), hàng 3 ô (200 giữa, nhãn → ô), dòng "Bằng đề xuất" / "Khác đề xuất", ô lý do, bảng tràn mép (đệm 20 hai đầu, tiêu đề số 2 dòng, Tổng nền canvas), ghi chú, chân (Hủy trái, nút phải), hộp 520 / 600 (đỉnh y, bề rộng, nút ×), toast 580 đỉnh 12; iPhone thẻ đầu (ô viền 1.5 bo 10, số 28/38), Đề xuất | Chênh, nhóm bo 12 dòng 52, thanh 8 bo 4 khe 2, nhãn mục 12 w700, đáy 30; biên lai (✓, số tiền, 2 ô nền `neutral150`, đường cắt, dòng gạch → mới); lệch → sửa.

### Task 10: Dọn + tài liệu (Q11)

- [x] **Step 1:** grep trước: `grep -rn "K4ResultPage\|RebateAllocationView\|RebateRecordStatus.notOwner\|_LockedStateBody" apps/erp/lib apps/erp/test`; xoá theo Q11; `rm docs/refactor/plans/T7/img/G5-5b/flutter-P4-{READY,RESULT}-{390,1280}.png`; `rm -rf apps/erp/test/features/inventory/presentation/supplier_rebate/failures`.
- [x] **Step 2:** `cd apps/erp && dart analyze lib test` — F10 0 issue; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- [x] **Step 3:** chạy lại: `flutter test test/features/inventory/logic/supplier_rebate test/features/inventory/presentation/supplier_rebate test/features/inventory/presentation/supplier_program test/features/inventory/presentation/patterns test/features/inventory/presentation/golden test/features/inventory/presentation/costing test/features/partner/presentation/partner_detail_golden_test.dart` → PASS; so mốc Task 0.
- [ ] **Step 4:** (Claude sau review) PLAN.md dòng Theme 7: `📝 [T7-F10]` → `✅ [T7-F10](plans/T7/T7-F10-ghi-nhan-chiet-khau.md)`; ghi Kết quả.

## Kiểm tay (người dùng)

1. Web: Kho → Giá trị kho → thẻ Chương trình "An Việt" Đạt mốc → "Ghi nhận" → trang "‹ Kho · Chương trình nhà cung cấp"; đổi số tiền 1.400.000 → "Khác đề xuất −143.500 đ", ô Lý do hiện, bảng phân bổ đổi số, nút "Ghi nhận 1.400.000 đ".
2. Web: xoá số chứng từ → "Ghi nhận" → lỗi đỏ; điền đủ → hộp xác nhận → Ghi nhận → về Chi tiết (Đã ghi nhận) + toast + hộp kết quả; "Đóng" → còn Chi tiết; F5 trang kết quả → hộp không toast.
3. iPhone: Chi tiết chương trình Đạt mốc → "Ghi nhận chiết khấu" → thẻ số tiền đầu; sửa số → Chênh vàng, thêm Lý do; "Ghi nhận …" → sheet → biên lai; "Xem chương trình" → Đã ghi nhận.

## Kết quả

Đã hoàn thành Task 0 → Task 10 Step 3 (chưa làm Task 10 Step 4 — để Claude cập nhật `PLAN.md` sau review):
- **Task 0:** Kiểm 6/6 class phụ thuộc; mốc test `556 đạt / 0 lỗi`; sửa prototype `rebate-web.js` (B1/B2/D1), capture lại và chép `proto-rebate__*-1280.png`, kiểm `amount-changed-1280` (Nobivac `1.239.728 / 595.069 / 644.659`, `Khác đề xuất −143.500 đ`).
- **Task 1:** Tạo `logic/supplier_rebate/rebate_view.dart` (+ `RebateRecorded`) và `rebate_view_test.dart` (TDD, 10/10 pass).
- **Task 2:** Bỏ `RebateRecordStatus.notOwner`; cập nhật nhánh `permissionDenied` theo D3 trong `rebate_record_cubit.dart`; cập nhật `rebate_record_cubit_test.dart` (TDD, 14/14 pass).
- **Task 3:** Tạo `patterns/inventory_stat_pair.dart`; tách `InventorySlipStatPair` từ `_SlipAdjBox` vào `patterns/inventory_slip.dart` (tái dùng ở `cost_result_slip.dart`); thêm `InventoryFlowFooter.banner` và `InventorySlip.metaFooter`. Golden F1–F9, `partner_detail_golden_test`, `costing` đều giữ nguyên 100%.
- **Task 4–6:** Tạo `rebate_record_wide.dart` (960, dải 4 số, hàng 3 ô 200 giữa, bảng 6 cột tràn mép + Tổng, ghi chú, banner lỗi đỏ trên chân), `rebate_confirm_dialog.dart` (520, không ×, tiêu đề dùng số nhập), `rebate_record_narrow.dart` (thẻ số tiền 28/38 viền 1.5, compare boxes, nhóm Chứng từ, thanh 2 màu khe 2, đáy 1 nút); viết lại `rebate_record_page.dart` và `rebate_record_page_test.dart` (31/31 pass).
- **Task 7:** Tạo `rebate_result_dialog.dart` (600, 2 ô số, bảng TỒN KHO ĐÃ ĐỔI, dl Chứng từ, Về Kho \| Đóng), `rebate_result_narrow.dart` (`InventorySlip`, 2 nút đáy `Row` ngang, app bar tải không ✕ theo Q8b); viết lại `rebate_result_page.dart` và `rebate_result_page_test.dart` (18/18 pass).
- **Task 8:** Đổi route `rebate/result` sang `InventorySubroutePage` 600 + `RebateRecorded`. Test `record_from_detail_refreshes_underlay` RED ⇒ **Q1d CẦN**: thêm `InventoryRouterRefresh` vào `_ProgramDetailView` (`program_detail_page.dart`). Flow tests `13/13` pass.
- **Task 9:** Bỏ 2 ca golden P4 cũ khỏi `supplier_rebate_golden_test.dart`; tạo `t7f10_golden_test.dart` (28 ảnh: 13 ca × 390/1280 + 2 ảnh 1024); chép vào `docs/refactor/plans/T7/img/T7-F10/`. Mở ảnh phát hiện & sửa 2 lỗi thật: bỏ viền trong của `InputDecorationTheme` ở `TextField` (web & iPhone), đổi 2 nút đáy biên lai iPhone sang `Row` ngang + vạch kẻ mảnh giữa dòng SP; chụp lại `28/28` pass.
- **Task 10 (Step 1–3):** Xoá `rebate_allocation_view.dart`, `k4_result_page.dart`, `k4_result_page_test.dart`, test chết `to_k4_converts_correctly` trong `inventory_command_result_test.dart`, 4 ảnh cũ G5-5b P4, thư mục `supplier_rebate/failures/`. `dart analyze` phạm vi F10: **0 issues**. `check_feature_imports.dart`: không thêm vi phạm. Bộ test cuối: **753 đạt / 0 lỗi** (53s).

## Review

**Lần 1 (2026-12-15) — chưa đạt, giao lại.** Claude chạy lại phạm vi Task 10 Step 3 + `test/features/inventory/data/core`: 762/762 đạt; `dart analyze lib test` không issue nào ở file F10; `check_feature_imports` không thêm vi phạm. Logic (cubit D3, `rebate_view.dart`, route Q1, toast một lần, Q1d) đúng plan. Mục "Đối chiếu ảnh" ghi "khớp" ở các cặp dưới đây nhưng mở ảnh thấy lệch:

- **R1 — P4 web rộng 960, prototype rộng 720.** Lỗi của plan: Q4 lấy `.t7rb-960 { max-width: 960px }` (`t7.css:1491`) nhưng `.t7rn-wrap--center > * { width: 720px }` (`t7.css:1178`) đè lên con, nên ảnh `proto-rebate__*-1280` có thẻ 242→962 = 720. Ảnh là bản người dùng đã chốt → sửa `rebate_record_wide.dart:175` thành `width: 720 /* t7.css:1178 .t7rn-wrap--center */`; bảng phân bổ ở 720 thì tiêu đề số xuống 2 dòng như ảnh (`t7.css:1503`); chụp lại cả `default-1024`.
- **R2 — Hàng bảng thấp hơn prototype (cả bảng P4 và bảng hộp kết quả).** `.t7sw-table th { height: 40px }`, `td { height: 56px; padding: 8px 12px; font-size: var(--sh-fs-md) }` (`t7.css:609-610`). Flutter: P4 dòng 48, đầu 37; hộp kết quả dòng 44 (`rebate_result_dialog.dart:346` đệm 12 + chữ 13). Sửa: ô đầu cao tối thiểu 40, ô thân cao tối thiểu 56 (căn giữa dọc); **chữ ô thân 14** (rule `td` đè `font-size` 13 của `.t7rb-t` / `.t7rx-t` trên `table`); đệm ngang giữ như Q4c (8, đầu / cuối 20) cho P4, 12 cho hộp kết quả. Dòng Tổng của P4 cũng 56.
- **R3 — Golden hộp kết quả web không đúng vị trí thật.** `t7f10_golden_test.dart:309` đặt hộp `Positioned(top: 72)` nên hộp dính đỉnh 72; route thật (`InventorySubroutePage(topInset: 72, centerWithinBounds: true)`) canh giữa trong vùng 72…800−16 như prototype (hộp đỉnh ≈ 166). Sửa golden: bọc như route thật (`Padding(fromLTRB(16, 72, 16, 16))` + `Center`, đúng `inventory_subroute_page.dart:246-249`) cho các ca `rebate-result__*-1280` và `done-1024`.
- **R4 (nhỏ) — Q1d tải lại hai lần.** `program_detail_page.dart` `onRouteStackChanged` cũng `refresh()` khi URI về `/warehouse/supplier-programs/$programId`, trùng với `refresh` sau `push` của `_onEdit` / `_onRecordRebate`. Chỉ giữ điều kiện `…/rebate/result` (P3 đã tải lại khi URI thành kết quả, iPhone "Xem chương trình" pop về vẫn có dữ liệu mới); chạy lại `supplier_rebate_flow_test.dart`, `supplier_program_flow_test.dart`.

Sau khi sửa: chạy golden F10 `--update-goldens` rồi chạy lại không cờ; mở lại từng cặp P4 web (13 + 1024) và kết quả web (4 + 1024), ghi số đo thật (bề rộng thẻ, cao dòng, đỉnh hộp) vào "Đối chiếu ảnh" thay chữ "khớp".

**Lần 2 (2026-12-15) — đạt.** Antigravity sửa R1–R4: thẻ 720, hàng bảng 56, hộp kết quả đỉnh 166 (proto 166), Q1d chỉ tải lại khi URI là `…/rebate/result`. Claude sửa nốt hai lệch còn lại ở `rebate_record_wide.dart`: dải số chia `flex` theo bề rộng đo trên ảnh proto (198 / 185 / 163 / 174; trước là 28/28/16/26 làm "Mức chiết khấu" xuống dòng), ô tiêu đề bảng bỏ đệm dọc 8 (`.t7sw-table th` đệm 0 12, cao 40; trước cao 51). Chụp lại golden F10 (28 ảnh), mở lại `amount-changed-1280` và `done-1280`: khớp prototype. Chạy lại phạm vi Task 10 Step 3 + `data/core`: 762/762 đạt; `dart analyze` file F10 không issue.

## Ánh xạ phần tử → Flutter

### Web P4 (`rebate-web.js:11-40`, `t7.css:1382-1503`)

| Prototype | Flutter | Số đo / token |
|---|---|---|
| `.t7hw-page.t7rn` + `.t7rn-wrap--center.t7rb-960` + `.t7rn-head` (crumb, h1, `.t7cr-sub`) | `InventoryFlowPage(width: 960, crumb, title, subtitle)` | như F9 (`t7.css:1175-1213`, `:1377`) |
| `.t7pf1` | `Column` gap 12 | `t7.css:1445` |
| `.t7hw-card` > `.t7cr1-strip.t7rb2-n` | `WarehouseWebCard(padding: 0)` > `IntrinsicHeight(Row)` 4 `Expanded` + `VerticalDivider(1, borderDefault)` | ô đệm 14/20 gap 2; nhãn 12 w600 `textSecondary` h 1.55; số mono 20/28 w600 `maxLines: 1`; `.is-key b` `textBrand` |
| `.t7pd-c` header h2 | `Padding(16,20,20,0)` + `Text` 14 w700 | `t7.css:1478` |
| `.t7pd-cb` | `Padding(20,12,20,18)` + `Column` gap 12 | `t7.css:1478` |
| `.t7rb2-3` | `Row(crossAxisAlignment: start)`: `Expanded` · `SizedBox(200)` · `Expanded`, khe 12 | `t7.css:1493` |
| `.t7pd-f` + `.t7-label` + `.t7rb-req` | `_Field` (khuôn F9 `program_form_wide`) nhãn + " *" `danger`, gap 6 → **14** theo F9 R2 (`t7.css:78` + `:1449`) — đo ảnh, chọn số khớp | `t7.css:1482`, `:1494` |
| `.t7-input` / `.is-invalid` / `.t7-input__suffix` | `TextField` cao 44, viền `borderInput` / `danger`, hậu tố "đ" `textSecondary` | `t7.css:78-97` |
| ô ngày + `calendar` | `InkWell` hộp 44 mono + `VIcon(calendar, 18)` (khuôn F9 `program_form_wide.dart:645-685`) | — |
| `.t7rb-eq` / `.t7rb-diff` | `Row(VIcon(check,14), gap 4, Text 12 w600 textBrand)` / `Text 12 w600 warning` | `t7.css:1495-1496` |
| `.t7rb-ta` | `TextField(minLines: 2, maxLines: 4)` đệm 8/12 | `t7.css:1497` |
| `.t7sw-table.t7pd-rt.t7rb-t` | `Table` / `Column` dòng, tràn mép −20, đệm ngang 8 (đầu / cuối 20), chữ 13, `tfoot` w700 nền `background` | `t7.css:1481`, `:1498`, `:1502-1503`; bảng chung `t7.css:608-636` |
| `.t7rb-note` | `Container(padding 10/12, radius 8, color background)` + `Row(VIcon(warning,16,warning), gap 8, Text 12/18 textSecondary)` | `t7.css:1499` |
| `.t7rn-foot` + `.t7rb-ferr` + `.t7hw-link` + `button` | `InventoryFlowFooter(leading: InventoryTextLink('Hủy'), banner: …, actions: [VButton])` | `t7.css:1500` |
| `.t7sd-center` + `.t7hw-ic--{danger,warn}` | `InventoryCenterCard` | `t7.css:684-686` |
| `.t7pf-sk` + `skeleton` | `WarehouseWebCard` + `Column(padding 20, gap 12)` + `VSkeleton` | `t7.css:1466` |
| hộp `.t7cp-d.t7cs-d.t7pf-endd` 520 | `InventoryDialogFrame(width: 520, showClose: false)` | `t7.css:1399-1401`, `:1468` |

### Web kết quả (`rebate-result-web.js`, `t7.css:1403-1405`, `:1506-1508`)

| Prototype | Flutter | Số đo / token |
|---|---|---|
| `.sh-scrim--dialog` + `.t7cp-d.t7cs-d` 600 + `.t7cp-h` (`.t7cs-t` icon + h2 + small, nút ×) | `InventorySubroutePage(maxWidth: 600)` + `InventoryDialogFrame(width: 600, leading: InventoryIconBox, subtitle, showClose: true)` | `t7.css:1399-1401`, `:1428-1431` |
| `.t7cp-n` | `InventoryStatPair` | viền 1 bo 10, margin-top 6; ô 12/16 gap 2; nhãn 12 w600; số mono 20/30 w600 |
| `.t7rx-note` | `Row(VIcon(info,16), gap 8, Text 12 textSecondary)` | `t7.css:1508` |
| `.t7cp-cap` | `Text('TỒN KHO ĐÃ ĐỔI')` 12 w700 `textSecondary`, margin-top 8 | `t7.css:1405` |
| `.t7sw-table.t7rx-t` | bảng 4 cột viền 1 bo 8 chữ 13, dòng cuối không vạch; "mới" w700; "Giảm" `textBrand` w600 "−…" | `t7.css:1506-1507` |
| `.t7cs-dl` Chứng từ | khuôn F8 `cost_result_dialog` dl | `t7.css:1430` |
| chân `tertiary` Về Kho · `.t7-grow` · Đóng | `footer: [VButton(variant: tertiary), Spacer, VButton]` | — |
| `.t7-toast.t7rd-toast` | `showInventoryTopToast` (580, đỉnh 12) | `t7.css:1304` |

### iPhone P4 (`supplier.js:368-403`, `t7.css:2387-2436`)

| Prototype | Flutter | Số đo / token |
|---|---|---|
| `.t7rbm-scroll` | `ListView(padding: 12,16,24)` nền `background` | `t7.css:2387` |
| `.t7rbm-hero` | `Container(padding 16, border 1, radius 14, surface)` | `t7.css:2425` |
| `.t7rbm-hero > small` + `.t7rbm-req` | `Text` 12 w700 `textSecondary` + "*" `danger` | `t7.css:2426`, `:2389` |
| `.t7rbm-big` b / em | `Container(margin-top 8, padding 6/12, border 1.5 primary, radius 10)` + `Row(baseline)`: `TextField` mono 28/38 w700 + `Text('đ')` 15 `textSecondary` | `t7.css:2427-2429` |
| `.t7rbm-cmp` div / dt / dd / `.is-warn` / `.is-same` | `Row` 2 `Expanded` khe 8, margin-top 10; ô padding 8/10 radius 8 `neutral150`; dt 12 `textSecondary`; dd mono 15 w700; warn `warning`; same 13 w600 `textSecondary` | `t7.css:2430-2435` |
| `.t7rbm-why` | `Text.rich` 12/16 `textSecondary`, margin-top 10 | `t7.css:2436` |
| `.t7rbm-sec` (+ `.t7rbm-lg`) | `Padding(20,4,8)` `Row(spaceBetween)` 12/16 w700 `textSecondary`; chú giải w500 ô 8×8 bo 2 | `t7.css:2390`, `:2413-2415` |
| `.t7rbm-group` / `li` / `li+li::before` | `InventoryInsetGroup` (F8) nếu số đo khớp (bo 12, đệm 10/12/10/16, vạch thụt 16); không thì `Container` riêng | `t7.css:2391-2393` |
| `.t7rbm-form > li` | `ConstrainedBox(minHeight 52)` `Row` gap 10 chữ 13; nhãn `SizedBox(120)` `textPrimary` | `t7.css:2394-2395` |
| `.t7rbm-in` (+ `.is-invalid`, `.t7rbm-ph`) | `TextField` cao 38 đệm 0/10 viền 1 `borderStrong` / `danger` bo 8; chữ mono 14 w600; gợi ý 14 `textMuted` | `t7.css:2398-2399`, `:2418-2419` |
| `.t7rbm-v` + chevron | `Text` mono 14 w600 phải + `VIcon(chevronRight, 18, textMuted)` | `t7.css:2396-2397` |
| `.t7rbm-reason` + `.t7rbm-area` | `Column`: nhãn cả hàng + ô cao 72 đệm trên 8 | `t7.css:2421-2423` |
| `.t7rbm-err` | `Text` 12/16 `danger`, margin 6/4/0 | `t7.css:2420` |
| `.t7rbm-alloc > li` / `.t7rbm-ah` / `.t7rbm-bar` / `.t7rbm-nums` / `small` | khối: hàng tên 15/20 w600 \| số mono 15 w600; thanh `ClipRRect(4)` cao 8 margin-top 10 `Row` 2 `Expanded(flex)` khe 2 `primary` / `warning`; hàng số mono 12 margin-top 4; bình quân mono 12 margin-top 6 | `t7.css:2405-2417` |
| `.t7rbm-tot` | dòng `Row(spaceBetween)` 12 w700 nền `neutral150` | `t7.css:2410` |
| `.t7rbm-note` | `Padding(12,4,0)` `Row(VIcon(info,14), gap 8, Text 12/16)` | `t7.css:2403-2404` |
| `.t7rbm-bottom` + `.t7rbm-ban` | `Container(padding 12/16 + SafeArea, surface, vạch trên)` + `VBanner` margin-bottom 8 + `VButton(full)` | `t7.css:2388`, `:2424` |

### iPhone kết quả (`supplier.js:440-463`, `t7.css:2253-2257`, `:2437`; phiếu `.t7kq` như F7)

| Prototype | Flutter | Số đo / token |
|---|---|---|
| `.t7kq-slip` (`.t7kq-top` ✓ h2 p, `.t7kq-amt`) | `InventorySlip(icon: check, title, desc, amount: Column[InventorySlipAmount, InventorySlipStatPair])` | F7 `t7.css:2042…` |
| `.t7kgm-two` | `InventorySlipStatPair` | margin-top 16 khe 8; ô 10/12 bo 10 `neutral150`; dt 12/16; dd mono 20/26 w700 |
| `.t7kq-cut` | `InventorySlipCut` (trong `InventorySlip`) | — |
| `.t7kq-mid` h3 + `li` (`.t7kq-ct`, `.t7kq-cn` `<s>` → `<b>`) | `middle:` khuôn F7 `stocktake_result_narrow` dòng hàng; gạch `TextDecoration.lineThrough` | F7 |
| `.t7kq-meta` + `.t7kgm-chg` | `meta: [...]` + câu 12/16 `textSecondary` margin-top 8 (`InventorySlip.metaFooter`, Q9d) | `t7.css:2437` |
| `.t7kq-bottom .t7kq-acts` | hai `VButton(full)` khe 8 | F7 |

## Code prototype (chép nguyên văn)

### Web — P4 — `rebate-web.js:1-45`

```js
// P4 Ghi nhận chiết khấu — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA2 "Một cột 960 có dải số"). iPhone giữ supplier.js.
// Trang toàn màn "‹ Kho · Chương trình nhà cung cấp": tiêu đề + dòng phụ chương trình · NCC. Dải 4 số căn cứ (Đã mua · Tổng tiền mua · Mức chiết khấu · Đề xuất — tô xanh);
// thẻ "Chứng từ chiết khấu" một hàng 3 ô (Số chứng từ * | Ngày chứng từ * | Số tiền ghi nhận * + "✓ Bằng đề xuất" / "Khác đề xuất …"), khác đề xuất thì thêm Lý do *;
// thẻ "Phân bổ (xem trước)" bảng có dòng Tổng; ghi chú. Thanh đáy dính Hủy · "Ghi nhận <số tiền>". Xác nhận = hộp 520. Dòng bằng đề xuất, số trên nút, dòng Tổng thêm cho web.
import { banner, button, esc, icon, skeleton } from './ds.js';
import { groupPlain } from './costing.js';
import { REBATE as R, SUPPLIERS, formatPercent, formatProgramQuantity, parseMoneyInput, prog } from './supplier.js';

const AV = prog('av-rebate');
const vnd = (v) => `${groupPlain(v)} đ`;
const crumb = `<a class="t7rn-crumb">${icon('chevronLeft')}Kho · Chương trình nhà cung cấp</a>`;
const SUB = `${AV.name} · ${SUPPLIERS[AV.sup]}`;
const flow = (body, foot = '') => `<div class="t7hw-page t7rn"><div class="t7rn-wrap t7rn-wrap--center t7rb-960"><header class="t7rn-head"><div>${crumb}<h1>Ghi nhận chiết khấu</h1><p class="t7cr-sub">${esc(SUB)}</p></div></header>${body}</div>${foot ? `<footer class="t7rn-foot">${foot}</footer>` : ''}</div>`;
const card = (t, inner) => `<section class="t7hw-card t7pd-c"><header><h2>${esc(t)}</h2></header><div class="t7pd-cb">${inner}</div></section>`;
const fld = (l, c, { hint = '', error = '' } = {}) => `<label class="t7pd-f"><span class="t7-label">${esc(l)}<i class="t7rb-req"> *</i></span>${c}${error ? `<p class="t7-error">${esc(error)}</p>` : hint}</label>`;
const inp = (v, { ph = '', sfx = '', bad = false } = {}) => `<span class="t7-input${bad ? ' is-invalid' : ''}"><input type="text" value="${esc(v)}" placeholder="${esc(ph)}"${sfx ? ' class="t7-mono"' : ''}${bad ? ' aria-invalid="true"' : ''}>${sfx ? `<span class="t7-input__suffix">${sfx}</span>` : ''}</span>`;
const center = (ic, tone, t, d, a) => `<section class="t7hw-card"><div class="t7sd-center"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><b>${esc(t)}</b>${d ? `<p>${esc(d)}</p>` : ''}${a}</div></section>`;

/** state: default | amount-changed | errors | confirm-sheet | submit-error | not-owner | not-reached | stale | loading | error → { page, overlay } */
export function webRebatePage(state) {
  if (state === 'loading') return { page: flow(`<div class="t7pf1"><section class="t7hw-card t7pf-sk">${skeleton(48, { radius: 8 })}</section><section class="t7hw-card t7pf-sk">${skeleton(18, { radius: 4, w: '30%' })}${skeleton(40, { radius: 8 })}</section><section class="t7hw-card t7pf-sk">${skeleton(140, { radius: 8 })}</section></div>`) };
  if (state === 'error') return { page: flow(center('error', 'danger', 'Không tải được chương trình', 'Kiểm tra kết nối rồi thử lại.', button('Thử lại', { variant: 'secondary' }))) };
  if (state === 'not-reached') return { page: flow(center('lock', 'warn', 'Chương trình chưa đạt mốc hoặc đã ghi nhận.', '', button('Về chương trình', { variant: 'secondary' }))) };
  if (state === 'stale') return { page: flow(center('alert', 'warn', 'Chương trình đã được ghi nhận chiết khấu', 'Có người vừa ghi nhận chiết khấu cho chương trình này.', button('Xem chương trình', { variant: 'secondary' }))) };

  const sub = state === 'errors';
  const amount = state === 'amount-changed' ? '1.400.000' : groupPlain(R.proposed);
  const amt = parseMoneyInput(amount);
  const diff = amt !== R.proposed;
  const strip = `<section class="t7hw-card"><div class="t7cr1-strip t7rb2-n">${[['Đã mua', `${formatProgramQuantity(AV.progress)} / ${formatProgramQuantity(AV.target)} ${AV.uom}`], ['Tổng tiền mua', vnd(R.base)], ['Mức chiết khấu', `${formatPercent(AV.pct)}%`], ['Đề xuất', vnd(R.proposed)]].map(([k, v], i) => `<div${i === 3 ? ' class="is-key"' : ''}><span>${k}</span><b class="t7-mono">${v}</b></div>`).join('')}</div></section>`;
  const amtHint = diff ? `<small class="t7rb-diff">Khác đề xuất ${vnd(R.proposed - amt)}</small>` : `<small class="t7rb-eq">${icon('check')}Bằng đề xuất</small>`;
  const doc = card('Chứng từ chiết khấu', `<div class="t7rb2-3">${fld('Số chứng từ', inp(sub ? '' : 'CK-AV-2611', { ph: 'VD: CK-2026-11', bad: sub }), { error: sub ? 'Nhập số chứng từ' : '' })}
    ${fld('Ngày chứng từ', `<span class="t7-input"><input type="text" class="t7-mono" value="01/12/2026">${icon('calendar')}</span>`)}${fld('Số tiền ghi nhận', inp(amount, { sfx: 'đ' }), { hint: amtHint })}</div>
    ${diff ? fld('Lý do khác đề xuất', `<span class="t7-input t7rb-ta"><textarea rows="2" placeholder="VD: NCC trừ phần hàng trả lại"></textarea></span>`) : ''}`);
  const avg = (a) => `${groupPlain(a.before)} → ${groupPlain(a.after)}`;
  const table = `<table class="t7sw-table t7pd-rt t7rb-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Tồn / mua</th><th class="is-num">Chiết khấu (đ)</th><th class="is-num">Giảm giá trị tồn (đ)</th><th class="is-num">Giảm giá vốn (đ)</th><th class="is-num">Bình quân (đ/${AV.uom})</th></tr></thead><tbody>${R.alloc.map((a) => `<tr><td><b class="t7vl-b">${esc(a.name)}</b></td><td class="is-num t7-mono">${formatProgramQuantity(a.onHand)} / ${formatProgramQuantity(a.paid)} ${a.uom}</td><td class="is-num t7-mono">${groupPlain(a.part)}</td><td class="is-num t7-mono">${groupPlain(a.inv)}</td><td class="is-num t7-mono">${groupPlain(a.cogs)}</td><td class="is-num t7-mono">${avg(a)}</td></tr>`).join('')}</tbody><tfoot><tr><td>Tổng</td><td></td><td class="is-num t7-mono">${groupPlain(R.proposed)}</td><td class="is-num t7-mono">${groupPlain(R.inv)}</td><td class="is-num t7-mono">${groupPlain(R.cogs)}</td><td></td></tr></tfoot></table>`;
  const note = `<p class="t7rb-note">${icon('alert')}Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được.</p>`;
  const err = state === 'submit-error' ? `<div class="t7rb-ferr">${banner('error', 'Không ghi nhận được chiết khấu. Thử lại.')}</div>` : '';
  const foot = `${err}<a class="t7hw-link">Hủy</a><span class="t7-grow"></span>${button(`Ghi nhận ${amount} đ`)}`;
  const page = flow(`<div class="t7pf1">${strip}${doc}${card('Phân bổ (xem trước)', table)}${note}</div>`, foot);
  const overlay = state === 'confirm-sheet' ? `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d t7pf-endd" style="width:520px" role="alertdialog" aria-modal="true" aria-label="Ghi nhận chiết khấu">
    <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic t7hw-ic--warn">${icon('alert')}</span><span><h2>Ghi nhận chiết khấu ${vnd(R.proposed)}?</h2><small>Giá trị tồn và bình quân của ${R.alloc.filter((a) => a.inv > 0).length} sản phẩm sẽ giảm. Không hoàn tác được.</small></span></div></header>
    <footer><span class="t7-grow"></span>${button('Huỷ', { variant: 'secondary' })}${button('Ghi nhận')}</footer></section></div>` : '';
  return { page, overlay };
}
```

### Web — kết quả — `rebate-result-web.js:1-27`

```js
// P4 · kết quả Ghi nhận chiết khấu — bản web (≥ 1024), chốt Impeccable Live 2026-12-02 (PA1 "Toast + hộp 600"). iPhone giữ supplier.js.
// Web không trang kết quả: ghi xong về Chi tiết chương trình (trạng thái Đã ghi nhận) + toast + hộp 600: ✓ "Đã ghi nhận chiết khấu" + câu; 2 ô số (Giảm giá trị tồn ·
// Giảm giá vốn hàng đã bán); bảng "Tồn kho đã đổi" (Bình quân cũ · mới · Giảm — cột Giảm thêm cho web); Chứng từ; chân Về Kho | Đóng. Tải / lỗi: nội dung trong hộp.
import { button, esc, icon, skeleton } from './ds.js';
import { groupPlain } from './costing.js';
import { REBATE as R, SUPPLIERS, prog } from './supplier.js';
import { webProgramDetailPage } from './program-detail-web.js';

const vnd = (v) => `${groupPlain(v)} đ`;
const AV = { ...prog('av-rebate'), status: 'RECORDED', rebate: { doc: 'CK-AV-2611', date: '01/12/2026', amount: R.proposed, inv: R.inv, cogs: R.cogs, at: '01/12/2026 09:41' } };
const toast = `<div class="t7-toast t7-toast--success t7rd-toast" role="status"><span class="t7-toast__icon">${icon('check')}</span><span class="t7-toast__msg">Đã ghi nhận chiết khấu ${vnd(R.proposed)} · bình quân ${R.alloc.length} sản phẩm đã giảm</span><button type="button" class="t7-toast__close" aria-label="Đóng">${icon('close')}</button></div>`;
const dialog = ({ ic = 'check', tone = '', title, sub = '', body = '', foot }) => `<div class="sh-scrim sh-scrim--dialog"><section class="t7cp-d t7cs-d" style="width:600px" role="dialog" aria-modal="true" aria-label="${esc(title)}">
  <header class="t7cp-h"><div class="t7cs-t"><span class="t7hw-ic${tone ? ` t7hw-ic--${tone}` : ''}">${icon(ic)}</span><span><h2>${esc(title)}</h2>${sub ? `<small>${esc(sub)}</small>` : ''}</span></div><button type="button" class="t7-icon-btn" aria-label="Đóng">${icon('close')}</button></header>
  ${body ? `<div class="t7cp-b">${body}</div>` : ''}<footer>${foot}</footer></section></div>`;

/** state: done | stock-changed | loading | error → { page, overlay } */
export function webRebateResult(state) {
  const page = webProgramDetailPage('recorded', { program: AV }).page;
  if (state === 'loading') return { page, overlay: dialog({ ic: 'coins', title: 'Kết quả ghi nhận chiết khấu', body: `${skeleton(76, { radius: 10 })}${skeleton(96, { radius: 8 })}`, foot: `<span class="t7-grow"></span>${button('Đóng')}` }) };
  if (state === 'error') return { page, overlay: dialog({ ic: 'error', tone: 'danger', title: 'Không tải được kết quả chiết khấu', sub: 'Kiểm tra kết nối rồi thử lại.', foot: `<span class="t7-grow"></span>${button('Đóng', { variant: 'secondary' })}${button('Thử lại')}` }) };
  const nums = `<div class="t7cp-n"><div><span>Giảm giá trị tồn</span><b class="t7-mono">${vnd(R.inv)}</b></div><div><span>Giảm giá vốn hàng đã bán</span><b class="t7-mono">${vnd(R.cogs)}</b></div></div>`;
  const table = `<table class="t7sw-table t7rx-t"><thead><tr><th>Sản phẩm</th><th class="is-num">Bình quân cũ (đ/${AV.uom})</th><th class="is-num">Bình quân mới</th><th class="is-num">Giảm</th></tr></thead><tbody>${R.alloc.map((a) => `<tr><td><b class="t7vl-b">${esc(a.name)}</b></td><td class="is-num t7-mono">${groupPlain(a.before)}</td><td class="is-num t7-mono"><b>${groupPlain(a.after)}</b></td><td class="is-num t7-mono t7rx-dn">−${groupPlain(a.before - a.after)}</td></tr>`).join('')}</tbody></table>`;
  const note = state === 'stock-changed' ? `<p class="t7rx-note">${icon('info')}Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.</p>` : '';
  const body = `${nums}${note}<span class="t7cp-cap">Tồn kho đã đổi</span>${table}<dl class="t7cs-dl"><dt>Chứng từ</dt><dd class="t7-mono">${AV.rebate.doc} · ${AV.rebate.date}</dd></dl>`;
  const foot = `${button('Về Kho', { variant: 'tertiary' })}<span class="t7-grow"></span>${button('Đóng')}`;
  return { page, overlay: dialog({ title: 'Đã ghi nhận chiết khấu', sub: `${vnd(R.proposed)} từ ${SUPPLIERS[AV.sup]} cho chương trình "${AV.name}".`, body, foot }) + toast };
}
```

### Mẫu — `supplier.js:347-360`

```js
export const REBATE = (() => {
  const base = baseOf(AV); const proposed = Math.round(base * AV.pct / 100);
  /** Phân bổ theo tiền mua; phần tồn = tỷ lệ tồn / đã mua; bình quân mới = (giá trị tồn − phần tồn) / tồn. */
  const alloc = ['nob', 'amx'].map((id) => {
    const p = byId(id);
    const paid = AV.receipts.filter((_, i) => (id === 'amx' ? i === 1 : i !== 1)).reduce((s, r) => s + r[1], 0);
    const money = AV.receipts.filter((_, i) => (id === 'amx' ? i === 1 : i !== 1)).reduce((s, r) => s + r[2], 0);
    const part = Math.round(proposed * money / base);
    const inv = Math.round(part * Math.min(p.physical, paid) / paid);
    const before = p.cost.moving; const after = Math.round((p.physical * before - inv) / p.physical);
    return { id, name: p.name, uom: p.uom, onHand: p.physical, paid, part, inv, cogs: part - inv, before, after };
  });
  return { base, proposed, alloc, inv: alloc.reduce((s, a) => s + a.inv, 0), cogs: alloc.reduce((s, a) => s + a.cogs, 0) };
})();
```

### iPhone — P4 + sheet + kết quả — `supplier.js:361-463`

```js
/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA3 "Thanh chia phân bổ" + PA3 "Số tiền lên đầu" — CSS .t7rbm): nền canvas.
 * Thẻ đầu: "Số tiền ghi nhận *" ô số lớn (viền xanh) + hai ô Đề xuất | Chênh (khác đề xuất: âm/dương vàng; bằng: "Bằng đề xuất") + dòng căn cứ "3% × tổng tiền mua · đã mua a / b · NCC" (thay nhóm Căn cứ).
 * Nhóm Chứng từ: Số chứng từ (ô bên phải), Ngày chứng từ ›, khác đề xuất → Lý do khác đề xuất * (ô nhiều dòng); lỗi đỏ dưới nhóm.
 * "Phân bổ <số tiền> (xem trước)" + chú giải ■ tồn ■ giá vốn: phân bổ THEO SỐ TIỀN ĐÃ NHẬP (sửa lỗi bản cũ luôn dùng đề xuất) — thanh hai màu, hai số, bình quân; dòng Tổng; câu ⓘ.
 * Đáy một nút "Ghi nhận <số tiền>" (bỏ Huỷ); Ghi nhận lỗi → banner đỏ trên nút.
 */
function mobileRebateRecord(state) {
  const R = REBATE;
  const sub = state === 'errors';
  const amt = state === 'amount-changed' ? 1400000 : R.proposed;
  const diff = amt - R.proposed;
  const req = '<i class="t7rbm-req">*</i>';
  const sec = (t, r = '') => `<h3 class="t7rbm-sec"><span>${t}</span>${r}</h3>`;
  const alloc = R.alloc.map((a) => {
    const part = Math.round(amt * a.part / R.proposed); const inv = Math.round(part * Math.min(a.onHand, a.paid) / a.paid);
    return { ...a, part, inv, cogs: part - inv, after: Math.round((a.onHand * a.before - inv) / a.onHand) };
  });
  const tInv = alloc.reduce((t, a) => t + a.inv, 0); const tCogs = alloc.reduce((t, a) => t + a.cogs, 0);
  const hero = `<section class="t7rbm-hero"><small>Số tiền ghi nhận ${req}</small><span class="t7rbm-big"><b class="t7-mono">${groupPlain(amt)}</b><em>đ</em></span>
    <dl class="t7rbm-cmp"><div><dt>Đề xuất</dt><dd class="t7-mono">${vnd(R.proposed)}</dd></div><div><dt>Chênh</dt>${diff ? `<dd class="t7-mono is-warn">${diff > 0 ? '+' : '−'}${vnd(Math.abs(diff))}</dd>` : '<dd class="is-same">Bằng đề xuất</dd>'}</div></dl>
    <p class="t7rbm-why">${formatPercent(AV.pct)}% × <span class="t7-mono">${vnd(R.base)}</span> tiền mua · đã mua <span class="t7-mono">${formatProgramQuantity(AV.progress)} / ${formatProgramQuantity(AV.target)} ${AV.uom}</span> · ${esc(SUPPLIERS.av)}</p></section>`;
  const form = `<ul class="t7rbm-group t7rbm-form${sub ? ' is-invalid' : ''}"><li><span>Số chứng từ ${req}</span><span class="t7rbm-in${sub ? ' is-invalid' : ''}">${sub ? '<span class="t7rbm-ph">VD: CK-2026-11</span>' : '<b class="t7-mono">CK-AV-2611</b>'}</span></li>
    <li role="button"><span>Ngày chứng từ ${req}</span><b class="t7-mono t7rbm-v">01/12/2026</b>${icon('chevronRight')}</li>
    ${diff ? `<li class="t7rbm-reason"><span>Lý do khác đề xuất ${req}</span><span class="t7rbm-in t7rbm-area"><span class="t7rbm-ph">VD: NCC trừ hàng trả lại</span></span></li>` : ''}</ul>${sub ? '<p class="t7rbm-err">Nhập số chứng từ</p>' : ''}`;
  const legend = '<span class="t7rbm-lg"><i class="is-inv"></i>tồn <i class="is-cogs"></i>giá vốn</span>';
  const allocHtml = `<ul class="t7rbm-group t7rbm-alloc">${alloc.map((a) => `<li><div class="t7rbm-ah"><b>${esc(a.name)}</b><b class="t7-mono">${vnd(a.part)}</b></div><span class="t7rbm-bar" aria-label="Giảm giá trị tồn ${vnd(a.inv)}, giảm giá vốn ${vnd(a.cogs)}"><i class="is-inv" style="flex:${a.inv}"></i><i class="is-cogs" style="flex:${a.cogs}"></i></span><div class="t7rbm-nums t7-mono"><span>${groupPlain(a.inv)}</span><span>${groupPlain(a.cogs)}</span></div><small class="t7-mono">Bình quân ${groupPlain(a.before)} → ${groupPlain(a.after)} đ/${a.uom}</small></li>`).join('')}
    <li class="t7rbm-tot"><span>Tổng</span><span class="t7-mono">tồn ${groupPlain(tInv)} · giá vốn ${groupPlain(tCogs)}</span></li></ul>`;
  const note = `<p class="t7rbm-note">${icon('info')}<span>Hàng đang tồn được coi là thuộc các lần nhập của chương trình (tối đa số đã mua). Ghi nhận xong không sửa được.</span></p>`;
  const warn = state === 'submit-error' ? `<div class="t7rbm-ban">${banner('error', 'Không ghi nhận được chiết khấu. Thử lại.')}</div>` : '';
  return `<div class="t7-page t7rbm">${appBar('Ghi nhận chiết khấu', { leading: back() })}<div class="t7-scroll t7rbm-scroll">
    ${hero}${sec('Chứng từ')}${form}${sec(`Phân bổ ${vnd(amt)} (xem trước)`, legend)}${allocHtml}${note}</div>
    <div class="t7rbm-bottom">${warn}${button(`Ghi nhận ${vnd(amt)}`, { full: true })}</div></div>`;
}
/** state: default | amount-changed | errors | submit-error | not-owner | not-reached | stale | loading | error (+ confirm-sheet ở main.js) */
export function rebateRecordPage(state, v) {
  const wide = v.width >= 1024;
  const title = 'Ghi nhận chiết khấu';
  if (state === 'loading') return page(v, { title, body: `<div class="t7-pad16">${invLoading(['card', 'row', 'card'])}</div>` });
  if (state === 'error') return page(v, { title, body: center(invEmpty({ title: 'Không tải được chương trình', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  const locked = (t) => page(v, { title, body: `<div class="t7-pad16 t7-stackcol">${invLocked(t, '')}${gap(12)}<div class="t7-start">${button('Về chương trình', { variant: 'secondary' })}</div></div>` });
  if (state === 'not-reached') return locked('Chương trình chưa đạt mốc hoặc đã ghi nhận.');
  if (state === 'stale') return page(v, { title, body: scroll(invStale('Chương trình đã được ghi nhận chiết khấu', '', 'Xem chương trình')) });
  if (!wide) return mobileRebateRecord(state);
  // … (nhánh web cũ — thay bởi rebate-web.js, không chép)
}
/** Sheet "Ghi nhận chiết khấu x đ?". */
export const rebateConfirmSheet = (w) => adaptiveSheet(w, `<div class="t7-pad16all"><p class="t7sp-p">Giá trị tồn và bình quân của ${REBATE.alloc.filter((a) => a.inv > 0).length} sản phẩm sẽ giảm. Không hoàn tác được.</p>${gap(16)}
  <div class="t7-row2 t7-row2--8">${button('Huỷ', { variant: 'secondary', full: true })}${button('Ghi nhận', { full: true })}</div></div>`, { title: `Ghi nhận chiết khấu ${vnd(REBATE.proposed)}?` });

/**
 * iPhone (chốt Impeccable Live 2026-12-05, PA1 "Biên lai" — cùng kiểu Kết quả kiểm kê / Kết quả công bố; CSS .t7kq + .t7kgm-two):
 * phiếu trắng — ✓, "Đã ghi nhận chiết khấu", "NCC · chương trình", "Số tiền ghi nhận" số lớn, 2 ô Giảm giá trị tồn | Giảm giá vốn đã bán;
 * đường cắt; "Giá vốn đã đổi" (bình quân cũ gạch → mới); meta Chứng từ · Ngày chứng từ (Tồn đã đổi: thêm câu nhỏ cuối phiếu). Đáy Về Kho | Xem chương trình.
 */
function mobileRebateResult(state) {
  const R = REBATE;
  const rows = R.alloc.map((a) => `<li><div class="t7kq-ct"><b>${esc(a.name)}</b><span>Bình quân · ${esc(a.uom)}</span></div><div class="t7kq-cn"><span class="t7-mono" aria-label="${groupPlain(a.before)} thành ${groupPlain(a.after)} đồng"><s>${groupPlain(a.before)}</s>${icon('arrowRight')}<b>${groupPlain(a.after)}</b></span></div></li>`).join('');
  const changed = state === 'stock-changed' ? '<p class="t7kgm-chg">Tồn đã đổi từ lúc xem trước, số đã tính lại theo tồn hiện tại.</p>' : '';
  const slip = `<article class="t7kq-slip"><div class="t7kq-top"><span class="t7kq-ic">${icon('check')}</span><h2>Đã ghi nhận chiết khấu</h2><p>${esc(SUPPLIERS.av)} · ${esc(AV.name)}</p>
    <div class="t7kq-amt"><small>Số tiền ghi nhận</small><b class="t7-mono">${vnd(R.proposed)}</b></div>
    <dl class="t7kgm-two"><div><dt>Giảm giá trị tồn</dt><dd class="t7-mono">${vnd(R.inv)}</dd></div><div><dt>Giảm giá vốn đã bán</dt><dd class="t7-mono">${vnd(R.cogs)}</dd></div></dl></div>
    <div class="t7kq-cut" aria-hidden="true"></div><div class="t7kq-mid"><h3>Giá vốn đã đổi</h3><ul>${rows}</ul></div>
    <dl class="t7kq-meta"><div><dt>Chứng từ</dt><dd class="t7-mono">CK-AV-2611</dd></div><div><dt>Ngày chứng từ</dt><dd class="t7-mono">01/12/2026</dd></div>${changed}</dl></article>`;
  return `<div class="t7-page t7kq t7kgm">${appBar('Kết quả', { leading: closeBtn() })}<div class="t7-scroll t7kq-scroll">${slip}</div>
    <div class="t7kq-bottom"><div class="t7kq-acts">${button('Về Kho', { variant: 'secondary', full: true })}${button('Xem chương trình', { full: true })}</div></div></div>`;
}

/** Kết quả ghi nhận (K4ResultPage "Kết quả"). state: done | stock-changed | loading | error */
export function rebateResultPage(state, v) {
  const wide = v.width >= 1024;
  if (state === 'loading') return page(v, { title: 'Kết quả', leading: wide ? '' : closeBtn(), body: `<div class="t7-pad16">${invLoading(['text', 'card', 'row'])}</div>` });
  if (state === 'error') return page(v, { title: 'Kết quả', leading: wide ? '' : closeBtn(), body: center(invEmpty({ title: 'Không tải được kết quả chiết khấu', desc: 'Kiểm tra kết nối rồi thử lại.', action: 'Thử lại', fill: false })) });
  if (!wide) return mobileRebateResult(state);
  // … (nhánh web cũ — thay bởi rebate-result-web.js, không chép)
}
```

> Ghi chú ca `loading` iPhone kết quả: `cases.js:375` ghi "'Kết quả' không nút ←"; code `supplier.js:453` vẽ ✕ (`closeBtn`). Theo ảnh `proto-rebate-result__loading-390` khi làm (đối chiếu ở Task 9).

### Điều hướng ca — `main.js:216-224`

```js
    case 'rebate':
      // P4 web: trang toàn màn một cột 960 có dải số (rebate-web.js, chốt Live 2026-12-02 PA2); Xác nhận là hộp. iPhone giữ supplier.js.
      if (wide) { ({ page, overlay } = webRebatePage(v.state)); location = '/warehouse/supplier-programs/av-rebate/rebate'; break; }
      if (v.state === 'confirm-sheet') { page = rebateRecordPage('default', v); overlay = rebateConfirmSheet(v.width); break; }
      page = rebateRecordPage(v.state, v);
```

### CSS khối giữa thẻ — `t7.css:684-686`

```css
.t7sd-center { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 16px; text-align: center; }
.t7sd-center b { font-size: 16px; line-height: 24px; color: var(--c45-v2-text-primary); }
.t7sd-center p { margin: 0 0 10px; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
```

### CSS toast — `t7.css:1304`

```css
.t7rd-toast { left: 50% !important; right: auto; top: 12px; bottom: auto !important; width: 580px; transform: translateX(-50%); z-index: 96; }
```

### CSS dải số — `t7.css:1382-1384`

```css
.t7cr1-strip { display: grid; grid-template-columns: repeat(4, 1fr); background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: 12px; overflow: hidden; }
.t7cr1-strip > div { display: flex; flex-direction: column; gap: 2px; padding: 14px 20px; } .t7cr1-strip > div + div { border-left: 1px solid var(--c45-v2-border-default); }
.t7cr1-strip span { font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); } .t7cr1-strip b { font-size: 20px; line-height: 30px; font-weight: 600; } .t7cr1-strip .is-w { background: var(--c45-v2-surface-canvas); }
```

### CSS hai số + nhãn mục hộp — `t7.css:1403-1405`

```css
.t7cp-n { align-self: stretch; display: grid; grid-template-columns: 1fr 1fr; margin-top: 6px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; }
.t7cp-n > div { display: flex; flex-direction: column; gap: 2px; padding: 12px 16px; } .t7cp-n > div + div { border-left: 1px solid var(--c45-v2-border-default); } .t7cp-n span { font-size: 12px; font-weight: 600; color: var(--c45-v2-text-secondary); } .t7cp-n b { font-size: 20px; line-height: 30px; font-weight: 600; }
.t7cp-cap { margin-top: 8px; font-size: 12px; font-weight: 700; color: var(--c45-v2-text-secondary); text-transform: uppercase; }
```

### CSS cột / khung xương / hộp xác nhận — `t7.css:1445`, `:1466-1468`

```css
.t7pf1 { display: flex; flex-direction: column; gap: 12px; }
.t7pf-sk { display: flex; flex-direction: column; gap: 12px; padding: 20px; }
.t7pf-sec > header:not(:has(> i)) + .t7pf-b { padding-left: 20px; }
.t7pf-endd .t7cp-h { padding-bottom: 20px; }
```

### CSS thẻ / bảng tràn mép / ô — `t7.css:1478`, `:1481-1482`

```css
.t7pd-c > header { display: flex; justify-content: space-between; align-items: center; gap: 8px; padding: 16px 20px 0; } .t7pd-c h2 { margin: 0; font-size: var(--sh-fs-md); font-weight: 700; } .t7pd-cb { display: flex; flex-direction: column; gap: 12px; padding: 12px 20px 18px; }
.t7pd-rt { margin: 4px -20px -18px; width: calc(100% + 40px); } .t7pd-rt--top { margin-top: -4px; } .t7pd-rt td:first-child, .t7pd-rt th:first-child { padding-left: 20px; } .t7pd-rt td:last-child, .t7pd-rt th:last-child { padding-right: 20px; } .t7pd-rt tfoot td { font-weight: 700; background: var(--c45-v2-surface-canvas); border-radius: 0; } .t7pd-rt tbody tr:last-child td { border-bottom-color: var(--c45-v2-border-default); }
.t7pd-in { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; } .t7pd-f { display: flex; flex-direction: column; gap: 6px; }
```

### CSS P4 web + kết quả web — `t7.css:1491-1508`

```css
.t7rb-960 { max-width: 960px; }
.t7rb2-n { border: 0; } .t7rb2-n .is-key b { color: var(--c45-v2-text-brand); }
.t7rb2-3 { display: grid; grid-template-columns: 1fr 200px 1fr; gap: 12px; align-items: start; }
.t7rb-req { color: var(--c45-v2-text-danger); font-style: normal; } .t7pd-f .t7-error { margin-top: 0; }
.t7rb-eq { display: inline-flex; align-items: center; gap: 4px; font-size: 12px; font-weight: 600; color: var(--c45-v2-text-brand); } .t7rb-eq .icon { font-size: 14px; }
.t7rb-diff { font-size: 12px; font-weight: 600; color: var(--c45-v2-text-warning); }
.t7rb-ta { height: auto; padding: 8px 12px; } .t7rb-ta textarea { width: 100%; border: 0; outline: 0; resize: vertical; font: inherit; background: transparent; }
.t7rb-t { font-size: var(--sh-fs-sm); }
.t7rb-note { display: flex; gap: 8px; margin: 0; padding: 10px 12px; border-radius: 8px; background: var(--c45-v2-surface-canvas); font-size: 12px; line-height: 18px; color: var(--c45-v2-text-secondary); } .t7rb-note .icon { flex: 0 0 auto; font-size: 16px; color: var(--c45-v2-text-warning); }
.t7rn-foot:has(.t7rb-ferr) { flex-wrap: wrap; } .t7rb-ferr { flex-basis: 100%; margin-bottom: 8px; }
.t7rb2-n b { font-size: 20px; line-height: 28px; white-space: nowrap; }
.t7rb-t td.is-num, .t7rb-t th.is-num { white-space: nowrap; } .t7rb-t td:first-child { min-width: 140px; }
.t7rb-t th, .t7rb-t td { padding-left: 8px; padding-right: 8px; } .t7rb-t th.is-num { white-space: normal; }

/* Kết quả ghi nhận chiết khấu web — hộp 600 (rebate-result-web.js, chốt Live 2026-12-02 PA1) */
.t7rx-t { font-size: var(--sh-fs-sm); border: 1px solid var(--c45-v2-border-default); border-radius: 8px; border-collapse: separate; border-spacing: 0; overflow: hidden; } .t7rx-t tbody tr:last-child td { border-bottom: 0; }
.t7rx-dn { color: var(--c45-v2-text-brand); font-weight: 600; }
.t7rx-note { display: flex; gap: 8px; align-items: center; margin: 0; font-size: 12px; color: var(--c45-v2-text-secondary); } .t7rx-note .icon { font-size: 16px; }
```

### CSS biên lai iPhone — `t7.css:2253-2257`, `:2437`

```css
.t7kgm .is-neg { color: var(--c45-v2-text-warning) !important; }
.t7kgm .t7kgm-two { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; align-self: stretch; margin: 16px 0 0; }
.t7kgm .t7kgm-two div { display: flex; flex-direction: column; gap: 2px; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-neutral-150); text-align: left; }
.t7kgm .t7kgm-two dt { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7kgm .t7kgm-two dd { margin: 0; font-size: 20px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7kgm .t7kgm-chg { margin: 8px 0 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); } /* P4 kết quả iPhone (Biên lai, Live 2026-12-05) — câu Tồn đã đổi */
```

### CSS P4 iPhone — `t7.css:2387-2436`

```css
.t7rbm .t7rbm-scroll { padding: 12px 16px 24px; background: var(--c45-v2-surface-canvas); }
.t7rbm .t7rbm-bottom { flex: 0 0 auto; padding: 12px 16px 30px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.t7rbm .t7rbm-req { font-style: normal; color: var(--c45-v2-text-danger); }
.t7rbm .t7rbm-sec { display: flex; justify-content: space-between; align-items: center; gap: 8px; margin: 20px 4px 8px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-group { margin: 0; padding: 0; list-style: none; border: 1px solid var(--c45-v2-border-default); border-radius: 12px; background: var(--c45-v2-surface-default); overflow: hidden; }
.t7rbm .t7rbm-group > li { position: relative; padding: 10px 12px 10px 16px; }
.t7rbm .t7rbm-group > li + li::before { content: ''; position: absolute; top: 0; left: 16px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t7rbm .t7rbm-form > li, .t7rbm .t7rbm-kv > li { display: flex; align-items: center; gap: 10px; min-height: 52px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-form > li > span:first-child { flex: none; width: 120px; color: var(--c45-v2-text-primary); }
.t7rbm .t7rbm-form > li > svg { flex: none; width: 18px; height: 18px; color: var(--c45-v2-text-muted); }
.t7rbm .t7rbm-v { flex: 1; text-align: right; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rbm .t7rbm-in { flex: 1; min-width: 0; display: flex; align-items: center; justify-content: space-between; gap: 6px; height: 38px; padding: 0 10px; border: 1px solid var(--c45-v2-border-strong, var(--c45-v2-border-default)); border-radius: 8px; }
.t7rbm .t7rbm-in b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rbm .t7rbm-in em { font-style: normal; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-kv > li { justify-content: space-between; min-height: 44px; }
.t7rbm .t7rbm-kv b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); text-align: right; }
.t7rbm .t7rbm-note { display: flex; gap: 8px; margin: 12px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-note svg { flex: 0 0 14px; width: 14px; height: 14px; margin-top: 1px; }
.t7rbm .t7rbm-ah { display: flex; justify-content: space-between; gap: 8px; }
.t7rbm .t7rbm-ah b { font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t7rbm .t7rbm-nums { display: flex; justify-content: space-between; margin-top: 4px; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-alloc small { display: block; margin-top: 6px; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-alloc > li { display: block; }
.t7rbm .t7rbm-tot { display: flex !important; justify-content: space-between; gap: 8px; background: var(--c45-v2-neutral-150); font-size: var(--sh-fs-xs); font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rbm .is-inv { background: var(--c45-v2-action-primary-default); }
.t7rbm .is-cogs { background: var(--c45-v2-text-warning); }
.t7rbm .t7rbm-lg { display: inline-flex; align-items: center; gap: 4px; font-weight: 500; }
.t7rbm .t7rbm-lg i { display: inline-block; width: 8px; height: 8px; border-radius: 2px; }
.t7rbm .t7rbm-lg i.is-cogs { margin-left: 6px; }
.t7rbm .t7rbm-bar { display: flex; gap: 2px; height: 8px; margin-top: 10px; border-radius: 4px; overflow: hidden; }
.t7rbm .t7rbm-bar i { display: block; height: 8px; }
.t7rbm .t7rbm-ph { color: var(--c45-v2-text-muted); font-size: var(--sh-fs-md); }
.t7rbm .t7rbm-in.is-invalid, .t7rbm .t7rbm-group.is-invalid { border-color: var(--c45-v2-text-danger); }
.t7rbm .t7rbm-err { margin: 6px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
.t7rbm .t7rbm-reason { flex-wrap: wrap; }
.t7rbm .t7rbm-reason > span:first-child { width: 100% !important; }
.t7rbm .t7rbm-area { flex-basis: 100%; height: 72px; align-items: flex-start; padding-top: 8px; }
.t7rbm .t7rbm-ban { margin-bottom: 8px; }
.t7rbm .t7rbm-hero { padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: 14px; background: var(--c45-v2-surface-default); }
.t7rbm .t7rbm-hero > small { font-size: var(--sh-fs-xs); font-weight: 700; color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-big { display: flex; align-items: baseline; justify-content: space-between; margin-top: 8px; padding: 6px 12px; border: 1.5px solid var(--c45-v2-action-primary-default); border-radius: 10px; }
.t7rbm .t7rbm-big b { font-size: 28px; line-height: 38px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rbm .t7rbm-big em { font-style: normal; font-size: 15px; color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-cmp { display: grid; grid-template-columns: 1fr 1fr; gap: 8px; margin: 10px 0 0; }
.t7rbm .t7rbm-cmp div { display: flex; flex-direction: column; gap: 2px; padding: 8px 10px; border-radius: 8px; background: var(--c45-v2-neutral-150); }
.t7rbm .t7rbm-cmp dt { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-cmp dd { margin: 0; font-size: 15px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t7rbm .t7rbm-cmp .is-warn { color: var(--c45-v2-text-warning); }
.t7rbm .t7rbm-cmp .is-same { font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); }
.t7rbm .t7rbm-why { margin: 10px 0 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
```

CSS dùng chung đã chép ở plan trước — đọc tại đó khi cần: trang luồng `.t7rn-*` (`t7.css:1175-1213`), hộp `.t7cp-d` / `.t7cs-dl` (`:1399-1401`, `:1428-1431`), bảng `.t7sw-table` (`:608-636`), ô nhập `.t7-input` / `.t7-label` (`:78-97`), thẻ / ô icon `.t7hw-card` / `.t7hw-ic` (`:540-547`) — xem [T7-F9 "Code prototype"](T7-F9-chuong-trinh-ncc.md#code-prototype-chép-nguyên-văn); phiếu `.t7kq-*` — [T7-F7](T7-F7-kiem-ke-dem-mu-dem-lai-ket-qua.md).
