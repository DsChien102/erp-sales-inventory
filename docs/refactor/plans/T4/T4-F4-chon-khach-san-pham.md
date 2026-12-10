# T4-F4 Chọn khách / sản phẩm / đơn vị (PR-05…07) — Implementation Plan

> Phase: 10-8 (Theme 4 về Flutter) · Trạng thái: Plan ✅ (duyệt 2026-12-10, kể cả Q3 đổi quyền xem giá sàn và các mục "mặc định Claude chọn") | Làm ⬜ | Review ⬜
> Tài liệu: PLAN.md mục 10-8 dòng "Theme 4 (TH-04)"; TH-04 US-02.2, mục 5.1, 5.3 (bảng PR-05…07); README prototype điểm 39–45.
> **Phụ thuộc:** T4-F3 làm xong (form ở root navigator — F3 Q2; `PricingDialogFrame` — F3 Q15; `PricingSubrouteScope.isDialog` chọn thân — F3 Q11; dispatcher kiểu F3 Q23; `PriceRuleFormNarrow.onPickProductUnit`, `PriceRuleFormWide.onPickCustomer / onPickProduct / onPickUnit`, khoá F3 Q29).

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking. **Không có bước commit** (AGENTS.md): xong mỗi task liệt kê file đã sửa ở mục Kết quả.

**Goal:** Bỏ ba trang chọn toàn màn `/pricing/pick-*` (2 bước "chạm rồi bấm Chọn"). iPhone: sheet 88 % "Chọn khách hàng" và **một** sheet "Chọn sản phẩm & đơn vị" gộp nhóm theo sản phẩm (`form.js` chốt 2026-12-04). Web: ba hộp 720 dạng bảng chồng lên hộp form (`pick-web.js` chốt 2026-12-01). Cả hai khổ chạm dòng là chọn và đóng. Máy chủ có thêm một RPC trả sản phẩm kèm đơn vị và giá trong một lần gọi.

**Architecture:** Form gọi dispatcher `presentation/widgets/pick/price_rule_pick_prompts.dart`. Dispatcher theo `PricingSubrouteScope.isDialog` mở sheet (iPhone) hoặc hộp (web) và trả kết quả có kiểu. Dữ liệu đi `sheet / hộp → cubit → repository` (bỏ `GetIt` trong trang chọn). Khách lấy từ `PartnerRepository.search` như cũ. Sản phẩm + đơn vị + giá lấy từ RPC mới `pricing.search_products_for_price_rule`, dùng cho cả ba chỗ: sheet gộp iPhone, hộp sản phẩm web, hộp đơn vị web (lọc `p_product_id`).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0; Postgres (Supabase) migration.

**Spec:** thiết kế "Theme 4 về Flutter" duyệt trong chat 2026-12-10 (chép ở T4-F1 mục "Thiết kế đã duyệt": "Màn chọn khách / sản phẩm / đơn vị: bỏ route `/pricing/pick-*`, thành sheet (iPhone) / hộp chồng (web) trả kết quả về form (F4)"; "F4 sản phẩm kèm đơn vị + giá một lần gọi"). Nguồn hình: `specs/themes/theme-04/03.design/prototype/html/app/pick-web.js` (toàn bộ), `app/form.js:263-337`, `app/data.js:48-80`, `styles/t4.css:99-103`, `:636-664`, `:946-984`.

## Global Constraints

- Như T4-F1 Global Constraints (chữ / RPC cũ / `Key` giữ trừ điều ghi ở Quyết định; màu `context.vColors` / `VColors.*`, số không có token kèm `// t4.css:<dòng>`; không sửa `c45_design_system`; không import `presentation/` / `logic/` feature khác — `pricing/logic` được import `partner/data`, `catalog/data` (SCOPE 3.1); chỉ chạy test liệt kê; `dart run tool/check_feature_imports.dart` không thêm vi phạm).
- **Migration mới** (thêm hàm, không định nghĩa lại hàm cũ ⇒ không vướng quy tắc "sửa thẳng migration gốc"): `supabase/migrations/20261210001_pricing_search_products_for_price_rule.sql`, header theo `supabase/migrations/README.md` mục 2 (`Kind: patch`, `Intent: pricing_price_rule_product_options`, `Context: TH-04 / US-02.2`, `Touches: _search_product_options_for_pricing, search_products_for_price_rule`). `pricing` chưa có trong `supabase/schema.lock.yaml` (grep 2026-12-10) ⇒ ghi `REGISTRY.yaml`: hai dòng hàm (khối `catalog:` và `pricing:`) + tên file cuối danh sách migration. Lệnh DB người dùng tự chạy.
- Giữ khoá F3 Q29 (`btn_price_rule_pick_customer`, `btn_price_rule_pick_product_unit`, `btn_price_rule_pick_product`, `btn_price_rule_pick_unit`).
- Tiền: `MoneyFormatter.format(amountMinor:, currencyCode:)` (`115.741đ` — trùng `dong()` của prototype với số dương).

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | **RPC mới** `pricing.search_products_for_price_rule(p_tenant_id uuid, p_keyword text default null, p_product_id uuid default null, p_limit integer default 30) returns jsonb`, `security definer`, `set search_path = pricing, iam, pg_temp`, `grant execute … to authenticated`. Thiếu quyền `pricing.customer_price_rule.create` → `pricing._raise_pricing_error('NO_PERMISSION', …, {'permission': 'pricing.customer_price_rule.create'})`. `p_limit` kẹp 1…50. Đọc qua helper `catalog._search_product_options_for_pricing(p_tenant_id, p_keyword, p_product_id, p_limit) returns jsonb` (`stable security definer`, `revoke all … from public, anon, authenticated, service_role` — như `_get_product_price_band_snapshot_for_pricing`), pricing chỉ ẩn giá sàn. Trả `{"items": [{"product_id", "product_name", "currency_code", "units": [{"product_unit_id", "unit_name", "is_base_unit", "list_price_minor", "floor_price_minor", "floor_price_hidden"}]}]}` | Thiết kế đã duyệt "F4 sản phẩm kèm đơn vị + giá một lần gọi"; theo lối ranh giới `catalog._*_for_pricing` sẵn có |
| Q2 | **Quy tắc helper** (chép join + `minor_units_valid` từ `catalog._get_product_price_band_snapshot_for_pricing`, `20260725002…sql:26-104` ⇒ thứ sheet hiện = thứ `create` nhận): sản phẩm `business_status = 'active'` (không `soft_deleted`); đơn vị `is_active`; khung giá `status = 'active'`, `effective_from <= now()`, `effective_to is null or > now()`; `currency_code = upper(coalesce(bp.currency, 'VND'))`; giá không nguyên → `null`. Từ khoá: chép khối khớp của `catalog.search_products` (`20260805003…sql:78-100`, `:146-156`: `search_text like` không dấu, SKU bằng / tiền tố, mã vạch bằng). `p_product_id` khác `null` → chỉ sản phẩm đó (vẫn áp điều kiện active). Thứ tự sản phẩm `updated_at desc, id` (như mặc định `search_products` mà trang chọn cũ dùng); đơn vị `is_base_unit desc, unit_name asc` (như `list_product_units`). Sản phẩm **không có đơn vị active vẫn trả** với `units: []` | Sheet iPhone cần nhóm "Chưa có đơn vị bán — không chọn được" |
| Q3 | **Giá sàn theo quyền pricing** 🔧: `floor_price_hidden = floor is not null and not iam.has_permission(p_tenant_id, 'pricing.customer_price_rule.override_floor_price')`; ẩn → `floor_price_minor = null` (cùng công thức `_customer_price_rule_result`, `20260805001…sql:150-158`). Cũ: trang chọn đơn vị dùng `get_product_price_band_snapshot` ẩn theo `catalog.product.manage_pricing` ⇒ sheet và so sánh trong form có thể khác chi tiết giá riêng đã lưu | Một quyền cho cả theme |
| Q4 | **Sửa kèm — quyền chọn đơn vị** 🔧: trang cũ gọi `catalog.list_product_units` cần `catalog.product.manage_units` (`20260709005…sql:396`) ⇒ người có quyền tạo giá riêng nhưng không có quyền quản lý đơn vị **không chọn được đơn vị**. RPC mới chỉ cần quyền tạo giá riêng | Thấy khi viết plan |
| Q5 | **Mẫu dữ liệu** (`data/models/price_rule_product_option.dart`, export ở `data/models.dart`): `final class PriceRuleUnitOption extends Equatable { String productUnitId; String unitName; bool isBase; int? listPriceMinor; int? floorPriceMinor; bool floorPriceHidden; }`; `final class PriceRuleProductOption extends Equatable { String productId; String productName; String currencyCode; List<PriceRuleUnitOption> units; PriceRuleUnitOption? get baseUnit; }`. Parser `List<PriceRuleProductOption> priceRuleProductOptionsFromJson(Object? payload)` ở `data/mappers/price_rule_product_option_json.dart`: thiếu `items` / không phải list → `[]`; một sản phẩm thiếu `product_id` hoặc `product_name` → bỏ sản phẩm đó; đơn vị thiếu id / tên → bỏ đơn vị đó; số đọc `num` → `int` | Kết quả có kiểu thay `Map<String, String>` |
| Q6 | **Repository:** `CustomerPriceRuleRepository.searchProductsForRule({String? keyword, String? productId, int limit = 30}) → Future<List<PriceRuleProductOption>>` (`_guard` như các hàm khác ⇒ ném `AppException`). Từ khoá `trim`, rỗng → `null` | Page → Cubit → Repository |
| Q7 | **Trạng thái chọn chung** (`logic/price_rule_pick_state.dart`): `enum PriceRulePickStatus { loading, loaded, failed }`; `final class PriceRulePickState<T> extends Equatable { PriceRulePickStatus status; List<T> items; String query; }` | Hai cubit cùng một hình |
| Q8 | **`PriceRuleCustomerPickCubit({required PartnerRepository repository, Duration debounce = const Duration(milliseconds: 300)})`** (`logic/price_rule_customer_pick_cubit.dart`) — `Cubit<PriceRulePickState<PartnerListItemDto>>`: `load()` (gọi khi tạo), `search(String q)` (chờ `debounce` rồi tải; cùng `q.trim()` với lần đang có → bỏ qua), `retry()`. Gọi `repository.search(query: q.isEmpty ? null : q, role: PartnerRoleType.customer, requireAnyRole: true, status: PartnerStatus.active, limit: 30)` (giữ tham số trang cũ). **Số thứ tự yêu cầu**: mỗi lần tải `++_seq`; kết quả / lỗi về với `seq != _seq` → bỏ ⇒ gõ nhanh, lời trả về sau cùng của **từ khoá cuối** thắng. Đang có danh sách mà tìm lại → `status: loading`, giữ `items` cũ (thân vẽ khung xương) | TH-04 US-02.2 FR-01 |
| Q9 | **`PriceRuleProductPickCubit({required CustomerPriceRuleRepository repository, String? productId, Duration debounce = 300 ms})`** — `Cubit<PriceRulePickState<PriceRuleProductOption>>`, cùng `load / search / retry` + số thứ tự như Q8; gọi `searchProductsForRule(keyword:, productId:)`. Một cubit cho sheet gộp iPhone, hộp sản phẩm web (`productId: null`), hộp đơn vị web (`productId: form.productId`, không tìm) | Một RPC cho ba chỗ |
| Q10 | **Form cubit** (`logic/price_rule_form_cubit.dart`) — kết quả có kiểu, sửa lẫn "thiếu" với "ẩn" 🔧 (cũ `floorPriceHidden: floorPriceMinor == null` — thiếu giá sàn bị coi là ẩn): `selectProduct(PriceRuleProductOption p)`: **cùng `productId` đang chọn → không làm gì** (giữ đơn vị; US-02.2 FR-04 chỉ khi đổi); khác → `productId`, `productName`, xoá `productUnitId / productUnitName`, giá theo `p.baseUnit` (`list`, `floor`, `floorHidden`; không có ĐV cơ bản → `null`, `null`, `false`), `isDirty: true`. `selectProductUnit(PriceRuleUnitOption u)`: **thay** cả ba giá theo `u` (bỏ fallback `?? current.listPriceMinor` — ĐV thiếu giá hiện tại đang hiện giá của ĐV cơ bản 🔧). `selectProductAndUnit(PriceRuleProductOption p, PriceRuleUnitOption u)`: **một** `emit` (iPhone). `selectCustomer` giữ chữ ký. **Xoá** `PriceRuleAdvisoryLookup`, tham số `advisoryLookup`, `_applyAdvisory` (grep 2026-12-10: không nơi nào truyền) | Sheet iPhone chọn cả hai một lần |
| Q11 | **Dispatcher** (`presentation/widgets/pick/price_rule_pick_prompts.dart`), mọi hàm nhận `PriceRuleCustomerPickCubit Function()` / `PriceRuleProductPickCubit Function()` (trang tạo bằng repository GetIt sẵn có; sheet / hộp bọc `BlocProvider(create:)` ⇒ cubit tự `close` — như T4-F2 Q7): `Future<PartnerListItemDto?> pickPriceRuleCustomer(BuildContext, {String? selectedId, required … createCubit})` (cả hai khổ); `Future<({PriceRuleProductOption product, PriceRuleUnitOption unit})?> pickPriceRuleProductUnit(BuildContext, {String? selectedUnitId, required … createCubit})` (iPhone); `Future<PriceRuleProductOption?> pickPriceRuleProduct(BuildContext, {String? selectedId, required … createCubit})` (web); `Future<PriceRuleUnitOption?> pickPriceRuleUnit(BuildContext, {required String productName, String? selectedId, required … createCubit})` (web). `isDialog` → `showDialog(useRootNavigator: true, barrierColor: VColors.neutral900.withValues(alpha: .48))`; không → `showVBottomSheet` (không `title`, `semanticLabel` = tiêu đề) | Cùng lối F3 Q23 |
| Q12 | **Trang form nối** (`pricing_form_page.dart`, thay đoạn `push('/pricing/pick-*')` của F3 Q13): `onPickCustomer` → `pickPriceRuleCustomer(selectedId: form.customerId)` → có kết quả → `selectCustomer(customerId, customerName: displayName, customerRoleLabel: priceRuleCustomerRoleLabel(roles))`; iPhone `onPickProductUnit` → `pickPriceRuleProductUnit(selectedUnitId: form.productUnitId)` → `selectProductAndUnit`; web `onPickProduct` → `selectProduct`; web `onPickUnit` → `pickPriceRuleUnit(productName: form.productName!, productId → cubit, selectedId: form.productUnitId)` → `selectProductUnit`. Widget form (Narrow / Wide) **không đổi** | F3 đã chừa callback |
| Q13 | **Chọn một lần:** sheet / hộp giữ cờ `_done`; chạm dòng lần đầu → `_done = true` → `Navigator.pop(result)`; chạm tiếp (chạm đúp, chạm trong lúc hoạt ảnh đóng) bị bỏ ⇒ không `pop` lần hai làm đóng luôn form và mất chữ đang nhập | Rủi ro thật khi bỏ nút "Chọn" |
| Q14 | **Sheet iPhone** (← `form.js pickSheet`, `t4.css:946-984`): cao **0.88 × cao màn** khi đủ chỗ. `showVBottomSheet` đặt thân trong `maxHeight 0.95 × H` và tự đệm `viewInsets.bottom` (bàn phím) ⇒ thân cố định 0.88 H sẽ tràn khi bàn phím bật (ô tìm `autofocus`). Thân: `LayoutBuilder` → `SizedBox(height: math.min(0.88 * H - 20 /* tay nắm 4 + đệm — kiểm v_bottom_sheet.dart:55-75 */, constraints.maxHeight))`; nếu `constraints.maxHeight` vô hạn (thân `VBottomSheet` không nằm trong `Flexible`) thì tự tính `0.95 * H - 20 - viewInsets.bottom - viewPadding.bottom`. Trong: đầu · ô tìm · `Expanded(danh sách)` | Review Focus 1 |
| Q15 | **Hộp web** (← `pick-web.js modal`, `t4.css:636-664`): `Dialog(backgroundColor: transparent, insetPadding: 16)` → `ConstrainedBox(maxWidth: 720, maxHeight: 0.8 × H)` → `PricingDialogFrame(title, onClose: pop(null), scrollBody: false, bodyPadding: EdgeInsets.zero, body: Column(ô tìm \| khe 8, đầu bảng, Flexible(thân)))` — không chân. Bóng giữ của khung F3 (`α.16`; prototype `α.2`, `t4.css:637` — lệch chấp nhận, không thêm tham số) | Một khung cho mọi hộp Theme 4 |
| Q16 | **Đơn vị web có phụ đề tên sản phẩm** (**mặc định Claude chọn**): `PricingDialogFrame(subtitle: productName)`. Prototype web không có, nhưng README điểm 42 ghi "không ghi đang chọn đơn vị của sản phẩm nào" là lỗi của màn cũ ⇒ sửa luôn. Lệch có chủ đích ở golden | README 42 |
| Q17 | **Trạng thái thân** (cả hai khổ, chữ giữ của trang cũ): `loading` → khung xương (iPhone 5 hàng; web khách / SP 5 hàng, ĐV 4 hàng); `failed` → "Đã xảy ra lỗi" + câu riêng ("Không tải được danh sách khách hàng." / "…sản phẩm." / "…đơn vị bán.") + "Thử lại" (`retry`) — hộp trung tính như prototype (README 43 chỉ ghi nhận, prototype chốt vẫn trung tính); `loaded` rỗng: khách "Không tìm thấy khách hàng" (icon `person`), SP "Không tìm thấy sản phẩm" (icon `inventory`), kèm "Thử từ khóa khác hoặc kiểm tra chính tả."; ĐV web "Chưa có đơn vị bán" + "Sản phẩm này chưa được cấu hình đơn vị bán." (icon `straighten`). Rỗng khi **chưa gõ** dùng cùng chữ (**mặc định Claude chọn** — prototype không vẽ) | `pick-web.js:25-28`, `form.js:291-295` |
| Q18 | **Hàm thuần** (`logic/price_rule_pick_view.dart`): `String priceRuleCustomerRoleLabel(List<PartnerRoleType> roles)` (chuyển nguyên `_partnerRoleLabel` của trang cũ: "KH & NCC" / "Khách hàng" / "Nhà cung cấp" / "Chưa có vai trò"); `String? priceRuleCustomerSubline(PartnerListItemDto c)` = `[c.email ?? c.phone, if (có supplier) 'Cũng là NCC'].whereType<String>().join(' · ')`, rỗng → `null` (iPhone); `String? priceRuleUnitFloorLine(PriceRuleUnitOption u)` = ẩn → `null`; thiếu → `'Không có giá sàn'`; có → `'Giá sàn <money>'` (iPhone); `String priceRuleUnitCountText(int n)` = `n > 0 ? '$n đơn vị' : ''` | Test được độc lập |
| Q19 | **Ô tìm:** `VSearchBar(controller, autofocus: true, onChanged: cubit.search, onClear: → controller.clear() + cubit.search(''))`; iPhone cao 44, gợi ý "Tìm tên hoặc số điện thoại" / "Tìm tên sản phẩm"; web cao 40, gợi ý "Tìm tên hoặc số điện thoại khách hàng..." / "Tìm tên sản phẩm..."; hộp đơn vị **không** có ô tìm (khe 8). **Kiểm** `VSearchBar` hạ được cao 40 / 44; không thì bọc `SizedBox(height:)` như F1 ô tìm bảng web | `form.js:295`, `:330`; `pick-web.js:33`, `:50` |
| Q20 | **Route cũ:** xoá 3 `GoRoute` con `pick-customer`, `pick-product`, `pick-unit/:productId` (trang) và import `app_router.dart:116-118`. Đường dẫn cũ còn trong dấu trang / lịch sử trình duyệt: `/pricing/pick-customer` sẽ khớp `:ruleId` → chi tiết tải id không phải UUID ⇒ lỗi hệ thống; `/pricing/pick-unit/sp1` không khớp route nào ⇒ trang lỗi go_router (redirect ở route cha **không** chạy cho đường không khớp). Nên **giữ ba route con chỉ để chuyển hướng**, khai báo **trước** `:ruleId`: `GoRoute(path: 'pick-customer' \| 'pick-product' \| 'pick-unit/:productId', redirect: (_, _) => '/pricing/new')` (**mặc định Claude chọn**) | Review Focus 4 |
| Q21 | **Xoá** `pages/pricing_pick_customer_page.dart`, `pricing_pick_product_page.dart`, `pricing_pick_unit_page.dart`, `widgets/pricing_selectable_entity_card.dart`, ba test `test/features/pricing/presentation/pages/pricing_pick_*_page_test.dart` (ca giữ hành vi chuyển sang test cubit, Task 2), dòng export ở `lib/features/pricing/presentation.dart` (grep trước khi xoá) | Thay bằng sheet / hộp |
| Q22 | **Khoá mới:** sheet `Key('price_rule_customer_pick_sheet')`, `Key('price_rule_product_unit_pick_sheet')`; hộp `Key('price_rule_customer_pick_dialog' \| 'price_rule_product_pick_dialog' \| 'price_rule_unit_pick_dialog')`; dòng `ValueKey('price_rule_pick_customer_<id>')`, `ValueKey('price_rule_pick_product_<productId>')` (web), `ValueKey('price_rule_pick_unit_<productUnitId>')` (cả hai khổ); ô tìm `Key('input_price_rule_pick_search')`; "Thử lại" `Key('btn_price_rule_pick_retry')`; × `Key('btn_price_rule_pick_close')`; khung xương `Key('price_rule_pick_skeleton')` | Test không phụ thuộc chữ |

## Ảnh

Nguồn: `tools/proto-final/` **chụp lại 2026-12-10** (`node tools/capture.mjs pick-`; ảnh 2026-12-06 cũ hơn `form.js` / `t4.css` sửa 2026-12-09), đã chép vào `img/T4-F4/`. 390 × 844 / 1280 × 800. Cột Flutter: golden Task 6.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| pick-customer__loaded | ![](img/T4-F4/proto-pick-customer__loaded-390.png) | ![](img/T4-F4/flutter-pick-customer__loaded-390.png) | ![](img/T4-F4/proto-pick-customer__loaded-1280.png) | ![](img/T4-F4/flutter-pick-customer__loaded-1280.png) |
| pick-customer__selected | ![](img/T4-F4/proto-pick-customer__selected-390.png) | ![](img/T4-F4/flutter-pick-customer__selected-390.png) | ![](img/T4-F4/proto-pick-customer__selected-1280.png) | ![](img/T4-F4/flutter-pick-customer__selected-1280.png) |
| pick-customer__loading | ![](img/T4-F4/proto-pick-customer__loading-390.png) | ![](img/T4-F4/flutter-pick-customer__loading-390.png) | ![](img/T4-F4/proto-pick-customer__loading-1280.png) | ![](img/T4-F4/flutter-pick-customer__loading-1280.png) |
| pick-customer__empty | ![](img/T4-F4/proto-pick-customer__empty-390.png) | ![](img/T4-F4/flutter-pick-customer__empty-390.png) | ![](img/T4-F4/proto-pick-customer__empty-1280.png) | ![](img/T4-F4/flutter-pick-customer__empty-1280.png) |
| pick-customer__error | ![](img/T4-F4/proto-pick-customer__error-390.png) | ![](img/T4-F4/flutter-pick-customer__error-390.png) | ![](img/T4-F4/proto-pick-customer__error-1280.png) | ![](img/T4-F4/flutter-pick-customer__error-1280.png) |
| pick-product__loaded | ![](img/T4-F4/proto-pick-product__loaded-390.png) | ![](img/T4-F4/flutter-pick-product__loaded-390.png) | ![](img/T4-F4/proto-pick-product__loaded-1280.png) | ![](img/T4-F4/flutter-pick-product__loaded-1280.png) |
| pick-product__selected | ![](img/T4-F4/proto-pick-product__selected-390.png) | ![](img/T4-F4/flutter-pick-product__selected-390.png) | ![](img/T4-F4/proto-pick-product__selected-1280.png) | ![](img/T4-F4/flutter-pick-product__selected-1280.png) |
| pick-product__empty | ![](img/T4-F4/proto-pick-product__empty-390.png) | ![](img/T4-F4/flutter-pick-product__empty-390.png) | ![](img/T4-F4/proto-pick-product__empty-1280.png) | ![](img/T4-F4/flutter-pick-product__empty-1280.png) |
| pick-product__error | ![](img/T4-F4/proto-pick-product__error-390.png) | ![](img/T4-F4/flutter-pick-product__error-390.png) | ![](img/T4-F4/proto-pick-product__error-1280.png) | ![](img/T4-F4/flutter-pick-product__error-1280.png) |
| pick-unit__loaded | — | — | ![](img/T4-F4/proto-pick-unit__loaded-1280.png) | ![](img/T4-F4/flutter-pick-unit__loaded-1280.png) |
| pick-unit__selected | — | — | ![](img/T4-F4/proto-pick-unit__selected-1280.png) | ![](img/T4-F4/flutter-pick-unit__selected-1280.png) |
| pick-unit__empty | — | — | ![](img/T4-F4/proto-pick-unit__empty-1280.png) | ![](img/T4-F4/flutter-pick-unit__empty-1280.png) |
| pick-unit__error | — | — | ![](img/T4-F4/proto-pick-unit__error-1280.png) | ![](img/T4-F4/flutter-pick-unit__error-1280.png) |

Thêm (không có cặp prototype): `flutter-pick-product__loading-390.png` / `-1280.png`, `flutter-pick-unit__loading-1280.png`, `flutter-pick-customer__loaded-840.png` (hộp 720 trong 840, không thanh bên).

**Lệch có chủ đích:**
- Ca 390 `pick-product__*` là **sheet gộp** "Chọn sản phẩm & đơn vị" (prototype cũng vậy — `main.js:80-83`); ca `selected` 390 chọn đơn vị `u1` (Hộp), 1280 chọn sản phẩm `sp1`.
- Nền 1280: bảng F1 + hộp form F3 (khách / SP đã chọn theo `customerPickBackground` / `productUnitPickBackground` / `formState('customer-picked')`) — so cả nền.
- `pick-unit__*` 1280 có phụ đề "Amoxicillin 500mg" (Q16).
- Ô hộp sản phẩm iPhone dùng `VIcons.inventory` (prototype `package` — DS không có, grep `v_icons.dart` 2026-12-10).
- Golden không có bàn phím (ô tìm `autofocus` nhưng test không bật bàn phím ảo).

## Code prototype (chép nguyên văn)

### Dữ liệu mẫu — `app/data.js:48-80`

```js
/** Màn chọn khách: PartnerRepository.search(role customer, active, limit 30). Thẻ: tên, email ?? SĐT, nhãn vai trò. */
export const CUSTOMERS = [
  { id: 'c1', name: 'Công ty TNHH Thú y An Phát', sub: 'muahang@anphatvet.vn', role: 'KH & NCC' },
  { id: 'c2', name: 'Nguyễn Văn Hùng', sub: '0912 345 678', role: 'Khách hàng' },
  { id: 'c3', name: 'Đại lý Thuốc thú y Minh Tâm', sub: '0292 373 1188', role: 'Khách hàng' },
  { id: 'c4', name: 'Trần Thị Mai', sub: '0987 654 321', role: 'Khách hàng' },
  { id: 'c5', name: 'Lê Hoàng Phúc', sub: '0903 112 233', role: 'Khách hàng' },
];

/** Màn chọn sản phẩm: ProductListItemDto — "Giá hiện tại" là listBeforeVat (trước VAT; danh sách sản phẩm Theme 2 hiện giá sau VAT). */
export const PRODUCTS = [
  { id: 'sp1', name: 'Amoxicillin 500mg', listBeforeVat: 115741, baseUnit: 'Hộp' },
  { id: 'sp2', name: 'Thức ăn hạt cho chó con 1,5kg', listBeforeVat: 267593, baseUnit: 'Túi' },
  { id: 'sp3', name: 'Vắc-xin 5 bệnh cho chó', listBeforeVat: null, baseUnit: 'Lọ' },
  { id: 'sp4', name: 'Dầu tắm trị ve rận cho chó mèo 250ml', listBeforeVat: 87963, baseUnit: 'Chai' },
  { id: 'sp5', name: 'Men tiêu hoá Bio-Pet', listBeforeVat: null, baseUnit: null },
  { id: 'sp8', name: 'Pate cho mèo vị cá ngừ 85g', listBeforeVat: 16667, baseUnit: 'Lon' },
];

/** Màn chọn đơn vị: ProductUnitDto + ProductPriceBandSnapshotItemDto (trước VAT). */
export const UNITS = [
  { id: 'u1', name: 'Hộp', base: true, list: 115741, floor: 90741, floorHidden: false },
  { id: 'u2', name: 'Vỉ', base: false, list: 12500, floor: null, floorHidden: false },
  { id: 'u3', name: 'Viên', base: false, list: null, floor: 4000, floorHidden: false },
  { id: 'u5', name: 'Gói dùng thử', base: false, list: null, floor: null, floorHidden: false },
  { id: 'u4', name: 'Thùng (20 hộp)', base: false, list: 2200000, floor: 1800000, floorHidden: true },
];
```

Golden chép thành `PartnerListItemDto` / `PriceRuleProductOption` (sản phẩm khác `sp1` có một đơn vị cơ bản theo `UNITS_OF` dưới; `sp5` `units: []`).

### iPhone — `app/form.js:263-337`

```js
const pickError = (msg) => legacyEmpty({ ic: 'error', title: 'Đã xảy ra lỗi', desc: msg, action: 'Thử lại' });

/** Khung sheet chọn iPhone dùng chung PR-05 / PR-06 (chốt 2026-12-04): sheet 88% đè lên form, tiêu đề + ×, ô tìm tự focus, danh sách hàng phẳng. */
function pickSheet({ title, sub = '', hint, query = '', body }) {
  return `<div class="sh-scrim sh-scrim--sheet t4-m3scrim"><section class="t4-sheet t4mk" role="dialog" aria-modal="true" aria-label="${esc(title)}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    <header class="t4mk-head"><div class="t4mk-titles"><h2>${esc(title)}</h2>${sub ? `<p>${esc(sub)}</p>` : ''}</div><button type="button" class="t4mk-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="t4mk-search">${searchBar({ value: query, hint, clear: !!query, focused: true })}</div>
    <div class="t4mk-scroll">${body}</div>
  </section></div>`;
}

const pickSkelRows = (n = 5) => `<ul class="t4mk-list">${`<li class="t4mk-row" aria-hidden="true">${skeleton(40, { w: '40px', radius: 20 })}<span class="t4mk-main">${skeleton(14, { w: '180px', radius: 4 })}<i class="t4-gap" style="height:6px"></i>${skeleton(12, { w: '110px', radius: 4 })}</span></li>`.repeat(n)}</ul>`;

export function customerPickSheet(state) {
  const sel = state === 'selected' ? 'c1' : null;
  const query = state === 'empty' ? 'hoàng long' : '';
  const row = (c) => {
    const on = c.id === sel;
    return `<li><button type="button" class="t4mk-row${on ? ' is-sel' : ''}" aria-pressed="${on}">${avatar(c.name)}<span class="t4mk-main"><b>${esc(c.name)}</b><span>${esc(c.sub)}${c.role === 'KH & NCC' ? ' · Cũng là NCC' : ''}</span></span>${on ? icon('check', 't4mk-ck') : ''}</button></li>`;
  };
  let body;
  if (state === 'loading') body = pickSkelRows();
  else if (state === 'error') body = pickError('Không tải được danh sách khách hàng.');
  else if (state === 'empty') body = legacyEmpty({ ic: 'user', title: 'Không tìm thấy khách hàng', desc: 'Thử từ khóa khác hoặc kiểm tra chính tả.' });
  else body = `<ul class="t4mk-list">${CUSTOMERS.map(row).join('')}</ul>`;
  return pickSheet({ title: 'Chọn khách hàng', hint: 'Tìm tên hoặc số điện thoại', query, body });
}

const UNITS_OF = (p) => (p.id === 'sp1' ? UNITS : p.baseUnit ? [{ id: `${p.id}-base`, name: p.baseUnit, base: true, list: p.listBeforeVat, floor: null, floorHidden: false }] : []);

export function productUnitPickSheet(state) {
  const sel = state === 'selected' ? 'u1' : null;
  const query = state === 'empty' ? 'xyz' : '';
  const urow = (u) => {
    const on = u.id === sel;
    // Giá sàn ẩn (không có quyền xem) → không có dòng; thiếu giá sàn → "Không có giá sàn".
    const floor = u.floorHidden ? '' : u.floor != null ? `Giá sàn ${dong(u.floor)}` : 'Không có giá sàn';
    const side = u.list != null ? `<b>${dong(u.list)}</b><small>giá hiện tại</small>` : '<small>Chưa có giá</small>';
    return `<li><button type="button" class="t4mk-row t4mu-row${on ? ' is-sel' : ''}" aria-pressed="${on}"><span class="t4mk-main"><b>${esc(u.name)}${u.base ? '<i class="t4mu-base">Cơ bản</i>' : ''}</b>${floor ? `<span>${floor}</span>` : ''}</span><span class="t4mp-side">${side}</span>${on ? icon('check', 't4mk-ck') : ''}</button></li>`;
  };
  const group = (p) => {
    const units = UNITS_OF(p);
    return `<li class="t4mu-grp"><p class="t4mu-gh"><span class="t4mp-box">${icon('package')}</span><b>${esc(p.name)}</b><span>${units.length ? `${units.length} đơn vị` : ''}</span></p>${units.length ? `<ul>${units.map(urow).join('')}</ul>` : '<p class="t4mu-none">Chưa có đơn vị bán — không chọn được</p>'}</li>`;
  };
  let body;
  if (state === 'loading') body = pickSkelRows();
  else if (state === 'error') body = pickError('Không tải được danh sách sản phẩm.');
  else if (state === 'empty') body = legacyEmpty({ ic: 'inventory', title: 'Không tìm thấy sản phẩm', desc: 'Thử từ khóa khác hoặc kiểm tra chính tả.' });
  else body = `<ul class="t4mk-list t4mu-groups">${PRODUCTS.map(group).join('')}</ul>`;
  return pickSheet({ title: 'Chọn sản phẩm & đơn vị', sub: 'Chạm một dòng để chọn cả sản phẩm và đơn vị', hint: 'Tìm tên sản phẩm', query, body });
}
```

(`avatar` = `ds.js:115`: `VIconBox` tròn 40, chữ 14, tone success. `legacyEmpty` = `VEmptyState` không nền.)

### Web — `app/pick-web.js:11-69`

```js
const av = (n) => `<span class="t4pk-av" aria-hidden="true">${esc(initials(n))}</span>`;
const box = () => `<span class="t4pk-av t4pk-av--box" aria-hidden="true">${icon('inventory')}</span>`;
const mono = (v) => (v == null ? '<span class="t4pk-none">—</span>' : `<span class="t4pk-mono">${dong(v)}</span>`);
const check = (on) => `<span class="t4pk-check">${on ? icon('check') : ''}</span>`;

const empty = (ic, title, desc, action = '') => `<div class="t4pk-center">${emptyState({ header: [emptyMedia(ic), emptyTitle(title), emptyDesc(desc)], fill: false, content: action ? `${gap(24)}${button(action)}` : '' })}</div>`;

function modal({ title, search, cols, head, rows, body }) {
  return `<div class="sh-scrim sh-scrim--dialog t4pk-dim"><section class="t4pk-modal" role="dialog" aria-modal="true" aria-label="${esc(title)}" style="--pk-cols:${cols}">
    <header class="t4fd-head"><div><h2>${esc(title)}</h2></div><button type="button" class="t4fd-x" aria-label="Đóng">${icon('close')}</button></header>
    ${search ? `<div class="t4pk-search">${searchBar(search)}</div>` : '<div class="t4pk-gap"></div>'}
    ${body ?? `<div class="t4pk-thead">${head.map(([l, num]) => `<span${num ? ' class="is-num"' : ''}>${l}</span>`).join('')}</div><div class="t4pk-tbody" role="listbox">${rows}</div>`}
  </section></div>`;
}

const tr = (on, cells) => `<button type="button" role="option" aria-selected="${on}" class="t4pk-tr${on ? ' is-on' : ''}">${cells}</button>`;
const skelRows = (n) => Array.from({ length: n }, () => `<div class="t4pk-tr t4pk-tr--skel">${skeleton(32, { radius: 16, w: '32px' })}${skeleton(14, { w: '70%', radius: 4 })}${skeleton(12, { w: '60%', radius: 4 })}${skeleton(18, { w: '70px', radius: 9 })}<span></span></div>`).join('');

export function webCustomerPick(state) {
  const sel = state === 'selected' ? 'c1' : null;
  const query = state === 'empty' ? 'hoàng long' : '';
  const search = { value: query, hint: 'Tìm tên hoặc số điện thoại khách hàng...', clear: !!query, focused: true };
  const head = [[''], ['Khách hàng'], ['Liên hệ'], ['Vai trò'], ['']];
  const cols = '32px minmax(0,1.4fr) minmax(0,1fr) 110px 20px';
  let body = null; let rows = '';
  if (state === 'error') body = empty('error', 'Đã xảy ra lỗi', 'Không tải được danh sách khách hàng.', 'Thử lại');
  else if (state === 'empty') body = empty('user', 'Không tìm thấy khách hàng', 'Thử từ khóa khác hoặc kiểm tra chính tả.');
  else if (state === 'loading') rows = skelRows(5);
  else rows = CUSTOMERS.map((c) => tr(c.id === sel, `${av(c.name)}<b>${esc(c.name)}</b><span class="t4pk-sub">${esc(c.sub)}</span><span class="t4pk-role">${esc(c.role)}</span>${check(c.id === sel)}`)).join('');
  return `${webFormPage(formState('new'))}${modal({ title: 'Chọn khách hàng', search, cols, head, rows, body })}`;
}

export function webProductPick(state) {
  const sel = state === 'selected' ? 'sp1' : null;
  const query = state === 'empty' ? 'xyz' : '';
  const search = { value: query, hint: 'Tìm tên sản phẩm...', clear: !!query, focused: true };
  const head = [[''], ['Sản phẩm'], ['Giá hiện tại', true], ['Đơn vị cơ bản'], ['']];
  const cols = '32px minmax(0,1.6fr) 120px 120px 20px';
  let body = null; let rows = '';
  if (state === 'error') body = empty('error', 'Đã xảy ra lỗi', 'Không tải được danh sách sản phẩm.', 'Thử lại');
  else if (state === 'empty') body = empty('inventory', 'Không tìm thấy sản phẩm', 'Thử từ khóa khác hoặc kiểm tra chính tả.');
  else if (state === 'loading') rows = skelRows(5);
  else rows = PRODUCTS.map((p) => tr(p.id === sel, `${box()}<b>${esc(p.name)}</b><span class="is-num">${mono(p.listBeforeVat)}</span><span class="t4pk-sub">${p.baseUnit ? esc(p.baseUnit) : '—'}</span>${check(p.id === sel)}`)).join('');
  const bg = { ...formState('new'), customer: 'Công ty TNHH Thú y An Phát' };
  return `${webFormPage(bg)}${modal({ title: 'Chọn sản phẩm', search, cols, head, rows, body })}`;
}

export function webUnitPick(state) {
  const sel = state === 'selected' ? 'u1' : null;
  const head = [['Đơn vị bán'], ['Giá hiện tại', true], ['Giá sàn', true], [''], ['']];
  const cols = 'minmax(0,1fr) 120px 120px 120px 20px';
  let body = null; let rows = '';
  if (state === 'error') body = empty('error', 'Đã xảy ra lỗi', 'Không tải được danh sách đơn vị bán.', 'Thử lại');
  else if (state === 'empty') body = empty('ruler', 'Chưa có đơn vị bán', 'Sản phẩm này chưa được cấu hình đơn vị bán.');
  else if (state === 'loading') rows = skelRows(4);
  else rows = UNITS.map((u) => tr(u.id === sel, `<b>${esc(u.name)}</b><span class="is-num">${mono(u.list)}</span><span class="is-num">${mono(u.floorHidden ? null : u.floor)}</span><span>${u.base ? '<span class="t4pk-role">Đơn vị cơ bản</span>' : ''}</span>${check(u.id === sel)}`)).join('');
  return `${webFormPage(formState('customer-picked'))}${modal({ title: 'Chọn đơn vị bán', search: null, cols, head, rows, body })}`;
}
```

Web sản phẩm: "Giá hiện tại" = `baseUnit?.listPriceMinor`, "Đơn vị cơ bản" = `baseUnit?.unitName ?? '—'`. Web đơn vị: giá sàn ẩn hay thiếu đều "—".

### CSS — `styles/t4.css:99-103` (ô tìm), `:636-664` (web), `:946-984` (iPhone)

```css
.t4-search { flex: 1; min-width: 0; display: flex; align-items: center; gap: 5px; height: 44px; padding: 0 12px; border: 1px solid var(--c45-v2-border-input); border-radius: var(--c45-v2-radius-input); background: var(--c45-v2-surface-default); color: var(--c45-v2-text-secondary); font-size: 20px; }
.t4-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 500; color: var(--c45-v2-text-primary); }
.t4-search:focus-within, .t4-search.is-focus { border-color: var(--c45-v2-action-primary-default); box-shadow: 0 0 0 3px var(--c45-v2-surface-success); }

.t4pk-modal { width: 720px; max-height: 80%; display: flex; flex-direction: column; border-radius: var(--c45-v2-radius-sheet); background: var(--c45-v2-surface-default); box-shadow: 0 16px 32px rgba(14,17,22,.2); overflow: hidden; font-family: var(--c45-v2-font-sans); }
.t4pk-modal .t4fd-head h2 { margin: 0; font-size: var(--sh-fs-h3); line-height: 26px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4pk-search { display: flex; padding: 12px 24px; }
.t4pk-search .t4-search { height: 40px; font-size: 18px; }
.t4pk-gap { height: 8px; }
.t4pk-thead, .t4pk-tr { display: grid; grid-template-columns: var(--pk-cols); align-items: center; column-gap: 14px; padding: 0 24px; }
.t4pk-thead { padding-block: 8px; background: var(--c45-v2-neutral-50); border-block: 1px solid var(--c45-v2-border-default); font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); }
.t4pk-thead .is-num, .t4pk-tr .is-num { text-align: right; }
.t4pk-tbody { overflow-y: auto; }
.t4pk-tr { width: 100%; min-height: 52px; border: 0; border-bottom: 1px solid var(--c45-v2-border-default); background: transparent; text-align: left; cursor: pointer; transition: background-color .12s ease-out; }
.t4pk-tr:hover { background: var(--c45-v2-neutral-50); }
.t4pk-tr:last-child { border-bottom: 0; }
.t4pk-tr.is-on { background: var(--c45-v2-surface-brand); }
.t4pk-tr.is-on b { color: var(--c45-v2-text-brand); }
.t4pk-tr b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-md); line-height: 22px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4pk-sub { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-sm); line-height: 20px; font-weight: 500; color: var(--c45-v2-text-secondary); }
.t4pk-mono { font-family: var(--c45-v2-font-mono); font-size: var(--sh-fs-md); font-weight: 500; color: var(--c45-v2-text-primary); }
.t4pk-none { color: var(--c45-v2-text-muted); }
.t4pk-av { display: inline-grid; place-items: center; width: 32px; height: 32px; border-radius: 999px; background: var(--c45-v2-surface-success); color: var(--c45-v2-action-primary-default); font-size: 12px; font-weight: 600; }
.t4pk-av--box { border-radius: 8px; background: var(--c45-v2-neutral-100); color: var(--c45-v2-text-secondary); font-size: 16px; }
.t4pk-role { justify-self: start; padding: 1px 8px; border-radius: 999px; background: var(--c45-v2-neutral-150); font-size: var(--sh-fs-xs); line-height: 18px; font-weight: 600; color: var(--c45-v2-text-secondary); white-space: nowrap; }
.t4pk-check { display: grid; color: var(--c45-v2-action-primary-default); }
.t4pk-check svg { width: 18px; height: 18px; }
.t4pk-center { display: flex; justify-content: center; padding: 40px 24px 48px; border-top: 1px solid var(--c45-v2-border-default); }

.t4-sheet.t4mk { height: 88%; max-height: 88%; }
.t4mk .t4mk-head { flex: 0 0 auto; display: flex; align-items: center; justify-content: space-between; padding: 0 8px 4px 16px; }
.t4mk .t4mk-head h2 { margin: 0; font-size: 17px; line-height: 24px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mk .t4mk-x { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; background: none; color: var(--c45-v2-text-secondary); font-size: 22px; cursor: pointer; }
.t4mk .t4mk-search { flex: 0 0 auto; padding: 4px 16px 12px; border-bottom: 1px solid var(--c45-v2-border-default); }
.t4mk .t4mk-search .t4-search { height: 44px; font-size: 18px; }
.t4mk .t4mk-scroll { flex: 1; min-height: 0; display: flex; flex-direction: column; overflow-y: auto; scrollbar-width: none; padding-bottom: 34px; }
.t4mk .t4mk-scroll > .t4-empty { flex: 1; }
.t4mk .t4mk-list li + li .t4mk-row::before, .t4mk .t4mk-list li.t4mk-row + li.t4mk-row::before { content: ''; position: absolute; top: 0; left: 68px; right: 0; border-top: 1px solid var(--c45-v2-border-default); }
.t4mk .t4mk-row { position: relative; display: flex; align-items: center; gap: 12px; width: 100%; min-height: 64px; padding: 10px 16px; border: 0; background: none; font: inherit; text-align: left; cursor: pointer; }
.t4mk .t4mk-row.is-sel { background: var(--c45-v2-surface-brand); }
.t4mk .t4mk-row.is-sel > .t4-ibox { background: var(--c45-v2-surface-default); }
.t4mk .t4mk-main { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.t4mk .t4mk-main b { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 15px; line-height: 20px; font-weight: 600; color: var(--c45-v2-text-primary); }
.t4mk .t4mk-main > span { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-sm); line-height: 18px; color: var(--c45-v2-text-secondary); font-variant-numeric: tabular-nums; }
.t4mk .t4mk-ck { flex: 0 0 auto; font-size: 20px; color: var(--c45-v2-text-brand); }
.t4mk .t4mp-box { flex: 0 0 40px; display: grid; place-items: center; width: 40px; height: 40px; border-radius: 10px; background: var(--c45-v2-neutral-150); color: var(--c45-v2-text-secondary); font-size: 18px; }
.t4mk .t4mp-side { flex: 0 0 auto; display: flex; flex-direction: column; align-items: flex-end; gap: 2px; }
.t4mk .t4mp-side b { font-family: var(--c45-v2-font-mono); font-size: var(--sh-fs-md); line-height: 20px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mk .t4mp-side small { font-size: 11px; line-height: 14px; color: var(--c45-v2-text-muted); }
.t4mk .t4mk-titles { min-width: 0; }
.t4mk .t4mk-titles p { margin: 0; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-secondary); }
.t4mk .t4mu-groups > li + li { border-top: 6px solid var(--c45-v2-surface-canvas); }
.t4mk .t4mu-gh { display: flex; align-items: center; gap: 12px; margin: 0; padding: 10px 16px 4px; }
.t4mk .t4mu-gh .t4mp-box { flex-basis: 28px; width: 28px; height: 28px; border-radius: var(--c45-v2-radius-input); font-size: 14px; }
.t4mk .t4mu-gh b { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: var(--sh-fs-sm); line-height: 18px; font-weight: 700; color: var(--c45-v2-text-primary); }
.t4mk .t4mu-gh > span:last-child { font-size: 11px; color: var(--c45-v2-text-muted); }
.t4mk .t4mu-row { min-height: 52px; padding: 8px 16px 8px 56px; }
.t4mk .t4mu-grp li + li .t4mu-row::before { left: 56px; }
.t4mk .t4mu-base { margin-left: 6px; padding: 1px 6px; border-radius: var(--c45-v2-radius-pill); background: var(--c45-v2-surface-brand); font-style: normal; font-size: 11px; line-height: 16px; font-weight: 600; color: var(--c45-v2-text-brand); vertical-align: 1px; }
.t4mk .t4mu-row.is-sel .t4mu-base { background: var(--c45-v2-surface-default); }
.t4mk .t4mu-none { margin: 0; padding: 4px 16px 12px 56px; font-size: var(--sh-fs-xs); line-height: 16px; color: var(--c45-v2-text-muted); }
```

Token dùng thêm (ngoài bảng T4-F1 / F3): `neutral-150` → `VColors.neutral150`, `neutral-100` → `VColors.neutral100`, `surface-canvas` → `colors.background`, `radius-pill` → `VRadius.pill` (kiểm tên; không có thì `BorderRadius.circular(999)`).

### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.t4mk` khung sheet | `PriceRulePickSheetFrame({required String title, String? subtitle, required String searchHint, required TextEditingController search, required ValueChanged<String> onSearch, required VoidCallback onClear, required Widget body})` (`widgets/pick/price_rule_pick_sheet_frame.dart`), cao theo Q14: `Column`: đầu · ô tìm · `Expanded(body)` |
| `.t4mk-head` | `Padding(0/8/4/16)` `Row`: `Expanded(Column(min: tiêu đề 17/24 w700 textPrimary `Semantics(header)`; phụ đề caption 16 textSecondary))` · nút × 44 (`VIcon(close, 22, textSecondary)`, `Semantics(button, 'Đóng')`, `Key btn_price_rule_pick_close`) |
| `.t4mk-search` | `Container(đệm 4/16/12, gạch dưới borderDefault)` + `VSearchBar` cao 44 (Q19) |
| `.t4mk-row` (khách) | `Material(color: chọn ? surfaceBrand : transparent)` → `InkWell` min cao 64, đệm 10/16, `Row` khe 12: `VAvatar(name, size 40, textSize 14, backgroundColor: chọn ? surface : successBg)` · `Expanded(Column(min, khe 2: tên 15/20 w600 1 dòng …; dòng phụ `priceRuleCustomerSubline` bodySmall 18 textSecondary tabular 1 dòng …))` · ✓ `VIcon(check, 20, textBrand)` khi chọn. Gạch giữa hàng: `Divider(indent: 68, height: 1)`. `Semantics(button, selected: chọn, label: tên)` |
| `.t4mu-grp` / `.t4mu-gh` | nhóm cách nhau `Container(height 6, color: colors.background)`; đầu nhóm `Padding(10/16/4)` `Row` khe 12: ô 28 bo `VRadius.input` nền `neutral150` `VIcon(inventory, 14, textSecondary)` · `Expanded(tên bodySmall 18 w700 1 dòng …)` · `priceRuleUnitCountText` 11 textMuted |
| `.t4mu-row` | `InkWell` min cao 52, đệm 8/16/8/56, `Row` khe 12: `Expanded(Column(min, khe 2: Row(tên 15/20 w600 1 dòng … + pill "Cơ bản" (lề trái 6, đệm 1/6, bo pill, nền surfaceBrand — chọn: surface, chữ 11/16 w600 textBrand)); `priceRuleUnitFloorLine` bodySmall 18 textSecondary))` · cột phải canh phải khe 2: có giá → `MoneyFormatter` mono 14/20 w700 textPrimary + "giá hiện tại" 11/14 textMuted; không → "Chưa có giá" 11/14 textMuted · ✓ 20 textBrand khi chọn. Gạch `Divider(indent: 56)` |
| `.t4mu-none` | `Padding(4/16/12/56)` caption 16 textMuted "Chưa có đơn vị bán — không chọn được" (không bấm) |
| khung xương iPhone | 5 hàng 64: `VSkeleton` tròn 40 · `Column(VSkeleton(180×14, bo 4), khe 6, VSkeleton(110×12, bo 4))`, trong `VSkeletonScope`, `Key price_rule_pick_skeleton` |
| `legacyEmpty` / `pickError` | `VEmptyState` (không nền) lấp phần còn lại (`Expanded`/`Center`), `VEmptyMedia(icon)`, `VEmptyTitle`, `VEmptyDescription`; lỗi thêm `VEmptyContent(VButton('Thử lại', Key btn_price_rule_pick_retry))` |
| `.t4pk-modal` | `PriceRulePickDialogFrame({required String title, String? subtitle, Widget? search, required List<PriceRulePickColumn> columns, required Widget body})` (`widgets/pick/price_rule_pick_dialog_frame.dart`) theo Q15 |
| `.t4pk-search` / `.t4pk-gap` | `Padding(12/24)` + `VSearchBar` cao 40 / `SizedBox(height: 8)` |
| `--pk-cols` | `final class PriceRulePickColumn { final String label; final double? width; final int flex; final bool numeric; }`; hàng đầu và hàng thân cùng `Row` khe 14, đệm ngang 24: cột `width` → `SizedBox(width)`, không → `Expanded(flex: (fr × 10).round())`. Khách `[32, 14fr, 10fr, 110, 20]`, SP `[32, 16fr, 120, 120, 20]`, ĐV `[10fr, 120, 120, 120, 20]` |
| `.t4pk-thead` | `Container(đệm dọc 8, nền neutral50, viền trên + dưới borderDefault)`; chữ caption 18 w600 textSecondary, `numeric` canh phải |
| `.t4pk-tr` | `Material(color: chọn ? surfaceBrand : transparent)` → `InkWell(hoverColor: VColors.neutral50)` min cao 52, viền dưới borderDefault (trừ hàng cuối); tên `<b>` bodyDefault 22 w600 1 dòng … (chọn: textBrand); phụ bodySmall 20 w500 textSecondary 1 dòng …; tiền mono bodyDefault w500 textPrimary canh phải, thiếu "—" textMuted; `Semantics(button, selected)` |
| `.t4pk-av` / `--box` | `VAvatar(size 32, textSize 12, backgroundColor: successBg)` / `Container(32, bo 8, nền neutral100, VIcon(inventory, 16, textSecondary))` |
| `.t4pk-role` | pill đệm 1/8, nền `neutral150`, caption 18 w600 textSecondary, `Align(centerLeft)` |
| `.t4pk-check` | `VIcon(check, 18, primary)` trong cột 20 |
| khung xương web | n hàng 52: ô tròn 32 · `VSkeleton(70 % × 14)` · `VSkeleton(60 % × 12)` · `VSkeleton(70 × 18, bo 9)` · trống (hộp ĐV bỏ ô tròn: cột đầu là `10fr`) |
| `.t4pk-center` | thay **cả** đầu bảng + thân: `Container(đệm 40/24/48, viền trên borderDefault)` `Center(VEmptyState …)` |

## Bảng "Đang làm gì"

| Thứ bị thay / xoá | Đang làm gì | Sau khi sửa nằm ở đâu | Test giữ hành vi |
|---|---|---|---|
| `PricingPickCustomerPage` | Tìm khách `customer` + `requireAnyRole` + `active` + `limit 30`, debounce 300, chạm rồi "Chọn" → `pop({'id','name','role'})` | `PriceRuleCustomerPickCubit` (Q8) + sheet / hộp, chạm là chọn (**đổi có chủ đích** — README 39) | `pricing_pick_customer_page_test` 2 ca → Task 2 `customer cubit searches with old params`, `customer cubit error` |
| `PricingPickProductPage` | `ProductRepository.search(keyword, limit 30)`, `pop` giá trước VAT | `PriceRuleProductPickCubit` + RPC mới (Q1, Q9) | `pricing_pick_product_page_test` 2 ca → Task 2 `product cubit passes keyword`, `product cubit error` |
| `PricingPickUnitPage` | `list_product_units` (quyền `manage_units`) + `get_product_price_band_snapshot`, ĐV active | RPC mới `p_product_id` (Q4) — **sửa lỗi** quyền | `pricing_pick_unit_page_test` 2 ca → Task 2 `unit cubit loads by product`, `unit cubit error` |
| `selectProduct / selectProductUnit` nhận số rời | `floorPriceHidden: floor == null`; ĐV thiếu giá giữ giá SP | Nhận `PriceRuleProductOption / UnitOption` (Q10) — **sửa lỗi** | `price_rule_form_cubit_test` ca chọn cũ viết lại theo kiểu mới, giữ kỳ vọng `productUnitId` bị xoá khi đổi SP |
| F3 iPhone hai bước `push(pick-product)` → `push(pick-unit)` (F3 Q13) | Chọn SP rồi ĐV qua hai trang | Một sheet gộp (Q12) — **đổi có chủ đích** | T4-F3 Task 0 `t0_create_sends_payload`: thay bước chọn bằng sheet / hộp, **giữ** kỳ vọng `customerId`, `productId`, `productUnitId`, `rulePriceMinor 105000` |
| F3 Task 3 `pick route shows above dialog` | Trang chọn nằm trên hộp form | Hộp chọn nằm trên hộp form | Viết lại: chạm `btn_price_rule_pick_customer` → `Key price_rule_customer_pick_dialog` hittable ở tâm |
| Route `pricing.pick-*` | Trang toàn màn | Còn ba route chỉ chuyển hướng (Q20) | Task 5 `old pick url redirects to new form` |

## Review Focus

1. **Bàn phím + sheet 88 %** (Q14): 390 × 844 và 320 × 568 chữ 2.0, ô tìm `autofocus`, giả bàn phím `viewInsets.bottom = 300` → không lỗi tràn, danh sách vẫn cuộn, ô tìm thấy. Test Task 3 `keyboard does not overflow`.
2. **Chạm đúp dòng** (Q13): sheet và hộp chỉ `pop` một lần; form còn mở, chữ giá đã nhập còn. Test Task 3 / 4 `double tap pops once`, Task 5 `double tap keeps form`.
3. **Gõ nhanh, trả về lệch thứ tự** (Q8 / Q9): từ khoá "a" trả chậm sau "ab" → danh sách là của "ab". Test Task 2 `stale response dropped`.
4. **Đường dẫn cũ** `/pricing/pick-customer`, `/pricing/pick-product`, `/pricing/pick-unit/sp1` (dấu trang, lịch sử trình duyệt) → mở form tạo, không lỗi hệ thống / trang lỗi. Test Task 5.
5. **Chọn lại cùng sản phẩm trên web** → đơn vị không bị xoá; đổi sản phẩm khác → đơn vị xoá, "Đơn vị bán" về "Chọn đơn vị bán...". Test Task 2 `same product keeps unit`, Task 5 `web repick same product keeps unit`.
6. **Giá sàn ẩn / thiếu** đi đúng tới form: chọn "Thùng (20 hộp)" (ẩn) → form iPhone "Giá sàn" ghi như ẩn (F3), chọn "Vỉ" (thiếu) → "—"; không lẫn. Test Task 2 `unit floor hidden vs missing`.

---

### Task 0: Chuẩn bị

**Files:** không tạo file.

- [ ] **Step 1: Kiểm phụ thuộc** — T4-F3 "Làm ✅"; có `PricingDialogFrame`, `PricingSubrouteScope.isDialog`, form ở root navigator, callback `onPickProductUnit` / `onPickProduct` / `onPickUnit`, khoá F3 Q29. Thiếu → dừng, báo người dùng.
- [ ] **Step 2: Liệt kê test đi qua route `pick-*`** — `grep -rn "pick-customer\|pick-product\|pick-unit\|PricingPick" apps/erp/test apps/erp/lib` → ghi danh sách vào Kết quả; Task 5 sửa hết. Chạy `cd apps/erp && flutter test test/features/pricing/presentation/t4f3_behavior_preservation_test.dart` → xanh (mốc).

### Task 1: Máy chủ + dữ liệu sản phẩm kèm đơn vị

**Files:**
- Create: `supabase/migrations/20261210001_pricing_search_products_for_price_rule.sql`
- Modify: `supabase/migrations/REGISTRY.yaml` (khối `catalog:` thêm `_search_product_options_for_pricing`, khối `pricing:` thêm `search_products_for_price_rule`, danh sách migration thêm tên file cuối)
- Modify: `supabase/tests/pricing_th04.sql` (thêm "Ca 12 — chọn sản phẩm" trước dòng `raise notice 'pricing_th04: OK'`)
- Create: `apps/erp/lib/features/pricing/data/models/price_rule_product_option.dart`, `data/mappers/price_rule_product_option_json.dart`
- Modify: `data/models.dart` (export), `data/customer_price_rule_repository.dart` (Q6)
- Modify: `test/features/pricing/support/fake_customer_price_rule_repository.dart` (`productOptions`, `productOptionsError`, `productOptionCalls`), `support/fake_pricing_backend.dart` nếu repository fake đi qua backend
- Test: Create `test/features/pricing/data/price_rule_product_option_json_test.dart`; Modify `test/features/pricing/data/customer_price_rule_repository_test.dart`

**Interfaces:**
- Produces (SQL): Q1, Q2, Q3.
- Produces (Dart): `PriceRuleUnitOption`, `PriceRuleProductOption` (Q5); `priceRuleProductOptionsFromJson(Object? payload)`; `CustomerPriceRuleRepository.searchProductsForRule({String? keyword, String? productId, int limit = 30})`.

- [ ] **Step 1: Viết ca SQL (đỏ)** — dùng dữ liệu seed sẵn của tệp (đọc phần đầu `pricing_th04.sql` để lấy tenant / sản phẩm / đơn vị / khung giá). Mỗi ý sai → `raise exception 'FAIL: Ca 12 …'`:
  - một đơn vị: `list_price_minor`, `floor_price_minor`, `currency_code` bằng `catalog._get_product_price_band_snapshot_for_pricing` cùng (tenant, SP, ĐV);
  - `is_base_unit` đúng và đơn vị cơ bản đứng đầu `units`;
  - tắt một đơn vị (`update catalog.product_units set is_active = false`) → không còn trong `units`; tắt mọi đơn vị của SP → SP vẫn có, `units = []`;
  - SP `business_status = 'inactive'` → không có trong `items`;
  - `p_product_id` → đúng một SP; `p_keyword` không dấu ("amoxi") khớp tên có dấu;
  - người dùng không có `override_floor_price` (đặt `request.jwt.claims` như các ca quyền khác trong tệp) → SP có giá sàn: `floor_price_hidden = true`, `floor_price_minor is null`; SP thiếu giá sàn: `floor_price_hidden = false`, `floor_price_minor is null`;
  - không có `pricing.customer_price_rule.create` → lỗi `code = 'NO_PERMISSION'` (bắt như Ca 2b của T4-F3).
- [ ] **Step 2: Viết migration** — header README mục 2; helper `catalog._search_product_options_for_pricing` (Q2, trả `jsonb_agg` sản phẩm, mỗi SP `jsonb_agg` đơn vị `order by is_base_unit desc, unit_name`, `coalesce(…, '[]')`), `revoke all`; RPC `pricing.search_products_for_price_rule` (Q1, Q3), `revoke all … from public, anon` + `grant execute … to authenticated`. Ghi REGISTRY.
- [ ] **Step 3: Viết test Dart (đỏ)**

```dart
// price_rule_product_option_json_test.dart
test('parses products with units', …)      // payload mẫu (Amoxicillin: Hộp base 115741/90741, Thùng floor_price_hidden true) → 1 SP, 2 ĐV; baseUnit.unitName 'Hộp'; Thùng floorPriceMinor null, floorPriceHidden true
test('product without units kept', …)      // units [] → PriceRuleProductOption.units isEmpty, baseUnit null
test('malformed entries skipped', …)       // null → []; {'items': 'x'} → []; SP thiếu product_id bị bỏ; ĐV thiếu unit_name bị bỏ; list_price_minor 115741.0 → 115741
// customer_price_rule_repository_test.dart
test('searchProductsForRule calls rpc', …) // schema 'pricing', fn 'search_products_for_price_rule', params p_tenant_id, p_keyword 'amox', p_product_id null, p_limit 30; keyword '  ' → p_keyword null
test('searchProductsForRule maps error', …) // envelope NO_PERMISSION → AppException code NO_PERMISSION
```

- [ ] **Step 4: Cài đặt** model + parser + repository + fake. `grep -rn "implements CustomerPriceRuleRepository\|extends CustomerPriceRuleRepository" apps/erp/lib apps/erp/test` (2026-12-10: chỉ `support/fake_customer_price_rule_repository.dart`) → thêm hàm vào mọi lớp tìm được.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/data/ && dart analyze lib/features/pricing test/features/pricing` (nếu `pricing_rpc_parity_test` / `pricing_sql_contract_test` liệt kê đủ RPC thì thêm RPC mới vào danh sách, comment `// T4-F4 Q1`).
- [ ] **Step 6: Người dùng chạy** `tools/db_check.sh pricing` → `pricing_th04: OK` (ghi ở Kiểm tay; migration mới ⇒ Dev chỉ cần `supabase db push` khi người dùng đồng ý — hỏi trước).

### Task 2: Logic — hai cubit chọn, form cubit, hàm thuần

**Files:**
- Create: `apps/erp/lib/features/pricing/logic/price_rule_pick_state.dart` (Q7), `logic/price_rule_customer_pick_cubit.dart` (Q8), `logic/price_rule_product_pick_cubit.dart` (Q9), `logic/price_rule_pick_view.dart` (Q18)
- Modify: `logic/price_rule_form_cubit.dart` (Q10)
- Test: Create `test/features/pricing/logic/price_rule_pick_cubits_test.dart`, `test/features/pricing/logic/price_rule_pick_view_test.dart`; Modify `test/features/pricing/logic/price_rule_form_cubit_test.dart`

**Interfaces:**
- Consumes: Task 1; `PartnerRepository`, `PartnerListItemDto`, `PartnerRoleType`, `PartnerStatus` (`features/partner/data`); `test/features/partner/support/scripted_partner_repository.dart`.
- Produces: `PriceRulePickStatus`, `PriceRulePickState<T>`; `PriceRuleCustomerPickCubit`, `PriceRuleProductPickCubit` (Q8, Q9: `load()`, `search(String)`, `retry()`); `priceRuleCustomerRoleLabel`, `priceRuleCustomerSubline`, `priceRuleUnitFloorLine`, `priceRuleUnitCountText`; form cubit `selectProduct(PriceRuleProductOption)`, `selectProductUnit(PriceRuleUnitOption)`, `selectProductAndUnit(PriceRuleProductOption, PriceRuleUnitOption)`.

- [ ] **Step 1: Viết test (đỏ)** (debounce truyền `Duration.zero` hoặc dùng `fakeAsync`):

```dart
// price_rule_pick_cubits_test.dart
test('customer cubit searches with old params', …)  // load(): search(query null, role customer, requireAnyRole true, status active, limit 30) → loaded, items 1
test('customer cubit query trimmed', …)             // search('  An ') sau debounce → query 'An'; search('An') lần nữa → không gọi thêm
test('customer cubit error then retry', …)          // ném AppException → failed; retry() → loaded
test('stale response dropped', …)                   // search('a') trả sau 50 ms, search('ab') trả ngay → state cuối items của 'ab', query 'ab'
test('debounce coalesces typing', …)                // fakeAsync: search('a'), 100 ms, search('ab'), 300 ms → 1 lần gọi với 'ab'
test('product cubit passes keyword', …)             // search('amox') → searchProductsForRule(keyword 'amox', productId null)
test('unit cubit loads by product', …)              // PriceRuleProductPickCubit(productId 'sp1').load() → productId 'sp1', keyword null
test('product cubit error', …)                      // failed; retry gọi lại
test('reload keeps old items while loading', …)     // đã loaded 3 SP, search('x') → status loading, items vẫn 3

// price_rule_pick_view_test.dart
test('role label', …)          // [customer, supplier] 'KH & NCC'; [customer] 'Khách hàng'; [supplier] 'Nhà cung cấp'; [] 'Chưa có vai trò'
test('customer subline', …)    // email + supplier → 'muahang@anphatvet.vn · Cũng là NCC'; chỉ phone → '0912 345 678'; không gì + supplier → 'Cũng là NCC'; không gì → null
test('unit floor line', …)     // hidden → null; floor null → 'Không có giá sàn'; 90741 → 'Giá sàn 90.741đ'
test('unit count', …)          // 0 → ''; 5 → '5 đơn vị'

// price_rule_form_cubit_test.dart
test('select product uses base unit prices', …)   // baseUnit list 115741 floor 90741 → listPriceMinor 115741, floorPriceMinor 90741, floorPriceHidden false, productUnitId null
test('select product without base unit', …)       // units [] → list null, floor null, floorPriceHidden false
test('same product keeps unit', …)                // chọn sp1 + Hộp; selectProduct(sp1) → productUnitId vẫn 'u1', không emit
test('other product clears unit', …)              // selectProduct(sp2) → productUnitId null, productUnitName null
test('unit floor hidden vs missing', …)           // selectProductUnit(Thùng hidden) → floorPriceHidden true; selectProductUnit(Vỉ floor null) → floorPriceHidden false, floorPriceMinor null
test('unit without list price replaces', …)       // SP base list 115741; selectProductUnit(Viên list null) → listPriceMinor null (không giữ 115741)
test('select product and unit emits once', …)     // expectLater(cubit.stream, emits một state có productId 'sp1', productUnitId 'u1') rồi không emit thêm
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/logic/price_rule_pick_cubits_test.dart test/features/pricing/logic/price_rule_pick_view_test.dart test/features/pricing/logic/price_rule_form_cubit_test.dart`
- [ ] **Step 3: Cài đặt** Q7–Q10, Q18. Grep `advisoryLookup\|PriceRuleAdvisoryLookup\|selectProduct(\|selectProductUnit(` trong `lib` + `test` → sửa hết chỗ gọi (trang form tạm thời ánh xạ `Map` cũ sang kiểu mới cho tới Task 5, hoặc làm Task 5 ngay sau — ghi ở Kết quả).
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 3: iPhone — sheet "Chọn khách hàng" + "Chọn sản phẩm & đơn vị"

**Files:**
- Create: `apps/erp/lib/features/pricing/presentation/widgets/pick/price_rule_pick_sheet_frame.dart`, `price_rule_customer_pick_sheet.dart`, `price_rule_product_unit_pick_sheet.dart`
- Test: Create `test/features/pricing/presentation/widgets/pick/price_rule_pick_sheets_test.dart`

**Interfaces:**
- Consumes: Task 2 cubit + hàm thuần.
- Produces: `PriceRuleCustomerPickSheet({String? selectedId})` và `PriceRuleProductUnitPickSheet({String? selectedUnitId})` — thân sheet, đọc cubit qua `context.read`, `Navigator.pop` kết quả (Q13); `PriceRulePickSheetFrame` (bảng ánh xạ).

- [ ] **Step 1: Viết test (đỏ)** — mở bằng `showVBottomSheet` trong `BlocProvider(create: fake cubit thật trên fake repository)` ở 390 × 844, dữ liệu mẫu ở mục "Dữ liệu mẫu":

```dart
testWidgets('customer: title, autofocus search, rows', …)   // 'Chọn khách hàng'; ô tìm có focus; gợi ý 'Tìm tên hoặc số điện thoại'; 'muahang@anphatvet.vn · Cũng là NCC'; cao sheet ≈ 0.88 × 844 ±2
testWidgets('customer: selected row', …)                    // selectedId 'c1' → hàng c1 nền surfaceBrand, có Icon check
testWidgets('customer: tap pops partner', …)                // chạm price_rule_pick_customer_c2 → kết quả displayName 'Nguyễn Văn Hùng'
testWidgets('double tap pops once', …)                      // chạm hai lần liền trên c2 (pump 0) → route dưới (trang giả có Text 'form') vẫn còn; Navigator.pop gọi 1 lần (đếm bằng NavigatorObserver)
testWidgets('customer: empty, error retry, skeleton', …)    // [] → 'Không tìm thấy khách hàng'; lỗi → 'Không tải được danh sách khách hàng.' + 'Thử lại' → gọi lại; loading → Key price_rule_pick_skeleton
testWidgets('product-unit: groups and rows', …)             // 'Chọn sản phẩm & đơn vị' + 'Chạm một dòng để chọn cả sản phẩm và đơn vị'; 'Amoxicillin 500mg' + '5 đơn vị'; 'Hộp' + 'Cơ bản'; 'Giá sàn 90.741đ'; 'Vỉ' 'Không có giá sàn'; 'Viên' 'Chưa có giá'; 'Thùng (20 hộp)' không có dòng giá sàn; 'Men tiêu hoá Bio-Pet' + 'Chưa có đơn vị bán — không chọn được'
testWidgets('product-unit: tap unit pops both', …)          // chạm price_rule_pick_unit_u2 → (product.productId 'sp1', unit.productUnitId 'u2')
testWidgets('product-unit: group header not tappable', …)   // chạm tên 'Men tiêu hoá Bio-Pet' → sheet còn
testWidgets('search clears and reloads', …)                 // gõ 'xyz' → 'Không tìm thấy sản phẩm'; chạm nút xoá của ô tìm → gọi lại với keyword null
testWidgets('keyboard does not overflow', …)                // MediaQuery viewInsets.bottom 300 ở 390×844, và 320×568 textScaler 2.0 → tester.takeException() null; ô tìm hitTestable
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/pick/price_rule_pick_sheets_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → iPhone", bảng ánh xạ, Q13, Q14, Q17, Q19, Q22.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 4: Web — ba hộp chọn

**Files:**
- Create: `presentation/widgets/pick/price_rule_pick_dialog_frame.dart` (`PriceRulePickDialogFrame`, `PriceRulePickColumn`, hàng đầu bảng, hàng thân, khung xương, trạng thái giữa), `price_rule_pick_dialogs.dart` (`PriceRuleCustomerPickDialog({String? selectedId})`, `PriceRuleProductPickDialog({String? selectedId})`, `PriceRuleUnitPickDialog({required String productName, String? selectedId})`)
- Test: Create `test/features/pricing/presentation/widgets/pick/price_rule_pick_dialogs_test.dart`

**Interfaces:**
- Consumes: Task 2; T4-F3 `PricingDialogFrame` (Q15 của F3).
- Produces: ba widget hộp, đọc cubit qua `context.read`, `Navigator.pop` kết quả (Q13).

- [ ] **Step 1: Viết test (đỏ)** — mở bằng `showDialog` ở 1280 × 800:

```dart
testWidgets('customer dialog: 720 wide, columns', …)    // rộng 720 ±1; cao ≤ 0.8 × 800; đầu bảng 'Khách hàng','Liên hệ','Vai trò'; c1 'KH & NCC' pill; 'muahang@anphatvet.vn'
testWidgets('customer dialog: selected and tap', …)     // selectedId 'c1' → hàng nền surfaceBrand, tên màu textBrand, Icon check; chạm c3 → pop c3
testWidgets('product dialog: base price and unit', …)   // 'Giá hiện tại' canh phải; sp1 '115.741đ' 'Hộp'; sp3 '—' 'Lọ'; sp5 '—' '—'
testWidgets('unit dialog: no search, subtitle', …)      // không có Key input_price_rule_pick_search; phụ đề 'Amoxicillin 500mg'; Hộp '115.741đ' '90.741đ' + 'Đơn vị cơ bản'; Viên '—' '4.000đ'; Thùng '2.200.000đ' '—'
testWidgets('unit dialog: empty', …)                    // units [] → 'Chưa có đơn vị bán' + 'Sản phẩm này chưa được cấu hình đơn vị bán.', không có đầu bảng
testWidgets('states replace table', …)                  // lỗi → 'Đã xảy ra lỗi' + 'Không tải được danh sách sản phẩm.' + 'Thử lại', không có 'Giá hiện tại'; loading → Key price_rule_pick_skeleton, đầu bảng còn
testWidgets('close, esc, scrim return null', …)
testWidgets('double tap pops once', …)
testWidgets('fits 840 x 600 and text 1.3', …)           // không tràn; tên dài 'Dầu tắm trị ve rận cho chó mèo 250ml' một dòng có …
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/pick/price_rule_pick_dialogs_test.dart`
- [ ] **Step 3: Cài đặt** theo "Code prototype → Web", bảng ánh xạ, Q13, Q15–Q17, Q19, Q22.
- [ ] **Step 4: Chạy, xanh** — lệnh Step 2 + `dart analyze lib/features/pricing test/features/pricing`

### Task 5: Dispatcher, nối form, bỏ route và trang cũ

**Files:**
- Create: `presentation/widgets/pick/price_rule_pick_prompts.dart` (Q11)
- Modify: `presentation/pages/pricing_form_page.dart` (Q12), `apps/erp/lib/core/router/app_router.dart` (Q20), `test/features/pricing/pricing_e2e_harness.dart` (đăng ký `PartnerRepository` fake trong GetIt; bỏ route pick nếu có)
- Delete: Q21
- Modify (đổi có chủ đích, Bảng "Đang làm gì"): `test/features/pricing/presentation/t4f3_behavior_preservation_test.dart`, `test/features/pricing/presentation/pages/pricing_form_routes_test.dart` và mọi file ở danh sách Task 0 Step 2
- Test: Create `test/features/pricing/presentation/widgets/pick/price_rule_pick_prompts_test.dart`, `test/features/pricing/presentation/pages/pricing_form_pick_test.dart`

**Interfaces:**
- Consumes: Task 2–4.
- Produces: bốn hàm Q11.

- [ ] **Step 1: Viết test (đỏ)**

```dart
// price_rule_pick_prompts_test.dart
testWidgets('narrow opens sheets', …)   // PricingSubrouteScope(isDialog: false): pickPriceRuleCustomer → Key price_rule_customer_pick_sheet; pickPriceRuleProductUnit → Key price_rule_product_unit_pick_sheet
testWidgets('wide opens dialogs', …)    // isDialog: true: ba hàm → ba Key hộp; hộp nằm trên route gốc (useRootNavigator)
testWidgets('cubit closed after pick', …) // cubit tạo qua createCubit, sau khi chọn → isClosed true

// pricing_form_pick_test.dart (router thật như pricing_form_routes_test của F3, fake repository + ScriptedPartnerRepository)
testWidgets('iPhone picks customer then product-unit', …)  // 390: /pricing/new → btn_price_rule_pick_customer → chạm c1 → ô ghi 'Công ty TNHH Thú y An Phát'; btn_price_rule_pick_product_unit → chạm u1 → 'Amoxicillin 500mg · Hộp'; 'Giá hiện tại' '115.741đ'
testWidgets('web picks customer, product, unit', …)        // 1280: ba hộp lần lượt; 'Đơn vị bán' 'Chọn sản phẩm trước' → sau SP 'Chọn đơn vị bán...' → 'Hộp'; hộp ĐV có phụ đề 'Amoxicillin 500mg'
testWidgets('web repick same product keeps unit', …)       // chọn sp1 + Hộp → mở lại hộp SP, chọn sp1 → 'Hộp' còn; chọn sp2 → 'Chọn đơn vị bán...'
testWidgets('double tap keeps form', …)                    // nhập giá 99.000 → mở hộp khách → chạm c2 hai lần liền → form còn, ô giá '99.000'
testWidgets('picker over dialog', …)                       // 1280: hộp chọn khách hittable ở tâm, hộp form phía sau
testWidgets('old pick urls redirect to new form', …)      // go('/pricing/pick-customer' | '/pricing/pick-product' | '/pricing/pick-unit/sp1') → Key price_rule_form_wide (1280) / price_rule_form_narrow (390), uri '/pricing/new'; getDetailCalls 0
testWidgets('dismiss keeps form values', …)                // đã chọn khách c1 → mở lại → × → ô vẫn 'Công ty TNHH Thú y An Phát'
```

- [ ] **Step 2: Chạy, xác nhận đỏ** — `cd apps/erp && flutter test test/features/pricing/presentation/widgets/pick/price_rule_pick_prompts_test.dart test/features/pricing/presentation/pages/pricing_form_pick_test.dart`
- [ ] **Step 3: Cài đặt** Q11, Q12, Q20; xoá Q21 (grep `PricingPick\|PricingSelectableEntityCard\|pick-customer\|pick-product\|pick-unit` trong `apps/erp/lib` + `apps/erp/test` → chỉ còn ba route chuyển hướng Q20 và test của chúng).
- [ ] **Step 4: Sửa ca cũ đổi có chủ đích** (Bảng "Đang làm gì"), mỗi chỗ comment `// T4-F4 Q<n>`; **không** đổi kỳ vọng tham số `create`.
- [ ] **Step 5: Chạy, xanh** — `cd apps/erp && flutter test test/features/pricing/ && dart analyze lib test && dart run tool/check_feature_imports.dart`

### Task 6: Golden + đối chiếu ảnh + tài liệu

**Files:**
- Create: `apps/erp/test/features/pricing/presentation/t4f4_pick_golden_test.dart`
- Modify: `docs/requirements/TH-04-chinh-sach-gia.md` — US-02.2 FR-01…03: iPhone hai sheet (khách; "Chọn sản phẩm & đơn vị" gộp nhóm), web ba hộp bảng, chạm là chọn (bỏ nút "Chọn"); FR-03 web hộp ĐV có tên SP; AC-02 thêm bản iPhone "Chưa có đơn vị bán — không chọn được"; ghi 🔧 Q3 (giá sàn theo `override_floor_price`), Q4 (chọn ĐV không cần `catalog.product.manage_units`); mục 5.1 PR-05…07 cột Route "(sheet iPhone / hộp web)", Trang mới; mục 5.3 bảng PR-05…07 bỏ "Chọn"; mục RPC thêm `search_products_for_price_rule` (tham số, trả về, quyền)
- Modify: `specs/themes/theme-04/03.design/prototype/html/README.md` (điểm 39–45 ghi "đã sửa T4-F4"; 43 "giữ hộp trung tính như prototype chốt"), `docs/refactor/PLAN.md` (dòng "Theme 4 (TH-04)" cột "Plan chuyển Flutter": T4-F4 `📝` → `✅` khi xong — chỉ dấu + link), `docs/refactor/CHECKLIST.md` (PR-05…07 cột "Mới")

**Interfaces:**
- Consumes: khuôn golden `t4f3_form_golden_test.dart` (font, `RepaintBoundary`, ghi `${repoRoot()}/docs/refactor/plans/T4/img/T4-F4/flutter-<ca>-<rộng>.png`, `priceRuleToday` cố định 22/11/2026).

- [ ] **Step 1: Golden** 22 ca ở mục Ảnh + 4 ảnh thêm. 390: form F3 nền (`customerPickBackground` / `productUnitPickBackground`) + sheet mở qua dispatcher. 1280: router thật trong `StoreShell`, `/pricing/new` (nền bảng F1 + hộp form), nạp form như prototype rồi mở hộp qua dispatcher.
- [ ] **Step 2: Chạy** — `cd apps/erp && flutter test test/features/pricing/presentation/t4f4_pick_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp ảnh**; sửa lệch > 2 px (trừ lệch có chủ đích ở mục Ảnh); lệch chấp nhận ghi ở Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi** — `cd apps/erp && flutter test test/features/pricing && dart analyze lib test && dart run tool/check_feature_imports.dart`. Kỳ vọng PASS (trừ lỗi có sẵn ở `TEST-BASELINE.md`); không info / warning mới ở `features/pricing`; không vi phạm import mới.
- [ ] **Step 5: Tài liệu** (Files ở trên) và liệt kê toàn bộ file đã tạo / sửa / xoá ở mục Kết quả.

## Kiểm tay (người dùng)

- [ ] DB: `tools/db_check.sh pricing` → OK. Đẩy migration mới lên Dev (`supabase db push`) chỉ khi người dùng đồng ý.
- [ ] iPhone: "+" → ô "Khách hàng" → sheet, ô tìm tự focus, gõ "an phát" → chạm → sheet đóng, ô ghi tên. Ô "Sản phẩm & đơn vị" → chạm "Vỉ" của Amoxicillin → "Amoxicillin 500mg · Vỉ", "Giá hiện tại 12.500đ", "Giá sàn —".
- [ ] iPhone: bàn phím bật khi tìm — danh sách vẫn cuộn, không che ô tìm; vuốt xuống / × đóng không đổi form.
- [ ] Web 1280: "Thêm giá riêng" → ba hộp lần lượt; dòng đang chọn xanh + ✓ khi mở lại; Esc đóng hộp chọn, hộp form còn.
- [ ] Tài khoản có quyền tạo giá riêng nhưng **không** có quyền quản lý đơn vị sản phẩm → vẫn chọn được đơn vị (Q4).
- [ ] Tài khoản không có quyền ghi đè giá sàn → sheet không hiện "Giá sàn …" ở đơn vị có giá sàn; form cũng ẩn.
- [ ] Dán `/pricing/pick-customer` vào thanh địa chỉ → mở form tạo.
- [ ] CHECKLIST PR-05…07 cột "Mới".

## Rủi ro / lưu ý

- Giữ giới hạn 30 dòng như trang cũ, **không** có tải thêm (prototype không vẽ) ⇒ cửa hàng > 30 sản phẩm / khách phải gõ tìm. Ghi lại nếu người dùng muốn tải thêm (việc riêng).
- Kéo cửa sổ qua 840 khi sheet / hộp chọn đang mở: sheet / hộp là route, giữ nguyên tới khi đóng (như T4-F2 Q12); lần mở sau theo khổ mới.
- `VSearchBar` / `VSkeleton` / `VAvatar(backgroundColor)` có thể không hạ đúng số đo — bảng ánh xạ ghi "kiểm"; không sửa DS, tự bọc.
- Icon (grep `v_icons.dart` 2026-12-10): có `inventory`, `straighten`, `person`, `error`, `check`, `close`, `search`; **không** có `package` (dùng `inventory`).
- RPC mới đọc `catalog.product_unit_price_bands` với `now()` (giống helper khi tạo) — sheet và lúc lưu cùng mốc thời gian, chỉ lệch nếu khung giá đổi giữa hai lần.

## Kết quả

<!-- Phiên code ghi: danh sách test đi qua pick-* (Task 0), file đã tạo / sửa / xoá, khác plan, lệch ảnh chấp nhận, lệnh kiểm + kết quả -->

## Review

<!-- Claude ghi sau khi người dùng code xong -->
