# T4-F5 Chi tiết giá riêng (PR-08) + tắt / bật lại — Implementation Plan

> Phase: 10-8 (Theme 4 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-10, kể cả các mục "mặc định Claude chọn") | Làm ⬜ | Review ⬜
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 4 (TH-04)" (kể cả "Rà luồng 2026-12-06"); TH-04 US-03.1…03.3, mục 2.2, 5.4, 6.4; README prototype điểm 46–64.
> **Phụ thuộc:** T4-F1 (`PricingSubroutePage` / `PricingSubrouteScope`, `priceRuleStatusLook` + `PriceRuleStatusTone` ở `logic/price_rule_list_view.dart`, `PriceRuleStatusBadge` bản nhỏ, golden `t4f1_list_golden_test.dart`), T4-F3 (route `:ruleId` ở root navigator trong `PricingSubroutePage(maxWidth: 760, maxHeightFactor: 0.92, hideWhenCovered: true)` — F3 Q2b; `PricingDialogFrame` — F3 Q15; `signedDiff` — F3 Q10; cách dispatcher `isDialog` — F3 Q23; form sửa nhận `extra` và `pop(rule)` — F3 Q1, Q25). T4-F4 không liên quan.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** PR-08 bỏ nút "Thao tác" + sheet "Thao tác". iPhone theo `detail.js` chốt 2026-12-04: thanh "← Giá riêng · Sửa", khối đầu ba ô giá, thanh hiệu lực có mốc "Hôm nay", lịch sử gần đây, "Tắt giá riêng" trong "Nâng cao" gập, đã tắt có chân "Bật lại giá riêng". Web theo `detail-web.js` chốt 2026-12-01: hộp 760 trên bảng, lưới 2 cột, thao tác hiện sẵn ở chân. Tắt / bật lại: iPhone giữ sheet cũ, web là hộp 480. Máy chủ trả "ngày hôm nay" để vẽ mốc.

**Architecture:** `PricingDetailPage` giữ `PriceRuleDetailCubit` và các lệnh điều hướng / thao tác. Trang chọn thân `PriceRuleDetailNarrow` (← `detail.js`) hoặc `PriceRuleDetailWide` (← `detail-web.js`) theo `PricingSubrouteScope.isDialog`. Tắt / bật lại đi qua dispatcher `price_rule_detail_prompts.dart`: sheet (iPhone) hoặc hộp (web). Mỗi lời nhắc là một `StatefulWidget` dùng chung trạng thái cho cả hai hình, gọi cubit như sheet cũ. Hàm thuần của màn nằm ở `logic/price_rule_detail_view.dart`. Máy chủ: `get_customer_price_rule_detail` trả thêm `server_today`, không đổi tham số.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0; Postgres (Supabase).

**Spec:** thiết kế "Theme 4 về Flutter" duyệt trong chat 2026-12-10 (chép ở T4-F1 mục "Thiết kế đã duyệt"): chi tiết web là hộp 760 giữ route `/pricing/:id`, dòng đang xem tô xanh; "F5 ngày máy chủ cho 'Hôm nay'"; F5 = PR-08 + tắt / bật lại. Nguồn hình:
- `specs/themes/theme-04/03.design/prototype/html/app/detail.js` (iPhone + sheet tắt / bật lại)
- `app/detail-web.js` (toàn bộ)
- `styles/t4.css:986-1075` (iPhone), `:667-749` (web), cùng các khối dùng chung ghi ở mục Code.

## Global Constraints

- Như T4-F1 Global Constraints:
  - chữ, câu lỗi, RPC (tên + tham số), `Key` đang có giữ nguyên, trừ điều ghi ở Quyết định;
  - màu `context.vColors` / `VColors.*`; số không có token ghi kèm `// t4.css:<dòng>`;
  - không sửa `c45_design_system`; không import `presentation/` / `logic/` của feature khác;
  - chỉ chạy test liệt kê ở từng task; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- **Migration: sửa thẳng** `supabase/migrations/20260725011_pricing_remembered_price_from_order_s9.sql`, nơi chứa định nghĩa mới nhất của `pricing.get_customer_price_rule_detail` (REGISTRY.yaml dòng 449, grep 2026-12-10). Theo quy tắc PLAN.md dòng 148 như T4-F1: đây là sửa hàm có sẵn, không thêm hàm mới, nên **không** tạo file migration mới (khác T4-F4). REGISTRY không đổi. Lệnh DB người dùng tự chạy.
- Tiền hiển thị bằng `MoneyFormatter.format(amountMinor:, currencyCode:)`; ngày bằng `VDateTime.date`; ngày giờ bằng `PriceRuleHistoryShared.formatDateTime` (`dd/MM/yyyy HH:mm` theo ICT, đã đọc `price_rule_history_shared.dart:83-90`).
- Trang và lời nhắc **đọc giá riêng từ `cubit.state` lúc bấm**, không lấy từ tham số widget. Nút giờ luôn hiện sẵn, nên dùng bản cũ sẽ gửi sai `expectedVersion`.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Máy chủ — ngày hôm nay:** trong `pricing.get_customer_price_rule_detail` (wrapper), khối `v_detail := v_detail \|\| jsonb_build_object(…)` thêm `'server_today', (now() at time zone 'Asia/Ho_Chi_Minh')::date`. Cách lấy ngày giống `20260830008_sales_checkout_rpcs.sql:38`. Không đổi tham số, không `drop` / `grant` lại. `_get_customer_price_rule_detail_s3` và `p_business_date` giữ nguyên | Thiết kế đã duyệt "F5 ngày máy chủ cho Hôm nay"; đồng hồ máy sai thì mốc vẫn đúng |
| Q2 | **DTO:** `CustomerPriceRuleDetailDto` thêm `final DateTime? serverToday` (`DateTime.utc(y, m, d)`). Parser `customer_price_rule_json.dart` đọc `json['server_today']`: chuỗi `yyyy-MM-dd` hợp lệ → ngày; thiếu hoặc sai → `null`, không ném (cùng kiểu chịu lỗi của F3 Q6). Cubit / view dùng `rule.serverToday ?? priceRuleToday()` (F3 Q8, `logic/price_rule_form_view.dart`) | Máy chủ chưa áp migration thì app vẫn chạy, mốc lấy theo máy |
| Q3 | **F3 Q5 để lại "`reenable` để F5" → không đổi máy chủ.** App luôn gửi `acknowledgeOverwrite: true` (`price_rule_detail_cubit.dart:178`). Precheck (`20260725009…sql:85-124`) chỉ chặn vì khách / sản phẩm không hợp lệ, tiền tệ, hết hiệu lực, thiếu quyền ghi đè sàn — **không** chặn vì trùng. ⇒ `DUPLICATE_ACTIVE_RULE` của `reenable` không tới được từ app; hộp bật lại không cần dữ liệu giá đang trùng. `messageForPrecheckBlocked` giữ nhánh `duplicate_active_rule` (vô hại) | Đóng mục để ngỏ của F3 |
| Q4 | **Trạng thái** (`logic/price_rule_detail_state.dart`): `PriceRuleDetailLoaded({required rule, List<CustomerPriceRuleActivityDto> recentActivities = const [], bool recentFailed = false})`, `props => [rule, recentActivities, recentFailed]`. Hai DTO không có `==`, nên mỗi lần tải là đối tượng mới và mỗi lần đều phát. **Xoá** `PriceRuleDetailActionSuccess` (grep 2026-12-10: không nơi nào phát). **Sửa kèm** 🔧: `props` cũ `[rule.id, rule.version, rule.persistedStatus, recentActivities.length]` làm bloc bỏ lần phát lịch sử mới (sau khi tắt: vẫn 3 mục, cùng version) ⇒ "Lịch sử gần đây" không hiện hoạt động "Tắt giá riêng" vừa làm | Thấy khi viết plan |
| Q5 | **Cubit** (`logic/price_rule_detail_cubit.dart`), chữ ký `disableRule` / `precheckReenable` / `reenableRule` / `messageForPrecheckBlocked` / `actionErrorMessage` giữ, câu lỗi giữ: (a) `loadDetail(ruleId:)` như cũ (Loading → khung xương). (b) **Mới** `Future<void> refresh()`: không phát Loading. `getDetail` lỗi `NOT_FOUND` → `NotFound`; `NO_PERMISSION` → `NoPermission`; lỗi khác → giữ trạng thái đang có. Cần `ruleId` ⇒ cubit nhận `ruleId` ở `loadDetail` và nhớ `_ruleId`. (c) **Lịch sử gần đây chỉ tải khi `rule.availableActions` có `history`** (🔧 sửa kèm). Lỗi → `recentFailed: true`, không còn nuốt lỗi thành danh sách rỗng ("Chưa có hoạt động nào." nói sai). (d) Tắt / bật lại thành công → phát `Loaded(result, giữ recent)` rồi `await refresh()` (🔧 sửa kèm). Kết quả RPC tắt là `_customer_price_rule_result`, không có `server_today` và lịch sử. Thay `_refreshRecentHistory`. (e) Thao tác lỗi `STATE_CHANGED` hoặc `NOT_FOUND` (cả `precheckReenable`) → đặt `actionErrorMessage`, trả lại trạng thái cũ như nay, rồi `await refresh()` (🔧 sửa kèm). Cũ giữ bản cũ nên lần thử sau lại lỗi `STATE_CHANGED`. (f) **Xoá** `refreshDetailForActions` (chỉ sheet "Thao tác" dùng) | TH-04 US-03.1…03.3; rà luồng |
| Q6 | **Đã chuyển sang T4-F3 Q31** (người dùng chốt 2026-12-10): `PricingSubroutePage` chỉ ẩn khi bị **route trang** che, không ẩn khi bị `showDialog` / sheet che. F5 dựa vào đó: hộp chi tiết vẫn thấy phía sau hộp tắt / bật lại (prototype `detail-sheet__disable-1280`), và ẩn khi form sửa / lịch sử đè lên. Task 0 kiểm F3 đã có Q31 | Thấy khi viết plan này |
| Q7 | **Trang** `PricingDetailPage({required String ruleId})`. Tạo cubit bằng `GetIt.instance<CustomerPriceRuleRepository>()` như cũ, `loadDetail` ở `initState`. Giữ `Key('wgt_e02_u03_fr01_01')` trên một widget **dưới** `BlocProvider`, bọc cả hai thân (test lifecycle đọc cubit qua key này). Thân: `isDialog ? PriceRuleDetailWide : PriceRuleDetailNarrow`, cùng nhận `state` + các callback: `onBack`, `onRetry`, `onEdit`, `onHistory`, `onDisable`, `onReenable`. `_toastHost = GlobalKey()` đặt trên `KeyedSubtree` ở thân (Q18); với Narrow, `KeyedSubtree` phải nằm **trong** `ScaffoldMessenger` / `Scaffold` riêng của Q8 (nếu không, toast rơi vào messenger của route và đè chân "Bật lại"). Các lệnh của trang ở Q17, Q19, Q20 | Page → Cubit → Repository; một nguồn cho hai khổ |
| Q8 | **iPhone `PriceRuleDetailNarrow`** theo `detail.js:102-156` + CSS `t4.css:986-1075` (bảng ánh xạ). Khung: `ScaffoldMessenger(child: Scaffold(backgroundColor: colors.background, body: Column(SafeArea(bottom: false, thanh 52), Expanded(thân)), bottomNavigationBar: chân hoặc null))`. Có messenger riêng ⇒ toast nổi trên chân "Bật lại" như `detailToast(bar: true)`. Thanh: ← 44, "Giá riêng", "Sửa" chữ (chỉ khi đã tải và có `edit`). Thân `SingleChildScrollView` đệm 0/16/24: khối đầu (cảnh báo, trạng thái + nguồn, tên, SP · ĐV, SĐT, ba ô) · "Thông tin tắt" (đã tắt) · "Hiệu lực" (thanh, Q15) · "Lịch sử gần đây" (Q9) · "Nâng cao" (chỉ khi có `disable`) | Chốt iPhone 2026-12-04 |
| Q9 | **Lịch sử gần đây** (cả hai khổ): chỉ hiện khi `availableActions` có `history`. Không có → bỏ cả nhóm và lối "Xem tất cả lịch sử". **Đã sửa prototype 2026-12-10**: `detail.js`, `detail-web.js`, `cases.js` ca `no-actions`; ảnh chụp lại. Cũ: iPhone hiện lối khi `actions` rỗng, web luôn hiện — lối tới trang không có quyền. Có quyền: `recentFailed` → "Không tải được lịch sử gần đây." (**mặc định Claude chọn** — prototype không vẽ; iPhone `.t4md-none`, web `bodySmall` `textSecondary` đệm dọc 8) + lối vẫn hiện; rỗng → iPhone "Chưa có hoạt động nào.", web chỉ lối (như prototype); có → tối đa 3 dòng | Rà luồng: không dẫn tới chỗ không vào được |
| Q10 | **Web `PriceRuleDetailWide`** theo `detail-web.js:15-86` + `t4.css:667-711`: `PricingDialogFrame(title: 'Chi tiết giá riêng', subtitle: tên khách (chỉ khi đã tải), onClose: onBack, bodyPadding: EdgeInsets.fromLTRB(24, 18, 24, 22) /* t4.css:672 */, body, footer)` trong khung 760 / 0.92 của route (F3 Q2b). Thân `Column` khe 20: banner · đầu (giá số lớn \| SP · ĐV + badge) có gạch dưới · hàng 2 cột "Thông tin giá \| Hiệu lực & nguồn" · "Thông tin áp dụng \| Lịch sử gần đây" · (đã tắt) "Thông tin tắt \| trống". Hàng 2 cột: `Row(crossAxisAlignment: start, [Expanded, SizedBox(28), Expanded])`. **Chân:** `Row`: "Lịch sử áp dụng & thay đổi" (có `history`) · `Spacer` · "Tắt giá riêng" (có `disable`) · "Bật lại giá riêng" (có `reenable`) · "Sửa giá riêng" (có `edit`); khe 8. `availableActions` rỗng → `footer: null`. **Kiểm** `PricingDialogFrame` cho `footer` chiếm hết bề ngang. Nếu F3 đặt `footer` trong `Row(mainAxisAlignment: end)` thì sửa frame thành `SizedBox(width: double.infinity, child: footer)`; F3 tự canh phải bằng `Row(end)` của mình | Chốt web 2026-12-01 |
| Q11 | **Trạng thái thân** (chữ giữ trang cũ): | Prototype `detailPage`, `webDetailPage` |
| | • Đang tải / Initial — iPhone: khung xương 220 / 96 / 180 bo 12 khe 16 đệm 16/16/0, thanh không "Sửa", không chân. Web: 72 · hàng (140 \| 140, khe 28) · 120 bo 8 khe 20; không phụ đề, không chân. `Key('price_rule_detail_skeleton')` | |
| | • Không tìm thấy — iPhone: `VEmptyState` icon `search`, "Không tìm thấy" + "Mức giá riêng này không tồn tại hoặc đã bị xóa." + `VButton.secondary('Về danh sách')` → `onBack` (🔧 README 56). Web: cùng chữ, không nút (× đóng) | |
| | • Không quyền — icon `lock`, "Không có quyền truy cập" + "Bạn không có quyền xem mức giá riêng này." | |
| | • Lỗi — icon `error`, "Đã xảy ra lỗi" + `message` của state + "Thử lại" (`Key btn_price_rule_detail_retry`) → `loadDetail` | |
| | Web: các trạng thái này đặt giữa, đệm 40/0/48 (`t4.css:710`), nút cách 24 | |
| Q12 | **Câu lỗi tải giữ của cubit** ("Không thể tải chi tiết. Vui lòng thử lại." và các câu `_messageForBlocked`). Prototype ghi "Không thể tải dữ liệu. Vui lòng thử lại." chỉ là chữ mẫu ⇒ lệch có chủ đích ở golden ca `error` | Global Constraints: giữ chữ |
| Q13 | **Trạng thái hiển thị:** dùng `priceRuleStatusLook(derivedStatus)` (F1). iPhone `.t4md-stat` là viên pill đệm 2/8: chấm 6 + khe 5 + nhãn `caption` w600 h18. Màu theo tone: success (nền `surfaceBrand`, chữ `textBrand`, chấm `success`); info (`VColors.blue50`, chữ + chấm `info`); warning (`VColors.yellow50`, chữ `warning`, chấm `VColors.yellow400`); neutral (`VColors.neutral150`, chữ `textSecondary`, chấm `neutral400`). Web: `PriceRuleStatusBadge` bản nhỏ (như F1 `.t4w-status`) | Một bảng nhãn / tone cho cả theme |
| Q14 | **Hàm thuần** `logic/price_rule_detail_view.dart` — Task 2 | Test được độc lập |
| | • `int priceRuleTodayPosition({required DateTime from, DateTime? to, required DateTime today})` ← `todayPosition` (`detail.js:89-96`): đếm theo ngày UTC; `end = to ?? max(t0, f) + max(30, (t0 − f) / 2)` (chia số thực); `t0 <= f` → 0; `t0 >= end` → 100; còn lại `((t0 − f) / (end − f) × 100 + 0.5).floor()` (khớp `Math.round`, như F1 Q9) | |
| | • `String? priceRulePercentVsListText(int priceMinor, int? listMinor)` ← `detail.js:107-108`: `list` `null` / 0 → `null`. Dấu `+` / `−` (**U+2212**) / không dấu khi 0; trị tuyệt đối `toStringAsFixed(1)` đổi `.` → `,`; thêm `%` | |
| | • `String priceRuleIssueText(String code)` — **sửa kèm** 🔧. Prototype `ISSUE_TEXT[c] ?? c` chỉ đổi 1/6 mã mà `_get_customer_price_rule_detail_s3` có thể trả (`20260805001…sql:339-372`), 5 mã còn lại vẫn lộ chữ thô. Đổi đủ 6 mã (**mặc định Claude chọn**, trừ câu đầu của prototype): `customer_reference_missing` "Khách hàng không còn tồn tại"; `customer_reference_inactive` "Khách hàng đã ngừng hoạt động"; `product_unit_reference_missing` "Sản phẩm hoặc đơn vị bán không còn tồn tại"; `product_unit_reference_inactive` "Đơn vị bán của sản phẩm đã ngừng sử dụng"; `price_band_minor_units_invalid` "Khung giá của sản phẩm không hợp lệ"; `price_band_currency_mismatch` "Đơn vị tiền tệ không khớp với sản phẩm hiện tại"; mã khác → "Thông tin tham chiếu cần kiểm tra lại" | |
| | • `bool priceRuleIsBelowFloor(CustomerPriceRuleDetailDto r)` = `warningCodes` có `below_floor_price` | |
| | • `List<String> priceRuleReviewIssues(r)` = (dưới sàn ? "Giá riêng đang thấp hơn giá sàn hiện tại") + `issueCodes.map(priceRuleIssueText)` | |
| | • `bool priceRuleShowsReview(r)` = (`derivedStatus == needsReview` \|\| dưới sàn) && danh sách trên không rỗng. Web cũng bỏ banner rỗng; prototype web vẽ banner trống khi `needsReview` không có mã | |
| | • `({String text, bool money}) priceRuleFloorText(r, {required bool wide})`: `floorPriceHidden` → (wide ? "Ẩn theo quyền" : "Ẩn"), không mono; `floorPrice == null` → "—"; còn lại → tiền, mono | |
| | • `String priceRuleRecentLine(CustomerPriceRuleActivityDto a)` ← `recentRow` (`detail.js:98`): sửa có giá cũ + mới → "A → B"; có lý do không rỗng → lý do; có giá mới → "Giá X"; còn lại `''`. Giá đọc `oldValue / newValue['rule_price_minor']` như `PriceRuleHistoryShared.activitySummary` | |
| | • `String priceRuleDisabledReasonText(String? r)` → rỗng / `null` → "Không có" | |
| | • `({bool edit, bool disable, bool reenable, bool history}) priceRuleDetailActions(List<String> a)` | |
| | • `bool priceRuleReenableOffersEdit(RuleValidationOutcomeDto o, List<String> actions)` = `o.outcome == 'blocked'` && `blockingCodes` có `effective_period_expired` && `actions` có `edit` | |
| Q15 | **Thanh hiệu lực** `PriceRuleEffectiveTimeline({required DateTime from, DateTime? to, required DateTime today, required bool off})` ← `.t4md-tl*`. Đệm trên 16. `LayoutBuilder` lấy `w`; `pos = priceRuleTodayPosition(…)`. Thanh cao 6 bo pill: nền `VColors.primary200`; `to == null` → `LinearGradient(primary200 0–70 %, transparent)`; `off` → nền đặc `VColors.neutral200`, CSS `.is-off` thắng cả `.is-open`. Phần đã qua rộng `w × pos / 100`, màu `colors.primary` (off: `VColors.neutral400`). Mốc: vạch 2 × 14 `textPrimary` tại `x = w × pos / 100 − 1`, top −4. Nhãn "Hôm nay" 11 w600 `textPrimary` phía trên (top −20), canh giữa theo vạch rồi **kẹp trong [0, w − bề rộng nhãn]** (**mặc định Claude chọn** — CSS chỉ canh mép ở đúng 0 % / 100 %, vị trí 3 % làm nhãn lòi ra ngoài). Đo nhãn bằng `TextPainter`. `Key('price_rule_today_marker')`. Dưới, khe 10: hai cột "Từ" / "Đến" (nhãn 11 w500 `textMuted`, giá trị 13/18 w600 `textPrimary` `tabularFigures`), "Đến" canh phải, `to == null` → "Không giới hạn". `today` = `rule.serverToday ?? priceRuleToday()`. `Semantics(label: 'Hiệu lực từ … đến …')` | `detail.js:127-130`, `t4.css:1042-1055` |
| Q16 | **Lời nhắc tắt** `PriceRuleDisablePrompt({required CustomerPriceRuleDetailDto rule, required PriceRuleDetailCubit cubit, required bool dialog})` (`widgets/detail/price_rule_disable_prompt.dart`), State chung cho hai hình: | US-03.2 |
| | • Ô lý do: `TextEditingController`; giới hạn **500** ký tự bằng `LengthLimitingTextInputFormatter(500)`, không bộ đếm (prototype không có). **Sửa kèm** 🔧: ràng buộc DB `≤ 500` (`20260725008…sql:26-27`) + TH-04 FR-01; cũ gõ quá thì máy chủ trả `VALIDATION_ERROR`. **Kiểm** `VTextArea` nhận `inputFormatters`; không thì `maxLength` + `buildCounter` trả `null` | |
| | • `_submitting`; gửi `reason.trim()` rỗng → `null` (giữ) | |
| | • Đang gửi: hai nút mờ, nhãn "Đang tắt..."; `PopScope(canPop: !_submitting)` chặn × / Esc / chạm nền / Back (**sửa kèm** — cũ đóng được giữa chừng) | |
| | • Xong → `pop(PriceRulePromptOutcome.done)`; lỗi → `pop(PriceRulePromptOutcome.failed)` (**mặc định Claude chọn** — lý do đã gõ mất). Trang báo toast (Q18). Prototype ca `toast-reenable-error` vẽ hộp đã đóng + toast; đóng mới thấy toast, vì toast nằm dưới lớp phủ | |
| | • iPhone: thân sheet cũ **giữ nguyên hình** (`price_rule_disable_sheet.dart:83-185`; prototype iPhone không vẽ lại) | |
| | • Web: hộp 480 `t4dsd` (bảng ánh xạ) | |
| | Giữ `Key('wgt_e02_u07_fr01_01')` trên gốc thân ở cả hai hình | |
| Q17 | **Lời nhắc bật lại** `PriceRuleReenablePrompt({required rule, required cubit, required bool dialog})` (`widgets/detail/price_rule_reenable_prompt.dart`). Logic chép từ `_PriceRuleReenableSheetState`: `initState` precheck; loading / error + "Thử lại"; `_hasFloorWarning`, `_isBlocked`, `_canConfirm`; gửi `precheck.ruleVersion` + `precheckToken`; `acknowledgeFloorWarning` chỉ khi có cảnh báo sàn và đã tích. Đang gửi: "Đang bật lại...", `PopScope` như Q16. Kết quả: `done` / `failed` / `edit`. **Bị chặn:** | US-03.3; rà luồng 2026-12-06 |
| | • `priceRuleReenableOffersEdit(…)` đúng → hai nút "Giữ đã tắt \| Sửa giá riêng" (`pop(edit)`) | |
| | • Chặn vì lý do khác (khách / sản phẩm / tiền tệ / quyền sàn), hoặc không có `edit` → chỉ "Giữ đã tắt" (iPhone đầy ngang, web canh phải) — **mặc định Claude chọn**: prototype chỉ vẽ ca hết hiệu lực, và sửa không gỡ được các lý do kia | |
| | Hình: iPhone giữ sheet cũ (`price_rule_reenable_sheet.dart:135-318`, thêm nút "Sửa giá riêng"); web hộp 480 `t4rsd`: loading / error / ok / dưới sàn / bị chặn vẽ trong **cùng** hộp. Giữ `Key('wgt_e02_u08_fr01_01')` | |
| Q18 | **Dispatcher + toast** (`widgets/detail/price_rule_detail_prompts.dart`) — một nơi mở lời nhắc và một cách báo toast cho cả hai khổ | Cùng lối F3 Q23 |
| | • `enum PriceRulePromptOutcome { cancelled, done, failed, edit }` | |
| | • `Future<PriceRulePromptOutcome> promptPriceRuleDisable(BuildContext, {rule, cubit})`, `promptPriceRuleReenable(BuildContext, {rule, cubit})` | |
| | • `isDialog` → `showDialog(useRootNavigator: true, barrierColor: VColors.neutral900.withValues(alpha: .48), builder: (_) => Dialog(backgroundColor: transparent, insetPadding: EdgeInsets.all(16), child: ConstrainedBox(maxWidth: 480, child: prompt)))` | |
| | • Không phải hộp → `showVBottomSheet(title: 'Tắt giá riêng' / 'Bật lại giá riêng', semanticLabel: như cũ, child: prompt)` | |
| | • `null` → `cancelled` | |
| | **Toast** gọi bằng `_toastHost.currentContext` của trang (Q7), **không** bằng context của sheet / hộp — hai thứ này nằm trên root navigator, toast sẽ chìm dưới lớp phủ: | |
| | • iPhone: messenger riêng ở Q8 ⇒ toast nổi trên chân | |
| | • Web: messenger của `PricingSubroutePage` ⇒ đáy cửa sổ (lệch vị trí prototype `bottom: 124`, chấp nhận) | |
| | Chữ (giữ cũ): tắt xong "Đã tắt giá riêng" / "Giá riêng sẽ không áp dụng cho đơn hàng mới."; bật lại xong "Bật lại giá riêng thành công" / "Giá riêng sẽ tiếp tục áp dụng cho các đơn hàng mới."; lỗi "Không thể tắt giá riêng" / "Không thể bật lại" + `cubit.actionErrorMessage ?? 'Vui lòng thử lại sau.'` | |
| | `VToast` chỉ vẽ `message` khi `message` khác rỗng (`v_toast.dart`, đã đọc); không sửa DS (README 57 giữ như prototype) | |
| Q19 | **Sửa:** iPhone "Sửa", web "Sửa giá riêng", nhánh `edit` của bật lại → `_openEdit()`: | Không nháy khung xương sau khi sửa |
| | • `final rule = currentRule` (từ `cubit.state`) | |
| | • `final updated = await context.push<CustomerPriceRuleDetailDto>('/pricing/${rule.id}/edit', extra: rule)` | |
| | • `updated != null` → `cubit.refresh()` (🔧: cũ `loadDetail` nháy khung xương) | |
| | **Lịch sử:** lối "Xem tất cả lịch sử" + web "Lịch sử áp dụng & thay đổi" → `context.push('/pricing/${id}/history')`, không tải lại khi về | |
| Q20 | **Rời:** | Back trình duyệt đóng hộp (route) |
| | • iPhone ← và "Về danh sách": `Navigator.of(context).canPop() ? pop() : context.go('/pricing')` (giữ cũ) | |
| | • Web × / Esc / chạm nền: `Navigator.maybePop` (Esc, nền: `PricingSubroutePage` đã có) | |
| | Danh sách tải lại khi `push` trả về (F1 Q23) ⇒ tắt / bật lại xong, đóng hộp là thấy trạng thái mới | |
| Q21 | **Xoá** (grep trước khi xoá, `lib` + `test`): | Thay bằng Narrow / Wide / Prompt |
| | • `widgets/price_rule_action_sheet.dart`, `price_rule_detail_content.dart`, `price_rule_detail_rows.dart`, `price_rule_disable_sheet.dart`, `price_rule_reenable_sheet.dart` | |
| | • `PriceRuleReviewBanner`, `PriceRuleBanner` trong `price_rule_warning_banner.dart` (grep 2026-12-10: chỉ `price_rule_detail_content.dart` dùng) | |
| | • export tương ứng ở `lib/features/pricing/presentation.dart` | |
| | **Giữ:** `PriceRuleBelowFloorBanner` (F3 web), `PriceRuleStatusBadge` (F1 web + Q13), `PriceRuleHistoryShared` (F6 còn dùng) | |
| Q22 | **Khoá mới:** | Test không phụ thuộc chữ |
| | • Thân: `Key('price_rule_detail_narrow' \| 'price_rule_detail_wide')` | |
| | • Thanh / chân: `btn_price_rule_detail_back` (iPhone ←), `btn_price_rule_detail_edit` (iPhone "Sửa" + web "Sửa giá riêng"), `btn_price_rule_detail_history` (lối "Xem tất cả lịch sử", cả hai khổ), `btn_price_rule_detail_history_footer` (web nút chân trái), `btn_price_rule_detail_advanced` | |
| | • Thao tác: `btn_price_rule_disable` (hàng đỏ iPhone + web), `btn_price_rule_reenable` (chân iPhone + web), `btn_price_rule_detail_retry` | |
| | • Thân trang: `price_rule_detail_skeleton`, `price_rule_today_marker` | |
| | • Lời nhắc: `input_price_rule_disable_reason`, `btn_price_rule_disable_cancel \| _confirm`, `btn_price_rule_reenable_cancel \| _confirm \| _edit \| _retry`, `chk_price_rule_reenable_ack`, `price_rule_disable_dialog`, `price_rule_reenable_dialog` | |
| Q23 | **Tài liệu TH-04** (Task 8): US-03.1 FR-01 (khối đầu), FR-02 ("Giá sàn": "—" khi thiếu, "Ẩn theo quyền" chỉ khi ẩn; chênh lệch có dấu đủ), FR-04, FR-05 (Q9), **FR-06 viết lại** (bỏ sheet "Thao tác": iPhone "Sửa" trên thanh, "Tắt" trong "Nâng cao", "Bật lại" ở chân; web nút ở chân hộp); US-03.2 FR-01 (iPhone sheet / web hộp 480, lý do ≤ 500 chặn ở ô); US-03.3 FR-04 (bị chặn vì hết hiệu lực → "Sửa giá riêng"); 5.4 bảng trạng thái + khung chữ mới (iPhone + web); 6.2 `get_customer_price_rule_detail` trả thêm `server_today` | TH-04 là nguồn chuẩn |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-10** (`node tools/capture.mjs detail`; ảnh iPhone 2026-12-06 cũ hơn `detail.js` 2026-12-09; ca `no-actions` chụp lại sau khi sửa Q9), đã chép vào `img/T4-F5/`. 390 × 844 / 1280 × 800. Cột Flutter: golden Task 8.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| detail__applying | ![](img/T4-F5/proto-detail__applying-390.png) | ![](img/T4-F5/flutter-detail__applying-390.png) | ![](img/T4-F5/proto-detail__applying-1280.png) | ![](img/T4-F5/flutter-detail__applying-1280.png) |
| detail__below-floor | ![](img/T4-F5/proto-detail__below-floor-390.png) | ![](img/T4-F5/flutter-detail__below-floor-390.png) | ![](img/T4-F5/proto-detail__below-floor-1280.png) | ![](img/T4-F5/flutter-detail__below-floor-1280.png) |
| detail__needs-review | ![](img/T4-F5/proto-detail__needs-review-390.png) | ![](img/T4-F5/flutter-detail__needs-review-390.png) | ![](img/T4-F5/proto-detail__needs-review-1280.png) | ![](img/T4-F5/flutter-detail__needs-review-1280.png) |
| detail__disabled | ![](img/T4-F5/proto-detail__disabled-390.png) | ![](img/T4-F5/flutter-detail__disabled-390.png) | ![](img/T4-F5/proto-detail__disabled-1280.png) | ![](img/T4-F5/flutter-detail__disabled-1280.png) |
| detail__disabled-no-reason | ![](img/T4-F5/proto-detail__disabled-no-reason-390.png) | ![](img/T4-F5/flutter-detail__disabled-no-reason-390.png) | ![](img/T4-F5/proto-detail__disabled-no-reason-1280.png) | ![](img/T4-F5/flutter-detail__disabled-no-reason-1280.png) |
| detail__not-yet | ![](img/T4-F5/proto-detail__not-yet-390.png) | ![](img/T4-F5/flutter-detail__not-yet-390.png) | ![](img/T4-F5/proto-detail__not-yet-1280.png) | ![](img/T4-F5/flutter-detail__not-yet-1280.png) |
| detail__expired | ![](img/T4-F5/proto-detail__expired-390.png) | ![](img/T4-F5/flutter-detail__expired-390.png) | ![](img/T4-F5/proto-detail__expired-1280.png) | ![](img/T4-F5/flutter-detail__expired-1280.png) |
| detail__floor-hidden | ![](img/T4-F5/proto-detail__floor-hidden-390.png) | ![](img/T4-F5/flutter-detail__floor-hidden-390.png) | ![](img/T4-F5/proto-detail__floor-hidden-1280.png) | ![](img/T4-F5/flutter-detail__floor-hidden-1280.png) |
| detail__no-actions | ![](img/T4-F5/proto-detail__no-actions-390.png) | ![](img/T4-F5/flutter-detail__no-actions-390.png) | ![](img/T4-F5/proto-detail__no-actions-1280.png) | ![](img/T4-F5/flutter-detail__no-actions-1280.png) |
| detail__no-history | ![](img/T4-F5/proto-detail__no-history-390.png) | ![](img/T4-F5/flutter-detail__no-history-390.png) | ![](img/T4-F5/proto-detail__no-history-1280.png) | ![](img/T4-F5/flutter-detail__no-history-1280.png) |
| detail__loading | ![](img/T4-F5/proto-detail__loading-390.png) | ![](img/T4-F5/flutter-detail__loading-390.png) | ![](img/T4-F5/proto-detail__loading-1280.png) | ![](img/T4-F5/flutter-detail__loading-1280.png) |
| detail__not-found | ![](img/T4-F5/proto-detail__not-found-390.png) | ![](img/T4-F5/flutter-detail__not-found-390.png) | ![](img/T4-F5/proto-detail__not-found-1280.png) | ![](img/T4-F5/flutter-detail__not-found-1280.png) |
| detail__no-permission | ![](img/T4-F5/proto-detail__no-permission-390.png) | ![](img/T4-F5/flutter-detail__no-permission-390.png) | ![](img/T4-F5/proto-detail__no-permission-1280.png) | ![](img/T4-F5/flutter-detail__no-permission-1280.png) |
| detail__error | ![](img/T4-F5/proto-detail__error-390.png) | ![](img/T4-F5/flutter-detail__error-390.png) | ![](img/T4-F5/proto-detail__error-1280.png) | ![](img/T4-F5/flutter-detail__error-1280.png) |
| detail__toast-created | ![](img/T4-F5/proto-detail__toast-created-390.png) | ![](img/T4-F5/flutter-detail__toast-created-390.png) | ![](img/T4-F5/proto-detail__toast-created-1280.png) | ![](img/T4-F5/flutter-detail__toast-created-1280.png) |
| detail__toast-disabled | ![](img/T4-F5/proto-detail__toast-disabled-390.png) | ![](img/T4-F5/flutter-detail__toast-disabled-390.png) | ![](img/T4-F5/proto-detail__toast-disabled-1280.png) | ![](img/T4-F5/flutter-detail__toast-disabled-1280.png) |
| detail__toast-reenable-error | ![](img/T4-F5/proto-detail__toast-reenable-error-390.png) | ![](img/T4-F5/flutter-detail__toast-reenable-error-390.png) | ![](img/T4-F5/proto-detail__toast-reenable-error-1280.png) | ![](img/T4-F5/flutter-detail__toast-reenable-error-1280.png) |
| detail-sheet__actions | ![](img/T4-F5/proto-detail-sheet__actions-390.png) | ![](img/T4-F5/flutter-detail-sheet__actions-390.png) | ![](img/T4-F5/proto-detail-sheet__actions-1280.png) | ![](img/T4-F5/flutter-detail-sheet__actions-1280.png) |
| detail-sheet__actions-disabled | ![](img/T4-F5/proto-detail-sheet__actions-disabled-390.png) | ![](img/T4-F5/flutter-detail-sheet__actions-disabled-390.png) | ![](img/T4-F5/proto-detail-sheet__actions-disabled-1280.png) | ![](img/T4-F5/flutter-detail-sheet__actions-disabled-1280.png) |
| detail-sheet__disable | ![](img/T4-F5/proto-detail-sheet__disable-390.png) | ![](img/T4-F5/flutter-detail-sheet__disable-390.png) | ![](img/T4-F5/proto-detail-sheet__disable-1280.png) | ![](img/T4-F5/flutter-detail-sheet__disable-1280.png) |
| detail-sheet__disable-submitting | ![](img/T4-F5/proto-detail-sheet__disable-submitting-390.png) | ![](img/T4-F5/flutter-detail-sheet__disable-submitting-390.png) | ![](img/T4-F5/proto-detail-sheet__disable-submitting-1280.png) | ![](img/T4-F5/flutter-detail-sheet__disable-submitting-1280.png) |
| detail-sheet__reenable-loading | ![](img/T4-F5/proto-detail-sheet__reenable-loading-390.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-loading-390.png) | ![](img/T4-F5/proto-detail-sheet__reenable-loading-1280.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-loading-1280.png) |
| detail-sheet__reenable | ![](img/T4-F5/proto-detail-sheet__reenable-390.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-390.png) | ![](img/T4-F5/proto-detail-sheet__reenable-1280.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-1280.png) |
| detail-sheet__reenable-below | ![](img/T4-F5/proto-detail-sheet__reenable-below-390.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-below-390.png) | ![](img/T4-F5/proto-detail-sheet__reenable-below-1280.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-below-1280.png) |
| detail-sheet__reenable-below-ack | ![](img/T4-F5/proto-detail-sheet__reenable-below-ack-390.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-below-ack-390.png) | ![](img/T4-F5/proto-detail-sheet__reenable-below-ack-1280.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-below-ack-1280.png) |
| detail-sheet__reenable-blocked | ![](img/T4-F5/proto-detail-sheet__reenable-blocked-390.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-blocked-390.png) | ![](img/T4-F5/proto-detail-sheet__reenable-blocked-1280.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-blocked-1280.png) |
| detail-sheet__reenable-error | ![](img/T4-F5/proto-detail-sheet__reenable-error-390.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-error-390.png) | ![](img/T4-F5/proto-detail-sheet__reenable-error-1280.png) | ![](img/T4-F5/flutter-detail-sheet__reenable-error-1280.png) |

Thêm (không có cặp prototype):
- `flutter-detail__applying-320.png` (320 × 568, chữ 1.3 — ba ô giá không tràn)
- `flutter-detail__applying-840.png` (hộp 760 trong 840, không thanh bên)
- `flutter-detail__review-codes-390.png` / `-1280.png` (đủ 6 mã, Q14)
- `flutter-detail__history-failed-390.png` (Q9)
- `flutter-detail-sheet__reenable-blocked-other-1280.png` (chặn vì khách không hợp lệ → chỉ "Giữ đã tắt", Q17)
- `flutter-detail__today-edge-390.png` (mốc 3 % — nhãn kẹp trong thanh, Q15)

**Cách dựng ca ở golden:**
- Ngày máy chủ trong DTO mẫu = **04/12/2026** (`TODAY` của `detail.js:85`), **không** dùng 22/11/2026 của F3, nếu không thì thanh hiệu lực lệch.
- `detail-sheet__actions`: iPhone = chi tiết đang áp dụng, "Nâng cao" **mở**; web = hộp chi tiết, không lớp phủ (không còn sheet "Thao tác").
- `detail-sheet__actions-disabled`: iPhone = chi tiết đã tắt có chân "Bật lại giá riêng"; web = hộp chi tiết đã tắt, không lớp phủ.
- `detail-sheet__reenable-blocked`: trang nền là giá riêng 01/03 – 30/09/2026 đã tắt (`disabled-expired`); precheck trả `blocked` + `effective_period_expired`.
- Ca `toast-*`: dựng chi tiết rồi gọi toast qua `_toastHost` như trang thật (`toast-created` dùng chữ của F3 Q25 "Đã tạo giá riêng thành công").
- Nền 1280: router thật trong `StoreShell`, mở `/pricing/r1` từ bảng F1 (dòng r1 tô xanh — F1 Q18).

**Lệch có chủ đích:**
- `error`: câu "Không thể tải chi tiết. Vui lòng thử lại." (Q12).
- `not-found` 390: thêm "Về danh sách" — prototype iPhone cũng có; web không.
- Toast web ở đáy cửa sổ thay vì nổi trên chân hộp (Q18).
- `needs-review`: dòng cảnh báo là câu tiếng Việt cho mọi mã (Q14); với dữ liệu mẫu chỉ có `product_unit_reference_inactive` nên trùng prototype.
- Banner web "Cần kiểm tra" dùng `VBanner` (mỗi dòng "• …"); khoảng cách dòng theo DS.
- Màu gần nhất trong DS (ghi ở bảng token): `primary-200` #B8DFBD → `VColors.primary200` #BDD9C2; `danger-50` #FBE8E8 → `colors.dangerBg` #F8ECEC; `warning-50` #FDF3E0 → `VColors.yellow50` #F9F1E2; `info-50` #E8F0FC → `VColors.blue50` #EBF0F8.
- `not-yet`: prototype (01/12, hôm nay 04/12) đặt mốc ở ~3 % và nhãn lòi trái; Flutter kẹp nhãn trong thanh (Q15).
- Sheet tắt / bật lại iPhone giữ hai tiêu đề gần trùng (README 58) — prototype chốt không vẽ lại sheet.

## Code prototype (chép nguyên văn)

### Hàm thuần, trạng thái mẫu — `app/detail.js:13-73` (sau sửa 2026-12-10)

```js
// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/**
 * PriceRuleDetailContent._formatDiff: cùng lỗi với form — số tiền lấy trị tuyệt đối, dấu "+" chỉ khi dương;
 * phần % dùng lại `sign` ('' khi âm) + toStringAsFixed (đã có "-"). Không có giá niêm yết → "—".
 */
export function detailDiff(diff, list) {
  const sign = diff > 0 ? '+' : '';
  const amount = `${sign}${money(Math.abs(diff))}`;
  if (list == null || list === 0) return amount;
  return `${amount} (${sign}${((diff / list) * 100).toFixed(1).replace('.', ',')}%)`;
}

/** PriceRuleHistoryShared.activityLabel (danh sách lịch sử, sheet lọc) và activityLabelDetail (chi tiết, sheet hoạt động). */
export const ACT_LABEL = { created: 'Tạo giá riêng', updated: 'Sửa giá', disabled: 'Tắt', reenabled: 'Bật lại', deleted: 'Xóa' };
export const ACT_LABEL_DETAIL = { created: 'Tạo giá riêng', updated: 'Sửa giá riêng', disabled: 'Tắt giá riêng', reenabled: 'Bật lại giá riêng', deleted: 'Xóa giá riêng' };
/** activityIcon / activityTone (VIconBox tone: primary → nền trắng icon xanh; info → nền xanh dương nhạt; danger; success). */
export const ACT_ICON = { created: 'plusCircle', updated: 'edit', disabled: 'powerOff', reenabled: 'power', deleted: 'trash' };
export const ACT_TONE = { created: 'info', updated: 'primary', disabled: 'danger', reenabled: 'success', deleted: 'danger' };
export const SOURCE_LABEL = { manual: 'Tạo thủ công', excelImport: 'Nhập Excel', salesOrder: 'Từ đơn hàng', migration: 'Hệ thống' };

/** activitySummary: sửa có giá cũ + mới → "Giá đổi từ A → B"; có lý do → "Lý do: …"; có giá mới → "Giá áp dụng: …"; còn lại null. */
export function activitySummary(a) {
  if (a.type === 'updated' && a.oldPrice != null && a.newPrice != null) return `Giá đổi từ ${money(a.oldPrice)} → ${money(a.newPrice)}`;
  if (a.reason) return `Lý do: ${a.reason}`;
  if (a.newPrice != null) return `Giá áp dụng: ${money(a.newPrice)}`;
  return null;
}

/** Hàng "Giá đổi từ A → B" (Wrap: chữ xám, A đậm, mũi tên + B xanh đậm) hoặc câu tóm tắt xám. */
export function summaryLine(a) {
  if (a.type === 'updated' && a.oldPrice != null && a.newPrice != null) {
    return `<p class="t4-hsum">Giá đổi từ <b>${money(a.oldPrice)}</b><em> → ${money(a.newPrice)}</em></p>`;
  }
  const s = activitySummary(a);
  return s ? `<p class="t4-hsum">${esc(s)}</p>` : '';
}

/** VIconBox tròn theo tone hoạt động. */
export const actIcon = (a, size, iconSize) => iconBox({ ic: ACT_ICON[a.type], size, iconSize, circle: true, cls: `t4-ibox--tone-${ACT_TONE[a.type]}` });

// ---------------------------------------------------------------- trạng thái

export function detailState(state) {
  const d = DETAIL;
  switch (state) {
    case 'below-floor': return { ...d, price: 92000, below: true };
    case 'needs-review': return { ...d, customer: 'Công ty CP Dược Thú y Sài Gòn', phone: null, product: 'Vắc-xin 5 bệnh cho chó', unit: 'Lọ', price: 82000, list: null, floor: null, status: 'needsReview', issues: ['product_unit_reference_inactive'], from: '10/10/2026' };
    // available_actions theo RPC get_customer_price_rule_detail (20260805001): edit khi status active / needs_review / disabled;
    // disable khi active / needs_review (kể cả hết hiệu lực — status vẫn active); reenable khi disabled. Rà luồng 2026-12-06.
    case 'disabled': case 'toast-disabled': return { ...d, status: 'disabled', persisted: 'disabled', actions: ['edit', 'reenable', 'history'], disabledBy: 'Trần Minh Đức', disabledAt: '02/09/2026 16:40', disabledReason: 'Khách tạm ngưng nhập hàng' };
    case 'disabled-no-reason': return { ...d, status: 'disabled', persisted: 'disabled', actions: ['edit', 'reenable', 'history'], disabledBy: null, disabledAt: '02/09/2026 16:40', disabledReason: null };
    case 'disabled-expired': return { ...d, status: 'disabled', persisted: 'disabled', from: '01/03/2026', to: '30/09/2026', actions: ['edit', 'reenable', 'history'], disabledBy: 'Trần Minh Đức', disabledAt: '02/09/2026 16:40', disabledReason: 'Khách tạm ngưng nhập hàng' };
    case 'not-yet': return { ...d, status: 'notYetEffective', from: '01/12/2026', to: '31/03/2027' };
    case 'expired': return { ...d, status: 'expired', from: '01/03/2026', to: '30/09/2026', actions: ['edit', 'disable', 'history'] };
    case 'floor-hidden': return { ...d, floorHidden: true };
    case 'no-actions': return { ...d, actions: [] };
    case 'no-history': return { ...d, recent: [] };
    default: return d;
  }
}
```

### iPhone PR-08 — `app/detail.js:77-160`

```js
// ---------------------------------------------------------------- PR-08 iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04)
// Phương án "ô giá + dòng thời gian" (CSS .t4md-*): ← "Giá riêng" + "Sửa" (chữ, khi được sửa) trên thanh; khối đầu: trạng thái + nguồn,
// tên khách, SP · ĐV, SĐT; ba ô Giá riêng | Niêm yết (+ %) | Giá sàn; nhóm "Hiệu lực" là thanh Từ → Đến có mốc "Hôm nay";
// "Lịch sử gần đây" (3 dòng + "Xem tất cả lịch sử"); "Tắt giá riêng" để trong "Nâng cao" gập ở cuối (không bày sẵn).
// Không còn nút "Thao tác" + sheet Thao tác. Đã tắt: chân "Bật lại giá riêng" (nút chính) + nhóm "Thông tin tắt". Web (detail-web.js) không đổi.
// Lệch Flutter cũ: mã lỗi thô (product_unit_reference_inactive) đổi ra câu; thiếu giá sàn → "—" (không ghi "Ẩn theo quyền"); chênh lệch có dấu đủ.

export const ISSUE_TEXT = { product_unit_reference_inactive: 'Đơn vị bán của sản phẩm đã ngừng sử dụng' };
const TODAY = '04/12/2026';
const toDay = (dmy) => { const [d, m, y] = dmy.split('/').map(Number); return Date.UTC(y, m - 1, d) / 86400000; };

/** Vị trí 0–100 của "Hôm nay" trên thanh hiệu lực; không có ngày đến → coi đầu mút là hôm nay + 1/3 quãng đã qua (thanh mở). */
export function todayPosition(from, to, today = TODAY) {
  const f = toDay(from); const t0 = toDay(today);
  const end = to ? toDay(to) : Math.max(t0, f) + Math.max(30, (t0 - f) / 2);
  if (t0 <= f) return 0;
  if (t0 >= end) return 100;
  return Math.round(((t0 - f) / (end - f)) * 100);
}

function recentRow(a) {
  const sum = a.type === 'updated' && a.oldPrice != null ? `${money(a.oldPrice)} → ${money(a.newPrice)}` : a.reason ? a.reason : a.newPrice != null ? `Giá ${money(a.newPrice)}` : '';
  return `<li class="t4md-hrow"><span class="t4md-hdot is-${ACT_TONE[a.type]}">${icon(ACT_ICON[a.type])}</span><span class="t4md-hmain"><b>${esc(ACT_LABEL_DETAIL[a.type])}</b>${sum ? `<span>${esc(sum)}</span>` : ''}</span><span class="t4md-hwhen">${esc(a.at.slice(0, 10))}<small>${esc(a.actor)}</small></span></li>`;
}

export function detailContent(r, { advOpen = false } = {}) {
  const [stLabel, stTone] = STATUS[r.status];
  const below = r.below;
  const off = r.persisted === 'disabled';
  const pct = r.list ? (((r.price - r.list) / r.list) * 100) : null;
  const pctText = pct == null ? '' : `${pct > 0 ? '+' : pct < 0 ? '−' : ''}${Math.abs(pct).toFixed(1).replace('.', ',')}%`;
  const floorVal = r.floorHidden ? 'Ẩn' : r.floor != null ? money(r.floor) : '—';
  const issues = [...(below ? ['Giá riêng đang thấp hơn giá sàn hiện tại'] : []), ...r.issues.map((c) => ISSUE_TEXT[c] ?? c)];
  const warn = (r.status === 'needsReview' || below) && issues.length
    ? `<div class="t4md-warn">${icon('alert')}<div><b>Cần kiểm tra</b>${issues.map((i) => `<span>${esc(i)}</span>`).join('')}</div></div>` : '';
  const hero = `<section class="t4md-hero">
    ${warn}
    <div class="t4md-row"><span class="t4md-stat is-${stTone}"><i></i>${esc(stLabel)}</span><span class="t4md-src">${esc(SOURCE_LABEL[r.source])}</span></div>
    <b class="t4md-name">${esc(r.customer)}</b><span class="t4md-sub">${esc(r.product)} · ${esc(r.unit)}</span>
    ${r.phone ? `<span class="t4md-phone">${icon('phone')}${esc(r.phone)}</span>` : ''}
    <div class="t4md-tiles">
      <div class="t4md-tile is-main${below ? ' is-danger' : ''}${off ? ' is-off' : ''}"><small>Giá riêng</small><b>${money(r.price)}</b></div>
      <div class="t4md-tile"><small>Niêm yết</small><b>${r.list != null ? money(r.list) : '—'}</b>${pctText ? `<em>${pctText}</em>` : ''}</div>
      <div class="t4md-tile${below ? ' is-floor-danger' : ''}"><small>Giá sàn</small><b>${floorVal}</b></div>
    </div>
  </section>`;
  const offInfo = off ? `<p class="t4md-cap">Thông tin tắt</p><div class="t4md-group">
    <div class="t4md-kv"><span>Người tắt</span><b>${esc(r.disabledBy ?? '—')}</b></div>
    <div class="t4md-kv"><span>Thời gian</span><b class="is-num">${esc(r.disabledAt ?? '—')}</b></div>
    <div class="t4md-kv"><span>Lý do</span><b>${esc(r.disabledReason || 'Không có')}</b></div></div>` : '';
  const pos = todayPosition(r.from, r.to);
  const timeline = `<p class="t4md-cap">Hiệu lực</p><div class="t4md-group t4md-pad"><div class="t4md-tl${off ? ' is-off' : ''}">
    <div class="t4md-tlbar${r.to ? '' : ' is-open'}"><i class="t4md-tlfill" style="width:${pos}%"></i><span class="t4md-tlnow" style="left:${pos}%"><em>Hôm nay</em></span></div>
    <div class="t4md-tllab"><span><small>Từ</small>${esc(r.from)}</span><span class="is-r"><small>Đến</small>${esc(r.to ?? 'Không giới hạn')}</span></div></div></div>`;
  // Không có quyền xem lịch sử (không có 'history' trong available_actions) → bỏ cả nhóm, không gọi lịch sử (T4-F5 Q9).
  const recent = r.recent ?? ACTIVITIES.slice(0, 3);
  const hist = r.actions.includes('history') ? `<p class="t4md-cap">Lịch sử gần đây</p><div class="t4md-group">${recent.length ? `<ul class="t4md-hist">${recent.map(recentRow).join('')}</ul>` : '<p class="t4md-none">Chưa có hoạt động nào.</p>'}
    <button type="button" class="t4md-link">Xem tất cả lịch sử${icon('chevronRight')}</button></div>` : '';
  const adv = r.actions.includes('disable')
    ? `<details class="t4md-adv"${advOpen ? ' open' : ''}><summary>Nâng cao${icon('chevronDown')}</summary><button type="button" class="t4md-danger">${icon('powerOff')}<span><b>Tắt giá riêng</b><small>Không áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ.</small></span></button></details>` : '';
  return `<div class="t4md-scroll">${hero}${offInfo}${timeline}${hist}${adv}</div>`;
}

const detailSkeleton = () => `<div class="t4md-scroll t4md-skel">${skeleton(220, { radius: 12 })}${skeleton(96, { radius: 12 })}${skeleton(180, { radius: 12 })}</div>`;

export function detailPage(state, v, { toastHtml = '', advOpen = false } = {}) { // eslint-disable-line no-unused-vars
  const loaded = !['loading', 'not-found', 'no-permission', 'error'].includes(state);
  const r = loaded ? detailState(state) : null;
  let body;
  if (state === 'loading') body = detailSkeleton();
  else if (state === 'not-found') body = legacyEmpty({ ic: 'search', title: 'Không tìm thấy', desc: 'Mức giá riêng này không tồn tại hoặc đã bị xóa.', action: 'Về danh sách' });
  else if (state === 'no-permission') body = legacyEmpty({ ic: 'lock', title: 'Không có quyền truy cập', desc: 'Bạn không có quyền xem mức giá riêng này.' });
  else if (state === 'error') body = legacyEmpty({ ic: 'error', title: 'Đã xảy ra lỗi', desc: 'Không thể tải dữ liệu. Vui lòng thử lại.', action: 'Thử lại' });
  else body = detailContent(r, { advOpen });
  const edit = r && r.actions.includes('edit') ? '<button type="button" class="t4md-text">Sửa</button>' : '';
  const foot = r && r.actions.includes('reenable') ? `<footer class="t4md-foot">${button('Bật lại giá riêng', { full: true })}</footer>` : '';
  return `<div class="t4-page t4md">
    <header class="t4md-bar"><button type="button" class="t4md-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Giá riêng</h1>${edit}</header>
    ${body}${foot}${toastHtml}
  </div>`;
}

/** Toast iPhone: nổi trên chân "Bật lại" (69) nếu có, không thì sát vùng Home (34). */
export const detailToast = (v, type, message, { bar = false } = {}) => toast(type, '', message, { bottom: 14 + (bar ? 69 : 0) + (v.device === 'iphone' ? 34 : 0) });
```

### iPhone sheet tắt / bật lại — `app/detail.js:174-233` (sheet "Thao tác" `:162-172` **bỏ**, không chép)

```js

/** Thẻ tóm tắt trong sheet tắt / bật lại: VCard (đệm 16): tên KH w600 / "SP · ĐV" bodySmall xám / … */
const ruleSummary = (r, extra) => card(`<b class="t4-rsum__name">${esc(r.customer)}</b><span class="t4-rsum__sub">${esc(r.product)} · ${esc(r.unit)}</span>${extra}`, { cls: 't4-rsum' });

/**
 * PriceRuleDisableSheet: sheet có tiêu đề "Tắt giá riêng" + gạch, rồi bên trong lại có icon cảnh báo tròn 56 đỏ + "Tắt giá riêng?" H3 (hai tiêu đề gần trùng).
 * Thẻ tóm tắt có "105.000đ / Hộp"; ô lý do (VTextArea 2 dòng, không bộ đếm); "Giữ giá riêng" | "Tắt giá riêng" (đỏ) / "Đang tắt...".
 */
export function disableSheet(r, { submitting = false, reason = '' } = {}) {
  return `<div class="t4-sheetpad t4-sheetpad--top8">
    <div class="t4-center-box">${iconBox({ ic: 'alert', size: 56, iconSize: 28, circle: true, cls: 't4-ibox--danger' })}</div>
    <i class="t4-gap" style="height:16px"></i><p class="t4-h3 t4-center">Tắt giá riêng?</p><i class="t4-gap" style="height:4px"></i>
    <p class="t4-small2 t4-center">Giá riêng sẽ không còn áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ lại.</p>
    <i class="t4-gap" style="height:16px"></i>
    ${ruleSummary(r, `<b class="t4-rsum__price t4-mono">${money(r.price)} / ${esc(r.unit)}</b>`)}
    <i class="t4-gap" style="height:16px"></i>
    ${field({ label: 'Lý do tắt (không bắt buộc)', control: textAreaPlain({ value: reason, lines: 2 }) })}
    <i class="t4-gap" style="height:16px"></i>
    <div class="t4-row2">${button('Giữ giá riêng', { variant: 'secondary', full: true, disabled: submitting })}${button(submitting ? 'Đang tắt...' : 'Tắt giá riêng', { tone: 'danger', full: true, disabled: submitting })}</div>
  </div>`;
}

/**
 * Lý do chặn bật lại (messageForPrecheckBlocked, TH-04 US-03.3 FR-04). Ca mẫu dùng "hết hiệu lực" — lý do hay gặp nhất và có lối ra:
 * sửa "Đến ngày" rồi bật lại (AC-01). Precheck không bao giờ chặn vì trùng giá riêng khác (trùng thì ghi đè, BR-18). Rà luồng 2026-12-06.
 */
export const BLOCKED_EXPIRED = 'Giá riêng đã hết hiệu lực, không thể bật lại.';

/** Khung tải kiểm tra trước khi bật lại: đệm 16, VSkeleton ∞ × 56 + khe 16 + ∞ × 120. */
export const reenableLoading = () => `<div class="t4-pickskel t4-pickskel--16">${skeleton(56, { radius: 4 })}${skeleton(120, { radius: 4 })}</div>`;
/** Lỗi kiểm tra: VEmptyState (đệm 16) "Không thể kiểm tra" + câu + "Thử lại". */
export const reenableError = () => `<div class="t4-sheetpad">${legacyEmpty({ ic: 'error', title: 'Không thể kiểm tra', desc: 'Không thể kiểm tra điều kiện bật lại.', action: 'Thử lại' }).replace('t4-empty--fill', '')}</div>`;

/**
 * PriceRuleReenableSheet (kiểm tra xong): icon tròn 56 (checkCircle xanh / alert đỏ khi bị chặn) + "Bật lại giá riêng?" / "Không thể bật lại";
 * thẻ tóm tắt + "Hiệu lực từ" / "Đến ngày" (caption muted | monoNumeric). Dưới sàn → banner vàng + ô xác nhận (nút Bật lại mờ tới khi tích);
 * bình thường → banner "Lưu ý" ghi đè (xoá). Bị chặn (hết hiệu lực) → "Giữ đã tắt" | "Sửa giá riêng" (lối sửa Đến ngày, rà luồng 2026-12-06). Đệm đáy 20.
 */
export function reenableSheet(r, { mode = 'ok', ack = false } = {}) {
  const blocked = mode === 'blocked';
  const meta = `<i class="t4-gap" style="height:8px"></i><div class="t4-meta"><span>Hiệu lực từ</span><b class="t4-mono">${esc(r.from)}</b></div><div class="t4-meta"><span>Đến ngày</span><b class="t4-mono">${esc(r.to ?? 'Không giới hạn')}</b></div>`;
  let extra = '';
  if (mode === 'below') {
    extra = `<i class="t4-gap" style="height:16px"></i>${banner('warning', 'Giá dưới giá sàn', 'Giá riêng thấp hơn giá sàn hiện tại. Bạn cần xác nhận trước khi bật lại.')}<i class="t4-gap" style="height:8px"></i>${checkbox('Tôi xác nhận bật lại giá dưới giá sàn', ack)}`;
  } else if (!blocked) {
    extra = `<i class="t4-gap" style="height:16px"></i>${banner('info', 'Lưu ý', 'Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).')}`;
  }
  const canConfirm = mode === 'ok' || (mode === 'below' && ack);
  const buttons = blocked
    ? `<div class="t4-row2">${button('Giữ đã tắt', { variant: 'secondary', full: true })}${button('Sửa giá riêng', { full: true })}</div>`
    : `<div class="t4-row2">${button('Giữ đã tắt', { variant: 'secondary', full: true })}${button('Bật lại giá riêng', { full: true, disabled: !canConfirm })}</div>`;
  return `<div class="t4-sheetpad t4-sheetpad--top8 t4-sheetpad--bottom20">
    <div class="t4-center-box">${iconBox({ ic: blocked ? 'alert' : 'checkCircle', size: 56, iconSize: 28, circle: true, cls: blocked ? 't4-ibox--danger' : 't4-ibox--success' })}</div>
    <i class="t4-gap" style="height:16px"></i><p class="t4-h3 t4-center">${blocked ? 'Không thể bật lại' : 'Bật lại giá riêng?'}</p><i class="t4-gap" style="height:4px"></i>
    <p class="t4-small2 t4-center">${blocked ? BLOCKED_EXPIRED : 'Giá riêng sẽ được áp dụng lại nếu còn trong thời gian hiệu lực.'}</p>
    <i class="t4-gap" style="height:16px"></i>
    ${ruleSummary(r, meta)}${extra}
    <i class="t4-gap" style="height:16px"></i>${buttons}
  </div>`;
}
```

### Web — `app/detail-web.js` (toàn bộ, sau sửa 2026-12-10)

```js
// PR-08 Chi tiết giá riêng trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 3 "Hộp thoại 760 trên bảng"),
// thay màn toàn trang + nút "Thao tác" mở sheet của Flutter. Trang nền: bảng Giá riêng (list-web.js), dòng đang xem tô xanh nhạt.
// Hộp: tiêu đề "Chi tiết giá riêng" + tên KH + × | thân: banner (nếu có), giá riêng số lớn + "SP · ĐV" + trạng thái,
// lưới 2 cột (Thông tin giá | Hiệu lực & nguồn; Thông tin áp dụng | Lịch sử gần đây), "Thông tin tắt" khi đã tắt |
// chân: thao tác hiện sẵn theo availableActions — "Lịch sử áp dụng & thay đổi" trái; "Tắt giá riêng" (chữ đỏ) / "Bật lại giá riêng", "Sửa giá riêng" phải.
// Không thao tác → không chân. Đang tải / không tìm thấy / không quyền / lỗi vẽ trong hộp. Chữ giữ detail.js; tên phần thành nhãn nhỏ.
// Sheet của chi tiết (Thao tác, Tắt, Bật lại) chưa đổi.
import { badge, banner, button, checkbox, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, field, gap, icon, skeleton, textAreaPlain, toast } from './ds.js';
import { ACTIVITIES, STATUS, money } from './data.js';
import { ACT_LABEL_DETAIL, BLOCKED_EXPIRED, ISSUE_TEXT, SOURCE_LABEL, actIcon, activitySummary, detailState } from './detail.js';
import { signedDiff } from './form.js';
import { webListPage } from './list-web.js';
import { listState } from './list.js';

const kv = (l, v, cls = '') => `<div class="t4dd-kv"><dt>${esc(l)}</dt><dd class="${cls}">${v}</dd></div>`;
const dl = (rows) => `<dl class="t4dd-dl">${rows.join('')}</dl>`;
const sec = (title, inner) => `<div><h3 class="t4dd-h">${esc(title)}</h3>${inner}</div>`;

function recentList(recent) {
  const items = recent.map((a) => {
    const s = activitySummary(a);
    return `<li class="t4dd-act">${actIcon(a, 28, 14)}<div><div class="t4dd-act__h"><b>${esc(ACT_LABEL_DETAIL[a.type])}</b><span>${esc(a.at)}</span></div><small>${esc(a.actor)} · ${esc(SOURCE_LABEL[a.source])}</small><p>${esc(s ?? `Giá áp dụng: ${a.newPrice != null ? money(a.newPrice) : '—'}`)}</p></div></li>`;
  }).join('');
  return `${items ? `<ul class="t4dd-acts">${items}</ul>` : ''}<button type="button" class="t4dd-link">Xem tất cả lịch sử ${icon('chevronRight')}</button>`;
}

function content(r) {
  const diff = r.list == null ? null : r.price - r.list;
  const floorShown = !r.floorHidden && r.floor != null;
  const banners = [];
  if (r.status === 'needsReview' || r.below) {
    const issues = [...(r.below ? ['Giá riêng đang thấp hơn giá sàn hiện tại'] : []), ...r.issues.map((c) => ISSUE_TEXT[c] ?? c)]; // không hiện mã thô (rà luồng 2026-12-06)
    banners.push(banner('warning', 'Cần kiểm tra', issues.map((i) => `• ${i}`).join('\n')));
  }
  if (r.persisted === 'disabled') banners.push(banner('info', 'Giá riêng đã tắt', 'Không áp dụng cho đơn hàng mới.'));
  const [stL, stT] = STATUS[r.status];
  const priceDl = dl([
    kv('Giá niêm yết', r.list != null ? money(r.list) : '—', r.list != null ? 'is-mono' : ''),
    // Ẩn theo quyền chỉ khi floorHidden; thiếu giá sàn → "—". Chênh lệch có dấu đủ, chữ thường (thấp hơn niêm yết là bình thường). Rà luồng 2026-12-06.
    kv('Giá sàn', r.floorHidden ? 'Ẩn theo quyền' : floorShown ? money(r.floor) : '—', floorShown ? 'is-mono' : 'is-plain'),
    kv('Chênh lệch', diff == null ? '—' : esc(signedDiff(diff, r.list)), diff == null ? '' : 'is-mono'),
  ]);
  const effDl = dl([kv('Từ ngày', esc(r.from), 'is-mono'), kv('Đến ngày', esc(r.to ?? 'Không giới hạn'), r.to ? 'is-mono' : 'is-plain'), kv('Nguồn tạo', esc(SOURCE_LABEL[r.source]))]);
  const infoDl = dl([kv('Khách hàng', esc(r.customer)), kv('Số điện thoại', esc(r.phone ?? '—'), r.phone ? 'is-mono' : ''), kv('Sản phẩm', esc(r.product)), kv('Đơn vị bán', esc(r.unit))]);
  const off = r.persisted === 'disabled'
    ? `<div class="t4dd-g2">${sec('Thông tin tắt', dl([kv('Người tắt', esc(r.disabledBy ?? '—')), kv('Thời gian', esc(r.disabledAt ?? '—'), r.disabledAt ? 'is-mono' : ''), kv('Lý do', esc(r.disabledReason || 'Không có'))]))}<div></div></div>`
    : '';
  return `${banners.length ? `<div class="t4dd-banners">${banners.join('')}</div>` : ''}
    <div class="t4dd-top"><div class="t4dd-hero"><small>Giá riêng</small><b class="${r.below ? 'is-danger' : ''}">${money(r.price)}</b><span>/ ${esc(r.unit)}</span></div><div class="t4dd-who"><b>${esc(r.product)} · ${esc(r.unit)}</b>${badge(stL, { tone: stT, small: true })}</div></div>
    <div class="t4dd-g2">${sec('Thông tin giá', priceDl)}${sec('Hiệu lực & nguồn', effDl)}</div>
    <div class="t4dd-g2">${sec('Thông tin áp dụng', infoDl)}${r.actions.includes('history') ? sec('Lịch sử gần đây', recentList(r.recent ?? ACTIVITIES.slice(0, 3))) : '<div></div>'}</div>
    ${off}`;
}

function footer(actions) {
  if (!actions.length) return '';
  const b = (ic, label, cls = '', variant = 'secondary') => `<button type="button" class="t4-btn t4-btn--${variant} t4dd-btn ${cls}">${icon(ic)}<span>${esc(label)}</span></button>`;
  const left = actions.includes('history') ? b('history', 'Lịch sử áp dụng & thay đổi') : '';
  const right = [
    actions.includes('disable') ? b('powerOff', 'Tắt giá riêng', 't4dd-btn--danger') : '',
    actions.includes('reenable') ? b('power', 'Bật lại giá riêng') : '',
    actions.includes('edit') ? b('edit', 'Sửa giá riêng', '', 'primary') : '',
  ].join('');
  return `<footer class="t4dd-foot">${left}<span class="t4dd-grow"></span>${right}</footer>`;
}

const center = (ic, title, desc, action = '') => `<div class="t4dd-center">${emptyState({ header: [emptyMedia(ic), emptyTitle(title), emptyDesc(desc)], fill: false, content: action ? `${gap(24)}${button(action)}` : '' })}</div>`;
const skel = () => `<div class="t4dd-skel">${skeleton(72, { radius: 8 })}<div class="t4dd-g2">${skeleton(140, { radius: 8 })}${skeleton(140, { radius: 8 })}</div>${skeleton(120, { radius: 8 })}</div>`;

/** state: các ca của PR-08 (detail.js detailPage). */
export function webDetailPage(state, { toastHtml = '' } = {}) {
  const loaded = !['loading', 'not-found', 'no-permission', 'error'].includes(state);
  const r = loaded ? detailState(state) : null;
  let body;
  if (state === 'loading') body = skel();
  else if (state === 'not-found') body = center('search', 'Không tìm thấy', 'Mức giá riêng này không tồn tại hoặc đã bị xóa.');
  else if (state === 'no-permission') body = center('lock', 'Không có quyền truy cập', 'Bạn không có quyền xem mức giá riêng này.');
  else if (state === 'error') body = center('error', 'Đã xảy ra lỗi', 'Không thể tải dữ liệu. Vui lòng thử lại.', 'Thử lại');
  else body = content(r);
  const list = webListPage(listState('loaded')).replace('<div class="t4w-tr" tabindex="0">', '<div class="t4w-tr is-selected" tabindex="0">');
  return `${list}<div class="sh-scrim sh-scrim--dialog t4fd-scrim"><section class="t4dd" role="dialog" aria-modal="true" aria-label="Chi tiết giá riêng">
    <header class="t4fd-head"><div><h2>Chi tiết giá riêng</h2>${r ? `<p>${esc(r.customer)}</p>` : ''}</div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4dd-body">${body}</div>
    ${r ? footer(r.actions) : ''}
  </section></div>${toastHtml}`;
}

/** Toast trên web: rộng 480 giữa cửa sổ, nổi trên chân hộp (không đè nút). */
export const webDetailToast = (type, message) => toast(type, '', message, { bottom: 124, left: 369, width: 542 });

// ---------------------------------------------------------------- "Tắt giá riêng?" trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Hộp 480 giữa màn thay sheet (bỏ tiêu đề lặp "Tắt giá riêng" của sheet): icon cảnh báo đỏ trái | tiêu đề, câu giải thích,
// thẻ tóm tắt (KH / SP · ĐV | giá / ĐV), ô lý do, "Giữ giá riêng | Tắt giá riêng" (nền đỏ) / "Đang tắt...". Chữ giữ disableSheet (detail.js).
export function webDisableDialog(r, { submitting = false, reason = '' } = {}) {
  return `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4dsd" role="alertdialog" aria-modal="true" aria-label="Tắt giá riêng">
    <span class="t4dsd-ic" aria-hidden="true">${icon('alert')}</span>
    <div class="t4dsd-main">
      <h2>Tắt giá riêng?</h2>
      <p>Giá riêng sẽ không còn áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ lại.</p>
      <div class="t4dsd-sum"><div><b>${esc(r.customer)}</b><span>${esc(r.product)} · ${esc(r.unit)}</span></div><b class="t4dsd-price">${money(r.price)} / ${esc(r.unit)}</b></div>
      ${field({ label: 'Lý do tắt (không bắt buộc)', control: textAreaPlain({ value: reason, lines: 2 }) })}
      <footer class="t4dsd-foot">${button('Giữ giá riêng', { variant: 'secondary', disabled: submitting })}${button(submitting ? 'Đang tắt...' : 'Tắt giá riêng', { tone: 'danger', disabled: submitting })}</footer>
    </div>
  </section></div>`;
}

// ---------------------------------------------------------------- "Bật lại giá riêng?" trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Hộp 480 giữa màn thay sheet (bỏ tiêu đề lặp): icon tròn trái (✓ xanh; bị chặn → cảnh báo đỏ) | tiêu đề, câu, thẻ tóm tắt
// (KH / SP · ĐV; Hiệu lực từ | Đến ngày), ghi chú, nút canh phải. Bình thường: ghi chú xám "Lưu ý." thay banner xanh.
// Dưới sàn: ghi chú vàng + ô xác nhận, "Bật lại giá riêng" mờ tới khi tích. Bị chặn (hết hiệu lực): "Giữ đã tắt | Sửa giá riêng".
// Đang kiểm tra / lỗi kiểm tra vẽ trong cùng hộp. Chữ giữ reenableSheet / reenableLoading / reenableError (detail.js).
const reShell = (inner, label = 'Bật lại giá riêng') => `<div class="sh-scrim sh-scrim--dialog t4ed-scrim"><section class="t4rsd" role="dialog" aria-modal="true" aria-label="${esc(label)}">${inner}</section></div>`;

export function webReenableDialog(r, { mode = 'ok', ack = false } = {}) {
  const blocked = mode === 'blocked';
  const sum = `<div class="t4rsd-sum"><div class="t4rsd-who"><b>${esc(r.customer)}</b><span>${esc(r.product)} · ${esc(r.unit)}</span></div><dl><div><dt>Hiệu lực từ</dt><dd>${esc(r.from)}</dd></div><div><dt>Đến ngày</dt><dd${r.to ? '' : ' class="is-plain"'}>${esc(r.to ?? 'Không giới hạn')}</dd></div></dl></div>`;
  let extra = '';
  if (mode === 'below') extra = `<p class="t4rsd-note is-warn"><b>Giá dưới giá sàn.</b> Giá riêng thấp hơn giá sàn hiện tại. Bạn cần xác nhận trước khi bật lại.</p>${checkbox('Tôi xác nhận bật lại giá dưới giá sàn', ack)}`;
  else if (!blocked) extra = '<p class="t4rsd-note"><b>Lưu ý.</b> Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).</p>';
  const canConfirm = mode === 'ok' || (mode === 'below' && ack);
  // Bị chặn (hết hiệu lực): lối "Sửa giá riêng" để kéo Đến ngày rồi bật lại (rà luồng 2026-12-06).
  const foot = `${button('Giữ đã tắt', { variant: 'secondary' })}${blocked ? button('Sửa giá riêng') : button('Bật lại giá riêng', { disabled: !canConfirm })}`;
  return reShell(`<span class="t4rsd-ic${blocked ? ' is-danger' : ''}" aria-hidden="true">${icon(blocked ? 'alert' : 'checkCircle')}</span>
    <div class="t4rsd-main">
      <h2>${blocked ? 'Không thể bật lại' : 'Bật lại giá riêng?'}</h2>
      <p class="t4rsd-p">${blocked ? BLOCKED_EXPIRED : 'Giá riêng sẽ được áp dụng lại nếu còn trong thời gian hiệu lực.'}</p>
      ${sum}${extra}
      <footer class="t4rsd-foot">${foot}</footer>
    </div>`);
}

/** Đang kiểm tra điều kiện bật lại: khung xám trong cùng hộp. */
export const webReenableLoading = () => reShell(`<span class="t4rsd-ic" aria-hidden="true">${icon('checkCircle')}</span><div class="t4rsd-main">${skeleton(26, { w: '60%', radius: 6 })}${skeleton(18, { w: '90%', radius: 4 })}${skeleton(104, { radius: 12 })}${skeleton(40, { radius: 8 })}</div>`);

/** Lỗi kiểm tra: icon lỗi + "Không thể kiểm tra" + câu + "Giữ đã tắt | Thử lại". */
export const webReenableError = () => reShell(`<span class="t4rsd-ic is-danger" aria-hidden="true">${icon('error')}</span><div class="t4rsd-main"><h2>Không thể kiểm tra</h2><p class="t4rsd-p">Không thể kiểm tra điều kiện bật lại.</p><footer class="t4rsd-foot">${button('Giữ đã tắt', { variant: 'secondary' })}${button('Thử lại')}</footer></div>`);
```

### Ghép ca — `app/main.js:88-118`

```js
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
```

### Dữ liệu mẫu — `app/data.js:33-41`, `:71-92`

```js
/** PriceRuleStatusBadge: nhãn + VBadgeStatus → tone. draft / cancelled đều ra neutral → "Đã tắt" và "Hết hiệu lực" cùng màu. */
export const STATUS = {
  applying: ['Đang áp dụng', 'success'],
  notYetEffective: ['Chưa hiệu lực', 'info'],
  disabled: ['Đã tắt', 'neutral'],
  expired: ['Hết hiệu lực', 'neutral'],
  needsReview: ['Cần kiểm tra', 'warning'],
  deleted: ['Đã xóa', 'neutral'],
};

/**
 * CustomerPriceRuleDetailDto cho PR-08 (giá riêng r1 và các biến thể). customer.phone có; referenceHealth.issueCodes là mã thô từ RPC.
 */
export const DETAIL = {
  id: 'r1', customer: 'Công ty TNHH Thú y An Phát', phone: '0283 812 4567', product: 'Amoxicillin 500mg', unit: 'Hộp',
  price: 105000, list: 125000, floor: 98000, floorHidden: false, status: 'applying', persisted: 'active', below: false,
  from: '01/07/2026', to: null, source: 'manual', issues: [],
  actions: ['edit', 'disable', 'history'],
  disabledBy: null, disabledAt: null, disabledReason: null,
};

/**
 * CustomerPriceRuleActivityDto (mới nhất trước). type: created | updated | disabled | reenabled; source: manual | excelImport | salesOrder | migration.
 * oldPrice / newPrice: rule_price_minor; oldFrom/newFrom/oldTo/newTo: chuỗi ngày ISO như RPC trả (null → "Không giới hạn").
 */
export const ACTIVITIES = [
  { id: 'a5', type: 'updated', actor: 'Nguyễn Thị Lan', source: 'manual', at: '05/10/2026 10:21', oldPrice: 110000, newPrice: 105000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: null, newTo: null, reason: 'Theo hợp đồng đại lý Q4', oldFloorDiff: 12000, newFloorDiff: 7000 },
  { id: 'a4', type: 'reenabled', actor: 'Trần Minh Đức', source: 'manual', at: '18/09/2026 08:05', oldPrice: 110000, newPrice: 110000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: null, newTo: null, reason: '', oldFloorDiff: 12000, newFloorDiff: 12000 },
  { id: 'a3', type: 'disabled', actor: 'Trần Minh Đức', source: 'manual', at: '02/09/2026 16:40', oldPrice: 110000, newPrice: 110000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: null, newTo: null, reason: 'Khách tạm ngưng nhập hàng', oldFloorDiff: 12000, newFloorDiff: 12000 },
  { id: 'a2', type: 'updated', actor: 'Nguyễn Thị Lan', source: 'manual', at: '15/07/2026 14:12', oldPrice: 115000, newPrice: 110000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: '2026-12-31', newTo: null, reason: '', oldFloorDiff: 17000, newFloorDiff: 12000 },
  { id: 'a1', type: 'created', actor: 'Nguyễn Thị Lan', source: 'manual', at: '01/07/2026 08:00', oldPrice: null, newPrice: 115000, oldFrom: null, newFrom: '2026-07-01', oldTo: null, newTo: '2026-12-31', reason: null, oldFloorDiff: null, newFloorDiff: 17000 },
];
```

### CSS dùng chung — `styles/t4.css:125-132`, `:239-243`, `:257`, `:352`, `:364-379`, `:406-413`

```css
.t4-ibox { display: grid; place-items: center; flex: 0 0 auto; border-radius: var(--c45-v2-radius-icon-box); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); }
.t4-ibox--circle { border-radius: var(--c45-v2-radius-pill); }
.t4-ibox b { font-weight: 600; line-height: 1; }
.t4-ibox--success { background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); }
.t4-ibox--brand { background: var(--c45-v2-surface-brand); color: var(--c45-v2-action-primary-default); }
.t4-ibox--danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t4-ibox--warning { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-warning); }
.t4-ibox--clear { background: transparent; }
.t4-mono { font-family: var(--c45-v2-font-mono); font-style: normal; }
.t4-bottombar > .t4-col { padding: var(--c45-v2-space-4); }             /* bottomBar tự đệm 16 (Padding / SafeArea + Padding) */
.t4-row2 { display: flex; gap: var(--c45-v2-space-4); }
.t4-row2 > * { flex: 1 1 0; min-width: 0; }
.t4-row2--12 { gap: 12px; }
.t4-sheetpad { padding: 8px 16px 16px; }
.t4-pickskel { display: flex; flex-direction: column; gap: 8px; padding: 16px; }
.t4-h3 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-h3b { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-h4b { margin: 0; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-small2 { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-center-box { display: flex; justify-content: center; }
.t4-sheetpad--bottom20 { padding-bottom: 20px; }
.t4-pickskel--16 { gap: 16px; }
/* VIconBox tone preset: primary → (surface, primary); neutral → (surface, textSecondary); info / success / danger → nền nhạt + màu */
.t4-ibox--tone-primary { background: var(--c45-v2-surface-default); color: var(--c45-v2-action-primary-default); }
.t4-ibox--tone-neutral { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); }
.t4-ibox--tone-info { background: var(--c45-v2-surface-info); color: var(--c45-v2-text-info); }
.t4-ibox--tone-success { background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); }
.t4-ibox--tone-danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t4-hsum { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-hsum b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-hsum em { font-style: normal; font-weight: 700; color: var(--c45-v2-action-primary-default); }
.t4-rsum { display: flex; flex-direction: column; }
.t4-rsum__sub, .t4-rsum__price { margin-top: 4px; }
.t4-rsum__name { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-rsum__sub { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-rsum__price { font-size: 14px; line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-meta { display: flex; align-items: center; padding-top: 4px; }
.t4-meta span { flex: 1; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t4-meta b { font-size: 14px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
```

### CSS web — `styles/t4.css:547-551` (đầu hộp, F3), `:667-749`

```css
.t4fd-head { flex: 0 0 auto; display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 14px 12px 14px 24px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4fd-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4fd-head p { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4fd-x { display: grid; place-items: center; width: 40px; height: 40px; padding: 0; border: 0; border-radius: 999px; background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
.t4fd-x:hover { background: var(--c45-v2-neutral-50); color: var(--c45-v2-text-primary); }
.t4dd { width: 760px; max-height: 92%; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); font-family: var(--c45-v2-font-sans); }
.t4dd button { font-family: inherit; }
.t4dd :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t4dd .t4fd-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4dd .t4fd-head p { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4dd-body { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 20px; padding: 18px 24px 22px; }
.t4dd-body > * { flex: 0 0 auto; }
.t4dd-banners { display: flex; flex-direction: column; gap: 8px; }
.t4dd-top { display: flex; align-items: flex-end; justify-content: space-between; gap: 16px; padding-bottom: 16px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4dd-hero { display: flex; align-items: baseline; flex-wrap: wrap; gap: 8px; }
.t4dd-hero small { flex-basis: 100%; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4dd-hero b { font-family: var(--c45-v2-font-mono); font-size: 28px; line-height: 40px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4dd-hero b.is-danger { color: var(--c45-v2-text-danger); }
.t4dd-hero span { font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4dd-who { display: flex; flex-direction: column; align-items: flex-end; gap: 6px; }
.t4dd-who b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4dd-g2 { display: grid; grid-template-columns: 1fr 1fr; gap: 28px; }
.t4dd-h { margin: 0 0 4px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; letter-spacing: .02em; color: var(--c45-v2-text-secondary); }
.t4dd-dl { margin: 0; display: flex; flex-direction: column; }
.t4dd-kv { display: flex; justify-content: space-between; gap: 16px; padding: 8px 0; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4dd-kv:last-child { border-bottom: 0; }
.t4dd-kv dt { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4dd-kv dd { margin: 0; min-width: 0; text-align: right; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4dd-kv dd.is-mono { font-family: var(--c45-v2-font-mono); font-weight: 500; }
.t4dd-kv dd.is-plain { font-weight: 500; }
.t4dd-kv dd.is-danger { color: var(--c45-v2-text-danger); font-weight: 600; }
.t4dd-kv dd.is-success { color: var(--c45-v2-text-success); font-weight: 600; }
.t4dd-acts { margin: 0; padding: 0; list-style: none; display: flex; flex-direction: column; }
.t4dd-act { display: flex; gap: 12px; padding: 10px 0; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4dd-act > div { flex: 1; min-width: 0; }
.t4dd-act__h { display: flex; justify-content: space-between; gap: 8px; }
.t4dd-act__h b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4dd-act__h span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; white-space: nowrap; }
.t4dd-act small { display: block; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4dd-act p { margin: 2px 0 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t4dd-link { display: inline-flex; align-items: center; gap: 4px; height: 36px; margin-top: 4px; padding: 0; border: 0; background: transparent; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4dd-link svg { width: 16px; height: 16px; }
.t4dd-foot { flex: 0 0 auto; display: flex; align-items: center; gap: 8px; padding: 12px 24px; border-top: 1px solid var(--c45-v2-border-default); }
.t4dd-grow { flex: 1; }
.t4dd-btn { height: 40px; gap: 6px; padding: 0 14px 0 12px; }
.t4dd-btn svg { width: 18px; height: 18px; }
.t4dd-btn--danger { color: var(--c45-v2-text-danger); }
.t4dd-btn--danger:hover:not(:disabled) { background: var(--c45-v2-surface-danger); }
.t4dd-center { display: flex; justify-content: center; padding: 40px 0 48px; }
.t4dd-skel { display: flex; flex-direction: column; gap: 20px; }
/* "Tắt giá riêng?" web (detail-web.js webDisableDialog) */
.t4dsd { width: 480px; display: flex; gap: 16px; padding: 24px 24px 20px; box-sizing: border-box; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); font-family: var(--c45-v2-font-sans); }
.t4dsd button { font-family: inherit; }
.t4dsd :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t4dsd-ic { display: grid; place-items: center; width: 44px; height: 44px; flex: 0 0 44px; border-radius: 999px; background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); font-size: 22px; }
.t4dsd-main { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 12px; }
.t4dsd-main h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4dsd-main > p { margin: -8px 0 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4dsd-sum { display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-neutral-50); }
.t4dsd-sum > div { display: flex; flex-direction: column; min-width: 0; }
.t4dsd-sum > div b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4dsd-sum > div span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4dsd-price { font-family: var(--c45-v2-font-mono); font-size: var(--sh-fs-md); font-weight: 700; color: var(--c45-v2-text-primary); white-space: nowrap; }
.t4dsd-foot { display: flex; justify-content: flex-end; gap: 8px; margin-top: 4px; }
.t4dsd-foot .t4-btn { height: 40px; }
/* "Bật lại giá riêng?" web (detail-web.js webReenableDialog) */
.t4rsd { width: 480px; display: flex; gap: 16px; padding: 24px 24px 20px; box-sizing: border-box; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); font-family: var(--c45-v2-font-sans); }
.t4rsd button { font-family: inherit; }
.t4rsd :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t4rsd-ic { display: grid; place-items: center; width: 44px; height: 44px; flex: 0 0 44px; border-radius: 999px; background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); font-size: 22px; }
.t4rsd-ic.is-danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t4rsd-main { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 12px; }
.t4rsd-main h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4rsd-p { margin: -8px 0 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4rsd-sum { display: flex; flex-direction: column; gap: 8px; padding: 12px 14px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-neutral-50); }
.t4rsd-who { display: flex; flex-direction: column; }
.t4rsd-who b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4rsd-who span { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4rsd-sum dl { margin: 0; display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding-top: 8px; border-top: 1px solid var(--c45-v2-border-default); }
.t4rsd-sum dt { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-muted); }
.t4rsd-sum dd { margin: 0; font-family: var(--c45-v2-font-mono); font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4rsd-note { margin: 0; padding: 10px 12px; border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4rsd-note b { font-weight: 600; color: var(--c45-v2-text-primary); }
.t4rsd-note.is-warn { background: var(--c45-v2-surface-warning); color: var(--c45-v2-text-primary); }
.t4rsd-note.is-warn b { color: var(--c45-v2-text-warning); }
.t4rsd-foot { display: flex; justify-content: flex-end; gap: 8px; margin-top: 4px; }
.t4rsd-foot .t4-btn { height: 40px; }
.t4rsd-sum dd.is-plain { font-family: var(--c45-v2-font-sans); }
```

### CSS iPhone — `styles/t4.css:986-1075`

```css
.t4md { position: relative; display: flex; flex-direction: column; height: 100%; background: var(--c45-v2-surface-canvas); }
.t4md .t4md-bar { flex: 0 0 auto; display: flex; align-items: center; gap: 4px; height: 52px; padding: 0 4px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t4md .t4md-bar h1 { flex: 1; margin: 0; font-size: 17px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4md .t4md-back { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; background: none; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
.t4md .t4md-text { min-height: 44px; padding: 0 12px; border: 0; background: none; font: inherit; font-size: 16px; font-weight: 700; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4md .t4md-scroll { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding: 0 16px 24px; }
.t4md .t4md-scroll::-webkit-scrollbar { display: none; }
.t4md > .t4-empty { flex: 1; }
.t4md .t4md-skel { display: flex; flex-direction: column; gap: 16px; padding-top: 16px; }
.t4md .t4md-hero { margin-top: 16px; padding: 16px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t4md .t4md-warn { display: flex; gap: 10px; margin: -4px -4px 14px; padding: 10px 12px; border-radius: 10px; background: var(--c45-v2-warning-50); color: var(--c45-v2-warning-500); }
.t4md .t4md-warn > svg { flex: 0 0 auto; margin-top: 2px; font-size: 16px; }
.t4md .t4md-warn div { display: flex; flex-direction: column; gap: 2px; }
.t4md .t4md-warn b { font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 700; }
.t4md .t4md-warn span { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-primary); }
.t4md .t4md-row { display: flex; align-items: center; justify-content: space-between; gap: 8px; }
.t4md .t4md-stat { display: inline-flex; align-items: center; gap: 5px; padding: 2px 8px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-neutral-150); font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t4md .t4md-stat i { width: 6px; height: 6px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-neutral-400); }
.t4md .t4md-stat.is-success { background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t4md .t4md-stat.is-success i { background: var(--c45-v2-success-500); }
.t4md .t4md-stat.is-info { background: var(--c45-v2-info-50); color: var(--c45-v2-info-500); }
.t4md .t4md-stat.is-info i { background: var(--c45-v2-info-500); }
.t4md .t4md-stat.is-warning { background: var(--c45-v2-warning-50); color: var(--c45-v2-warning-500); }
.t4md .t4md-stat.is-warning i { background: var(--c45-v2-warning-400); }
.t4md .t4md-src { font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); }
.t4md .t4md-name { display: block; margin-top: 10px; font-size: 18px; line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4md .t4md-sub { display: block; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t4md .t4md-phone { display: inline-flex; align-items: center; gap: 6px; margin-top: 4px; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4md .t4md-phone svg { font-size: 13px; }
.t4md .t4md-tiles { display: grid; grid-template-columns: 1.2fr 1fr 1fr; gap: 8px; margin-top: 14px; }
.t4md .t4md-tile { min-width: 0; display: flex; flex-direction: column; gap: 2px; padding: 10px; border: 1px solid var(--c45-v2-border-default); border-radius: 10px; background: var(--c45-v2-neutral-50); }
.t4md .t4md-tile.is-main { background: var(--c45-v2-surface-brand); border-color: var(--c45-v2-border-brand); }
.t4md .t4md-tile.is-main.is-danger { background: var(--c45-v2-danger-50); border-color: var(--c45-v2-border-danger); }
.t4md .t4md-tile small { font-size: 11px; line-height: 14px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4md .t4md-tile b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-family: var(--c45-v2-font-mono); font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4md .t4md-tile.is-main b { font-size: 16px; color: var(--c45-v2-text-brand); }
.t4md .t4md-tile.is-main.is-danger b, .t4md .t4md-tile.is-floor-danger b { color: var(--c45-v2-text-danger); }
.t4md .t4md-tile em { font-style: normal; font-size: 11px; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; }
.t4md .t4md-cap { margin: 20px 4px 6px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4md .t4md-group { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); overflow: hidden; }
.t4md .t4md-pad { padding: 14px 16px; }
.t4md .t4md-kv { display: flex; align-items: center; gap: 12px; min-height: 48px; padding: 0 16px; }
.t4md .t4md-kv + .t4md-kv { border-top: 1px solid var(--c45-v2-border-default); }
.t4md .t4md-kv span { flex: 0 0 auto; font-size: var(--sh-fs-md); line-height: 20px; color: var(--c45-v2-text-secondary); }
.t4md .t4md-kv b { flex: 1; min-width: 0; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; text-align: right; color: var(--c45-v2-text-primary); }
.t4md .t4md-kv b.is-num { font-variant-numeric: tabular-nums; }
.t4md .t4md-tl { padding-top: 16px; }
.t4md .t4md-tlbar { position: relative; height: 6px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-primary-200); }
.t4md .t4md-tlbar.is-open { background: linear-gradient(90deg, var(--c45-v2-primary-200) 70%, transparent); }
.t4md .t4md-tlfill { position: absolute; top: 0; bottom: 0; left: 0; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-action-primary-default); }
.t4md .t4md-tl.is-off .t4md-tlbar { background: var(--c45-v2-neutral-200); }
.t4md .t4md-tl.is-off .t4md-tlfill { background: var(--c45-v2-neutral-400); }
.t4md .t4md-tlnow { position: absolute; top: -4px; width: 2px; height: 14px; margin-left: -1px; background: var(--c45-v2-text-primary); }
.t4md .t4md-tlnow em { position: absolute; top: -20px; left: 50%; transform: translateX(-50%); font-style: normal; font-size: 11px; font-weight: 600; color: var(--c45-v2-text-primary); white-space: nowrap; }
.t4md .t4md-tlnow[style*="left:0%"] em { left: 0; transform: none; }
.t4md .t4md-tlnow[style*="left:100%"] em { left: auto; right: 0; transform: none; }
.t4md .t4md-tllab { display: flex; justify-content: space-between; margin-top: 10px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t4md .t4md-tllab span { display: flex; flex-direction: column; }
.t4md .t4md-tllab .is-r { align-items: flex-end; }
.t4md .t4md-tllab small { font-size: 11px; font-weight: 500; color: var(--c45-v2-text-muted); }
.t4md .t4md-hist { margin: 0; padding: 0; list-style: none; }
.t4md .t4md-hrow { display: flex; align-items: flex-start; gap: 12px; padding: 12px 16px; }
.t4md .t4md-hrow + .t4md-hrow { border-top: 1px solid var(--c45-v2-border-default); }
.t4md .t4md-hdot { flex: 0 0 28px; display: grid; place-items: center; width: 28px; height: 28px; border-radius: var(--c45-v2-radius-pill); font-size: 14px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); }
.t4md .t4md-hdot.is-primary, .t4md .t4md-hdot.is-success { background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t4md .t4md-hdot.is-danger { background: var(--c45-v2-danger-50); color: var(--c45-v2-text-danger); }
.t4md .t4md-hdot.is-info { background: var(--c45-v2-info-50); color: var(--c45-v2-info-500); }
.t4md .t4md-hmain { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t4md .t4md-hmain b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4md .t4md-hmain span { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4md .t4md-hwhen { flex: 0 0 auto; display: flex; flex-direction: column; align-items: flex-end; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4md .t4md-hwhen small { font-size: 11px; color: var(--c45-v2-text-muted); }
.t4md .t4md-none { margin: 0; padding: 14px 16px; font-size: var(--sh-fs-sm); color: var(--c45-v2-text-secondary); }
.t4md .t4md-link { display: flex; align-items: center; justify-content: center; gap: 4px; width: 100%; min-height: 44px; border: 0; border-top: 1px solid var(--c45-v2-border-default); background: none; font: inherit; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4md .t4md-link svg { font-size: 16px; }
.t4md .t4md-adv { margin-top: 20px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); }
.t4md .t4md-adv summary { display: flex; align-items: center; justify-content: space-between; min-height: 48px; padding: 0 16px; list-style: none; font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t4md .t4md-adv summary::-webkit-details-marker { display: none; }
.t4md .t4md-adv summary svg { font-size: 16px; }
.t4md .t4md-adv[open] summary svg { transform: rotate(180deg); }
.t4md .t4md-danger { display: flex; align-items: flex-start; gap: 12px; width: 100%; padding: 12px 16px 14px; border: 0; border-top: 1px solid var(--c45-v2-border-default); background: none; font: inherit; text-align: left; color: var(--c45-v2-text-danger); cursor: pointer; }
.t4md .t4md-danger > svg { flex: 0 0 auto; margin-top: 2px; font-size: 18px; }
.t4md .t4md-danger span { display: flex; flex-direction: column; gap: 2px; }
.t4md .t4md-danger b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; }
.t4md .t4md-danger small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t4md .t4md-foot { flex: 0 0 auto; padding: 10px 16px; background: var(--c45-v2-surface-default); border-top: 1px solid var(--c45-v2-border-default); }
.sh-app[data-device="iphone"] .t4md .t4md-foot { padding-bottom: 34px; }
.t4md .t4md-foot .t4-btn { height: 48px; }
.t4md .t4md-tile.is-main.is-off { background: var(--c45-v2-neutral-50); border-color: var(--c45-v2-border-default); }
.t4md .t4md-tile.is-main.is-off b { color: var(--c45-v2-text-secondary); }
```

### Token CSS → Flutter (thêm vào bảng T4-F1 / F3)

| CSS | Flutter |
|---|---|
| `surface-canvas` #F6F8F9 (nền trang iPhone) | `colors.background` |
| `primary-200` (thanh hiệu lực) | `VColors.primary200` |
| `neutral-200` (thanh khi đã tắt), `neutral-150` (chấm / pill neutral) | `VColors.neutral200`, `VColors.neutral150` |
| `danger-50` (ô giá dưới sàn, chấm lịch sử đỏ), `border-danger` | `colors.dangerBg`, `colors.danger` |
| `warning-50` / `warning-500` (`.t4md-warn`, pill warning) | `VColors.yellow50` / `colors.warning` (= `VColors.yellow700`) |
| `info-50` / `info-500` (pill info, chấm lịch sử info) | `VColors.blue50` / `colors.info` |
| `surface-info` / `text-info` (ô icon web tone info) | `colors.infoBg` / `colors.info` |
| `surface-success` + `action-primary-default` (ô icon tone success, `t4rsd-ic`) | `colors.successBg` + `colors.primary` |
| `--sh-fs-xs` 12, `sm` 13, `md` 14, `lg` 16, `h3` 18 | `VTypography.caption` / `bodySmall` / `bodyDefault` / `bodyLarge` / `headingH3` (đổi `height`, `fontWeight` theo dòng CSS, comment `// t4.css:<dòng>`) |
| 11 px (`.t4md-tile small`, `.t4md-tlnow em`, `.t4md-hwhen small`) | `VTypography.caption.copyWith(fontSize: 11, height: 14 / 11)` |
| 17 px w700 (tiêu đề thanh iPhone) | `bodyLarge.copyWith(fontSize: 17, height: 24 / 17, fontWeight: w700)` // t4.css:988 |
| 28 / 40 mono w700 (giá web) | `VTypography.bodyDefaultMono.copyWith(fontSize: 28, height: 40 / 28, fontWeight: w700)` // t4.css:678 |
| `font-variant-numeric: tabular-nums` | `fontFeatures: [FontFeature.tabularFigures()]` |
| `radius-card` 12, `radius-sheet` 16, `radius-input` 8, 10 (ô giá, khối cảnh báo) | `VRadius.card`, `VRadius.sheet`, `VRadius.input`, `BorderRadius.circular(10)` // t4.css:1000 |
| bóng hộp `0 16 32 rgba(14,17,22,.16)` | như `PricingDialogFrame` (F3 Q15) |

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t4md` | `PriceRuleDetailNarrow` (Q8), `Key('price_rule_detail_narrow')` |
| `.t4md-bar` | `Container(h 52, đệm ngang 4, nền surface, gạch dưới borderDefault)` `Row` khe 4: nút ← 44 (`VIcon(arrowBack, 22, textPrimary)`, `Semantics(button, 'Quay lại')`, `Key btn_price_rule_detail_back`) · `Expanded(Text('Giá riêng', 17/24 w700))` · "Sửa" (`TextButton` min h 44, đệm ngang 12, chữ 16 w700 `textBrand`, `Key btn_price_rule_detail_edit`) |
| `.t4md-hero` | `Container(lề trên 16, đệm 16, viền borderDefault, bo card, nền surface)` `Column(start)` |
| `.t4md-warn` | Khối đầu tiên trong hero, khe dưới 14: nền `VColors.yellow50`, bo 10, đệm 10/12; `Row(start)`: `VIcon(warning, 16, warning)` lề trên 2 · khe 10 · `Column` khe 2: "Cần kiểm tra" 13/18 w700 `warning`, mỗi câu `priceRuleReviewIssues` 12/16 `textPrimary`. Prototype có lề âm −4 (khối rộng hơn đệm hero 4 px mỗi bên); Flutter đặt khối trong đệm 16, lệch chấp nhận |
| `.t4md-row` / `.t4md-stat` / `.t4md-src` | `Row(spaceBetween)`: pill Q13 · nguồn `PriceRuleHistoryShared.sourceLabel` caption `textMuted` |
| `.t4md-name` / `.t4md-sub` / `.t4md-phone` | khe 10, tên 18/26 w700 · "SP · ĐV" 14/20 `textSecondary` · (có SĐT) khe 4 `Row`: `VIcon(phone, 13, textSecondary)` khe 6 + SĐT 13/18 `textSecondary` tabular |
| `.t4md-tiles` / `.t4md-tile` | khe 14, `Row` khe 8 `Expanded(flex 12 \| 10 \| 10)`; ô đệm 10, viền borderDefault, bo 10, nền `VColors.neutral50`, `Column(start)` khe 2: nhãn 11/14 w600 `textSecondary`; giá mono 14/20 w700 1 dòng `…`; (niêm yết) `priceRulePercentVsListText` 11 `textMuted` tabular. Ô chính: nền `surfaceBrand`, viền `borderBrand`, giá 16 `textBrand`; dưới sàn: nền `dangerBg`, viền `danger`, giá `danger`; đã tắt: nền `neutral50`, viền borderDefault, giá `textSecondary`. Ô sàn dưới sàn: giá `danger`. Ô sàn dùng `priceRuleFloorText(wide: false)` |
| `.t4md-cap` | `Padding(20/4/6/4)` caption 12/16 w600 `textSecondary`, `Semantics(header)` |
| `.t4md-group` / `.t4md-kv` | `Container(viền borderDefault, bo card, nền surface)` `ClipRRect`; hàng min h 48 đệm ngang 16, khe 12, gạch trên giữa hàng: nhãn 14/20 `textSecondary` · `Expanded` giá trị 14/20 w600 canh phải (thời gian tabular). "Thông tin tắt": "Người tắt" `disabledByName ?? '—'`, "Thời gian" `formatDateTime(disabledAt)` / "—", "Lý do" `priceRuleDisabledReasonText` |
| `.t4md-tl*` | `PriceRuleEffectiveTimeline` (Q15) trong nhóm đệm 14/16 |
| `.t4md-hist` / `.t4md-hrow` | hàng đệm 12/16 khe 12 canh trên, gạch trên giữa hàng: chấm 28 tròn (`VIcon(activityIcon, 14)`; màu theo `activityTone`: primary / success → nền `surfaceBrand` icon `textBrand`; danger → `dangerBg` / `danger`; info → `VColors.blue50` / `info`; khác → `neutral150` / `textSecondary`) · `Expanded(Column khe 2: activityLabelDetail 14/20 w600; priceRuleRecentLine 13/18 `textSecondary` 1 dòng … (rỗng → bỏ))` · cột phải canh phải: `VDateTime.date(createdAt)` 12/16 `textSecondary` tabular, tên người 11 `textMuted` |
| `.t4md-none` | đệm 14/16, 13 `textSecondary` |
| `.t4md-link` | `InkWell` min h 44 đầy ngang, gạch trên, `Row(center)`: "Xem tất cả lịch sử" 14 w600 `textBrand` + `VIcon(chevronRight, 16, textBrand)`, `Key btn_price_rule_detail_history` |
| `.t4md-adv` | `Container(lề trên 20, viền, bo card, nền surface)`; đầu `InkWell` min h 48 đệm ngang 16: "Nâng cao" 14 w600 `textSecondary` + `AnimatedRotation(turns: open ? .5 : 0, VIcon(chevronDown, 16))`, `Semantics(button, expanded: open)`, `Key btn_price_rule_detail_advanced`; mặc định **gập** (trạng thái cục bộ của widget) |
| `.t4md-danger` | khi mở: `InkWell` đệm 12/16/14, gạch trên, `Row(start)` khe 12: `VIcon(powerOff, 18, danger)` lề trên 2 · `Column` khe 2: "Tắt giá riêng" 14/20 w600 `danger`, "Không áp dụng cho đơn hàng mới. Lịch sử vẫn được giữ." 12/16 `textSecondary`; `Key btn_price_rule_disable` |
| `.t4md-foot` | `bottomNavigationBar`: `Container(nền surface, gạch trên)` `SafeArea(top: false)` đệm 10/16: `VButton('Bật lại giá riêng', primary, fullWidth, h 48)`, `Key btn_price_rule_reenable` |
| khung xương iPhone | Q11 |
| `.t4dd` | `PriceRuleDetailWide` (Q10), `Key('price_rule_detail_wide')` |
| `.t4dd-banners` | `Column` khe 8: `VBanner(tone: warning, title: 'Cần kiểm tra', description: issues.map('• $i').join('\n'))` (khi `priceRuleShowsReview`); `VBanner(tone: info, title: 'Giá riêng đã tắt', description: 'Không áp dụng cho đơn hàng mới.')` (đã tắt) |
| `.t4dd-top` | `Container(đệm dưới 16, gạch dưới)` `Row(crossAxisAlignment: end, spaceBetween)` khe 16: hero `Column(start)`: "Giá riêng" 12/18 w600 `textSecondary`; `Wrap(baseline)` khe 8: giá 28/40 mono w700 (`danger` khi dưới sàn) + "/ ĐV" 14 w500 `textSecondary` · `Flexible` who `Column(end)` khe 6: "SP · ĐV" 14/22 w600 canh phải + `PriceRuleStatusBadge` nhỏ |
| `.t4dd-h` | 12/18 w600 `textSecondary` `letterSpacing: .24`, khe dưới 4 |
| `.t4dd-kv` | hàng đệm dọc 8, gạch dưới (trừ cuối), `Row(spaceBetween)` khe 16: nhãn 14/22 w500 `textSecondary` · `Flexible` giá trị 14/22 canh phải: mặc định w600 `textPrimary`; `is-mono` mono w500; `is-plain` w500. "Giá niêm yết" (mono / "—"), "Giá sàn" `priceRuleFloorText(wide: true)` (tiền: mono; "Ẩn theo quyền" / "—": plain), "Chênh lệch" `signedDiff(price − list, list)` mono / "—"; "Từ ngày" mono, "Đến ngày" mono / "Không giới hạn" plain, "Nguồn tạo"; "Khách hàng", "Số điện thoại" (mono / "—"), "Sản phẩm", "Đơn vị bán"; "Thông tin tắt" như iPhone |
| `.t4dd-act` | hàng đệm dọc 10, gạch dưới, `Row(start)` khe 12: `VIconBox(icon: activityIcon, size: 28, iconSize: 14, tone: activityTone, isCircular: true)` · `Expanded(Column)`: `Row(spaceBetween)` khe 8 (nhãn 14/20 w600 · `formatDateTime` 13/20 `textMuted` tabular 1 dòng); "người · nguồn" 13/20 `textSecondary`; lề trên 2 `activitySummary ?? 'Giá áp dụng: …'` 13/20 `textPrimary` |
| `.t4dd-link` | `TextButton` cao 36 lề trên 4, "Xem tất cả lịch sử" 14 w600 `textBrand` + khe 4 + `VIcon(chevronRight, 16)`, `Key btn_price_rule_detail_history` (web chỉ một khoá này cho lối; nút chân dùng `Key btn_price_rule_detail_history_footer`) |
| `.t4dd-foot` / `.t4dd-btn` | chân của `PricingDialogFrame` (Q10); nút `VButton` cao 40, `leading` icon 18: "Lịch sử áp dụng & thay đổi" (secondary, `history`) · "Tắt giá riêng" (secondary, chữ + icon `danger` — **kiểm** `VButton(variant: secondary, tone: VComponentTone.danger)` vẽ viền xám chữ đỏ; không thì `tertiary` + tone danger) · "Bật lại giá riêng" (secondary, `power`) · "Sửa giá riêng" (primary, `edit`) |
| `.t4dd-center` / `.t4dd-skel` | Q11 |
| `.t4dsd` | hộp tắt web: `Material(bo sheet, nền surface, bóng như frame)` đệm 24/24/20, `Row(start)` khe 16: ô 44 tròn `dangerBg` + `VIcon(warning, 22, danger)` · `Expanded(Column(start) khe 12)`: "Tắt giá riêng?" 18/26 w700 `Semantics(header)`; câu 14/22 w500 `textSecondary` (CSS `margin-top: -8px` ⇒ khe giữa tiêu đề và câu là 4, các hàng khác khe 12: dựng `Column` không dùng khe chung, tự đặt `SizedBox` 4 / 12); thẻ tóm tắt `Container(đệm 12/14, viền, bo card, nền neutral50)` `Row(spaceBetween)` khe 12: `Flexible(Column: tên 14/22 w600, "SP · ĐV" 13/20 textSecondary)` · "105.000đ / Hộp" mono 14 w700 1 dòng; `VField(VFieldLabel('Lý do tắt (không bắt buộc)'), VTextArea(maxLines 2, Key input_price_rule_disable_reason))`; lề trên 4 `Row(end)` khe 8: `VButton('Giữ giá riêng', secondary, h40, Key btn_price_rule_disable_cancel)`, `VButton('Tắt giá riêng' / 'Đang tắt...', primary, tone danger, h40, Key btn_price_rule_disable_confirm)`. `Semantics(scopesRoute, namesRoute, label: 'Tắt giá riêng')`, `Key price_rule_disable_dialog` |
| `.t4rsd` | hộp bật lại web, khung như `.t4dsd`: ô 44 tròn `successBg` + `VIcon(success, 22, primary)` (bị chặn / lỗi: `dangerBg` + `warning` / `error` `danger`); tiêu đề; câu; thẻ `Container(đệm 12/14, viền, bo card, nền neutral50)` `Column` khe 8: tên + "SP · ĐV"; `Container(gạch trên, đệm trên 8)` `Row` 2 `Expanded` khe 12: nhãn 12/18 w600 `textMuted` + giá trị mono 14/22 w600 ("Không giới hạn" chữ thường); ghi chú `Container(đệm 10/12, bo input)`: bình thường nền `neutral50`, chữ 13/20 `textSecondary` `Text.rich("Lưu ý." w600 textPrimary + " Bật lại giá riêng này sẽ tự động ghi đè (xoá) giá riêng trùng (nếu có).")`; dưới sàn nền `warningBg`, chữ `textPrimary`, "Giá dưới giá sàn." w600 `warning` + câu, rồi `VCheckbox('Tôi xác nhận bật lại giá dưới giá sàn', Key chk_price_rule_reenable_ack)`; chân `Row(end)` khe 8 lề trên 4. Đang kiểm tra: icon `success` + khung xương 26 (60 %) / 18 (90 %) / 104 bo 12 / 40 bo 8, khe 12. Lỗi: icon `error` danger + "Không thể kiểm tra" + câu lỗi + "Giữ đã tắt \| Thử lại". `Key price_rule_reenable_dialog` |
| sheet tắt / bật lại iPhone | thân cũ giữ hình (Q16, Q17), chuyển vào hai lời nhắc |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| `_BottomBar` + `PriceRuleActionSheet` | Nút "Thao tác" → `refreshDetailForActions` → sheet theo `availableActions` (Sửa / Tắt / Bật lại / Lịch sử) | Nút hiện sẵn theo `availableActions` (Q8, Q10) — **đổi có chủ đích** (chốt 2026-12-01 / 12-04). Bản mới nhất lấy bằng `refresh` khi lỗi `STATE_CHANGED` (Q5e) | `t93_action_sheet_available_actions` → Task 7 `actions follow availableActions` (mỗi tổ hợp: nút có / không) |
| `onEdit` của sheet | `push('/pricing/id/edit', extra: rule)` → có kết quả → `loadDetail` | `_openEdit` → `refresh()` (Q19) | Task 0 `t0_edit_return_reloads` |
| `PriceRuleDetailContent` / `…DetailRows` | Thẻ + hàng icon | Narrow / Wide | `b3_disabled_info_rows`, `b3_source_labels`, `h6_disabled_by_name`, `h7_migration_label` → chép kỳ vọng chữ sang Task 4 / 5 (cả hai khổ) |
| `PriceRuleDisableSheet` | Lý do `trim` rỗng → `null`; "Đang tắt..."; xong đóng + toast; lỗi toast, sheet còn | `PriceRuleDisablePrompt` (Q16); lỗi → đóng + toast (**đổi có chủ đích**) | `wgt_e02_u07_fr01_01` → Task 6; Task 0 `t0_disable_payload` |
| `PriceRuleReenableSheet` | precheck → token; ack chỉ khi cảnh báo sàn; `acknowledgeOverwrite: true`; bị chặn chỉ "Giữ đã tắt" | `PriceRuleReenablePrompt` (Q17); bị chặn vì hết hiệu lực có "Sửa giá riêng" | `wgt_e02_u08_fr01_01`, `h9_reenable_overwrite_text`, `t93_reenable_below_floor_checkbox` → Task 6; Task 0 `t0_reenable_payload` |
| `PriceRuleDetailLoaded.props` | so theo id / version / số mục | so đủ (Q4) | Task 2 `history refresh after disable emits` |
| `_fetchDetail` | luôn gọi `getHistory`, lỗi nuốt thành rỗng | chỉ khi có `history`; lỗi → `recentFailed` (Q5c) | `detail_shows_rule_when_history_fails` sửa kỳ vọng: `recentFailed == true` |
| e2e `list opens detail with Thao tác CTA` | thấy "Thao tác" | thấy `Key btn_price_rule_detail_edit` | sửa tên + kỳ vọng, comment `// T4-F5 Q8` |
| `wgt_e02_u03_fr01_01 — chi tiết + CTA Thao tác primary` | như trên | như trên | sửa kỳ vọng |
| e2e lifecycle (tắt / bật lại qua cubit) | đọc cubit qua `wgt_e02_u03_fr01_01` | giữ khoá (Q7) | không đổi, phải xanh |

## Review Focus

1. **Hộp chi tiết còn thấy khi mở hộp tắt / bật lại** (Q6 → F3 Q31), và vẫn ẩn khi form sửa / lịch sử đè lên. Test Task 7 `web disable over detail`.
2. **Bản cũ:** mở chi tiết, máy chủ đổi version (fake), bấm "Tắt giá riêng" → toast "Dữ liệu đã thay đổi…", chi tiết tự tải lại (không khung xương), bấm lại thì tắt được. Test Task 2 `state changed refreshes`, Task 7 `stale version then retry succeeds`.
3. **Ngay sau khi tắt:** "Người tắt" có tên, "Lịch sử gần đây" mục đầu là "Tắt giá riêng", mốc "Hôm nay" vẫn theo ngày máy chủ. Test Task 2 `history refresh after disable emits`, Task 7 `after disable shows disabled info`.
4. **Không có quyền xem lịch sử:** không gọi `getHistory`, không nhóm, không lối (cả hai khổ). Test Task 2 `no history permission skips call`, Task 4 / 5.
5. **Đang gửi không đóng được:** chạm nền / Esc / × / Back khi "Đang tắt..." → còn hộp, kết quả vẫn về. Test Task 6 `cannot dismiss while submitting`.
6. **Mốc "Hôm nay":** chưa hiệu lực → 0, nhãn sát trái; hết hiệu lực → 100, nhãn sát phải; 3 % → nhãn không lòi; không giới hạn → thanh mờ dần. Test Task 2 `today position` + Task 4 `today label stays inside`.
7. **320 × 568, chữ 1.3:** ba ô giá không tràn ("1.150.000đ" có …). Test Task 4 `narrow fits small screen`.

---

### Task 0: Chuẩn bị + test giữ hành vi

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f5_behavior_preservation_test.dart`

- [ ] **Step 1: Kiểm phụ thuộc** — T4-F3 "Làm ✅". Phải có: `_CoverAware` theo `secondaryAnimation` (F3 Q31); route `:ruleId` trong `PricingSubroutePage(760, .92, hideWhenCovered)`; `PricingDialogFrame`; `signedDiff`; `priceRuleToday`; `priceRuleStatusLook` (F1). Thiếu → dừng, báo người dùng.
- [ ] **Step 2: Viết test chạy trên code hiện tại** (qua `buildPricingRouter` của `pricing_e2e_harness.dart` + `fake_customer_price_rule_repository.dart`; 390 × 844, đi qua nút "Thao tác" cũ). Tìm theo `Key` / chữ ổn định để sau Task 7 chỉ đổi **cách mở** (Thao tác → nút hiện sẵn), không đổi kỳ vọng:

```dart
testWidgets('t0_disable_payload', …)        // tắt với lý do '  Khách ngưng  ' → disable(expectedVersion: rule.version, reason: 'Khách ngưng'); lý do rỗng → reason null
testWidgets('t0_reenable_payload', …)       // precheck trả token 'tk', ruleVersion 8, outcome valid → reenable(expectedVersion 8, precheckToken 'tk', acknowledgeFloorWarning false, acknowledgeOverwrite true)
testWidgets('t0_reenable_floor_ack', …)     // outcome warning + below_floor_price → nút mờ tới khi tích; gửi acknowledgeFloorWarning true
testWidgets('t0_reenable_blocked_text', …)  // blocked + effective_period_expired → 'Không thể bật lại' + 'Giá riêng đã hết hiệu lực, không thể bật lại.'
testWidgets('t0_edit_return_reloads', …)    // mở sửa, pop(rule) → getDetail được gọi thêm 1 lần
testWidgets('t0_detail_states_text', …)     // NOT_FOUND 'Không tìm thấy' + 'Mức giá riêng này không tồn tại hoặc đã bị xóa.'; NO_PERMISSION 'Không có quyền truy cập'; disabled: 'Người tắt' + tên, 'Lý do' 'Không có' khi rỗng; nguồn migration 'Hệ thống'
```

- [ ] **Step 3: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f5_behavior_preservation_test.dart`. Ghi số ca vào Kết quả.

### Task 1: Máy chủ + DTO `serverToday`

**Files:**
- Modify: `supabase/migrations/20260725011_pricing_remembered_price_from_order_s9.sql` (wrapper `get_customer_price_rule_detail`, Q1)
- Modify: `supabase/tests/pricing_th04.sql` (thêm "Ca 13 — ngày máy chủ" trước `raise notice 'pricing_th04: OK'`)
- Modify: `apps/erp/lib/features/pricing/data/models/customer_price_rule.dart`, `data/mappers/customer_price_rule_json.dart` (Q2)
- Modify: `test/features/pricing/support/fake_pricing_backend.dart`, `support/pricing_detail_dto_builder.dart` (trả / dựng `server_today`)
- Test: Modify `test/features/pricing/data/customer_price_rule_repository_test.dart`; grep `pricing_sql_contract_test.dart`, `pricing_parity_expectations.dart`, `pricing_rpc_parity_test.dart` tìm chỗ ghim tập khoá của chi tiết → thêm `server_today` (comment `// T4-F5 Q1`)

**Interfaces:**
- Produces: `CustomerPriceRuleDetailDto.serverToday` (`DateTime?`).

- [ ] **Step 1: Ca SQL (đỏ)** — dùng giá riêng seed của tệp: `get_customer_price_rule_detail(...) ->> 'server_today'` = `((now() at time zone 'Asia/Ho_Chi_Minh')::date)::text`; sai → `raise exception 'FAIL: Ca 13 server_today'`.
- [ ] **Step 2: Sửa wrapper** (Q1); header file không đổi.
- [ ] **Step 3: Test Dart (đỏ)**

```dart
test('detail parses server_today', …)         // '2026-12-04' → DateTime.utc(2026, 12, 4)
test('detail without server_today is null', …) // thiếu khoá / 'abc' / 123 → serverToday null, không ném
```

- [ ] **Step 4: Cài đặt** DTO + parser + fake; `grep -rn "CustomerPriceRuleDetailDto(" apps/erp/lib apps/erp/test` → thêm tham số có tên (mặc định `null`) ở mọi chỗ dựng.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/data/ && dart analyze lib/features/pricing test/features/pricing`
- [ ] **Step 6: Người dùng chạy** `tools/db_check.sh pricing` → `pricing_th04: OK` (ghi ở Kiểm tay; sửa migration đã áp ⇒ Dev cần `supabase db reset --linked` hoặc chạy lại thân hàm — hỏi trước).

### Task 2: Logic — trạng thái, cubit, hàm thuần

**Files:**
- Modify: `logic/price_rule_detail_state.dart` (Q4), `logic/price_rule_detail_cubit.dart` (Q5)
- Create: `logic/price_rule_detail_view.dart` (Q14)
- Test: Modify `test/features/pricing/logic/price_rule_detail_cubit_test.dart`; Create `test/features/pricing/logic/price_rule_detail_view_test.dart`

**Interfaces:**
- Produces: `PriceRuleDetailLoaded.recentFailed`; `PriceRuleDetailCubit.refresh()`; mọi hàm Q14.

- [ ] **Step 1: Test (đỏ)**

```dart
// price_rule_detail_cubit_test.dart
test('no history permission skips call', …)         // availableActions không có 'history' → getHistory 0 lần; recentActivities rỗng, recentFailed false
test('history failure sets recentFailed', …)        // có 'history', getHistory ném → Loaded, recentFailed true (sửa ca detail_shows_rule_when_history_fails)
test('history refresh after disable emits', …)      // trước: 3 mục; disable ok → getDetail gọi lại, getHistory trả 3 mục MỚI (mục đầu disabled) → state cuối có mục đầu disabled
test('refresh keeps content on error', …)           // refresh(): getDetail ném SYSTEM_ERROR → state vẫn Loaded cũ, không phát Loading
test('refresh not found', …)                        // refresh(): NOT_FOUND → NotFound
test('state changed refreshes', …)                  // disable ném STATE_CHANGED → actionErrorMessage 'Dữ liệu đã thay đổi. Vui lòng tải lại và thử lại.'; getDetail gọi thêm 1 lần; state cuối Loaded với version mới của fake
test('precheck state changed refreshes', …)         // precheckReenable ném STATE_CHANGED → null + getDetail gọi thêm
test('disable_error_restores_previous_and_sets_message', …) // giữ ca cũ
test('reenable_passes_acknowledge_overwrite', …)    // giữ ca cũ

// price_rule_detail_view_test.dart
test('today position', …)  // today 04/12/2026: from 05/12/2026 → 0; from 01/03 to 30/09/2026 → 100; from 01/07/2026 không đến ngày → 67 (end = t0 + max(30, (t0−f)/2)); from 01/12/2026 to 31/03/2027 → 3; ca nửa .5 làm tròn lên
test('percent vs list', …) // 105000/125000 → '−16,0%'; 130000/125000 → '+4,0%'; 125000/125000 → '0,0%'; list null / 0 → null
test('issue text', …)      // đủ 6 mã (câu Q14); 'xyz' → 'Thông tin tham chiếu cần kiểm tra lại'
test('review issues', …)   // dưới sàn + product_unit_reference_inactive → 2 câu theo thứ tự; needsReview không mã + không dưới sàn → showsReview false
test('floor text', …)      // hidden → 'Ẩn' / 'Ẩn theo quyền' (money false); null → '—'; 98000 → '98.000đ' money true
test('recent line', …)     // updated 110000→105000 → '110.000đ → 105.000đ'; disabled reason 'Khách tạm ngưng nhập hàng' → lý do; reenabled giá 110000 → 'Giá 110.000đ'; không gì → ''
test('reenable offers edit', …) // blocked + effective_period_expired + edit → true; thiếu edit → false; blocked customer_reference_invalid → false; outcome valid → false
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/logic/price_rule_detail_cubit_test.dart test/features/pricing/logic/price_rule_detail_view_test.dart`
- [ ] **Step 3: Cài đặt** Q4, Q5, Q14. Grep `PriceRuleDetailActionSuccess\|refreshDetailForActions` → chỉ còn trong file sẽ xoá ở Task 7; tạm sửa `pricing_detail_page.dart` cho biên dịch (bỏ nhánh `ActionSuccess`).
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 3: Kiểm `PricingSubroutePage` (T4-F3 Q31)

**Files:** không sửa (đã làm ở T4-F3 Task 3).

- [ ] **Step 1:** `cd apps/erp && flutter test test/features/pricing/presentation/routing/pricing_subroute_page_test.dart` → ba ca Q31 của F3 xanh. Thiếu → dừng, báo người dùng (F3 chưa làm Q31).

### Task 4: iPhone — `PriceRuleDetailNarrow` + thanh hiệu lực

**Files:**
- Create: `presentation/widgets/detail/price_rule_detail_narrow.dart`, `presentation/widgets/detail/price_rule_effective_timeline.dart`, `presentation/widgets/detail/price_rule_status_pill.dart`
- Test: Create `test/features/pricing/presentation/widgets/detail/price_rule_detail_narrow_test.dart`

**Interfaces:**
- Produces: `PriceRuleDetailNarrow({required PriceRuleDetailState state, required VoidCallback onBack, onRetry, onEdit, onHistory, onDisable, onReenable})`; `PriceRuleEffectiveTimeline` (Q15); `PriceRuleStatusPill(status)` (Q13).

- [ ] **Step 1: Test (đỏ)** — 390 × 844, dữ liệu mẫu `data.js` (DTO dựng qua `pricing_detail_dto_builder.dart`, `serverToday` 04/12/2026):

```dart
testWidgets('applying layout', …)          // 'Giá riêng' thanh; 'Sửa'; pill 'Đang áp dụng'; 'Tạo thủ công'; tên; 'Amoxicillin 500mg · Hộp'; '0283 812 4567'; ô '105.000đ', '125.000đ' + '−16,0%', '98.000đ'; 'Hiệu lực' 'Từ' '01/07/2026' 'Không giới hạn'; 3 dòng lịch sử; 'Xem tất cả lịch sử'; 'Nâng cao' gập (không thấy 'Tắt giá riêng')
testWidgets('advanced opens disable', …)   // chạm btn_price_rule_detail_advanced → 'Tắt giá riêng' + câu phụ; chạm → onDisable 1 lần
testWidgets('disabled shows info and footer', …) // 'Thông tin tắt' 'Trần Minh Đức' '02/09/2026 16:40' 'Khách tạm ngưng nhập hàng'; chân btn_price_rule_reenable; không có 'Nâng cao'; 'Sửa' có
testWidgets('disabled no reason', …)       // 'Người tắt' '—', 'Lý do' 'Không có'
testWidgets('below floor and review', …)   // khối 'Cần kiểm tra' + 'Giá riêng đang thấp hơn giá sàn hiện tại'; giá màu danger; needsReview mã product_unit_reference_inactive → câu tiếng Việt, không có chữ 'product_unit'
testWidgets('floor hidden vs missing', …)  // hidden → 'Ẩn'; thiếu → '—' (không 'Ẩn theo quyền')
testWidgets('actions follow availableActions', …) // [] → không 'Sửa', không 'Nâng cao', không chân, không nhóm 'Lịch sử gần đây'; ['history'] → có nhóm + lối
testWidgets('recent empty and failed', …)  // rỗng → 'Chưa có hoạt động nào.'; recentFailed → 'Không tải được lịch sử gần đây.' + lối vẫn có
testWidgets('states', …)                   // loading → price_rule_detail_skeleton, không 'Sửa'; not-found → 'Về danh sách' → onBack; no-permission; error 'Thử lại' → onRetry
testWidgets('today label stays inside', …) // vị trí 3 % và 100 %: Rect của nhãn 'Hôm nay' nằm trong Rect thanh (±1)
testWidgets('narrow fits small screen', …) // 320×568 textScaler 1.3, giá 1150000 → takeException null
testWidgets('b3/h6/h7 ported', …)          // nguồn 'Nhập Excel', 'Hệ thống'; disabledByName null → '—'
```

- [ ] **Step 2: Chạy đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/detail/price_rule_detail_narrow_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → iPhone", bảng ánh xạ, Q8, Q9, Q11, Q13–Q15.
- [ ] **Step 4: Chạy xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 5: Web — `PriceRuleDetailWide`

**Files:**
- Create: `presentation/widgets/detail/price_rule_detail_wide.dart`
- Modify (nếu cần, Q10): `presentation/widgets/form/pricing_dialog_frame.dart`
- Test: Create `test/features/pricing/presentation/widgets/detail/price_rule_detail_wide_test.dart`

- [ ] **Step 1: Test (đỏ)** — trong `PricingSubrouteScope(isDialog: true)` + `ConstrainedBox(maxWidth 760)`, 1280 × 800:

```dart
testWidgets('applying layout', …)       // tiêu đề 'Chi tiết giá riêng' + phụ đề tên khách; '105.000đ' + '/ Hộp'; 'Amoxicillin 500mg · Hộp' + badge; 'Thông tin giá', 'Hiệu lực & nguồn', 'Thông tin áp dụng', 'Lịch sử gần đây'; 'Chênh lệch' '−20.000đ (−16,0%)'; lịch sử '05/10/2026 10:21', 'Nguyễn Thị Lan · Tạo thủ công', 'Giá đổi từ 110.000đ → 105.000đ'
testWidgets('footer by actions', …)     // [edit, disable, history] → 'Lịch sử áp dụng & thay đổi' trái, 'Tắt giá riêng', 'Sửa giá riêng' phải (x của 'Lịch sử…' < x Spacer < 'Tắt'); disabled [edit, reenable, history] → 'Bật lại giá riêng' + 'Sửa giá riêng'; [] → không chân
testWidgets('disabled banner and info', …) // VBanner 'Giá riêng đã tắt'; hàng 'Thông tin tắt'
testWidgets('floor texts', …)           // hidden 'Ẩn theo quyền'; thiếu '—'
testWidgets('no history permission', …) // không 'Lịch sử gần đây', không lối, không nút chân trái
testWidgets('states centered', …)       // loading skeleton không phụ đề, không chân; not-found không nút; error 'Thử lại' → onRetry
testWidgets('close calls onBack', …)    // × → onBack
testWidgets('fits 840 and text 1.3', …) // không tràn
```

- [ ] **Step 2: Chạy đỏ → cài đặt** (Code web, bảng ánh xạ, Q10–Q14) **→ chạy xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/detail/price_rule_detail_wide_test.dart` + test của `PricingDialogFrame` (F3) nếu đã sửa frame.

### Task 6: Lời nhắc tắt / bật lại + dispatcher

**Files:**
- Create: `presentation/widgets/detail/price_rule_disable_prompt.dart` (Q16), `price_rule_reenable_prompt.dart` (Q17), `price_rule_detail_prompts.dart` (Q18)
- Test: Create `test/features/pricing/presentation/widgets/detail/price_rule_detail_prompts_test.dart`

- [ ] **Step 1: Test (đỏ)** — cubit thật trên fake repository; 390 (sheet) và 1280 (hộp):

```dart
testWidgets('narrow opens sheets, wide opens dialogs', …) // isDialog false → sheet title 'Tắt giá riêng' + Key wgt_e02_u07_fr01_01; true → Key price_rule_disable_dialog rộng 480 ±1, cùng wgt_e02_u07_fr01_01
testWidgets('disable texts kept', …)       // 'Tắt giá riêng?', câu, '105.000đ / Hộp', 'Lý do tắt (không bắt buộc)', 'Giữ giá riêng', 'Tắt giá riêng' (ca wgt_e02_u07 cũ)
testWidgets('disable reason capped 500', …) // nhập 600 ký tự → controller 500
testWidgets('disable done / failed / cancel', …) // ok → done; fake ném → failed (hộp đã đóng); 'Giữ giá riêng' → cancelled
testWidgets('cannot dismiss while submitting', …) // fake disable chờ Completer; chạm nền / Esc (web) / maybePop → hộp còn, nhãn 'Đang tắt...'; complete → done
testWidgets('reenable loading, error retry', …) // khung xương; lỗi → 'Không thể kiểm tra' + 'Thử lại' gọi lại precheck
testWidgets('reenable ok note', …)         // iPhone VBanner 'Lưu ý' ... '(xoá)'; web ghi chú 'Lưu ý.' cùng câu (ca h9 cũ)
testWidgets('reenable below floor ack', …) // nút confirm mờ tới khi tích chk_price_rule_reenable_ack (ca t93 cũ); gửi ack true
testWidgets('reenable blocked expired offers edit', …) // 'Không thể bật lại' + câu hết hiệu lực; btn_price_rule_reenable_edit → edit
testWidgets('reenable blocked other no edit', …)       // customer_reference_invalid → chỉ 'Giữ đã tắt'
```

- [ ] **Step 2: Chạy đỏ → cài đặt → chạy xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/detail/price_rule_detail_prompts_test.dart`

### Task 7: Trang chi tiết nối lại, xoá cũ, sửa test cũ

**Files:**
- Modify: `presentation/pages/pricing_detail_page.dart` (Q7, Q18–Q20)
- Delete: Q21; sửa `lib/features/pricing/presentation.dart`
- Modify (đổi có chủ đích, Bảng "Đang làm gì"): `test/features/pricing/presentation/pages/pricing_pages_test.dart` (nhóm `wgt_e02_u03`, `u07`, `u08`, ActionSheet), `pricing_list_detail_choose_e2e_test.dart`, `test/features/pricing/presentation/widgets/price_rule_detail_content_test.dart` (xoá — đã chép ở Task 4 / 5), `t4f5_behavior_preservation_test.dart` (chỉ đổi cách mở)
- Test: Create `test/features/pricing/presentation/pages/pricing_detail_page_test.dart`

- [ ] **Step 1: Test (đỏ)** — router thật (`buildPricingRouter`), fake repository:

```dart
testWidgets('iPhone disable flow', …)          // /pricing/r1 390 → Nâng cao → Tắt → sheet → nhập lý do → Tắt → toast 'Giá riêng sẽ không áp dụng cho đơn hàng mới.' nằm TRÊN chân 'Bật lại' (bottom toast < top chân); chân 'Bật lại giá riêng' xuất hiện
testWidgets('web disable over detail', …)      // 1280 → btn_price_rule_disable → hộp 480; hộp chi tiết vẫn paint phía sau (Q6); xong → hộp đóng, chi tiết có VBanner 'Giá riêng đã tắt'
testWidgets('after disable shows disabled info', …) // 'Người tắt' có tên; lịch sử mục đầu 'Tắt giá riêng'
testWidgets('stale version then retry succeeds', …) // fake disable lần 1 STATE_CHANGED → toast 'Dữ liệu đã thay đổi…'; không thấy skeleton; lần 2 gửi version mới → ok
testWidgets('reenable blocked edit opens form', …)  // blocked expired → 'Sửa giá riêng' → uri '/pricing/r1/edit', form có dữ liệu (extra)
testWidgets('edit return refreshes silently', …)    // 'Sửa' → form → pop(rule) → getDetail thêm 1 lần, không skeleton
testWidgets('history link opens history', …)        // uri '/pricing/r1/history'
testWidgets('back and close', …)                    // 390 ← → '/pricing'; mở thẳng /pricing/r1 rồi ← → '/pricing'; 1280 × → '/pricing', bảng còn
testWidgets('actions follow availableActions', …)   // (thay t93) bảng tổ hợp × hai khổ
testWidgets('resize keeps state', …)                // 1280 → 390 khi đang xem: cubit giữ (getDetail không gọi lại), thân đổi Narrow
```

- [ ] **Step 2: Chạy đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/pages/pricing_detail_page_test.dart`
- [ ] **Step 3: Cài đặt** trang; xoá Q21 (grep `PriceRuleActionSheet\|PriceRuleDetailContent\|PriceRuleIconDetailRow\|PriceRuleDetailSectionCard\|PriceRuleRecentHistoryItem\|PriceRuleDisableSheet\|PriceRuleReenableSheet\|PriceRuleReviewBanner\|PriceRuleBanner\b\|refreshDetailForActions\|PriceRuleDetailActionSuccess` trong `apps/erp/lib` + `apps/erp/test` → không còn).
- [ ] **Step 4: Sửa ca cũ đổi có chủ đích**, mỗi chỗ comment `// T4-F5 Q<n>`; `t4f5_behavior_preservation_test.dart` chỉ đổi cách mở, **giữ** kỳ vọng tham số.
- [ ] **Step 5: Chạy xanh** — `cd apps/erp && flutter test test/features/pricing/ && dart analyze lib test && dart run tool/check_feature_imports.dart`

### Task 8: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f5_detail_golden_test.dart`
- Modify: `docs/requirements/TH-04-chinh-sach-gia.md` (Q23); `specs/themes/theme-04/03.design/prototype/html/README.md` (điểm 46–64: ghi "đã sửa T4-F5" cho 47–51, 54–56, 59, 61; "giữ" cho 52, 57, 58, 60, 62–64); `docs/refactor/PLAN.md` (cột "Plan chuyển Flutter" dòng Theme 4: T4-F5 `📝` → `✅` khi xong — chỉ dấu + link); `docs/refactor/CHECKLIST.md` (PR-08 cột "Mới")

**Interfaces:**
- Consumes: khuôn golden `t4f1_list_golden_test.dart` (font, `RepaintBoundary`, ghi `${repoRoot()}/docs/refactor/plans/T4/img/T4-F5/flutter-<ca>-<rộng>.png`).

- [ ] **Step 1: Golden** 27 ca × 390 / 1280 ở mục Ảnh + ảnh thêm, dựng theo "Cách dựng ca ở golden".
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f5_detail_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px trừ lệch có chủ đích; lệch chấp nhận ghi ở Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/pricing && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng PASS (trừ lỗi có sẵn ở `TEST-BASELINE.md`), không info / warning mới ở `features/pricing`.
- [ ] **Step 5: Tài liệu** (Files ở trên); liệt kê file đã tạo / sửa / xoá ở Kết quả.

## Kiểm tay (người dùng)

- [ ] DB: `tools/db_check.sh pricing` → OK (có Ca 13). Dev: `supabase db reset --linked` hoặc chạy lại hàm chỉ khi người dùng đồng ý. Chưa áp thì app vẫn chạy, mốc "Hôm nay" theo máy.
- [ ] iPhone: mở một giá riêng → ba ô giá, thanh hiệu lực có "Hôm nay" đúng ngày; "Nâng cao" → "Tắt giá riêng" → nhập lý do → toast nổi trên nút "Bật lại giá riêng"; "Thông tin tắt" có tên mình; lịch sử gần đây có dòng "Tắt giá riêng".
- [ ] iPhone: "Bật lại giá riêng" → sheet kiểm tra → bật lại. Giá riêng đã hết hạn rồi tắt → "Không thể bật lại" + "Sửa giá riêng" → form sửa, kéo "Đến ngày" → lưu → bật lại được (TH-04 US-03.3 AC-01).
- [ ] Web 1280: chạm dòng bảng → hộp 760, dòng tô xanh; nút ở chân đúng trạng thái; "Tắt giá riêng" → hộp 480, hộp chi tiết vẫn thấy phía sau; Esc khi "Đang tắt..." không đóng.
- [ ] Web: hai tab cùng mở một giá riêng; tab 1 sửa giá, tab 2 bấm "Tắt" → toast "Dữ liệu đã thay đổi…", chi tiết tự cập nhật, bấm lại thì tắt được.
- [ ] Tài khoản không có quyền xem lịch sử → không có nhóm "Lịch sử gần đây" / nút lịch sử.
- [ ] Đổi đồng hồ máy lùi 1 ngày → mốc "Hôm nay" vẫn theo máy chủ.
- [ ] CHECKLIST PR-08 cột "Mới".

## Rủi ro / lưu ý

- Q6 đã chuyển sang T4-F3 Q31; F5 chỉ kiểm lại (Task 3).
- `derived_status` vẫn tính theo `p_business_date` app gửi (ngày máy), mốc "Hôm nay" theo `server_today`. Đồng hồ máy lệch một ngày thì badge và mốc có thể khác nhau trong ngày đó. Chấp nhận (không đổi chữ ký RPC).
- `_customer_price_rule_result` (kết quả tắt / bật lại) tính trạng thái bằng `current_date` của máy chủ (UTC). Q5d tải lại chi tiết ngay sau đó nên màn không giữ kết quả này.
- `showVBottomSheet` có thể cho vuốt xuống đóng sheet bỏ qua `PopScope` khi đang gửi. Kết quả vẫn về cubit (trạng thái đúng), chỉ mất toast. Kiểm ở Task 6; nếu xảy ra thì ghi ở Kết quả, không sửa DS.
- Kéo cửa sổ qua 840 khi hộp tắt / bật lại đang mở: lời nhắc là route, giữ tới khi đóng (như T4-F2 Q12).
- Icon (grep `v_icons.dart` 2026-12-10): có `arrowBack`, `edit`, `power`, `powerOff`, `history`, `phone`, `chevronDown`, `chevronRight`, `warning`, `success`, `error`, `lock`, `search`, `close`, `addCircle`, `delete`.

## Kết quả

<!-- Phiên code ghi: số ca Task 0, file đã tạo / sửa / xoá, khác plan, lệch ảnh chấp nhận, lệnh kiểm + kết quả -->

## Review

<!-- Claude ghi sau khi người dùng code xong -->
