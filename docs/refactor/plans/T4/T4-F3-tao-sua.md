# T4-F3 Tạo / sửa giá riêng (PR-04) + 4 hộp của form — Implementation Plan

> Phase: 10-8 (Theme 4 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-10, kể cả các mục "mặc định Claude chọn"; Q31 thêm và duyệt 2026-12-10) | Làm ⬜ | Review ⬜
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 4 (TH-04)" (kể cả "Rà luồng 2026-12-06"); TH-04 US-02.1…02.8, mục 5.3 PR-04 (F-01…F-08); README prototype điểm 22–37.
> **Phụ thuộc:** T4-F1 làm xong (route lồng `/pricing`, `PricingSubroutePage`, `logic/price_rule_list_view.dart` với `priceRuleStatusLook` / `effectiveText`). T4-F2 không bắt buộc.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** PR-04 đúng prototype Theme 4 đã chốt: iPhone là màn "gọn, giá nổi bật" (`form.js formPage`, chốt 2026-12-04); web là hộp 640 trên bảng Giá riêng, giữ route `/pricing/new`, `/pricing/:id/edit` (`form-web.js`, chốt 2026-12-01); web có 4 hộp mới ("Đến ngày" có lịch, "Tự động ghi đè giá trùng?" có so sánh giá đang trùng, "Rời khỏi màn hình?", "Lưu thay đổi?" hai thẻ), iPhone giữ 4 sheet hiện có. Sửa kèm các lỗi rà luồng 2026-12-06: `/pricing/:id/edit` mở thẳng tải theo id (F-01), "Từ ngày" mặc định hôm nay, "Lưu" mờ khi chưa sửa, `STATE_CHANGED` giữ form (F-07), màn không quyền không chớp mất (F-08), đổi ngày không tự hiện lưu ý ghi đè, tiền dấu chấm, chênh lệch có dấu đủ.

**Architecture:** `PricingFormPage` giữ cubit, hai `TextEditingController` (giá, ghi chú), lối rời form (`PopScope` + `PricingLeaveGuard` cho Back trình duyệt) và chọn thân theo `PricingSubrouteScope.isDialog`: `PriceRuleFormWide` (← `form-web.js`) hoặc `PriceRuleFormNarrow` (← `form.js formPage`). Hàm thuần (chênh lệch, định dạng tiền, lưới lịch, `canSave`) ở `logic/price_rule_form_view.dart`. Bốn lời hỏi đi qua dispatcher `presentation/widgets/form/price_rule_form_prompts.dart`: hộp (web) hoặc sheet cũ (iPhone). Máy chủ trả thêm dữ liệu giá đang trùng trong `details` của `DUPLICATE_ACTIVE_RULE` (chỉ thêm, không đổi chữ ký).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0; Postgres (Supabase) migration.

**Spec:** thiết kế "Theme 4 về Flutter" duyệt trong chat 2026-12-10 (chép ở T4-F1 mục "Thiết kế đã duyệt": F3 = PR-04 tạo / sửa + 4 hộp; `/pricing/:id/edit` mở thẳng → tải theo id + khung xương; máy chủ "giá đang trùng khi mở hộp ghi đè"). Nguồn hình: `specs/themes/theme-04/03.design/prototype/html/app/form.js` (hàm thuần + nhánh iPhone + sheet), `app/form-web.js` (toàn bộ), `app/ds.js` (ô nhập), `styles/t4.css:311-348`, `:542-634`, `:888-944`.

## Global Constraints

- Như T4-F1 Global Constraints (chữ / RPC / `Key` giữ trừ điều ghi ở Quyết định; màu `context.vColors` / `VColors.*`, số không có token kèm `// t4.css:<dòng>` hoặc `// tokens.css:<dòng>`; không sửa `c45_design_system`; không import `presentation/` / `logic/` feature khác; chỉ chạy test liệt kê; `dart run tool/check_feature_imports.dart` không thêm vi phạm).
- Migration: sửa migration chứa định nghĩa mới nhất của `create_customer_price_rule` / `update_customer_price_rule` = `20260810001_pricing_patch_overwrite_disabled_rules.sql` (grep 2026-12-10: các file sau không định nghĩa lại) theo quy tắc PLAN.md "sửa thẳng migration gốc tới P10" (như T4-F1). Lệnh DB người dùng tự chạy.
- Giữ `Key('wgt_e02_u04_fr01_01')` (tạo), `Key('wgt_e02_u06_fr01_01')` (sửa) ở gốc thân form, `Key('btn_price_rule_form_back')` ở nút ←, `Key('input_price_rule_note')`.
- Tiền: hiển thị `MoneyFormatter.format(amountMinor:, currencyCode:)` (`105.000đ`); ô nhập dấu chấm (Q9). Ngày `VDateTime.date`.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Route** (khối `/pricing` của T4-F1): `new` và `:ruleId/edit` đổi sang `pageBuilder: PricingSubroutePage(key: state.pageKey, maxWidth: 640, maxHeightFactor: 0.92 /* t4.css:544 */, child: PricingFormPage(...))`, `parentNavigatorKey: rootNavigatorKey`, `onExit: PricingLeaveGuard.onExit`. `edit`: `PricingFormPage(ruleId: state.pathParameters['ruleId']!, initialRule: state.extra as CustomerPriceRuleDetailDto?)` — **bỏ** nhánh `context.go('/pricing')` khi thiếu `extra` 🔧 | Thiết kế đã duyệt: hộp giữ route, mở thẳng URL không đá về danh sách |
| Q2 | **Ngăn xếp navigator** (**người dùng chốt 2026-12-10: đưa khung hộp chi tiết lên sớm**): form nằm ở root navigator ⇒ mọi route form có thể đẩy tiếp phải cũng ở root, nếu không sẽ vẽ **dưới** hộp. (a) `pick-customer`, `pick-product`, `pick-unit/:productId`: thêm `parentNavigatorKey: rootNavigatorKey`, giữ `builder` (trang toàn màn, F4 bỏ). (b) `:ruleId` (chi tiết — lối "Xem giá riêng hiện có"): `parentNavigatorKey: rootNavigatorKey`, `pageBuilder: PricingSubroutePage(maxWidth: 760, maxHeightFactor: 0.92, hideWhenCovered: true, child: PricingDetailPage(ruleId: …))` — **khung** của F5 làm trước; **nội dung** vẫn là trang chi tiết cũ (có app bar ←) đặt trong hộp tới khi F5 vẽ lại. (c) con `history`: cùng cách, `PricingSubroutePage(maxWidth: 1080, maxHeightFactor: 0.92, child: PricingHistoryPage(…))` (nội dung cũ tới F6). (d) `new` / `edit` cũng `hideWhenCovered: true` (chi tiết đè lên form → chỉ một nền mờ). Hệ quả: web mở chi tiết từ bảng là hộp trên bảng, thanh bên + dòng đang mở (F1 Q18) thấy phía sau; sửa từ chi tiết → hộp chi tiết ẩn, hộp sửa nằm trên bảng (đúng prototype) | Không đẩy được route vỏ (shell) lên trên route root; khớp kiến trúc cuối của F5 / F6 |
| Q3 | **`PricingSubroutePage` thêm `double maxHeightFactor = 0.85`** (sửa file T4-F1 chép; mặc định giữ hành vi F1). Form dùng 0.92 | Prototype `.t4fd { max-height: 92% }`; F5 chi tiết cũng 0.92 |
| Q4 | **`PricingLeaveGuard`** (`pricing/presentation/routing/pricing_leave_guard.dart`) **chép nguyên** `catalog/presentation/routing/product_leave_guard.dart` (21 dòng), đổi tên; đầu file `// Chép từ ProductLeaveGuard (T2). Gom về core/ sau — PLAN 10-8 Theme 4.` Form `register(_confirmLeave)` ở `initState`, `unregister` ở `dispose` | Back trình duyệt là `router.go`, không qua `PopScope` (T2 đã gặp) |
| Q5 | **Máy chủ — dữ liệu giá đang trùng:** trong `create_customer_price_rule` và `update_customer_price_rule`, `details` của `DUPLICATE_ACTIVE_RULE` thêm `'conflictingRule', jsonb_build_object('id', 'rulePriceMinor', 'currencyCode', 'effectiveFrom', 'effectiveTo', 'derivedStatus')` đọc từ dòng `v_conflicting_rule_id` (`derivedStatus` cùng `case` của `search` — `disabled` / `needs_review` / `expired` / `not_yet_effective` / `applying`, theo `current_date`). Giữ `conflictingRuleId`, `reason`. Không đổi tham số, không `drop` / `grant` lại. `reenable` để F5 | Thiết kế đã duyệt "F3 giá đang trùng khi mở hộp ghi đè"; không thêm lượt gọi |
| Q6 | **`PriceRuleConflictDto`** (`data/models/customer_price_rule.dart`): `{String id; int priceMinor; String currencyCode; DateTime effectiveFrom; DateTime? effectiveTo; CustomerPriceRuleDerivedStatus derivedStatus;}`. `PriceRuleConflictDto? priceRuleConflictFromDetails(Map<String, dynamic>? details)` ở `data/mappers/customer_price_rule_json.dart` dùng lại `_derivedStatus`; thiếu khoá / sai kiểu → `null` (đường lỗi, không ném) | Máy chủ chưa áp migration vẫn chạy: hộp ẩn khối so sánh |
| Q7 | **Trạng thái cubit** (`logic/price_rule_form_state.dart`): thêm `PriceRuleFormLoading` (F-01), `PriceRuleFormLoadFailed({required String code})` (`NOT_FOUND` / khác). `PriceRuleFormEditing` thêm `PriceRuleFormMode mode`, `int seed` (tăng mỗi lần nạp dữ liệu vào form: khởi tạo, tải theo id, "Tải lại"), `PriceRuleConflictDto? conflict`, `String? updatedByName`, `DateTime? updatedAt`; **bỏ** `hasConflictingRule` (chỉ do đổi ngày bật — 🔧 README điểm 28). Getter `bool get canSave => isValid && !isSubmitting && !hasStateChanged && (mode == create \|\| isDirty)` (← `form.js:37`) | Rà luồng 2026-12-06 |
| Q8 | **Cubit** (`PriceRuleFormCubit({required repository, PriceRuleFormMode mode = create, String? ruleId, CustomerPriceRuleDetailDto? existingRule, DateTime Function()? today})`, `today` mặc định `priceRuleToday` — hàm cấp đỉnh trong `logic/price_rule_form_view.dart`: `DateTime Function() priceRuleToday = _deviceToday;` (`VDateTime.currentBusinessDate` → `DateTime.utc(y, m, d)`), gán lại được trong test (`@visibleForTesting`) ⇒ test qua router thật (Task 3, Task 7) cố định 22/11/2026 mà không cần truyền qua route): (a) **tạo**: `effectiveFrom = today()` (US-02.4 FR-01 🔧, README 23), **không** tính là dirty; (b) **sửa có `existingRule`**: nạp ngay, **không** gọi lại; (c) **sửa chỉ có `ruleId`**: `Loading` → `getDetail` → nạp; `NOT_FOUND` / lỗi → `LoadFailed(code)`; `retryLoad()`; (d) sau khi có chi tiết, `availableActions` không có `edit` → `NoPermission`; (e) **`NoPermission` là trạng thái cuối** — `_handleBlocked(NO_PERMISSION)` không phát lại `Editing` 🔧 (README 30); (f) `isDirty` khi **sửa** = khác mốc (giá, từ ngày, đến ngày, ghi chú đã `trim`, rỗng = `null`), gõ rồi xoá về như cũ → không dirty; khi **tạo** = đã chọn / nhập bất kỳ ô nào hoặc đổi "Từ ngày" khác `today()`; (g) `updateDates` / `clearEffectiveTo` **không** bật lưu ý ghi đè; (h) `DUPLICATE_ACTIVE_RULE` → `conflictingRuleId` + `conflict = priceRuleConflictFromDetails(e.details)`; (i) `STATE_CHANGED` → giữ form, `hasStateChanged: true`; `reloadExistingRule()` thành công → nạp lại từ máy chủ (bỏ phần đang sửa — "Tải lại để xem phiên bản mới nhất"), `seed++`, `hasStateChanged: false`; lỗi → giữ form + `hasStateChanged` + phát `PriceRuleFormError(systemError)` rồi `Editing` (toast) | TH-04 F-01, F-07, F-08, US-02.4 |
| Q9 | **Tiền dấu chấm** (🔧 README 24; `VMoneyField` luôn gắn `VMoneyInputFormatter` dấu phẩy — `v_money_field.dart:187`, không dùng được): hàm thuần `String dottedAmount(int v)` (`105000` → `105.000`), `int? parseDottedAmount(String s)` (bỏ `.`; rỗng → `null`); `PriceRuleDottedMoneyFormatter extends TextInputFormatter` (chỉ số, nhóm 3 bằng `.`, giữ con trỏ theo số chữ số bên phải; chép kiểu `_VndGroupingFormatter` của sales, không import) + `PriceRuleMoneyMaxFormatter` sửa đọc dấu chấm (giữ trần 2.147.483.647). `price_rule_price_field.dart` viết lại thành 2 ô (Q12 iPhone, Q14 web) dùng chung formatter | Prototype `dotted()` `form.js:139`, `form-web.js:20` |
| Q10 | **Hàm thuần** `logic/price_rule_form_view.dart`: `String signedDiff(int diffMinor, int? baseMinor)` (← `form.js:131-137`: dấu `−` **U+2212**, `+`, số tiền tuyệt đối qua `MoneyFormatter`, `%` 1 chữ số thập phân dấu phẩy, `base` 0 / `null` → chỉ tiền); `bool isLongValue(String v) => v.length > 20`; `List<int?> monthGridCells(int year, int month)` (ô trống đầu = `null`, tuần bắt đầu **Thứ Hai**: `offset = (DateTime.utc(y, m, 1).weekday + 6) % 7`, **không** theo locale); `String priceRuleLastUpdatedText(String name, DateTime at)` → `'<name> · dd/MM/yyyy · HH:mm'` (giờ địa phương); `bool priceRuleDatesChanged(...)` | Test được độc lập |
| Q11 | **Thân chọn theo `PricingSubrouteScope.maybeOf(context)?.isDialog ?? false`** (không theo `isWideLayout` riêng) ⇒ kéo cửa sổ qua 840 khi đang mở: `PricingSubroutePage` giữ State (`_bodyKey`), controller + cubit còn nguyên, chỉ đổi thân | Một nguồn sự thật với khung |
| Q12 | **iPhone `PriceRuleFormNarrow`** theo `form.js:146-193` + CSS `t4.css:888-944` (bảng ánh xạ). Khác Flutter cũ (đều 🔧 theo chốt 2026-12-04): một ô "Sản phẩm & đơn vị"; dưới sàn = viền đỏ khối giá + dải "**Thấp hơn giá sàn.** Bạn vẫn có thể lưu…" trong khối (bỏ banner vàng đầu form); "So với giá hiện tại" chữ xám, "So với giá sàn" `textBrand` / đỏ; ghi đè giá trùng nằm ngay trên ô ngày; "Cập nhật gần nhất bởi …" một dòng cuối; sửa: ô khách / SP chỉ đọc, **không** UUID | `form.js:121-128` |
| Q13 | **Chọn khách / SP / ĐV trong F3** (F4 thay bằng sheet / hộp): giữ route `pick-*` cũ. iPhone ô "Sản phẩm & đơn vị": `push('/pricing/pick-product')` → có kết quả → `selectProduct` → `push('/pricing/pick-unit/<id>')` → có kết quả → `selectProductUnit`; bỏ ở bước 2 → ô ghi "`<SP>` · chưa chọn đơn vị". Web: 3 ô như prototype ("Đơn vị bán" mờ "Chọn sản phẩm trước" tới khi có SP) | Không chọn được đơn vị nếu không nối hai bước |
| Q14 | **Web `PriceRuleFormWide`** theo `form-web.js:12-44` + `t4.css:542-560` + khối dùng chung `t4.css:311-348`: khung `PricingDialogFrame` (đầu tiêu đề + phụ đề (sửa: tên khách) + × 40 tròn · thân cuộn đệm 8/24/20 khe 14 · chân canh phải "Hủy \| Lưu" cao 40). Tên phần thành nhãn nhỏ `t4fd-sec`; "Sản phẩm \| Đơn vị bán", "Từ ngày \| Đến ngày" 2 cột khe 16; ô giá nửa ngang; thẻ so sánh `t4-summary` (Q16); cảnh báo là `VBanner` ở đầu thân (stale, dưới sàn, ghi đè — web **giữ** banner). Sửa: `PriceRuleFormIdentityCard` **bỏ dòng mã khách UUID** 🔧, cuối thân `PriceRuleFormLastUpdatedCard` | Chốt web 2026-12-01 + rà luồng |
| Q15 | **`PricingDialogFrame`** (`presentation/widgets/form/pricing_dialog_frame.dart`): `({required String title, String? subtitle, required VoidCallback? onClose, required Widget body, Widget? footer, double? width, bool scrollBody = true, EdgeInsets bodyPadding})` — hộp nền `surface`, bo `VRadius.sheet`, bóng `0 16 32 α.16` (`t4.css:544`), `Material(type: transparency)`; đầu `t4fd-head`, chân `t4fd-foot`. Dùng cho form web, chặn web, 3 hộp con (Q19–Q21). `width: null` → theo ràng buộc cha (form trong `PricingSubroutePage` 640) | Một khuôn cho 5 hộp |
| Q16 | **Thẻ so sánh web** (`t4-summary`, `form.js:80-89`): nền `successBg`, viền 1 `primary`, bo card, đệm 16; hàng nhãn `bodySmall` w500 `textPrimary` \| giá trị mono 14 w600 canh phải, đệm dưới 8; "So với giá hiện tại" **không tô màu** (🔧 rà luồng: Flutter cũ đỏ / xanh), "So với giá sàn" đỏ khi dưới sàn, `primary` khi không; giá trị > 20 ký tự → nhãn trên, giá trị dưới canh phải (khe 2). Hiện khi `showReadinessSummary` (giữ) | `form.js:80-89`, `t4.css:324-329` |
| Q17 | **Không quyền (F-08):** iPhone giữ `VPageScaffold(showBackButton)` + `PriceRuleFormNoPermissionState` (`form.js:196-202`); web: `PricingDialogFrame(title, không chân)` thân đệm 32/24/36 canh giữa: `VEmptyState` khoá tone primary + khe 24 + `VButton('Đóng')` (`form-web.js:49-56`). "Đóng" / × → `pop()` không hỏi rời. Tạo: chỉ biết khi máy chủ trả `NO_PERMISSION` lúc lưu (danh sách đã ẩn nút tạo khi thiếu `create_manual`); sửa: biết ngay khi tải (Q8d) | TH-04 F-08, AC-02 US-02.7 |
| Q18 | **Đang tải / lỗi tải (F-01, chỉ sửa mở thẳng):** **mặc định Claude chọn** — prototype không vẽ. iPhone: thanh "Sửa giá riêng" + khung xương (khối 2 dòng 56, khối giá 120, hai ô ngày 60, ghi chú 72 — `VSkeleton` bo card, khe 12 như thân); chân "Hủy" bật, "Lưu" mờ. Web: `PricingDialogFrame('Sửa giá riêng')` + khung xương cùng nhịp thân web (nhãn nhỏ + ô 40), chân "Hủy" bật / "Lưu" mờ. `LoadFailed(NOT_FOUND)` → `VEmptyState` "Không tìm thấy giá riêng" + "Giá riêng này không còn tồn tại hoặc đã bị xóa." + "Đóng"; lỗi khác → "Không tải được giá riêng." + "Thử lại" (`retryLoad`) + "Đóng" | TH-04 5.3 F-01 |
| Q19 | **Hộp "Đến ngày" web** (`PriceRuleEffectiveToDialog`, `form-web.js:63-92`, `t4.css:561-583`): rộng 360; đầu "Đến ngày" + ×; thân đệm 12/16: nút "Không giới hạn" (đang chọn: viền `borderBrand`, nền `surfaceBrand`, chữ `textBrand`, ✓ 18 `primary`; chưa chọn: viền `borderInput`, ✓ trong suốt), "hoặc chọn ngày cụ thể", lịch tháng tự vẽ (`monthGridCells`, đầu "Tháng m, yyyy" + ‹ › 32 tròn; ngày 36 tròn; trước `minDate` mờ .45 không bấm; ngày chọn nền `primary` chữ `textInverse`); chân "Hủy \| Xong". `minDate = max(today, effectiveFrom)` (giữ code cũ `price_rule_form_body.dart:176-180`). Mở ra: đang không giới hạn → nút sáng, tháng của `minDate`; đang có ngày → ngày sáng, tháng của ngày đó. Chọn ngày → tắt "Không giới hạn"; chạm "Không giới hạn" → bỏ ngày. "‹" mờ khi tháng trước toàn bộ < `minDate`. "Xong" → `({bool unlimited, DateTime? date})`; "Hủy" / × / Esc / nền → `null`. Ô "Từ ngày" web giữ `VDatePicker` (prototype chỉ đổi "Đến ngày") | Chốt web 2026-12-01 |
| Q20 | **Hộp ghi đè web** (`PriceRuleOverwriteDialog`, `form-web.js:94-112`, `t4.css:584-604`): rộng 480; câu hỏi; khách + "`<SP>` · `<ĐV>`"; khối so sánh (chỉ khi `conflict != null`): hàng cũ nền `neutral50`, chữ `textMuted` **gạch ngang**, nhãn `VBadge(priceRuleStatusLook(conflict.derivedStatus).label, tone neutral, small)` (**không** viết cứng "Đang áp dụng" — giá trùng có thể đã tắt / chưa hiệu lực), giá + "Hiệu lực: `effectiveText`"; mũi tên ↓ 24 tròn viền đè giữa hai hàng; hàng mới nhãn "Giá mới" tone success, giá form + hiệu lực form. Ghi chú xám (`t4ow-note`): tạo "Tạo giá riêng này sẽ tự động ghi đè…", sửa "Cập nhật thời gian hiệu lực này sẽ tự động ghi đè…" (câu US-02.8 FR-02). "Hủy" → `false`, "Ghi đè & Lưu" → `true`. Thực tế chỉ hiện khi **tạo** (sửa đổi ngày đã đồng ý ở "Lưu thay đổi?", Q22). Máy chủ trả **một** giá trùng (đang hoạt động trước, rồi mới nhất) dù ghi đè xoá **mọi** giá trùng — hộp chỉ vẽ một hàng cũ như prototype | Chốt web; README 36 |
| Q21 | **Hộp rời web** (`PriceRuleLeaveDialog`, `form-web.js:114-122`, `t4.css:605-614`): rộng 340, đệm 28/24/16, chữ canh giữa, `Semantics(scopesRoute, namesRoute)` như alertdialog; "Rời khỏi màn hình?" + "Những thay đổi chưa lưu sẽ bị mất."; khe 20 rồi cột khe 4: `VButton('Ở lại chỉnh sửa', primary, full, h40)` → `false` (autofocus), `VButton('Rời khỏi', tertiary, tone danger, full, h40)` → `true`. Esc / nền → `false` | README 35 |
| Q22 | **Hộp "Lưu thay đổi?" web** (`PriceRuleSaveConfirmDialog`, `form-web.js:124-139`, `t4.css:615-634`): rộng 520; đầu "Lưu thay đổi?" + phụ đề "Bạn có chắc muốn cập nhật giá riêng này?" + × (đầu canh trên); thân đệm 16/24/20 khe 16: cặp thẻ `1fr 28 1fr` "Hiện tại" (nền `neutral50`, giá mono 20/30 w700 `textSecondary`) → "Sau khi lưu" (nền `surfaceBrand`, viền `borderBrand`, giá `textBrand`, dòng phụ `textPrimary`); dòng phụ "Đến ngày: …"; **sửa kèm**: "Từ ngày" đổi → thêm dòng "Từ ngày: …" trên "Đến ngày" ở cả hai thẻ, và ghi chú ghi đè hiện khi **một trong hai** ngày đổi (prototype chỉ xét "Đến ngày" ⇒ chỉ đổi "Từ ngày" thì hộp không thấy gì đổi, trái US-02.8 FR-02 và sheet iPhone) — **mặc định Claude chọn**. Ghi chú `t4ow-note` "**Lưu ý tự động ghi đè.** Cập nhật…"; "Lý do thay đổi (không bắt buộc)" `VTextArea` 2 dòng gợi ý "Nhập lý do thay đổi...", `maxLength` 200, "n/200" caption w600 `textMuted` canh phải dưới ô; "Hủy \| Lưu thay đổi". Kết quả cùng kiểu `PriceRuleSaveConfirmSheet.show` (`({bool confirmed, String? changeReason})?`) | Chốt web; README 37 |
| Q23 | **Dispatcher** (`presentation/widgets/form/price_rule_form_prompts.dart`): `Future<bool> confirmPriceRuleLeave(BuildContext)`, `Future<bool> confirmPriceRuleOverwrite(BuildContext, {required PriceRuleOverwriteSummary summary})`, `Future<({bool confirmed, String? changeReason})?> confirmPriceRuleSave(BuildContext, {...})`, `Future<({bool unlimited, DateTime? date})?> pickPriceRuleEffectiveTo(BuildContext, {DateTime? current, required DateTime minDate})`. `isDialog` → `showDialog(useRootNavigator: true, barrierColor: VColors.neutral900.withValues(alpha: .48), builder: hộp)`; không → **sheet iPhone hiện có, giữ nguyên chữ / bố cục** (`showPriceRuleLeaveFormDialog`, `showPriceRuleOverwriteConfirmDialog`, `PriceRuleSaveConfirmSheet.show`, sheet "Đến ngày" chuyển từ `price_rule_form_body.dart:131-196` sang `price_rule_effective_to_sheet.dart` không đổi hình) | `main.js:30-44`: iPhone vẽ sheet cũ |
| Q24 | **Luồng lưu** (giữ logic `_BottomBar._onSave`, đổi chỗ hỏi): tạo → `submit()`; `DUPLICATE` → `confirmPriceRuleOverwrite` → `true` → `confirmOverwrite()`; `false` → form hiện lưu ý ghi đè + "Xem giá riêng hiện có" (iPhone khối xanh trên ô ngày, web banner). Sửa → `confirmPriceRuleSave` → huỷ thì thôi; ngày đổi → `confirmOverwrite(changeReason)`, không đổi → `submit(changeReason)`. Lỗi khác → toast theo `_mapErrorToMessage` (giữ chữ) | US-02.6, US-02.8 |
| Q25 | **Toast thành công qua messenger gốc**: `PricingSubroutePage` có `ScaffoldMessenger` riêng ⇒ toast gọi trước `pop` chết theo route. `VToast.show(Navigator.of(context, rootNavigator: true).context, …)` rồi `pop(rule)`; tạo mở thẳng URL (không `canPop`) → `go('/pricing/<id>')` như cũ. Toast lỗi giữ messenger của route (hiện trên hộp) | `v_toast.dart:34` dùng `ScaffoldMessenger.of(context)` |
| Q26 | **Rời form:** ← (iPhone), × / "Hủy" (web), Esc, chạm nền (web), vuốt / Back hệ thống → `PopScope(canPop: _allowPop \|\| !dirty)` → `_requestLeave()` → `confirmPriceRuleLeave`; Back trình duyệt → `PricingLeaveGuard` → cùng hàm. Đang lưu: "Hủy" mờ, rời bị chặn (`_confirmLeave` trả `false` khi `isSubmitting`). Không quyền / lỗi tải / đang tải → rời không hỏi. **Chống hỏi hai lần** (theo `edit_store_price_rule_page.dart:133-146`): mọi `pop` do code gọi ("Rời khỏi", lưu xong, "Đóng" ở màn chặn) đặt `_leaving = true` **trước** khi `pop` / `go`; `_confirmLeave()` trả `true` ngay khi `_leaving \|\| !dirty \|\| state không phải Editing` — vì `pop` cũng kích `GoRoute.onExit` | US-02.7 FR-03 |
| Q27 | **"Từ ngày" khi sửa:** `firstDate = min(today, mốc effectiveFrom)` (giá riêng bắt đầu từ quá khứ: `showDatePicker` assert khi `initialDate < firstDate`) — **sửa kèm**. Tạo giữ `firstDate = today` | Lỗi tiềm ẩn ở `price_rule_form_body.dart:297` |
| Q28 | **Nạp lại controller:** trang nghe `seed` đổi (`listenWhen: prev.seed != cur.seed`) → ghi `dottedAmount(price)` vào ô giá, ghi chú vào ô ghi chú (đặt con trỏ cuối). Gõ không đụng `seed` ⇒ không ghi đè chữ đang gõ | Mở thẳng / "Tải lại" trước đây để chữ cũ |
| Q29 | **Khoá mới:** form iPhone `Key('price_rule_form_narrow')`, web `Key('price_rule_form_wide')` (bọc trong gốc `wgt_*`); ô giá `Key('input_price_rule_price')`; ô "Sản phẩm & đơn vị" `Key('btn_price_rule_pick_product_unit')`, khách `Key('btn_price_rule_pick_customer')`, SP web `Key('btn_price_rule_pick_product')`, ĐV web `Key('btn_price_rule_pick_unit')`; "Từ ngày" `Key('btn_price_rule_effective_from')`, "Đến ngày" `Key('btn_price_rule_effective_to')`; "Hủy" `Key('btn_price_rule_form_cancel')`, "Lưu" `Key('btn_price_rule_form_save')`; "Tải lại" `Key('btn_price_rule_form_reload')`; "Xem giá riêng hiện có" `Key('btn_price_rule_view_conflict')`; hộp `Key('price_rule_effective_to_dialog' \| 'price_rule_overwrite_dialog' \| 'price_rule_leave_dialog' \| 'price_rule_save_confirm_dialog')`; ngày lịch `ValueKey('price_rule_cal_<yyyy-MM-dd>')`, "Không giới hạn" `Key('btn_price_rule_effective_unlimited')`, "Xong" `Key('btn_price_rule_effective_done')` | Test không phụ thuộc chữ / kiểu |
| Q30 | **Xoá** `price_rule_form_body.dart`, `price_rule_form_readiness_summary.dart`, `price_rule_form_state_banner.dart` / `PriceRuleFormStateChangedState` trong `price_rule_form_blocking_states.dart` (grep trước khi xoá; `PriceRuleFormNoPermissionState` giữ), các dòng export tương ứng ở `lib/features/pricing/presentation.dart`. `PriceRuleBelowFloorBanner` (`price_rule_warning_banner.dart`) giữ — web dùng | Thay bằng Narrow / Wide |
| Q31 | **Sửa kèm — `PricingSubroutePage` chỉ ẩn khi bị route trang che** 🔧 (chuyển từ T4-F5 Q6, người dùng chốt 2026-12-10). Hiện `_CoverAware` (chép ở F1) ẩn khi `ModalRoute.isCurrent == false`, tức cả khi trên nó là `showDialog` / sheet. Hệ quả: mở hộp rời / ghi đè / lưu / "Đến ngày" (Q19–Q23) thì form web biến mất phía sau, trái prototype `form-sheet__*-1280`. Sửa: bọc `AnimatedBuilder(animation: ModalRoute.of(context)!.secondaryAnimation!)`, `visible: status == dismissed \|\| status == reverse`. Hiện lại ngay khi route trên bắt đầu đóng, không trống 150 ms lúc mờ dần. `PageRoute.canTransitionTo` chỉ nhận `PageRoute`, nên: route trang (chi tiết, lịch sử, form) che → ẩn; `DialogRoute` / sheet (`PopupRoute`) che → vẫn hiện. `catalog` (T2) có cùng lỗi, ngoài phạm vi | Thấy khi viết T4-F5 |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-10** (`node tools/capture.mjs form__`, `form-edit__`, `form-sheet__`; prototype có sửa chưa commit sau ảnh 2026-12-06) 390 × 844 / 1280 × 800. Cột Flutter: golden Task 7.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| form__new | ![](img/T4-F3/proto-form__new-390.png) | ![](img/T4-F3/flutter-form__new-390.png) | ![](img/T4-F3/proto-form__new-1280.png) | ![](img/T4-F3/flutter-form__new-1280.png) |
| form__customer-picked | ![](img/T4-F3/proto-form__customer-picked-390.png) | ![](img/T4-F3/flutter-form__customer-picked-390.png) | ![](img/T4-F3/proto-form__customer-picked-1280.png) | ![](img/T4-F3/flutter-form__customer-picked-1280.png) |
| form__filled | ![](img/T4-F3/proto-form__filled-390.png) | ![](img/T4-F3/flutter-form__filled-390.png) | ![](img/T4-F3/proto-form__filled-1280.png) | ![](img/T4-F3/flutter-form__filled-1280.png) |
| form__price-only-list | ![](img/T4-F3/proto-form__price-only-list-390.png) | ![](img/T4-F3/flutter-form__price-only-list-390.png) | ![](img/T4-F3/proto-form__price-only-list-1280.png) | ![](img/T4-F3/flutter-form__price-only-list-1280.png) |
| form__below-floor | ![](img/T4-F3/proto-form__below-floor-390.png) | ![](img/T4-F3/flutter-form__below-floor-390.png) | ![](img/T4-F3/proto-form__below-floor-1280.png) | ![](img/T4-F3/flutter-form__below-floor-1280.png) |
| form__above-list | ![](img/T4-F3/proto-form__above-list-390.png) | ![](img/T4-F3/flutter-form__above-list-390.png) | ![](img/T4-F3/proto-form__above-list-1280.png) | ![](img/T4-F3/flutter-form__above-list-1280.png) |
| form__conflict | ![](img/T4-F3/proto-form__conflict-390.png) | ![](img/T4-F3/flutter-form__conflict-390.png) | ![](img/T4-F3/proto-form__conflict-1280.png) | ![](img/T4-F3/flutter-form__conflict-1280.png) |
| form__submitting | ![](img/T4-F3/proto-form__submitting-390.png) | ![](img/T4-F3/flutter-form__submitting-390.png) | ![](img/T4-F3/proto-form__submitting-1280.png) | ![](img/T4-F3/flutter-form__submitting-1280.png) |
| form__save-error | ![](img/T4-F3/proto-form__save-error-390.png) | ![](img/T4-F3/flutter-form__save-error-390.png) | ![](img/T4-F3/proto-form__save-error-1280.png) | ![](img/T4-F3/flutter-form__save-error-1280.png) |
| form__note-long | ![](img/T4-F3/proto-form__note-long-390.png) | ![](img/T4-F3/flutter-form__note-long-390.png) | ![](img/T4-F3/proto-form__note-long-1280.png) | ![](img/T4-F3/flutter-form__note-long-1280.png) |
| form__no-permission | ![](img/T4-F3/proto-form__no-permission-390.png) | ![](img/T4-F3/flutter-form__no-permission-390.png) | ![](img/T4-F3/proto-form__no-permission-1280.png) | ![](img/T4-F3/flutter-form__no-permission-1280.png) |
| form-edit__edit | ![](img/T4-F3/proto-form-edit__edit-390.png) | ![](img/T4-F3/flutter-form-edit__edit-390.png) | ![](img/T4-F3/proto-form-edit__edit-1280.png) | ![](img/T4-F3/flutter-form-edit__edit-1280.png) |
| form-edit__edit-dates | ![](img/T4-F3/proto-form-edit__edit-dates-390.png) | ![](img/T4-F3/flutter-form-edit__edit-dates-390.png) | ![](img/T4-F3/proto-form-edit__edit-dates-1280.png) | ![](img/T4-F3/flutter-form-edit__edit-dates-1280.png) |
| form-edit__edit-below | ![](img/T4-F3/proto-form-edit__edit-below-390.png) | ![](img/T4-F3/flutter-form-edit__edit-below-390.png) | ![](img/T4-F3/proto-form-edit__edit-below-1280.png) | ![](img/T4-F3/flutter-form-edit__edit-below-1280.png) |
| form-edit__state-changed | ![](img/T4-F3/proto-form-edit__state-changed-390.png) | ![](img/T4-F3/flutter-form-edit__state-changed-390.png) | ![](img/T4-F3/proto-form-edit__state-changed-1280.png) | ![](img/T4-F3/flutter-form-edit__state-changed-1280.png) |
| form-edit__no-permission | ![](img/T4-F3/proto-form-edit__no-permission-390.png) | ![](img/T4-F3/flutter-form-edit__no-permission-390.png) | ![](img/T4-F3/proto-form-edit__no-permission-1280.png) | ![](img/T4-F3/flutter-form-edit__no-permission-1280.png) |
| form-sheet__effective-to | ![](img/T4-F3/proto-form-sheet__effective-to-390.png) | ![](img/T4-F3/flutter-form-sheet__effective-to-390.png) | ![](img/T4-F3/proto-form-sheet__effective-to-1280.png) | ![](img/T4-F3/flutter-form-sheet__effective-to-1280.png) |
| form-sheet__overwrite | ![](img/T4-F3/proto-form-sheet__overwrite-390.png) | ![](img/T4-F3/flutter-form-sheet__overwrite-390.png) | ![](img/T4-F3/proto-form-sheet__overwrite-1280.png) | ![](img/T4-F3/flutter-form-sheet__overwrite-1280.png) |
| form-sheet__leave | ![](img/T4-F3/proto-form-sheet__leave-390.png) | ![](img/T4-F3/flutter-form-sheet__leave-390.png) | ![](img/T4-F3/proto-form-sheet__leave-1280.png) | ![](img/T4-F3/flutter-form-sheet__leave-1280.png) |
| form-sheet__save-confirm | ![](img/T4-F3/proto-form-sheet__save-confirm-390.png) | ![](img/T4-F3/flutter-form-sheet__save-confirm-390.png) | ![](img/T4-F3/proto-form-sheet__save-confirm-1280.png) | ![](img/T4-F3/flutter-form-sheet__save-confirm-1280.png) |
| form-sheet__save-confirm-dates | ![](img/T4-F3/proto-form-sheet__save-confirm-dates-390.png) | ![](img/T4-F3/flutter-form-sheet__save-confirm-dates-390.png) | ![](img/T4-F3/proto-form-sheet__save-confirm-dates-1280.png) | ![](img/T4-F3/flutter-form-sheet__save-confirm-dates-1280.png) |

Thêm (không có cặp prototype): `flutter-form-edit__loading-390.png` / `-1280.png` (Q18), `flutter-form-edit__load-failed-1280.png`, `flutter-form__filled-840.png` (hộp 640 trong 840, không thanh bên), `flutter-form-sheet__save-confirm-from-1280.png` (chỉ đổi "Từ ngày", Q22).

**Lệch có chủ đích:**
- Nền 1280: ca **tạo** và **sửa** đều là bảng của F1 (Q2: hộp chi tiết ẩn khi hộp sửa đè lên) — so cả nền; dòng đang mở tô xanh chỉ có khi đi từ bảng (ca mở thẳng URL không tô).
- `form__customer-picked` 390: prototype có SP chưa có ĐV nên ô ghi "Amoxicillin 500mg · chưa chọn đơn vị" (Flutter cũng thế, Q13).
- `form__save-error` 1280: toast là `SnackBar` của `Scaffold` trong route (đáy cửa sổ), prototype đặt ngay trên chân hộp.
- Ngày "hôm nay" golden gán `priceRuleToday = () => DateTime.utc(2026, 11, 22)` (khớp mẫu prototype; Q8).
- Ca `form-sheet__*` 390 là sheet cũ của Flutter — prototype cũng vẽ sheet cũ (`main.js:37-41`), chỉ so khớp.

## Code prototype (chép nguyên văn)

### Hàm thuần + cảnh báo — `app/form.js:30-40`, `:105-119`, `:130-139`

(`diffWithPercent` `form.js:23-28` là cách Flutter cũ làm mất dấu trừ — không chép, thay bằng `signedDiff`.)

```js
/** PriceRuleFormEditing.showReadinessSummary: có giá > 0 và (có giá hiện tại hoặc có giá sàn không ẩn). */
export const showSummary = (f) => f.price != null && f.price > 0 && (f.list != null || (!f.floorHidden && f.floor != null));
/** isBelowFloor. */
export const isBelowFloor = (f) => !f.floorHidden && f.floor != null && f.price != null && f.price < f.floor;
/** isValid: đủ khách, sản phẩm, đơn vị, giá > 0, từ ngày. */
export const isValid = (f) => !!(f.customer && f.product && f.unit && f.price > 0 && f.from);
/** Nút Lưu sáng: hợp lệ; sửa thì phải đã đổi gì đó; dữ liệu đã đổi (stale) thì phải "Tải lại" trước. Rà luồng 2026-12-06. */
export const canSave = (f) => isValid(f) && !f.submitting && !f.stale && (f.mode !== 'edit' || !!f.dirty);

/** _ComparisonRow: giá trị dài hơn 20 ký tự → nhãn và giá trị xếp 2 dòng (giá trị canh phải). */
export const isLongValue = (v) => v.length > 20;

/** Câu F-07 (TH-04 US-02.8 FR-04). */
export const STALE_TITLE = 'Dữ liệu đã thay đổi';
export const STALE_DESC = 'Giá riêng này vừa được cập nhật bởi người khác. Tải lại để xem phiên bản mới nhất.';

export function warnings(f) {
  const out = [];
  if (f.stale) out.push(banner('warning', STALE_TITLE, STALE_DESC, { footer: '<button type="button" class="t4-bannerlink">Tải lại</button>' }));
  if (isBelowFloor(f)) out.push(banner('warning', 'Giá riêng thấp hơn giá sàn', 'Bạn vẫn có thể lưu nếu có quyền ghi đè giá sàn.'));
  if (f.conflict || f.conflictId) {
    const link = f.conflictId ? '<button type="button" class="t4-bannerlink">Xem giá riêng hiện có &gt;</button>' : '';
    out.push(banner('info', 'Lưu ý tự động ghi đè giá trùng', 'Khoảng thời gian hiệu lực mới bị trùng với giá riêng đang áp dụng khác. Khi lưu, hệ thống sẽ tự động ghi đè giá riêng cũ.', { footer: link }));
  }
  return out.length ? `<div class="t4-warnings">${out.join('')}</div>` : '';
}

/** Chênh lệch có dấu đủ cho iPhone: "−10.741đ (−9,3%)", "+14.259đ (+15,7%)"; base 0 → chỉ tiền. */
export function signedDiff(diff, base) {
  const sign = diff > 0 ? '+' : diff < 0 ? '−' : '';
  const label = `${sign}${money(Math.abs(diff))}`;
  if (!base) return label;
  const pct = Math.abs((diff / base) * 100).toFixed(1).replace('.', ',');
  return `${label} (${sign}${pct}%)`;
}

const dotted = (n) => String(n).replace(/\B(?=(\d{3})+(?!\d))/g, '.');
```

(`f.conflict` trong `warnings` = `hasConflictingRule` cũ — Q7 bỏ; banner chỉ còn theo `conflictingRuleId`.)

### Thẻ dùng chung web — `app/form.js:79-103`

```js
export function summaryCard(f) {
  const floor = f.floorHidden ? null : f.floor;
  const rows = [];
  if (f.list != null) rows.push(['Giá hiện tại', money(f.list), '']);
  if (floor != null) rows.push(['Giá sàn', money(floor), '']);
  // Rà luồng 2026-12-06: chênh lệch có dấu đủ (signedDiff); so với giá hiện tại chữ thường, chỉ dưới sàn mới đỏ (như iPhone).
  if (f.price != null && f.list != null) rows.push(['So với giá hiện tại', signedDiff(f.price - f.list, f.list), '']);
  if (f.price != null && floor != null) rows.push(['So với giá sàn', signedDiff(f.price - floor, floor), f.price < floor ? 'danger' : 'success']);
  return `<div class="t4-summary">${rows.map(([l, v, tone]) => `<div class="t4-cmp${isLongValue(v) ? ' is-long' : ''}"><span>${esc(l)}</span><b class="${tone ? `is-${tone}` : ''}">${esc(v)}</b></div>`).join('')}</div>`;
}

/** PriceRuleFormIdentityCard (sửa): VCard đệm 12; avatar 40 (chữ 16) + tên w600 (bỏ dòng mã khách UUID, rà luồng 2026-12-06); khe 16; "Sản phẩm" | giá trị, khe 8 (+4), "Đơn vị bán" | giá trị. */
export function identityCard(f) {
  return card(`<div class="t4-idcard">
    <div class="t4-idcard__head">${avatar(f.customer).replace('font-size:14px', 'font-size:16px')}<div><b>${esc(f.customer)}</b></div></div>
    <div class="t4-kv"><span>Sản phẩm</span><b>${esc(f.product)}</b></div>
    <div class="t4-kv"><span>Đơn vị bán</span><b>${esc(f.unit)}</b></div>
  </div>`, { pad: false, cls: 't4-idcard-wrap' });
}

/** PriceRuleFormLastUpdatedCard: VCard nền surfaceAlt đệm 12; VIconBox info 36 (nền surface) + "Cập nhật gần nhất" w700 / "Cập nhật bởi: …" / thời gian bodySmallMono. */
export function lastUpdatedCard(f) {
  return card(`<div class="t4-lastupd">${iconBox({ ic: 'info', size: 36, iconSize: 18, cls: 't4-ibox--muted' })}<div><b>Cập nhật gần nhất</b><span>Cập nhật bởi: ${esc(f.updatedBy)}</span><span class="t4-mono">${esc(f.updatedAt)}</span></div></div>`, { pad: false, cls: 't4-lastupd-wrap' });
}
```

### iPhone — `app/form.js:141-193`

```js
function pickLine(label, value, hint, { disabled = false, readonly = false } = {}) {
  const tag = readonly ? 'div' : 'button';
  return `<${tag}${readonly ? '' : ' type="button"'} class="t4mfm-line${readonly ? ' is-readonly' : ''}"${disabled ? ' disabled' : ''}><small>${esc(label)}${readonly ? '' : ' *'}</small><span class="${value ? 'has-value' : ''}">${esc(value || hint)}</span>${readonly ? '' : icon('chevronRight')}</${tag}>`;
}

function priceBlock(f) {
  const floor = f.floorHidden ? null : f.floor;
  const below = isBelowFloor(f);
  const cmp = (label, val) => `<span>${label}<b>${val != null ? money(val) : '—'}</b></span>`;
  const diffs = [];
  if (f.price > 0 && f.list != null) diffs.push(`<div class="t4mfm-diff"><span>So với giá hiện tại</span><b>${esc(signedDiff(f.price - f.list, f.list))}</b></div>`);
  if (f.price > 0 && floor != null) diffs.push(`<div class="t4mfm-diff${below ? ' is-danger' : ' is-ok'}"><span>So với giá sàn</span><b>${esc(signedDiff(f.price - floor, floor))}</b></div>`);
  const warn = below ? `<p class="t4mfm-warn">${icon('alert')}<span><b>Thấp hơn giá sàn.</b> Bạn vẫn có thể lưu nếu có quyền ghi đè giá sàn.</span></p>` : '';
  return `<div class="t4mfm-price${below ? ' is-below' : ''}"><small>Giá riêng cho khách *</small>
    <label><input inputmode="numeric" value="${f.price != null ? dotted(f.price) : ''}" placeholder="0" aria-label="Giá riêng cho khách"><span>đ</span></label>
    <div class="t4mfm-cmp">${cmp('Giá hiện tại', f.list)}${cmp('Giá sàn', floor)}</div>${diffs.join('')}${warn}</div>`;
}

function conflictNote(f) {
  if (!(f.conflict || f.conflictId)) return '';
  const link = f.conflictId ? '<button type="button" class="t4mfm-link">Xem giá riêng hiện có</button>' : '';
  return `<div class="t4mfm-note-info">${icon('info')}<div><b>Lưu ý tự động ghi đè giá trùng</b><span>Thời gian hiệu lực trùng với giá riêng đang áp dụng khác. Khi lưu, giá riêng cũ sẽ bị ghi đè.</span>${link}</div></div>`;
}

function formBody(f) {
  const edit = f.mode === 'edit';
  const stale = f.stale ? `<div class="t4mfm-note-info is-warn">${icon('alert')}<div><b>${STALE_TITLE}</b><span>${STALE_DESC}</span><button type="button" class="t4mfm-link">Tải lại</button></div></div>` : '';
  // Một ô "Sản phẩm & đơn vị" (mở sheet gộp PR-06 + PR-07): "Amoxicillin 500mg · Hộp"; có SP chưa có ĐV → "… · chưa chọn đơn vị".
  const pu = f.product ? `${f.product} · ${f.unit || 'chưa chọn đơn vị'}` : '';
  const box = edit
    ? `${pickLine('Khách hàng', f.customer, '', { readonly: true })}${pickLine('Sản phẩm & đơn vị', pu, '', { readonly: true })}`
    : `${pickLine('Khách hàng', f.customer, 'Chọn khách hàng')}${pickLine('Sản phẩm & đơn vị', pu, 'Chọn sản phẩm và đơn vị bán')}`;
  const date = (label, value, hint) => `<button type="button" class="t4mfm-date"><small>${label}</small><span class="${value ? 'has-value' : ''}">${icon('calendar')}${esc(value || hint)}</span></button>`;
  const noteLen = [...(f.note || '')].length;
  return `<div class="t4mfm-scroll">
    ${stale}<div class="t4mfm-box">${box}</div>
    ${priceBlock(f)}
    ${conflictNote(f)}
    <div class="t4mfm-dates">${date('Từ ngày *', f.from, 'Chọn ngày')}${date('Đến ngày', f.to, 'Không giới hạn')}</div>
    <label class="t4mfm-notefield"><small>Ghi chú</small><textarea rows="${noteLen > 60 ? 3 : 2}" placeholder="Không bắt buộc">${esc(f.note)}</textarea><span>${noteLen}/500</span></label>
    ${edit ? `<p class="t4mfm-upd">Cập nhật gần nhất bởi ${esc(f.updatedBy)} · <span>${esc(f.updatedAt)}</span></p>` : ''}
  </div>`;
}

export function formPage(f, v, { toastHtml = '' } = {}) { // eslint-disable-line no-unused-vars
  const edit = f.mode === 'edit';
  return `<div class="t4-page t4mfm">
    <header class="t4mfm-bar"><button type="button" class="t4mfm-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>${edit ? 'Sửa giá riêng' : 'Tạo giá riêng'}</h1></header>
    ${formBody(f)}
    <footer class="t4mfm-foot">${button('Hủy', { variant: 'secondary', disabled: f.submitting })}${button(f.submitting ? 'Đang lưu...' : 'Lưu', { disabled: !canSave(f) })}</footer>
    ${toastHtml}
  </div>`;
}

/** F-08: PriceRuleFormNoPermissionState (VEmptyState tone primary, khoá) — nút ‹ mặc định của VAppBar. */
export function formNoPermission(v, edit) {
  return scaffold({
    appbar: appBar(edit ? 'Sửa giá riêng' : 'Tạo giá riêng', { back: true }),
    body: legacyEmpty({ ic: 'lock', tone: 'primary', title: edit ? 'Bạn không có quyền sửa giá riêng' : 'Bạn không có quyền tạo giá riêng', desc: edit ? 'Liên hệ quản trị viên nếu bạn cần quyền chỉnh sửa giá riêng.' : 'Liên hệ quản trị viên nếu bạn cần quyền tạo giá riêng.', action: 'Đóng' }),
    placeWidth: v.width, windowWidth: v.width,
  });
}
```

Sheet iPhone (`form.js:211-261`: "Đến ngày", ghi đè, rời, "Lưu thay đổi?") **là Flutter hiện tại** — không chép lại, giữ nguyên widget (Q23).

### Web — `app/form-web.js` (toàn bộ phần vẽ, dòng 12-139)

```js
const sec = (t) => `<p class="t4fd-sec">${esc(t)}</p>`;

function body(f) {
  const edit = f.mode === 'edit';
  const unitEnabled = !!f.product && !edit;
  const kh = pickerField({ label: 'Khách hàng', required: true, value: f.customer, hint: 'Tìm và chọn khách hàng...' });
  const sp = pickerField({ label: 'Sản phẩm', required: true, value: f.product, hint: 'Tìm và chọn sản phẩm...' });
  const dv = pickerField({ label: 'Đơn vị bán', required: true, value: f.unit, hint: f.product ? 'Chọn đơn vị bán...' : 'Chọn sản phẩm trước', disabled: !unitEnabled });
  const priceText = f.price != null ? String(f.price).replace(/\B(?=(\d{3})+(?!\d))/g, '.') : ''; // dấu chấm như mọi chỗ khác (rà luồng 2026-12-06)
  return `${warnings(f)}
    ${sec('Thông tin áp dụng')}${edit ? identityCard(f) : `${kh}<div class="t4fd-g2">${sp}${dv}</div>`}
    ${sec('Mức giá áp dụng')}<div class="t4fd-g2">${moneyField({ label: 'Giá riêng cho khách', required: true, value: priceText })}<span></span></div>
    ${showSummary(f) ? summaryCard(f) : ''}
    ${sec('Thời gian hiệu lực')}<div class="t4fd-g2">${datePicker({ label: 'Từ ngày', required: true, value: f.from, hint: 'Chọn ngày' })}${datePicker({ label: 'Đến ngày', value: f.to, hint: 'Không giới hạn' })}</div>
    ${field({ label: 'Ghi chú', control: textAreaCounter({ value: f.note, lines: 2, max: 500 }) })}
    ${edit ? lastUpdatedCard(f) : ''}`;
}

function dialog({ title, sub = '', inner, foot = '', cls = '' }) {
  return `<div class="sh-scrim sh-scrim--dialog t4fd-scrim"><section class="t4fd ${cls}" role="dialog" aria-modal="true" aria-label="${esc(title)}">
    <header class="t4fd-head"><div><h2>${esc(title)}</h2>${sub ? `<p>${esc(sub)}</p>` : ''}</div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4fd-body">${inner}</div>
    ${foot ? `<footer class="t4fd-foot">${foot}</footer>` : ''}
  </section></div>`;
}

const backdrop = () => webListPage(listState('loaded'));

export function webFormPage(f, { toastHtml = '' } = {}) {
  const edit = f.mode === 'edit';
  const foot = `${button('Hủy', { variant: 'secondary', disabled: f.submitting })}${button(f.submitting ? 'Đang lưu...' : 'Lưu', { disabled: !canSave(f) })}`;
  return `${backdrop()}${dialog({ title: edit ? 'Sửa giá riêng' : 'Tạo giá riêng', sub: edit ? f.customer : '', inner: body(f), foot })}${toastHtml}`;
}

/** Toast lỗi lưu trên web: rộng 480 giữa cửa sổ, nổi ngay trên chân "Hủy | Lưu" của hộp (không đè nút). */
export const webSaveErrorToast = () => toast('danger', 'Lỗi', 'Không thể lưu giá riêng. Vui lòng thử lại.', { bottom: 124, left: 369, width: 542 });

const blocked = ({ ic, tone, title, desc, action }) => {
  const h = [emptyMedia(ic), emptyTitle(title), emptyDesc(desc)];
  return emptyState({ header: h, tone, fill: false, content: `${gap(24)}${button(action)}` });
};

export function webFormNoPermission(edit) {
  return `${backdrop()}${dialog({ title: edit ? 'Sửa giá riêng' : 'Tạo giá riêng', cls: 't4fd--blocked', inner: blocked({ ic: 'lock', tone: 'primary', title: edit ? 'Bạn không có quyền sửa giá riêng' : 'Bạn không có quyền tạo giá riêng', desc: edit ? 'Liên hệ quản trị viên nếu bạn cần quyền chỉnh sửa giá riêng.' : 'Liên hệ quản trị viên nếu bạn cần quyền tạo giá riêng.', action: 'Đóng' }) })}`;
}

/** F-07 (rà luồng 2026-12-06): giữ hộp sửa, thông báo "Dữ liệu đã thay đổi" + "Tải lại" ở đầu thân; Lưu mờ tới khi tải lại. */
export function webFormStateChanged() {
  return webFormPage(formState('state-changed'));
}

function monthGrid({ year, month, minDay = 1, sel = null }) {
  const first = new Date(Date.UTC(year, month - 1, 1)).getUTCDay(); // 0 = CN
  const offset = (first + 6) % 7;
  const days = new Date(Date.UTC(year, month, 0)).getUTCDate();
  let cells = '<span></span>'.repeat(offset);
  for (let d = 1; d <= days; d++) {
    const dis = d < minDay;
    cells += `<button type="button" class="t4ed-day${dis ? ' is-dis' : ''}${d === sel ? ' is-on' : ''}"${dis ? ' disabled' : ''}>${d}</button>`;
  }
  return `<div class="t4ed-cal"><div class="t4ed-calhead"><button type="button" class="t4ed-nav" aria-label="Tháng trước">${icon('chevronLeft')}</button><b>Tháng ${month}, ${year}</b><button type="button" class="t4ed-nav" aria-label="Tháng sau">${icon('chevronRight')}</button></div>
    <div class="t4ed-grid">${['T2', 'T3', 'T4', 'T5', 'T6', 'T7', 'CN'].map((w) => `<i>${w}</i>`).join('')}${cells}</div></div>`;
}

export function webEffectiveToDialog() {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4ed" role="dialog" aria-modal="true" aria-label="Đến ngày">
    <header class="t4fd-head"><div><h2>Đến ngày</h2></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4ed-body">
      <button type="button" class="t4ed-unl is-on" aria-pressed="true">${icon('check')}<span>Không giới hạn</span></button>
      <p class="t4ed-or">hoặc chọn ngày cụ thể</p>
      ${monthGrid({ year: 2026, month: 11, minDay: 22 })}
    </div>
    <footer class="t4fd-foot">${button('Hủy', { variant: 'secondary' })}${button('Xong')}</footer>
  </section></div>`;
}

const ruleRow = (tag, tone, price, eff, old) => `<div class="t4ow-rule${old ? ' is-old' : ''}"><span class="t4ow-rule__tag">${badge(tag, { tone, small: true })}</span><b>${esc(price)}</b><small>Hiệu lực: ${esc(eff)}</small></div>`;

export function webOverwriteDialog() {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4ow" role="dialog" aria-modal="true" aria-label="Tự động ghi đè giá trùng?">
    <header class="t4fd-head"><div><h2>Tự động ghi đè giá trùng?</h2></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4ow-body">
      <p class="t4ow-q">Bạn có chắc muốn tự động ghi đè giá riêng này?</p>
      <div class="t4ow-who"><b>Công ty TNHH Thú y An Phát</b><span>Amoxicillin 500mg · Hộp</span></div>
      <div class="t4ow-cmp">${ruleRow('Đang áp dụng', 'neutral', '105.000đ', '01/07/2026 – Không giới hạn', true)}<span class="t4ow-arrow" aria-hidden="true">${icon('arrowDown')}</span>${ruleRow('Giá mới', 'success', '105.000đ', '22/11/2026 – Không giới hạn', false)}</div>
      <p class="t4ow-note">Tạo giá riêng này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).</p>
    </div>
    <footer class="t4fd-foot">${button('Hủy', { variant: 'secondary' })}${button('Ghi đè & Lưu')}</footer>
  </section></div>`;
}

export function webLeaveDialog() {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4lvd" role="alertdialog" aria-modal="true" aria-label="Rời khỏi màn hình?">
    <h2>Rời khỏi màn hình?</h2><p>Những thay đổi chưa lưu sẽ bị mất.</p>
    <div class="t4lvd-stack">${button('Ở lại chỉnh sửa', { full: true })}${button('Rời khỏi', { variant: 'tertiary', tone: 'danger', full: true })}</div>
  </section></div>`;
}

export function webSaveConfirmDialog({ oldPrice, newPrice, oldTo, newTo, reason = '' }) {
  const dateChanged = oldTo !== newTo;
  const cardHtml = (label, price, to, isNew) => `<div class="t4sv2-card${isNew ? ' is-new' : ''}"><small>${label}</small><b>${esc(price)}</b><span>Đến ngày: ${esc(to)}</span></div>`;
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4sv2" role="dialog" aria-modal="true" aria-label="Xác nhận lưu thay đổi giá riêng">
    <header class="t4fd-head"><div><h2>Lưu thay đổi?</h2><p>Bạn có chắc muốn cập nhật giá riêng này?</p></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4sv2-body">
      <div class="t4sv2-pair">${cardHtml('Hiện tại', oldPrice, oldTo, false)}<span class="t4sv2-arr" aria-hidden="true">${icon('arrowRight')}</span>${cardHtml('Sau khi lưu', newPrice, newTo, true)}</div>
      ${dateChanged ? '<p class="t4ow-note"><b>Lưu ý tự động ghi đè.</b> Cập nhật thời gian hiệu lực này sẽ tự động ghi đè giá riêng đang áp dụng trùng khoảng thời gian (nếu có).</p>' : ''}
      <div>${field({ label: 'Lý do thay đổi (không bắt buộc)', control: textAreaPlain({ value: reason, hint: 'Nhập lý do thay đổi...', lines: 2 }) })}<p class="t4sv2-count">${reason.length}/200</p></div>
    </div>
    <footer class="t4fd-foot">${button('Hủy', { variant: 'secondary' })}${button('Lưu thay đổi')}</footer>
  </section></div>`;
}
```

### Ô nhập web — `app/ds.js:244-291`

```js
export function textAreaCounter({ value = '', hint = '', lines = 4, max = 500, invalid = false } = {}) {
  const h = lines * 22 + 24 + 16;
  return `<span class="t4-textarea t4-textarea--counter${invalid ? ' is-invalid' : ''}" style="min-height:${h}px"><textarea placeholder="${esc(hint)}" rows="${lines}">${esc(value)}</textarea><b class="t4-textarea__count">${value.length}/${max}</b></span>`;
}
export function datePicker({ label, value = '', hint = '', required = false }) {
  return `<div class="t4-field">${label ? fieldLabel(label, required) : ''}<button type="button" class="t4-date${value ? ' has-value' : ''}">${icon('calendar')}<span>${esc(value || hint)}</span></button></div>`;
}
export function moneyField({ label, value = '', required = false, hint = '' }) {
  return field({ label, required, control: `<span class="t4-input t4-input--mono"><input type="text" inputmode="numeric" value="${esc(value)}" placeholder="${esc(hint)}">${suffixText('đ')}</span>` });
}
export function pickerField({ label, value = '', hint = '', required = false, disabled = false }) {
  const c = ['t4-input', 't4-input--picker', disabled ? 'is-disabled' : ''].filter(Boolean).join(' ');
  return `<div class="t4-field${disabled ? ' is-disabled' : ''}">${fieldLabel(label, required)}<span class="${c}"><input type="text" readonly value="${esc(value)}" placeholder="${esc(hint)}"${disabled ? ' disabled' : ''}><i class="t4-input__chev">${icon('chevronRight')}</i></span></div>`;
}
export function textAreaPlain({ value = '', hint = '', lines = 3 } = {}) {
  const h = lines * 22 + 24;
  return `<span class="t4-textarea" style="min-height:${h}px"><textarea placeholder="${esc(hint)}" rows="${lines}">${esc(value)}</textarea></span>`;
}
```

### CSS dùng chung — `styles/t4.css:213`, `:224-226`, `:252`, `:316-348`

```css
.t4-count { margin: 0; text-align: right; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t4-input__suffix { flex: 0 0 auto; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-textarea--counter { position: relative; padding-bottom: 28px; }
.t4-textarea__count { position: absolute; right: 12px; bottom: 8px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-bannerlink { padding: 0; border: 0; background: transparent; font: inherit; font-size: 11px; line-height: 16px; font-weight: 600; color: var(--c45-v2-action-primary-default); cursor: pointer; }
.t4-warnings { display: flex; flex-direction: column; gap: 16px; margin-bottom: 16px; }
.t4-input__chev { display: grid; place-items: center; font-size: 20px; color: var(--c45-v2-text-muted); }
.t4-input--mono input { font-family: var(--c45-v2-font-mono); font-size: 14px; line-height: 20px; font-weight: 600; }
.t4-date { display: flex; align-items: center; gap: 8px; width: 100%; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); text-align: left; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-muted); cursor: pointer; }
.t4-date .icon { flex: 0 0 auto; font-size: 20px; color: var(--c45-v2-text-muted); }
.t4-date.has-value { color: var(--c45-v2-text-primary); }
.t4-summary { padding: 16px; border: 1px solid var(--c45-v2-action-primary-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-success); }
.t4-cmp { display: flex; align-items: center; justify-content: space-between; gap: 8px; padding-bottom: 8px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t4-cmp b { min-width: 0; text-align: right; font-family: var(--c45-v2-font-mono); font-size: 14px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-cmp b.is-danger { color: var(--c45-v2-text-danger); }
.t4-cmp b.is-success { color: var(--c45-v2-action-primary-default); }
.t4-cmp.is-long { flex-direction: column; align-items: stretch; gap: 2px; }
.t4-idcard-wrap, .t4-lastupd-wrap { padding: 12px; }
.t4-idcard__head { display: flex; align-items: flex-start; gap: 16px; }
.t4-idcard__head > div { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; }
.t4-idcard__head b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-kv { display: flex; align-items: flex-start; margin-top: 8px; }
.t4-idcard__head + .t4-kv { margin-top: 16px; padding-bottom: 4px; }
.t4-kv span { flex: 1 1 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-kv b { flex: 1 1 0; min-width: 0; text-align: right; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-lastupd-wrap { background: var(--c45-v2-surface-canvas); }
.t4-lastupd { display: flex; align-items: flex-start; gap: 16px; }
.t4-lastupd > div { display: flex; flex-direction: column; gap: 4px; }
.t4-lastupd b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-lastupd span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
```

### CSS web — `styles/t4.css:542-634`

```css
.t4fd { width: 640px; max-height: 92%; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); font-family: var(--c45-v2-font-sans); }
.t4fd :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t4fd-head { flex: 0 0 auto; display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 14px 12px 14px 24px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4fd-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4fd-head p { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4fd-x { display: grid; place-items: center; width: 40px; height: 40px; padding: 0; border: 0; border-radius: 999px; background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
.t4fd-x:hover { background: var(--c45-v2-neutral-50); color: var(--c45-v2-text-primary); }
.t4fd-body { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 14px; padding: 8px 24px 20px; }
.t4fd-body .t4-warnings { margin: 8px 0 0; }
.t4fd-body .t4-input, .t4fd-body .t4-date { height: 40px; }
.t4fd-sec { margin: 10px 0 -4px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; letter-spacing: .02em; color: var(--c45-v2-text-secondary); }
.t4fd-g2 { display: grid; grid-template-columns: 1fr 1fr; gap: 16px; }
.t4fd-foot { flex: 0 0 auto; display: flex; justify-content: flex-end; gap: 8px; padding: 12px 24px; border-top: 1px solid var(--c45-v2-border-default); }
.t4fd-foot .t4-btn { height: 40px; }
.t4fd--blocked .t4fd-body { padding: 32px 24px 36px; align-items: center; }
.t4ed { width: 360px; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); }
.t4ed-body { padding: 12px 16px; }
.t4ed-unl { display: flex; align-items: center; gap: 8px; width: 100%; height: 40px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; }
.t4ed-unl svg { width: 18px; height: 18px; color: transparent; }
.t4ed-unl.is-on { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t4ed-unl.is-on svg { color: var(--c45-v2-action-primary-default); }
.t4ed-or { margin: 12px 0 4px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4ed-calhead { display: flex; align-items: center; justify-content: space-between; padding: 4px 0 8px; }
.t4ed-calhead b { font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); }
.t4ed-nav { display: grid; place-items: center; width: 32px; height: 32px; padding: 0; border: 0; border-radius: 999px; background: transparent; color: var(--c45-v2-text-secondary); font-size: 18px; cursor: pointer; }
.t4ed-nav:hover { background: var(--c45-v2-neutral-50); }
.t4ed-grid { display: grid; grid-template-columns: repeat(7, 1fr); gap: 2px; text-align: center; }
.t4ed-grid i { font-style: normal; font-size: var(--sh-fs-xs); line-height: 28px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4ed-day { height: 36px; border: 0; border-radius: 999px; background: transparent; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; cursor: pointer; }
.t4ed-day:hover:not(:disabled) { background: var(--c45-v2-neutral-50); }
.t4ed-day.is-dis { color: var(--c45-v2-text-muted); opacity: .45; cursor: default; }
.t4ed-day.is-on { background: var(--c45-v2-action-primary-default); color: var(--c45-v2-text-inverse); }
.t4ow { width: 480px; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); }
.t4ow-body { display: flex; flex-direction: column; gap: 12px; padding: 16px 24px; }
.t4ow-q { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t4ow-who { display: flex; flex-direction: column; }
.t4ow-who b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4ow-who span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4ow-cmp { display: flex; flex-direction: column; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); overflow: hidden; }
.t4ow-rule { display: grid; grid-template-columns: 120px 1fr; grid-template-rows: auto auto; column-gap: 12px; padding: 12px 16px; }
.t4ow-rule__tag { grid-row: 1 / span 2; align-self: center; }
.t4ow-rule b { font-family: var(--c45-v2-font-mono); font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4ow-rule small { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4ow-rule.is-old { background: var(--c45-v2-neutral-50); }
.t4ow-rule.is-old b, .t4ow-rule.is-old small { color: var(--c45-v2-text-muted); text-decoration: line-through; }
.t4ow-arrow { position: relative; z-index: 1; display: grid; place-items: center; height: 0; color: var(--c45-v2-text-secondary); }
.t4ow-arrow svg { box-sizing: border-box; font-size: 24px; width: 24px; height: 24px; padding: 4px; border: 1px solid var(--c45-v2-border-default); border-radius: 999px; background: var(--c45-v2-surface-default); }
.t4ow-note { margin: 0; padding: 10px 12px; border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4lvd { width: 340px; display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 28px 24px 16px; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); text-align: center; box-shadow: 0 16px 32px rgba(14,17,22,.16); }
.t4lvd h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4lvd p { margin: 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4lvd-stack { align-self: stretch; display: flex; flex-direction: column; gap: 4px; margin-top: 20px; }
.t4lvd-stack .t4-btn { height: 40px; }
.t4lvd .t4-btn--tertiary.t4-btn--danger { color: var(--c45-v2-text-danger); }
.t4lvd .t4-btn--tertiary.t4-btn--danger:hover:not(:disabled) { background: var(--c45-v2-surface-danger); }
.t4sv2 { width: 520px; max-height: 92%; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); }
.t4sv2 .t4fd-head { align-items: flex-start; }
.t4sv2 .t4fd-head p { margin: 2px 0 0; }
.t4sv2-body { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 16px; padding: 16px 24px 20px; }
.t4sv2-pair { display: grid; grid-template-columns: 1fr 28px 1fr; align-items: stretch; gap: 8px; }
.t4sv2-card { display: flex; flex-direction: column; gap: 2px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-neutral-50); }
.t4sv2-card small { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4sv2-card b { font-family: var(--c45-v2-font-mono); font-size: 20px; line-height: 30px; font-weight: 700; color: var(--c45-v2-text-secondary); }
.t4sv2-card span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4sv2-card.is-new { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); }
.t4sv2-card.is-new b { color: var(--c45-v2-text-brand); }
.t4sv2-card.is-new span { color: var(--c45-v2-text-primary); }
.t4sv2-arr { display: grid; place-items: center; color: var(--c45-v2-text-muted); font-size: 20px; }
.t4sv2-count { margin: 4px 0 0; text-align: right; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t4ow-note b { font-weight: 600; color: var(--c45-v2-text-primary); }
```

(Bỏ các dòng `button { font-family: inherit; }`, `-scrim { z-index }`, `.t4ed .t4fd-head h2` lặp lại `.t4fd-head h2`.)

### CSS iPhone — `styles/t4.css:888-944`

```css
.t4mfm { position: relative; display: flex; flex-direction: column; height: 100%; background: var(--c45-v2-surface-canvas); }
.t4mfm .t4mfm-bar { flex: 0 0 auto; display: flex; align-items: center; gap: 4px; height: 52px; padding: 0 4px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t4mfm .t4mfm-bar h1 { margin: 0; font-size: 17px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-back { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; background: none; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
.t4mfm .t4mfm-scroll { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding: 0 16px 24px; }
.t4mfm small { display: block; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4mfm .t4mfm-box { margin-top: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); overflow: hidden; }
.t4mfm .t4mfm-line { display: grid; grid-template-columns: 1fr auto; grid-template-rows: auto auto; column-gap: 8px; align-items: center; width: 100%; min-height: 56px; padding: 8px 12px 8px 16px; border: 0; background: none; font: inherit; text-align: left; cursor: pointer; }
.t4mfm .t4mfm-line + .t4mfm-line { border-top: 1px solid var(--c45-v2-border-default); }
.t4mfm .t4mfm-line:disabled { opacity: 0.4; cursor: default; }
.t4mfm .t4mfm-line.is-readonly { cursor: default; }
.t4mfm .t4mfm-line span { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 15px; line-height: 20px; color: var(--c45-v2-text-muted); }
.t4mfm .t4mfm-line span.has-value { font-weight: 600; color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-line > svg { grid-column: 2; grid-row: 1 / 3; font-size: 16px; color: var(--c45-v2-neutral-400); }
.t4mfm .t4mfm-price { margin-top: 12px; padding: 12px 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t4mfm .t4mfm-price.is-below { border-color: var(--c45-v2-border-danger); }
.t4mfm .t4mfm-price label { display: flex; align-items: baseline; gap: 6px; margin-top: 2px; }
.t4mfm .t4mfm-price input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font-family: var(--c45-v2-font-mono); font-size: 28px; line-height: 40px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-price.is-below input { color: var(--c45-v2-text-danger); }
.t4mfm .t4mfm-price input::placeholder { color: var(--c45-v2-neutral-300); }
.t4mfm .t4mfm-price label span { font-size: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4mfm .t4mfm-cmp { display: flex; gap: 16px; margin-top: 8px; padding-top: 8px; border-top: 1px solid var(--c45-v2-border-default); }
.t4mfm .t4mfm-cmp span { flex: 1; display: flex; justify-content: space-between; gap: 8px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t4mfm .t4mfm-cmp b { font-family: var(--c45-v2-font-mono); font-weight: 600; color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-diff { display: flex; justify-content: space-between; gap: 8px; margin-top: 6px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t4mfm .t4mfm-diff b { font-family: var(--c45-v2-font-mono); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t4mfm .t4mfm-diff.is-ok b { color: var(--c45-v2-text-brand); }
.t4mfm .t4mfm-diff.is-danger b { color: var(--c45-v2-text-danger); }
.t4mfm .t4mfm-warn { display: flex; gap: 8px; margin: 10px -16px -12px; padding: 8px 16px; border-radius: 0 0 11px 11px; background: var(--c45-v2-danger-50); font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-danger); }
.t4mfm .t4mfm-warn svg { flex: 0 0 auto; margin-top: 1px; font-size: 14px; }
.t4mfm .t4mfm-note-info { display: flex; gap: 10px; margin-top: 12px; padding: 10px 12px; border: 1px solid var(--c45-v2-border-info); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-info-50); color: var(--c45-v2-info-500); }
.t4mfm .t4mfm-note-info > svg { flex: 0 0 auto; margin-top: 2px; font-size: 18px; }
.t4mfm .t4mfm-note-info div { display: flex; flex-direction: column; gap: 2px; align-items: flex-start; }
.t4mfm .t4mfm-note-info b { font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-note-info span { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t4mfm .t4mfm-link { min-height: 36px; margin: 0 -4px -8px; padding: 0 4px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-info-500); cursor: pointer; }
.t4mfm .t4mfm-note-info.is-warn { margin: 0 0 12px; border-color: var(--c45-v2-border-warning, #f5c26b); background: var(--c45-v2-warning-50, #fff8eb); color: var(--c45-v2-warning-500, #b45309); }
.t4mfm .t4mfm-note-info.is-warn .t4mfm-link { color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-dates { display: flex; gap: 8px; margin-top: 12px; }
.t4mfm .t4mfm-date { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 4px; min-height: 60px; padding: 8px 12px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); font: inherit; text-align: left; cursor: pointer; }
.t4mfm .t4mfm-date span { display: inline-flex; align-items: center; gap: 6px; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; white-space: nowrap; }
.t4mfm .t4mfm-date span.has-value { color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-date svg { font-size: 15px; color: var(--c45-v2-text-secondary); }
.t4mfm .t4mfm-notefield { position: relative; display: block; margin-top: 12px; padding: 8px 16px 20px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t4mfm .t4mfm-notefield textarea { display: block; width: 100%; margin-top: 2px; padding: 0; border: 0; outline: 0; resize: none; background: transparent; font: inherit; font-size: 15px; line-height: 20px; color: var(--c45-v2-text-primary); }
.t4mfm .t4mfm-notefield textarea::placeholder { color: var(--c45-v2-text-muted); }
.t4mfm .t4mfm-notefield > span { position: absolute; right: 12px; bottom: 6px; font-size: 11px; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; }
.t4mfm .t4mfm-upd { margin: 16px 4px 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t4mfm .t4mfm-foot { flex: 0 0 auto; display: flex; gap: 12px; padding: 10px 16px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.sh-app[data-device="iphone"] .t4mfm .t4mfm-foot { padding-bottom: 34px; }
.t4mfm .t4mfm-foot .t4-btn { flex: 1; height: 48px; }
.t4mfm .t4mfm-foot .t4-btn--secondary { flex: 0 0 112px; }
```

### Token CSS → Flutter (thêm vào bảng T4-F1 / T4-F2)

| CSS | Flutter |
|---|---|
| `surface-canvas` #F6F8F9 | `colors.background` (kiểm = `VColors.neutral100` ở golden) |
| `surface-success` #EBF4EE | `colors.successBg` |
| `border-brand` / `surface-brand` / `text-brand` | `colors.borderBrand` / `colors.surfaceBrand` / `colors.textBrand` |
| `text-danger`, `border-danger` #B53232 | `colors.danger` |
| `danger-50` #FBE8E8 (dải dưới sàn) | `const Color(0xFFFBE8E8) // tokens.css:6` (DS không có; `dangerBg` = #F8ECEC) |
| `info-500`, `border-info` #2559C4 | `colors.info` |
| `info-50` #E8F0FC | `const Color(0xFFE8F0FC) // tokens.css:9` |
| `border-warning`, `warning-500` #935A0A | `colors.warning` |
| `warning-50` #FDF3E0 | `const Color(0xFFFDF3E0) // tokens.css:38` |
| `neutral-300` (gợi ý "0"), `neutral-400` (›), `neutral-50` | `VColors.neutral300`, `VColors.neutral400`, `VColors.neutral50` |
| `text-inverse` | `colors.textInverse` |
| `radius-sheet` 16 / `radius-card` 12 / `radius-input` 8 | `VRadius.sheet` / `VRadius.card` / `VRadius.input` |
| bóng hộp `0 16 32 α.16` | `BoxShadow(offset: Offset(0, 16), blurRadius: 32, color: VColors.neutral900.withValues(alpha: .16)) // t4.css:544` |
| nền mờ hộp con | `VColors.neutral900.withValues(alpha: .48)` (như `PricingSubroutePage`) |
| `fs-xs` / `fs-sm` / `fs-md` / `fs-h3` | `VTypography.caption` / `bodySmall` / `bodyDefault` / `headingH3` (+ `copyWith`) |
| mono (giá) | `VTypography.monoNumeric` (+ `copyWith` cỡ / độ đậm) |
| 28 / 40 w700 (ô giá iPhone), 17 / 24 w700 (thanh), 15 / 20 (dòng chọn, ghi chú), 18 w600 ("đ"), 20 / 30 w700 (giá hộp lưu), 11 ("n/500", link banner) | số kèm `// t4.css:<dòng>` |

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t4mfm` | `PriceRuleFormNarrow`: `ColoredBox(colors.background)` → `Column`: thanh · `Expanded(SingleChildScrollView(padding 0/16/24))` · chân. `resizeToAvoidBottomInset` của `Scaffold` route: **tắt** ở `PricingSubroutePage` ⇒ thân tự đệm `MediaQuery.viewInsetsOf(context).bottom` để bàn phím không che ô giá / ghi chú |
| `.t4mfm-bar` | `Container(h 52, nền surface, gạch dưới)` + `Row`: `VIconBox`-kiểu nút 44 (`VIcon(arrowBack, 22, textPrimary)`, `Semantics(button, 'Quay lại')`, `Key('btn_price_rule_form_back')`) · khe 4 · tiêu đề 17/24 w700 `Semantics(header)`; đệm ngang 4; `SafeArea(bottom: false)` ở trên |
| `.t4mfm-box` / `.t4mfm-line` | `Container(lề trên 16, viền borderDefault, bo card, nền surface, clip)` → `Column` các `_PickLine`: `InkWell` min cao 56, đệm 8/12/8/16, `Row(Expanded(Column(nhãn caption w600 16 textSecondary + " *" khi chọn được; giá trị 15/20 1 dòng ellipsis: muted / w600 textPrimary)), VIcon(chevronRight, 16, neutral400))`; giữa hai dòng `Divider(1)`; chỉ đọc: không `InkWell`, không ›, không "*"; `Semantics(button, label: '<nhãn>, <giá trị>')` |
| `.t4mfm-price` | `Container(lề trên 12, đệm 12/16, viền borderDefault / danger khi dưới sàn, bo card, nền surface)`: nhãn "Giá riêng cho khách *" · `Row(crossAxis baseline)`: `Expanded(TextField(không viền, isDense, contentPadding 0, mono 28/40 w700 textPrimary / danger, hint "0" neutral300, keyboardType number, formatters Q9, Key input_price_rule_price))` · khe 6 · "đ" 18 w600 textSecondary · hàng so sánh (gạch trên, đệm trên 8, lề trên 8): hai `Expanded(Row(spaceBetween: nhãn caption textSecondary, giá mono w600 textPrimary hoặc "—"))` khe 16 · dòng chênh (lề trên 6): nhãn \| `signedDiff` mono w600 (hiện tại: textSecondary; sàn: textBrand / danger) · dải dưới sàn: `Container(lề 10/−16/−12 → dựng bằng Padding ngoài + bo 0 0 11 11, nền 0xFFFBE8E8, đệm 8/16)` `Row(VIcon(warning, 14, danger), khe 8, Expanded(Text.rich("Thấp hơn giá sàn." w600 + câu)))` caption danger |
| `.t4mfm-note-info` | `_InfoNote(tone: info \| warning)`: lề trên 12 (stale: lề dưới 12, trên 0), đệm 10/12, viền + nền theo tone, icon 18 (`info` / `warning`) lề trên 2, khe 10; tiêu đề bodySmall w600 18 textPrimary; câu caption textSecondary; link (`TextButton`-kiểu `InkWell` min cao 36, caption w600 info / textPrimary) |
| `.t4mfm-dates` / `.t4mfm-date` | `Row` khe 8: hai `Expanded(InkWell(Container(min cao 60, đệm 8/12, viền, bo card, nền surface): nhãn + Row(VIcon(calendar, 15, textSecondary), khe 6, chữ bodyDefault w500 20 tabular muted / textPrimary)))`; "Từ ngày *" → `showDatePicker` (Q27); "Đến ngày" → `pickPriceRuleEffectiveTo` (sheet cũ) |
| `.t4mfm-notefield` | `Container(lề trên 12, đệm 8/16/20, viền, bo card)` `Stack`: `Column(nhãn "Ghi chú", TextField(không viền, 15/20, minLines 2, maxLines 3, hint "Không bắt buộc", LengthLimitingTextInputFormatter(500), Key input_price_rule_note))` + `Positioned(right 12, bottom 6)` "n/500" 11 muted tabular (đếm `characters.length`) |
| `.t4mfm-upd` | `Padding(16/4/0)` caption textSecondary "Cập nhật gần nhất bởi `priceRuleLastUpdatedText`" (chỉ sửa, khi có tên) |
| `.t4mfm-foot` | `Container(nền surface, gạch trên, đệm 10/16 + SafeArea bottom)` `Row` khe 12: `SizedBox(112, VButton('Hủy', secondary, h48))` · `Expanded(VButton(Lưu / 'Đang lưu...', primary, h48, onPressed: canSave ? … : null))` |
| `.t4fd` (form web) | `PricingDialogFrame(title, subtitle (sửa: tên khách), onClose: _requestLeave, body, footer)` trong `PricingSubroutePage(640, .92)` |
| `.t4fd-head` | `Container(đệm 14/12/14/24, gạch dưới)` `Row`: `Expanded(Column(min: tiêu đề headingH3 w700 26 textPrimary; phụ đề bodySmall w500 textSecondary))` · khe 12 · nút × 40 tròn (`InkWell(customBorder: CircleBorder, hoverColor: neutral50)`, `VIcon(close, 20, textSecondary)`, `Semantics(button, 'Đóng')`) |
| `.t4fd-body` | `Flexible(SingleChildScrollView(padding 8/24/20))` → `Column` các khối cách 14 |
| `.t4fd-sec` | `Padding(top: 10 − 4 bù khe)` caption w600 18 `letterSpacing: 0.24` textSecondary (`t4.css:556`: lề dưới −4 ⇒ khoảng tới ô = 10) |
| `.t4fd-g2` | `Row(crossAxis start)` hai `Expanded` khe 16 (ô giá: ô trái + `Expanded(SizedBox())`) |
| pickerField | `VField(VFieldLabel(label, isRequired), _WebPicker)`: ô cao 40 viền `borderInput` bo input nền surface đệm ngang 12, chữ bodyDefault (muted khi trống), › 20 textMuted; mờ (`Opacity` theo `VOpacity.disabled`) + không bấm khi `enabled: false` — **kiểm** `VTextField` có cao 40 không; không thì tự dựng như trên |
| moneyField | `VField(VFieldLabel('Giá riêng cho khách', isRequired), VTextField(cao 40, mono 14/20 w600, suffix "đ" bodyDefault w500 textSecondary, formatters Q9, Key input_price_rule_price))` |
| `.t4-summary` / `.t4-cmp` | `_SummaryCard` (Q16) |
| datePicker | `VDatePicker` cao 40 ("Từ ngày" `onChanged`; "Đến ngày" `onTap` → hộp Q19), `Key` Q29 |
| textAreaCounter | `VField(VFieldLabel('Ghi chú'), VTextArea(minLines 2, maxLength 500, Key input_price_rule_note))` — **kiểm** bộ đếm của `VTextArea` nằm trong ô góc dưới phải; khác thì `Stack` + "n/500" bodySmall w500 textSecondary `Positioned(right 12, bottom 8)` |
| `identityCard` / `lastUpdatedCard` | `PriceRuleFormIdentityCard` (bỏ `customerId`), `PriceRuleFormLastUpdatedCard` (`price_rule_form_edit_header.dart`) |
| `.t4fd--blocked` | Q17 |
| `.t4ed` / `.t4ow` / `.t4lvd` / `.t4sv2` | Q19 / Q20 / Q21 / Q22 trong `Dialog(backgroundColor: transparent, insetPadding: 16, child: PricingDialogFrame(width: 360 \| 480 \| 520))`; rời: `Dialog` + `Container(340)` riêng |
| `.t4ow-rule` | `Container(đệm 12/16, nền neutral50 khi cũ)` `Row`: `SizedBox(120, Align(centerLeft, VBadge(small)))` · khe 12 · `Expanded(Column(giá mono bodyDefault 22 w700, "Hiệu lực: …" bodySmall w500))`; cũ: `TextDecoration.lineThrough`, màu textMuted |
| `.t4ow-arrow` | `Stack` hai hàng + `Positioned` giữa ranh giới: vòng 24 viền borderDefault nền surface `RotatedBox(quarterTurns: 1, child: VIcon(arrowRight, 16, textSecondary))` (DS không có `arrowDown` — grep `v_icons.dart` 2026-12-10) |
| `.t4sv2-pair` | `IntrinsicHeight(Row(Expanded(thẻ cũ), SizedBox(28, Center(VIcon(arrowRight, 20, textMuted))), Expanded(thẻ mới)))` khe 8 |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| Route `pricing.edit` thiếu `extra` → `go('/pricing')` | Đá về danh sách | Tải theo id + khung xương (Q1, Q8c) — **đổi có chủ đích** | `pricing_list_detail_choose_e2e_test.dart:155` viết lại: kỳ vọng form sửa hiện sau tải |
| `PricingFormPage(initialRule:)` | Chỉ nhận DTO | `PricingFormPage({String? ruleId, CustomerPriceRuleDetailDto? initialRule})` | `pricing_e2e_harness.dart:77-97` cập nhật route như Q1 |
| `PriceRuleFormBody` | Thân chung 2 khổ, 3 ô chọn, banner đầu form | `PriceRuleFormNarrow` / `PriceRuleFormWide` | `pricing_pages_test.dart:195-360` (tìm qua `PriceRuleFormBody` → đổi sang `Key('price_rule_form_narrow')`, giữ điều kiện kiểm) |
| `hasConflictingRule` khi đổi ngày | Banner ghi đè hiện dù không trùng | Bỏ (Q7, Q8g) — **đổi có chủ đích** | Task 2 `date change does not flag conflict` |
| `_handleBlocked(NO_PERMISSION)` | Phát `NoPermission` rồi `Editing` (chớp) | `NoPermission` cuối (Q8e) — **sửa lỗi** | Task 2 |
| `PriceRuleFormStateChangedState` | Thay cả form bằng hộp "Tải lại" | Giữ form + thông báo (Q8i) — **đổi có chủ đích** (F-07) | `pricing_form_e2e_test` `e2e_e02_u06_fr01_02` viết lại: form còn, "Dữ liệu đã thay đổi" + "Tải lại", Lưu mờ |
| `VMoneyField` dấu phẩy | "105,000" | Dấu chấm (Q9) — **đổi có chủ đích** | `presentation_module/price_rule_price_field_test.dart` viết lại |
| Banner dưới sàn đầu form (iPhone) | `PriceRuleBelowFloorBanner` | Dải trong khối giá (Q12); web giữ banner | `pricing_form_e2e_test` `t93_form_below_floor_banner`: iPhone tìm "Thấp hơn giá sàn." |
| `_onSuccess` toast rồi `pop` | Toast ở messenger của trang | Messenger gốc (Q25) | `e2e_e02_u04_fr01_01`, `e2e_e02_u06_fr01_01` giữ kiểm chữ toast |
| `showPriceRuleOverwriteConfirmDialog` / `…LeaveFormDialog` / `PriceRuleSaveConfirmSheet` / sheet "Đến ngày" | Sheet đáy cả hai khổ | iPhone giữ; web hộp (Q19–Q23) | `price_rule_leave_form_dialog_test`, `price_rule_save_confirm_sheet_test` giữ xanh (iPhone) |
| `_mapErrorToMessage` | Chữ lỗi | Giữ nguyên chữ | `e2e_e02_u04_fr01_02`, `…_04` |

## Review Focus

1. **Lưu mờ / dirty**: mở sửa, gõ giá khác rồi gõ lại giá cũ → "Lưu" mờ, ← rời không hỏi; tạo mới không đụng gì → ← rời không hỏi ("Từ ngày" hôm nay không tính). Test Task 2 `edit dirty compares baseline`, `create default from is not dirty`.
2. **Mở thẳng `/pricing/r1/edit`** (web 1280 + iPhone): khung xương → form đủ dữ liệu, ô giá "105.000", ghi chú đúng; `NOT_FOUND` → hộp "Không tìm thấy giá riêng"; thiếu `edit` → màn không quyền **giữ nguyên** (không chớp). Test Task 3.
3. **Ngăn xếp**: từ hộp web bấm ô "Khách hàng" → màn chọn nằm **trên** hộp; "Xem giá riêng hiện có" → chi tiết trên hộp; quay lại → hộp còn nguyên chữ. Test Task 3 `pick route shows above dialog`, `conflict link shows above dialog`.
4. **Back trình duyệt** khi form có thay đổi → hộp "Rời khỏi màn hình?"; "Ở lại chỉnh sửa" → URL vẫn `/pricing/new`, form còn chữ. Test Task 3 `browser back asks before leaving`.
5. **Ghi đè**: tạo trùng → hộp web có hàng cũ gạch ngang đúng giá / hiệu lực / nhãn trạng thái của giá trùng (fake backend trả `conflictingRule` đã tắt → nhãn "Đã tắt"); máy chủ cũ (không có `conflictingRule`) → hộp không có khối so sánh, không lỗi. Huỷ → lưu ý + "Xem giá riêng hiện có". Test Task 6.
6. **Chữ to / hẹp**: 320 × 2.0 iPhone không tràn (ô giá số dài 2.147.483.647, hai ô ngày); hộp web 840 × 1.3 không tràn; lịch 360 × 1.3 không tràn. Test Task 4 / 5 / 6.

---

### Task 0: Chuẩn bị + test giữ hành vi

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f3_behavior_preservation_test.dart`

**Interfaces:**
- Consumes: `pricing_e2e_harness.dart` (sau T4-F1), `support/fake_pricing_backend.dart` (`createCalls` / `updateCalls` hoặc tham số lần gọi cuối — kiểm tên khi làm). Chỉ tìm theo chữ / `Key` có sẵn.

- [ ] **Step 1: Kiểm phụ thuộc** — T4-F1 "Làm ✅"; tồn tại `PricingSubroutePage`, route lồng `/pricing`, `priceRuleStatusLook`, `effectiveText`. Chưa có → dừng, báo người dùng.
- [ ] **Step 2: Viết ca** ở 390 × 844 trên code cũ (mở form tạo bằng `push('/pricing/new')`, form sửa bằng `push('/pricing/r1/edit', extra: dto)`):

```dart
testWidgets('t0_create_sends_payload', …)        // chọn khách / SP / ĐV qua route pick (fake), nhập giá 105000, chọn 'Từ ngày' (code cũ để trống — bước này sau F3 thành thừa nhưng vẫn chạy được: chọn lại cùng ngày), Lưu → create với customerId, productId, productUnitId, rulePriceMinor 105000, acknowledgeOverwrite false; toast 'Đã tạo giá riêng thành công'
testWidgets('t0_duplicate_then_overwrite', …)     // create ném DUPLICATE → 'Tự động ghi đè giá trùng?' → 'Ghi đè & Lưu' → create lần 2 acknowledgeOverwrite true, cùng idempotencyKey
testWidgets('t0_edit_reason_goes_to_update', …)   // sửa giá → Lưu → 'Lưu thay đổi?' nhập lý do 'HĐ Q3' → 'Lưu thay đổi' → update changeReason 'HĐ Q3', expectedVersion của dto
testWidgets('t0_edit_date_change_acknowledges', …) // đổi 'Đến ngày' (sheet → Không giới hạn khi đang có ngày) → Lưu → 'Lưu thay đổi' → update acknowledgeOverwrite true
testWidgets('t0_dirty_back_asks', …)              // nhập giá → ← → 'Rời khỏi màn hình?' → 'Ở lại chỉnh sửa' → form còn
testWidgets('t0_below_floor_ack', …)              // giá < sàn → Lưu → create acknowledgeFloorWarning true
```

- [ ] **Step 3: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f3_behavior_preservation_test.dart`. Ghi số ca vào Kết quả. Sau Task 6 các ca này phải còn xanh; chỉ được đổi **cách tìm** (Key Q29) và cách chọn SP + ĐV ở iPhone (Q13 hai bước nối nhau), không đổi điều kiện kiểm tham số.

### Task 1: Máy chủ + dữ liệu giá trùng

**Files:**
- Modify: `supabase/migrations/20260810001_pricing_patch_overwrite_disabled_rules.sql` (`create_customer_price_rule` dòng ~290-316, `update_customer_price_rule` dòng ~587-615)
- Modify: `supabase/tests/pricing_th04.sql` (thêm "Ca 2b" sau Ca 2)
- Modify: `apps/erp/lib/features/pricing/data/models/customer_price_rule.dart` (`PriceRuleConflictDto`), `data/mappers/customer_price_rule_json.dart` (`priceRuleConflictFromDetails`)
- Modify: `test/features/pricing/support/fake_pricing_backend.dart` (lỗi trùng trả `conflictingRule`)
- Test: Modify `test/features/pricing/data/pricing_errors_test.dart`; Create `test/features/pricing/data/price_rule_conflict_json_test.dart`

**Interfaces:**
- Produces (SQL): `details.conflictingRule = {"id", "rulePriceMinor", "currencyCode", "effectiveFrom" (yyyy-MM-dd), "effectiveTo" (null được), "derivedStatus" ("applying" | "not_yet_effective" | "disabled" | "expired" | "needs_review")}`.
- Produces (Dart): `final class PriceRuleConflictDto extends Equatable {…}` (Q6); `PriceRuleConflictDto? priceRuleConflictFromDetails(Map<String, dynamic>? details)`.

- [ ] **Step 1: Viết ca SQL (đỏ)** — Ca 2b: tạo A (giá 100000, 01/01 → null) rồi tạo B trùng **không** `p_acknowledge_overwrite`; bắt lỗi `exception when others then v_err := sqlerrm::jsonb`; kỳ vọng `v_err->>'code' = 'DUPLICATE_ACTIVE_RULE'`, `v_err->'details'->>'conflictingRuleId' = A`, `->'conflictingRule'->>'rulePriceMinor' = '100000'`, `->>'derivedStatus' = 'applying'`, `->>'effectiveTo' is null`. Tắt A (`disable_customer_price_rule`) rồi gọi lại → `derivedStatus = 'disabled'`. Một ca `update` trùng (sửa C sang khoảng của A, không ack) → `conflictingRule.id = A`. Sai → `raise exception 'FAIL: Ca 2b …'`. (Đọc `_raise_pricing_error` trước: nếu `sqlerrm` không phải JSON thuần thì lấy bằng `get stacked diagnostics … = MESSAGE_TEXT` / `PG_EXCEPTION_DETAIL` cho đúng.)
- [ ] **Step 2: Sửa hai hàm** — sau `select r.id into v_conflicting_rule_id … for update`, trong nhánh `not p_acknowledge_overwrite`, thay `jsonb_build_object('conflictingRuleId', …, 'reason', …)` bằng bản có thêm `'conflictingRule', (select jsonb_build_object('id', c.id, 'rulePriceMinor', c.rule_price_minor, 'currencyCode', c.currency_code, 'effectiveFrom', c.effective_from, 'effectiveTo', c.effective_to, 'derivedStatus', case when c.status = 'disabled' then 'disabled' when c.status = 'needs_review' or c.review_status in ('blocked', 'needs_review') or jsonb_array_length(c.blocking_codes) > 0 then 'needs_review' when c.effective_to is not null and c.effective_to < current_date then 'expired' when c.effective_from > current_date then 'not_yet_effective' else 'applying' end) from pricing.customer_price_rules c where c.id = v_conflicting_rule_id)`. Không đổi gì khác.
- [ ] **Step 3: Viết test Dart (đỏ)**

```dart
// price_rule_conflict_json_test.dart
test('parses conflicting rule', …)            // details mẫu → id, priceMinor 100000, currencyCode 'VND', effectiveFrom 2026-07-01 UTC, effectiveTo null, derivedStatus applying
test('not_yet_effective and disabled', …)     // derivedStatus map đúng enum
test('missing or malformed returns null', …)  // null; {}; {'conflictingRule': 'x'}; thiếu rulePriceMinor → null (không ném)
// pricing_errors_test.dart — thêm: phong bì DUPLICATE có conflictingRule → ex.details['conflictingRule'] là Map (pricingException giữ nguyên details)
```

- [ ] **Step 4: Cài đặt** DTO + parser; fake backend: lỗi trùng trả `conflictingRule` của dòng trùng (dùng cùng công thức trạng thái của fake).
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/data/` (gồm `pricing_sql_contract_test`, `pricing_rpc_parity_test`: nếu ghim nội dung `details` thì sửa kỳ vọng, ghi "đổi có chủ đích — T4-F3 Q5") + `dart analyze lib/features/pricing test/features/pricing`
- [ ] **Step 6: Người dùng chạy** `tools/db_check.sh pricing` → `pricing_th04: OK`. Sửa migration đã áp ⇒ Dev cần `supabase db reset --linked` (hỏi người dùng, ghi ở Kiểm tay).

### Task 2: Logic form — trạng thái, cubit, hàm thuần

**Files:**
- Create: `apps/erp/lib/features/pricing/logic/price_rule_form_view.dart` (Q9 hàm định dạng, Q10)
- Modify: `logic/price_rule_form_state.dart` (Q7), `logic/price_rule_form_cubit.dart` (Q8)
- Test: Create `test/features/pricing/logic/price_rule_form_view_test.dart`; Modify `test/features/pricing/logic/price_rule_form_cubit_test.dart`; `support/fake_customer_price_rule_repository.dart` (`getDetail` theo id, ném `NOT_FOUND`, đếm lời gọi)

**Interfaces:**
- Produces (hàm thuần): `DateTime Function() priceRuleToday` (gán lại được trong test, Q8); `String signedDiff(int diffMinor, int? baseMinor)`; `bool isLongValue(String)`; `String dottedAmount(int)`; `int? parseDottedAmount(String)`; `List<int?> monthGridCells(int year, int month)`; `String priceRuleLastUpdatedText(String name, DateTime at)`; `bool priceRuleDatesChanged({required DateTime? fromA, required DateTime? toA, required DateTime? fromB, required DateTime? toB})` (so theo ngày lịch UTC).
- Produces (state): `PriceRuleFormLoading`, `PriceRuleFormLoadFailed(code)`; `PriceRuleFormEditing` thêm `mode`, `seed`, `conflict`, `updatedByName`, `updatedAt`, getter `canSave`; bỏ `hasConflictingRule`.
- Produces (cubit): constructor Q8; `retryLoad()`; giữ `selectCustomer`, `selectProduct`, `selectProductUnit`, `updatePrice`, `updateDates`, `clearEffectiveTo`, `updateNote`, `reloadExistingRule`, `submit`, `confirmOverwrite`; getter `CustomerPriceRuleDetailDto? get existingRule` (cho hộp "Lưu thay đổi?").

- [ ] **Step 1: Viết test (đỏ)**

```dart
// price_rule_form_view_test.dart
test('signedDiff', …)            // (-10741, 115741) == '−10.741đ (−9,3%)' (U+2212); (14259, 90741) == '+14.259đ (+15,7%)'; (0, 100) == '0đ (0,0%)'; (5000, 0) == '+5.000đ'; (5000, null) == '+5.000đ'
test('dotted amount', …)         // 105000 → '105.000'; 0 → '0'; 2147483647 → '2.147.483.647'; parse('105.000') == 105000; parse('') == null
test('month grid monday start', …) // (2026, 11): ô đầu null × 6 (01/11/2026 là Chủ nhật), rồi 1…30; (2026, 6): 0 ô trống (01/06/2026 Thứ Hai); tổng ô = offset + số ngày
test('isLongValue', …)           // 20 ký tự false, 21 true
test('last updated text', …)     // ('Nguyễn Thị Lan', DateTime(2026,10,5,10,21)) == 'Nguyễn Thị Lan · 05/10/2026 · 10:21'

// price_rule_form_cubit_test.dart (giữ 4 ca h5 / b4 cũ)
test('create defaults from to today, not dirty', …)  // today 2026-11-22 → effectiveFrom 2026-11-22 UTC; isDirty false; canSave false
test('create dirty after any input', …)              // updatePrice(1) → isDirty true
test('edit seeds from rule without reload', …)       // existingRule → Editing ngay, getDetailCalls 0, seed 1
test('edit by id loads', …)                          // ruleId 'r1' → Loading → Editing (giá, ghi chú, updatedByName), seed 1
test('edit by id not found', …)                      // getDetail ném NOT_FOUND → LoadFailed('NOT_FOUND'); retryLoad() → gọi lại
test('edit without edit action is no permission', …) // availableActions [] → NoPermission, không phát Editing sau đó
test('no permission on submit is terminal', …)       // submit ném NO_PERMISSION → state cuối NoPermission (emitsInOrder không có Editing sau)
test('edit dirty compares baseline', …)              // updatePrice(99000) → dirty; updatePrice(105000) → không dirty; updateNote('  ') với ghi chú gốc null → không dirty
test('date change does not flag conflict', …)        // updateDates(effectiveTo: x) → conflictingRuleId null, conflict null (không còn hasConflictingRule)
test('duplicate stores conflict', …)                 // create ném DUPLICATE kèm conflictingRule → conflictingRuleId 'rA', conflict.priceMinor 100000
test('state changed keeps form', …)                  // update ném STATE_CHANGED → Editing, giá đang sửa 99000 còn, hasStateChanged true, canSave false
test('reload reseeds and clears stale', …)           // reloadExistingRule() → giá theo máy chủ, seed +1, hasStateChanged false
test('reload failure keeps stale', …)                // getDetail ném → phát Error(SYSTEM_ERROR) rồi Editing hasStateChanged true, giá đang sửa còn
test('canSave rules', …)                             // thiếu đơn vị false; đang lưu false; sửa chưa dirty false; sửa dirty true
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/logic/price_rule_form_view_test.dart test/features/pricing/logic/price_rule_form_cubit_test.dart`
- [ ] **Step 3: Cài đặt** Q7, Q8, Q9 (hàm), Q10. Grep `hasConflictingRule` trong `lib` + `test` → sửa hết chỗ dùng.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 3: Route, rời form, trang form

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/routing/pricing_leave_guard.dart` (Q4)
- Modify: `presentation/routing/pricing_subroute_page.dart` (`maxHeightFactor`, Q3; `_CoverAware` theo `secondaryAnimation`, Q31)
- Modify: `apps/erp/lib/core/router/app_router.dart` (khối `/pricing`, Q1, Q2: `new`, `:ruleId/edit`, `:ruleId`, `:ruleId/history` dùng `PricingSubroutePage` ở root; `pick-*` root `builder`)
- Modify: `presentation/pages/pricing_form_page.dart` (Q11, Q17, Q18, Q24–Q28; bỏ `_BottomBar`)
- Modify: `test/features/pricing/pricing_e2e_harness.dart` (route như Q1 / Q2)
- Test: Create `test/features/pricing/presentation/pages/pricing_form_routes_test.dart`; Modify `test/features/pricing/presentation/pages/pricing_list_detail_choose_e2e_test.dart:150-160`, `pricing_form_e2e_test.dart` (ca đổi có chủ đích ở Bảng "Đang làm gì"), `routing/pricing_subroute_page_test.dart` (ca `maxHeightFactor`; ba ca Q31)

**Interfaces:**
- Produces: `PricingLeaveGuard.register / unregister / onExit`; `PricingSubroutePage({…, double maxHeightFactor = 0.85})`; `PricingFormPage({super.key, String? ruleId, CustomerPriceRuleDetailDto? initialRule})` (ngày hôm nay lấy `priceRuleToday`).
- Consumes: Task 2; tạm thời thân form vẫn là `PriceRuleFormBody` cũ cho tới Task 4 / 5 (hoặc làm Task 3 sau Task 4 / 5 nếu tiện — ghi ở Kết quả).

- [ ] **Step 1: Viết test (đỏ)** (router thật như `pricing_routes_test.dart` của F1, fake repository):

```dart
testWidgets('new opens as dialog over list on web', …)     // 1280: push('/pricing/new') → Key price_rule_form_wide trong hộp rộng 640; Key wgt_e02_u01_fr01_01 vẫn có (skipOffstage false); cao hộp ≤ 0.92 × 800
testWidgets('new is full page on iPhone', …)               // 390: Key price_rule_form_narrow chiếm hết
testWidgets('edit deep link loads by id', …)               // go('/pricing/r1/edit') không extra → khung xương (Key price_rule_form_skeleton) → form; getDetailCalls 1; ô giá '105.000'
testWidgets('edit with extra does not reload', …)          // push('/pricing/r1/edit', extra: dto) → getDetailCalls 0
testWidgets('edit not found shows blocked', …)             // r404 → 'Không tìm thấy giá riêng' + 'Đóng' → pop
testWidgets('edit no permission stays', …)                 // availableActions [] → 'Bạn không có quyền sửa giá riêng' sau pumpAndSettle (không chớp)
testWidgets('pick route shows above dialog', …)            // 1280: chạm Key btn_price_rule_pick_customer → PricingPickCustomerPage hittable (tester.hitTestOnBinding tại tâm không trúng hộp form)
// routing/pricing_subroute_page_test.dart (Q31), 1280, route A = PricingSubroutePage(hideWhenCovered: true, child: Text('A')):
testWidgets('dialog over subroute keeps it visible', …)   // showDialog(useRootNavigator) → 'A' vẫn hiện (Visibility visible true); đóng hộp → vẫn hiện
testWidgets('page over subroute hides it', …)            // push route B PricingSubroutePage → 'A' ẩn, State giữ (đếm initState = 1); pop B, pump 1 khung → 'A' đã hiện
testWidgets('narrow ignores hideWhenCovered', …)         // 390: push B → A không bọc Visibility
// pricing_form_routes_test.dart:
testWidgets('leave dialog keeps form behind', …)          // 1280: nhập giá → × → hộp rời; Key price_rule_form_wide vẫn hiện phía sau (Q31)
testWidgets('conflict link shows above dialog', …)         // form có conflictingRuleId 'rA' (sau DUPLICATE + Hủy) → Key btn_price_rule_view_conflict → hộp chi tiết rA ở trên, hộp form ẩn (hideWhenCovered), một nền mờ; pop → hộp form hiện lại, giá đã nhập còn
testWidgets('detail opens as dialog over list on web', …)  // 1280: chạm dòng → hộp rộng 760 chứa Key wgt_e02_u03_fr01_01; thanh bên + bảng vẫn dựng phía sau; 390: chi tiết toàn màn như cũ
testWidgets('edit from detail hides detail dialog', …)     // 1280: chi tiết → Sửa → chỉ còn hộp sửa trên bảng (hộp chi tiết Visibility false); lưu xong → hộp chi tiết hiện lại
testWidgets('history from detail stacks on root', …)       // 1280: chi tiết → lịch sử → trang lịch sử (cũ) trong hộp 1080 ở trên
testWidgets('browser back asks before leaving', …)         // nhập giá; router.go('/pricing') → hộp rời (web) → 'Ở lại chỉnh sửa' → uri vẫn '/pricing/new', giá còn; lần 2 'Rời khỏi' → về danh sách
testWidgets('esc and scrim ask when dirty', …)             // 1280: Esc khi đã nhập → hộp rời; chạm nền mờ khi chưa nhập → đóng ngay không hỏi
testWidgets('untouched new form leaves without asking', …)  // 390: mở rồi ← → về danh sách, không sheet rời
testWidgets('leave asks exactly once', …)                   // 390 + 1280: nhập giá → ← / × → 'Rời khỏi' → route đóng; find 'Rời khỏi màn hình?' không còn, không mở lần 2 (onExit không hỏi lại)
testWidgets('save success closes without asking', …)       // nhập đủ → Lưu → route đóng, không có hộp / sheet rời
testWidgets('blocked close does not ask', …)               // không quyền / không tìm thấy → 'Đóng' → route đóng, không hỏi
testWidgets('resize keeps form', …)                        // 1280 nhập giá 99.000 → 390 → Key price_rule_form_narrow, ô giá '99.000'
testWidgets('success toast survives pop', …)               // tạo xong → route đóng; 'Đã tạo giá riêng thành công' findsOneWidget trên trang dưới
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/pages/pricing_form_routes_test.dart`
- [ ] **Step 3: Cài đặt** Q1–Q4, Q31, trang form (Q11, Q17, Q18, Q24–Q28). Harness test như router thật.
- [ ] **Step 4: Sửa ca cũ đổi có chủ đích** (Bảng "Đang làm gì"), mỗi chỗ comment `// T4-F3 Q<n>`.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/ && dart analyze lib/features/pricing test/features/pricing`

### Task 4: iPhone — `PriceRuleFormNarrow`

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/widgets/form/price_rule_form_narrow.dart`
- Modify (viết lại): `presentation/widgets/price_rule_price_field.dart` → `PriceRuleDottedMoneyFormatter`, `PriceRuleMoneyMaxFormatter` (đọc dấu chấm), `PriceRuleHeroPriceField` (iPhone), `PriceRuleWebPriceField` (web, dùng ở Task 5)
- Test: Create `test/features/pricing/presentation/widgets/form/price_rule_form_narrow_test.dart`; Modify `test/features/pricing/presentation_module/price_rule_price_field_test.dart`

**Interfaces:**
- Produces: `PriceRuleFormNarrow({required PriceRuleFormEditing form, required TextEditingController priceController, required TextEditingController noteController, required VoidCallback onBack, required VoidCallback onCancel, required VoidCallback onSave, required VoidCallback onPickCustomer, required VoidCallback onPickProductUnit, required VoidCallback onPickFrom, required VoidCallback onPickTo, required VoidCallback onReload, required ValueChanged<String> onViewConflict, required ValueChanged<int?> onPriceChanged, required ValueChanged<String> onNoteChanged})` — widget không đọc cubit (trang nối).
- Consumes: Task 2 (`signedDiff`, `dottedAmount`, `priceRuleLastUpdatedText`, `canSave`).

- [ ] **Step 1: Viết test (đỏ)** ở 390 × 844 (dữ liệu `FILLED` / `EDIT` của `form.js:46-51` chép thành `PriceRuleFormEditing`):

```dart
testWidgets('new: hints, single product-unit line, default from', …) // 'Tạo giá riêng'; 'Chọn khách hàng'; 'Chọn sản phẩm và đơn vị bán'; 'Từ ngày *' '22/11/2026'; 'Đến ngày' 'Không giới hạn'; 'Lưu' onPressed null
testWidgets('product without unit text', …)          // productName có, unit null → 'Amoxicillin 500mg · chưa chọn đơn vị'
testWidgets('filled: comparisons signed', …)         // 'Giá hiện tại' '115.741đ'; 'Giá sàn' '90.741đ'; '−10.741đ (−9,3%)' màu textSecondary; '+14.259đ (+15,7%)' màu textBrand
testWidgets('missing floor shows dash', …)           // floorPriceHidden → hàng 'Giá sàn' '—'; không có dòng 'So với giá sàn'
testWidgets('below floor in block', …)               // giá 85000: viền khối = danger; text.rich chứa 'Thấp hơn giá sàn.'; không có 'Giá riêng thấp hơn giá sàn' (banner cũ)
testWidgets('conflict note above dates', …)          // conflictingRuleId 'rA' → 'Lưu ý tự động ghi đè giá trùng' nằm trên Key btn_price_rule_effective_from (dy nhỏ hơn); chạm 'Xem giá riêng hiện có' → onViewConflict('rA')
testWidgets('stale note with reload', …)             // hasStateChanged → 'Dữ liệu đã thay đổi' ở đầu thân; chạm 'Tải lại' → onReload; 'Lưu' mờ
testWidgets('edit: read only lines, no uuid, updated line', …) // không có '›' ở 2 dòng đầu, không có chuỗi customerId; 'Cập nhật gần nhất bởi Nguyễn Thị Lan · 05/10/2026 · 10:21'
testWidgets('note counter', …)                       // ghi chú 'Theo hợp đồng đại lý Q4' → '23/500'
testWidgets('submitting', …)                         // 'Đang lưu...'; 'Hủy' onPressed null
testWidgets('text scale 2.0 at 320 no overflow', …)  // giá 2.147.483.647, ghi chú dài, conflict + stale

// price_rule_price_field_test.dart (đổi có chủ đích T4-F3 Q9)
testWidgets('dotted grouping and caret', …)          // gõ '105000' → '105.000', con trỏ cuối; chèn '9' giữa → nhóm lại, con trỏ đúng sau chữ số vừa gõ
testWidgets('max clamps', …)                         // gõ quá 2147483647 → giữ giá trị cũ
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/form/price_rule_form_narrow_test.dart test/features/pricing/presentation_module/price_rule_price_field_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → iPhone" + bảng ánh xạ; trang nối `PriceRuleFormNarrow` khi `!isDialog`; iPhone ô "Sản phẩm & đơn vị" theo Q13.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/pricing/presentation/`

### Task 5: Web — `PriceRuleFormWide` + khung hộp

**Files:**
- Create: `presentation/widgets/form/pricing_dialog_frame.dart` (Q15), `presentation/widgets/form/price_rule_form_wide.dart` (Q14, Q16, Q17, Q18 web)
- Modify: `presentation/widgets/price_rule_form_edit_header.dart` (`PriceRuleFormIdentityCard` bỏ `customerId`)
- Delete: `presentation/widgets/price_rule_form_body.dart`, `price_rule_form_readiness_summary.dart`, `price_rule_form_state_banner.dart`, `PriceRuleFormStateChangedState`; gỡ export (Q30)
- Test: Create `test/features/pricing/presentation/widgets/form/price_rule_form_wide_test.dart`, `pricing_dialog_frame_test.dart`

**Interfaces:**
- Produces: `PricingDialogFrame` (Q15); `PriceRuleFormWide` (cùng tham số `PriceRuleFormNarrow` trừ `onPickProductUnit`, thêm `onPickProduct`, `onPickUnit`, `onClose`); `PriceRuleFormBlockedWide({required String title, required IconData icon, required String heading, required String description, required List<Widget> actions})` dùng cho không quyền / không tìm thấy / lỗi tải.

- [ ] **Step 1: Viết test (đỏ)** ở 1280 × 800 trong `PricingSubroutePage` thật (hộp 640):

```dart
testWidgets('frame head, sections, two columns', …)   // 'Tạo giá riêng' + nút Đóng 40×40; 'Thông tin áp dụng','Mức giá áp dụng','Thời gian hiệu lực'; Sản phẩm và Đơn vị bán cùng dy, rộng bằng nhau ±1; Từ ngày | Đến ngày cùng dy; ô giá rộng ≈ (640 − 48 − 16) / 2
testWidgets('unit disabled until product', …)         // 'Chọn sản phẩm trước' và ô không bấm được; có SP → 'Chọn đơn vị bán...'
testWidgets('summary card tones', …)                  // 'So với giá hiện tại' giá trị màu textPrimary; 'So với giá sàn' primary; giá 85000 → danger + VBanner 'Giá riêng thấp hơn giá sàn'
testWidgets('long value stacks', …)                   // giá trị > 20 ký tự → nhãn và giá trị khác dy
testWidgets('edit: identity card without uuid, last updated card', …) // phụ đề tên khách; 'Sản phẩm' 'Amoxicillin 500mg'; không có customerId; 'Cập nhật gần nhất', 'Cập nhật bởi: Nguyễn Thị Lan'
testWidgets('stale banner with reload', …)            // 'Dữ liệu đã thay đổi' + 'Tải lại' → onReload; 'Lưu' mờ
testWidgets('conflict banner link', …)                // 'Xem giá riêng hiện có >' → onViewConflict
testWidgets('footer right aligned 40 high', …)        // 'Hủy' 'Lưu' cao 40, mép phải 'Lưu' == mép phải hộp − 24 ±1
testWidgets('no permission blocked in dialog', …)     // 'Bạn không có quyền tạo giá riêng' + 'Đóng'; không có chân 'Hủy | Lưu'
testWidgets('loading skeleton web', …)                // Key price_rule_form_skeleton; 'Lưu' mờ
testWidgets('body scrolls, frame fits 840 × 600', …)  // không exception tràn; chân luôn thấy
testWidgets('text scale 1.3 no overflow', …)
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/form/price_rule_form_wide_test.dart test/features/pricing/presentation/widgets/form/pricing_dialog_frame_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → Web" + bảng ánh xạ; trang nối `PriceRuleFormWide` khi `isDialog`. Xoá file cũ (Q30) sau khi grep sạch.
- [ ] **Step 4: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/ && dart analyze lib test` ; `grep -rn "PriceRuleFormBody\|PriceRuleFormReadinessSummary\|PriceRuleFormStateChangedState\|hasConflictingRule" apps/erp/lib apps/erp/test` → rỗng

### Task 6: Bốn hộp web + dispatcher

**Files:**
- Create: `presentation/widgets/form/price_rule_form_prompts.dart` (Q23), `price_rule_effective_to_dialog.dart` (Q19), `price_rule_overwrite_dialog.dart` (Q20, `PriceRuleOverwriteSummary`), `price_rule_leave_dialog.dart` (Q21), `price_rule_save_confirm_dialog.dart` (Q22), `price_rule_effective_to_sheet.dart` (sheet cũ chuyển từ `price_rule_form_body.dart`, không đổi hình)
- Modify: `presentation/pages/pricing_form_page.dart` (gọi dispatcher)
- Test: Create `test/features/pricing/presentation/widgets/form/price_rule_form_prompts_test.dart`, `price_rule_effective_to_dialog_test.dart`

**Interfaces:**
- Produces: như Q23. `final class PriceRuleOverwriteSummary { String customerName; String productName; String unitName; PriceRuleConflictDto? conflict; int newPriceMinor; String currencyCode; DateTime newFrom; DateTime? newTo; PriceRuleFormMode mode; }`.
- Consumes: Task 1 (`PriceRuleConflictDto`), Task 2 (`monthGridCells`, `priceRuleDatesChanged`), Task 5 (`PricingDialogFrame`), F1 (`priceRuleStatusLook`, `effectiveText`).

- [ ] **Step 1: Viết test (đỏ)** — mỗi hộp mở bằng dispatcher trong `PricingSubrouteScope(isDialog: true)` ở 1280; bản iPhone (`isDialog: false`) chỉ kiểm mở đúng sheet cũ:

```dart
// price_rule_effective_to_dialog_test.dart
testWidgets('opens unlimited on min month', …)      // current null, minDate 22/11/2026 → 'Không giới hạn' selected; 'Tháng 11, 2026'; hàng đầu 'T2'…'CN'; ngày 21 không bấm (opacity .45), 22 bấm được
testWidgets('pick day then done', …)                // chạm price_rule_cal_2026-11-30 → 'Không giới hạn' bỏ chọn; 'Xong' → (unlimited false, date 2026-11-30 UTC)
testWidgets('unlimited clears day', …)              // current 31/12/2026 → mở ở 'Tháng 12, 2026', 31 sáng; chạm 'Không giới hạn' → 'Xong' → (true, null)
testWidgets('prev month disabled before min', …)    // ở tháng của minDate: '‹' onPressed null; '›' sang 'Tháng 12, 2026'
testWidgets('cancel, close, esc return null', …)
testWidgets('text scale 1.3 no overflow', …)

// price_rule_form_prompts_test.dart
testWidgets('overwrite dialog compares rules', …)   // conflict (100000, 01/07/2026–null, disabled) → 'Đã tắt' badge; '100.000đ' có TextDecoration.lineThrough; 'Hiệu lực: 01/07/2026 – Không giới hạn'; 'Giá mới' '105.000đ'; 'Amoxicillin 500mg · Hộp'; 'Ghi đè & Lưu' → true
testWidgets('overwrite without conflict data', …)   // conflict null → không có 'Giá mới'; câu hỏi + ghi chú còn; 'Hủy' → false
testWidgets('overwrite edit note text', …)          // mode edit → 'Cập nhật thời gian hiệu lực này sẽ tự động ghi đè…'
testWidgets('leave dialog stack', …)                // rộng 340; 'Ở lại chỉnh sửa' trên 'Rời khỏi' (dy nhỏ hơn), có focus; 'Rời khỏi' màu danger → true; Esc → false
testWidgets('save confirm cards', …)                // 'Hiện tại' '105.000đ' 'Đến ngày: Không giới hạn' → 'Sau khi lưu' '99.000đ'; không có 'Lưu ý tự động ghi đè.'; lý do 'HĐ' → '2/200'; 'Lưu thay đổi' → (true, 'HĐ')
testWidgets('save confirm date note', …)            // newTo 31/12/2026 → ghi chú 'Lưu ý tự động ghi đè.' có
testWidgets('save confirm from changed', …)         // chỉ đổi Từ ngày → hai thẻ có 'Từ ngày: …' + ghi chú (Q22 mặc định Claude chọn)
testWidgets('save confirm reason limit', …)         // gõ 250 ký tự → giữ 200, '200/200'
testWidgets('narrow uses existing sheets', …)       // isDialog false: confirmPriceRuleLeave → sheet tiêu đề 'Rời khỏi màn hình?' (showVBottomSheet); confirmPriceRuleSave → PriceRuleSaveConfirmSheet; pickPriceRuleEffectiveTo → 'Chọn ngày cụ thể'
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/form/`
- [ ] **Step 3: Cài đặt** Q19–Q23; trang gọi dispatcher (Q24, Q26).
- [ ] **Step 4: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/ && dart analyze lib test` + `t4f3_behavior_preservation_test.dart` (Task 0) còn xanh.

### Task 7: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f3_form_golden_test.dart`
- Modify: `docs/requirements/TH-04-chinh-sach-gia.md` (US-02.2 FR-01…03: iPhone một ô "Sản phẩm & đơn vị" (F4 thay màn chọn); US-02.3 FR-02 / FR-03: chênh lệch có dấu đủ, "So với giá hiện tại" không tô màu, iPhone dưới sàn trong khối giá 🔧; US-02.4 FR-01 "mặc định hôm nay" bỏ 🔧 nếu có; FR-03 banner trùng **chỉ** khi máy chủ báo trùng 🔧; US-02.6 FR-01 web hộp có so sánh giá đang trùng (`details.conflictingRule`); US-02.8 FR-02 "Lưu" mờ khi chưa sửa, web hộp hai thẻ (có "Từ ngày" khi đổi); FR-04 giữ form; mục 5.3 F-01 mở thẳng URL; F-08 không chớp; mục RPC `create_*` / `update_*`: `details.conflictingRule`)
- Modify: `docs/refactor/PLAN.md` (dòng "Theme 4 (TH-04)" cột "Plan chuyển Flutter": T4-F3 `📝` → `✅` khi xong — chỉ dấu + link), `specs/themes/theme-04/03.design/prototype/html/README.md` (điểm 22–37 ghi "đã sửa T4-F3" cho điểm đã sửa; 25 "giá trước VAT" ghi "giữ — F4"), `docs/refactor/CHECKLIST.md` (PR-04 cột "Mới")

**Interfaces:**
- Consumes: khuôn golden `t4f1_list_golden_test.dart` (font, `RepaintBoundary`, ghi `${repoRoot()}/docs/refactor/plans/T4/img/T4-F3/flutter-<ca>-<rộng>.png`), dữ liệu `formState()` của `form.js:46-71` chép thành state / DTO; `setUp(() => priceRuleToday = () => DateTime.utc(2026, 11, 22))`, `tearDown` trả lại.

- [ ] **Step 1: Golden** 21 ca × 390 / 1280 ở mục Ảnh + 5 ảnh thêm. Ca 1280 qua router thật trong `StoreShell` (tạo: nền bảng F1; sửa: mở `/pricing/r1/edit`). Ca `form-sheet__*` mở hộp / sheet qua dispatcher trên form `FILLED` / `EDIT`.
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f3_form_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px (trừ lệch có chủ đích ở mục Ảnh); lệch chấp nhận ghi ở Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/pricing && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng: PASS (trừ lỗi có sẵn ở `TEST-BASELINE.md`); không info / warning mới ở `features/pricing`; không vi phạm import mới.
- [ ] **Step 5: Tài liệu** (Files ở trên) và liệt kê toàn bộ file đã tạo / sửa / xoá ở mục Kết quả.

## Kiểm tay (người dùng)

- [ ] DB: `tools/db_check.sh pricing` → OK; Dev `supabase db reset --linked` nếu cần (hỏi trước).
- [ ] iPhone: "+" → form; "Từ ngày" hôm nay; chọn khách → SP → ĐV (hai màn nối nhau); nhập giá thấp hơn sàn → khối viền đỏ; Lưu → về chi tiết + toast. Tạo trùng → sheet ghi đè cũ → Hủy → lưu ý xanh trên ô ngày + "Xem giá riêng hiện có".
- [ ] iPhone sửa: mở từ chi tiết; "Lưu" mờ tới khi đổi; đổi giá → sheet "Lưu thay đổi?" → lưu → toast "Đã cập nhật giá riêng".
- [ ] Web 1280: "Thêm giá riêng" → hộp 640 trên bảng; Tab qua các ô; "Đến ngày" → hộp lịch; tạo trùng → hộp so sánh; Esc / Back trình duyệt khi đã nhập → hộp rời.
- [ ] Web: dán `/pricing/<id>/edit` vào thanh địa chỉ → khung xương → hộp sửa; id sai → "Không tìm thấy giá riêng".
- [ ] Web: hai tab sửa cùng giá riêng, lưu tab 1 rồi tab 2 → "Dữ liệu đã thay đổi" + "Tải lại", phần đang sửa còn tới khi bấm "Tải lại".
- [ ] Web 840: hộp vừa cửa sổ; kéo cửa sổ 1280 ↔ 390 khi đang nhập → chữ còn.
- [ ] CHECKLIST PR-04 cột "Mới".

## Rủi ro / lưu ý

- Q31 (thêm 2026-12-10 khi viết T4-F5): nếu bỏ sót, golden 1280 các ca `form-sheet__*` sẽ thiếu form phía sau hộp con.

- Q2: từ F3 tới F5 / F6, web mở chi tiết / lịch sử là hộp chứa **trang cũ** (có app bar, ← riêng, cuộn trong hộp) — chấp nhận tạm (người dùng chốt 2026-12-10). Ca F1 `t0_tap_row_opens_detail_and_refreshes`, `pricing_routes_test` (`deep link detail builds list below`) phải còn xanh; nếu ca nào tìm theo "trang toàn màn" thì chỉ đổi cách tìm.
- `VTextField` / `VDatePicker` có thể không hạ được cao 40 → tự dựng ô (bảng ánh xạ ghi "kiểm").
- Icon (grep `v_icons.dart` 2026-12-10): có `arrowBack`, `arrowRight`, `calendar`, `info`, `warning`, `check`, `lock`, `chevronLeft/Right`, `close`; **không** có `arrowDown` (dùng `arrowRight` xoay). `VTypography.monoNumeric` có.
- Lỗi STATE_CHANGED khi **tạo** không xảy ra (RPC tạo không có version) — chỉ xử lý ở sửa.

## Kết quả

<!-- Phiên code ghi: số ca Task 0, file đã tạo / sửa / xoá, khác plan, lệch ảnh chấp nhận, lệnh kiểm + kết quả -->

## Review

<!-- Claude ghi sau khi người dùng code xong -->
