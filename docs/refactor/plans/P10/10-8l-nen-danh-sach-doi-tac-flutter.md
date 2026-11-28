# 10-8l Nền Theme 3 + Danh sách KH & NCC — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Khu KH & NCC thôi chia 2 cột; PT-01 Danh sách, PT-02 Bộ lọc / Sắp xếp, PT-03 Thêm mới, màn không quyền có bố cục iPhone và web đúng prototype Theme 3 (chốt 2026-11-27); có sẵn các thành phần web dùng chung (menu thả xuống, khung hộp thoại, bảng, avatar chữ tắt, chấm trạng thái) cho 10-8m…o.

**Architecture:** `PartnerAreaShell` chỉ cấp `PartnerListCubit` cho ShellRoute (bỏ `VListDetailLayout`). `PartnerListPage` giữ cubit, điều hướng, sheet; bên trong `PartnerListNarrow` (← `list-mobile.js`) / `PartnerListWide` (← `list-web.js`), chọn bằng `isWideLayout(context)`. Web mở hồ sơ bằng `context.go`, hẹp bằng `context.push`. Sheet hẹp giữ `showVAdaptiveSheet` (navigator lồng của tab); web dùng `showPartnerDialog` / `PartnerMenu` mới ở `partner/presentation/shared/`.

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0.

**Spec:** bản thiết kế "10-8: Theme 3 về Flutter" duyệt trong chat 2026-11-27 (chép phần chung bên dưới). Nguồn hình: `specs/themes/theme-03/03.design/prototype/html/app/list-web.js`, `app/list-mobile.js`, `styles/list-web.css`, `styles/list-mobile.css`.

## Thiết kế đã duyệt (phần chung cho 10-8l…o)

- 12 màn PT-01…PT-12 và các sheet / hộp thoại khớp ảnh prototype ở 390 và 1280. Nguồn: web `app/*-web.js` + `styles/*-web.css`; iPhone `app/*-mobile.js` + `styles/*-mobile.css`. Màn iPhone chưa thiết kế lại (Sắp xếp, Trùng hồ sơ, Rời màn, Xoá / chặn xoá, sheet người liên hệ, xác nhận chuyển đổi) giữ bố cục Flutter hiện có, chỉ sửa lỗi.
- Ngưỡng bố cục: `isWideLayout` (rộng ≥ 840 **và** cao ≥ 480, `core/config/wide_layout.dart`) → web; còn lại → iPhone. Bỏ hẳn bố cục chia 2 cột 840–1023. Ở ≥ 1024 khung vẫn có thanh bên 84.
- Một trang giữ cubit, controller, toast, `PopScope`; bên trong `XNarrow` / `XWide`.
- Khu KH & NCC: bỏ `VListDetailLayout` + cột phải "chưa chọn"; ShellRoute giữ `PartnerListCubit`; `/partner` = danh sách toàn trang, `/partner/:id` = hồ sơ toàn trang; web `go`, hẹp `push` (như 10-8h). Route ngoài khung (form, lịch sử, người liên hệ, chuyển đổi) giữ.
- Thành phần web dùng chung ở `partner/presentation/shared/`: menu thả xuống (10-8l), khung hộp thoại (10-8l), bảng (10-8l), hộp cảnh báo canh trái 440 (10-8m), đầu trang có đường dẫn + khung "form + cột tóm tắt" (10-8m), hộp liệt kê hệ quả 460 có "+ Thêm lý do" (10-8n).
- Bộ lọc: mỗi nhóm có "Tất cả", chip chọn có ✓; **bỏ chip "Tùy chọn"** (RPC chỉ nhận số ngày).
- Lỗi phải sửa thì sửa ca trong prototype và chụp lại trước, rồi mới làm Flutter. Giữ như prototype (không sửa): README điểm 2, 8, 53, 54, 55, 68, 72.
- Chia plan: **l** = nền + khu + PT-01/02/03 + không quyền; **m** = PT-05/04/06 + rời màn; **n** = PT-07 + sheet / hộp thoại / toast + khối Theme 6/7 + PT-12; **o** = PT-08…11.

## Global Constraints

- Chữ, câu lỗi, RPC, `Key` đang có giữ nguyên, trừ điều ghi ở Quyết định. Giữ: `wgt_e01_u02_fr01_02` (trang danh sách **và** màn không quyền), `btn_create_partner`, `input_partner_search`, `btn_clear_partner_search`, `partner_create_person`, `partner_create_organization`, `partner_updated_time_filters`.
- Không đổi màu / font Mosaic. Màu `context.vColors`, khoảng cách `VSpacing`, bo `VRadius`, chữ `VTypography`; giá trị không có token thì ghi số kèm comment `// list-web.css:<dòng>`.
- Không sửa `c45_design_system` (widget mới đặt trong feature).
- `presentation/shared/*` chỉ import DS + Flutter; feature khác không import (SCOPE 3.1).
- Chỉ chạy test liệt kê ở từng task; **không** chạy `flutter test` toàn app. `cd apps/erp && dart run tool/check_feature_imports.dart` không thêm vi phạm.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | `PartnerAreaShell({child, repository, cubit})` chỉ `BlocProvider` cubit + `child`; bỏ `selectedId`, `VListDetailLayout`. Router `/partner` luôn dựng `PartnerListPage`; xoá khối "Chọn một KH & NCC để xem chi tiết." | Thiết kế đã duyệt |
| Q2 | Mở hồ sơ: `isWideLayout` → `context.go('/partner/$id')`; hẹp → `context.push('/partner/$id')`. Tạo xong: rộng → `go('/partner/$id?created=1')`; hẹp → `push(...)` rồi tải lại (như cũ) | Như 10-8h; URL đổi trên web |
| Q3 | Số trên nút lọc = loại + vai trò + trạng thái + thời gian (vai trò tính cả khi chọn ở chip nhanh), đưa vào `PartnerListState.activeFilterCount` | `list.js:29` `filterCount`; trang đang tự tính |
| Q4 | **Sửa lỗi 5:** rỗng + không từ khoá + có lọc → `PartnerListEmptyKind.filtered`: media `VIcons.search` (DS không có `searchOff`; prototype vẽ kính lúp có ×), "Không tìm thấy kết quả", "Không có KH & NCC khớp bộ lọc đang chọn.", nút chữ "Xóa lọc" (`clearFilters`). Có từ khoá → `noResult` như cũ; không gì → `empty` như cũ. Prototype đã sửa (ca `list__filter-empty`) | README điểm 5 |
| Q5 | **Sửa kèm:** `clearFilters()` giữ `sortOption` | "Xóa lọc" không phải "đặt lại sắp xếp"; web sắp xếp là nút riêng |
| Q6 | Web hàng "N kết quả phù hợp" + chip đang áp (vai trò, loại, trạng thái, thời gian; × gọi `removeFilter`) + "Xóa lọc"; hiện khi có từ khoá **hoặc** lọc (`list-web.js:49-54`). iPhone không có hàng chip (giữ "N kết quả phù hợp" ở đầu danh sách) | Hai khung prototype |
| Q7 | Bộ lọc: model `PartnerFilterSelection({role, partnerType, status, updatedTime})` thay `Map<String, dynamic>`; mỗi nhóm có "Tất cả" (= null); chip chọn có ✓; **không** có "Tùy chọn". Áp: `applyFilters(...)` như cũ | Thiết kế đã duyệt; prototype đã sửa |
| Q8 | Sắp xếp: iPhone giữ `PartnerSortBottomSheet`; web `PartnerMenu` dưới nút "⇅ <lựa chọn đang dùng> ▾", rộng 240, ✓ ở lựa chọn đang dùng, chọn là áp | `list-web.js:105-126` |
| Q9 | Thêm mới: iPhone sheet không tiêu đề DS, đầu "Thêm KH & NCC mới" 18/700 + X 44, hai dòng chung một khối (`mc-*`), chạm là đi; web hộp 520 radio (mặc định "Tạo cá nhân"), "Hủy" \| "Tiếp tục" | `list-mobile.js:110-116`, `list-web.js:150-157` |
| Q10 | Không quyền: iPhone nền trắng, ổ khoá tròn 72 + chữ + nút viền "Về Trang chủ" (`context.go('/')`); web đầu trang `wp-head` "KH & NCC" (không nút) + `VEmptyState` ổ khoá giữa vùng còn lại. Cùng `Key('wgt_e01_u02_fr01_02')` | `list-mobile.js:79-84`, `list-web.js:160-163` |
| Q11 | iPhone lỗi tải: ô tìm, nút lọc, chip mờ (`VOpacity.disabled`) và không bấm được; giữa màn vòng 72 nền `dangerBg` + `cloudOff`, tiêu đề, câu, nút chính "Thử lại" có icon `VIcons.refresh` (DS không có `rotateCcw`; `rotateCcwKey` là icon khác) | `list-mobile.js:48-52` |
| Q12 | Web bảng: cột Vai trò 140, SĐT 150, MST 150, Cập nhật 120, Trạng thái 160, Tên giãn. **Sửa kèm:** bảng hẹp hơn 900 thì ẩn cột "Mã số thuế" (840–1023 không có thanh bên, bảng ~776; 1024–1047 có thanh bên 84, bảng ~876 nên cũng ẩn — chấp nhận). Prototype đã sửa độ rộng (ở 1280 "Đang hoạt động", ngày, "Nhà cung cấp" bị cắt "…") | Ảnh `list__loaded` cũ |
| Q13 | Web bảng nạp thêm: cuộn trong thân bảng, gần cuối 200 → `fetchPartners()`; chân "Đang hiện N / total đối tác" + "Cuộn xuống để tải thêm" / "Đang tải thêm…" (2 dòng xương); hết → "Đã ở cuối danh sách" giữa | `list-web.js:96-101` |
| Q14 | Web không có kéo để làm mới; iPhone giữ `RefreshIndicator` | Như 10-8h |
| Q15 | iPhone dòng: ngày `dd/MM` = `VDateTime.date(updatedAt).substring(0, 5)`; web `dd/MM/yyyy` (`VDateTime.date`). Cả hai cùng giờ Việt Nam (không dùng giờ máy, tránh lệch 1 ngày quanh nửa đêm). Không còn "Cập nhật …" | `list-mobile.js:28-41` |
| Q16 | Avatar chữ tắt: `partnerInitials(name)` = chữ đầu từ đầu + chữ đầu từ cuối, viết hoa; 1 từ → 1 chữ; rỗng → "?" | `ds.js:97-103` |
| Q17 | Web phím "/" vào ô tìm (nhãn `kbd` trong ô); Esc trong ô tìm xoá chữ | `list-web.js:37-41` |
| Q18 | Đầu trang web ghi "`total` đối tác" như iPhone, kể cả "0 đối tác" khi đang tải lần đầu (giữ README điểm 2) | Thiết kế đã duyệt |
| Q19 | Xoá file chết / thay thế: `partner_list_item_tile`, `partner_list_item_skeleton_tile`, `partner_list_search_bar`, `partner_list_quick_filters`, `partner_list_header_row`, `partner_list_body`, `partner_filter_bottom_sheet`, `partner_create_action_sheet`, `partner_active_filters` (grep trước) và test của chúng; gỡ các dòng `export` tương ứng trong `lib/features/partner/presentation.dart` (đã grep 2026-11-27: không feature khác dùng) | Thay bằng narrow / wide |
| Q20 | **Sửa kèm (đổi có chủ đích):** nạp thêm trang (không phải `isRefresh`) lỗi → giữ danh sách (emit lại `PartnerListLoaded` cũ — cubit giữ `_lastLoaded` vì `PartnerListLoading` không mang `total`; `hasReachedMax` giữ; `_nextPage` không đổi), đặt `loadMoreFailed = true`, `loadMoreMessage` = `AppException.userMessage()` (không dùng `error.toString()`; lỗi lạ → câu chung của `core/errors`). Trang hiện toast "Không tải thêm được" + câu lỗi rồi gọi `clearLoadMoreFailure()`. Lần đầu / làm mới lỗi vẫn màn lỗi (câu lỗi ở `PartnerListError.message` cũng đổi sang `userMessage()`) | Đang thay cả danh sách bằng màn lỗi (như 10-8h Q15) |
| Q21 | **Sửa kèm — chặn gọi trùng khi nạp thêm:** `fetchPartners()` (không `isRefresh`) bỏ qua khi state là `PartnerListLoading` (đang nạp). Sau một lần nạp thêm lỗi, trang chỉ thử lại khi vị trí cuộn **ra khỏi** vùng 200 px cuối rồi vào lại (cờ `_loadMoreArmed` trong trang, áp cho cả `ListView` hẹp lẫn thân `PartnerTable`) — không gọi lại ở mỗi sự kiện cuộn, không lặp toast | Hiện `_onScroll` gọi ở mọi sự kiện cuộn trong vùng cuối và cubit không chặn khi đang `Loading` → cùng trang gửi nhiều lần, trùng dòng; Q20 sẽ thành lặp toast |
| Q22 | **Bỏ chia 2 cột ⇒ sửa hồ sơ:** `partner_detail_page.dart` còn 4 chỗ `VListDetailLayout.isSplitOf` (dòng 81, 225, 261, 304) sẽ luôn `false`. Sửa: `_goBackToList` → `context.canPop() ? pop() : go('/partner')`; `_openOrganization` → `isWideLayout` ? `go('/partner/$id')` : `push(...)` (theo Q2); xoá xong → `canPop() ? pop() : go('/partner')`; `showBackButton: true` (← có ở cả web cho đến khi 10-8n thay bằng "‹ KH & NCC") | Không sửa thì web "Xem tổ chức" thành `push`, trái Q2; còn import `VListDetailLayout` chết |
| Q23 | Hàng công cụ web khi vùng thân < 1000 (840–1023 không thanh bên, ~776): tách 2 hàng — hàng 1 ô tìm giãn + "Bộ lọc" + sắp xếp, hàng 2 nút chia đoạn vai trò; ≥ 1000 một hàng như prototype, ô tìm tối thiểu 200. Sửa ca prototype trước (thêm `@container`/`@media` trong `list-web.css`, chụp `list__loaded`, `list__filtered` ở 900) rồi mới làm Flutter | Ước tính ở 840 một hàng: chia đoạn ~370 + "Bộ lọc" ~100 + sắp xếp ~200 + khe 48 → ô tìm còn ~60 px. **Mặc định Claude chọn 2026-11-27 — người dùng có thể đổi khi duyệt** |

## Ảnh

Nguồn: `specs/themes/theme-03/03.design/prototype/html/tools/proto-final/`, chụp 2026-11-27 sau khi sửa Q4, Q7, Q12. Cột Flutter: golden `img/10-8l/flutter-<ca>-{390,1280}.png` (Task 5).

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| list__loaded | ![](img/10-8l/proto-list__loaded-390.png) | ![](img/10-8l/flutter-list__loaded-390.png) | ![](img/10-8l/proto-list__loaded-1280.png) | ![](img/10-8l/flutter-list__loaded-1280.png) |
| list__loading | ![](img/10-8l/proto-list__loading-390.png) | ![](img/10-8l/flutter-list__loading-390.png) | ![](img/10-8l/proto-list__loading-1280.png) | ![](img/10-8l/flutter-list__loading-1280.png) |
| list__search | ![](img/10-8l/proto-list__search-390.png) | ![](img/10-8l/flutter-list__search-390.png) | ![](img/10-8l/proto-list__search-1280.png) | ![](img/10-8l/flutter-list__search-1280.png) |
| list__quick-filter | ![](img/10-8l/proto-list__quick-filter-390.png) | ![](img/10-8l/flutter-list__quick-filter-390.png) | ![](img/10-8l/proto-list__quick-filter-1280.png) | ![](img/10-8l/flutter-list__quick-filter-1280.png) |
| list__filtered | ![](img/10-8l/proto-list__filtered-390.png) | ![](img/10-8l/flutter-list__filtered-390.png) | ![](img/10-8l/proto-list__filtered-1280.png) | ![](img/10-8l/flutter-list__filtered-1280.png) |
| list__end | ![](img/10-8l/proto-list__end-390.png) | ![](img/10-8l/flutter-list__end-390.png) | ![](img/10-8l/proto-list__end-1280.png) | ![](img/10-8l/flutter-list__end-1280.png) |
| list__more | ![](img/10-8l/proto-list__more-390.png) | ![](img/10-8l/flutter-list__more-390.png) | ![](img/10-8l/proto-list__more-1280.png) | ![](img/10-8l/flutter-list__more-1280.png) |
| list__empty | ![](img/10-8l/proto-list__empty-390.png) | ![](img/10-8l/flutter-list__empty-390.png) | ![](img/10-8l/proto-list__empty-1280.png) | ![](img/10-8l/flutter-list__empty-1280.png) |
| list__empty-no-create | ![](img/10-8l/proto-list__empty-no-create-390.png) | ![](img/10-8l/flutter-list__empty-no-create-390.png) | ![](img/10-8l/proto-list__empty-no-create-1280.png) | ![](img/10-8l/flutter-list__empty-no-create-1280.png) |
| list__filter-empty | ![](img/10-8l/proto-list__filter-empty-390.png) | ![](img/10-8l/flutter-list__filter-empty-390.png) | ![](img/10-8l/proto-list__filter-empty-1280.png) | ![](img/10-8l/flutter-list__filter-empty-1280.png) |
| list__no-result | ![](img/10-8l/proto-list__no-result-390.png) | ![](img/10-8l/flutter-list__no-result-390.png) | ![](img/10-8l/proto-list__no-result-1280.png) | ![](img/10-8l/flutter-list__no-result-1280.png) |
| list__error | ![](img/10-8l/proto-list__error-390.png) | ![](img/10-8l/flutter-list__error-390.png) | ![](img/10-8l/proto-list__error-1280.png) | ![](img/10-8l/flutter-list__error-1280.png) |
| list__view-only | ![](img/10-8l/proto-list__view-only-390.png) | ![](img/10-8l/flutter-list__view-only-390.png) | ![](img/10-8l/proto-list__view-only-1280.png) | ![](img/10-8l/flutter-list__view-only-1280.png) |
| list__no-permission | ![](img/10-8l/proto-list__no-permission-390.png) | ![](img/10-8l/flutter-list__no-permission-390.png) | ![](img/10-8l/proto-list__no-permission-1280.png) | ![](img/10-8l/flutter-list__no-permission-1280.png) |
| filter__filter | ![](img/10-8l/proto-filter__filter-390.png) | ![](img/10-8l/flutter-filter__filter-390.png) | ![](img/10-8l/proto-filter__filter-1280.png) | ![](img/10-8l/flutter-filter__filter-1280.png) |
| filter__filter-selected | ![](img/10-8l/proto-filter__filter-selected-390.png) | ![](img/10-8l/flutter-filter__filter-selected-390.png) | ![](img/10-8l/proto-filter__filter-selected-1280.png) | ![](img/10-8l/flutter-filter__filter-selected-1280.png) |
| filter__sort | ![](img/10-8l/proto-filter__sort-390.png) | ![](img/10-8l/flutter-filter__sort-390.png) | ![](img/10-8l/proto-filter__sort-1280.png) | ![](img/10-8l/flutter-filter__sort-1280.png) |
| create-type__default | ![](img/10-8l/proto-create-type__default-390.png) | ![](img/10-8l/flutter-create-type__default-390.png) | ![](img/10-8l/proto-create-type__default-1280.png) | ![](img/10-8l/flutter-create-type__default-1280.png) |

Ca thêm ở 900 × 900 (Q12 ẩn MST, Q23 hàng công cụ 2 hàng) — ảnh prototype chụp sau khi sửa `list-web.css` (Task 3):

| Ca | Proto 900 | Flutter 900 |
|---|---|---|
| list__loaded | ![](img/10-8l/proto-list__loaded-900.png) | ![](img/10-8l/flutter-list__loaded-900.png) |
| list__filtered | ![](img/10-8l/proto-list__filtered-900.png) | ![](img/10-8l/flutter-list__filtered-900.png) |

## Code prototype (chép nguyên văn, token thay bằng giá trị)

### iPhone

`app/list-mobile.js:1-116`

```js
// PT-01 Danh sách KH & NCC — bố cục iPhone / cửa sổ hẹp (< 840 vùng nội dung) "Danh bạ gọn" (người dùng chọn qua /impeccable live, 2026-11-27).
// Thay danh sách thẻ rời của PartnerListPage khi không chia cột. Web (list-web.js) và cột 360 khi chia cột (list.js) giữ nguyên.
// Đầu trang trắng liền: tiêu đề + tổng, ô tìm + nút lọc, chip vai trò; một khối danh sách trắng chung, dòng phân cách mảnh lùi sau avatar.
// Mỗi dòng: avatar 36 | tên (1 dòng) + ngày cập nhật dd/mm bên phải | "Loại · Vai trò" (+ nhãn "Ngừng hoạt động" khi ngừng) | "SĐT · MST".
// Không gắn nhãn "Đang hoạt động" từng dòng (lệch PartnerListItemTile — ghi chú ca trong cases.js). CSS: styles/list-mobile.css (tiền tố mp-).
import { icon } from '../shared/icons.js';
import { button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, initials } from './ds.js';
import { emptyKind, filterCount, headerLabel, itemSubtitle } from './list.js';

const ROLE_CHIPS = [[null, 'Tất cả'], ['customer', 'Khách hàng'], ['supplier', 'Nhà cung cấp'], ['both', 'KH & NCC']];

function head(v) {
  const total = v.kind === 'loading' ? 0 : v.total; // _lastTotal ?? 0 ở lần tải đầu
  const f = v.f;
  const n = filterCount(f);
  const clear = f.query ? `<button type="button" class="mp-search__clear" aria-label="Xóa tìm kiếm">${icon('close')}</button>` : '';
  const filter = `<button type="button" class="mp-filter${n ? ' is-active' : ''}" aria-label="Bộ lọc${n ? ` (${n} đang áp)` : ''}">${icon('tune')}${n ? `<b>${n}</b>` : ''}</button>`;
  const chips = ROLE_CHIPS.map(([val, l]) => `<button type="button" role="radio" aria-checked="${f.role === val}">${esc(l)}</button>`).join('');
  // Lỗi tải: ô tìm, nút lọc và chip mờ 40%, không bấm được (chưa có dữ liệu để lọc).
  return `<header class="mp-head${v.kind === 'error' ? ' is-disabled' : ''}">
    <div class="mp-title"><h1>KH &amp; NCC</h1><p>${total} đối tác</p></div>
    <div class="mp-tools"><label class="mp-search">${icon('search')}<input type="search" value="${esc(f.query || '')}" placeholder="Tìm tên, SĐT, email, MST..." aria-label="Tìm KH &amp; NCC">${clear}</label>${filter}</div>
    <div class="mp-chips" role="radiogroup" aria-label="Lọc nhanh vai trò">${chips}</div>
  </header>`;
}

/** Một dòng đối tác. Ngày cập nhật dd/mm (năm hiện tại); MST giữ nguyên chuỗi. */
function row(p) {
  const off = p.status !== 'active';
  const meta = [p.phone ? esc(p.phone) : '', p.taxCode ? `MST ${esc(p.taxCode)}` : ''].filter(Boolean).join(' · ');
  return `<li><button type="button" class="mp-row"${off ? ' data-off' : ''}>
    <span class="mp-av" aria-hidden="true">${esc(initials(p.name))}</span>
    <span class="mp-txt">
      <span class="mp-top"><b>${esc(p.name)}</b>${p.updated ? `<time aria-label="Cập nhật ${esc(p.updated)}">${esc(p.updated.slice(0, 5))}</time>` : ''}</span>
      <span class="mp-sub">${esc(itemSubtitle(p))}${off ? '<span class="mp-off">Ngừng hoạt động</span>' : ''}</span>
      ${meta ? `<span class="mp-meta">${meta}</span>` : ''}
    </span>
  </button></li>`;
}

const skelRow = () => `<li class="mp-skrow" aria-hidden="true"><span class="t3-skel" style="width:36px;height:36px;border-radius:999px"></span><span class="mp-sklines"><span class="t3-skel" style="height:14px;width:62%;border-radius:4px"></span><span class="t3-skel" style="height:12px;width:40%;border-radius:4px"></span><span class="t3-skel" style="height:12px;width:54%;border-radius:4px"></span></span></li>`;

const listHead = (v) => `<div class="mp-listhead"><span>${esc(headerLabel(v.f, v.total))}</span><button type="button">${icon('swapVert')}<span>Sắp xếp</span></button></div>`;

function body(v) {
  const { kind, f } = v;
  if (kind === 'loading') return `<div class="mp-scroll"><div class="mp-listhead"><span>${esc(headerLabel(f, 0))}</span></div><ul class="mp-group">${Array.from({ length: 8 }, skelRow).join('')}</ul></div>`;
  if (kind === 'error') {
    // Lỗi giữa màn (chọn qua /impeccable live 2026-11-27): ổ tròn 72 nền đỏ nhạt, tiêu đề chữ thường, nút chính "Thử lại" có icon tải lại.
    return `<div class="mp-error" role="alert"><span class="mp-error__media" aria-hidden="true">${icon('cloudOff')}</span><h2>Không tải được danh sách</h2><p>Vui lòng kiểm tra kết nối internet<br>hoặc thử lại sau.</p><button type="button" class="mp-error__btn">${icon('rotate')}<span>Thử lại</span></button></div>`;
  }
  if (kind === 'empty' || kind === 'no-result') {
    // Sửa lỗi 5 (10-8l): rỗng do bộ lọc (không từ khoá) → "Không tìm thấy kết quả" + "Xóa lọc", không mời thêm đối tác.
    const ek = kind === 'empty' ? (!f.query && filterCount(f) ? 'filtered' : emptyKind(f)) : 'no-result';
    const h = ek === 'filtered'
      ? [emptyMedia('searchOff'), emptyTitle('Không tìm thấy kết quả'), gap(8), emptyDesc('Không có KH & NCC khớp bộ lọc đang chọn.')]
      : ek === 'no-result'
      ? [emptyMedia('search'), emptyTitle('Không tìm thấy kết quả'), gap(8), emptyDesc(`Thử kiểm tra lại từ khóa "${f.query}"\nhoặc bộ lọc.`)]
      : [emptyMedia('users'), emptyTitle('Chưa có KH & NCC'), gap(8), emptyDesc('Thêm đối tác để bắt đầu bán hàng,\nnhập hàng và quản lý công nợ.')];
    const act = ek === 'filtered' ? button('Xóa lọc', { variant: 'tertiary' })
      : ek === 'no-result' ? button('Xóa từ khóa', { variant: 'tertiary' }) : v.canCreate ? button('Thêm KH & NCC', { variant: 'tertiary' }) : '';
    return `<div class="mp-scroll">${listHead(v)}${emptyState({ bg: 'surface', fill: false, header: h, content: act ? `${gap(8)}${act}` : '', cls: 'mp-empty' })}</div>`;
  }
  const more = kind === 'more' ? Array.from({ length: 2 }, skelRow).join('') : '';
  const end = v.reachedMax ? '<p class="t3-endnote">Đã ở cuối danh sách</p>' : '';
  return `<div class="mp-scroll"${v.scrollEnd ? ' data-scroll-end' : ''}>${listHead(v)}<ul class="mp-group">${v.items.map(row).join('')}${more}</ul>${end}</div>`;
}

/** PartnerListPage khổ iPhone. FAB "Thêm KH & NCC" khi có quyền tạo. */
export function listPageMobile(v) {
  const fabHtml = v.canCreate ? `<button type="button" class="mp-fab" aria-label="Thêm KH &amp; NCC">${icon('plus')}</button>` : '';
  return `<div class="t3-page mp-page">${head(v)}${body(v)}${fabHtml}</div>`;
}

/**
 * PartnerNoPermissionView khổ iPhone (người dùng chọn qua /impeccable live, 2026-11-27): nền trắng, ổ khoá tròn 72 + tiêu đề + mô tả căn giữa,
 * thêm nút secondary "Về Trang chủ" để không thành ngõ cụt (lệch đặc tả — ghi chú ca trong cases.js).
 */
export const noPermissionPageMobile = () => `<div class="t3-page mp-page mp-page--white">
  <header class="t3-appbar"><div class="t3-appbar__titles"><h1 class="t3-appbar__title">KH &amp; NCC</h1></div></header>
  <div class="mp-noperm" role="status"><span class="mp-noperm__media" aria-hidden="true">${icon('lock')}</span><h2>Bạn không có quyền xem<br>KH &amp; NCC</h2><p>Liên hệ quản trị viên để được cấp quyền.</p>
    <button type="button" class="mp-noperm__btn">${icon('home')}<span>Về Trang chủ</span></button></div>
</div>`;

/**
 * PT-02 Bộ lọc khổ iPhone (chọn qua /impeccable live 2026-11-27): đầu sheet "Bộ lọc KH & NCC" (18/700) + "Đặt lại" (tertiary) bên phải;
 * 4 nhóm cách bằng đường kẻ mảnh; mỗi nhóm có chip "Tất cả" (lệch đặc tả, giống web); chip chọn có ✓; chip thời gian tự xuống dòng
 * (không cắt chữ), bỏ chip "Tùy chọn" (10-8l); chân sheet một nút "Áp dụng". sel: {role, type, status, updated}.
 */
export function filterSheetMobile(sel) {
  const chip = (on, label) => `<button type="button" role="radio" aria-checked="${on}">${on ? icon('check') : ''}<span>${esc(label)}</span></button>`;
  const group = (title, opts, key) => `<fieldset class="mf-group"><legend>${esc(title)}</legend><div class="mf-chips" role="radiogroup" aria-label="${esc(title)}">${opts.map(([val, l]) => chip((sel[key] ?? null) === val, l)).join('')}</div></fieldset>`;
  return `<div class="mf">
    <header class="mf-head"><h2>Bộ lọc KH &amp; NCC</h2><button type="button" class="mf-reset">Đặt lại</button></header>
    <div class="mf-body">
      ${group('Vai trò giao dịch', [[null, 'Tất cả'], ['customer', 'Khách hàng'], ['supplier', 'Nhà cung cấp'], ['both', 'KH & NCC']], 'role')}
      ${group('Loại hồ sơ', [[null, 'Tất cả'], ['person', 'Cá nhân'], ['organization', 'Tổ chức']], 'type')}
      ${group('Trạng thái', [[null, 'Tất cả'], ['active', 'Đang hoạt động'], ['inactive', 'Ngừng hoạt động']], 'status')}
      ${group('Thời gian cập nhật', [[null, 'Tất cả'], [7, '7 ngày gần đây'], [30, '30 ngày gần đây']], 'updated')}
    </div>
    <footer class="mf-foot">${button('Áp dụng', { full: true })}</footer>
  </div>`;
}

/**
 * PT-03 "Thêm KH & NCC mới" khổ iPhone (chọn qua /impeccable live 2026-11-27): đầu sheet tiêu đề 18/700 + nút Đóng (X) 44, không đường kẻ;
 * hai lựa chọn chung một khối trắng (viền 12, kẻ mảnh giữa), mỗi dòng: ô icon 40 nền brand | tên + mô tả | chevron.
 * Mở bằng adaptiveSheet không tiêu đề (tiêu đề nằm trong thân), label "Thêm KH & NCC mới".
 */
export function createTypeSheetMobile() {
  const opt = (ic, title, desc) => `<li><button type="button" class="mc-row"><span class="mc-ib" aria-hidden="true">${icon(ic)}</span><span class="mc-txt"><b>${esc(title)}</b><span>${esc(desc)}</span></span><i class="mc-chev" aria-hidden="true">${icon('chevronRight')}</i></button></li>`;
  return `<div class="mc">
    <header class="mc-head"><h2>Thêm KH &amp; NCC mới</h2><button type="button" class="mc-x" aria-label="Đóng">${icon('close')}</button></header>
    <ul class="mc-group">${opt('user', 'Tạo cá nhân', 'Dành cho khách hàng hoặc cá nhân không có pháp nhân')}${opt('building', 'Tạo tổ chức', 'Dành cho công ty, cửa hàng, đại lý, đơn vị kinh doanh')}</ul>
  </div>`;
}
```

`styles/list-mobile.css:1-109`

```css
/* PT-01 Danh sách KH & NCC — iPhone "Danh bạ gọn" (app/list-mobile.js). Token Mosaic, tiền tố mp-. */
.mp-page { position: relative; }
.mp-page button { cursor: pointer; }

.mp-head { flex: 0 0 auto; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.mp-title { display: flex; flex-direction: column; justify-content: center; min-height: 56px; padding: 6px 16px; }
.mp-title h1 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mp-title p { margin: 0; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }

.mp-tools { display: flex; gap: 8px /*space-2*/; padding: 4px 16px 8px; }
.mp-search { flex: 1; min-width: 0; display: flex; align-items: center; gap: 6px; height: 40px; padding: 0 12px; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; font-size: 18px; }
.mp-search:focus-within { border-color: #2F7A3A /*action-primary-default*/; box-shadow: 0 0 0 3px #EBF4EE /*surface-success*/; }
.mp-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mp-search input::placeholder { color: #6B7480 /*text-muted*/; opacity: 1; }
.mp-search input::-webkit-search-cancel-button { display: none; }
.mp-search__clear { display: grid; place-items: center; width: 40px; height: 40px; margin-right: -12px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 18px; }

.mp-filter { position: relative; display: grid; place-items: center; flex: 0 0 44px; width: 44px; height: 40px; padding: 0; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-button*/; background: #FFFFFF /*surface-default*/; color: #0E1116 /*text-primary*/; font-size: 20px; }
.mp-filter.is-active { background: #EBF4EE /*surface-brand*/; border-color: #2F7A3A /*action-primary-default*/; color: #2F7A3A /*action-primary-default*/; }
.mp-filter b { position: absolute; top: -6px; right: -6px; min-width: 18px; height: 18px; padding: 0 5px; border-radius: 9px; background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; text-align: center; }

.mp-chips { display: flex; gap: 8px /*space-2*/; overflow-x: auto; padding: 0 16px 12px; scrollbar-width: none; }
.mp-chips::-webkit-scrollbar { display: none; }
.mp-chips button { flex: 0 0 auto; min-height: 32px; padding: 0 12px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 999px /*radius-pill*/; background: #FFFFFF /*surface-default*/; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mp-chips button[aria-checked="true"] { background: #EBF4EE /*surface-brand*/; border-color: #BDD9C2 /*border-brand*/; color: #26612F /*text-brand*/; }

.mp-scroll { flex: 1; min-height: 0; overflow-y: auto; padding: 0 16px 88px; }
.mp-listhead { display: flex; align-items: center; justify-content: space-between; min-height: 44px; margin-top: 4px; }
.mp-listhead > span { font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mp-listhead button { display: inline-flex; align-items: center; gap: 4px; min-height: 44px; margin-right: -8px; padding: 0 8px; border: 0; background: transparent; font-size: 13px /*fs-sm*/; font-weight: 600; color: #26612F /*text-brand*/; }
.mp-listhead .icon { font-size: 16px; }

.mp-group { margin: 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.mp-group > li { position: relative; }
.mp-group > li + li::before { content: ""; position: absolute; top: 0; left: 60px; right: 0; border-top: 1px solid #E5E8EB /*border-default*/; }
.mp-row { display: flex; align-items: flex-start; gap: 12px; width: 100%; padding: 10px 12px; border: 0; background: transparent; text-align: left; color: inherit; font: inherit; }
.mp-row:active { background: #F8FAFB /*neutral-50*/; }
.mp-row:focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: -2px; border-radius: 12px /*radius-card*/; }
.mp-av { display: grid; place-items: center; flex: 0 0 36px; width: 36px; height: 36px; margin-top: 2px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; font-size: 13px; font-weight: 600; }
.mp-row[data-off] .mp-av { background: #F1F3F5 /*neutral-150*/; color: #4A535E /*text-secondary*/; }
.mp-txt { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.mp-top { display: flex; align-items: baseline; gap: 8px; }
.mp-top b { flex: 1; min-width: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mp-row[data-off] .mp-top b { color: #4A535E /*text-secondary*/; }
.mp-top time { flex: 0 0 auto; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 500; color: #6B7480 /*text-muted*/; font-variant-numeric: tabular-nums; }
.mp-sub, .mp-meta { display: flex; align-items: center; flex-wrap: wrap; gap: 0 6px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; font-variant-numeric: tabular-nums; }
.mp-off { display: inline-flex; padding: 0 8px; border-radius: 999px /*radius-pill*/; background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; }

.mp-skrow { display: flex; align-items: flex-start; gap: 12px; padding: 12px; }
.mp-sklines { flex: 1; display: flex; flex-direction: column; gap: 8px; padding-top: 2px; }
.mp-scroll .t3-endnote { padding-top: 12px; }
.mp-empty { border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; }

.mp-fab { position: absolute; right: 16px; bottom: 16px; z-index: 5; display: grid; place-items: center; width: 56px; height: 56px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; font-size: 28px; box-shadow: 0 4px 12px rgba(14,17,22,0.10) /*elevation-e2*/; }
.mp-fab:active { background: #1F4D26 /*primary-800*/; }

/* Không có quyền xem (noPermissionPageMobile) */
.mp-page--white { background: #FFFFFF /*surface-default*/; }
.mp-noperm { flex: 1; min-height: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 24px 32px 64px; text-align: center; }
.mp-noperm__media { display: grid; place-items: center; width: 72px; height: 72px; margin-bottom: 20px; border-radius: 999px /*radius-pill*/; background: #F1F3F5 /*neutral-150*/; color: #4A535E /*text-secondary*/; font-size: 32px; }
.mp-noperm h2 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mp-noperm p { margin: 8px 0 0; max-width: 28ch; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mp-noperm__btn { display: inline-flex; align-items: center; gap: 8px; height: 44px; margin-top: 24px; padding: 0 16px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 8px /*radius-button*/; background: #FFFFFF /*surface-default*/; font-size: 14px /*fs-md*/; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mp-noperm__btn:active { background: #F6F8F9 /*surface-canvas*/; }
.mp-noperm__btn:focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mp-noperm__btn .icon { font-size: 18px; }

/* Lỗi tải danh sách */
.mp-head.is-disabled .mp-tools, .mp-head.is-disabled .mp-chips { opacity: 0.4 /*opacity-disabled*/; pointer-events: none; }
.mp-error { flex: 1; min-height: 0; display: flex; flex-direction: column; align-items: center; justify-content: center; padding: 24px 32px 96px; text-align: center; }
.mp-error__media { display: grid; place-items: center; width: 72px; height: 72px; margin-bottom: 20px; border-radius: 999px /*radius-pill*/; background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; font-size: 32px; }
.mp-error h2 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mp-error p { margin: 8px 0 0; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mp-error__btn { display: inline-flex; align-items: center; gap: 8px; height: 44px; margin-top: 24px; padding: 0 20px; border: 0; border-radius: 8px /*radius-button*/; background: #2F7A3A /*action-primary-default*/; font-size: 14px /*fs-md*/; font-weight: 600; color: #FFFFFF /*text-inverse*/; }
.mp-error__btn:active { background: #1F4D26 /*primary-800*/; }
.mp-error__btn:focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mp-error__btn .icon { font-size: 18px; }

/* PT-02 Bộ lọc (filterSheetMobile) */
.mf button { font-family: inherit; cursor: pointer; }
.mf :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mf-head { display: flex; align-items: center; justify-content: space-between; padding: 4px 16px 8px; }
.mf-head h2 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mf-reset { min-height: 44px; margin-right: -8px; padding: 0 8px; border: 0; background: transparent; font-size: 14px /*fs-md*/; font-weight: 600; color: #26612F /*text-brand*/; }
.mf-body { padding: 0 16px; }
.mf-group { margin: 0; padding: 12px 0 16px; border: 0; border-top: 1px solid #E5E8EB /*border-default*/; }
.mf-group legend { float: left; width: 100%; margin-bottom: 10px; padding: 0; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mf-chips { clear: both; display: flex; flex-wrap: wrap; gap: 8px /*space-2*/; }
.mf-chips button { display: inline-flex; align-items: center; gap: 6px; min-height: 36px; padding: 0 14px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 999px /*radius-pill*/; background: #FFFFFF /*surface-default*/; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mf-chips button[aria-checked="true"] { padding-left: 10px; background: #EBF4EE /*surface-brand*/; border-color: #BDD9C2 /*border-brand*/; color: #26612F /*text-brand*/; }
.mf-chips .icon { font-size: 16px; }
.mf-foot { padding: 12px 16px 16px; border-top: 1px solid #E5E8EB /*border-default*/; }

/* PT-03 Thêm KH & NCC mới (createTypeSheetMobile) */
.mc { padding-bottom: 16px; }
.mc button { font-family: inherit; cursor: pointer; }
.mc :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: -2px; }
.mc-head { display: flex; align-items: center; justify-content: space-between; padding: 0 8px 4px 16px; }
.mc-head h2 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mc-x { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 22px; }
.mc-group { margin: 4px 16px 0; padding: 0; list-style: none; overflow: hidden; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; }
.mc-group li + li { border-top: 1px solid #E5E8EB /*border-default*/; }
.mc-row { display: flex; align-items: center; gap: 12px; width: 100%; padding: 14px 12px 14px 14px; border: 0; background: #FFFFFF /*surface-default*/; text-align: left; }
.mc-row:active { background: #F8FAFB /*neutral-50*/; }
.mc-ib { display: grid; place-items: center; flex: 0 0 40px; width: 40px; height: 40px; border-radius: 12px /*radius-icon-box*/; background: #EBF4EE /*surface-brand*/; color: #2F7A3A /*action-primary-default*/; font-size: 20px; }
.mc-txt { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.mc-txt b { font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mc-txt span { font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mc-chev { display: grid; color: #6B7480 /*icon-secondary*/; font-size: 20px; }
```


### Rule `t3.css` dùng chung mà code trên dùng (không có widget DS tương ứng)

`styles/t3.css:13-15`

```css
.t3-page { position: relative; flex: 1; min-height: 0; display: flex; flex-direction: column; background: #F6F8F9 /*surface-canvas*/; }
.t3-page button { font-family: inherit; }
.t3-page :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
```

`styles/t3.css:38-43`

```css
.t3-appbar { flex: 0 0 auto; display: flex; align-items: center; height: 57px; padding: 0 16px /*space-4*/; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.t3-appbar--sub { height: 64px; }
.t3-appbar__lead { display: grid; place-items: center; flex: 0 0 56px; width: 56px; height: 56px; margin: 0 16px /*space-4*/ 0 calc(-1 * 16px /*space-4*/); }
.t3-appbar__back { display: grid; place-items: center; width: 48px; height: 48px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #0E1116 /*text-primary*/; font-size: 24px; cursor: pointer; }
.t3-appbar__titles { min-width: 0; }
.t3-appbar__title { margin: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
```

`styles/t3.css:164-166`

```css
.t3-skel { display: block; flex: 0 0 auto; background: #E5E8EB /*border-default*/; animation: t3-pulse 1.2s ease-in-out infinite alternate; }
@keyframes t3-pulse { from { opacity: 1; } to { opacity: .45; } }
@media (prefers-reduced-motion: reduce) { .t3-skel { animation: none; } }
```

`styles/t3.css:189-195`

```css
.t3-dialog { position: relative; width: 100%; max-width: 480px; max-height: 85%; display: flex; flex-direction: column; background: #FFFFFF /*surface-default*/; border-radius: 16px /*radius-sheet*/; box-shadow: 0 24px 56px rgba(14,17,22,0.20) /*elevation-e4*/; }
.t3-dialog__body { min-height: 0; overflow: auto; padding: 24px 16px 16px; }
.t3-dialog__close { position: absolute; top: 8px; right: 8px; }
.t3-dialog__head { flex: 0 0 auto; display: flex; align-items: center; padding: 8px 8px 8px 16px; }
.t3-dialog__head h2 { flex: 1; min-width: 0; margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.t3-dialog__scroll { min-height: 0; overflow: auto; }
.t3-icon-btn { display: grid; place-items: center; width: 48px; height: 48px; flex: 0 0 48px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #0E1116 /*text-primary*/; font-size: 24px; cursor: pointer; }
```

`styles/t3.css:228-228`

```css
.t3-endnote { flex: 0 0 auto; margin: 0; padding: 8px /*space-2*/ 0; text-align: center; font-size: 11px /*fs-label-sm*/; line-height: 16px; font-weight: 600; color: #6B7480 /*text-muted*/; }
```

`styles/t3.css:397-397`

```css
.t3-skrow .t3-skel { background: #E5E8EB /*border-default*/; }
```

`styles/t3.css:454-455`

```css
.t3-appbar { position: relative; }
.t3-appbar--center .t3-appbar__titles { position: absolute; left: 72px; right: 72px; text-align: center; pointer-events: none; }
```


Sheet iPhone (vỏ DS, `ds.js:208-209`; `showVAdaptiveSheet` không tiêu đề đã vẽ đúng tay kéo + thân):

`app/ds.js:196-210`

```js
export function adaptiveSheet(windowWidth, body, { title = '', label = '' } = {}) {
  const name = esc(label || title);
  if (windowWidth >= DESKTOP) {
    if (title) {
      return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog" role="dialog" aria-modal="true" aria-label="${name}">
        <div class="t3-dialog__head"><h2>${esc(title)}</h2><button type="button" class="t3-icon-btn" aria-label="Đóng">${icon('close')}</button></div>${divider()}
        <div class="t3-dialog__scroll">${body}</div></section></div>`;
    }
    return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog" role="dialog" aria-modal="true" aria-label="${name}">
      <div class="t3-dialog__body">${body}</div>
      <button type="button" class="t3-dialog__close t3-icon-btn" aria-label="Đóng">${icon('close')}</button></section></div>`;
  }
  return `<div class="sh-scrim sh-scrim--sheet"><section class="t3-sheet" role="dialog" aria-modal="true" aria-label="${name}"><div class="sh-sheet__handle" aria-hidden="true"></div>
    ${title ? `<h2 class="t3-sheet__title">${esc(title)}</h2>${divider()}` : ''}<div class="t3-sheet__body">${body}</div></section></div>`;
}
```


### Web

`app/list-web.js:1-163`

```js
// PT-01 Danh sách KH & NCC — bố cục web ≥ 1024 "Bảng toàn trang" (người dùng chọn qua /impeccable live, 2026-11-27).
// Thay danh sách 360 + cột trống của PartnerAreaShell khi chưa mở hồ sơ. iPhone / cửa sổ hẹp giữ list.js.
// Đầu trang: tiêu đề + tổng + nút chính "Thêm KH & NCC" (thay nút + nổi). Một hàng công cụ: ô tìm, lọc nhanh dạng nút chia đoạn,
// "Bộ lọc" (mở hộp thoại PT-02), sắp xếp. Hàng "N kết quả phù hợp" + chip lọc đang áp + "Xóa lọc" (FR-03, PT01-E04).
// Bảng 6 cột; bấm dòng → hồ sơ. Màu / chữ / token Mosaic (DESIGN.md). CSS: styles/list-web.css (tiền tố wp-).
import { icon } from '../shared/icons.js';
import { button, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap, initials } from './ds.js';
import { PARTNERS } from './data.js';
import { SORT_CHOICES, emptyKind, filterCount, roleLabel } from './list.js';

// Dòng mẫu thêm cho ca có dữ liệu (không phải dữ liệu thật) để bảng đủ dài ở khổ 1280 × 800.
const EXTRA = [
  { id: 'x1', name: 'Phòng khám Thú y Bình An', type: 'organization', status: 'active', roles: ['customer'], phone: '0292 381 2299', taxCode: '1801998877', updated: '26/10/2026' },
  { id: 'x2', name: 'Võ Minh Khoa', type: 'person', status: 'active', roles: ['customer'], phone: '0939 456 120', taxCode: '', updated: '24/10/2026' },
  { id: 'x3', name: 'Công ty TNHH Thức ăn chăn nuôi Mekong', type: 'organization', status: 'active', roles: ['supplier'], phone: '0270 382 5566', taxCode: '1500556677', updated: '22/10/2026' },
  { id: 'x4', name: 'Huỳnh Ngọc Ánh', type: 'person', status: 'inactive', roles: ['customer'], phone: '0976 221 004', taxCode: '', updated: '19/10/2026' },
  { id: 'x5', name: 'Cửa hàng Pet Shop Ninh Kiều', type: 'organization', status: 'active', roles: ['customer'], phone: '0292 373 6600', taxCode: '1801445566', updated: '17/10/2026' },
];
const typeLabel = (p) => (p.type === 'person' ? 'Cá nhân' : 'Tổ chức');
const ROLE_SEG = [[null, 'Tất cả'], ['customer', 'Khách hàng'], ['supplier', 'Nhà cung cấp'], ['both', 'KH & NCC']];
const LABELS = {
  role: { customer: 'Khách hàng', supplier: 'Nhà cung cấp', both: 'KH & NCC' },
  type: { person: 'Cá nhân', organization: 'Tổ chức' },
  status: { active: 'Đang hoạt động', inactive: 'Ngừng hoạt động' },
  updated: { 7: '7 ngày gần đây', 30: '30 ngày gần đây' },
};
const HEAD = '<tr><th>Tên đối tác</th><th>Vai trò</th><th>Số điện thoại</th><th>Mã số thuế</th><th>Cập nhật</th><th>Trạng thái</th></tr>';

// ---------------------------------------------------------------- mảnh

const av = (name) => `<span class="wp-av" aria-hidden="true">${esc(initials(name))}</span>`;
const status = (p) => (p.status === 'active'
  ? '<span class="wp-status wp-status--on"><i></i>Đang hoạt động</span>'
  : '<span class="wp-status wp-status--off"><i></i>Ngừng hoạt động</span>');
const btn = (label, { variant = 'secondary', ic = '', trail = '', cls = '', extra = '' } = {}) => `<button type="button" class="wp-btn wp-btn--${variant} ${cls}">${ic ? icon(ic) : ''}<span>${esc(label)}</span>${extra}${trail ? icon(trail) : ''}</button>`;

function search(query) {
  const clear = query ? `<button type="button" class="wp-search__clear" aria-label="Xóa từ khóa">${icon('close')}</button>` : '<kbd>/</kbd>';
  return `<label class="wp-search">${icon('search')}<input type="search" value="${esc(query || '')}" placeholder="Tìm tên, SĐT, email, MST..." aria-label="Tìm KH & NCC">${clear}</label>`;
}
const seg = (role) => `<div class="wp-seg" role="radiogroup" aria-label="Lọc nhanh vai trò">${ROLE_SEG.map(([v, l]) => `<button type="button" role="radio" aria-checked="${v === role}">${esc(l)}</button>`).join('')}</div>`;

function filterBtn(f) {
  const n = filterCount(f);
  return btn('Bộ lọc', { ic: 'tune', cls: n ? 'is-active' : '', extra: n ? `<b class="wp-btn__count" aria-label="${n} bộ lọc đang áp">${n}</b>` : '' });
}

/** Hàng kết quả: có từ khoá / lọc → "N kết quả phù hợp"; có lọc → chip đang áp (×) + "Xóa lọc". */
function activeRow(f, total) {
  const chips = ['role', 'type', 'status', 'updated'].filter((k) => f[k]).map((k) => LABELS[k][f[k]]);
  if (!chips.length && f.query == null) return '';
  const chip = (l) => `<span class="wp-achip">${esc(l)}<button type="button" aria-label="Bỏ lọc ${esc(l)}">${icon('close')}</button></span>`;
  return `<div class="wp-active"><b>${total} kết quả phù hợp</b>${chips.map(chip).join('')}${chips.length ? '<button type="button" class="wp-clear">Xóa lọc</button>' : ''}</div>`;
}

function row(p) {
  const dash = '<span class="wp-dash">—</span>';
  return `<tr tabindex="0"${p.status !== 'active' ? ' data-off' : ''}>
    <td><span class="wp-name">${av(p.name)}<span><b>${esc(p.name)}</b><small>${esc(typeLabel(p))}</small></span></span></td>
    <td>${esc(roleLabel(p.roles))}</td>
    <td class="wp-mono">${p.phone ? esc(p.phone) : dash}</td>
    <td class="wp-mono">${p.taxCode ? esc(p.taxCode) : dash}</td>
    <td class="wp-mono wp-muted">${esc(p.updated)}</td>
    <td>${status(p)}</td></tr>`;
}
const skelRow = () => `<tr class="wp-skelrow" aria-hidden="true">${[46, 24, 30, 32, 26, 40].map((w, i) => `<td>${i === 0 ? '<span class="wp-skel wp-skel--av"></span>' : ''}<span class="wp-skel" style="width:${w}%"></span></td>`).join('')}</tr>`;

const tableCard = (rows, foot, { scrollEnd = false } = {}) => `<section class="wp-card wp-card--table" aria-label="Danh sách đối tác">
  <table class="wp-table"${scrollEnd ? ' data-scroll-end' : ''}><thead>${HEAD}</thead><tbody>${rows}</tbody></table>
  <div class="wp-tfoot">${foot}</div></section>`;
const stateCard = (inner) => `<section class="wp-card wp-card--state">${inner}</section>`;

function body(v) {
  const { kind, f } = v;
  if (kind === 'loading') return tableCard(Array.from({ length: 10 }, skelRow).join(''), '<span class="wp-muted">Đang tải…</span>');
  if (kind === 'error') {
    return stateCard(emptyState({
      tone: 'danger',
      header: [emptyMedia('cloudOff'), emptyTitle('Không tải được danh sách'), emptyDesc('Vui lòng kiểm tra kết nối internet\nhoặc thử lại sau.')],
      content: `${gap(24)}${button('Thử lại', { variant: 'secondary' })}`,
    }));
  }
  if (kind === 'empty' || kind === 'no-result') {
    // Sửa lỗi 5 (10-8l): rỗng do bộ lọc (không từ khoá) → "Không tìm thấy kết quả" + "Xóa lọc", không mời thêm đối tác.
    const ek = kind === 'empty' ? (!f.query && filterCount(f) ? 'filtered' : emptyKind(f)) : 'no-result';
    const head = ek === 'filtered'
      ? [emptyMedia('searchOff'), emptyTitle('Không tìm thấy kết quả'), gap(8), emptyDesc('Không có KH & NCC khớp bộ lọc đang chọn.')]
      : ek === 'no-result'
      ? [emptyMedia('search'), emptyTitle('Không tìm thấy kết quả'), gap(8), emptyDesc(`Thử kiểm tra lại từ khóa "${f.query}"\nhoặc bộ lọc.`)]
      : [emptyMedia('users'), emptyTitle('Chưa có KH & NCC'), gap(8), emptyDesc('Thêm đối tác để bắt đầu bán hàng,\nnhập hàng và quản lý công nợ.')];
    const act = ek === 'filtered' ? `${gap(8)}${button('Xóa lọc', { variant: 'tertiary' })}`
      : ek === 'no-result' ? `${gap(8)}${button('Xóa từ khóa', { variant: 'tertiary' })}`
      : v.canCreate ? `${gap(8)}${button('Thêm KH & NCC', { variant: 'tertiary' })}` : '';
    return stateCard(emptyState({ bg: 'surface', header: head, content: act }));
  }
  const items = v.items === PARTNERS ? [...PARTNERS, ...EXTRA] : v.items;
  const rows = items.map(row).join('') + (kind === 'more' ? Array.from({ length: 2 }, skelRow).join('') : '');
  const foot = v.reachedMax ? '<span class="wp-muted wp-tfoot__end">Đã ở cuối danh sách</span>'
    : `<span>Đang hiện ${items.length} / ${v.total} đối tác</span><span class="wp-muted">${kind === 'more' ? 'Đang tải thêm…' : 'Cuộn xuống để tải thêm'}</span>`;
  return tableCard(rows, foot, { scrollEnd: v.scrollEnd });
}

/** Trang danh sách web: v = listState(…) (list.js). */
/** "Sắp xếp" — menu thả xuống dưới nút sắp xếp (thay hộp "Sắp xếp danh sách" + "Áp dụng"; chọn là áp). */
function sortMenu(selected) {
  return `<div class="wd-menu wp-sortmenu" role="menu" aria-label="Sắp xếp danh sách">${SORT_CHOICES.map((c) => `<button type="button" role="menuitemradio" aria-checked="${c === selected}" class="wd-mi wp-sortmi"><span class="wd-mi__ic">${c === selected ? icon('check') : ''}</span><span class="wd-mi__t"><b>${esc(c)}</b></span></button>`).join('')}</div>`;
}

export function listPageWeb(v, { sortOpen = false } = {}) {
  const total = v.kind === 'loading' ? 0 : v.total;
  const add = v.canCreate ? btn('Thêm KH & NCC', { variant: 'primary', ic: 'plus' }) : '';
  return `<div class="wp t3-page">
    <header class="wp-head"><div><h1>KH &amp; NCC</h1><p>${total} đối tác</p></div>${add}</header>
    <div class="wp-wrap">
      <div class="wp-toolbar">${search(v.f.query)}${seg(v.f.role)}<span class="wp-grow"></span>${filterBtn(v.f)}<span class="wd-menuwrap">${btn(SORT_CHOICES[0], { ic: 'swapVert', trail: sortOpen ? 'chevronUp' : 'chevronDown', cls: `wp-btn--sort${sortOpen ? ' is-open' : ''}` })}${sortOpen ? sortMenu(SORT_CHOICES[0]) : ''}</span></div>
      ${activeRow(v.f, v.total)}
      ${body(v)}
    </div>
  </div>`;
}

// ---------------------------------------------------------------- PT-02 Bộ lọc (hộp thoại web) — chip có dấu ✓ (chọn qua /impeccable live, 2026-11-27)
// Hộp 520 (thay 480); mỗi nhóm có "Tất cả" (FR-02; "Vai trò giao dịch" thêm "Tất cả" cho đồng bộ); chip chọn có ✓;
// Bỏ chip "Tùy chọn" (RPC chỉ nhận số ngày — 10-8l, chốt 2026-11-27); đầu hộp "N đang chọn"; chân cố định "Đặt lại" | "Áp dụng". iPhone: filterSheetMobile (list-mobile.js).
const FILTER_GROUPS = [
  ['role', 'Vai trò giao dịch', [[null, 'Tất cả'], ['customer', 'Khách hàng'], ['supplier', 'Nhà cung cấp'], ['both', 'KH & NCC']]],
  ['type', 'Loại hồ sơ', [[null, 'Tất cả'], ['person', 'Cá nhân'], ['organization', 'Tổ chức']]],
  ['status', 'Trạng thái', [[null, 'Tất cả'], ['active', 'Đang hoạt động'], ['inactive', 'Ngừng hoạt động']]],
  ['updated', 'Thời gian cập nhật', [[null, 'Tất cả'], [7, '7 ngày gần đây'], [30, '30 ngày gần đây']]],
];

/** sel: {role, type, status, updated} (updated: 7 | 30 | null). */
export function filterDialogWeb(sel = {}) {
  const n = FILTER_GROUPS.filter(([k]) => sel[k] != null).length;
  const chip = (on, l) => `<button type="button" class="wpf-chip" aria-pressed="${on}">${on ? icon('check') : ''}<span>${esc(l)}</span></button>`;
  return `<div class="wpf">
    <header class="wpf-head"><h2>Bộ lọc KH &amp; NCC</h2>${n ? `<span class="wpf-badge">${n} đang chọn</span>` : ''}</header>
    ${FILTER_GROUPS.map(([k, label, opts]) => `<section class="wpf-s"><h3>${esc(label)}</h3><div class="wpf-chips">${opts.map(([v, l]) => chip((sel[k] ?? null) === v, l)).join('')}</div></section>`).join('')}
    <footer class="wpf-foot"><button type="button" class="wpf-reset">Đặt lại</button><span class="wpf-grow"></span><button type="button" class="wp-btn wp-btn--primary">Áp dụng</button></footer>
  </div>`;
}

// ---------------------------------------------------------------- PT-03 "Thêm KH & NCC mới" (hộp thoại web) — chọn rồi "Tiếp tục" (chọn qua /impeccable live, 2026-11-27)
// Hộp 520: hai thẻ chọn (radio, mặc định "Tạo cá nhân"), chân "Hủy" | "Tiếp tục" → PT-05 đúng loại.
// Lệch: thêm một lần bấm so với bản bấm thẻ đi luôn. iPhone giữ createTypeSheet (list.js).
const CREATE_TYPES = [
  ['user', 'Tạo cá nhân', 'Dành cho khách hàng hoặc cá nhân không có pháp nhân'],
  ['building', 'Tạo tổ chức', 'Dành cho công ty, cửa hàng, đại lý, đơn vị kinh doanh'],
];
export function createTypeDialogWeb(selected = 0) {
  const opt = ([ic, t, d], i) => `<button type="button" role="radio" aria-checked="${i === selected}" class="wpc-radio"><span class="wpc-dot"></span><span class="wpc-text"><b>${esc(t)}</b><span>${esc(d)}</span></span><span class="wpc-ic">${icon(ic)}</span></button>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog wpc" role="dialog" aria-modal="true" aria-label="Thêm KH &amp; NCC mới">
    <header class="wpc-head"><h2>Thêm KH &amp; NCC mới</h2><button type="button" class="wpc-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="wpc-radios" role="radiogroup" aria-label="Loại hồ sơ">${CREATE_TYPES.map(opt).join('')}</div>
    <footer class="wpc-foot">${btn('Hủy')}${btn('Tiếp tục', { variant: 'primary' })}</footer>
  </section></div>`;
}

/** L-07 Không có quyền xem (web): đầu trang "KH & NCC" kiểu mới (không nút thêm) + ổ khoá giữa vùng còn lại. */
export function noPermissionPageWeb() {
  return `<div class="wp t3-page"><header class="wp-head"><div><h1>KH &amp; NCC</h1></div></header>
    ${emptyState({ header: [emptyMedia('lock'), emptyTitle('Bạn không có quyền xem\nKH & NCC'), emptyDesc('Liên hệ quản trị viên để được cấp quyền.')] })}</div>`;
}
```

`styles/list-web.css:1-149`

```css
/* PT-01 web ≥ 1024 "Bảng toàn trang" (app/list-web.js). Chỉ token c45-v2 có sẵn; tiền tố wp-. */
.wp { background: #F6F8F9 /*surface-canvas*/; color: #0E1116 /*text-primary*/; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; font-feature-settings: 'tnum'; }
.wp button { font-family: inherit; }
.wp :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wp ::selection { background: #B8DFBD /*primary-200*/; color: #0E1116 /*text-primary*/; }
.wp .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wp-mono { font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-size: 13px /*fs-sm*/; }
.wp-muted { color: #4A535E /*text-secondary*/; }
.wp-dash { color: #6B7480 /*text-muted*/; }
.wp-grow { flex: 1; }

/* ---------- trang */
.wp-head { flex: 0 0 auto; display: flex; align-items: center; justify-content: space-between; gap: 16px /*space-4*/; padding: 20px /*space-5*/ 32px /*space-8*/; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wp-head h1 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; }
.wp-head p { margin: 0; font-size: 13px /*fs-sm*/; line-height: 20px; color: #4A535E /*text-secondary*/; }
.wp-wrap { flex: 1; min-height: 0; width: 100%; max-width: 1120px; margin: 0 auto; padding: 20px /*space-5*/ 32px /*space-8*/ 24px /*space-6*/; display: flex; flex-direction: column; gap: 16px /*space-4*/; box-sizing: border-box; }
.wp-toolbar { display: flex; align-items: center; gap: 12px /*space-3*/; }

/* ---------- control (mật độ compact của web: cao 40) */
.wp-btn { display: inline-flex; align-items: center; gap: 8px /*space-2*/; height: 40px; padding: 0 14px; border: 1px solid transparent; border-radius: 8px /*radius-button*/; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; white-space: nowrap; cursor: pointer; font-size: 14px; }
.wp-btn .icon { font-size: 18px; }
.wp-btn--primary { background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; }
.wp-btn--primary:hover { background: #26612F /*primary-700*/; }
.wp-btn--primary:active { background: #1F4D26 /*primary-800*/; }
.wp-btn--secondary { background: #FFFFFF /*surface-default*/; color: #0E1116 /*text-primary*/; border-color: #868E98 /*border-input*/; }
.wp-btn--secondary:hover { background: #F8FAFB /*neutral-50*/; }
.wp-btn--secondary:active { background: #F6F8F9 /*surface-canvas*/; }
.wp-btn--sort .icon:last-child { font-size: 16px; color: #4A535E /*text-secondary*/; }

.wp-search { flex: 1; min-width: 0; display: flex; align-items: center; gap: 8px /*space-2*/; height: 40px; padding: 0 10px 0 12px; border: 1px solid #868E98 /*border-input*/; border-radius: 8px /*radius-input*/; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; font-size: 18px; box-sizing: border-box; }
.wp-search { flex: 0 1 340px; }
.wp-search__clear { display: grid; place-items: center; width: 28px; height: 28px; margin-right: -4px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 16px; cursor: pointer; }
.wp-search__clear:hover { background: #E5E8EB /*surface-subtle*/; }
.wp-search:focus-within { border-color: #2F7A3A /*action-primary-default*/; box-shadow: 0 0 0 3px #EBF4EE /*surface-success*/; }
.wp-search input { flex: 1; min-width: 0; padding: 0; border: 0; outline: 0; background: transparent; font: inherit; font-size: 14px; line-height: 22px; font-weight: 500; color: #0E1116 /*text-primary*/; caret-color: #2F7A3A /*action-primary-default*/; }
.wp-search input::placeholder { color: #6B7480 /*text-muted*/; opacity: 1; }
.wp-search input::-webkit-search-cancel-button { display: none; }
.wp-search kbd { display: grid; place-items: center; min-width: 20px; height: 20px; padding: 0 4px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 4px /*radius-1*/; font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-size: 11px; line-height: 1; color: #4A535E /*text-secondary*/; box-sizing: border-box; }

.wp-seg { display: inline-flex; flex: 0 0 auto; padding: 3px; gap: 2px; border-radius: 8px /*radius-button*/; background: #E5E8EB /*surface-subtle*/; }
.wp-seg button { height: 34px; padding: 0 12px; border: 0; border-radius: 6px; background: transparent; color: #4A535E /*text-secondary*/; font-size: 13px /*fs-sm*/; font-weight: 600; white-space: nowrap; cursor: pointer; }
.wp-seg button:hover { color: #0E1116 /*text-primary*/; }
.wp-seg button[aria-checked="true"] { background: #FFFFFF /*surface-default*/; color: #26612F /*text-brand*/; box-shadow: 0 1px 3px rgba(14,17,22,0.08) /*elevation-e1*/; }

/* ---------- trạng thái */
.wp-status { display: inline-flex; align-items: center; gap: 6px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 600; white-space: nowrap; }
.wp-status i { width: 8px; height: 8px; border-radius: 50%; background: currentColor; }
.wp-status--on { color: #2F7A3A /*text-success*/; }
.wp-status--off { color: #935A0A /*text-warning*/; }
.wp-status--off i { background: transparent; box-shadow: inset 0 0 0 2px currentColor; }

.wp-av { display: grid; place-items: center; flex: 0 0 auto; width: 32px; height: 32px; font-size: 12px; border-radius: 50%; background: #EBF4EE /*surface-success*/; color: #26612F /*text-brand*/; font-weight: 700; line-height: 1; }

/* ---------- bảng */
.wp-card { background: #FFFFFF /*surface-default*/; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; }
.wp-card--table { flex: 1; min-height: 0; display: flex; flex-direction: column; overflow: hidden; }
.wp-table { width: 100%; border-collapse: collapse; table-layout: fixed; }
.wp-card--table .wp-table { display: block; flex: 1; min-height: 0; overflow: auto; }
.wp-card--table .wp-table thead, .wp-card--table .wp-table tbody { display: table; width: 100%; table-layout: fixed; }
.wp-table thead { position: sticky; top: 0; z-index: 1; }
.wp-table th { height: 40px; padding: 0 16px; background: #F8FAFB /*neutral-50*/; border-bottom: 1px solid #E5E8EB /*border-default*/; text-align: left; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; white-space: nowrap; }
.wp-table td { height: 56px; padding: 0 16px; border-bottom: 1px solid #E5E8EB /*border-default*/; vertical-align: middle; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.wp-table tbody tr { cursor: pointer; }
.wp-table tbody tr:hover { background: #F8FAFB /*neutral-50*/; }
.wp-table tbody tr:focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: -2px; }
.wp-table tbody tr[data-off] .wp-name b { color: #4A535E /*text-secondary*/; }
/* Cột cố định, tên giãn (10-8l Q: ở 1280 "Đang hoạt động" và ngày bị cắt "…"). */
.wp-table :is(th, td):nth-child(2) { width: 140px; } .wp-table :is(th, td):nth-child(3) { width: 150px; }
.wp-table :is(th, td):nth-child(4) { width: 150px; } .wp-table :is(th, td):nth-child(5) { width: 120px; } .wp-table :is(th, td):nth-child(6) { width: 160px; }
.wp-name { display: flex; align-items: center; gap: 12px /*space-3*/; min-width: 0; }
.wp-name > span:last-child { display: flex; flex-direction: column; min-width: 0; }
.wp-name b, .wp-name small { overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
.wp-name b { font-weight: 600; }
.wp-name small { font-size: 12px /*fs-xs*/; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wp-tfoot { flex: 0 0 auto; display: flex; justify-content: space-between; align-items: center; height: 44px; padding: 0 16px; font-size: 13px /*fs-sm*/; color: #4A535E /*text-secondary*/; }

.wp-tfoot__end { flex: 1; text-align: center; }
.wp-card--state { flex: 1; min-height: 0; display: flex; flex-direction: column; justify-content: center; }
.wp-card--state .t3-empty { background: transparent; }

/* ---------- nút lọc có số + hàng lọc đang áp (FR-03) */
.wp-btn.is-active { border-color: #2F7A3A /*action-primary-default*/; color: #26612F /*text-brand*/; }
.wp-btn__count { display: grid; place-items: center; min-width: 20px; height: 20px; padding: 0 6px; border-radius: 999px /*radius-pill*/; background: #2F7A3A /*action-primary-default*/; color: #FFFFFF /*text-inverse*/; font-size: 11px; line-height: 1; box-sizing: border-box; }
.wp-active { display: flex; align-items: center; flex-wrap: wrap; gap: 8px /*space-2*/; min-height: 32px; margin: -4px 0; }
.wp-active > b { margin-right: 8px /*space-2*/; font-weight: 600; }
.wp-achip { display: inline-flex; align-items: center; gap: 2px; height: 30px; padding: 0 4px 0 12px; border: 1px solid #BDD9C2 /*border-brand*/; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-brand*/; color: #26612F /*text-brand*/; font-size: 13px /*fs-sm*/; font-weight: 600; }
.wp-achip button { display: grid; place-items: center; width: 24px; height: 24px; padding: 0; border: 0; border-radius: 50%; background: transparent; color: inherit; font-size: 14px; cursor: pointer; }
.wp-achip button:hover { background: #DCEFDE /*primary-150*/; }
.wp-clear { margin-left: 4px /*space-1*/; padding: 4px; border: 0; background: none; color: #26612F /*text-brand*/; font-size: 13px /*fs-sm*/; font-weight: 600; cursor: pointer; }
.wp-clear:hover { text-decoration: underline; text-underline-offset: 3px; }

/* ---------- đang tải */
.wp-skelrow { cursor: default !important; }
.wp-skelrow:hover { background: transparent !important; }
.wp-skelrow td:first-child { display: flex; align-items: center; gap: 12px /*space-3*/; }
.wp-skel { display: inline-block; height: 12px; border-radius: 4px /*radius-1*/; background: #E5E8EB /*surface-subtle*/; vertical-align: middle; }
.wp-skel--av { flex: 0 0 32px; width: 32px; height: 32px; border-radius: 50%; }

/* ---------- PT-02 Bộ lọc (hộp thoại web, filterDialogWeb) */
.t3-dialog:has(.wpf) { max-width: 520px; }
.t3-dialog__body:has(> .wpf) { padding: 0; }
.wpf { display: flex; flex-direction: column; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wpf button { font-family: inherit; }
.wpf .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wpf :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wpf-head { display: flex; align-items: baseline; gap: 12px; padding: 20px 64px 16px 24px; }
.wpf-head h2 { margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; letter-spacing: -0.2px; }
.wpf-badge { padding: 0 8px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-brand*/; color: #26612F /*text-brand*/; font-size: 12px; line-height: 22px; font-weight: 600; }
.wpf-s { padding: 0 24px 20px; }
.wpf-s h3 { margin: 0 0 10px; font-size: 13px; line-height: 20px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.wpf-chips { display: flex; flex-wrap: wrap; gap: 8px; }
.wpf-chip { display: inline-flex; align-items: center; gap: 6px; height: 36px; padding: 0 14px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 999px /*radius-pill*/; background: #FFFFFF /*surface-default*/; color: #0E1116 /*text-primary*/; font-size: 13px; font-weight: 600; cursor: pointer; }
.wpf-chip:hover { background: #F8FAFB /*neutral-50*/; }
.wpf-chip[aria-pressed="true"] { padding-left: 10px; background: #EBF4EE /*surface-brand*/; border-color: #BDD9C2 /*border-brand*/; color: #26612F /*text-brand*/; }
.wpf-chip .icon { font-size: 16px; }
.wpf-foot { position: sticky; bottom: 0; display: flex; align-items: center; gap: 8px; padding: 12px 24px; background: #FFFFFF /*surface-default*/; border-top: 1px solid #E5E8EB /*border-default*/; border-radius: 0 0 16px /*radius-sheet*/ 16px /*radius-sheet*/; }
.wpf-grow { flex: 1; }
.wpf-reset { height: 40px; margin-left: -12px; padding: 0 12px; border: 0; border-radius: 8px /*radius-button*/; background: transparent; color: #26612F /*text-brand*/; font-size: 14px; font-weight: 600; cursor: pointer; }
.wpf-reset:hover { background: #EBF4EE /*surface-success*/; }
.wpf .wp-btn--primary { padding: 0 20px; }

/* ---------- PT-03 Thêm KH & NCC mới (hộp thoại web, createTypeDialogWeb) */
.wpc { max-width: 520px; overflow: hidden; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wpc button { font-family: inherit; }
.wpc .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wpc :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wpc-head { display: flex; align-items: center; gap: 12px; padding: 16px 12px 0 24px; }
.wpc-head h2 { flex: 1; min-width: 0; margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; letter-spacing: -0.2px; }
.wpc-x { display: grid; place-items: center; width: 40px; height: 40px; padding: 0; border: 0; border-radius: 8px /*radius-button*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 20px; cursor: pointer; }
.wpc-x:hover { background: #F8FAFB /*neutral-50*/; color: #0E1116 /*text-primary*/; }
.wpc-radios { display: flex; flex-direction: column; gap: 10px; padding: 16px 24px 20px; }
.wpc-radio { display: flex; align-items: center; gap: 14px; padding: 14px 16px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; color: inherit; text-align: left; cursor: pointer; }
.wpc-radio:hover { background: #F8FAFB /*neutral-50*/; }
.wpc-radio[aria-checked="true"] { border-color: #2F7A3A /*action-primary-default*/; background: #EBF4EE /*surface-brand*/; box-shadow: 0 0 0 1px #2F7A3A /*action-primary-default*/; }
.wpc-dot { width: 20px; height: 20px; flex: 0 0 auto; border: 1px solid #868E98 /*border-input*/; border-radius: 50%; box-sizing: border-box; background: #FFFFFF /*surface-default*/; }
.wpc-radio[aria-checked="true"] .wpc-dot { border: 6px solid #2F7A3A /*action-primary-default*/; }
.wpc-text { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.wpc-text b { font-weight: 600; }
.wpc-text span { font-size: 13px; line-height: 20px; color: #4A535E /*text-secondary*/; }
.wpc-ic { display: grid; place-items: center; width: 40px; height: 40px; flex: 0 0 auto; border-radius: 12px /*radius-icon-box*/; background: #EBF4EE /*surface-brand*/; color: #2F7A3A /*action-primary-default*/; font-size: 20px; }
.wpc-radio[aria-checked="true"] .wpc-ic { background: #FFFFFF /*surface-default*/; }
.wpc-foot { display: flex; justify-content: flex-end; gap: 8px; padding: 12px 24px; border-top: 1px solid #E5E8EB /*border-default*/; }

/* "Sắp xếp" — menu thả xuống (sortMenu) */
.wp-btn--sort.is-open { background: #F8FAFB /*neutral-50*/; border-color: #D0D5DA /*border-strong*/; }
.wp-sortmenu { width: 240px; }
.wp-sortmi { align-items: center; padding: 8px 12px; }
.wp-sortmi[aria-checked="true"] b { color: #26612F /*text-brand*/; }
.wp-sortmi[aria-checked="true"] .wd-mi__ic { color: #2F7A3A /*action-primary-default*/; }
```


Menu thả xuống dùng chung (`wd-menu`, `wd-mi`) và vỏ hộp thoại:

`styles/detail-web.css:82-94`

```css
.wd-menuwrap { position: relative; display: inline-flex; }
.wd-acts .wd-b.is-open { background: #F8FAFB /*neutral-50*/; border-color: #D0D5DA /*border-strong*/; }
.wd-menu { position: absolute; top: calc(100% + 6px); right: 0; z-index: 20; display: flex; flex-direction: column; width: 340px; padding: 6px; border: 1px solid #E5E8EB /*border-default*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; box-shadow: 0 12px 28px rgba(14,17,22,0.14) /*elevation-e3*/; }
.wd-menu--left { right: auto; left: 0; }
.wd-menu hr { margin: 6px 8px; border: 0; border-top: 1px solid #E5E8EB /*border-default*/; }
.wd-mi { display: flex; align-items: flex-start; gap: 12px; width: 100%; padding: 10px 12px; border: 0; border-radius: 8px /*radius-button*/; background: transparent; color: #0E1116 /*text-primary*/; text-align: left; cursor: pointer; }
.wd-mi:hover { background: #F8FAFB /*neutral-50*/; }
.wd-mi__ic { display: grid; place-items: center; width: 20px; height: 22px; flex: 0 0 auto; color: #4A535E /*text-secondary*/; font-size: 18px; }
.wd-mi__t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.wd-mi__t b { font-weight: 600; }
.wd-mi__t small { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wd-mi--danger b, .wd-mi--danger .wd-mi__ic { color: #B53232 /*text-danger*/; }
.wd-mi--danger:hover { background: #F8ECEC /*surface-danger*/; }
```

`styles/t3.css:189-195`

```css
.t3-dialog { position: relative; width: 100%; max-width: 480px; max-height: 85%; display: flex; flex-direction: column; background: #FFFFFF /*surface-default*/; border-radius: 16px /*radius-sheet*/; box-shadow: 0 24px 56px rgba(14,17,22,0.20) /*elevation-e4*/; }
.t3-dialog__body { min-height: 0; overflow: auto; padding: 24px 16px 16px; }
.t3-dialog__close { position: absolute; top: 8px; right: 8px; }
.t3-dialog__head { flex: 0 0 auto; display: flex; align-items: center; padding: 8px 8px 8px 16px; }
.t3-dialog__head h2 { flex: 1; min-width: 0; margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.t3-dialog__scroll { min-height: 0; overflow: auto; }
.t3-icon-btn { display: grid; place-items: center; width: 48px; height: 48px; flex: 0 0 48px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #0E1116 /*text-primary*/; font-size: 24px; cursor: pointer; }
```



### Token CSS → Flutter (dùng cho 10-8l…o)

| CSS (`tokens.css`) | Flutter |
|---|---|
| `action-primary-default` #2F7A3A, `text-success` | `colors.primary` / `colors.success` |
| `primary-700` / `primary-800` (hover / nhấn) | `colors.primaryHover` / `colors.primaryPressed` |
| `surface-success`, `surface-brand` #EBF4EE | `colors.successBg`, `colors.surfaceBrand` |
| `border-brand` #BDD9C2, `text-brand` #26612F | `colors.borderBrand`, `colors.textBrand` |
| `surface-default` #FFFFFF, `surface-canvas` #F6F8F9 | `colors.surface`, `colors.background` |
| `surface-subtle` #E5E8EB, `neutral-50` #F8FAFB, `neutral-150` #F1F3F5 | `VColors.neutral200`, `VColors.neutral50`, `VColors.neutral150` |
| `border-default` #E5E8EB, `border-strong` #D0D5DA, `border-input` #868E98 | `colors.borderDefault`, `colors.borderStrong`, `colors.borderInput` |
| `text-primary` / `text-secondary` / `text-muted` / `text-inverse` | `colors.textPrimary` / `textSecondary` / `textMuted` / `textInverse` |
| `icon-secondary` #6B7480 | `colors.textMuted` |
| `text-warning` #935A0A, `surface-warning` #F9F1E2 | `colors.warning`, `colors.warningBg` |
| `text-danger` #B53232, `surface-danger` #F8ECEC | `colors.danger`, `colors.dangerBg` |
| `focus-ring` | `colors.focusRing` |
| `elevation-e1…e4` | `VShadows.e1…e4` |
| `opacity-disabled` | `VOpacity.disabled` (0.4) |
| `radius-card` 12 / `radius-button` 8 / `radius-input` 8 / `radius-pill` / `radius-sheet` 16 / `radius-icon-box` 12; `radius-1` 4, 6 | `VRadius.card` / `button` / `input` / `pill` / `sheet` / `iconBox`; `VRadius.r4`, `VRadius.r6` |
| `font-mono` | `VTypography.monoNumeric` (14 / 20 w500) + `copyWith(fontSize: 13)` |
| Cỡ chữ `fs-xs` 12, `fs-sm` 13, `fs-md` 14, `fs-h3` 18 | `VTypography.caption`, `bodySmall`, `bodyDefault`, `headingH3` (+ `copyWith(fontWeight / height)`) |

Icon `shared/icons.js` → `VIcons` (`enum` trong `packages/c45_design_system/lib/src/foundations/icons/v_icons.dart`, tên kiểu Material — đã đối chiếu 2026-11-27): `plus`→`add`, `close`→`close`, `check`→`check`, `tune`→`tune`, `swapVert`→`swapVert`, `search`/`searchOff`→`search`, `users`→`people`, `user`→`person`, `building`→`apartment`, `lock`→`lock`, `home`→`home`, `cloudOff`→`cloudOff`, `rotate`→`refresh`, `chevronDown/Up/Left/Right`→cùng tên, `calendar`→`calendar`, `alert`→`warning`, `info`→`info`, `edit`→`edit`, `trash`→`delete`, `phone`→`phone`, `mail`→`mail`, `receipt`→`receipt`, `mapPin`→`location`, `stickyNote`→`stickyNote`, `wallet`→`accountBalanceWallet`, `tag`→`tag`, `download`→`download`, `pause`→`pause`, `power`→`power`, `ban`→`ban`, `checkCircle`→`success`, `userPlus`→`personAdd`, `userX`→`personRemove`, `star`→`star`, `plusCircle`→`addCircle`, `history`→`history`, `settings`→`settings`, `arrowRight`→`arrowRight`, `arrowDown`→`expandMore`, `error`→`error`. Icon không có trong danh sách này: grep `v_icons.dart` trước khi dùng, không đoán tên.

### Ánh xạ phần tử → Flutter

Tên màu dưới đây là trường của `context.vColors` (`VColorScheme`) hoặc hằng `VColors.*`; không dùng tên token CSS (`surfaceSuccess`, `textDanger`…) — chúng không có trong DS.

| Prototype | Flutter |
|---|---|
| `.mp-head` (tiêu đề + tổng, ô tìm + nút lọc, chip) | `PartnerListNarrowHeader`: `ColoredBox(surface)` + gạch dưới `borderDefault`; tiêu đề `headingH3` w700, tổng `caption` w600 `textSecondary` |
| `.mp-search` / `.wp-search` | `PartnerSearchField(height: 40, showSlashHint: wide)`: `TextField` viền `borderInput`, focus viền `primary` + vòng 3 `successBg` (`VTextFieldFocusRing`); giữ `Key('input_partner_search')`, nút × `Key('btn_clear_partner_search')`; gõ chờ 300 ms (như `PartnerListSearchBar` cũ) |
| `.mp-filter` / `.wp-btn` "Bộ lọc" + số | `PartnerFilterButton(count, compact: narrow)`: 44 × 40 (hẹp) / nút 40 có chữ (web); `count > 0` → viền `primary`, số trong viên 18 / 20 `primary` chữ `textInverse` |
| `.mp-chips` | `PartnerRoleChips`: `ListView` ngang, chip 32 viên, chọn → `surfaceBrand` + `borderBrand` + `textBrand` |
| `.wp-seg` | `PartnerRoleSegment`: nền `VColors.neutral200` đệm 3 khe 2, nút 34 bo 6; chọn nền `surface` + `VShadows.e1` chữ `textBrand` |
| `.mp-group` + `.mp-row` | `PartnerListGroup` (viền `borderStrong`, bo `VRadius.card`, gạch lùi 60) + `PartnerListRow` (`InkWell`, đệm 10 / 12, `Semantics(button)`) |
| `.mp-av`, `.wp-av` | `PartnerInitialsAvatar(name, size: 36 / 32, muted: inactive)`: nền `successBg` chữ `primary` / `textBrand`; muted → `VColors.neutral150` + `textSecondary` |
| `.mp-off` | `PartnerStatusPill.inactive()`: viên `warningBg` chữ `warning` caption w600 |
| `.wp-status` | `PartnerStatusDot(active)`: chấm 8 đặc `success` / vòng rỗng viền 2 `warning` + chữ `bodySmall` w600 |
| `.mp-skrow`, `.wp-skelrow` | `VSkeleton` trong `VSkeletonScope` (lần đầu); nạp thêm dùng `VSkeleton` lẻ (như cũ, tránh treo `pumpAndSettle`) |
| `.mp-empty`, `.wp-card--state` | `VEmptyState(backgroundColor: surface)` trong khung viền `borderStrong` bo `card` |
| `.mp-error` | `PartnerLoadError` (mới, 10-8o dùng lại cho PT-10): vòng 72 `dangerBg` icon 32 `danger`, `headingH3`, `bodyDefault` `textSecondary`, `VButton(label: 'Thử lại', leading: VIcons.refresh)` |
| `.mp-fab` | `VFloatingActionButton` 56 (giữ `Key('btn_create_partner')`) |
| `.wp-head` | `PartnerWebPageHeader(title, subtitle, action)`: nền `surface`, gạch dưới, đệm 20 / 32; tiêu đề 22 / 32 w700 `letterSpacing: -0.3` |
| `.wp-wrap` | thân tối đa 1120 giữa, đệm 20 / 32 / 24, khe 16 |
| `.wp-table` | `PartnerTable(columns, rows, footer, loadingRows, onNearEnd)`: hàng đầu 40 nền `VColors.neutral50` chữ `caption` w600 `textSecondary`; dòng 56 gạch `borderDefault`, hover `VColors.neutral50`, focus viền `focusRing`; ô 1 dòng `…`; `Semantics(button, label)` mỗi dòng, Enter mở |
| `.wp-active`, `.wp-achip`, `.wp-clear` | `PartnerActiveFilterRow`: chữ "N kết quả phù hợp" w600; chip 30 viền `borderBrand` nền `surfaceBrand` + nút × 24; "Xóa lọc" `textBrand` |
| `.wd-menu`, `.wd-mi` | `PartnerMenu` (`MenuAnchor`): hộp `surface` viền `borderDefault` bo `VRadius.r12` bóng `VShadows.e3`, đệm 6, rộng 340 (sort 240); mục đệm 10 / 12 (sort 8 / 12) icon 20 `textSecondary`, tiêu đề w600, phụ `caption`; `danger` → `danger`, hover `dangerBg`; `checked` → ✓ `primary` + chữ `textBrand` |
| `.t3-dialog` | `showPartnerDialog(maxWidth)`: `Dialog` nền `surface` bo `VRadius.sheet` bóng `VShadows.e4`, cao tối đa 85% cửa sổ, Esc đóng |
| `.wpf-*` | `PartnerFilterDialog` (web): đầu 20 / 64 / 16 / 24 + "N đang chọn"; nhóm đệm 0 / 24 / 20, tiêu đề 13 w600; chip 36 (✓ 16); chân dính gạch trên "Đặt lại" \| "Áp dụng"; nút Đóng 48 góc (8, 8) |
| `.mf-*` | `PartnerFilterSheet` (iPhone): đầu "Bộ lọc KH & NCC" + "Đặt lại"; nhóm gạch trên, tiêu đề 14 w600; chân "Áp dụng" đầy ngang |
| `.wpc-*`, `.mc-*` | `PartnerCreateTypeDialog` (web) / `PartnerCreateTypeSheet` (iPhone) |
| `.mp-noperm` | `PartnerNoPermissionView` nhánh hẹp |

## Bảng "Đang làm gì"

| Thứ bị thay | Đang làm gì | Sau khi sửa | Test giữ hành vi |
|---|---|---|---|
| `PartnerAreaShell` + `VListDetailLayout` | ≥ 840 hai cột, dòng đánh dấu chọn | Một trang (**đổi có chủ đích**) | `partner_4w_wide_layout_test` viết lại ở Task 3 |
| Router `/partner` | Rộng: ô "Chọn một KH & NCC…"; hẹp: danh sách | Luôn danh sách | Task 3 |
| Danh sách | Tìm chờ 300 ms, chip vai trò, bộ lọc, sắp xếp, cuộn nạp thêm (20), 5 trạng thái, kéo làm mới | Nguyên (web không kéo làm mới) | có sẵn `partner_list_cubit_test` (cubit không đổi API); T0 |
| | `canCreate == false` → không có nút thêm / "Thêm KH & NCC" ở khối trống | Nguyên | T0 |
| | Từ hồ sơ quay về → danh sách không tải lại (hồ sơ báo `onMutated`) | Nguyên | có sẵn W1, `R1-2` |
| Tạo | Sheet chọn loại → `/partner/new` → về tải lại → mở hồ sơ `?created=1` | Nguyên; web qua hộp "Tiếp tục" | có sẵn `partner_list_page_test` 3 ca, W4 |
| Không quyền | Shell trả màn chặn cho `/partner` và `/partner/:id`, không gọi RPC | Nguyên | có sẵn W2 |
| Bộ lọc | Trả `Map`; "Đặt lại" xoá hết; chip "Tùy chọn" không làm gì | `PartnerFilterSelection`; bỏ "Tùy chọn" (**đổi có chủ đích**) | `partner_filter_bottom_sheet_test` → `partner_filter_sheet_test` Task 4 |
| | Trang áp kết quả bằng `applyFilters(... clearRole/clearType/clearStatus/clearUpdatedTime: <giá trị> == null)` (vì `applyFilters` dùng `??`) | `applySelection(sel)` truyền đủ 4 cờ `clearX` theo `sel` | Task 1 `applySelection sends all four filters` + ca bỏ một lọc |
| `clearFilters()` | Xoá 4 lọc **và** đặt lại `sortOption = updatedAtDesc` | Giữ `sortOption` (**đổi có chủ đích**, Q5) | Task 1 `clearFilters keeps sort` |
| `removeFilter(String)` | Nhận `'partnerType' \| 'roleFilter' \| 'status' \| 'updatedTime'` | Nguyên; khoá của `partnerActiveFilterChips` dùng đúng 4 chuỗi này | Task 1 `active chips labels` (kiểm cả khoá) |
| `PartnerListHeaderRow` | "N kết quả phù hợp" khi `query != null` hoặc có bất kỳ lọc nào (gồm thời gian); không thì "Danh sách đối tác"; `total` = 0 khi chưa `Loaded` | `partnerListHeaderLabel` (Task 1), cùng điều kiện | Task 1 `header label` |
| `PartnerListBody` | Lần đầu / làm mới: 8 dòng xương trong `VSkeletonScope`; lỗi: `VEmptyState` danger, **không** hiện câu lỗi, "Thử lại" → `fetchPartners(isRefresh: true)`; rỗng có từ khoá → "Xóa từ khóa" → `searchByKeyword('')`; rỗng không từ khoá → "Chưa có KH & NCC" (+ nút khi `canCreate`) | Narrow / Wide giữ các nhánh; thêm nhánh `filtered` (Q4); lỗi tải iPhone theo Q11 | T0 + Task 3 |
| `_onScroll` + `fetchPartners()` | Gọi ở mọi sự kiện cuộn trong 200 px cuối; cubit không chặn khi đang `Loading` (trùng trang) | Chặn khi đang nạp; thử lại sau lỗi chỉ khi ra/vào vùng cuối (**sửa kèm**, Q21) | Task 1 `load more ignored while loading`; Task 3 |
| Nạp thêm lỗi | Emit `PartnerListError(error.toString())` → mất cả danh sách | Giữ trang cũ + toast, câu từ `userMessage()` (**đổi có chủ đích**, Q20) | Task 1, Task 3 |
| `partner_detail_page.dart` `isSplitOf` ×4 | 2 cột: ← ẩn; lỗi "Quay lại" / xoá xong → `go('/partner')`; "Xem tổ chức" → `go` | Theo Q22 (← luôn hiện; `canPop ? pop : go`; "Xem tổ chức" web `go`, hẹp `push`) | Task 3 viết lại "hồ sơ không có nút Quay lại", W6, W7, W10 |

## Review Focus

1. **Kéo cửa sổ 1280 → 700 khi đang ở hồ sơ mở bằng `go`**, rồi ←: về danh sách hẹp, không ném lỗi; làm ngược lại (mở bằng `push` ở 700 rồi kéo 1280) cũng vậy. Test ở Task 3.
2. **Mở thẳng `/partner/p-person-1` (gõ URL) ở 1280**, bấm "‹ KH & NCC" (10-8n) / nút back trình duyệt: về danh sách; ở plan này test ← của `VPageScaffold` hồ sơ hiện tại. Test ở Task 3.
3. **840 × 900 (web, không thanh bên):** bảng không tràn, cột MST ẩn, tên `…`; hàng công cụ tách 2 hàng, ô tìm rộng ≥ 200 (Q23). Test + golden 900 ở Task 3 / Task 5.
4. **Đang lọc + nạp thêm trang 2 lỗi:** danh sách trang 1 còn nguyên, toast "Không tải thêm được" **đúng một lần** dù cuộn tiếp ở cuối, bộ lọc giữ; cuộn lên rồi xuống lại thì nạp tiếp được (Q20, Q21). Test ở Task 1 và Task 3.
5. **Chữ to (textScaler 2.0) ở 320:** dòng iPhone, đầu trang, sheet lọc không tràn. Test ở Task 3, 4.
6. **Cuộn nhanh ở cuối khi đang nạp trang 2:** chỉ một lời gọi `search(page: 2)`, không trùng dòng (Q21). Test ở Task 1.

---

### Task 0: Test giữ hành vi trên code cũ

**Files:**
- Modify: `apps/erp/test/features/partner/presentation/pages/partner_list_page_test.dart`

**Interfaces:**
- Consumes: `FakePartnerRepository` (dữ liệu mẫu, ca không cần đối số), `ScriptedPartnerRepository` (`test/features/partner/support/scripted_partner_repository.dart` — ghi `invocations` kèm đối số; dùng cho ca kiểm `role` / `sort` / số lần gọi), `partner_router_harness.dart`. `FakePartnerRepository` **không** có `searchCalls` / `lastSearch`; không thêm vào fake.
- Produces: không.

- [x] **Step 1: Viết ca** ở 390 × 844 (không phụ thuộc bố cục, chỉ tìm theo chữ / `Key`):

```dart
testWidgets('T0: no create permission hides FAB and empty-state add', …)  // find.byKey(Key('btn_create_partner')) findsNothing; 'Thêm KH & NCC' findsNothing
testWidgets('T0: typing searches once after 300 ms', …)                    // repo.callsOf('search').length tăng 1 sau pump(300ms)
testWidgets('T0: role chip Khách hàng filters by customer', …)             // repo.callsOf('search').last.args['role'] == PartnerRoleType.customer
testWidgets('T0: sort Tên A-Z sends display_name_asc', …)                  // repo.callsOf('search').last.args['sort'] == 'display_name_asc'
testWidgets('T0: no-result shows Xóa từ khóa and clears query', …)
```

- [x] **Step 2: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/partner/presentation/pages/partner_list_page_test.dart`

### Task 1: Logic danh sách

**Files:**
- Modify: `apps/erp/lib/features/partner/logic/partner_list_state.dart`, `logic/partner_list_cubit.dart`
- Create: `apps/erp/lib/features/partner/logic/partner_list_view.dart`
- Test: `apps/erp/test/features/partner/logic/partner_list_cubit_test.dart`, Create `apps/erp/test/features/partner/logic/partner_list_view_test.dart`

**Interfaces:**
- Produces:

```dart
// partner_list_state.dart
extension PartnerListStateX on PartnerListState {
  int get activeFilterCount;          // Q3
  bool get hasQuery;                  // query != null && query!.isNotEmpty
  bool get isFiltered;                // activeFilterCount > 0
}
class PartnerFilterSelection extends Equatable {
  const PartnerFilterSelection({this.role, this.partnerType, this.status, this.updatedTime});
  final PartnerRoleFilter? role; final PartnerType? partnerType; final PartnerStatus? status; final PartnerUpdatedTimeFilter? updatedTime;
  int get count;
  factory PartnerFilterSelection.of(PartnerListState s);
}
// partner_list_view.dart (hàm thuần, đối chiếu list.js)
enum PartnerListEmptyKind { empty, noResult, filtered }
PartnerListEmptyKind partnerListEmptyKind({required bool hasQuery, required bool isFiltered}); // Q4
String partnerListHeaderLabel(PartnerListState s, int total); // 'Danh sách đối tác' | '$total kết quả phù hợp' (list.js:32)
String partnerRoleLabel(List<PartnerRoleType> roles);         // list.js:19-24
String partnerItemSubtitle(PartnerListItemDto item);          // 'Cá nhân · Khách hàng'
String partnerItemMeta(PartnerListItemDto item);              // 'SĐT · MST <mst>' bỏ phần trống (list-mobile.js:31)
String partnerInitials(String name);                          // Q16
List<(String key, String label)> partnerActiveFilterChips(PartnerListState s); // thứ tự role, type, status, updated (list-web.js:50);
    // key = đúng chuỗi removeFilter nhận: 'roleFilter' | 'partnerType' | 'status' | 'updatedTime'
// PartnerListCubit:
//   void applySelection(PartnerFilterSelection sel); // gọi applyFilters với đủ 4 cờ clearRole/clearType/clearStatus/clearUpdatedTime = (giá trị == null)
//   clearFilters() giữ sortOption (Q5); void clearLoadMoreFailure() (Q20)
//   fetchPartners() không isRefresh: return sớm khi state is PartnerListLoading (Q21)
//   catch: nạp thêm (không isRefresh, đã có items) → emit _lastLoaded.copyWith(loadMoreFailed: true, loadMoreMessage: userMessage); còn lại → PartnerListError(userMessage) (Q20)
//   userMessage = error is AppException ? error.userMessage() : câu chung của core/errors (không error.toString())
// PartnerListLoaded: thêm bool loadMoreFailed (mặc định false), String? loadMoreMessage (vào props)
```

- [x] **Step 1: Viết test**

```dart
test('activeFilterCount counts role from quick chip', …)                  // roleFilter customer → 1
test('empty kind: query → noResult; filters only → filtered; none → empty', …)
test('header label', …)                                                    // không lọc → 'Danh sách đối tác'; query '' (đã gõ rồi xoá) → 'Danh sách đối tác'; lọc → '3 kết quả phù hợp'
test('meta joins phone and tax code', …)                                   // '0912 345 678 · MST 0312345678'; chỉ MST → 'MST 0312345678'; không có → ''
test('initials', …)                                                        // 'Công ty TNHH Thú y An Phát' → 'CP'; 'Mai' → 'M'; '' → '?'; 'đại lý minh tâm' → 'ĐT'
test('active chips labels and keys', …)                                    // labels ['Khách hàng', 'Tổ chức', 'Đang hoạt động', '7 ngày gần đây']; keys ['roleFilter', 'partnerType', 'status', 'updatedTime']; removeFilter(key) bỏ đúng lọc đó
test('clearFilters keeps sort', …)                                         // sort nameAsc → sau clearFilters vẫn nameAsc, gọi search 'display_name_asc'
test('applySelection sends all four filters', …)
test('applySelection with a null group clears that filter', …)             // đang status active → applySelection(status: null) → args['status'] == null
test('load more ignored while loading', …)                                 // ScriptedPartnerRepository giữ Future trang 2; gọi fetchPartners() 3 lần → callsOf('search') có 1 lời gọi page 2
test('load more failure keeps page one and flags loadMoreFailed', …)      // trang 2 ném AppException → state is PartnerListLoaded, items.length == 20, total giữ, loadMoreFailed, loadMoreMessage == userMessage()
test('first load failure uses userMessage, not toString', …)
test('after clearLoadMoreFailure scrolling loads page two again', …)       // _nextPage không đổi → gọi lại page 2
```

- [x] **Step 2: Chạy → FAIL** — `cd apps/erp && flutter test test/features/partner/logic/partner_list_cubit_test.dart test/features/partner/logic/partner_list_view_test.dart`
- [x] **Step 3: Cài đặt** Q3, Q4, Q5, Q15, Q16, Q20, Q21 (phần cubit). `partnerListHeaderLabel` dùng `hasQuery || isFiltered` (hành vi `PartnerListHeaderRow` cũ — đọc lại file trước khi xoá).
- [x] **Step 4: Chạy → PASS** (lệnh Step 2)

### Task 2: Thành phần web dùng chung

**Files:**
- Create: `apps/erp/lib/features/partner/presentation/shared/{partner_menu,partner_dialog,partner_table,partner_avatar,partner_status,partner_web_page_header,partner_load_error,partner_search_field,partner_list_group}.dart`
- Test: Create `apps/erp/test/features/partner/presentation/shared/partner_shared_widgets_test.dart`

**Interfaces:**
- Produces (10-8m…o dùng):

```dart
// partner_menu.dart
class PartnerMenuItem { const PartnerMenuItem({required this.label, this.subtitle, this.icon, this.danger = false, this.checked, required this.onSelected, this.key}); } // checked != null → cột ✓ (sort)
class PartnerMenuDivider {} // gạch 6 / 8
class PartnerMenu extends StatelessWidget {
  const PartnerMenu({super.key, required List<Object> entries, required Widget Function(BuildContext, MenuController) anchorBuilder, double width = 340, bool alignEnd = true, String? semanticLabel});
}
// partner_dialog.dart
Future<T?> showPartnerDialog<T>({required BuildContext context, required WidgetBuilder builder, double maxWidth = 480, bool barrierDismissible = true});
class PartnerDialogCloseButton extends StatelessWidget { const PartnerDialogCloseButton({super.key, double size = 40}); } // pop(null), tooltip / semantics 'Đóng'
// partner_table.dart
class PartnerTableColumn { const PartnerTableColumn(this.label, {this.width, this.hideBelow}); } // width null = giãn; hideBelow: ẩn khi bảng hẹp hơn
class PartnerTableRow { const PartnerTableRow({required this.cells, required this.onTap, required this.semanticLabel, this.muted = false, this.key}); }
class PartnerTable extends StatelessWidget {
  const PartnerTable({super.key, required List<PartnerTableColumn> columns, required List<PartnerTableRow> rows, Widget? footer, int loadingRows = 0, int trailingSkeletonRows = 0, ScrollController? controller, String? semanticLabel});
}
// partner_avatar.dart
class PartnerInitialsAvatar extends StatelessWidget { const PartnerInitialsAvatar({super.key, required String name, double size = 36, bool muted = false}); }
// partner_status.dart
class PartnerStatusDot extends StatelessWidget { const PartnerStatusDot({super.key, required bool active}); }   // 'Đang hoạt động' / 'Ngừng hoạt động'
class PartnerStatusPill extends StatelessWidget { const PartnerStatusPill({super.key, required String label, PartnerPillTone tone = PartnerPillTone.warning}); }
enum PartnerPillTone { success, warning, danger, neutral }
// partner_web_page_header.dart
class PartnerWebPageHeader extends StatelessWidget { const PartnerWebPageHeader({super.key, required String title, String? subtitle, Widget? action}); }
// partner_load_error.dart
class PartnerLoadError extends StatelessWidget { const PartnerLoadError({super.key, String? title, required String message, VoidCallback? onRetry}); } // title null = chỉ câu (PT-10, 10-8o); onRetry null = không nút
// partner_search_field.dart
class PartnerSearchField extends StatefulWidget {
  const PartnerSearchField({super.key, required String hint, required ValueChanged<String> onChanged, String initial = '', bool showSlashHint = false,
    Duration debounce = const Duration(milliseconds: 300), Key? fieldKey, Key? clearKey, bool enabled = true, double height = 40});
} // × xoá chữ + gọi onChanged('') ngay; Esc xoá chữ; showSlashHint: nhãn "/" khi trống và phím "/" ngoài ô thì focus (Q17)
// partner_list_group.dart (10-8o dùng cho PT-08, PT-10)
class PartnerListGroup extends StatelessWidget { const PartnerListGroup({super.key, required List<Widget> children, double dividerIndent = 60}); }
class PartnerListRow extends StatelessWidget {
  const PartnerListRow({super.key, required Widget leading, required Widget content, Widget? trailing, required VoidCallback? onTap, String? semanticLabel, bool selected = false, bool muted = false});
} // selected → nền surfaceBrand; đệm 10 / 12; leading canh trên lệch 2
```

- [x] **Step 1: Viết test**

```dart
testWidgets('menu opens below anchor, Esc closes, item runs callback once', …)
testWidgets('menu danger item uses textDanger; checked item shows check', …)
testWidgets('dialog closes on Esc and on Đóng; max width respected at 1280', …) // getSize(Dialog child).width == 520 khi maxWidth 520
testWidgets('table: header row, rows open on tap and Enter, one semantics node each', …)
testWidgets('table: hideBelow hides the column when narrower', …)      // 776 → không có 'Mã số thuế'; 1054 → có
testWidgets('table: loadingRows shows skeletons, no data rows', …)
testWidgets('initials avatar muted colors', …)
testWidgets('status dot labels', …)
testWidgets('load error hides retry when onRetry is null; no title when null', …)
testWidgets('search field debounces 300 ms, clear calls onChanged immediately, Esc clears', …)
testWidgets('list group draws dividers indented 60 between rows only', …)
```

- [x] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation/shared`
- [x] **Step 3: Cài đặt** theo bảng ánh xạ. `PartnerMenu` dùng `MenuAnchor` + `MenuStyle` (nền / viền / bóng như `.wd-menu`), mục là `MenuItemButton` vẽ lại (không dùng chữ Material). `PartnerTable` cuộn dọc trong thân (hàng đầu đứng yên), `onNearEnd` do trang tự nghe `controller`.
- [x] **Step 4: Chạy → PASS** (lệnh Step 2)

### Task 3: Khu KH & NCC + Danh sách (PT-01) + không quyền

**Files:**
- Create: `apps/erp/lib/features/partner/presentation/widgets/list/{partner_list_narrow,partner_list_wide,partner_filter_button,partner_role_chips,partner_role_segment,partner_active_filter_row,partner_list_empty}.dart`
- Modify: `presentation/partner_area_shell.dart`, `pages/partner_list_page.dart`, `pages/partner_detail_page.dart` (Q22: 4 chỗ `isSplitOf` dòng 81, 225, 261, 304), `widgets/partner_no_permission_view.dart`, `apps/erp/lib/features/partner/presentation.dart` (gỡ export file xoá ở Q19), `apps/erp/lib/core/router/app_router.dart:566-600`
- Trước khi code (Q23): sửa `specs/themes/theme-03/03.design/prototype/html/styles/list-web.css` cho hàng công cụ 2 hàng khi thân < 1000, chụp `list__loaded`, `list__filtered` ở 900 × 900 vào `img/10-8l/proto-<ca>-900.png`
- Test cũ trong `partner_4w_wide_layout_test`: **giữ** W1, W2 (×2), W4, W5 (×2), W6, W7, R1-1, R1-2 (×2) — bỏ phần "cột phải / dòng chọn"; **viết lại** "hồ sơ không có nút Quay lại" → "hồ sơ có ←, ← về danh sách" và W10 theo Q22; "1280: sheet lọc là VSheetDialog" → "1280: hộp lọc `showPartnerDialog`, Esc đóng"; **bỏ** "đổi hồ sơ A sang B (ValueKey)" và "ô phải trống với chuỗi Q4" (không còn 2 cột)
- Delete (Q19): `widgets/{partner_list_item_tile,partner_list_item_skeleton_tile,partner_list_search_bar,partner_list_quick_filters,partner_list_header_row,partner_list_body,partner_active_filters}.dart` + test riêng của chúng (grep `test/features/partner`)
- Test: `test/features/partner/presentation/pages/partner_list_page_test.dart`, `test/features/partner/presentation/partner_4w_wide_layout_test.dart` (đổi tên `partner_wide_layout_test.dart`), `partner_4w_behavior_preservation_test.dart`

**Interfaces:**
- Consumes: Task 1 (`activeFilterCount`, `partnerListEmptyKind`, …), Task 2 (`PartnerSearchField`, `PartnerListGroup`, `PartnerListRow`, `PartnerTable`, `PartnerMenu`, `PartnerInitialsAvatar`, `PartnerStatusDot/Pill`, `PartnerWebPageHeader`, `PartnerLoadError`), `isWideLayout`.
- Produces:

```dart
class PartnerAreaShell extends StatelessWidget { const PartnerAreaShell({super.key, required Widget child, PartnerRepository? repository, PartnerListCubit? cubit}); }
class PartnerListPage extends StatefulWidget { const PartnerListPage({super.key, PartnerListCubit? cubit}); } // bỏ selectedId
// Narrow / Wide nhận state + callback, không đọc GetIt:
class PartnerListNarrow extends StatelessWidget {
  const PartnerListNarrow({super.key, required PartnerListState state, required int total, required bool canCreate, required ScrollController scrollController,
    required ValueChanged<String> onSearch, required VoidCallback onOpenFilter, required ValueChanged<PartnerRoleFilter?> onRole, required VoidCallback onOpenSort,
    required ValueChanged<String> onOpen, required VoidCallback onCreate, required VoidCallback onRetry, required VoidCallback onClearQuery, required VoidCallback onClearFilters, required Future<void> Function() onRefresh});
}
class PartnerListWide extends StatelessWidget { /* như Narrow, bỏ onRefresh / onOpenSort; thêm required ValueChanged<PartnerSortOption> onSort, required ValueChanged<String> onRemoveFilter */ }
```

- [x] **Step 1: Viết test** (ca W cũ viết lại theo bố cục mới)

```dart
// partner_list_page_test.dart
testWidgets('390: compact contacts list rows: initials, name, dd/MM, subtitle, meta; inactive pill only', …) // 'CP', '21/11', 'Tổ chức · KH & NCC', '0283 812 4567 · MST 0312345678'; 'Đang hoạt động' findsNothing
testWidgets('390: filter button shows count and brand border', …)
testWidgets('390: load error dims tools and retries', …)                 // IgnorePointer trên ô tìm; 'Thử lại' gọi search
testWidgets('390 and 1280: filtered empty shows Xóa lọc and clears', …) // Q4
testWidgets('1280: table with six headers, FAB absent, header add button', …) // 'Thêm KH & NCC' là VButton ở đầu trang
testWidgets('1280: active filter chips remove one filter and Xóa lọc clears all', …)
testWidgets('1280: sort menu applies on select and shows check', …)
testWidgets('1280: footer counts and loads more near the end', …)
testWidgets('840x900: tax code column hidden, no overflow', …)
testWidgets('840x900: toolbar wraps to two rows, search at least 200 wide', …) // Q23: getSize(Key('input_partner_search')).width >= 200; PartnerRoleSegment nằm dưới ô tìm
testWidgets('1280: toolbar stays one row', …)                                    // Q23: ô tìm và PartnerRoleSegment cùng dy
testWidgets('load more failure shows a toast and keeps rows (390 and 1280)', …)
testWidgets('load more failure: toast once while staying at the end; leave and re-enter retries', …) // Q21
testWidgets('390: no permission shows Về Trang chủ and goes home', …)
testWidgets('320 at text scale 2.0 does not overflow', …)
// partner_wide_layout_test.dart (thay partner_4w_wide_layout_test)
testWidgets('1280 /partner: full-width table, no VListDetailLayout', …)
testWidgets('1280: tapping a row goes to /partner/:id (full page), back returns to the list', …)
testWidgets('1280: deep link /partner/p-person-1 then back goes to the list', …)
testWidgets('resize 1280 → 700 in detail then back works; and 700 → 1280', …)
testWidgets('W1: list searches once; detail and back keep 1 call', …)     // giữ
testWidgets('W2: no partner.view blocks list and detail, no RPC', …)     // giữ
testWidgets('W4: create opens new profile with created toast', …)       // web qua hộp "Tiếp tục"
testWidgets('W5/W6/W7 still refresh the list via onMutated', …)          // giữ kịch bản, bỏ phần "cột phải"
testWidgets('1280 detail shows ← and it returns to the list', …)        // Q22 (thay "hồ sơ không có nút Quay lại")
testWidgets('1280: Xem tổ chức uses go (URL /partner/<org>); 390 uses push', …) // Q22
testWidgets('1280: delete from detail returns to /partner', …)          // Q22, cả khi mở bằng deep link (không pop được → go)
testWidgets('R1-1 / R1-2 kept', …)                                       // giữ nguyên kịch bản cũ
```

- [x] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation/pages/partner_list_page_test.dart test/features/partner/presentation/partner_wide_layout_test.dart test/features/partner/presentation/partner_4w_behavior_preservation_test.dart`
- [x] **Step 3: Cài đặt** Q1, Q2, Q6, Q10–Q18, Q21 (phần trang: cờ `_loadMoreArmed`), Q22, Q23. Router: `ShellRoute.builder` bỏ `selectedId`; `GoRoute('/partner').builder` chỉ còn `PartnerListPage(cubit: context.read<PartnerListCubit>())`. `partner_4w_*` test: phần "cột phải / dòng đánh dấu chọn / hồ sơ không có ←" bỏ hoặc viết lại theo trang toàn màn.
- [x] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/logic`

### Task 4: Bộ lọc, sắp xếp, thêm mới (PT-02, PT-03)

**Files:**
- Create: `widgets/list/{partner_filter_sheet,partner_filter_dialog,partner_create_type_sheet,partner_create_type_dialog}.dart`
- Modify: `pages/partner_list_page.dart` (`_openFilter`, `_openSort`, `_openCreateFlow`), `widgets/partner_sort_bottom_sheet.dart` (không đổi bố cục; chỉ nhận lại state)
- Delete: `widgets/{partner_filter_bottom_sheet,partner_create_action_sheet}.dart`
- Test: `test/features/partner/presentation_module/widgets/partner_filter_bottom_sheet_test.dart` → `partner_filter_sheet_test.dart`; `partner_create_action_sheet_test.dart` → `partner_create_type_test.dart`

**Interfaces:**
- Consumes: `PartnerFilterSelection`, `showPartnerDialog`, `PartnerDialogCloseButton`.
- Produces:

```dart
Future<PartnerFilterSelection?> showPartnerFilter(BuildContext context, PartnerFilterSelection initial); // hẹp: showVAdaptiveSheet(PartnerFilterSheet); rộng: showPartnerDialog(maxWidth: 520, PartnerFilterDialog)
Future<PartnerType?> showPartnerCreateType(BuildContext context);                                     // hẹp: sheet chạm là đi; rộng: hộp radio + "Tiếp tục"
```

- [x] **Step 1: Viết test**

```dart
testWidgets('each group has Tất cả and selection shows a check', …)             // 4 'Tất cả'; chip chọn có Icon(VIcons.check)
testWidgets('no Tùy chọn chip', …)                                               // find.text('Tùy chọn') findsNothing
testWidgets('Đặt lại clears all; Áp dụng returns the selection', …)
testWidgets('1280: filter dialog shows N đang chọn and one close button', …)    // '4 đang chọn'; find.byTooltip('Đóng') findsOneWidget
testWidgets('390: create type sheet rows pop person / organization', …)         // Key('partner_create_person'), Key('partner_create_organization')
testWidgets('1280: create type dialog defaults to person, Tiếp tục returns it, Hủy returns null', …)
testWidgets('1280: arrow keys move the create type selection', …)
testWidgets('320 at text scale 2.0 filter sheet does not overflow', …)
```

- [x] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation_module/widgets/partner_filter_sheet_test.dart test/features/partner/presentation_module/widgets/partner_create_type_test.dart`
- [x] **Step 3: Cài đặt** Q7, Q8, Q9. Giữ `Key('partner_updated_time_filters')` trên nhóm "Thời gian cập nhật".
- [x] **Step 4: Chạy → PASS** (lệnh Step 2) và lệnh Step 2 của Task 3

### Task 5: Golden + đối chiếu ảnh + dọn

**Files:**
- Create: `apps/erp/test/features/partner/presentation/partner_list_golden_test.dart`
- Modify: `docs/refactor/PLAN.md` (dòng Theme 3 ở bảng 10-8), `specs/themes/theme-03/03.design/prototype/html/README.md` (điểm 5, 12: "đã sửa 10-8l")

**Interfaces:**
- Consumes: dữ liệu `specs/themes/theme-03/03.design/prototype/html/app/data.js` (`PARTNERS`, `TOTAL = 48`) và `list-web.js:12-18` (`EXTRA`) chép thành `PartnerListItemDto` trong test; giờ ảnh 23/11/2026.

- [x] **Step 1: Golden** theo khuôn `test/features/iam/presentation_module/users_golden_test.dart` (`RepaintBoundary` ở `MaterialApp.builder`, `loadInterFont`, ghi `${repoRoot()}/docs/refactor/plans/P10/img/10-8l/flutter-<ca>-<rộng>.png`), không khung: mọi ca ở mục Ảnh × 390 / 1280, cộng 2 ca 900 × 900 (`list__loaded`, `list__filtered`); thêm một ca có `StoreShell` thật 1280 (thanh bên 84).
- [x] **Step 2: Chạy** — `flutter test test/features/partner/presentation/partner_list_golden_test.dart --update-goldens`
- [x] **Step 3: So từng cặp ảnh**, sửa lệch > 2 px; lệch chấp nhận ghi ở mục Kết quả (font icon trong golden, Lucide ↔ `VIcons`).
- [x] **Step 4: Kiểm toàn phạm vi**

Run: `cd apps/erp && flutter test test/features/partner && dart analyze lib test && dart run tool/check_feature_imports.dart`
Expected: PASS; không info / warning mới ở `features/partner`; không vi phạm import mới.

- [x] **Step 5: PLAN.md** — dòng "Theme 3 (TH-03)" bảng 10-8: cột "Refactor lại UI" ✅ 2026-11-27, cột "Plan chuyển Flutter" ghi 10-8l…o.

## Kiểm tay (người dùng)

- [ ] iPhone: tìm, chip, bộ lọc (từng nhóm, Đặt lại), sắp xếp, cuộn nạp thêm, kéo làm mới, lọc ra rỗng → "Xóa lọc", tạo cá nhân / tổ chức, không quyền → "Về Trang chủ".
- [ ] Web 1280 và 900: phím "/", Tab qua bảng + Enter, chip đang áp ×, "Xóa lọc", menu sắp xếp (Esc), hộp lọc, hộp thêm mới (mũi tên + Enter), mở hồ sơ rồi ← trình duyệt.
- [ ] CHECKLIST PT-01, PT-02, PT-03 cột "Mới".

## Kết quả

- Hoàn thành Task 0–5 (2026-11-28):
  - Logic (`partner_list_state.dart`, `partner_list_cubit.dart`, `partner_list_view.dart`): `activeFilterCount`, `PartnerFilterSelection`, `clearFilters()` giữ `sortOption`, chặn gọi trùng khi đang tải, lỗi nạp thêm giữ trang cũ + cờ `loadMoreFailed` + `userMessage()`.
  - Thành phần dùng chung (`presentation/shared/`): `PartnerMenu`, `showPartnerDialog` + `PartnerDialogCloseButton`, `PartnerTable`, `PartnerInitialsAvatar`, `PartnerStatusDot` / `PartnerStatusPill`, `PartnerWebPageHeader`, `PartnerLoadError`, `PartnerSearchField`, `PartnerListGroup` / `PartnerListRow`.
  - Khu KH & NCC & PT-01/02/03: bỏ `VListDetailLayout` trong `PartnerAreaShell` và `app_router.dart`; sửa 4 chỗ `isSplitOf` trong `partner_detail_page.dart`; hoàn thiện `PartnerListNarrow`, `PartnerListWide` (gồm Q12 ẩn cột MST < 900 và Q23 tách 2 hàng < 1000), `PartnerNoPermissionView`, `PartnerFilterSheet` / `PartnerFilterDialog` (bỏ "Tùy chọn", thêm "Tất cả"), `PartnerCreateTypeSheet` / `PartnerCreateTypeDialog`.
  - Đã chụp prototype 900×900 (`proto-list__loaded-900.png`, `proto-list__filtered-900.png`) và 39 ảnh golden Flutter (`flutter-*-{390,900,1280}.png`). Lệch chấp nhận: icon `VIcons` (Material) so với Lucide trên prototype.
  - Kiểm thử: `flutter test test/features/partner` (406/406 passed), `dart analyze lib/features/partner test/features/partner` (0 lỗi), `dart run tool/check_feature_imports.dart` (không thêm vi phạm mới).

## Review

Review 2026-11-28 (Claude). Chạy lại: `flutter test test/features/partner` 406/406 xanh; `dart analyze lib test` không có info / warning mới ở `features/partner`; `check_feature_imports` không thêm vi phạm (các dòng partner R1/R2 đã có từ trước). Logic Task 1 (Q3, Q5, Q20, Q21), shell + router (Q1, Q2), hồ sơ (Q22), bỏ "Tùy chọn" (Q7), không quyền (Q10) và bố cục 390 / 900 khớp plan. **Chưa đạt — cần sửa:**

| # | Mức | Lỗi | Sửa |
|---|---|---|---|
| R1 | Cao | Phím "/" cướp focus khỏi ô nhập khác. `partner_search_field.dart` `_handleGlobalKey` kiểm `primaryFocus?.context?.widget is EditableText` — luôn sai vì widget đó là `Focus` (đã thử bằng test tạm: gõ "/" trong `TextField` khác → focus nhảy sang ô tìm). Hồ sơ `:partnerId` là route con của `/partner`, form `/partner/new` được `push` → trang danh sách vẫn mounted bên dưới. Trên web gõ "12/3" ở ô địa chỉ form tạo, hoặc bấm "/" ở hồ sơ, focus nhảy về ô tìm bị che | Chỉ xử lý khi `ModalRoute.of(context)?.isCurrent == true` **và** không có ô nhập đang focus (`primaryFocus?.context?.findAncestorWidgetOfExactType<EditableText>() == null` hoặc kiểm `widget is EditableText` trên ancestor). Thêm test: gõ "/" trong `TextField` khác không đổi focus; trang bị route khác che thì không bắt phím |
| R2 | Cao | Web ≥ 1000: ô tìm bị bóp còn ~180 px (prototype ~310), nút sắp xếp bị cắt "Cập nhật gần …" (thấy ở `flutter-list__loaded-1280.png`, `list__filtered-1280`). `_WideToolbar` dùng `Flexible(search)` + `Spacer()` + `Flexible(sortMenu)` nên phần dư chia đều 3 phần. Test "1280: toolbar stays one row" chỉ kiểm cùng `dy` nên không bắt | Theo `list-web.css:31` (`.wp-search { flex: 0 1 340px }`, sort không co): sort bỏ `Flexible`; ô tìm rộng 340 rồi mới co (vd. `LayoutBuilder` tính phần còn lại, `clamp(200, 340)`), `Spacer` nhận phần dư. Thêm vào test: `getSize(input_partner_search).width >= 300` ở 1280 và chữ sắp xếp không bị cắt |
| R3 | Trung bình | Viên số trên nút "Bộ lọc" (web) và nhãn `/` trong ô tìm bị kéo cao hết chiều cao nút (ảnh 1280: viên "3" cao ~38). `Container(alignment: …)` giãn theo ràng buộc cha | Bỏ `alignment` khỏi `Container` (bọc `Center` bên trong) hoặc đặt `height: 20`; kiểm `getSize` viên số == 20 |
| R4 | Trung bình | `PartnerCreateTypeDialog` bắt phím qua `HardwareKeyboard` toàn cục: Enter luôn là "Tiếp tục" kể cả khi Tab đang ở "Hủy" / "Đóng"; mũi tên bị nuốt toàn app khi hộp mở. Handler chỉ gỡ ở `dispose` (sau hiệu ứng đóng) → Enter lần hai trong lúc đóng gọi `Navigator.pop` lần nữa, có thể pop route bên dưới (chưa thử, suy từ code) | Dùng `Focus(autofocus: true, onKeyEvent: …)` / `Shortcuts` trong hộp, hoặc `RadioGroup` + phím mặc định; Enter chỉ xác nhận khi focus không ở nút khác; chặn khi `!ModalRoute.of(context)!.isCurrent` |
| R5 | Trung bình | Task 5 chưa đạt: golden không dùng dữ liệu prototype (`data.js` 48 + `EXTRA`). `flutter-list__loaded-*` trùng hệt `flutter-list__end-*` (md5 giống) — 7 dòng, "7 đối tác", "Đã ở cuối danh sách" thay vì "48 đối tác", "Đang hiện 12 / 48", "Cuộn xuống để tải thêm". Font mono không nạp → SĐT / MST / ngày thành khối đen, không so được cột; ca `filter__filter-selected` nền chỉ có lọc vai trò mà hộp "4 đang chọn". Lệch R2, R3 lẽ ra lộ ra ở bước "so từng cặp ảnh" | Dựng state golden từ dữ liệu prototype (total 48, 12 dòng, `hasReachedMax: false` cho `loaded`); nạp font mono cho golden hoặc ghi rõ lệch chấp nhận; nền ca `filter-selected` khớp 4 lọc; chụp lại và so từng cặp |
| R6 | Thấp | Toast nạp thêm lỗi lặp chữ: tiêu đề "Không tải thêm được", nội dung "Không tải thêm được: <câu lỗi>" | Q20: nội dung = câu lỗi (`detail`) |
| R7 | Thấp | Đầu trang "N đối tác" và "N kết quả phù hợp" nháy về 0 mỗi lần tìm / lọc / sắp xếp (`headerTotal = isFirstLoad ? 0 : total`, `isFirstLoad` gồm cả làm mới) → `_lastTotal` trong trang chỉ còn tác dụng lúc nạp thêm / lỗi. Q18 chỉ nói "lần đầu". Giống hành vi cũ nên không bắt buộc | Tuỳ chọn: chỉ 0 khi `PartnerListInitial` / chưa từng `Loaded` |
| R8 | Thấp (có sẵn) | Nạp thêm đang chạy mà người dùng tìm / lọc: kết quả trang cũ về sau vẫn `emit` (dòng cũ + trang 2 với query mới), lỗi trả về sau có thể ra màn lỗi / toast cho truy vấn cũ. Có từ trước, Q20 đổi cách biểu hiện | Ghi nhận; nếu sửa: đếm phiên (`_generation`) và bỏ kết quả của phiên cũ |
| R9 | Thủ tục | Checkbox các Task trong plan chưa tick; "Kiểm tay" chưa làm; "Kết quả" ghi `dart analyze lib/features/partner …` thay vì `dart analyze lib test` (đã chạy lại, đạt) | Tick sau khi sửa R1–R6 |

### Đã sửa sau review (2026-11-28)

| # | Kết quả | Sửa | Test |
|---|---|---|---|
| R1 | ✅ | `partner_search_field.dart`: bỏ qua "/" khi `ModalRoute` không phải route trên cùng, hoặc khi focus đang ở trong một `EditableText` khác (kiểm cả ancestor) | `partner_shared_widgets_test`: "slash focuses search; slash typed in another field keeps focus there", "slash is ignored when another route covers the search field" |
| R2 | ✅ | `partner_list_wide.dart` ≥ 1000: ô tìm + chia đoạn dùng `CustomMultiChildLayout` (`_SearchSegLayout`): đo chia đoạn trước, ô tìm = phần còn lại kẹp trong 200…340, phần dư nằm bên phải; sắp xếp không nhận phần dư, tối đa 240 (bằng menu) | `partner_list_golden_test` 1280 `list__loaded`: ô tìm == 340, nhãn sắp xếp không bị cắt (cần font Inter thật nên kiểm ở golden) |
| R3 | ✅ | Viên số "Bộ lọc" web và nhãn `/`: `height: 20` | `partner_list_page_test` "1280: toolbar stays one row" (viên số cao 20); shared test (nhãn `/` cao 20) |
| R4 | ✅ | `PartnerCreateTypeDialog`: bỏ `HardwareKeyboard`, dùng `Focus(autofocus, onKeyEvent)`; chỉ xử lý khi focus ở chính hộp và hộp còn là route trên cùng; `_confirm` cũng chặn khi đang đóng | `partner_create_type_test`: "Enter confirms once; a second Enter while closing does not pop the page", "Enter on a focused Hủy cancels instead of continuing" |
| R5 | ✅ | Golden nạp font JetBrains Mono + icon Lucide (đường dẫn gói lấy từ `.dart_tool/package_config.json`); `list__loaded` (390 / 900 / 1280), `filter__*`, `create-type`, `view-only`, `shell` dùng 20 dòng, total 48 như prototype; `filter__filter-selected` nền khớp 4 lọc. Chụp lại 39 ảnh, so các cặp 1280 / 900 / 390: khớp prototype. Lệch còn lại: prototype 1280 có thanh bên 84 (golden không khung, xem `list__shell`), prototype ghi "12 / 48", Flutter "20 / 48" (trang đủ 20 mới có trang sau) | golden |
| R6 | ❌ rút lại | `VToast` chỉ hiện `message` (`title` chỉ dùng cho trình đọc màn hình) → chữ "Không tải thêm được: …" không lặp trên màn hình. Giữ nguyên, thêm comment; test kiểm đúng câu hiển thị | `partner_list_page_test` "load more failure shows a toast…" |
| R7 | ✅ | Narrow / Wide dùng `total` trang truyền (lần tải gần nhất, 0 khi chưa tải xong) → không nháy về 0 khi tìm / lọc | test sẵn có |
| R8 | ✅ | `PartnerListCubit._generation`: tăng ở mỗi lần tải lại; kết quả / lỗi của phiên cũ bị bỏ | `partner_list_cubit_test` nhóm "stale responses (R8)" (2 ca) |
| R9 | ✅ | Tick Step các Task; "Kiểm tay" để người dùng | — |

Kiểm sau khi sửa: `flutter test test/features/partner` 412/412 xanh; `dart analyze lib test` 236 issue như trước, không có ở `features/partner`; `check_feature_imports` không thêm vi phạm.
