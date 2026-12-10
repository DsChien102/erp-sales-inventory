# T4-F6 Lịch sử giá riêng (PR-10) — Implementation Plan

> Phase: 10-8 (Theme 4 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-10, kể cả các mục "mặc định Claude chọn") | Làm ⬜ | Review ⬜
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 4 (TH-04)" (kể cả "Rà luồng 2026-12-06"); TH-04 US-05.1…05.3, BR-36…39, mục 5.6; README prototype điểm 65–80.
> **Phụ thuộc:** T4-F1 (`PricingSubroutePage` / `PricingSubrouteScope`), T4-F2 (`PricingSegmentedChoice` wide — F2 Q10; mẫu `MenuAnchor` của bảng nổi — F2 Q8), T4-F3 (route `history` ở root navigator trong `PricingSubroutePage(maxWidth: 1080, maxHeightFactor: 0.92)` — F3 Q2c; `PricingDialogFrame` — F3 Q15), T4-F5 (`priceRuleRecentLine` ở `logic/price_rule_detail_view.dart` — F5 Q14; chấm hoạt động `.t4md-hdot` của `PriceRuleDetailNarrow`; F5 giữ `PriceRuleHistoryShared` — F5 Q21; lối `btn_price_rule_detail_history` → `/pricing/:id/history` — F5 Q19).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** PR-10 có bố cục iPhone theo `history.js` (chốt 2026-12-04): thanh "← Lịch sử · 🔍 · lọc", tên khách + SP · ĐV một lần, nút chuyển "Tất cả | Đổi giá | Bật / tắt" có số, dòng gom theo tháng. Bố cục web theo `history-web.js` (chốt 2026-12-01, rà luồng 2026-12-06): hộp 1080 trên bảng, bảng 6 cột, bảng nổi lọc 640, không sheet "Chi tiết hoạt động". Cả hai khổ bỏ lọc theo người thực hiện. Lọc, tìm, đảo thứ tự và số đếm đúng cả khi lịch sử dài hơn một trang.

**Architecture:** `PricingHistoryPage` giữ `PriceRuleHistoryCubit`, ô tìm (`TextEditingController`) và điều hướng. Trang chọn thân `PriceRuleHistoryNarrow` (← `history.js`) hoặc `PriceRuleHistoryWide` (← `history-web.js`) theo `PricingSubrouteScope.isDialog`. Cubit tải chi tiết + **toàn bộ** lịch sử (lặp trang tới hết, có trần), giữ bộ lọc trong state. Lọc, tìm, đếm, gom tháng là hàm thuần ở `logic/price_rule_history_view.dart`, nên đổi khổ không mất bộ lọc và hai khổ ra cùng kết quả. **Không đổi máy chủ.**

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0.

**Spec:** thiết kế "Theme 4 về Flutter" duyệt trong chat 2026-12-10 (chép ở T4-F1 mục "Thiết kế đã duyệt"): lịch sử web là hộp 1080 giữ route `/pricing/:id/history`, F6 = PR-10. **Người dùng chốt 2026-12-10 khi viết plan này:** (1) bỏ "F6 số đếm nút chuyển lịch sử" từ máy chủ, thay bằng tải hết lịch sử rồi đếm ở app (Q1); (2) sheet "Chi tiết hoạt động" ẩn phần không có dữ liệu (Q11). Nguồn hình:
- `specs/themes/theme-04/03.design/prototype/html/app/history.js` (iPhone + sheet lọc + sheet hoạt động)
- `app/history-web.js` (toàn bộ, gồm sửa rà luồng 2026-12-06 chưa commit)
- `styles/t4.css:1076-1116` (iPhone), `:751-797` (web), `:519-533` (bảng nổi), cùng các khối dùng chung ghi ở mục Code.

## Global Constraints

- Như T4-F1 Global Constraints:
  - chữ, câu lỗi, RPC (tên + tham số), `Key` đang có giữ nguyên, trừ điều ghi ở Quyết định;
  - màu `context.vColors` / `VColors.*`; số không có token ghi kèm `// t4.css:<dòng>`;
  - không sửa `c45_design_system`; không import `presentation/` / `logic/` của feature khác;
  - chỉ chạy test liệt kê ở từng task; `dart run tool/check_feature_imports.dart` không thêm vi phạm.
- **Không sửa migration, không lệnh DB.** `get_customer_price_rule_history(p_tenant_id, p_rule_id, p_cursor, p_limit)` giữ nguyên; app gọi `p_limit: 100` (tối đa máy chủ cho phép, `20260725012…sql:91`).
- Giờ hiển thị theo ICT: tiền `MoneyFormatter.format(amountMinor:, currencyCode:)` / `PriceRuleHistoryShared.formatMoney`; ngày giờ `PriceRuleHistoryShared.formatDateTime` (`dd/MM/yyyy HH:mm` qua `VDateTime.toIct`); ngày lịch `VDateTime.parseAndFormatCalendarDate`. Gom tháng và giờ dòng iPhone **cũng** qua `VDateTime.toIct`, không dùng giờ UTC.
- "Bây giờ" (lọc 7 / 30 / 90 ngày) **tiêm được**: cubit nhận `DateTime Function() now` (mặc định `DateTime.now`), hàm thuần nhận `now`. Test và golden không phụ thuộc đồng hồ máy.
- **Dữ liệu lịch sử thật** (đã đọc các hàm ghi mới nhất theo `REGISTRY.yaml` 2026-12-10):
  - `created` (`20260810001…sql:395-410`): `old_value = {status: 'none'}`, `new_value` có `rule_price_minor`, `effective_from`, `effective_to`.
  - `updated` (`20260810001…sql:660-680`): cả hai phía có `rule_price_minor`, `effective_from`, `effective_to`, `note`; mới có `reason`.
  - `disabled` (`20260725008…sql`): chỉ `status`, `version`, `disabled_*` — **không có giá, không có ngày**.
  - `reenabled` (`20260805002…sql:914-925`): chỉ `status`, `version`, `precheck_token` — **không có giá, không có ngày**.
  - `deleted` (`20260810001…sql:80-93`): `status`, `version`, `disabled_*`, `reason_code`, `replacement_*`.
  - Không hàm nào ghi `floor_price_diff_minor`; khoá sàn (`floor_price*`) không còn được ghi (chỉ dữ liệu cũ có).

  Dữ liệu mẫu ở test / golden dựng **theo đúng các dạng này**. `data.js` cho mọi dòng có giá và ngày; chỗ lệch ghi ở "Lệch có chủ đích".

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Tải hết lịch sử** (người dùng chốt 2026-12-10): `load()` gọi song song `getDetail(ruleId, businessDate: VDateTime.currentBusinessDate())` và chuỗi trang `getHistory(ruleId, cursor, limit: 100)` lặp tới khi `nextCursor == null` hoặc đã có **1.000** dòng (`kPriceRuleHistoryCap = 1000`, 10 lần gọi). Tới trần mà còn `nextCursor` → `truncated: true`. **Chặn vòng lặp:** trang rỗng hoặc `nextCursor` trùng cursor vừa gửi → dừng (không `truncated`). Sau **mỗi** `await` kiểm `if (isClosed) return;` (← giữa lúc tải sẽ đóng cubit). `checkHistoryPage` cho phép `limit` 1…100 (`logic/pricing_rules.dart:168`, đã đọc). Không còn "tải thêm" khi cuộn | Cũ lọc / tìm / đảo thứ tự / đếm trên trang đã tải (50 dòng) — sai khi dài hơn. BR-38 ghi lịch sử một giá riêng ngắn |
| Q2 | **Trạng thái** (`logic/price_rule_history_state.dart`, thay toàn bộ lớp cũ): `enum PriceRuleHistoryStatus { loading, loaded, noPermission, error }`; `final class PriceRuleHistoryState extends Equatable({required status, CustomerPriceRuleDetailDto? rule, List<CustomerPriceRuleActivityDto> items = const [], bool truncated = false, PriceRuleHistoryFilter filter = const PriceRuleHistoryFilter(), String? message})` + `copyWith`. `props => [status, rule, items, truncated, filter, message]` (DTO không có `==` ⇒ mỗi lần tải là đối tượng mới, mỗi lần đều phát). **Bỏ** `hasSensitivePermission` (luôn `true`, README 80) và `nextCursor` / `hasReachedMax` | Một state cho hai khổ |
| Q3 | **Bộ lọc** (`logic/price_rule_history_filter.dart`): `enum PriceRuleHistoryQuick { all, priceEdit, toggle }`; `enum PriceRuleHistoryType { all, created, updated, disabled, reenabled }` nhãn `'Tất cả' 'Tạo giá riêng' 'Sửa giá' 'Tắt' 'Bật lại'`; `enum PriceRuleHistoryTime { all, days7, days30, days90 }` nhãn `'Tất cả' '7 ngày gần đây' '30 ngày gần đây' '90 ngày gần đây'`, `int? days`. `final class PriceRuleHistoryFilter extends Equatable({quick = all, type = all, time = all, query = '', newestFirst = true})` + `copyWith`; `bool get isFiltered => type != all \|\| time != all`; `int get activeCount` (số trong `type`, `time` khác `all`). **Bỏ "Người thực hiện"** cả hai khổ (chốt 2026-12-01 web, 2026-12-04 iPhone) | Nhãn và giá trị một nơi |
| Q4 | **Hàm thuần** `logic/price_rule_history_view.dart` — Task 1: | Test được độc lập |
| | • `bool priceRuleHistoryMatchesQuick(CustomerPriceRuleActivityType t, PriceRuleHistoryQuick q)`: `priceEdit` = `created` \|\| `updated` (giữ hành vi cũ: "Sửa giá" gồm cả tạo); `toggle` = `disabled` \|\| `reenabled` | |
| | • `bool priceRuleHistoryMatchesType(t, PriceRuleHistoryType f)`: so đúng loại (`created` chỉ `created`…) — giữ hành vi cũ so nhãn ngắn | |
| | • `bool priceRuleHistoryMatchesQuery(CustomerPriceRuleActivityDto a, String q)`: `q.trim().toLowerCase()` rỗng → đúng; khớp **nhãn ngắn hoặc nhãn chi tiết** (`activityLabel` / `activityLabelDetail`) hoặc `actor.displayName`, đều `toLowerCase().contains`. **Sửa kèm** 🔧: cũ chỉ khớp nhãn ngắn, iPhone hiện nhãn chi tiết ⇒ gõ "tắt giá" (chữ đang thấy) không ra gì | |
| | • `List<CustomerPriceRuleActivityDto> priceRuleHistoryApply(List items, PriceRuleHistoryFilter f, {required DateTime now})` ← `filterActivities` (`history.js:15-28`): quick → type → thời gian (`createdAt.isAfter(now − days)`) → tìm; `newestFirst == false` → đảo. Máy chủ trả mới nhất trước | |
| | • `Map<PriceRuleHistoryQuick, int> priceRuleHistoryQuickCounts(items, f, {now})` ← `count(quick)` (`history.js:109`): mỗi nút đếm `priceRuleHistoryApply(items, f.copyWith(quick: k), now).length` — **có tính** loại, thời gian, từ khoá (như ảnh `search`: 2 · 0 · 2) | |
| | • `List<({String label, List<CustomerPriceRuleActivityDto> items})> priceRuleHistoryGroupByMonth(List items)` ← `groupByMonth`: theo `VDateTime.toIct(createdAt)`, nhãn `'Tháng ${m}/${yyyy}'` (tháng không số 0), giữ thứ tự, nhóm liền kề | |
| | • `String priceRuleHistoryRowTime(DateTime at)` → `'dd/MM · HH:mm'` ICT (`history.js:98`) | |
| | • Đọc ảnh chụp: `bool _has(Map? m, String k) => m != null && m.containsKey(k)`. `int? priceRuleActivityOldPrice(a)` / `NewPrice(a)` (`rule_price_minor`); `bool priceRuleActivityHasPeriod(a)` = `newValue` có khoá `effective_from` | |
| | • `({String? old, String current}) priceRuleHistoryPriceCell(a)` ← `priceCell` (`history-web.js:15-17`): cũ + mới khác nhau → `old` = tiền cũ, `current` = tiền mới; còn lại `old: null`, `current` = tiền mới hoặc **"—"** khi không có | |
| | • `({String current, String? previous}) priceRuleHistoryPeriodCell(a)` ← `effCell` (`:18`): không có khoá `effective_from` ở `newValue` → `current: '—'`, `previous: null` (**sửa kèm** 🔧: prototype ra "Không giới hạn – Không giới hạn" cho tắt / bật lại vì `calendarDate(null)`); có → `'${từ} – ${đến}'` (đến `null` → "Không giới hạn"). `previous` = `'Trước: ${từ cũ} – ${đến cũ}'` khi `oldValue` có khoá `effective_from` **và** (từ **hoặc** đến khác) — **mặc định Claude chọn**: prototype chỉ so "đến", đổi riêng "từ" thì không báo | |
| | • `String priceRuleHistoryCountText(int n, {required bool wide})` → iPhone `'$n hoạt động'`, web `'$n kết quả'` | |
| | • Dòng tóm tắt iPhone dùng **`priceRuleRecentLine`** của F5 (cùng `histSum`, `history.js:81` = `detail.js:98`); `reenabled` thật không có giá ⇒ chuỗi rỗng ⇒ bỏ dòng | |
| Q5 | **Cubit** `PriceRuleHistoryCubit({required String ruleId, required CustomerPriceRuleRepository repository, DateTime Function() now = DateTime.now})`: | |
| | • `Future<void> load()`: phát `loading` (giữ `filter`), chạy Q1. Lỗi `NO_PERMISSION` (từ chi tiết hoặc lịch sử) → `noPermission`; `AppException` khác → `error` + câu cũ (`pricingErrorMessage(e, fallback: 'Không thể tải lịch sử. Vui lòng thử lại.', overrides: {notFound: 'Không tìm thấy giá riêng này.'})`); lỗi lạ → `'Đã xảy ra lỗi không xác định'` (giữ chữ) | |
| | • `retry()` = `load()` | |
| | • Đổi bộ lọc, chỉ `emit(state.copyWith(filter: …))`, không gọi máy chủ: `setQuick(q)`, `applyAdvanced({required type, required time})`, `clearType()`, `clearTime()`, `clearAdvanced()` (loại + thời gian về `all`), `setQuery(String)`, `toggleOrder()`, `resetAll()` (quick, loại, thời gian về `all`, từ khoá rỗng; giữ thứ tự) | |
| | • Đọc ra: `List get visible => priceRuleHistoryApply(state.items, state.filter, now: _now())`; `Map get quickCounts` (Q4) | |
| Q6 | **Trang** `PricingHistoryPage({required String ruleId})`: tạo cubit bằng `GetIt.instance<CustomerPriceRuleRepository>()` như cũ, `load()` ở `initState`. Giữ `Key('wgt_e02_u10_fr01_01')` trên một widget **dưới** `BlocProvider`, bọc cả hai thân. `TextEditingController _query` ở trang (đổi khổ không mất chữ đang gõ), `onChanged → cubit.setQuery`. **Một chủ cho chữ tìm:** `onResetAll` / `onClearQuery` của trang gọi `_query.clear()` rồi mới gọi cubit — không thì "Đặt lại bộ lọc" xoá từ khoá trong state mà ô vẫn còn chữ cũ, gõ tiếp gửi cả chữ cũ. Thân: `isDialog ? PriceRuleHistoryWide : PriceRuleHistoryNarrow`, cùng nhận `state`, `visible`, `quickCounts`, `queryController`; callback chung `onBack`, `onRetry`, `onQuick`, `onApplyAdvanced`, `onClearAdvanced`, `onToggleOrder`, `onResetAll`, `onClearQuery`; riêng Narrow `onOpenActivity`; riêng Wide `onClose`, `onClearType`, `onClearTime` (Interfaces Task 3 / 4) | Page → Cubit; một nguồn cho hai khổ |
| Q7 | **Rời / quay lại** (cả hai khổ, ← cùng một lệnh `_back()`): `Navigator.of(context).canPop() ? pop() : context.go('/pricing/$ruleId')` — mở thẳng `/pricing/r1/history` rồi ← về chi tiết, không đá ra danh sách. Web × (`onClose`) → `context.go('/pricing')` (prototype: × "Đóng" khác ← "Quay lại chi tiết"). Esc / chạm nền → `maybePop` của `PricingSubroutePage` (về chi tiết). "Quay lại" (không quyền), "Quay lại chi tiết" (rỗng) → `_back()`. Sheet "Xem chi tiết giá riêng >" → đóng sheet rồi `_back()` (giữ) | Back trình duyệt chỉ đóng hộp |
| Q8 | **iPhone `PriceRuleHistoryNarrow`** theo `history.js:103-136` + `t4.css:1076-1116` (bảng ánh xạ). Khung: `Scaffold(backgroundColor: colors.background, body: Column(SafeArea(bottom: false, thanh 52), Expanded(thân)))`. Thanh thường: ← · "Lịch sử" · (chỉ khi `loaded` và có dòng) 🔍 + lọc (chấm khi `filter.isFiltered`). **Chế độ tìm** (`bool _searching` cục bộ của widget, bật khi chạm 🔍 hoặc khi `filter.query` khác rỗng lúc dựng): ô tìm thay tiêu đề + hai nút. **← khi đang tìm = thoát tìm** (`onClearQuery` + `_searching = false`), không rời trang — **mặc định Claude chọn**, prototype dùng chung nút ←. × trong ô = xoá chữ (`onClearQuery`), giữ chế độ tìm. Thân `ListView` đệm 0/16/24: ngữ cảnh (tên khách 16/22 w700 + "SP · ĐV" 13/18, **xuống dòng, không tràn** — README 65) · nút chuyển có số (Q12) · "Đang lọc: … Xóa lọc" (khi `isFiltered`; nhãn = loại / thời gian khác `all` nối " · "; "Xóa lọc" → `onClearAdvanced`) · "n hoạt động" + "Mới nhất trước ⇅" · nhóm tháng (`.t4md-cap` + `.t4md-group` + các dòng) · cuối "Đã hiện toàn bộ lịch sử" (hoặc Q10 khi `truncated`). Chạm dòng → `PriceRuleActivityDetailSheet.show` (Q11) | Chốt iPhone 2026-12-04 |
| Q9 | **Dòng iPhone** (`.t4mh-row`): `InkWell` → `Row(crossAxisAlignment: stretch)` đệm trái 16 phải 12 khe 12: ray (đệm trên 12: chấm 28 (Q14) + nếu không phải dòng cuối của nhóm: đường dọc rộng 2 `borderDefault` lề trên 4, `Expanded`) · `Expanded(Column khe 2, đệm dọc 12)`: `Row(spaceBetween)` khe 8 (`activityLabelDetail` 14/20 w600 `textPrimary` · `priceRuleHistoryRowTime` 12/20 `textSecondary` tabular) / tóm tắt `priceRuleRecentLine` 13/18 `textSecondary` 1 dòng … (rỗng → bỏ) / tên người 12/16 `textMuted` · `VIcon(chevronRight, 16, textMuted)` giữa dọc. `Semantics(button, label: '<nhãn>, <ngày giờ>, <người>')`. `Key('price_rule_history_row_<id>')` | `history.js:95-99` |
| Q10 | **Trần 1.000:** `truncated` → thay "Đã hiện toàn bộ lịch sử" bằng "Chỉ hiện 1.000 hoạt động gần nhất." (iPhone `.t4mh-end`, web: chân "n kết quả · Chỉ hiện 1.000 hoạt động gần nhất.") — **mặc định Claude chọn**, prototype không vẽ | Không giả là đủ |
| Q11 | **Sheet "Chi tiết hoạt động"** (chỉ iPhone; `price_rule_activity_detail_sheet.dart` giữ hình cũ, prototype không vẽ lại) — người dùng chốt 2026-12-10 "ẩn khi không có dữ liệu": (a) **bỏ** hàng "Chênh lệch giá sàn" (khoá `floor_price_diff_minor` không có ở máy chủ, hàng luôn "- / -") 🔧; (b) thẻ "So sánh trước / sau" **chỉ hiện khi** `priceRuleActivityHasPeriod(a)` hoặc có giá mới (tắt / bật lại / xoá thật: chỉ còn thẻ đầu + "Ghi chú / lý do") 🔧; (c) cột "Trước": `oldValue` **không có khoá** → "—" (tạo mới: "Ngày bắt đầu" Trước là "—", không còn "Không giới hạn" — README 78) 🔧; có khoá mà `null` → "Không giới hạn" như cũ; (d) banner "Quyền hạn chế" theo `activity.sensitiveValuesHidden` của từng dòng (bỏ tham số `hasSensitivePermission`, README 80) 🔧; (e) bỏ `_activityLabel` / `_icon` / `_tone` / `_formatSource` riêng, dùng `PriceRuleHistoryShared`. Giữ chữ, tiêu đề sheet, nút "Xem chi tiết giá riêng >" | Dữ liệu thật (Global Constraints) |
| Q12 | **Nút chuyển** `PriceRuleHistoryQuickSegment({required PriceRuleHistoryQuick selected, required ValueChanged<PriceRuleHistoryQuick> onChanged, required bool wide, Map<PriceRuleHistoryQuick, int>? counts})` (`widgets/history/price_rule_history_quick_segment.dart`). Nhãn: iPhone `'Tất cả' 'Đổi giá' 'Bật / tắt'`, web `'Tất cả' 'Sửa giá' 'Bật / tắt'` — **theo đúng hai bản chốt** (cùng một lọc `priceEdit`). iPhone (`.t4mh-seg`): `Row` + 3 `Expanded`, lề trên 12, nền `VColors.neutral150` bo 10, đệm 3 khe 2; ô min cao 36 bo 8, `Text.rich`: nhãn 13 w600 `textSecondary` + `' '` + số 11 `textMuted` tabular; chọn: nền `surface`, chữ `textPrimary`, bóng `0 1 2 α.08`. Web (`.t4hw-seg`): cao 40, viền `borderStrong` bo `VRadius.input`, nền `VColors.neutral50`, đệm 3 khe 2; ô đệm ngang 12 bo 6, 13 w600 `textSecondary`, **không số**; chọn: nền `surface`, chữ `textPrimary`, bóng `0 1 2 α.08` + viền 1 `borderDefault`. Ô `Semantics(button, inMutuallyExclusiveGroup, selected)`. Không dùng `PricingSegmentedChoice` (chữ chọn là `textBrand`, cao 30) | `t4.css:761-763`, `:1086-1089` |
| Q13 | **Bảng trạng thái thân** (chữ giữ cũ trừ khi ghi): | Prototype `mState` / `state` |
| | • Đang tải — iPhone: thanh không 🔍 / lọc; khung xương 44 (bo 8) · 40 (bo 10) · 260 (bo 12), khe 12, đệm trên 16. Web: đầu chưa có phụ đề; hàng công cụ + đầu bảng hiện; 5 dòng khung xương `skelRow` (`history-web.js:20`); không chân. `Key('price_rule_history_skeleton')` | |
| | • Không quyền — "Bạn không có quyền xem lịch sử giá riêng" + "Vui lòng liên hệ quản trị viên để được cấp quyền." (giữ chữ; iPhone prototype bỏ "Vui lòng") + "Quay lại". Icon `lock` tone neutral | |
| | • Lỗi — "Không tải được lịch sử" + `state.message` + "Thử lại" (`Key btn_price_rule_history_retry`). Icon `error` tone danger. Prototype ghi "Kiểm tra kết nối rồi thử lại." / "Không thể tải dữ liệu…" — chữ mẫu, lệch có chủ đích | |
| | • Chưa có (tải xong, `items` rỗng) — "Chưa có lịch sử thay đổi" + "Giá riêng này chưa phát sinh hoạt động nào." + "Quay lại chi tiết". iPhone: ngữ cảnh ở trên, **không** nút chuyển / dòng đếm (sửa README 73); web: hàng công cụ còn, không đầu bảng | |
| | • Lọc không ra — iPhone (chốt 2026-12-04): "Không tìm thấy hoạt động phù hợp" + (có từ khoá: `'Không có hoạt động nào khớp “$q”. Tìm theo tên việc hoặc người thực hiện.'` + "Xóa từ khóa" → `onClearQuery`; không: "Thử bỏ bớt điều kiện lọc." + "Xóa lọc" → `onResetAll`). Web: "Không tìm thấy lịch sử phù hợp" + "Thử điều chỉnh bộ lọc hoặc xóa bớt điều kiện lọc." + "Đặt lại bộ lọc" → `onResetAll` (TH-04 AC-01). Nút chuyển + dòng đếm vẫn hiện (iPhone) | |
| | iPhone (`.t4mh-state`): `Column` canh giữa đệm 40/24, vòng 56 (`.t4mh-sic`: neutral nền `VColors.neutral150` icon `textSecondary`; danger nền `colors.dangerBg` icon `danger`) lề dưới 6 · khe 6 · tiêu đề 16/22 w700 · câu 13/18 `textSecondary` rộng tối đa 280 · khe 12 · `VButton.secondary`. Không quyền / lỗi: đặt giữa thân (thanh vẫn có). Web (`.t4hw-state`): `VIconBox(size 64, iconSize 32, circle, tone)` · khe 12 · tiêu đề 14/22 w700 · khe 4 · câu 13/20 w500 · khe 16 · `VButton.secondary` cao 40; đệm 32, giữa phần thân còn lại | |
| Q14 | **Chấm hoạt động** `PriceRuleActivityDot(CustomerPriceRuleActivityType type)` (`widgets/history/price_rule_activity_dot.dart`): tròn 28, `VIcon(activityIcon, 14)`; tone (F5 bảng ánh xạ `.t4md-hrow`): primary / success → nền `surfaceBrand` icon `textBrand`; danger → `dangerBg` / `danger`; info → `VColors.blue50` / `info`; còn lại → `VColors.neutral150` / `textSecondary`. **Nếu F5 đã có widget chấm riêng** trong `price_rule_detail_narrow.dart` thì chuyển nó ra file này và F5 dùng lại (không vẽ hai lần) | `t4.css:1049-1052` |
| Q15 | **Web `PriceRuleHistoryWide`** theo `history-web.js:26-61` + `t4.css:751-797`: `LayoutBuilder` → `SizedBox(height: constraints.maxHeight)` (CSS `.t4hw { height: 92% }`; `PricingSubroutePage` chỉ cho `maxHeight` lỏng) → `PricingDialogFrame(title: 'Lịch sử giá riêng', subtitle: (đã tải) '${khách} · ${SP} · ${ĐV}', onBack: onBack, onClose: onClose, scrollBody: false, bodyPadding: EdgeInsets.zero, footer: null, body: Column(…))`. Thân: hàng công cụ (khi không phải không quyền / lỗi) · hàng chip (khi `isFiltered`) · đầu bảng + `Expanded(ListView)` các dòng **hoặc** trạng thái Q13 · chân `.t4hw-foot` (khi đã tải và có công cụ): `priceRuleHistoryCountText(visible.length, wide: true)` đệm 10/24, gạch trên, 13/20 w500 `textSecondary` | Chốt web 2026-12-01 + rà luồng 2026-12-06 |
| Q16 | **`PricingDialogFrame` thêm `VoidCallback? onBack`** (sửa file của F3): có → trước tiêu đề một nút ← 40 tròn (`VIcon(arrowBack, 20, textSecondary)`, `Semantics(button, 'Quay lại chi tiết')`, `Key btn_price_rule_history_back`), khe 4, đệm trái đầu từ 24 thành 12 (CSS `.t4hw-hl { margin-left: -12px }`). `null` → như cũ. Test F3 của frame phải còn xanh | Một khung cho mọi hộp |
| Q17 | **Hàng công cụ web** (`.t4hw-tools`, đệm 12/24, khe 8, gạch dưới): `ConstrainedBox(minWidth 300, maxWidth 380)` + `Flexible` chứa `VSearchBar(hintText: 'Tìm theo hành động, người thực hiện...', controller, cao 40, nút xoá khi có chữ, Key input_price_rule_history_search)` · `PriceRuleHistoryQuickSegment(wide: true)` · `Spacer` · nút "Bộ lọc" · nút thứ tự. Nút công cụ (`.t4hw-tool`): cao 40 đệm ngang 12 khe 6, viền `borderInput` bo `VRadius.input`, nền `surface`, chữ 14 w600 `textPrimary`, icon 18 `textSecondary`; "Bộ lọc" `VIcons.tune` + chấm 8 `primary` khi `isFiltered` (đang lọc: viền `borderBrand`, nền `surfaceBrand`, chữ `textBrand`, icon `primary`), `Key btn_price_rule_history_filter`; thứ tự `VIcons.swapVert` + "Mới nhất trước" / "Cũ nhất trước", `Key btn_price_rule_history_order`. Chấm **chỉ** khi lọc ở bảng nổi, không khi đổi nút chuyển (rà luồng 2026-12-06) — cả iPhone | `t4.css:757-769` |
| Q18 | **Hàng chip web** (`.t4hw-tags`, đệm 10/24, khe 8, gạch dưới): `VChip(label: nhãn loại, tone primary, isSelected: true, onRemove: onClearType)` nếu có; tương tự thời gian (`onClearTime`); `VButton('Xóa lọc', tertiary, small, foregroundColor: colors.danger)` → `onClearAdvanced`. **Kiểm** `VChip` có nút xoá (`onRemove` / `onDeleted`); không thì giữ kiểu cũ "nhãn ✕" + `onTap` (README 71) và ghi ở Kết quả | `history-web.js:39` |
| Q19 | **Bảng web**: cột `112 · 124 · 128 · 172 · 190 · Expanded`, khe 14, đệm ngang 24 (`t4.css:772`). Đầu (`.t4hw-th`): đệm dọc 8, nền `VColors.neutral50`, gạch dưới, 12/18 w600 `textSecondary`: "Thời gian", "Hoạt động", "Người thực hiện", "Giá riêng", "Hiệu lực", "Ghi chú / lý do". Dòng (`.t4hw-tr`, min cao 56, đệm dọc 8, gạch dưới, canh giữa dọc, **không bấm được**): thời gian `'dd/MM/yyyy\nHH:mm'` 13/20 w500 `textSecondary` tabular · `Row` khe 8: `VIconBox(activityIcon, size 28, iconSize 14, tone: activityTone, isCircular)` + `activityLabel` (nhãn **ngắn**) 14/22 w600 · `Column`: tên 14/20 w500 + nguồn `sourceLabel` 12/18 `textMuted` · giá `Wrap(baseline, khe 6 / 2)` mono 14/22: cũ w500 `textMuted` gạch ngang + "→" sans `textMuted` + mới w700 `textPrimary` (Q4 `priceRuleHistoryPriceCell`) · hiệu lực 13/20 w500 tabular + "Trước: …" 12/18 `textMuted` (Q4) · lý do 13/20 w500 `textPrimary`, không có → "Không có ghi chú" nghiêng `textMuted`. `Key('price_rule_history_tr_<id>')` | `t4.css:772-797` |
| Q20 | **Bảng hẹp (840–1079):** hộp co theo cửa sổ (`PricingSubroutePage` đệm 16 mỗi bên). Cột cố định cộng khe + đệm = 844 ⇒ dưới ~980 cột lý do còn quá hẹp. Đầu bảng + dòng nằm trong `SingleChildScrollView(horizontal)` với bề ngang `max(980, bề ngang hộp)` khi hộp < 980; ≥ 980 không cuộn ngang — **mặc định Claude chọn** (prototype chỉ vẽ 1280). Hàng công cụ dùng `Wrap` khi < 900 để không tràn | Không tràn ở 840 |
| Q21 | **Bảng nổi lọc web** `PriceRuleHistoryFilterPanelAnchor({required PriceRuleHistoryFilter applied, required void Function(PriceRuleHistoryType, PriceRuleHistoryTime) onApply, required Widget Function(BuildContext, MenuController) builder})` theo mẫu F2 Q8: `MenuAnchor(consumeOutsideTap: true, style: MenuStyle(alignment: AlignmentDirectional.bottomEnd, padding: zero, backgroundColor: transparent, elevation: 0), alignmentOffset: Offset(-521, 8))` — `// t4.css:787: bảng 483…1123 ở 1280; nút "Bộ lọc" phải ≈ 1004, đáy 174 ⇒ dx = 1123 − 1004 − 640, dy = 182 − 174` (đo trên ảnh; test kiểm **tương đối** với nút: mép phải bảng = mép phải nút + 119 ±4, đỉnh bảng = đáy nút + 8 ±4; `MenuAnchor` tự đẩy vào trong cửa sổ). Rộng 640, cột nhãn 130 (`.t4hfp .t4wf-row`). Hai hàng `PricingSegmentedChoice(style: wide)`: "Loại hoạt động", "Thời gian". Chân: "Đang chọn `<n>` bộ lọc" (n của **nháp**) · "Đặt lại" (nháp về `all`, không áp, không đóng — như F2) · "Áp dụng" (`onApply` + đóng). Esc / chạm ngoài → đóng, bỏ nháp; mở lại → nháp = `applied`. **Khung chung:** nếu F2 đã có khung (viền, bóng, hàng nhãn \| phân đoạn, chân) tách được, đưa ra `widgets/filter/pricing_filter_panel_frame.dart` (`PricingFilterPanelFrame({required double width, required double labelWidth, required List<(String, Widget)> rows, required int activeCount, required VoidCallback onReset, required VoidCallback onApply})`) và cho F2 dùng lại; test F2 phải còn xanh | `history-web.js:63-74`, `t4.css:519-533`, `:787-788` |
| Q22 | **Sheet lọc iPhone** (`price_rule_history_filter_sheet.dart`, giữ hình cũ — người dùng từ chối 2 vòng phương án mới, chỉ **bỏ nhóm "Người thực hiện"**): `PriceRuleHistoryFilterSheet.show(context, {required PriceRuleHistoryType type, required PriceRuleHistoryTime time}) → Future<({PriceRuleHistoryType type, PriceRuleHistoryTime time})?>`; nhóm "Loại hoạt động", "Thời gian"; "Đặt lại" / "Áp dụng" giữ hành vi cũ. Xoá `PriceRuleHistoryFilterState` (thay bằng Q3), `actorOptions`, `PriceRuleHistoryFilterSheetHost` nếu chỉ phục vụ nhóm người (grep) | Chốt iPhone 2026-12-04 |
| Q23 | **Xoá** (grep `lib` + `test` trước khi xoá): `price_rule_history_view.dart`, `price_rule_history_timeline_tile.dart`, `price_rule_history_states.dart`; ở `price_rule_history_shared.dart` xoá `matchesTimeRange` (thay Q4), `formatDiffMoney` nếu không còn ai dùng, `sourceBadgeTone` nếu không còn ai dùng; export tương ứng ở `lib/features/pricing/presentation.dart` | Thay bằng Narrow / Wide |
| Q24 | **Khoá mới:** thân `price_rule_history_narrow` \| `price_rule_history_wide`; `btn_price_rule_history_back` (← cả hai khổ), `btn_price_rule_history_close` (×), `btn_price_rule_history_search` (🔍 iPhone), `input_price_rule_history_search`, `btn_price_rule_history_search_clear`, `btn_price_rule_history_filter`, `btn_price_rule_history_order`, `btn_price_rule_history_clear_filters` ("Xóa lọc"), `btn_price_rule_history_reset` ("Đặt lại bộ lọc" / "Xóa lọc" khi lọc không ra), `btn_price_rule_history_clear_query` ("Xóa từ khóa"), `btn_price_rule_history_retry`; ô nút chuyển `ValueKey('price_rule_history_quick_<all\|priceEdit\|toggle>')`; bảng nổi `price_rule_history_filter_panel`, ô `ValueKey('price_rule_history_filter_<type\|time>_<giá trị>')`, `btn_price_rule_history_filter_reset`, `btn_price_rule_history_filter_apply`; `price_rule_history_skeleton`; dòng Q9 / Q19 | Test không phụ thuộc chữ |
| Q25 | **Tài liệu** (Task 6): TH-04 BR-38 (bỏ "nguồn, người thực hiện"; "app tải hết lịch sử của một giá riêng, tối đa 1.000 dòng, rồi lọc ở app"), US-05.1 FR-01 (iPhone "n hoạt động", web "n kết quả"; nút chuyển), FR-04, US-05.2 FR-01 (bỏ "Người thực hiện"; lọc nhanh "Tất cả · Sửa giá (iPhone: Đổi giá) · Bật / tắt"), **xoá** FR-02, AC-01 (thêm câu iPhone Q13), US-05.3 FR-01 (chỉ iPhone; bỏ "Chênh lệch giá sàn"; ẩn bảng khi không có giá / ngày), 5.6 khung chữ mới (iPhone + web), dòng 962 "lọc theo người thực hiện…" → xoá. (T4-F1 "Thiết kế đã duyệt" và câu ghi chú PLAN.md dòng Theme 4 về "nút chuyển lịch sử" **đã sửa lúc viết plan** 2026-12-10) | TH-04 là nguồn chuẩn |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-10** (`node tools/capture.mjs history`; ảnh 2026-12-06 có thể cũ hơn sửa rà luồng của `history-web.js`), đã chép vào `img/T4-F6/`. 390 × 844 / 1280 × 800. Cột Flutter: golden Task 6.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| history__loaded | ![](img/T4-F6/proto-history__loaded-390.png) | ![](img/T4-F6/flutter-history__loaded-390.png) | ![](img/T4-F6/proto-history__loaded-1280.png) | ![](img/T4-F6/flutter-history__loaded-1280.png) |
| history__quick-price | ![](img/T4-F6/proto-history__quick-price-390.png) | ![](img/T4-F6/flutter-history__quick-price-390.png) | ![](img/T4-F6/proto-history__quick-price-1280.png) | ![](img/T4-F6/flutter-history__quick-price-1280.png) |
| history__quick-toggle | ![](img/T4-F6/proto-history__quick-toggle-390.png) | ![](img/T4-F6/flutter-history__quick-toggle-390.png) | ![](img/T4-F6/proto-history__quick-toggle-1280.png) | ![](img/T4-F6/flutter-history__quick-toggle-1280.png) |
| history__search | ![](img/T4-F6/proto-history__search-390.png) | ![](img/T4-F6/flutter-history__search-390.png) | ![](img/T4-F6/proto-history__search-1280.png) | ![](img/T4-F6/flutter-history__search-1280.png) |
| history__filtered | ![](img/T4-F6/proto-history__filtered-390.png) | ![](img/T4-F6/flutter-history__filtered-390.png) | ![](img/T4-F6/proto-history__filtered-1280.png) | ![](img/T4-F6/flutter-history__filtered-1280.png) |
| history__filtered-actor | ![](img/T4-F6/proto-history__filtered-actor-390.png) | ![](img/T4-F6/flutter-history__filtered-actor-390.png) | ![](img/T4-F6/proto-history__filtered-actor-1280.png) | ![](img/T4-F6/flutter-history__filtered-actor-1280.png) |
| history__oldest | ![](img/T4-F6/proto-history__oldest-390.png) | ![](img/T4-F6/flutter-history__oldest-390.png) | ![](img/T4-F6/proto-history__oldest-1280.png) | ![](img/T4-F6/flutter-history__oldest-1280.png) |
| history__more | ![](img/T4-F6/proto-history__more-390.png) | ![](img/T4-F6/flutter-history__more-390.png) | ![](img/T4-F6/proto-history__more-1280.png) | ![](img/T4-F6/flutter-history__more-1280.png) |
| history__empty | ![](img/T4-F6/proto-history__empty-390.png) | ![](img/T4-F6/flutter-history__empty-390.png) | ![](img/T4-F6/proto-history__empty-1280.png) | ![](img/T4-F6/flutter-history__empty-1280.png) |
| history__no-result | ![](img/T4-F6/proto-history__no-result-390.png) | ![](img/T4-F6/flutter-history__no-result-390.png) | ![](img/T4-F6/proto-history__no-result-1280.png) | ![](img/T4-F6/flutter-history__no-result-1280.png) |
| history__loading | ![](img/T4-F6/proto-history__loading-390.png) | ![](img/T4-F6/flutter-history__loading-390.png) | ![](img/T4-F6/proto-history__loading-1280.png) | ![](img/T4-F6/flutter-history__loading-1280.png) |
| history__error | ![](img/T4-F6/proto-history__error-390.png) | ![](img/T4-F6/flutter-history__error-390.png) | ![](img/T4-F6/proto-history__error-1280.png) | ![](img/T4-F6/flutter-history__error-1280.png) |
| history__no-permission | ![](img/T4-F6/proto-history__no-permission-390.png) | ![](img/T4-F6/flutter-history__no-permission-390.png) | ![](img/T4-F6/proto-history__no-permission-1280.png) | ![](img/T4-F6/flutter-history__no-permission-1280.png) |
| history__long-name | ![](img/T4-F6/proto-history__long-name-390.png) | ![](img/T4-F6/flutter-history__long-name-390.png) | ![](img/T4-F6/proto-history__long-name-1280.png) | ![](img/T4-F6/flutter-history__long-name-1280.png) |
| history-sheet__filter | ![](img/T4-F6/proto-history-sheet__filter-390.png) | ![](img/T4-F6/flutter-history-sheet__filter-390.png) | ![](img/T4-F6/proto-history-sheet__filter-1280.png) | ![](img/T4-F6/flutter-history-sheet__filter-1280.png) |
| history-sheet__filter-selected | ![](img/T4-F6/proto-history-sheet__filter-selected-390.png) | ![](img/T4-F6/flutter-history-sheet__filter-selected-390.png) | ![](img/T4-F6/proto-history-sheet__filter-selected-1280.png) | ![](img/T4-F6/flutter-history-sheet__filter-selected-1280.png) |
| history-sheet__activity | ![](img/T4-F6/proto-history-sheet__activity-390.png) | ![](img/T4-F6/flutter-history-sheet__activity-390.png) | ![](img/T4-F6/proto-history-sheet__activity-1280.png) | ![](img/T4-F6/flutter-history-sheet__activity-1280.png) |
| history-sheet__activity-created | ![](img/T4-F6/proto-history-sheet__activity-created-390.png) | ![](img/T4-F6/flutter-history-sheet__activity-created-390.png) | ![](img/T4-F6/proto-history-sheet__activity-created-1280.png) | ![](img/T4-F6/flutter-history-sheet__activity-created-1280.png) |

Thêm (không có cặp prototype):
- `flutter-history__real-shape-390.png` / `-1280.png` (dữ liệu đúng dạng máy chủ: tắt / bật lại không giá, không ngày)
- `flutter-history__truncated-390.png` / `-1280.png` (Q10)
- `flutter-history__loaded-840.png` (bảng cuộn ngang, Q20)
- `flutter-history__loaded-320.png` (320 × 568, chữ 1.3 — nút chuyển, dòng, ngữ cảnh không tràn)
- `flutter-history-sheet__activity-disabled-390.png` (Q11b: không có thẻ so sánh)

**Cách dựng ca ở golden:**
- "Bây giờ" = **22/11/2026 09:41 ICT** (`TODAY` của `history.js:31`), tiêm qua `now` — **không** dùng 04/12/2026 của F5. Ca `filtered` (90 ngày) ra đúng 1 dòng nhờ mốc này.
- 5 hoạt động lấy `data.js:86-92` nhưng dựng theo dạng thật (Global Constraints): `a4 reenabled`, `a3 disabled` không có `rule_price_minor` / `effective_*`; `a1 created` `oldValue = {status: 'none'}`; `a5` có `reason` trong `newValue`; `a3` lý do qua `reason` của DTO.
- `createdAt` = giờ ICT của `data.js` đổi về UTC (vd `05/10/2026 10:21` ICT = `2026-10-05T03:21:00Z`).
- `search`: từ khoá "đức", iPhone ở chế độ tìm; `no-result`: "giá sàn"; `filtered`: loại "Sửa giá" + "90 ngày gần đây"; `filtered-actor`: như `loaded` (đã bỏ lọc theo người); `oldest`: `newestFirst: false`; `quick-price` / `quick-toggle`: nút chuyển.
- `more`: không còn "tải thêm" (Q1) ⇒ Flutter vẽ như `loaded`; ca thay là `truncated`.
- `history-sheet__filter*`: iPhone sheet Q22; web bảng nổi Q21 mở (`filter-selected`: nháp "Sửa giá" + "30 ngày gần đây").
- `history-sheet__activity*`: iPhone sheet Q11 của `a5` / `a1`; web = hộp lịch sử không lớp phủ (web không có sheet này).
- Nền 1280: router thật trong `StoreShell`, mở `/pricing/r1/history` (bảng F1 phía sau, dòng r1 tô xanh; hộp chi tiết ẩn vì `hideWhenCovered`).

**Lệch có chủ đích:**
- Tắt / bật lại (dữ liệu thật): iPhone `a4` không có dòng "Giá 110.000đ"; web cột Giá "—", Hiệu lực "—" (Q4). Prototype vẽ theo `data.js`.
- Thời gian lọc tính theo `createdAt.isAfter(now − n ngày)` như cũ.
- Chữ lỗi / không quyền iPhone theo Q13.
- Sheet hoạt động `a1` (tạo): "Ngày bắt đầu" Trước "—"; không có hàng "Chênh lệch giá sàn" (Q11).
- `empty` iPhone: không nút chuyển / dòng đếm (prototype cũng không); web: hàng công cụ còn như prototype.
- Màu gần nhất trong DS (như F5): `info-50` → `VColors.blue50`; `danger-50` → `colors.dangerBg`.
- Hộp web: prototype cao 92 % của nền (≈ 706, đỉnh ≈ 47); Flutter 92 % cửa sổ (736, đỉnh 32) ⇒ mọi thứ trong hộp lệch lên ≈ 15 px, bảng nổi lọc theo cùng.

## Code prototype (chép nguyên văn)

### Hàm thuần, trạng thái mẫu — `app/history.js:12-71`

```js
// ---------------------------------------------------------------- hàm thuần (đối chiếu Dart)

/** _filtered: chip "Sửa giá" giữ cả "Tạo giá riêng"; tìm theo nhãn hoạt động + tên người (không theo lý do, giá); đảo thứ tự = đảo danh sách đã tải. */
export function filterActivities(items, { quick = 'all', type = 'Tất cả', actor = 'Tất cả', time = 'Tất cả', q = '', newestFirst = true, today = TODAY } = {}) {
  const query = q.trim().toLowerCase();
  let list = items.filter((a) => {
    if (quick === 'priceEdit' && !(a.type === 'updated' || a.type === 'created')) return false;
    if (quick === 'toggle' && !(a.type === 'disabled' || a.type === 'reenabled')) return false;
    if (type !== 'Tất cả' && ACT_LABEL[a.type] !== type) return false;
    if (actor !== 'Tất cả' && a.actor !== actor) return false;
    if (time !== 'Tất cả' && !withinDays(a.at, Number(time.split(' ')[0]), today)) return false;
    if (!query) return true;
    return ACT_LABEL[a.type].toLowerCase().includes(query) || a.actor.toLowerCase().includes(query);
  });
  if (!newestFirst) list = [...list].reverse();
  return list;
}

/** Ngày "hôm nay" của dữ liệu mẫu (matchesTimeRange dùng DateTime.now()). */
export const TODAY = new Date(2026, 10, 22, 9, 41);
/** matchesTimeRange: createdAt sau (bây giờ − n ngày). at dạng "dd/MM/yyyy HH:mm". */
export function withinDays(at, days, today = TODAY) {
  const [d, m, rest] = at.split('/');
  const [y, hm] = rest.split(' ');
  const [h, min] = hm.split(':');
  const t = new Date(Number(y), Number(m) - 1, Number(d), Number(h), Number(min));
  return t > new Date(today.getTime() - days * 86400000);
}

/** VDateTime.parseAndFormatCalendarDate: null / rỗng → "Không giới hạn" (kể cả ngày bắt đầu); "2026-07-01" → "01/07/2026". */
export function calendarDate(s) {
  if (!s) return 'Không giới hạn';
  const [y, m, d] = s.split('-');
  return `${d.padStart(2, '0')}/${m.padStart(2, '0')}/${y}`;
}

/** _formatDiffMoney (sheet hoạt động): null → "-" (gạch ngắn; nơi khác dùng "—"); có dấu +/- đúng. */
export const diffMoney = (n) => (n == null ? '-' : n > 0 ? `+${money(n)}` : n < 0 ? `-${money(-n)}` : money(n));

// ---------------------------------------------------------------- trạng thái

export function historyState(state) {
  const base = { kind: 'loaded', items: ACTIVITIES, quick: 'all', type: 'Tất cả', actor: 'Tất cả', time: 'Tất cả', q: '', newestFirst: true, hasMore: false, rule: DETAIL };
  switch (state) {
    case 'loading': return { ...base, kind: 'loading' };
    case 'quick-price': return { ...base, quick: 'priceEdit' };
    case 'quick-toggle': return { ...base, quick: 'toggle' };
    case 'search': return { ...base, q: 'đức' };
    case 'filtered': return { ...base, type: 'Sửa giá', time: '90 ngày gần đây' };
    case 'filtered-actor': return { ...base, actor: 'Trần Minh Đức' };
    case 'oldest': return { ...base, newestFirst: false };
    case 'more': return { ...base, hasMore: true, scrollEnd: true };
    case 'empty': return { ...base, items: [] };
    case 'no-result': return { ...base, q: 'giá sàn' };
    case 'error': return { ...base, kind: 'error' };
    case 'no-permission': return { ...base, kind: 'no-permission' };
    case 'long-name': return { ...base, rule: { ...DETAIL, product: 'Dầu tắm trị ve rận cho chó mèo 250ml', unit: 'Chai' } };
    default: return base;
  }
}
```

### iPhone PR-10 — `app/history.js:73-136`

```js
// ---------------------------------------------------------------- PR-10

// ---------------------------------------------------------------- PR-10 iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04)
// Phương án "nhóm theo tháng" (CSS .t4mh-*): ← "Lịch sử" + 🔍 + lọc (chấm khi đang lọc); tên KH + SP · ĐV một lần (xuống dòng, không tràn);
// nút chuyển Tất cả | Đổi giá | Bật / tắt (có số); dòng "n hoạt động · Mới nhất trước ⇅"; hàng "Đang lọc: … Xóa lọc" ghi đủ cả người thực hiện;
// danh sách gom theo tháng, mỗi dòng: chấm icon + đường dọc | việc · ngày giờ / thay đổi / người | ›. Cuối: "Đã hiện toàn bộ lịch sử".
// Web (history-web.js) không đổi.

const histSum = (a) => (a.type === 'updated' && a.oldPrice != null ? `${money(a.oldPrice)} → ${money(a.newPrice)}` : a.reason ? a.reason : a.newPrice != null ? `Giá ${money(a.newPrice)}` : '');
const monthOf = (at) => `Tháng ${Number(at.slice(3, 5))}/${at.slice(6, 10)}`;

/** Gom các dòng (giữ thứ tự) theo tháng: [[“Tháng 10/2026”, [a…]], …]. */
export function groupByMonth(items) {
  const out = [];
  for (const a of items) {
    const m = monthOf(a.at);
    if (out.length && out[out.length - 1][0] === m) out[out.length - 1][1].push(a);
    else out.push([m, [a]]);
  }
  return out;
}

function monthRow(a, last) {
  const sum = histSum(a);
  return `<li class="t4mh-row"><span class="t4mh-rail"><span class="t4md-hdot is-${ACT_TONE[a.type]}">${icon(ACT_ICON[a.type])}</span>${last ? '' : '<i></i>'}</span>
    <span class="t4mh-main"><span class="t4mh-top"><b>${esc(ACT_LABEL_DETAIL[a.type])}</b><time>${esc(a.at.slice(0, 5))} · ${esc(a.at.slice(11))}</time></span>${sum ? `<span class="t4mh-sum">${esc(sum)}</span>` : ''}<small>${esc(a.actor)}</small></span>${icon('chevronRight')}</li>`;
}

const mState = ({ ic, tone, title, desc, btn = '' }) => `<div class="t4mh-state"><span class="t4mh-sic is-${tone}">${icon(ic)}</span><b>${esc(title)}</b><p>${esc(desc)}</p>${btn ? button(btn, { variant: 'secondary' }) : ''}</div>`;

function mobileHistoryBody(s) {
  if (s.kind === 'no-permission') return mState({ ic: 'lock', tone: 'neutral', title: 'Bạn không có quyền xem lịch sử giá riêng', desc: 'Liên hệ quản trị viên để được cấp quyền.', btn: 'Quay lại' });
  if (s.kind === 'error') return mState({ ic: 'error', tone: 'danger', title: 'Không tải được lịch sử', desc: 'Kiểm tra kết nối rồi thử lại.', btn: 'Thử lại' });
  if (s.kind === 'loading') return `<div class="t4md-scroll t4mh-skel">${skeleton(44, { radius: 8 })}${skeleton(40, { radius: 10 })}${skeleton(260, { radius: 12 })}</div>`;
  const opts = { type: s.type, actor: s.actor, time: s.time, q: s.q, newestFirst: s.newestFirst };
  const filtered = filterActivities(s.items, { ...opts, quick: s.quick });
  const count = (quick) => filterActivities(s.items, { ...opts, quick }).length;
  const ctx = `<div class="t4mh-ctx"><b>${esc(s.rule.customer)}</b><span>${esc(s.rule.product)} · ${esc(s.rule.unit)}</span></div>`;
  if (!s.items.length) {
    return `<div class="t4md-scroll">${ctx}${mState({ ic: 'history', tone: 'neutral', title: 'Chưa có lịch sử thay đổi', desc: 'Giá riêng này chưa phát sinh hoạt động nào.', btn: 'Quay lại chi tiết' })}</div>`;
  }
  const seg = `<div class="t4mh-seg">${[['all', 'Tất cả'], ['priceEdit', 'Đổi giá'], ['toggle', 'Bật / tắt']].map(([k, l]) => `<button type="button" class="${s.quick === k ? 'is-on' : ''}">${l} <small>${count(k)}</small></button>`).join('')}</div>`;
  const labels = [s.type !== 'Tất cả' ? s.type : '', s.actor !== 'Tất cả' ? s.actor : '', s.time !== 'Tất cả' ? s.time : ''].filter(Boolean);
  const on = labels.length ? `<div class="t4mh-on"><span>Đang lọc: <b>${esc(labels.join(' · '))}</b></span><button type="button">Xóa lọc</button></div>` : '';
  const meta = `<div class="t4mh-meta"><span>${filtered.length} hoạt động</span><button type="button">${s.newestFirst ? 'Mới nhất trước' : 'Cũ nhất trước'}${icon('swapVert')}</button></div>`;
  let list;
  if (!filtered.length) {
    list = mState({ ic: 'search', tone: 'neutral', title: 'Không tìm thấy hoạt động phù hợp', desc: s.q ? `Không có hoạt động nào khớp “${s.q}”. Tìm theo tên việc hoặc người thực hiện.` : 'Thử bỏ bớt điều kiện lọc.', btn: s.q ? 'Xóa từ khóa' : 'Xóa lọc' });
  } else {
    list = groupByMonth(filtered).map(([m, items]) => `<p class="t4md-cap">${m}</p><div class="t4md-group"><ul class="t4mh-list">${items.map((a, i) => monthRow(a, i === items.length - 1)).join('')}</ul></div>`).join('')
      + (s.hasMore ? `<div class="t4mh-more">${skeleton(14, { w: '140px', radius: 7 })}</div>` : '<p class="t4mh-end">Đã hiện toàn bộ lịch sử</p>');
  }
  return `<div class="t4md-scroll"${s.scrollEnd ? ' data-scroll-end' : ''}>${ctx}${seg}${on}${meta}${list}</div>`;
}

export function historyPage(state, v) {
  const s = { ...historyState(state), actor: 'Tất cả' }; // không còn lọc theo người (như web)
  const anyFilter = s.type !== 'Tất cả' || s.actor !== 'Tất cả' || s.time !== 'Tất cả';
  const ready = s.kind === 'loaded' && s.items.length > 0;
  const head = s.q
    ? `<header class="t4md-bar t4mh-bar--search"><button type="button" class="t4md-back" aria-label="Quay lại">${icon('arrowLeft')}</button><label class="t4mh-q">${icon('search')}<input value="${esc(s.q)}" aria-label="Tìm theo việc hoặc người thực hiện"><button type="button" aria-label="Xóa">${icon('close')}</button></label></header>`
    : `<header class="t4md-bar"><button type="button" class="t4md-back" aria-label="Quay lại">${icon('arrowLeft')}</button><h1>Lịch sử</h1>${ready ? `<button type="button" class="t4md-back" aria-label="Tìm">${icon('search')}</button><button type="button" class="t4md-back t4mh-f${anyFilter ? ' is-on' : ''}" aria-label="Lọc lịch sử">${icon('tune')}${anyFilter ? '<i></i>' : ''}</button>` : ''}</header>`;
  return `<div class="t4-page t4md t4mh">${head}${mobileHistoryBody(s)}</div>`;
}
```

### iPhone sheet lọc + sheet hoạt động — `app/history.js:138-181`

```js
// ---------------------------------------------------------------- sheet

/** _openFilterSheet: {'Tất cả', …tên người}.toList()..sort() — sắp theo mã ký tự nên "Tất cả" (chữ "ấ") rơi về CUỐI. */
export const actorOptions = (items) => ['Tất cả', ...new Set(items.map((a) => a.actor))].sort();

/**
 * PriceRuleHistoryFilterSheet: sheet không tiêu đề; tự vẽ "Bộ lọc lịch sử" H3 w700 (không gạch, không ×); 3 nhóm (nhãn bodyDefault w600 + khe 4 + chip).
 * Chip theo selected (khác bộ lọc danh sách: có đổi màu). "Người thực hiện" lấy từ các dòng đã tải; "Thời gian" có 90 ngày (danh sách chỉ 7 / 30).
 */
// iPhone (2026-12-04, người dùng yêu cầu): bỏ nhóm "Người thực hiện" — chỉ còn Loại hoạt động + Thời gian (web cũng đã bỏ).
export function historyFilterSheet({ type = 'Tất cả', time = 'Tất cả' } = {}) {
  const group = (title, opts, sel) => `<p class="t4-hf-title">${esc(title)}</p><div class="t4-fs-wrap">${opts.map((o) => chip(o, { tone: o === sel ? 'primary' : 'neutral' })).join('')}</div>`;
  return `<div class="t4-sheetpad t4-sheetpad--top8">
    <p class="t4-h3b">Bộ lọc lịch sử</p><i class="t4-gap" style="height:16px"></i>
    ${group('Loại hoạt động', ['Tất cả', 'Tạo giá riêng', 'Sửa giá', 'Tắt', 'Bật lại'], type)}<i class="t4-gap" style="height:16px"></i>
    ${group('Thời gian', ['Tất cả', '7 ngày gần đây', '30 ngày gần đây', '90 ngày gần đây'], time)}<i class="t4-gap" style="height:24px"></i>
    <div class="t4-row2">${button('Đặt lại', { variant: 'secondary', full: true })}${button('Áp dụng', { full: true })}</div>
  </div>`;
}

/**
 * PriceRuleActivityDetailSheet: tiêu đề "Chi tiết hoạt động" + gạch. Thẻ đầu (VIconBox tròn 44 + nhãn chi tiết w700 / "ngày · người" caption / "Nguồn: …" caption muted);
 * thẻ "So sánh trước / sau" (bảng Trường | Trước | Sau, flex 3 / 4 / 4; luôn đủ 4 hàng kể cả không đổi); thẻ "Ghi chú / lý do" (không có → nghiêng);
 * "Xem chi tiết giá riêng >" nút viền đầy ngang (chữ ">" trong nhãn). Không có quyền nhạy cảm → banner "Quyền hạn chế" (không bao giờ xảy ra).
 */
export function activitySheet(a) {
  const drow = (label, before, after, hi = false) => `<div class="t4-diff"><span>${esc(label)}</span><b>${esc(before)}</b><b class="${hi ? 'is-hi' : ''}">${esc(after)}</b></div>`;
  const reason = a.reason ? `<p class="t4-small2">${esc(a.reason)}</p>` : `<p class="t4-small2"${a.reason == null ? ' style="font-style:italic"' : ''}>Không có ghi chú</p>`;
  return `<div class="t4-sheetpad t4-sheetpad--top8">
    ${card(`<div class="t4-acthead">${actIcon(a, 44, 22)}<div><b>${esc(ACT_LABEL_DETAIL[a.type])}</b><span>${esc(a.at)} · ${esc(a.actor)}</span><span class="is-muted">Nguồn: ${esc(SOURCE_LABEL[a.source])}</span></div></div>`)}
    <i class="t4-gap" style="height:16px"></i>
    ${card(`<b class="t4-cardtitle">So sánh trước / sau</b><i class="t4-gap" style="height:8px"></i><hr class="t4-divider"><i class="t4-gap" style="height:8px"></i>
      <div class="t4-diff t4-diff--head"><span>Trường</span><span>Trước</span><span>Sau</span></div><i class="t4-gap" style="height:4px"></i>
      ${drow('Giá riêng', a.oldPrice != null ? money(a.oldPrice) : '—', a.newPrice != null ? money(a.newPrice) : '—', true)}<i class="t4-gap" style="height:4px"></i>
      ${drow('Ngày bắt đầu', calendarDate(a.oldFrom), calendarDate(a.newFrom))}<i class="t4-gap" style="height:4px"></i>
      ${drow('Ngày kết thúc', calendarDate(a.oldTo), calendarDate(a.newTo), a.oldTo !== a.newTo)}<i class="t4-gap" style="height:4px"></i>
      ${drow('Chênh lệch giá sàn', diffMoney(a.oldFloorDiff), diffMoney(a.newFloorDiff), a.newFloorDiff != null)}`)}
    <i class="t4-gap" style="height:16px"></i>
    ${card(`<b class="t4-cardtitle">Ghi chú / lý do</b><i class="t4-gap" style="height:4px"></i>${reason}`)}
    <i class="t4-gap" style="height:24px"></i>
    ${button('Xem chi tiết giá riêng >', { variant: 'secondary', full: true })}
  </div>`;
}
```

### Web — `app/history-web.js` (toàn bộ, gồm sửa rà luồng 2026-12-06)

```js
// PR-10 Lịch sử giá riêng trên web (khung ≥ 1024) — bố cục chốt qua Impeccable Live 2026-12-01 (phương án 1 "Hộp trên bảng"; nới 1080 khi thêm cột giá / hiệu lực / lý do),
// thay màn toàn trang của Flutter. Trang nền: bảng Giá riêng (dòng đang xem tô xanh). Hộp: ← (về chi tiết) + "Lịch sử giá riêng" +
// "KH · SP · ĐV" (một lần, không lặp tên KH) + × | hàng công cụ: tìm · "Tất cả | Sửa giá" (phân đoạn) · Bộ lọc (chấm khi đang lọc) ·
// "Mới nhất trước / Cũ nhất trước" | chip đang lọc + "Xóa lọc" | bảng 6 cột Thời gian · Hoạt động · Người thực hiện (nguồn) · Giá riêng (trước → sau) · Hiệu lực ·
// Ghi chú / lý do | chân "n kết quả". Không có sheet "Chi tiết hoạt động" trên web: bảng đã hiện đủ, dòng không bấm được. Trạng thái rỗng / lỗi / không quyền vẽ trong thân, giữ chữ history.js.
// Chữ mới: tên cột, "Trước: …" dưới hiệu lực khi đổi ngày. Lọc / tìm / đảo thứ tự vẫn cục bộ như Flutter (filterActivities).
import { button, chip, esc, icon, iconBox, searchBar, skeleton } from './ds.js';
import { money } from './data.js';
import { ACT_LABEL, SOURCE_LABEL, actIcon } from './detail.js';
import { calendarDate, filterActivities, historyState } from './history.js';
import { webListPage } from './list-web.js';
import { listState } from './list.js';

// Web: không có sheet "Chi tiết hoạt động" (chốt 2026-12-01) — bảng hiện luôn giá trước → sau, hiệu lực, lý do; dòng không bấm được.
const priceCell = (a) => (a.oldPrice != null && a.newPrice != null && a.oldPrice !== a.newPrice
  ? `<span class="t4hw-old">${money(a.oldPrice)}</span><span class="t4hw-arr">→</span><b>${money(a.newPrice)}</b>`
  : `<b>${a.newPrice != null ? money(a.newPrice) : '—'}</b>`);
const effCell = (a) => `${esc(calendarDate(a.newFrom))} – ${esc(calendarDate(a.newTo))}${a.oldTo !== a.newTo && a.oldFrom != null ? `<small>Trước: ${esc(calendarDate(a.oldFrom))} – ${esc(calendarDate(a.oldTo))}</small>` : ''}`;
const tr = (a) => `<div class="t4hw-tr"><span class="t4hw-at">${esc(a.at)}</span><span class="t4hw-act">${actIcon(a, 28, 14)}<b>${esc(ACT_LABEL[a.type])}</b></span><span class="t4hw-who">${esc(a.actor)}<small>${esc(SOURCE_LABEL[a.source])}</small></span><span class="t4hw-price">${priceCell(a)}</span><span class="t4hw-eff">${effCell(a)}</span><span class="t4hw-why${a.reason ? '' : ' is-none'}">${esc(a.reason || 'Không có ghi chú')}</span></div>`;
const skelRow = () => `<div class="t4hw-tr t4hw-tr--skel">${skeleton(12, { w: '100px', radius: 4 })}<span class="t4hw-act">${skeleton(28, { w: '28px', radius: 14 })}${skeleton(14, { w: '60px', radius: 4 })}</span>${skeleton(14, { w: '100px', radius: 4 })}${skeleton(14, { w: '120px', radius: 4 })}${skeleton(12, { w: '130px', radius: 4 })}${skeleton(12, { w: '70%', radius: 4 })}</div>`;

function state({ ic, tone, title, desc, btn }) {
  return `<div class="t4hw-state">${iconBox({ ic, size: 64, iconSize: 32, circle: true, cls: `t4-ibox--tone-${tone}` })}<p class="t4hw-st">${esc(title)}</p><p class="t4hw-sd">${esc(desc)}</p>${btn ? button(btn, { variant: 'secondary' }) : ''}</div>`;
}

export function webHistoryPage(stateId) {
  // Web: không lọc theo người thực hiện (bỏ nhóm "Người thực hiện" — chốt Live 2026-12-01).
  const s = { ...historyState(stateId), actor: 'Tất cả' };
  const known = s.kind !== 'loading';
  const filtered = known ? filterActivities(s.items, { quick: s.quick, type: s.type, actor: s.actor, time: s.time, q: s.q, newestFirst: s.newestFirst }) : [];
  const isFiltered = s.type !== 'Tất cả' || s.actor !== 'Tất cả' || s.time !== 'Tất cả';
  const anyFilter = isFiltered || s.quick !== 'all';
  // Rà luồng 2026-12-06: thêm "Bật / tắt" như iPhone (ca quick-toggle trước đây lọc mà không nút nào sáng).
  const seg = [['all', 'Tất cả'], ['priceEdit', 'Sửa giá'], ['toggle', 'Bật / tắt']].map(([id, l]) => `<button type="button" class="${s.quick === id ? 'is-on' : ''}" aria-pressed="${s.quick === id}">${l}</button>`).join('');
  const tools = `<div class="t4hw-tools"><div class="t4hw-search">${searchBar({ value: s.q, hint: 'Tìm theo hành động, người thực hiện...', clear: !!s.q })}</div>
    <div class="t4hw-seg" role="group" aria-label="Lọc nhanh">${seg}</div><span class="t4hw-grow"></span>
    <button type="button" class="t4hw-tool${isFiltered ? ' is-active' : ''}" aria-label="Lọc lịch sử thay đổi">${icon('tune')}<span>Bộ lọc</span>${isFiltered ? '<i class="t4hw-dot"></i>' : ''}</button>
    <button type="button" class="t4hw-tool">${icon('swapVert')}<span>${s.newestFirst ? 'Mới nhất trước' : 'Cũ nhất trước'}</span></button></div>`;
  const tags = isFiltered ? `<div class="t4hw-tags">${s.type !== 'Tất cả' ? chip(s.type, { tone: 'primary', remove: true }) : ''}${s.time !== 'Tất cả' ? chip(s.time, { tone: 'primary', remove: true }) : ''}${button('Xóa lọc', { variant: 'tertiary', size: 'small', fg: 'danger' })}</div>` : '';
  let body;
  if (s.kind === 'no-permission') body = state({ ic: 'lock', tone: 'neutral', title: 'Bạn không có quyền xem lịch sử giá riêng', desc: 'Vui lòng liên hệ quản trị viên để được cấp quyền.', btn: 'Quay lại' });
  else if (s.kind === 'error') body = state({ ic: 'error', tone: 'danger', title: 'Không tải được lịch sử', desc: 'Không thể tải dữ liệu. Vui lòng thử lại.', btn: 'Thử lại' });
  else if (s.kind === 'loading') body = `<div class="t4hw-tb">${skelRow().repeat(5)}</div>`;
  else if (!filtered.length) {
    body = anyFilter || s.q
      ? state({ ic: 'search', tone: 'neutral', title: 'Không tìm thấy lịch sử phù hợp', desc: 'Thử điều chỉnh bộ lọc hoặc xóa bớt điều kiện lọc.', btn: 'Đặt lại bộ lọc' })
      : state({ ic: 'history', tone: 'neutral', title: 'Chưa có lịch sử thay đổi', desc: 'Giá riêng này chưa phát sinh hoạt động nào.', btn: 'Quay lại chi tiết' });
  } else {
    body = `<div class="t4hw-tb"${s.scrollEnd ? ' data-scroll-end' : ''}>${filtered.map(tr).join('')}${s.hasMore ? skelRow() : ''}</div>`;
  }
  const table = ['no-permission', 'error'].includes(s.kind) || (known && !filtered.length) ? body
    : `<div class="t4hw-th"><span>Thời gian</span><span>Hoạt động</span><span>Người thực hiện</span><span>Giá riêng</span><span>Hiệu lực</span><span>Ghi chú / lý do</span></div>${body}`;
  const showTools = !['no-permission', 'error'].includes(s.kind);
  const list = webListPage(listState('loaded')).replace('<div class="t4w-tr" tabindex="0">', '<div class="t4w-tr is-selected" tabindex="0">');
  return `${list}<div class="sh-scrim sh-scrim--dialog t4fd-scrim"><section class="t4hw" role="dialog" aria-modal="true" aria-label="Lịch sử giá riêng">
    <header class="t4fd-head"><div class="t4hw-hl"><button type="button" class="t4fd-x" aria-label="Quay lại chi tiết">${icon('arrowLeft')}</button><div><h2>Lịch sử giá riêng</h2>${known ? `<p>${esc(s.rule.customer)} · ${esc(s.rule.product)} · ${esc(s.rule.unit)}</p>` : ''}</div></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    ${showTools ? tools : ''}${tags}
    ${table}
    ${known && showTools ? `<footer class="t4hw-foot">${filtered.length} kết quả</footer>` : ''}
  </section></div>`;
}

// ---------------------------------------------------------------- Bộ lọc lịch sử trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Bảng nổi 640 neo dưới nút "Bộ lọc" của hộp lịch sử (không phủ tối), cùng kiểu bộ lọc danh sách (list-web.js webFilterPanel):
// mỗi nhóm một hàng nút phân đoạn chọn một — "Loại hoạt động", "Thời gian". Bỏ nhóm "Người thực hiện" trên web.
// Chân "Đang chọn n bộ lọc" · "Đặt lại" · "Áp dụng" (chữ chân là mới; sheet Flutter chỉ có hai nút).
export function webHistoryFilterPanel({ type = 'Tất cả', time = 'Tất cả' } = {}) {
  const seg = (title, opts, sel) => `<div class="t4wf-row"><span class="t4wf-row__t">${title}</span><div class="t4wf-seg" role="group" aria-label="${title}">${opts.map((o) => `<button type="button" class="t4wf-seg__o${o === sel ? ' is-on' : ''}" aria-pressed="${o === sel}">${o}</button>`).join('')}</div></div>`;
  const n = [type, time].filter((v) => v !== 'Tất cả').length;
  return `<div class="sh-scrim t4wf-scrim"><section class="t4wf t4hfp" role="dialog" aria-label="Bộ lọc lịch sử">
    <div class="t4wf-body">${seg('Loại hoạt động', ['Tất cả', 'Tạo giá riêng', 'Sửa giá', 'Tắt', 'Bật lại'], type)}${seg('Thời gian', ['Tất cả', '7 ngày gần đây', '30 ngày gần đây', '90 ngày gần đây'], time)}</div>
    <footer class="t4wf-foot"><span>Đang chọn ${n} bộ lọc</span>${button('Đặt lại', { variant: 'tertiary' })}${button('Áp dụng')}</footer>
  </section></div>`;
}
```

### Ghép ca — `app/main.js:121-128`

```js
    case 'history': page = web ? webHistoryPage(v.state) : historyPage(v.state, v); break; // web: hộp lịch sử trên bảng (history-web.js, chốt 2026-12-01)
    case 'history-sheet':
      page = web ? webHistoryPage('loaded') : historyPage('loaded', v);
      // Web ≥ 1024: bảng nổi dưới nút Bộ lọc, không có nhóm "Người thực hiện" (history-web.js, chốt 2026-12-01).
      if (v.state === 'filter') overlay = web ? webHistoryFilterPanel() : bottomSheet(historyFilterSheet(), { label: 'Bộ lọc lịch sử giá riêng' });
      else if (v.state === 'filter-selected') overlay = web ? webHistoryFilterPanel({ type: 'Sửa giá', time: '30 ngày gần đây' }) : bottomSheet(historyFilterSheet({ type: 'Sửa giá', time: '30 ngày gần đây' }), { label: 'Bộ lọc lịch sử giá riêng' });
      // Web ≥ 1024: không có sheet "Chi tiết hoạt động" — bảng lịch sử đã hiện đủ (history-web.js, chốt 2026-12-01).
      else if (!web) overlay = bottomSheet(activitySheet(v.state === 'activity' ? ACTIVITIES[0] : ACTIVITIES[4]), { title: 'Chi tiết hoạt động' });
```

### Dữ liệu mẫu — `app/data.js:86-92`

```js
export const ACTIVITIES = [
  { id: 'a5', type: 'updated', actor: 'Nguyễn Thị Lan', source: 'manual', at: '05/10/2026 10:21', oldPrice: 110000, newPrice: 105000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: null, newTo: null, reason: 'Theo hợp đồng đại lý Q4', oldFloorDiff: 12000, newFloorDiff: 7000 },
  { id: 'a4', type: 'reenabled', actor: 'Trần Minh Đức', source: 'manual', at: '18/09/2026 08:05', oldPrice: 110000, newPrice: 110000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: null, newTo: null, reason: '', oldFloorDiff: 12000, newFloorDiff: 12000 },
  { id: 'a3', type: 'disabled', actor: 'Trần Minh Đức', source: 'manual', at: '02/09/2026 16:40', oldPrice: 110000, newPrice: 110000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: null, newTo: null, reason: 'Khách tạm ngưng nhập hàng', oldFloorDiff: 12000, newFloorDiff: 12000 },
  { id: 'a2', type: 'updated', actor: 'Nguyễn Thị Lan', source: 'manual', at: '15/07/2026 14:12', oldPrice: 115000, newPrice: 110000, oldFrom: '2026-07-01', newFrom: '2026-07-01', oldTo: '2026-12-31', newTo: null, reason: '', oldFloorDiff: 17000, newFloorDiff: 12000 },
  { id: 'a1', type: 'created', actor: 'Nguyễn Thị Lan', source: 'manual', at: '01/07/2026 08:00', oldPrice: null, newPrice: 115000, oldFrom: null, newFrom: '2026-07-01', oldTo: null, newTo: '2026-12-31', reason: null, oldFloorDiff: null, newFloorDiff: 17000 },
];
```

### CSS dùng chung sheet — `styles/t4.css:241-243`, `:257`, `:306-307`, `:365`, `:367`, `:372-376`, `:442-454`

`.t4-sheetpad--top8` không có trong `t4.css` ⇒ rơi về `.t4-sheetpad` (8/16/16).

```css
.t4-row2 { display: flex; gap: var(--c45-v2-space-4); }
.t4-row2 > * { flex: 1 1 0; min-width: 0; }
.t4-row2--12 { gap: 12px; }
.t4-sheetpad { padding: 8px 16px 16px; }
.t4-fs-wrap { display: flex; flex-wrap: wrap; gap: 8px; }
.t4-fs-wrap .t4-chip { margin: 0; }
.t4-h3b { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-small2 { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-ibox--tone-primary { background: var(--c45-v2-surface-default); color: var(--c45-v2-action-primary-default); }
.t4-ibox--tone-neutral { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); }
.t4-ibox--tone-info { background: var(--c45-v2-surface-info); color: var(--c45-v2-text-info); }
.t4-ibox--tone-success { background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); }
.t4-ibox--tone-danger { background: var(--c45-v2-surface-danger); color: var(--c45-v2-text-danger); }
.t4-hf-title { margin: 0 0 4px; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-acthead { display: flex; align-items: center; gap: 16px; }
.t4-acthead > div { display: flex; flex-direction: column; }
.t4-acthead b { margin-bottom: 4px; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-acthead span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4-acthead span.is-muted { color: var(--c45-v2-text-muted); }
.t4-cardtitle { display: block; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4-diff { display: grid; grid-template-columns: 3fr 4fr 4fr; gap: 8px; font-size: var(--sh-fs-sm); line-height: 20px; }
.t4-diff > span { font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4-diff > b { padding-right: 8px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4-diff > b:last-child { padding-right: 0; }
.t4-diff > b.is-hi { font-weight: 700; color: var(--c45-v2-action-primary-default); }
.t4-diff--head > span { font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-muted); }
```

### CSS bảng nổi — `styles/t4.css:519-533`

```css
.t4wf-scrim { background: transparent; }
.t4wf { position: absolute; top: 210px; left: 467px; width: 680px; display: flex; flex-direction: column; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); box-shadow: 0 4px 12px rgb(14 17 22 / .08), 0 16px 40px rgb(14 17 22 / .12); font-family: var(--c45-v2-font-sans); }
.t4wf button { font-family: inherit; }
.t4wf :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t4wf-body { padding: 8px 20px; }
.t4wf-row { display: grid; grid-template-columns: 150px 1fr; align-items: center; gap: 12px; padding: 10px 0; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4wf-row:last-child { border-bottom: 0; }
.t4wf-row__t { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4wf-seg { justify-self: start; display: inline-flex; flex-wrap: wrap; padding: 3px; gap: 2px; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); }
.t4wf-seg__o { height: 30px; padding: 0 10px; border: 0; border-radius: 6px; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; white-space: nowrap; }
.t4wf-seg__o:hover { color: var(--c45-v2-text-primary); }
.t4wf-seg__o.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-brand); box-shadow: 0 1px 2px rgba(14,17,22,.08), 0 0 0 1px var(--c45-v2-border-default); }
.t4wf-foot { display: flex; align-items: center; gap: 8px; padding: 12px 20px; border-top: 1px solid var(--c45-v2-border-default); }
.t4wf-foot > span { flex: 1; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4wf-foot .t4-btn { height: 40px; }
```

### CSS web — `styles/t4.css:543-551` (đầu hộp, F3), `:751-797`

```css
.t4fd-scrim { z-index: 60; }
.t4fd { width: 640px; max-height: 92%; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); font-family: var(--c45-v2-font-sans); }
.t4fd button { font-family: inherit; }
.t4fd :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: 2px; }
.t4fd-head { flex: 0 0 auto; display: flex; align-items: center; justify-content: space-between; gap: 12px; padding: 14px 12px 14px 24px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4fd-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4fd-head p { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4fd-x { display: grid; place-items: center; width: 40px; height: 40px; padding: 0; border: 0; border-radius: 999px; background: transparent; color: var(--c45-v2-text-secondary); font-size: 20px; cursor: pointer; }
.t4fd-x:hover { background: var(--c45-v2-neutral-50); color: var(--c45-v2-text-primary); }
.t4hw { width: 1080px; height: 92%; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.16); overflow: hidden; font-family: var(--c45-v2-font-sans); }
.t4hw button { font-family: inherit; }
.t4hw :focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: -2px; }
.t4hw .t4fd-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4hw .t4fd-head p { margin: 0; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4hw-hl { display: flex; align-items: center; gap: 4px; min-width: 0; margin-left: -12px; }
.t4hw-tools { flex: 0 0 auto; display: flex; align-items: center; gap: 8px; padding: 12px 24px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4hw-search { flex: 1 1 340px; min-width: 300px; max-width: 380px; display: flex; }
.t4hw-search .t4-search { height: 40px; font-size: 18px; }
.t4hw-grow { flex: 1; }
.t4hw-seg { display: inline-flex; height: 40px; padding: 3px; gap: 2px; box-sizing: border-box; border: 1px solid var(--c45-v2-border-strong); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-neutral-50); }
.t4hw-seg button { padding: 0 12px; border: 0; border-radius: 6px; background: transparent; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t4hw-seg button.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: 0 1px 2px rgba(14,17,22,.08), 0 0 0 1px var(--c45-v2-border-default); }
.t4hw-tool { position: relative; display: inline-flex; align-items: center; gap: 6px; height: 40px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); font-size: var(--sh-fs-md); font-weight: 600; color: var(--c45-v2-text-primary); cursor: pointer; white-space: nowrap; }
.t4hw-tool:hover { background: var(--c45-v2-neutral-50); }
.t4hw-tool svg { width: 18px; height: 18px; color: var(--c45-v2-text-secondary); }
.t4hw-tool.is-active { border-color: var(--c45-v2-border-brand); background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t4hw-tool.is-active svg { color: var(--c45-v2-action-primary-default); }
.t4hw-dot { width: 8px; height: 8px; border-radius: 999px; background: var(--c45-v2-action-primary-default); }
.t4hw-tags { flex: 0 0 auto; display: flex; flex-wrap: wrap; align-items: center; gap: 8px; padding: 10px 24px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4hw-tags .t4-btn--sm { margin: 0; }
.t4hw-th, .t4hw-tr { display: grid; grid-template-columns: 112px 124px 128px 172px 190px minmax(0, 1fr); align-items: center; column-gap: 14px; padding: 0 24px; }
.t4hw-th { flex: 0 0 auto; padding-block: 8px; background: var(--c45-v2-neutral-50); border-bottom: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4hw-tb { flex: 1; min-height: 0; overflow-y: auto; }
.t4hw-tr { min-height: 56px; padding-block: 8px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4hw-at { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4hw-act { display: flex; align-items: center; gap: 8px; }
.t4hw-act b { font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4hw-who { display: flex; flex-direction: column; font-size: var(--sh-fs-md); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t4hw-who small { font-size: var(--sh-fs-xs); line-height: 18px; color: var(--c45-v2-text-muted); }
.t4hw-foot { flex: 0 0 auto; margin-top: auto; padding: 10px 24px; border-top: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4hw-state { flex: 1; display: flex; flex-direction: column; align-items: center; justify-content: center; gap: 4px; padding: 32px; text-align: center; }
.t4hw-st { margin: 12px 0 0; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4hw-sd { margin: 0 0 16px; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4hw-state .t4-btn { height: 40px; }
/* Bộ lọc lịch sử web — bảng nổi dưới nút "Bộ lọc" của hộp lịch sử (history-web.js webHistoryFilterPanel), dùng lại .t4wf-* */
.t4wf.t4hfp { top: 182px; left: 483px; width: 640px; }
.t4hfp .t4wf-row { grid-template-columns: 130px 1fr; }
/* Lịch sử web: cột giá trước → sau, hiệu lực, lý do (thay sheet "Chi tiết hoạt động") */
.t4hw-price { display: flex; flex-wrap: wrap; align-items: baseline; gap: 2px 6px; font-family: var(--c45-v2-font-mono); font-size: var(--sh-fs-md); line-height: 22px; }
.t4hw-price b { font-weight: 700; color: var(--c45-v2-text-primary); }
.t4hw-old { font-weight: 500; color: var(--c45-v2-text-muted); text-decoration: line-through; }
.t4hw-arr { font-family: var(--c45-v2-font-sans); color: var(--c45-v2-text-muted); }
.t4hw-eff { display: flex; flex-direction: column; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t4hw-eff small { font-size: var(--sh-fs-xs); line-height: 18px; color: var(--c45-v2-text-muted); }
.t4hw-why { font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t4hw-why.is-none { font-style: italic; color: var(--c45-v2-text-muted); }
```

### CSS iPhone — `styles/t4.css:986-992`, `:1024-1025` (khung `.t4md`, F5), `:1049-1052` (chấm), `:1076-1116`

```css
.t4md { position: relative; display: flex; flex-direction: column; height: 100%; background: var(--c45-v2-surface-canvas); }
.t4md .t4md-bar { flex: 0 0 auto; display: flex; align-items: center; gap: 4px; height: 52px; padding: 0 4px; background: var(--c45-v2-surface-default); border-bottom: 1px solid var(--c45-v2-border-default); }
.t4md .t4md-bar h1 { flex: 1; margin: 0; font-size: 17px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4md .t4md-back { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; background: none; color: var(--c45-v2-text-primary); font-size: 22px; cursor: pointer; }
.t4md .t4md-text { min-height: 44px; padding: 0 12px; border: 0; background: none; font: inherit; font-size: 16px; font-weight: 700; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4md .t4md-scroll { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding: 0 16px 24px; }
.t4md .t4md-scroll::-webkit-scrollbar { display: none; }
.t4md .t4md-cap { margin: 20px 4px 6px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4md .t4md-group { background: var(--c45-v2-surface-default); border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); overflow: hidden; }
.t4md .t4md-hdot { flex: 0 0 28px; display: grid; place-items: center; width: 28px; height: 28px; border-radius: var(--c45-v2-radius-pill); font-size: 14px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); }
.t4md .t4md-hdot.is-primary, .t4md .t4md-hdot.is-success { background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); }
.t4md .t4md-hdot.is-danger { background: var(--c45-v2-danger-50); color: var(--c45-v2-text-danger); }
.t4md .t4md-hdot.is-info { background: var(--c45-v2-info-50); color: var(--c45-v2-info-500); }
/* PR-10 Lịch sử giá riêng — iPhone (history.js historyPage, chốt qua Impeccable Live 2026-12-04): nhóm theo tháng; dùng chung khung .t4md */
.t4mh .t4mh-f { position: relative; }
.t4mh .t4mh-f.is-on { color: var(--c45-v2-text-brand); }
.t4mh .t4mh-f i { position: absolute; top: 10px; right: 10px; width: 8px; height: 8px; border: 1.5px solid var(--c45-v2-surface-default); border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-action-primary-default); }
.t4mh .t4mh-q { flex: 1; display: flex; align-items: center; gap: 8px; height: 40px; margin-right: 8px; padding: 0 4px 0 12px; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-muted); font-size: 16px; }
.t4mh .t4mh-q input { flex: 1; min-width: 0; border: 0; background: none; font: inherit; font-size: var(--sh-fs-md); color: var(--c45-v2-text-primary); outline: none; }
.t4mh .t4mh-q button { display: grid; place-items: center; width: 32px; height: 32px; padding: 0; border: 0; background: none; color: var(--c45-v2-text-muted); font-size: 16px; }
.t4mh .t4mh-ctx { display: flex; flex-direction: column; margin: 16px 4px 0; }
.t4mh .t4mh-ctx b { font-size: 16px; line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mh .t4mh-ctx span { font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t4mh .t4mh-seg { display: flex; gap: 2px; margin-top: 12px; padding: 3px; border-radius: 10px; background: var(--c45-v2-neutral-150); }
.t4mh .t4mh-seg button { flex: 1; min-height: 36px; border: 0; border-radius: 8px; background: none; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); cursor: pointer; }
.t4mh .t4mh-seg button.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-primary); box-shadow: 0 1px 2px rgba(15, 23, 42, .08); }
.t4mh .t4mh-seg small { font-size: 11px; color: var(--c45-v2-text-muted); font-variant-numeric: tabular-nums; }
.t4mh .t4mh-on { display: flex; align-items: center; gap: 8px; margin-top: 10px; padding: 6px 4px 6px 12px; border-radius: 10px; background: var(--c45-v2-surface-brand); font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
.t4mh .t4mh-on span { flex: 1; min-width: 0; }
.t4mh .t4mh-on b { font-weight: 600; color: var(--c45-v2-text-brand); }
.t4mh .t4mh-on button { min-height: 32px; padding: 0 8px; border: 0; background: none; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4mh .t4mh-meta { display: flex; align-items: center; justify-content: space-between; margin-top: 8px; padding: 0 4px; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4mh .t4mh-meta button { display: inline-flex; align-items: center; gap: 4px; min-height: 36px; padding: 0; border: 0; background: none; font: inherit; font-size: var(--sh-fs-xs); font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4mh .t4mh-meta + .t4md-cap { margin-top: 4px; }
.t4mh .t4mh-list { margin: 0; padding: 4px 0; list-style: none; }
.t4mh .t4mh-row { display: flex; align-items: stretch; gap: 12px; padding: 0 12px 0 16px; color: var(--c45-v2-text-muted); cursor: pointer; }
.t4mh .t4mh-rail { display: flex; flex-direction: column; align-items: center; padding-top: 12px; }
.t4mh .t4mh-rail i { flex: 1; width: 2px; margin-top: 4px; background: var(--c45-v2-border-default); }
.t4mh .t4mh-main { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; padding: 12px 0; }
.t4mh .t4mh-top { display: flex; justify-content: space-between; gap: 8px; }
.t4mh .t4mh-top b { font-size: var(--sh-fs-md); line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4mh .t4mh-top time { flex: 0 0 auto; font-size: var(--sh-fs-xs); line-height: 20px; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4mh .t4mh-sum { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-primary); font-variant-numeric: tabular-nums; }
.t4mh .t4mh-main small { font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
.t4mh .t4mh-row > svg { align-self: center; font-size: 16px; }
.t4mh .t4mh-end { margin: 16px 0 0; text-align: center; font-size: var(--sh-fs-xs); color: var(--c45-v2-text-muted); }
.t4mh .t4mh-more { display: flex; justify-content: center; margin-top: 16px; }
.t4mh .t4mh-skel { display: flex; flex-direction: column; gap: 12px; padding-top: 16px; }
.t4mh .t4mh-state { display: flex; flex-direction: column; align-items: center; gap: 6px; padding: 40px 24px; text-align: center; }
.t4mh > .t4mh-state { flex: 1; justify-content: center; }
.t4mh .t4mh-sic { display: grid; place-items: center; width: 56px; height: 56px; margin-bottom: 6px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 26px; }
.t4mh .t4mh-sic.is-danger { background: var(--c45-v2-danger-50); color: var(--c45-v2-text-danger); }
.t4mh .t4mh-state b { font-size: 16px; line-height: 22px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mh .t4mh-state p { max-width: 280px; margin: 0 0 12px; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); }
```

### Token CSS → Flutter (thêm vào bảng T4-F1 / F3 / F5)

| CSS | Flutter |
|---|---|
| `surface-canvas` (nền trang iPhone) | `colors.background` |
| `neutral-150` (nền nút chuyển, ô tìm iPhone, vòng trạng thái neutral) | `VColors.neutral150` |
| `neutral-50` (nền phân đoạn web, đầu bảng) | `VColors.neutral50` |
| `border-strong` (viền phân đoạn web), `border-input` (nút công cụ) | `colors.borderStrong`, `colors.borderInput` (**kiểm** tên trong `VColorScheme`; không có → `VColors.neutral300` / `colors.borderDefault`, ghi ở Kết quả) |
| `surface-brand` / `border-brand` / `text-brand` (nút "Bộ lọc" đang lọc, "Đang lọc") | `colors.surfaceBrand` / `colors.borderBrand` / `colors.textBrand` |
| `danger-50` / `text-danger` (vòng lỗi iPhone, chấm đỏ) | `colors.dangerBg` / `colors.danger` |
| `info-50` / `info-500` (chấm info) | `VColors.blue50` / `colors.info` |
| `surface-info` / `surface-success` / `surface-danger` (ô icon web) | theo `VIconBox(tone)` |
| `--sh-fs-xs` 12, `sm` 13, `md` 14, 16, `h3` 18 | `VTypography.caption` / `bodySmall` / `bodyDefault` / `bodyLarge` / `headingH3` (`height`, `fontWeight` theo dòng CSS, comment `// t4.css:<dòng>`) |
| 11 px (số trên nút chuyển) | `VTypography.caption.copyWith(fontSize: 11, height: 14 / 11)` |
| 17 px w700 (tiêu đề thanh iPhone) | như F5: `bodyLarge.copyWith(fontSize: 17, height: 24 / 17, fontWeight: w700)` // t4.css:988 |
| mono 14/22 (cột giá) | `VTypography.bodyDefaultMono.copyWith(height: 22 / 14)` |
| `text-decoration: line-through` (giá cũ) | `TextDecoration.lineThrough`, `decorationColor: textMuted` |
| `font-variant-numeric: tabular-nums` | `fontFeatures: [FontFeature.tabularFigures()]` |
| bo 10 (nút chuyển, "Đang lọc", ô tìm iPhone), 8 (ô nút chuyển), 6 (ô phân đoạn web) | `BorderRadius.circular(10 / 8 / 6)` // t4.css:1086, 1087, 762 |
| bóng ô chọn `0 1 2 rgba(14,17,22,.08)` | `BoxShadow(offset: Offset(0, 1), blurRadius: 2, color: VColors.neutral900.withValues(alpha: .08))` |

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t4md.t4mh` | `PriceRuleHistoryNarrow` (Q8), `Key('price_rule_history_narrow')` |
| `.t4md-bar` (thường) | như F5 `.t4md-bar`: `Container(h 52, đệm ngang 4, nền surface, gạch dưới)` `Row` khe 4: ← 44 (`Key btn_price_rule_history_back`) · `Expanded(Text('Lịch sử', 17/24 w700))` · (sẵn sàng) nút 44 `VIcon(search, 22)` `Semantics('Tìm')` `Key btn_price_rule_history_search` · nút 44 `VIcon(tune, 22)` (`textBrand` khi lọc) + chấm 8 `primary` viền 1.5 `surface` tại top 10 / right 10, `Semantics('Lọc lịch sử')` `Key btn_price_rule_history_filter` |
| `.t4mh-bar--search` / `.t4mh-q` | ← 44 · `Expanded(Container(h 40, lề phải 8, đệm trái 12 phải 4, bo 10, nền neutral150))` `Row` khe 8: `VIcon(search, 16, textMuted)` · `Expanded(TextField(controller, autofocus, 14 textPrimary, không viền, Key input_price_rule_history_search, Semantics 'Tìm theo việc hoặc người thực hiện'))` · nút 32 `VIcon(close, 16, textMuted)` `Key btn_price_rule_history_search_clear` |
| `.t4mh-ctx` | `Padding(lề trên 16, ngang 4)` `Column(start)`: tên khách 16/22 w700 · "SP · ĐV" 13/18 `textSecondary`; cả hai **xuống dòng** (không `maxLines`) |
| `.t4mh-seg` | `PriceRuleHistoryQuickSegment(wide: false, counts)` (Q12) |
| `.t4mh-on` | `Container(lề trên 10, đệm 6/4/6/12, bo 10, nền surfaceBrand)` `Row` khe 8: `Expanded(Text.rich('Đang lọc: ' + nhãn w600 textBrand, 13/18 textSecondary))` · `TextButton` min h 32 đệm ngang 8 "Xóa lọc" 13 w600 `textBrand`, `Key btn_price_rule_history_clear_filters` |
| `.t4mh-meta` | `Padding(lề trên 8, ngang 4)` `Row(spaceBetween)`: `priceRuleHistoryCountText(n, wide: false)` 12 `textSecondary` tabular · `InkWell` min h 36 `Row` khe 4: "Mới nhất trước" / "Cũ nhất trước" 12 w600 `textBrand` + `VIcon(swapVert, 14, textBrand)`, `Key btn_price_rule_history_order` |
| `.t4md-cap` (tháng) | như F5: `Padding(20/4/6/4)` (dòng đầu sau `.t4mh-meta`: lề trên 4, `:1096`) caption 12/16 w600 `textSecondary`, `Semantics(header)` |
| `.t4md-group` + `.t4mh-list` | `Container(viền borderDefault, bo card, nền surface)` `ClipRRect` → `Padding(dọc 4)` `Column` các dòng Q9 |
| `.t4mh-row` | Q9 |
| `.t4mh-end` | lề trên 16, canh giữa, caption `textMuted`: "Đã hiện toàn bộ lịch sử" / Q10 |
| `.t4mh-skel` | Q13 |
| `.t4mh-state` / `.t4mh-sic` | Q13 |
| sheet lọc iPhone | `price_rule_history_filter_sheet.dart` (Q22), hình cũ |
| sheet hoạt động | `price_rule_activity_detail_sheet.dart` (Q11), hình cũ |
| `.t4hw` | `PriceRuleHistoryWide` (Q15), `Key('price_rule_history_wide')` trong `PricingSubroutePage(1080, .92)` |
| `.t4fd-head` + `.t4hw-hl` | `PricingDialogFrame` + `onBack` (Q16); × `Key btn_price_rule_history_close` (**kiểm** frame cho đặt khoá ×; không thì bọc `KeyedSubtree`) |
| `.t4hw-tools` / `.t4hw-search` / `.t4hw-seg` / `.t4hw-tool` / `.t4hw-dot` | Q17, Q12 |
| `.t4hw-tags` | Q18 |
| `.t4hw-th` / `.t4hw-tr` / `.t4hw-at` / `.t4hw-act` / `.t4hw-who` / `.t4hw-price` / `.t4hw-old` / `.t4hw-arr` / `.t4hw-eff` / `.t4hw-why` | Q19, Q20 |
| `.t4hw-tr--skel` | `skelRow`: `VSkeleton` 12×100 bo 4 · (28×28 tròn + 14×60) · 14×100 · 14×120 · 12×130 · 12×70 % |
| `.t4hw-foot` | Q15 |
| `.t4hw-state` | Q13 |
| `.t4wf.t4hfp` | Q21 |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| `PriceRuleHistoryCubit.fetchHistory` + tải thêm khi cuộn | Trang 1 (50) + chi tiết; cuộn tới cuối gọi trang tiếp | `load()` tải hết (Q1) — **đổi có chủ đích** | Task 0 `t0_history_first_call` (chi tiết + lịch sử đều được gọi với `ruleId`); Task 1 `loads all pages` |
| Lỗi khi tải thêm | Cả màn thành lỗi, mất danh sách | Không còn tải thêm (Q1) | — |
| `_PriceRuleHistoryViewState._filtered` | quick / loại / người / thời gian / tìm / đảo trên dòng đã tải | `priceRuleHistoryApply` (Q4); **bỏ người** | `b2_filter_type_disabled`, `b2_filter_7_days`, `b2_search_actor`, `b2_quick_price_edit` → chép kỳ vọng sang Task 1 (hàm thuần) + Task 3 / 4 (qua UI hai khổ). `b2_filter_actor`, `t93_history_actor_options_from_data` → **xoá** (bỏ lọc theo người), comment lý do ở Kết quả |
| `PriceRuleHistoryFilterSheet` | 3 nhóm (loại, người, thời gian) | 2 nhóm (Q22) | `h7_history_filter_sheet_options` sửa: không có "Người thực hiện", có đủ loại / thời gian |
| Chip nhanh "Tất cả \| Sửa giá" | 2 chip | Nút chuyển 3 ô (Q12) | `h7_history_quick_chips` sửa kỳ vọng: 3 ô, nhãn theo khổ |
| `PriceRuleActivityDetailSheet` | Hàng "Chênh lệch giá sàn" + banner theo quyền chung | Q11 | `history_page_activity_sheet_shows_floor_diff` → đổi thành `activity_sheet_hides_floor_diff` (**đổi có chủ đích**); `h7_no_source_order_block` giữ |
| `PriceRuleHistoryState` (5 lớp) | `Loaded` / `Loading(isFirstLoad)` / `NoPermission` / `Error` | Một lớp + `status` (Q2) | `history_error_message_by_code`, `history_no_permission_stops_paging` → sửa theo `status`, giữ câu; `history_loaded_keeps_sensitive_permission` → **xoá** (bỏ cờ) |
| `PricingHistoryPage` + `VPageScaffold` | Thanh ‹ + phụ đề tên khách | Narrow / Wide | `wgt_e02_u10_fr01_01` (khoá giữ, đổi `find.byType(PriceRuleHistoryView)` → `price_rule_history_narrow`), `wgt_e02_u10_fr01_02` giữ chữ |
| e2e `detail opens history timeline` | Đi qua "Thao tác" (đã đổi ở F5) | Lối `btn_price_rule_detail_history` | Giữ kỳ vọng `wgt_e02_u10_fr01_01`, đổi tiêu đề tìm theo khổ ("Lịch sử" iPhone) — comment `// T4-F6 Q8` |

## Review Focus

1. **Lịch sử dài hơn một trang:** fake trả 230 dòng (3 trang 100) → đủ 230 dòng, "230 hoạt động"; tìm / lọc / đảo trên đủ 230; nút chuyển đếm đúng. 1.050 dòng → dừng ở 1.000, câu Q10. Test Task 1 `loads all pages`, `stops at cap`; Task 3 `long history counts`.
2. **Giờ Việt Nam:** hoạt động `2026-09-30T17:30:00Z` (= 01/10 00:30 ICT) nằm ở "Tháng 10/2026", giờ dòng "01/10 · 00:30". Test Task 1 `group by month uses ICT`.
3. **Dữ liệu thật của tắt / bật lại:** web không hiện "Không giới hạn – Không giới hạn", iPhone không có dòng tóm tắt rỗng, sheet không có bảng "—". Test Task 1 `period cell without dates`, Task 2 `sheet hides compare for disabled`, Task 4 `real shape rows`.
4. **Tìm theo chữ đang thấy:** gõ "tắt giá" → ra dòng "Tắt giá riêng" (iPhone), gõ "tắt" → ra cả web. Test Task 1 `query matches detail label`.
5. **Đổi khổ giữ bộ lọc:** 1280 lọc "Sửa giá" + từ khoá "lan" → kéo về 390: nút chuyển, "Đang lọc", chữ tìm còn; không gọi lại máy chủ. Test Task 5 `resize keeps filters`.
6. **Rời đúng chỗ:** mở thẳng `/pricing/r1/history` → ← về `/pricing/r1`; web × về `/pricing`, Esc về `/pricing/r1`. Test Task 5 `back and close`.
7. **840 × 800 và 320 × 568 chữ 1.3:** không tràn. Test Task 3 `narrow fits small screen`, Task 4 `fits 840`.

---

### Task 0: Chuẩn bị + test giữ hành vi

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f6_behavior_preservation_test.dart`

- [ ] **Step 1: Kiểm phụ thuộc** — T4-F2, F3, F5 "Làm ✅". Phải có: `PricingSegmentedChoice` (F2 Q10), bảng nổi `MenuAnchor` của F2 (Q8), route `history` trong `PricingSubroutePage(maxWidth: 1080, maxHeightFactor: 0.92)` ở root navigator (F3 Q2c), `PricingDialogFrame` (F3 Q15), `priceRuleRecentLine` (F5 Q14), `PriceRuleHistoryShared` còn (F5 Q21), lối `btn_price_rule_detail_history` (F5 Q22). Thiếu → dừng, báo người dùng.
- [ ] **Step 2: Viết test chạy trên code hiện tại** (`buildPricingRouter` của `pricing_e2e_harness.dart` + `fake_customer_price_rule_repository.dart`; 390 × 844, mở `/pricing/fake-rule-1/history`):

```dart
testWidgets('t0_history_first_call', …)   // calls có getDetail(ruleId: 'fake-rule-1') và getHistory(ruleId: 'fake-rule-1', cursor: null)
testWidgets('t0_history_texts', …)        // denied → 'Bạn không có quyền xem lịch sử giá riêng' + 'Quay lại'; lỗi → 'Không tải được lịch sử' + 'Thử lại'; rỗng → 'Chưa có lịch sử thay đổi' + 'Quay lại chi tiết'
testWidgets('t0_quick_price_edit_includes_created', …) // chọn "Sửa giá" → còn dòng tạo + sửa, mất dòng tắt
testWidgets('t0_search_by_actor', …)      // gõ tên người → chỉ dòng của người đó
```

- [ ] **Step 3: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f6_behavior_preservation_test.dart`. Ghi số ca vào Kết quả.

### Task 1: Logic — bộ lọc, hàm thuần, trạng thái, cubit

**Files:**
- Create: `apps/erp/lib/features/pricing/logic/price_rule_history_filter.dart` (Q3), `logic/price_rule_history_view.dart` (Q4)
- Modify: `logic/price_rule_history_state.dart` (Q2), `logic/price_rule_history_cubit.dart` (Q1, Q5)
- Modify: `test/features/pricing/support/fake_customer_price_rule_repository.dart` + `fake_pricing_backend.dart`: thêm kịch bản `historyLong` (số dòng truyền vào fake, phân trang theo `limit` / `cursor`). **Sửa kèm** 🔧: `historyMixedSources` (mặc định của fake, `fake_pricing_backend.dart:231-237`) luôn trả `nextCursor: 'page-1-cursor'` bất kể cursor ⇒ với tải hết sẽ lặp tới trần và nhân bản dòng. Đổi: cursor `null` → trang hiện có + `'page-1-cursor'`; cursor `'page-1-cursor'` → `_historyOlderItem()` + `nextCursor: null` (ca cũ kiểm tải thêm vẫn có dữ liệu trang 2). Grep các kịch bản lịch sử khác: trang cuối phải `nextCursor: null`, `support/pricing_detail_dto_builder.dart` (hàm dựng `CustomerPriceRuleActivityDto` theo dạng thật: `activityCreated(...)`, `activityUpdated(...)`, `activityDisabled(...)`, `activityReenabled(...)`)
- Test: Create `test/features/pricing/logic/price_rule_history_view_test.dart`, `test/features/pricing/logic/price_rule_history_cubit_test.dart`; Modify `test/features/pricing/logic/price_rule_history_sg06_test.dart` (phần cubit / state, Bảng "Đang làm gì")

**Interfaces:**
- Produces: mọi tên ở Q2–Q5; `kPriceRuleHistoryCap`.

- [ ] **Step 1: Test (đỏ)**

```dart
// price_rule_history_view_test.dart — now = 22/11/2026 09:41 ICT, 5 dòng data.js dạng thật
test('quick filters', …)          // priceEdit → a5, a2, a1; toggle → a4, a3; all → 5
test('type filters', …)           // updated → a5, a2; disabled → a3
test('time filters', …)           // days90 → a5 (05/10); days30 → 0; all → 5; mốc biên: createdAt = now − 7 ngày đúng giây → không lấy (isAfter)
test('query matches detail label', …) // 'tắt giá' → a3; 'TẮT' → a3; 'đức' → a4, a3; 'giá sàn' → rỗng; '  ' → 5
test('order', …)                  // newestFirst false → a1 … a5
test('quick counts follow filters', …) // query 'đức' → {all: 2, priceEdit: 0, toggle: 2}; type updated + days90 → {all: 1, priceEdit: 1, toggle: 0}
test('group by month uses ICT', …)     // 2026-09-30T17:30Z → 'Tháng 10/2026'; thứ tự nhóm giữ; data.js → ['Tháng 10/2026', 'Tháng 9/2026', 'Tháng 7/2026'] với 1 / 2 / 2 dòng
test('row time', …)               // 2026-10-05T03:21Z → '05/10 · 10:21'
test('price cell', …)             // a5 → (old '110.000đ', current '105.000đ'); a1 → (null, '115.000đ'); a3 thật → (null, '—'); updated giá không đổi → (null, giá)
test('period cell without dates', …)   // a3 / a4 thật → ('—', null); a1 → ('01/07/2026 – 31/12/2026', null); a2 → ('01/07/2026 – Không giới hạn', 'Trước: 01/07/2026 – 31/12/2026'); updated chỉ đổi từ ngày → có 'Trước: …'
test('count text', …)             // 5 → '5 hoạt động' / '5 kết quả'

// price_rule_history_cubit_test.dart — fake repository
test('loads all pages', …)        // 230 dòng → getHistory gọi 3 lần, limit 100, cursor nối đúng; items 230; truncated false
test('stops on bad paging', …)    // fake trả lại cùng cursor / trang rỗng có cursor → dừng sau 2 lần gọi, không nhân bản
test('no emit after close', …)    // close() giữa hai trang → không ném StateError
test('mixed sources two pages', …) // kịch bản mặc định → 2 lần gọi, đủ dòng hai trang
test('stops at cap', …)           // 1.050 dòng → 10 lần gọi, items 1.000, truncated true
test('loads detail and history together', …) // rule có; status loaded
test('no permission from history', …) // NO_PERMISSION → noPermission
test('error keeps message', …)    // VALIDATION / NOT_FOUND / lạ → câu như ca history_error_message_by_code
test('filters do not call server', …) // setQuick / applyAdvanced / setQuery / toggleOrder / resetAll → số lần gọi không đổi; filter đúng
test('clear actions', …)          // clearType chỉ bỏ loại; clearAdvanced bỏ loại + thời gian, giữ quick + query; resetAll về mặc định, giữ newestFirst
test('retry reloads', …)          // lỗi → retry → loaded
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/logic/price_rule_history_view_test.dart test/features/pricing/logic/price_rule_history_cubit_test.dart`
- [ ] **Step 3: Cài đặt** Q1–Q5. Tạm sửa `pricing_history_page.dart` / `price_rule_history_view.dart` cho biên dịch (đọc `state.status`), sẽ thay ở Task 5.
- [ ] **Step 4: Sửa `price_rule_history_sg06_test.dart`** phần cubit / state theo Bảng "Đang làm gì" (comment `// T4-F6 Q<n>`).
- [ ] **Step 5: Chạy, xanh** — lệnh Step 2 + `flutter test test/features/pricing/logic/price_rule_history_sg06_test.dart` + `dart analyze lib/features/pricing test/features/pricing`

### Task 2: Sheet iPhone — lọc + chi tiết hoạt động

**Files:**
- Modify: `presentation/widgets/price_rule_history_filter_sheet.dart` (Q22), `presentation/widgets/price_rule_activity_detail_sheet.dart` (Q11)
- Test: Create `test/features/pricing/presentation/widgets/history/price_rule_history_sheets_test.dart`

**Interfaces:**
- Produces: `PriceRuleHistoryFilterSheet.show(context, {type, time}) → Future<({PriceRuleHistoryType type, PriceRuleHistoryTime time})?>`; `PriceRuleActivityDetailSheet.show({required context, required activity, VoidCallback? onViewRuleDetail})`.

- [ ] **Step 1: Test (đỏ)** — 390 × 844:

```dart
testWidgets('filter sheet groups', …)        // 'Bộ lọc lịch sử', 'Loại hoạt động', 'Thời gian'; không 'Người thực hiện'; 5 + 4 chip
testWidgets('filter sheet apply and reset', …) // chọn 'Sửa giá' + '30 ngày gần đây' → Áp dụng → (updated, days30); Đặt lại → (all, all)
testWidgets('activity sheet updated', …)     // a5: 'Sửa giá riêng', '05/10/2026 10:21 · Nguyễn Thị Lan', 'Nguồn: Tạo thủ công'; 'Giá riêng' 110.000đ → 105.000đ; 'Theo hợp đồng đại lý Q4'; không 'Chênh lệch giá sàn'
testWidgets('activity sheet created', …)     // a1: 'Ngày bắt đầu' Trước '—', Sau '01/07/2026'; 'Không có ghi chú' nghiêng
testWidgets('sheet hides compare for disabled', …) // a3 thật: không 'So sánh trước / sau'; có 'Khách tạm ngưng nhập hàng'
testWidgets('sensitive banner per activity', …)    // sensitiveValuesHidden true → 'Quyền hạn chế'; false → không
testWidgets('view rule detail', …)           // 'Xem chi tiết giá riêng >' → sheet đóng + onViewRuleDetail 1 lần
```

- [ ] **Step 2: Chạy đỏ → cài đặt → chạy xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/history/price_rule_history_sheets_test.dart`

### Task 3: iPhone — `PriceRuleHistoryNarrow`

**Files:**
- Create: `presentation/widgets/history/price_rule_history_narrow.dart`, `widgets/history/price_rule_history_quick_segment.dart` (Q12), `widgets/history/price_rule_activity_dot.dart` (Q14; chuyển từ F5 nếu có), `widgets/history/price_rule_history_state_view.dart` (Q13, hai kiểu `wide`)
- Test: Create `test/features/pricing/presentation/widgets/history/price_rule_history_narrow_test.dart`

**Interfaces:**
- Produces: `PriceRuleHistoryNarrow({required PriceRuleHistoryState state, required List<CustomerPriceRuleActivityDto> visible, required Map<PriceRuleHistoryQuick, int> quickCounts, required TextEditingController queryController, required VoidCallback onBack, required VoidCallback onRetry, required ValueChanged<PriceRuleHistoryQuick> onQuick, required void Function(PriceRuleHistoryType, PriceRuleHistoryTime) onApplyAdvanced, required VoidCallback onClearAdvanced, required VoidCallback onToggleOrder, required VoidCallback onResetAll, required VoidCallback onClearQuery, required ValueChanged<CustomerPriceRuleActivityDto> onOpenActivity})`. Narrow tự mở sheet lọc (Q22) rồi gọi `onApplyAdvanced`.

- [ ] **Step 1: Test (đỏ)** — 390 × 844, now 22/11/2026, dữ liệu dạng thật:

```dart
testWidgets('loaded layout', …)        // 'Lịch sử'; 🔍 + lọc; tên khách + 'Amoxicillin 500mg · Hộp' một lần; ô 'Tất cả 5', 'Đổi giá 3', 'Bật / tắt 2'; '5 hoạt động'; 'Mới nhất trước'; 'Tháng 10/2026', 'Tháng 9/2026', 'Tháng 7/2026'; '05/10 · 10:21'; '110.000đ → 105.000đ'; 'Đã hiện toàn bộ lịch sử'
testWidgets('real shape rows', …)      // a4 'Bật lại giá riêng' không có dòng tóm tắt; a3 tóm tắt 'Khách tạm ngưng nhập hàng'
testWidgets('quick and filter bar', …) // chạm quick toggle → onQuick(toggle); state isFiltered → 'Đang lọc: Sửa giá · 90 ngày gần đây' + 'Xóa lọc' → onClearAdvanced; chấm lọc chỉ khi isFiltered (quick khác all không có chấm)
testWidgets('search mode', …)          // chạm 🔍 → ô tìm; gõ → controller; × → onClearQuery, ô còn; ← → onClearQuery + thanh thường, onBack KHÔNG gọi
testWidgets('no result', …)            // query 'giá sàn' → 'Không tìm thấy hoạt động phù hợp' + 'Không có hoạt động nào khớp “giá sàn”. …' + 'Xóa từ khóa' → onClearQuery; không query, quick toggle rỗng → 'Thử bỏ bớt điều kiện lọc.' + 'Xóa lọc' → onResetAll
testWidgets('states', …)               // loading → price_rule_history_skeleton, không 🔍; noPermission → 'Quay lại' → onBack; error 'Thử lại' → onRetry; empty → 'Quay lại chi tiết', không nút chuyển
testWidgets('order toggle', …)         // chạm btn_price_rule_history_order → onToggleOrder; newestFirst false → 'Cũ nhất trước'
testWidgets('row opens activity', …)   // chạm price_rule_history_row_a5 → onOpenActivity(a5)
testWidgets('truncated note', …)       // truncated → 'Chỉ hiện 1.000 hoạt động gần nhất.'
testWidgets('long history counts', …)  // 230 dòng → '230 hoạt động', 'Tất cả 230'
testWidgets('long name wraps', …)      // 'Dầu tắm trị ve rận cho chó mèo 250ml · Chai' → takeException null (README 65)
testWidgets('narrow fits small screen', …) // 320×568 textScaler 1.3 → takeException null
```

- [ ] **Step 2: Chạy đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/history/price_rule_history_narrow_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → iPhone", bảng ánh xạ, Q8–Q10, Q12–Q14.
- [ ] **Step 4: Chạy xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 4: Web — `PriceRuleHistoryWide` + bảng nổi lọc

**Files:**
- Create: `presentation/widgets/history/price_rule_history_wide.dart` (Q15, Q17–Q20), `widgets/history/price_rule_history_filter_panel.dart` (Q21)
- Modify: `presentation/widgets/form/pricing_dialog_frame.dart` (Q16); (nếu tách khung) Create `widgets/filter/pricing_filter_panel_frame.dart` + Modify bảng nổi F2
- Test: Create `test/features/pricing/presentation/widgets/history/price_rule_history_wide_test.dart`; chạy lại test frame (F3) và bảng nổi (F2)

**Interfaces:**
- Produces: `PriceRuleHistoryWide({…như Narrow trừ onOpenActivity, required VoidCallback onClose, required VoidCallback onClearType, required VoidCallback onClearTime})`; `PriceRuleHistoryFilterPanelAnchor` (Q21); `PricingDialogFrame.onBack`.

- [ ] **Step 1: Test (đỏ)** — `PricingSubrouteScope(isDialog: true)` + `ConstrainedBox(maxWidth 1080, maxHeight 736)`, 1280 × 800:

```dart
testWidgets('loaded layout', …)       // 'Lịch sử giá riêng' + 'Công ty TNHH Thú y An Phát · Amoxicillin 500mg · Hộp'; ← và ×; ô tìm gợi ý 'Tìm theo hành động, người thực hiện...'; 'Tất cả' 'Sửa giá' 'Bật / tắt' (không số); 'Bộ lọc'; 'Mới nhất trước'; 6 tiêu đề cột; a5 '05/10/2026' '10:21' 'Sửa giá' 'Nguyễn Thị Lan' 'Tạo thủ công' '110.000đ' (gạch ngang) '105.000đ' '01/07/2026 – Không giới hạn' 'Theo hợp đồng đại lý Q4'; '5 kết quả'; hộp cao bằng maxHeight
testWidgets('real shape rows', …)     // a3 / a4: cột giá '—', hiệu lực '—'; a1 'Không có ghi chú' nghiêng; a2 có 'Trước: 01/07/2026 – 31/12/2026'
testWidgets('tags row', …)            // isFiltered (updated, days90) → chip 'Sửa giá', '90 ngày gần đây' có xoá → onClearType / onClearTime; 'Xóa lọc' → onClearAdvanced; nút 'Bộ lọc' kiểu đang lọc + chấm
testWidgets('quick does not light filter', …) // quick toggle, không lọc → không chấm, không hàng chip
testWidgets('filter panel', …)        // chạm btn_price_rule_history_filter → price_rule_history_filter_panel rộng 640 ±1; 'Đang chọn 0 bộ lọc'; chọn 'Sửa giá' → 'Đang chọn 1 bộ lọc'; Đặt lại → 0, panel còn; Áp dụng → onApplyAdvanced(updated, all), panel đóng; mở lại → nháp = applied; Esc → đóng, không gọi
testWidgets('panel position', …)      // mép phải panel = mép phải btn_price_rule_history_filter + 119 ±4; đỉnh panel = đáy nút + 8 ±4
testWidgets('states', …)              // loading → skeleton 5 dòng, không phụ đề, không chân; noPermission → không công cụ, 'Quay lại' → onBack; error 'Thử lại' → onRetry; empty → công cụ còn, không đầu bảng, 'Quay lại chi tiết'; no-result → 'Không tìm thấy lịch sử phù hợp' + 'Đặt lại bộ lọc' → onResetAll
testWidgets('back and close buttons', …) // ← → onBack; × → onClose
testWidgets('fits 840', …)            // hộp 808 rộng: bảng cuộn ngang, takeException null; chữ 1.3 không tràn
```

- [ ] **Step 2: Chạy đỏ → cài đặt** (Code web, bảng ánh xạ, Q12, Q13, Q15–Q21) **→ chạy xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/history/price_rule_history_wide_test.dart` + test của `PricingDialogFrame` (F3) + test bảng nổi F2 nếu đã tách khung.

### Task 5: Trang lịch sử nối lại, xoá cũ, sửa test cũ

**Files:**
- Modify: `presentation/pages/pricing_history_page.dart` (Q6, Q7)
- Delete: Q23; sửa `lib/features/pricing/presentation.dart`
- Modify (đổi có chủ đích, Bảng "Đang làm gì"): `test/features/pricing/logic/price_rule_history_sg06_test.dart` (phần widget), `test/features/pricing/presentation/pages/pricing_pages_test.dart` (nhóm `wgt_e02_u10`), `pricing_history_e2e_test.dart`, `t4f6_behavior_preservation_test.dart` (chỉ đổi cách tìm phần tử)
- Test: Create `test/features/pricing/presentation/pages/pricing_history_page_test.dart`

- [ ] **Step 1: Test (đỏ)** — router thật (`buildPricingRouter`), fake repository:

```dart
testWidgets('detail link opens history', …)  // 390: /pricing/r1 → btn_price_rule_detail_history → uri '/pricing/r1/history', price_rule_history_narrow
testWidgets('back and close', …)             // 390: ← → '/pricing/r1'; mở thẳng /pricing/r1/history rồi ← → '/pricing/r1'; 1280: ← → '/pricing/r1' (hộp chi tiết hiện lại); × → '/pricing', bảng còn; Esc → '/pricing/r1'
testWidgets('activity sheet from row', …)    // 390: chạm dòng a5 → sheet 'Chi tiết hoạt động'; 'Xem chi tiết giá riêng >' → '/pricing/r1'
testWidgets('filter sheet applies', …)       // 390: lọc → sheet → 'Tắt' → Áp dụng → chỉ a3; 'Đang lọc: Tắt'
testWidgets('resize keeps filters', …)       // 1280: quick priceEdit + gõ 'lan' → 390: ô 'Đổi giá' chọn, ô tìm có 'lan', kết quả giống; getHistory không gọi thêm
testWidgets('retry after error', …)          // fake lỗi lần 1 → 'Thử lại' → có dữ liệu
testWidgets('reset clears search box', …)    // 1280: gõ 'zzz' → 'Đặt lại bộ lọc' → ô tìm rỗng, đủ 5 dòng; 390: 'giá sàn' → 'Xóa từ khóa' → ô rỗng
testWidgets('leave while loading', …)        // fake getHistory chờ Completer; ← ngay → về chi tiết; complete → không lỗi (takeException null)
```

- [ ] **Step 2: Chạy đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/pages/pricing_history_page_test.dart`
- [ ] **Step 3: Cài đặt** trang; xoá Q23 (grep **chỉ trong** `apps/erp/lib/features/pricing` + `apps/erp/test/features/pricing` — catalog có tên gần giống — `PriceRuleHistoryView\|PriceRuleHistoryTimelineTile\|PriceRuleHistorySystemStateView\|PriceRuleHistorySkeletonView\|PriceRuleHistoryEmptyView\|PriceRuleHistoryFilterState\|matchesTimeRange\|hasSensitivePermission\|PriceRuleHistoryLoaded\|PriceRuleHistoryLoading\|PriceRuleHistoryNoPermission\|PriceRuleHistoryError\|PriceRuleHistoryInitial` → không còn).
- [ ] **Step 4: Sửa ca cũ đổi có chủ đích**, mỗi chỗ comment `// T4-F6 Q<n>`; ca xoá ghi tên + lý do ở Kết quả.
- [ ] **Step 5: Chạy xanh** — `cd apps/erp && flutter test test/features/pricing/ && dart analyze lib test && dart run tool/check_feature_imports.dart`

### Task 6: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f6_history_golden_test.dart`
- Modify: `docs/requirements/TH-04-chinh-sach-gia.md` (Q25); `specs/themes/theme-04/03.design/prototype/html/README.md` (điểm 65–80: "đã sửa T4-F6" cho 65, 69, 71, 73, 76, 78, 80; "bỏ" cho 72 (nút đổi thành ⇅), 75–77 (nhóm người bỏ); "giữ" cho 66 (web nhãn ngắn), 74); `docs/refactor/PLAN.md` (dòng Theme 4: cột "Plan chuyển Flutter" T4-F6 `📝` → `✅` khi xong — chỉ dấu + link); `docs/refactor/CHECKLIST.md` (PR-10 cột "Mới")

**Interfaces:**
- Consumes: khuôn golden `t4f1_list_golden_test.dart` (font, `RepaintBoundary`, ghi `${repoRoot()}/docs/refactor/plans/T4/img/T4-F6/flutter-<ca>-<rộng>.png`).

- [ ] **Step 1: Golden** 18 ca × 390 / 1280 ở mục Ảnh + ảnh thêm, dựng theo "Cách dựng ca ở golden".
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f6_history_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px trừ lệch có chủ đích; lệch chấp nhận ghi ở Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/pricing && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng PASS (trừ lỗi có sẵn ở `TEST-BASELINE.md`), không info / warning mới ở `features/pricing`.
- [ ] **Step 5: Tài liệu** (Files ở trên); liệt kê file đã tạo / sửa / xoá ở Kết quả.

## Kiểm tay (người dùng)

- [ ] iPhone: chi tiết → "Xem tất cả lịch sử" → tên khách một lần, ba nút chuyển có số, nhóm theo tháng; chạm dòng → sheet "Chi tiết hoạt động"; dòng "Tắt giá riêng" không có bảng so sánh.
- [ ] iPhone: 🔍 gõ "tắt giá" → ra dòng tắt; ← thoát tìm (vẫn ở lịch sử); ← lần nữa về chi tiết.
- [ ] iPhone: lọc "Sửa giá" + "30 ngày gần đây" → "Đang lọc: …" + chấm trên nút lọc; "Xóa lọc".
- [ ] Web 1280: chi tiết → "Lịch sử áp dụng & thay đổi" → hộp 1080 trên bảng; dòng tắt / bật lại cột Giá / Hiệu lực "—"; "Bộ lọc" → bảng nổi ngay dưới, áp dụng → chip + "Xóa lọc"; ← về chi tiết; × về danh sách; Esc về chi tiết.
- [ ] Web 840–1023: bảng cuộn ngang, không tràn.
- [ ] Giá riêng có nhiều hơn 100 hoạt động (nếu có dữ liệu): số trên nút và "n kết quả" đúng tổng.
- [ ] Tài khoản không có quyền xem lịch sử: vào thẳng `/pricing/<id>/history` → "Bạn không có quyền xem lịch sử giá riêng".
- [ ] CHECKLIST PR-10 cột "Mới".

## Rủi ro / lưu ý

- Tải hết tốn tới 10 lần gọi cho giá riêng rất dài; thực tế vài chục dòng ⇒ 1 lần. Không có chỉ báo tiến độ riêng (khung xương tới khi xong).
- `get_customer_price_rule_history` trả `NOT_FOUND` cho giá riêng `deleted` (`20260725012…sql:103`), trong khi TH-04 mục 2 ghi "Đã xoá: vẫn xem được lịch sử". App không có lối vào giá riêng đã xoá (danh sách, chi tiết đều loại `deleted`) ⇒ không sửa ở F6; ghi lại để rà khi làm "Giá riêng đã xoá" (nếu có).
- `PricingSubroutePage` chỉ cho `maxHeight` lỏng; Wide tự ép chiều cao (Q15). Nếu F1 đổi thành chặt thì bỏ `SizedBox` — kiểm ở Task 4.
- Bảng nổi lọc là `MenuAnchor` trong hộp; kéo cửa sổ qua 840 khi đang mở ⇒ cây đổi, bảng đóng, nháp bỏ (như F2 Q12). Sheet lọc iPhone là route, giữ tới khi đóng.
- Icon (grep `v_icons.dart` 2026-12-10): có `arrowBack`, `search`, `close`, `tune`, `swapVert`, `chevronRight`, `history`, `lock`, `error`, `addCircle`, `edit`, `power`, `powerOff`, `delete`.

## Kết quả

<!-- Phiên code ghi: số ca Task 0, file đã tạo / sửa / xoá, ca test xoá + lý do, khác plan, lệch ảnh chấp nhận, lệnh kiểm + kết quả -->

## Review

<!-- Claude ghi sau khi người dùng code xong -->
