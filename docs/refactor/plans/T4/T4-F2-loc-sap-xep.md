# T4-F2 Bộ lọc + Sắp xếp giá riêng (PR-02) — Implementation Plan

> Phase: 10-8 (Theme 4 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-10, kể cả các mục "mặc định Claude chọn") | Làm ⬜ | Review ⬜
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 4 (TH-04)" (kể cả "Rà luồng 2026-12-06"); TH-04 US-01.3, US-01.4, BR-23, BR-24, mục 5.2 PR-02.
> **Phụ thuộc:** T4-F1 làm xong (Narrow / Wide, `price_rule_list_view.dart`, `quickCounts`, `clearFilters`, Q4 tách chip "Đang áp dụng"). Plan này sửa Interfaces của T4-F1 Task 4 / 5 (Q1).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** PR-02 đúng prototype Theme 4 đã chốt: iPhone bộ lọc là sheet thanh phân đoạn, đầu "Đặt lại | Bộ lọc | ×", chân "Xem n giá riêng" (n đếm trước khi áp); web bộ lọc là bảng nổi 680 dưới nút "Bộ lọc" (hàng phân đoạn, chân "Đang chọn n bộ lọc · Đặt lại · Áp dụng"); sắp xếp ở cả hai khổ là menu thả xuống dưới nút, chạm là áp. Bỏ "Nhập Excel", thêm "Chưa hiệu lực", "Mọi lúc".

**Architecture:** Hàm thuần dựng tham số tìm (`logic/price_rule_list_query.dart`) dùng chung cho `PriceRuleListCubit` và `PriceRuleFilterPreviewCubit` (mới, đếm "Xem n" bằng `search` `p_limit` 1 lấy `total_count`) ⇒ số xem trước và số sau khi áp cùng một công thức. Widget mới ở `pricing/presentation/widgets/filter/`: `PricingSegmentedChoice` (nút phân đoạn hai kiểu), `PriceRuleFilterSheet` (iPhone), `PriceRuleFilterPanel` (web, trong `MenuAnchor`), `PriceRuleSortMenu` (`MenuAnchor`, hai kiểu). Narrow / Wide tự bọc nút lọc (web) và nút sắp xếp bằng anchor; trang chỉ nhận kết quả.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, `c45_design_system` 1.10.0. **Không** đổi DB / RPC.

**Spec:** thiết kế "Theme 4 về Flutter" duyệt trong chat 2026-12-10 (chép ở T4-F1 mục "Thiết kế đã duyệt": F2 = PR-02 lọc / sắp xếp; "Xem n giá riêng" dùng `search` `p_limit` 1 lấy `total_count`). Nguồn hình: `specs/themes/theme-04/03.design/prototype/html/app/list.js:176-221` (iPhone chốt 2026-12-04), `app/list-web.js:100-132` (web chốt 2026-12-01, rà luồng 2026-12-06), `styles/t4.css:519-541`, `:861-887`.

## Global Constraints

- Như T4-F1 Global Constraints (chữ / RPC / `Key` giữ trừ điều ghi ở Quyết định; màu `context.vColors` / `VColors.*`, số không có token kèm `// t4.css:<dòng>`; không sửa `c45_design_system`; không import `presentation/` / `logic/` feature khác; chỉ chạy test liệt kê; `dart run tool/check_feature_imports.dart` không thêm vi phạm).
- Không có migration. `search_customer_price_rules` gọi với tham số hiện có (`p_limit` 1 hợp lệ: migration `20260805001…sql:596` chặn `< 1`, `> 100`).
- Nhãn sắp xếp giữ `PriceRuleSortOptionLabel` (`price_rule_list_filters.dart:81-91`), khớp `SORTS` của prototype.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **Sửa Interfaces T4-F1:** `PriceRuleListNarrow`: giữ `VoidCallback onFilter` (trang mở sheet), **thay** `VoidCallback onSort` bằng `ValueChanged<PriceRuleSortOption> onSortSelected` — Narrow bọc nút "⇅ <nhãn>" bằng `PriceRuleSortMenu(style: narrow)`. `PriceRuleListWide`: **thay** `onFilter` bằng `ValueChanged<PriceRuleAdvancedFilter> onFilterApplied` (Wide bọc nút "Bộ lọc" bằng `PriceRuleFilterPanelAnchor`) và `onSort` bằng `onSortSelected` (`PriceRuleSortMenu(style: wide)`). Trang: `onSortSelected: cubit.applySort`, `onFilterApplied: cubit.applyAdvancedFilter`. `Key('btn_price_rule_filter')`, `Key('btn_price_rule_sort')` giữ trên nút | Callback từ trang không biết vị trí nút ⇒ không neo được menu / bảng nổi |
| Q2 | **`PriceRuleAdvancedFilter` so sánh theo giá trị**: `extends Equatable`, `props => [status, warning, source, updatedWithin]` (sửa kèm — hiện không có `==`, `props` của state F1 so theo danh tính) | "Đặt lại" mờ khi nháp rỗng, bỏ qua áp trùng, xem trước dùng số sẵn có khi nháp == đang áp |
| Q3 | **Hàm thuần tham số tìm** (`logic/price_rule_list_query.dart`), cubit danh sách chuyển sang dùng, **không đổi hành vi** F1: `PriceRuleSearchParams priceRuleSearchParams({String? query, required CustomerPriceRuleQuickFilter quick, required PriceRuleAdvancedFilter advanced, required PriceRuleSortOption sort})` gom `_resolveQuickFilter` / `_resolveStatuses` / `_resolveSources` (F1 Q4: statuses chỉ từ `advanced.status`; `advanced.warning == belowFloor` → quick `belowFloor`). `CustomerPriceRuleQuickFilter quickAfterAdvanced({required CustomerPriceRuleQuickFilter quick, required PriceRuleAdvancedFilter previous, required PriceRuleAdvancedFilter next})` = phần đồng bộ belowFloor của `applyAdvancedFilter` (next.warning belowFloor → `belowFloor`; previous có belowFloor, next không, quick đang `belowFloor` → `all`; còn lại giữ `quick`) | "Xem n" phải bằng `totalCount` hiện ra sau khi áp (Review Focus 1) |
| Q4 | **Bỏ qua áp trùng:** `applyAdvancedFilter(f)` khi `f == advancedFilter` hiện tại → không gọi `search`; `applySort(s)` khi `s == sortOption` → không gọi | Chọn lại lựa chọn đang dùng chỉ đóng menu / sheet |
| Q5 | **`PriceRuleFilterPreviewCubit`** (`logic/price_rule_filter_preview_cubit.dart`, state cùng file): tạo khi mở sheet iPhone, `close` khi sheet đóng. `PriceRuleFilterPreviewCubit({required CustomerPriceRuleRepository repository, required PriceRuleFilterBase base, Duration debounce = const Duration(milliseconds: 250)})`; `PriceRuleFilterBase({String? query, required CustomerPriceRuleQuickFilter quick, required PriceRuleAdvancedFilter applied, int? appliedCount})` (`appliedCount` = `totalCount` khi state danh sách là `Loaded`, còn lại `null`). State `PriceRuleFilterPreviewState({required PriceRuleAdvancedFilter draft, int? count, bool failed = false})`. `select(PriceRuleAdvancedFilter draft)`: nháp == `applied` và `appliedCount != null` → `count = appliedCount`, 0 lời gọi, huỷ hẹn giờ; khác → giữ `count` cũ, hẹn giờ 250 ms rồi `search(..., cursor: null, limit: 1)` với `priceRuleSearchParams(query, quickAfterAdvanced(quick, applied, draft), draft, updatedAtDesc)`; `_seq` bỏ kết quả cũ; lỗi bất kỳ (kể cả không quyền) → `count null, failed true`. Khởi tạo gọi `select(base.applied)` (nếu `appliedCount == null` thì gọi ngay, không chờ). `reset()` = `select(PriceRuleAdvancedFilter.empty)`. `close()` huỷ hẹn giờ; kết quả về sau `close` bị bỏ | AGENTS: dữ liệu đi qua cubit; số khớp danh sách |
| Q6 | **Chữ nút chân iPhone:** `count != null` → "Xem `<count>` giá riêng" (kể cả 0, nút vẫn bật); `count == null` (đang tải lần đầu, lỗi) → "Xem kết quả". Đang chờ lời đếm mới: giữ số cũ, nút vẫn bật (áp xong danh sách tự đúng). **Mặc định Claude chọn** — prototype chỉ vẽ ca có số | Không chặn người dùng vì mạng chậm |
| Q7 | **Sheet iPhone** (`PriceRuleFilterSheet.show(context, {required PriceRuleFilterPreviewCubit Function() createPreview}) → Future<PriceRuleAdvancedFilter?>`; sheet bọc `BlocProvider(create: (_) => createPreview())` ⇒ cubit tự `close` khi sheet đóng; trang tạo cubit bằng repository GetIt sẵn có — widget không import repository, AGENTS): `showVBottomSheet` **không** `title`, `semanticLabel: 'Bộ lọc giá riêng'`; thân tự dựng đầu "Đặt lại" \| "Bộ lọc" \| × (← `.t4mf-head`). "Đặt lại" = `cubit.reset()`, **chỉ xoá nháp, không áp, không đóng** (đổi có chủ đích — README điểm 21), mờ 0.4 + `onPressed: null` khi `draft.activeCount == 0`. "Xem n giá riêng" → `pop(draft)`; ×, vuốt xuống, chạm nền → `pop(null)` ⇒ không áp, không `search`. Trang: kết quả khác `null` → `cubit.applyAdvancedFilter(result)` (Q4 lo trùng). Không giới hạn 88 % riêng: thân ≈ 606 / 844 (72 %) < 95 % của `VBottomSheet`; thân cuộn được (`Flexible` + `SingleChildScrollView`) khi chữ to | `list.js:179-203` |
| Q8 | **Bảng nổi web** (`PriceRuleFilterPanelAnchor({required PriceRuleAdvancedFilter applied, required ValueChanged<PriceRuleAdvancedFilter> onApply, required Widget Function(BuildContext, MenuController) builder})` bọc `MenuAnchor`; thân `PriceRuleFilterPanel` giữ nháp trong `State`): `MenuAnchor(consumeOutsideTap: true, alignmentOffset: Offset(0, 7) /* t4.css:520 top 210 − đáy nút 203 */, style: MenuStyle(alignment: AlignmentDirectional.bottomStart, padding: zero, backgroundColor: transparent, elevation: 0))` (căn lề nằm ở `MenuStyle.alignment` — `MenuAnchor` không có tham số `alignment`, đã kiểm `menu_anchor.dart` Flutter 3.44), thân tự vẽ khung + bóng và **tự đặt rộng cố định** (không dựa vào `minimumSize` / `IntrinsicWidth` của menu). Rộng `min(680, bề ngang cửa sổ − 32)`; `MenuAnchor` tự đẩy vào trong cửa sổ ⇒ ở 840 bảng không tràn (**mặc định Claude chọn** — prototype đặt tuyệt đối `left 467` ở 1280, Flutter neo mép trái nút "Bộ lọc": lệch ≈ 42 px, chấp nhận). Không đếm trước (web không có "Xem n"). "Đang chọn `<n>` bộ lọc" = `draft.activeCount`. "Đặt lại" (`VButton` tertiary) = nháp rỗng, không áp, không đóng (cùng nghĩa iPhone, **mặc định Claude chọn** — prototype không vẽ hành vi); luôn bật như prototype. "Áp dụng" → `onApply(draft)` + `controller.close()`. Esc / chạm ngoài → đóng, bỏ nháp. Mở lại → nháp = `applied` | `list-web.js:100-121` |
| Q9 | **Menu sắp xếp** (`PriceRuleSortMenu({required PriceRuleSortOption selected, required ValueChanged<PriceRuleSortOption> onSelected, required PriceRuleSortMenuStyle style, required Widget Function(BuildContext, MenuController) builder})`, `enum PriceRuleSortMenuStyle { narrow, wide }`), `MenuAnchor(consumeOutsideTap: true)`, mục `MenuItemButton` tự kiểu, `closeOnActivate` mặc định. Chạm mục → `onSelected` (trùng thì cubit bỏ qua, Q4). Kiểu menu chung: `MenuStyle(padding: zero, backgroundColor: transparent, elevation: 0, alignment: …)`, khung tự vẽ rộng cố định. **Web** (← `.t4ws`): canh phải dưới nút — `MenuStyle.alignment: AlignmentDirectional.bottomEnd`, `alignmentOffset: Offset(-300, 7)`; rộng 300, đệm 6, cap "Sắp xếp danh sách"; 7 mục liền, đang dùng nền `surfaceBrand` chữ `textBrand` w600 + `VIcon(check, 18, primary)` bên phải. **iPhone** (← `.t4ms`): đè lên nút như menu kéo xuống iOS — `MenuStyle.alignment: AlignmentDirectional.topEnd`, `alignmentOffset: Offset(-268, 14)` (t4.css:879 đỉnh 248 = đỉnh nút 234 + 14); rộng 268, cap "Sắp xếp theo"; 4 nhóm `[updatedAtDesc, updatedAtAsc] · [customerNameAsc, customerNameDesc] · [priceDesc, priceAsc] · [warningsFirst]` ngăn bằng vạch; ✓ ở ô trái 20 (`textBrand`); `warningsFirst` thêm `VIcon(warning, 16, colors.warning)` bên phải. Mục `Semantics(inMutuallyExclusiveGroup: true, checked: on)`. Lệch vị trí ≤ 4 px so ảnh chấp nhận | `list.js:205-217`, `list-web.js:123-132` |
| Q10 | **`PricingSegmentedChoice<T>`** (`widgets/filter/pricing_segmented_choice.dart`) **chép kiểu** từ `catalog/…/product_segmented_choice.dart` (không import, SCOPE 3.1), đầu file ghi nguồn. `({required List<(T, String)> options, required T selected, required ValueChanged<T> onChanged, required PricingSegmentStyle style, String? semanticLabel})`, `enum PricingSegmentStyle { narrow, wide }`. `selected` không nằm trong `options` → không ô nào sáng (iPhone "Trạng thái" là **hai thanh** 3 + 3 cùng `selected`, chọn một xuyên hai hàng). Narrow (← `.t4mf-seg`): `Row` + `Expanded`, nền `VColors.neutral150` bo 10, đệm 3 khe 2; ô min cao 36, đệm ngang 4, bo `VRadius.input`, `bodySmall` w600 `textSecondary`; chọn: nền `surface`, chữ **`textBrand`** (T2 dùng `textPrimary`), bóng `0 1 3 α.12` (t4.css:874); tối đa **2 dòng** (CSS `nowrap`; chữ to 2.0 ở 320 không tràn — **mặc định Claude chọn**, như T2-F4). Wide (← `.t4wf-seg`): `Wrap` co theo nội dung (không `Expanded`), viền `borderStrong` bo `VRadius.input`, nền `VColors.neutral50`, đệm 3 khe 2; ô cao 30 đệm ngang 10 bo 6, `bodySmall` w600 `textSecondary` 1 dòng; chọn: nền `surface`, chữ `textBrand`, bóng `0 1 2 α.08` + viền 1 `borderDefault` (t4.css:530); hover chữ `textPrimary`. Ô `Semantics(button, inMutuallyExclusiveGroup, selected)` | Prototype chốt 2 khổ |
| Q11 | **Nhóm và nhãn** (cả hai khổ, TH-04 US-01.3 FR-02 bản 3.4): Trạng thái `[null 'Tất cả', applying 'Đang áp dụng', notYetEffective 'Chưa hiệu lực', disabled 'Đã tắt', expired 'Hết hiệu lực', needsReview 'Cần kiểm tra']`; Cảnh báo `[null 'Tất cả', belowFloor 'Dưới giá sàn']`; Nguồn tạo `[null 'Tất cả', manual 'Tạo thủ công']` (**bỏ "Nhập Excel"** 🔧); Thời gian cập nhật `[null 'Mọi lúc', last7Days, last30Days]` — nhãn iPhone "7 ngày" / "30 ngày", web "7 ngày gần đây" / "30 ngày gần đây". Một nguồn: `const priceRuleFilterGroups` trong `logic/price_rule_list_view.dart` (F1 file) | `list.js:196-199`, `list-web.js:105-110` |
| Q12 | **Đổi bề ngang khi đang mở:** Narrow ↔ Wide đổi cây ⇒ `MenuAnchor` bị huỷ, menu / bảng nổi đóng, nháp bỏ (không áp). Sheet iPhone là route, **giữ nguyên** khi kéo cửa sổ rộng ra; "Xem n" vẫn áp đúng. **Mặc định Claude chọn** | Không giữ nháp mồ côi |
| Q13 | **Xoá** `price_rule_filter_bottom_sheet.dart`, `price_rule_sort_bottom_sheet.dart`, `presentation/models/price_rule_list_filters.dart` (chỉ là `export` lại logic); ở `lib/features/pricing/presentation.dart` gỡ dòng 24, 25 và **đổi** dòng 11 thành `export 'logic/price_rule_list_filters.dart';` (grep 2026-12-10: `price_rule_list_cubit_test.dart`, `pricing_pages_test.dart` lấy `PriceRuleSortOption` / `PriceRuleAdvancedFilter` qua barrel); import tương đối `../models/price_rule_list_filters.dart` còn lại đổi sang `logic/` | Thay bằng widget mới |
| Q14 | **Khoá:** sheet `Key('price_rule_filter_sheet')`; bảng nổi `Key('price_rule_filter_panel')`; "Đặt lại" `Key('btn_price_rule_filter_reset')`; "Xem n" / "Áp dụng" `Key('btn_price_rule_filter_apply')`; × `Key('btn_price_rule_filter_close')`; ô phân đoạn `ValueKey('price_rule_filter_<nhóm>_<giá trị \| all>')` (vd `price_rule_filter_status_disabled`, `price_rule_filter_updatedWithin_all`); mục sắp xếp `ValueKey('price_rule_sort_<enum.name>')` | Test không phụ thuộc chữ / kiểu |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-10** (`node tools/capture.mjs filter__`, `sort__`) 390 × 844 / 1280 × 800. Cột Flutter: golden Task 5.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| filter__default | ![](img/T4-F2/proto-filter__default-390.png) | ![](img/T4-F2/flutter-filter__default-390.png) | ![](img/T4-F2/proto-filter__default-1280.png) | ![](img/T4-F2/flutter-filter__default-1280.png) |
| filter__selected (Đã tắt · Tạo thủ công · 30 ngày) | ![](img/T4-F2/proto-filter__selected-390.png) | ![](img/T4-F2/flutter-filter__selected-390.png) | ![](img/T4-F2/proto-filter__selected-1280.png) | ![](img/T4-F2/flutter-filter__selected-1280.png) |
| sort__default | ![](img/T4-F2/proto-sort__default-390.png) | ![](img/T4-F2/flutter-sort__default-390.png) | ![](img/T4-F2/proto-sort__default-1280.png) | ![](img/T4-F2/flutter-sort__default-1280.png) |

Thêm (không có cặp prototype): `flutter-filter__panel-840.png` (bảng nổi nằm trong cửa sổ, Q8), `flutter-filter__count-error-390.png` ("Xem kết quả", Q6).

**Lệch có chủ đích:** bảng nổi web neo mép trái nút "Bộ lọc" (prototype `left 467`, Q8); tay nắm sheet là của `VBottomSheet` (36 × 4 `borderStrong`); số "Xem n" ở ca `filter__selected` theo fake backend (prototype mẫu "1").

## Code prototype (chép nguyên văn)

### iPhone — `app/list.js:179-217`

```js
/**
 * PR-02 Bộ lọc giá riêng — iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04; web dùng webFilterPanel, không đổi).
 * Sheet: tay nắm, đầu "Đặt lại" (mờ khi chưa lọc) | "Bộ lọc" | ×; mỗi nhóm một thanh phân đoạn chọn một (đang chọn nền trắng chữ xanh);
 * Trạng thái 6 lựa chọn chia 2 hàng; chân "Xem n giá riêng" (n = số khớp bộ lọc đang chọn, cần RPC đếm trước khi áp).
 * Lệch Flutter cũ: bỏ "Nhập Excel" (6-A); mọi nhóm có "Tất cả" / "Mọi lúc"; thêm trạng thái "Chưa hiệu lực"; bỏ dòng "Đang chọn n bộ lọc"
 * (số hiện trên nút "Lọc · n" ở danh sách); "Đặt lại" chỉ xoá lựa chọn trong sheet, chưa áp.
 */
export function filterSheet(f = DEFAULT_FILTER, { matches = 24 } = {}) {
  const seg = (items, cur) => `<div class="t4mf-seg">${items.map(([val, label]) => {
    const on = cur === val;
    return `<button type="button" class="${on ? 'is-on' : ''}" aria-pressed="${on}">${esc(label)}</button>`;
  }).join('')}</div>`;
  const grp = (title, rows) => `<div class="t4mf-grp" role="group" aria-label="${esc(title)}"><p>${esc(title)}</p>${rows}</div>`;
  const any = activeCount(f) > 0;
  return `<div class="sh-scrim sh-scrim--sheet t4-m3scrim"><section class="t4-sheet t4-m3sheet t4mf" role="dialog" aria-modal="true" aria-label="Bộ lọc giá riêng"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <header class="t4mf-head"><button type="button" class="t4mf-text"${any ? '' : ' disabled'}>Đặt lại</button><h2>Bộ lọc</h2><button type="button" class="t4mf-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4mf-body">
      ${grp('Trạng thái', seg([[null, 'Tất cả'], ['applying', 'Đang áp dụng'], ['notYetEffective', 'Chưa hiệu lực']], f.status) + seg([['disabled', 'Đã tắt'], ['expired', 'Hết hiệu lực'], ['needsReview', 'Cần kiểm tra']], f.status))}
      ${grp('Cảnh báo', seg([[null, 'Tất cả'], ['belowFloor', 'Dưới giá sàn']], f.warning))}
      ${grp('Nguồn tạo', seg([[null, 'Tất cả'], ['manual', 'Tạo thủ công']], f.source))}
      ${grp('Thời gian cập nhật', seg([[null, 'Mọi lúc'], ['last7Days', '7 ngày'], ['last30Days', '30 ngày']], f.updatedWithin))}
    </div>
    <div class="t4mf-foot">${button(`Xem ${matches} giá riêng`, { full: true })}</div>
  </section></div>`;
}

/**
 * PR-02 Sắp xếp — iPhone (thiết kế lại, chốt qua Impeccable Live 2026-12-04; web dùng webSortMenu, không đổi).
 * Menu thả xuống 268 ngay dưới nút sắp xếp của danh sách (canh phải), không phủ tối; nhãn "Sắp xếp theo"; 7 lựa chọn chia 4 nhóm bằng
 * đường kẻ; đang dùng có ✓ trái; "Cảnh báo cần xử lý trước" có icon cảnh báo. Chạm là áp ngay — không có "Áp dụng" (Flutter cũ là sheet radio + Áp dụng).
 */
export function sortMenu(sel = 'updatedAtDesc') {
  const groups = [['updatedAtDesc', 'updatedAtAsc'], ['customerNameAsc', 'customerNameDesc'], ['priceDesc', 'priceAsc'], ['warningsFirst']];
  const item = (id) => {
    const on = id === sel;
    return `<button type="button" class="t4ms-item" role="menuitemradio" aria-checked="${on}"><span class="t4ms-ck">${on ? icon('check') : ''}</span><span>${esc(sortLabel(id))}</span>${id === 'warningsFirst' ? icon('alert') : ''}</button>`;
  };
  return `<div class="sh-scrim t4ms-scrim"><section class="t4ms" role="menu" aria-label="Sắp xếp danh sách"><p class="t4ms-cap">Sắp xếp theo</p>${groups.map((g) => g.map(item).join('')).join('<hr>')}</section></div>`;
}
```

### Web — `app/list-web.js:100-132`

```js
// ---------------------------------------------------------------- PR-02 Bộ lọc trên web (chốt Impeccable Live 2026-12-01, phương án 3)
// Bảng nổi 680 neo dưới nút "Bộ lọc" (không phủ tối trang), mỗi nhóm một hàng: tên nhóm | nút phân đoạn chọn một.
// Sửa lỗi Flutter: lựa chọn đang chọn khác hẳn lựa chọn chưa chọn (sheet cũ để mọi chip tone primary).
// Rà luồng 2026-12-06 (người dùng chốt): cùng lựa chọn với sheet iPhone — thêm "Chưa hiệu lực" (RPC nhận not_yet_effective), bỏ "Nhập Excel",
// "Thời gian cập nhật" có "Mọi lúc".
const FILTER_GROUPS = [
  ['Trạng thái', 'status', [[null, 'Tất cả'], ['applying', 'Đang áp dụng'], ['notYetEffective', 'Chưa hiệu lực'], ['disabled', 'Đã tắt'], ['expired', 'Hết hiệu lực'], ['needsReview', 'Cần kiểm tra']]],
  ['Cảnh báo', 'warning', [[null, 'Tất cả'], ['belowFloor', 'Dưới giá sàn']]],
  ['Nguồn tạo', 'source', [[null, 'Tất cả'], ['manual', 'Tạo thủ công']]],
  ['Thời gian cập nhật', 'updatedWithin', [[null, 'Mọi lúc'], ['last7Days', '7 ngày gần đây'], ['last30Days', '30 ngày gần đây']]],
];

export function webFilterPanel(f) {
  const rows = FILTER_GROUPS.map(([title, key, opts]) => `<div class="t4wf-row"><span class="t4wf-row__t">${title}</span><div class="t4wf-seg" role="group" aria-label="${title}">${opts.map(([id, label]) => {
    const on = f[key] === id;
    return `<button type="button" class="t4wf-seg__o${on ? ' is-on' : ''}" aria-pressed="${on}">${label}</button>`;
  }).join('')}</div></div>`).join('');
  return `<div class="sh-scrim t4wf-scrim"><section class="t4wf" role="dialog" aria-label="Bộ lọc giá riêng">
    <div class="t4wf-body">${rows}</div>
    <footer class="t4wf-foot"><span>Đang chọn ${activeCount(f)} bộ lọc</span>${button('Đặt lại', { variant: 'tertiary' })}${button('Áp dụng')}</footer>
  </section></div>`;
}

// ---------------------------------------------------------------- PR-02 Sắp xếp trên web (chốt Impeccable Live 2026-12-01, phương án 1)
// Menu 300 thả xuống, canh phải dưới nút "Sắp xếp: …" (không phủ tối). 7 lựa chọn giữ chữ SORTS; lựa chọn đang dùng nền xanh nhạt + ✓.
// Đổi hành vi so với Flutter: bấm một lựa chọn là áp ngay, không còn nút "Áp dụng" (iPhone giữ sheet + "Áp dụng").
export function webSortMenu(sel = 'updatedAtDesc') {
  const items = SORTS.map(([id, label]) => {
    const on = id === sel;
    return `<button type="button" role="menuitemradio" aria-checked="${on}" class="t4ws-item${on ? ' is-on' : ''}"><span>${esc(label)}</span>${on ? icon('check') : ''}</button>`;
  }).join('');
  return `<div class="sh-scrim t4wf-scrim"><div class="t4ws" role="menu" aria-label="Sắp xếp danh sách"><p class="t4ws-cap">Sắp xếp danh sách</p>${items}</div></div>`;
}
```

(Comment "iPhone giữ sheet + Áp dụng" ở `webSortMenu` đã cũ — iPhone chốt menu 2026-12-04; **đã sửa comment prototype 2026-12-10** khi viết plan, ảnh không đổi.)

### CSS web — `styles/t4.css:519-541`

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

.t4ws { position: absolute; top: 210px; right: 53px; width: 300px; padding: 6px; border: 1px solid var(--c45-v2-border-default); border-radius: var(--c45-v2-radius-card); background: var(--c45-v2-surface-default); box-shadow: 0 4px 12px rgb(14 17 22 / .08), 0 16px 40px rgb(14 17 22 / .12); font-family: var(--c45-v2-font-sans); }
.t4ws-cap { margin: 0; padding: 8px 10px 4px; font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4ws-item { display: flex; align-items: center; justify-content: space-between; gap: 8px; width: 100%; min-height: 36px; padding: 0 10px; border: 0; border-radius: var(--c45-v2-radius-input); background: transparent; font-family: inherit; font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); text-align: left; cursor: pointer; }
.t4ws-item:hover { background: var(--c45-v2-neutral-50); }
.t4ws-item:focus-visible { outline: 2px solid var(--c45-v2-focus-ring); outline-offset: -2px; }
.t4ws-item.is-on { background: var(--c45-v2-surface-brand); color: var(--c45-v2-text-brand); font-weight: 600; }
.t4ws-item svg { width: 18px; height: 18px; color: var(--c45-v2-action-primary-default); }
```

### CSS iPhone — `styles/t4.css:861-887`

```css
.t4mf { max-height: 88%; }
.t4mf .t4mf-head { flex: 0 0 auto; display: grid; grid-template-columns: 1fr auto 1fr; align-items: center; padding: 0 8px 8px; }
.t4mf .t4mf-head h2 { margin: 0; font-size: 17px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mf .t4mf-text { justify-self: start; min-height: 44px; padding: 0 8px; border: 0; background: none; font: inherit; font-size: 15px; font-weight: 600; color: var(--c45-v2-text-brand); cursor: pointer; }
.t4mf .t4mf-text:disabled { opacity: 0.4; cursor: default; }
.t4mf .t4mf-x { justify-self: end; display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; background: none; color: var(--c45-v2-text-secondary); font-size: 22px; cursor: pointer; }
.t4mf .t4mf-body { flex: 1; min-height: 0; overflow-y: auto; scrollbar-width: none; padding: 4px 16px 16px; }
.t4mf .t4mf-grp { padding: 12px 0; }
.t4mf .t4mf-grp + .t4mf-grp { border-top: 1px solid var(--c45-v2-border-default); }
.t4mf .t4mf-grp p { margin: 0 0 8px; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4mf .t4mf-seg { display: flex; gap: 2px; padding: 3px; border-radius: 10px; background: var(--c45-v2-neutral-150); }
.t4mf .t4mf-seg + .t4mf-seg { margin-top: 6px; }
.t4mf .t4mf-seg button { flex: 1; min-width: 0; min-height: 36px; padding: 0 4px; border: 0; border-radius: var(--c45-v2-radius-input); background: none; font: inherit; font-size: var(--sh-fs-sm); font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; cursor: pointer; }
.t4mf .t4mf-seg button.is-on { background: var(--c45-v2-surface-default); color: var(--c45-v2-text-brand); box-shadow: 0 1px 3px rgb(14 17 22 / 0.12); }
.t4mf .t4mf-foot { flex: 0 0 auto; padding: 12px 16px 0; border-top: 1px solid var(--c45-v2-border-default); }
.t4mf .t4mf-foot .t4-btn { height: 48px; }

.sh-scrim.t4ms-scrim { background: transparent; align-items: flex-start; justify-content: flex-end; padding: 204px 16px 0; }
.sh-app[data-device="iphone"] .t4ms-scrim { padding-top: 248px; }
.t4ms { width: 268px; padding: 6px 0; border: 1px solid var(--c45-v2-border-default); border-radius: 14px; background: var(--c45-v2-surface-default); box-shadow: var(--c45-v2-elevation-e3); }
.t4ms .t4ms-cap { margin: 4px 16px; font-size: var(--sh-fs-xs); line-height: 16px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4ms hr { margin: 4px 0; border: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t4ms .t4ms-item { display: flex; align-items: center; gap: 8px; width: 100%; min-height: 44px; padding: 0 14px 0 8px; border: 0; background: none; font: inherit; font-size: 15px; font-weight: 500; text-align: left; color: var(--c45-v2-text-primary); cursor: pointer; }
.t4ms .t4ms-item > span:nth-child(2) { flex: 1; }
.t4ms .t4ms-item[aria-checked="true"] { font-weight: 600; }
.t4ms .t4ms-ck { flex: 0 0 20px; display: grid; place-items: center; font-size: 18px; color: var(--c45-v2-text-brand); }
.t4ms .t4ms-item > svg { font-size: 16px; color: var(--c45-v2-text-warning); }
```

### Token CSS → Flutter (thêm vào bảng T4-F1)

| CSS | Flutter |
|---|---|
| `neutral-150` / `neutral-50` | `VColors.neutral150` / `VColors.neutral50` |
| `focus-ring` | `colors.focusRing` |
| `text-warning` (icon `warningsFirst`) | `colors.warning` |
| `elevation-e3` | `VShadows.e3` |
| bóng bảng nổi / menu web `0 4 12 α.08, 0 16 40 α.12` | `[BoxShadow(offset: Offset(0, 4), blurRadius: 12, color: VColors.neutral900.withValues(alpha: .08)), BoxShadow(offset: Offset(0, 16), blurRadius: 40, color: VColors.neutral900.withValues(alpha: .12))] // t4.css:520` |
| 17 / 24 w700 (tiêu đề sheet), 15 w600 ("Đặt lại"), 15 w500 / w600 (mục menu iPhone), bo 14 (menu iPhone), bo 10 (thanh iPhone), bo 6 (ô web) | số kèm `// t4.css:<dòng>` |
| `fs-xs` / `fs-sm` / `fs-md` | `VTypography.caption` / `bodySmall` / `bodyDefault` (+ `copyWith`) |

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t4mf` (sheet) | `showVBottomSheet(title: null)` → `BlocProvider(PriceRuleFilterPreviewCubit)` → `PriceRuleFilterSheet` `Column(min)`: đầu · `Flexible(SingleChildScrollView(thân))` · chân |
| `.t4mf-head` | `Padding(0 / 8 / 8)` + `Row`: `Expanded(Align(start, "Đặt lại"))` · "Bộ lọc" 17 / 24 w700 `textPrimary` · `Expanded(Align(end, ×))`. "Đặt lại": `TextButton`-kiểu `InkWell` min cao 44 đệm ngang 8, 15 w600 `textBrand`, `Opacity(0.4)` khi mờ. ×: 44 × 44, `VIcon(close, 22, textSecondary)`, `Semantics(button, label: 'Đóng')`. Tiêu đề `Semantics(header: true)` |
| `.t4mf-body` / `.t4mf-grp` | đệm 4 / 16 / 16; mỗi nhóm đệm dọc 12, nhóm sau có `Border(top: borderDefault)`; tên nhóm `bodySmall` w600 h 18 `textPrimary` + khe 8; `Semantics(container, label: <tên nhóm>)` |
| `.t4mf-seg` | `PricingSegmentedChoice(style: narrow)`; "Trạng thái" hai thanh, khe 6 |
| `.t4mf-foot` | `Container(border top borderDefault, padding 12 / 16 / 0)` + `VButton(fullWidth, size cao 48)` "Xem n giá riêng" (Q6); `SafeArea` đáy do `showVBottomSheet` lo |
| `.t4wf` | `PriceRuleFilterPanel`: `Container(width: min(680, w − 32), viền borderDefault, bo card, nền surface, bóng 2 lớp)`; `Material(type: transparency)` để `InkWell` vẽ được |
| `.t4wf-body` / `.t4wf-row` | đệm 8 / 20; mỗi hàng `Row(crossAxis center)`: tên nhóm `SizedBox(150)` `bodyDefault` w600 h 20 `textPrimary` · khe 12 · `Expanded(Align(start, PricingSegmentedChoice(style: wide)))`; đệm dọc 10, gạch dưới trừ hàng cuối |
| `.t4wf-foot` | `Row` đệm 12 / 20 gạch trên, khe 8: `Expanded("Đang chọn n bộ lọc" bodySmall w500 textSecondary)` · `VButton(tertiary, "Đặt lại")` cao 40 · `VButton("Áp dụng")` cao 40 |
| `.t4ws` / `.t4ws-item` | `PriceRuleSortMenu(style: wide)`: khung 300 đệm 6 viền bo card bóng 2 lớp; cap đệm 8 / 10 / 4 `caption` w600 h 18 `textSecondary`; mục min cao 36 đệm ngang 10 bo `input`, `bodyDefault` w500 `textPrimary`, hover `neutral50`, chọn nền `surfaceBrand` chữ `textBrand` w600 + check 18 `primary` |
| `.t4ms` / `.t4ms-item` | `PriceRuleSortMenu(style: narrow)`: khung 268 đệm dọc 6 viền `borderDefault` bo 14 `VShadows.e3`; cap lề 4 / 16 `caption` w600 h 16; nhóm ngăn `Divider(height: 9, thickness: 1)` (lề 4); mục min cao 44 đệm 0 / 14 / 0 / 8 khe 8: ô 20 (check 18 `textBrand` khi chọn) · `Expanded` chữ 15 w500 (w600 khi chọn) · `VIcon(warning, 16, warning)` cho `warningsFirst` |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| `PriceRuleFilterBottomSheet` | Sheet DS có tiêu đề "Bộ lọc giá riêng"; chip `VChoiceChip` tone primary (mọi chip trông như chọn); "Nhập Excel"; Thời gian bấm lại để bỏ; "Đang chọn n bộ lọc"; "Đặt lại" = `pop(empty)` áp ngay; "Áp dụng" = `pop(filter)` | iPhone `PriceRuleFilterSheet` (Q7), web `PriceRuleFilterPanel` (Q8); "Đặt lại" không áp (**đổi có chủ đích**) | F1 T0 `t0_filter_sheet_applies` (đổi cách bấm, Task 3) ; `h2_filter_sheet_chips` viết lại (Task 3) |
| `PriceRuleSortBottomSheet` | Sheet radio 7 mục + "Áp dụng" → `pop(sort)` | `PriceRuleSortMenu` hai kiểu, chạm là áp (**đổi có chủ đích**, TH-04 US-01.4 FR-01 sửa) | F1 T0 `t0_sort_sheet_applies` (đổi cách bấm, Task 2) |
| `PriceRuleListCubit._resolve*` | Dựng tham số tìm trong cubit | `priceRuleSearchParams`, `quickAfterAdvanced` (Q3), cubit gọi lại | Test cubit F1 giữ xanh (`b1_quick_below_floor_params`, `below floor chip and warning stay in sync`, `quick applying does not touch advanced status`) |
| `applyAdvancedFilter` / `applySort` | Luôn gọi `search` | Bỏ qua khi trùng (Q4) | Task 1 |
| `presentation/models/price_rule_list_filters.dart` | `export` lại logic | Xoá (Q13) | `dart analyze` |

## Review Focus

1. **"Xem n" khớp danh sách sau khi áp**: chip "Dưới giá sàn" đang chọn, nháp Cảnh báo "Tất cả" + Trạng thái "Đã tắt" → n == `totalCount` sau `applyAdvancedFilter(nháp)` (chip về "Tất cả"); chip "Đang áp dụng" + nháp "Đã tắt" → n == 0 == totalCount sau áp. Test Task 1 `preview count equals list total after apply`.
2. **Chạm nhanh nhiều ô rồi đóng sheet trước khi lời đếm về**: chỉ lời cuối được vẽ; đóng sheet không ném lỗi, không `emit` sau `close`, không `search` của danh sách. Test Task 1 `stale count ignored`, `close cancels pending count`.
3. **Áp trùng**: mở sheet / bảng nổi, không đổi gì, "Xem n" / "Áp dụng" → 0 lời `search` mới; chọn lại sắp xếp đang dùng → 0 lời. Test Task 1 + Task 2 / 3.
4. **Bảng nổi web ở 840**: bảng nằm trọn trong cửa sổ (mép phải ≤ 840), hàng "Trạng thái" xuống dòng không tràn. Test Task 4 `panel stays inside window at 840`.
5. **Chữ to**: 320 × 2.0 sheet iPhone không tràn ("Chưa hiệu lực", "Hết hiệu lực" xuống 2 dòng; thân cuộn), menu iPhone 2.0 không tràn; web 1.3 bảng nổi không tràn. Test Task 2 / 3 / 4.

---

### Task 0: Chuẩn bị

**Files:** không tạo file.

- [ ] **Step 1: Kiểm phụ thuộc** — T4-F1 có "Làm ✅" trong file plan; tồn tại `PriceRuleListNarrow`, `PriceRuleListWide`, `logic/price_rule_list_view.dart`, `PriceRuleListCubit.clearFilters`. Chưa có → dừng, báo người dùng.
- [ ] **Step 2: Chạy nền** — `cd apps/erp && flutter test test/features/pricing/` ; ghi số ca xanh / đỏ vào Kết quả. Hai ca F1 `t0_filter_sheet_applies`, `t0_sort_sheet_applies` và `h2_filter_sheet_chips` sẽ phải sửa cách bấm ở Task 2 / 3 (giữ điều kiện kiểm tham số).

### Task 1: Logic — tham số tìm, áp trùng, đếm xem trước

**Files:**
- Modify: `apps/erp/lib/features/pricing/logic/price_rule_list_filters.dart` (Q2)
- Create: `apps/erp/lib/features/pricing/logic/price_rule_list_query.dart` (Q3)
- Create: `apps/erp/lib/features/pricing/logic/price_rule_filter_preview_cubit.dart` (Q5)
- Modify: `logic/price_rule_list_cubit.dart` (dùng Q3, Q4), `logic/price_rule_list_view.dart` (`priceRuleFilterGroups`, Q11)
- Test: Create `test/features/pricing/logic/price_rule_list_query_test.dart`, `test/features/pricing/logic/price_rule_filter_preview_cubit_test.dart`; Modify `test/features/pricing/logic/price_rule_list_cubit_test.dart`

**Interfaces:**
- Produces:
  - `final class PriceRuleSearchParams extends Equatable { final String? q; final CustomerPriceRuleQuickFilter quickFilter; final List<CustomerPriceRuleDerivedStatus> statuses; final List<CustomerPriceRuleSourceType> sources; final PriceRuleUpdatedWithin? updatedWithin; final PriceRuleSortOption sort; }`
  - `PriceRuleSearchParams priceRuleSearchParams({String? query, required CustomerPriceRuleQuickFilter quick, required PriceRuleAdvancedFilter advanced, required PriceRuleSortOption sort})`
  - `CustomerPriceRuleQuickFilter quickAfterAdvanced({required CustomerPriceRuleQuickFilter quick, required PriceRuleAdvancedFilter previous, required PriceRuleAdvancedFilter next})`
  - `PriceRuleFilterBase`, `PriceRuleFilterPreviewCubit`, `PriceRuleFilterPreviewState` như Q5.
  - `typedef PriceRuleFilterOption<T> = (T value, String narrowLabel, String wideLabel);` `final class PriceRuleFilterGroup { final String title; final String keyName /* status|warning|source|updatedWithin */; final List<PriceRuleFilterOption<Object?>> options; }`; `const List<PriceRuleFilterGroup> priceRuleFilterGroups` (Q11); `PriceRuleAdvancedFilter withGroupValue(PriceRuleAdvancedFilter f, String keyName, Object? value)` và `Object? groupValue(PriceRuleAdvancedFilter f, String keyName)`.
  - Cubit danh sách không lộ repository — trang lấy repository từ GetIt như hiện tại (`pricing_list_page.dart:29`).

- [ ] **Step 1: Viết test (đỏ)**

```dart
// price_rule_list_query_test.dart
test('advanced filter equality', …)            // PriceRuleAdvancedFilter(status: disabled) == PriceRuleAdvancedFilter(status: disabled); != empty
test('params: statuses only from advanced', …) // quick applying, advanced empty → statuses [], quickFilter applying
test('params: warning forces below floor', …)  // quick all, advanced warning belowFloor → quickFilter belowFloor
test('params: sources and time', …)            // advanced source manual, last7Days → sources [manual], updatedWithin last7Days
test('quickAfterAdvanced', …)                  // (belowFloor, prev warning bf, next empty) → all; (applying, empty, status disabled) → applying; (all, empty, warning bf) → belowFloor
test('filter groups', …)                       // 4 nhóm theo thứ tự Q11; source không có excelImport; status có notYetEffective; time narrow '7 ngày', wide '7 ngày gần đây', null 'Mọi lúc'

// price_rule_list_cubit_test.dart
test('apply same advanced filter does nothing', …) // applyAdvancedFilter(empty) khi đang empty → searchCalls không đổi
test('apply same sort does nothing', …)            // applySort(updatedAtDesc) → searchCalls không đổi
test('cubit sends params from priceRuleSearchParams', …) // chip belowFloor + advanced status disabled → tham số lần cuối == priceRuleSearchParams(...)

// price_rule_filter_preview_cubit_test.dart (fake backend 24 giá riêng: 15 applying, 1 dưới sàn, 1 disabled source manual)
test('initial uses applied count without call', …)  // base appliedCount 24 → state.count 24, searchCalls 0
test('initial without count calls immediately', …)   // appliedCount null → 1 lời, limit 1, cursor null
test('select debounces and counts', …)               // select(status disabled) → trước 250ms count 24 (giữ cũ); sau 250ms 1 lời limit 1 → count 1
test('back to applied uses applied count', …)        // select(disabled) rồi select(empty) trong 250ms → 0 lời, count 24
test('stale count ignored', …)                       // lời 1 chậm 100ms, lời 2 nhanh → count của lời 2
test('error shows no count', …)                      // repository ném → count null, failed true
test('close cancels pending count', …)               // select(x); close() trước 250ms → 0 lời; lời đang bay về sau close không emit (không ném StateError)
test('preview count equals list total after apply', …) // 2 ca của Review Focus 1 + chip 'Tất cả', nháp chỉ đổi 'Thời gian' last7Days: n xem trước == listCubit.state.totalCount sau applyAdvancedFilter(draft) trên cùng fake backend
test('reset clears draft only', …)                   // reset() → draft empty; không gọi applyAdvancedFilter (cubit danh sách không đổi)
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/logic/`
- [ ] **Step 3: Cài đặt** Q2, Q3, Q4, Q5, Q11. Cubit danh sách chỉ đổi chỗ dựng tham số + 2 điều kiện bỏ qua.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 2: Nút phân đoạn + menu sắp xếp (hai khổ)

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/widgets/filter/pricing_segmented_choice.dart` (Q10)
- Create: `presentation/widgets/filter/price_rule_sort_menu.dart` (Q9)
- Modify: `presentation/widgets/list/price_rule_list_narrow.dart`, `price_rule_list_wide.dart`, `presentation/pages/pricing_list_page.dart` (`onSortSelected`, Q1)
- Delete: `presentation/widgets/price_rule_sort_bottom_sheet.dart`; gỡ export (Q13)
- Test: Create `test/features/pricing/presentation/widgets/filter/pricing_segmented_choice_test.dart`, `price_rule_sort_menu_test.dart`; Modify `test/features/pricing/presentation/t4f1_behavior_preservation_test.dart` (`t0_sort_sheet_applies`)

**Interfaces:**
- Consumes: Task 1 (`applySort` bỏ trùng).
- Produces: `PricingSegmentedChoice<T>`, `PricingSegmentStyle`; `PriceRuleSortMenu`, `PriceRuleSortMenuStyle` như Q9 / Q10.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// pricing_segmented_choice_test.dart
testWidgets('narrow fills width, selected brand', …)  // 3 ô ở 358: mỗi ô ≈ (358 − 6 − 4) / 3; ô chọn chữ textBrand, nền surface; Semantics selected
testWidgets('selected outside options lights none', …) // options [disabled, expired, needsReview], selected null → không ô nào selected
testWidgets('wide wraps to content', …)               // 6 ô trong 476 (680 − 2 viền − 40 đệm − 150 − 12): xuống 2 dòng, không exception; ô cao 30
testWidgets('narrow text scale 2.0 no overflow', …)   // 320, "Chưa hiệu lực" 2 dòng, không exception tràn

// price_rule_sort_menu_test.dart
testWidgets('wide: right aligned under button, 7 items, check on selected', …) // 1280: menu rộng 300, mép phải == mép phải nút ±1, đỉnh == đáy nút + 7 ±1; 'Sắp xếp danh sách'; mục chọn có VIcons.check
testWidgets('narrow: 4 groups, cap, warning icon', …) // 390: 'Sắp xếp theo'; 3 vạch ngăn; mục warningsFirst có VIcons.warning; mép phải 374 ±2
testWidgets('tap applies and closes', …)              // chạm 'Giá riêng cao → thấp' → onSelected(priceDesc); menu đóng
testWidgets('esc and outside tap close without select', …) // Esc → đóng, onSelected không gọi; mở lại, chạm ngoài → đóng, dòng phía dưới không mở (consumeOutsideTap)
testWidgets('narrow text scale 2.0 no overflow', …)

// t4f1_behavior_preservation_test.dart — t0_sort_sheet_applies (đổi có chủ đích T4-F2 Q9: menu, không còn "Áp dụng")
//   chạm Key btn_price_rule_sort → chạm ValueKey price_rule_sort_priceDesc → sort priceDesc gửi đi (giữ điều kiện kiểm)
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/filter/`
- [ ] **Step 3: Cài đặt** Q9, Q10; Narrow / Wide bọc nút sắp xếp, trang truyền `cubit.applySort`. Xoá sheet sắp xếp cũ.
- [ ] **Step 4: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/` ; `grep -rn "PriceRuleSortBottomSheet" apps/erp/lib apps/erp/test` → rỗng

### Task 3: iPhone — sheet bộ lọc

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/widgets/filter/price_rule_filter_sheet.dart` (Q6, Q7)
- Modify: `presentation/pages/pricing_list_page.dart` (`_openFilterSheet`: `PriceRuleFilterSheet.show(context, createPreview: () => PriceRuleFilterPreviewCubit(repository: <repository GetIt>, base: PriceRuleFilterBase(query, quick, applied, appliedCount)))` → kết quả khác `null` thì `applyAdvancedFilter`)
- Delete: `presentation/widgets/price_rule_filter_bottom_sheet.dart`, `presentation/models/price_rule_list_filters.dart`; gỡ export (Q13)
- Test: Create `test/features/pricing/presentation/widgets/filter/price_rule_filter_sheet_test.dart`; Modify `test/features/pricing/presentation/pages/pricing_pages_test.dart` (`h2_filter_sheet_chips`), `t4f1_behavior_preservation_test.dart` (`t0_filter_sheet_applies`)

**Interfaces:**
- Consumes: Task 1 (`PriceRuleFilterPreviewCubit`, `priceRuleFilterGroups`), Task 2 (`PricingSegmentedChoice`).
- Produces: `PriceRuleFilterSheet.show(BuildContext context, {required PriceRuleFilterPreviewCubit Function() createPreview}) → Future<PriceRuleAdvancedFilter?>`.

- [ ] **Step 1: Viết test (đỏ)** ở 390 × 844, fake backend như Task 1:

```dart
testWidgets('head, groups, default selections', …)   // 'Đặt lại' mờ (onPressed null), 'Bộ lọc', nút Đóng; 'Trạng thái','Cảnh báo','Nguồn tạo','Thời gian cập nhật'; 'Chưa hiệu lực' có; 'Nhập Excel' không; 'Mọi lúc' selected; 'Xem 24 giá riêng'
testWidgets('select updates count after debounce', …) // chạm price_rule_filter_status_disabled → pump 250ms → 'Xem 1 giá riêng'; 'Đặt lại' bật
testWidgets('status single choice across two rows', …) // chọn 'Đã tắt' rồi 'Chưa hiệu lực' → chỉ 'Chưa hiệu lực' selected
testWidgets('reset clears draft, keeps sheet open', …)  // chọn 2 nhóm → 'Đặt lại' → mọi nhóm về Tất cả / Mọi lúc; sheet còn; list cubit searchCalls không đổi
testWidgets('apply pops draft', …)                   // chọn 'Đã tắt' + 'Tạo thủ công' → 'Xem 1 giá riêng' → kết quả Future == PriceRuleAdvancedFilter(status: disabled, source: manual)
testWidgets('close, drag, scrim discard', …)         // ×, vuốt xuống, chạm nền → Future null; list searchCalls không đổi
testWidgets('count error shows Xem kết quả', …)      // repository ném khi đếm → 'Xem kết quả', nút bật
testWidgets('text scale 2.0 at 320 no overflow, body scrolls', …)

// pricing_pages_test.dart — h2_filter_sheet_chips viết lại (đổi có chủ đích T4-F2 Q11): mở PriceRuleFilterSheet.show → không 'Trùng rule','Dữ liệu lỗi','Từ đơn hàng','Migration','Nhập Excel'; có 'Chưa hiệu lực','Mọi lúc'
// t4f1_behavior_preservation_test.dart — t0_filter_sheet_applies (đổi cách bấm T4-F2 Q7): chạm 'Đã tắt' → Key btn_price_rule_filter_apply → statuses [disabled] gửi đi (giữ điều kiện kiểm)
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/filter/price_rule_filter_sheet_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → iPhone" + bảng ánh xạ. Xoá sheet lọc cũ + file re-export; đổi import còn lại sang `logic/price_rule_list_filters.dart`.
- [ ] **Step 4: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/ && dart analyze lib test` ; `grep -rn "PriceRuleFilterBottomSheet\|models/price_rule_list_filters" apps/erp/lib apps/erp/test` → rỗng

### Task 4: Web — bảng nổi bộ lọc

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/widgets/filter/price_rule_filter_panel.dart` (`PriceRuleFilterPanelAnchor`, `PriceRuleFilterPanel`, Q8)
- Modify: `presentation/widgets/list/price_rule_list_wide.dart` (`onFilterApplied`, Q1), `presentation/pages/pricing_list_page.dart`
- Test: Create `test/features/pricing/presentation/widgets/filter/price_rule_filter_panel_test.dart`; thêm ca vào `test/features/pricing/presentation/widgets/price_rule_list_wide_test.dart`

**Interfaces:**
- Consumes: Task 1 (`priceRuleFilterGroups`, `withGroupValue`), Task 2 (`PricingSegmentedChoice(style: wide)`).
- Produces: `PriceRuleFilterPanelAnchor` như Q8.

- [ ] **Step 1: Viết test (đỏ)** (1280 × 800 trong `StoreShell` thật, trừ ca 840):

```dart
testWidgets('panel under filter button, rows and foot', …) // Key price_rule_filter_panel; đỉnh == đáy nút + 7 ±1; mép trái == mép trái nút ±1; rộng 680; 4 hàng; 'Đang chọn 0 bộ lọc', 'Đặt lại', 'Áp dụng'; '7 ngày gần đây'
testWidgets('draft count in foot', …)                  // chọn 'Đã tắt', 'Tạo thủ công', '30 ngày gần đây' → 'Đang chọn 3 bộ lọc'; chưa gọi search
testWidgets('apply calls onFilterApplied and closes', …) // 'Áp dụng' → onFilterApplied(status disabled, source manual, last30Days); bảng đóng
testWidgets('reset clears draft only', …)              // 'Đặt lại' → 'Đang chọn 0 bộ lọc'; bảng còn; onFilterApplied không gọi
testWidgets('esc and outside tap discard', …)          // Esc → đóng, không gọi; mở lại → nháp = applied (không giữ lựa chọn cũ)
testWidgets('panel stays inside window at 840', …)     // 840 × 800: rect bảng right ≤ 840, left ≥ 0, rộng 680; không exception tràn
testWidgets('text scale 1.3 no overflow', …)
testWidgets('apply same filter no search', …)          // (wide_test, cubit thật + fake) mở, 'Áp dụng' không đổi gì → searchCalls không đổi
testWidgets('layout switch closes panel', …)           // mở ở 1280, đổi 390 → không còn Key price_rule_filter_panel; searchCalls không đổi (Q12)
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/filter/price_rule_filter_panel_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → Web" + bảng ánh xạ.
- [ ] **Step 4: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/presentation/`

### Task 5: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f2_filter_sort_golden_test.dart`
- Modify: `docs/requirements/TH-04-chinh-sach-gia.md` (US-01.3 FR-02: iPhone sheet thanh phân đoạn, chân "Xem `<n>` giá riêng" đếm trước khi áp, không có "Đang chọn n"; web bảng nổi "Đang chọn `<n>` bộ lọc · Đặt lại · Áp dụng"; "Đặt lại" chỉ xoá lựa chọn, chưa áp 🔧. US-01.4 FR-01: menu thả xuống dưới nút "Sắp xếp", chạm là áp, bỏ "Áp dụng" 🔧; mục 5.2 bảng PR-02 đổi tên widget)
- Modify: `docs/refactor/PLAN.md` (dòng "Theme 4 (TH-04)" cột "Plan chuyển Flutter": T4-F2 `📝` → `✅` khi xong — chỉ dấu + link), `specs/themes/theme-04/03.design/prototype/html/README.md` (điểm 18–21 ghi "đã sửa T4-F2"), `docs/refactor/CHECKLIST.md` (PR-02 cột "Mới")

**Interfaces:**
- Consumes: khuôn golden của `t4f1_list_golden_test.dart` (font, `RepaintBoundary`, ghi `${repoRoot()}/docs/refactor/plans/T4/img/T4-F2/flutter-<ca>-<rộng>.png`), dữ liệu `RULES` của F1.

- [ ] **Step 1: Golden** 3 ca × 390 / 1280 ở mục Ảnh (`filter__selected` = nháp `{disabled, manual, last30Days}`) + `filter__panel-840`, `filter__count-error-390`. Ca 1280 trong `StoreShell` thật.
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f2_filter_sort_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px (trừ vị trí bảng nổi Q8, ≤ 4 px vị trí menu Q9); lệch chấp nhận ghi ở Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/pricing && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng: PASS (trừ lỗi có sẵn ở `TEST-BASELINE.md`); không info / warning mới ở `features/pricing`; không vi phạm import mới.
- [ ] **Step 5: Tài liệu** (Files ở trên) và liệt kê toàn bộ file đã tạo / sửa / xoá ở mục Kết quả.

## Kiểm tay (người dùng)

- [ ] iPhone: "Lọc" → sheet; chạm vài ô, số "Xem n" đổi sau ~¼ giây; "Đặt lại" chỉ xoá lựa chọn; × / vuốt không áp; "Xem n" → danh sách đúng n, dòng "Đang lọc" (F1); tắt mạng rồi chạm ô → "Xem kết quả".
- [ ] iPhone: "⇅ <nhãn>" → menu đè lên nút, chạm mục áp ngay; chạm ngoài đóng, không mở dòng.
- [ ] Web 1280: "Bộ lọc" → bảng nổi dưới nút; Tab qua các ô, Enter chọn; "Áp dụng"; Esc bỏ; "Sắp xếp" → menu canh phải, Enter chọn.
- [ ] Web 840–1023: bảng nổi nằm trong cửa sổ; kéo cửa sổ qua 840 khi đang mở → bảng / menu đóng, không áp.
- [ ] CHECKLIST PR-02 cột "Mới".

## Kết quả

<!-- Phiên code ghi: số ca Task 0, file đã tạo / sửa / xoá, khác plan, lệch ảnh chấp nhận, lệnh kiểm + kết quả -->

## Review

<!-- Claude ghi sau khi người dùng code xong -->
