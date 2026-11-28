# 10-8n Hồ sơ KH & NCC + Lịch sử thao tác — Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** PT-07 Hồ sơ (kể cả các khối Công nợ của Theme 6, Chương trình ưu đãi và Lịch sử nhập hàng của Theme 7), các thao tác hồ sơ (menu / sheet / hộp xác nhận / toast) và PT-12 Lịch sử thao tác có bố cục iPhone và web đúng prototype Theme 3; mọi mục mở sẵn.

**Architecture:** `PartnerDetailPage` giữ cubit, `PartnerStatusCubit`, điều hướng, toast; khung là `ScaffoldMessenger` riêng + `Scaffold` (bỏ `VPageScaffold`, Q19–Q20); bên trong `PartnerDetailNarrow` (← `detail-mobile.js`) / `PartnerDetailWide` (← `detail-web.js`). Khối của feature khác vẽ trong khung chung `core/widgets/profile_block/` (feature nào cũng import được); router truyền `ProfileBlockLayout` theo `isWideLayout`. Thao tác: hẹp → sheet; rộng → `PartnerMenu` / `showPartnerAlertDialog` / `showPartnerConsequenceDialog` (mới).

**Tech Stack:** Flutter 3.44.8, flutter_bloc, go_router 17.5.0, `c45_design_system` 1.10.0.

**Spec:** bản thiết kế "10-8: Theme 3 về Flutter" duyệt trong chat 2026-11-27, phần chung ở [10-8l](10-8l-nen-danh-sach-doi-tac-flutter.md#thiết-kế-đã-duyệt-phần-chung-cho-10-8lo). Nguồn hình: `app/detail-web.js`, `app/detail-mobile.js`, `app/history-web.js`, `app/history-mobile.js`, `styles/detail-web.css`, `styles/detail-mobile.css`, `styles/history-mobile.css`. **Làm sau 10-8l, 10-8m** (`PartnerMenu`, `showPartnerDialog`, `PartnerStatusDot`, `PartnerInitialsAvatar`, `PartnerNarrowBar`, `PartnerWebCrumbHeader`, `showPartnerAlertDialog`).

## Global Constraints

- Chữ, câu lỗi, RPC, route giữ nguyên, trừ Quyết định. `Key` — giữ / bỏ theo danh sách dưới (đã grep `test/` 2026-11-27):
  - **Giữ, gắn vào widget gốc của cả hai khung:** `wgt_e01_u04_fr01_01` (hồ sơ), `partner_change_history_page`.
  - **Giữ, chuyển sang widget mới:** `wgt_e02_u01_fr01_01`, `action_transform`, `action_toggle_status`, `action_delete` → `PartnerActionsSheet`; `wgt_e02_u01_fr05_01`, `deactivate_primary_contact_warning`, `deactivate_reason_input`, `deactivate_cancel`, `deactivate_confirm` → `PartnerStatusConfirmSheet(kind: deactivate)`; `wgt_e02_u01_fr03_01`, `reactivate_cancel`, `reactivate_confirm` → `PartnerStatusConfirmSheet(kind: reactivate)`; `wgt_e02_u01_fr02_01` → banner ngừng hoạt động mới (cả hai khung; `partner_status_lifecycle_e2e_test` dùng); `wgt_pt07_receivable_card` → dòng / thẻ Công nợ (cả hai khung); `partner_change_history_entry_<id>`, `partner_change_<id>_<i>` → thẻ dòng thời gian.
  - **Giữ nguyên chỗ:** mọi `Key` khác trong `partner_soft_delete_confirmation_sheet`, `partner_delete_blocked_sheet`, `partner_*_primary_contact_blocked_sheet` (kể cả `delete_blocked_close` của nút "Đóng").
  - **Bỏ (đổi có chủ đích):** `action_sheet_cancel` (Q6 bỏ "Hủy"; không test nào dùng); `soft_delete_close`, `delete_blocked_close` ở **nút × 32** của `partner_delete_blocked_sheet.dart:61` (Q10) — sửa `partner_soft_delete_confirmation_sheet_test` (đang tìm `soft_delete_close`) sang đóng bằng nút "Hủy"; `partner_detail_note_card` (không test nào dùng).
- Icon: `VIcons` là **enum** (`packages/c45_design_system/lib/src/foundations/icons/v_icons.dart`); tham số icon trong plan này đều kiểu `VIcons`, không `IconData`. Tên Lucide (`plusCircle`, `edit3`, `userPlus`, `userX`, `building2`, `trash2`, `alertTriangle`) là lớp riêng `_Lucide`, **không dùng**; đổi theo bảng icon 10-8l.
- Chỉ đổi **trình bày** của khối Theme 6 / 7; cách tải, RPC, điều hướng (`/receivable/...`, `/warehouse/receipts...`, `/warehouse/programs...`) giữ.
- Màu / chữ / icon theo bảng token ở 10-8l. Không sửa `c45_design_system`.
- Chỉ chạy test liệt kê ở từng task; **không** chạy `flutter test` toàn app.

## Quyết định

| # | Quyết định | Lý do |
|---|---|---|
| Q1 | Hồ sơ toàn trang ở cả hai khung (10-8l). Web: đầu trang đường dẫn "‹ KH & NCC / Hồ sơ KH & NCC" (`go('/partner')`), avatar 56, tên 22, "Loại · Vai trò" + `PartnerStatusDot`, dòng nhanh SĐT · email · MST; nút "Lịch sử thao tác" (viền), "Thao tác ▾" (viền, `PartnerMenu`), "Chỉnh sửa" (chính). Đối tác hệ thống chỉ có "Lịch sử thao tác". "Chỉnh sửa" (cả hai khung) tắt khi thiếu `PartnerAvailableAction.update` (như hàng nút đáy hiện nay); "Thao tác" ẩn khi `partnerDetailActionsFor(dto)` rỗng (Q6). iPhone: `PartnerNarrowBar('Hồ sơ KH & NCC', onBack)` (← luôn có; `pop`, không pop được thì `go('/partner')`) | `detail-web.js:32-43`, `detail-mobile.js:128` |
| Q2 | Mọi mục mở sẵn; bỏ `PartnerDetailExpandableCard` (**README 38**; `partner_detail_contacts_card.dart` đang dùng nó → sửa ở Task 3). Web hai cột: trái Thông tin / Hóa đơn / Địa chỉ / Ghi chú (ô trống "—"), phải Công nợ / Người liên hệ / Chương trình ưu đãi / Lịch sử nhập hàng. Có cột phải hay không **quyết định tĩnh** theo loại / vai trò, không chờ tải: có khi `!isPerson \|\| (!dto.isSystem && ((KH && customerSection != null) \|\| (NCC && supplierSections != null)))` (tổ chức luôn có thẻ Người liên hệ; điều kiện khối Theme 6 / 7 giữ như code hiện tại). Không có → một cột. Khối tự ẩn sau khi tải (Công nợ lỗi) không làm đổi số cột (tránh nhảy bố cục); cột phải trống khi đó chấp nhận. iPhone: hero → dòng nhanh → banner → Công nợ → Thông tin (ẩn dòng trống) → Người liên hệ → Hóa đơn / Địa chỉ / Ghi chú khi có dữ liệu → "Chưa có thông tin" (mục trống, "+ Thêm" mở màn sửa; đối tác hệ thống "Chưa có") → khối NCC → dòng "Lịch sử thao tác" | `detail-web.js:100-117`, `detail-mobile.js:103-119` |
| Q3 | Banner: ngừng hoạt động → `VBanner(warning)` "KH & NCC này sẽ không được chọn cho giao dịch mới."; đối tác hệ thống → `VBanner(info)`; thiếu thông tin + đang hoạt động → web `VBanner(warning, title, desc)`, iPhone hộp vàng có nút "Bổ sung" (mở màn sửa). Câu thiếu: tách đoạn tính `missingRequired` / `warningDescription` + `_joinWarningLabels` đang viết thẳng trong `build()` của `partner_detail_page.dart` thành hàm thuần `partnerMissingDescription(dto)` (`logic/partner_rules.dart`, file có sẵn; ← `missingDescription` ở `detail.js`), giữ chữ, **bỏ dấu cách cuối** (**README 43**). Nhãn thiếu của mục Hóa đơn (← `invoiceBadge`): `_invoiceBadgeLabel` đang nằm trong `partner_detail_invoice_card.dart` (sẽ xoá) → chuyển thành `partnerInvoiceBadgeLabel(dto)` công khai trong `widgets/partner_detail_formatters.dart` (giữ file; dùng `PartnerDetailFormatters` nên không đưa vào logic), giữ chữ | `detail-mobile.js:77` |
| Q4 | Hàng nút đáy iPhone: "✎ Chỉnh sửa" (viền) \| "Thao tác ˄" (chính), `SafeArea`; đối tác hệ thống không có hàng nút. Web không có hàng nút đáy (**sửa README 35**) | `detail-mobile.js:117` |
| Q5 | **Sửa lỗi 36:** toast không che hàng nút. iPhone: toast nổi trên hàng nút đáy (khe 8); web: toast góc dưới phải vùng nội dung, rộng 360, cách mép 24. Cách làm ở Q20. Sửa ca `detail__toast-*` trong prototype ở Task 1 | README 36 |
| Q6 | Thao tác hồ sơ: web `PartnerMenu` dưới "Thao tác ▾": "Chuyển thành tổ chức", "Ngừng hoạt động" / "Kích hoạt lại", gạch, "Xóa hồ sơ" đỏ, mỗi mục có dòng phụ; iPhone sheet `mda`: tiêu đề 18 + X 44, khối thường (ô icon tròn theo tone), khối "Xóa hồ sơ" đỏ riêng; không "Hủy". Điều kiện hiện mục: tách `canTransform` / `canToggleStatus` / `canDelete` đang viết trong `PartnerDetailActionSheet.build` (cùng điều kiện với `sheetActions` ở `detail.js`) thành hàm thuần `List<PartnerDetailAction> partnerDetailActionsFor(PartnerDetailDto)` (`logic/partner_rules.dart` có sẵn), dùng chung cho sheet và menu; danh sách rỗng → ẩn "Thao tác" (Q1). Enum `PartnerDetailAction { transform, toggleStatus, delete }` **giữ** tên và giá trị (test dùng `action_toggle_status`) nhưng **chuyển** từ `partner_detail_action_sheet.dart` sang `logic/partner_rules.dart` (logic không được import presentation); nhãn "Ngừng hoạt động" / "Kích hoạt lại" theo `dto.status` | `detail-web.js:20-30`, `detail-mobile.js:141-154` |
| Q7 | Ngừng hoạt động: web `showPartnerConsequenceDialog` 460: hai dòng ⊘ (vàng) / ✓ (xanh), [banner liên hệ chính có tiêu đề rỗng → vẽ câu cùng hàng icon], "+ Thêm lý do (không bắt buộc)" mở ô 3 dòng 0/200, "Hủy" \| "Ngừng hoạt động" màu cảnh báo (`VColors.yellow500`). iPhone sheet `mdc`: ô icon tròn vàng 40 + tiêu đề + X, hai dòng hệ quả, cảnh báo `mdc-warn` (**sửa README 48**), "Lý do (không bắt buộc)" + ô + 0/200, "Hủy" \| "Ngừng hoạt động" xanh chính (như đặc tả) | `detail-web.js:137-154`, `detail-mobile.js:161-171` |
| Q8 | Kích hoạt lại: web `showPartnerAlertDialog(VIcons.power, success)`; iPhone sheet `mdc` một dòng ✓. Lý do không có (như cũ: `reason` null) | `detail-web.js:173-177`, `detail-mobile.js:174-178` |
| Q9 | Xoá hồ sơ: web `showPartnerConsequenceDialog(danger)` có "+ Thêm lý do"; iPhone giữ sheet hiện có. Không xoá được (có giao dịch): web `showPartnerAlertDialog(VIcons.warning, warning)` ["Quay lại" \| "Ngừng hoạt động" khi được]; iPhone giữ. Chọn sheet / hộp thoại nằm trong `runPartnerDetailSoftDeleteFlow` (`partner_detail_soft_delete_flow.dart` gọi thẳng `showPartnerDeleteBlockedSheet` + `showPartnerSoftDeleteConfirmationSheet`) → sửa flow rẽ nhánh theo `isWideLayout(context)`, kết quả `PartnerSoftDeleteFlowResult` giữ | `detail-web.js:157-162, 180-184` |
| Q10 | Không xoá / không chuyển được (đang là liên hệ chính): web `showPartnerAlertDialog` ("Đóng" \| "Xem tổ chức"): chặn xoá `(VIcons.delete, danger)`, chặn chuyển `(VIcons.apartment, warning)`; iPhone giữ sheet, **bỏ tay kéo tự vẽ 40 × 4** ở `partner_delete_primary_contact_blocked_sheet.dart`, `partner_transform_primary_contact_blocked_sheet.dart` (**sửa README 49, 76**) và nút × riêng 32 ở `partner_soft_delete_confirmation_sheet.dart:57` (`soft_delete_close`), `partner_delete_blocked_sheet.dart:61` (vỏ DS đã có cách đóng; `Key` bỏ theo Global Constraints) | README 49, 76 |
| Q11 | "Thêm người liên hệ" trong thẻ: web `PartnerMenu(alignEnd: false)` 2 mục ("Tạo người liên hệ mới", "Chọn từ cá nhân có sẵn" + dòng phụ); iPhone giữ sheet `PartnerContactAddMethodSheet`. `runPartnerDetailAddContactFlow` (`partner_detail_add_contact_flow.dart`) hiện tự mở sheet chọn cách → thêm tham số `AddContactMethod? method`: có thì bỏ qua sheet (web chọn từ menu), null thì mở sheet như cũ (iPhone). Thẻ `PartnerDetailContactsCard` nhận `onAdd(AddContactMethod?)` | `contacts-web.js:27-30` |
| Q12 | Đối tác hệ thống: thẻ Người liên hệ **không** có "Thêm người liên hệ" (**sửa README 44** phần này; sửa ở `partner_detail_contacts_card.dart`: `dto.isSystem` → không vẽ nút); "Chưa có thông tin" dùng "Chưa có" không bấm được | `detail-mobile.js:70-74` |
| Q13 | Khối Theme 6 / 7 vẽ trong `ProfileBlock` (core): tiêu đề có icon (web) / tiêu đề nhóm ngoài thẻ (iPhone), `trailing` (link "Xem ›", "Xem tất cả ›", số, nhãn). Công nợ: tách trạng thái `loading` / `error` / `loaded` (hiện cả hai là `_summary == null`). Web: đang tải → xương trong `ProfileBlock` (ca `detail__blocks-loading`); lỗi → `SizedBox.shrink` (như cũ). iPhone `mdd-recv` dòng bấm được (icon ví vàng / xanh khi hết nợ); đang tải / lỗi → `SizedBox.shrink`. Bấm vẫn gọi `openCustomerReceivable` bên trong widget (không thêm `onOpen`) | `detail-web.js:64-71`, `detail-mobile.js:32-37` |
| Q14 | Chương trình ưu đãi: tải xương 44; lỗi câu + "Thử lại"; rỗng câu + "＋ Tạo chương trình"; có: dòng tên · loại · (thanh tiến độ hoặc tóm tắt) + nhãn trạng thái `ProfileBlockTag` (core, Q19; **không** dùng `PartnerStatusPill` — inventory không import `partner/presentation`; prototype có tông `info` "Đang chạy"). Lịch sử nhập hàng: web xương, iPhone `VLoading`; rỗng: iPhone **một dòng chữ không thẻ** (như prototype), web trong thẻ; có: số phiếu mono · "dd/MM/yyyy · n dòng (m lô)" (**sửa README 41**: `ReceiptListRow.businessDate` là `String` 'yyyy-MM-dd', có thể `''` → `DateTime.tryParse`; parse được → `VDateTime.date`, không được → giữ chuỗi thô, rỗng → bỏ phần ngày và dấu " · " đầu; tiền `'${MoneyFormatter.formatMinorPlain(minor)} ₫'` — `core/formatting/money_formatter.dart`, cùng chữ với `formatVnd` của Công nợ; inventory không import receivable) + `›`. **Sửa kèm:** lỗi tải phiếu nhập → "Không tải được lịch sử nhập hàng." + "Thử lại" (khuôn Chương trình ưu đãi; README 41 "lỗi hiện như rỗng") | `detail-web.js:78-96`, `detail-mobile.js:80-101` |
| Q15 | Đổi API slot: `customerSection` thành `Widget Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)`; `supplierSection` **đổi tên** `supplierSections`, kiểu `List<Widget> Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)` (mỗi phần tử một khối) để trang xếp vào cột phải / dòng iPhone. Bỏ `ProfileBlockGroup`. **Khoảng cách giữa các khối nằm trong `ProfileBlock`** (lề trên = khe giữa khối theo layout; khối đầu cột tắt bằng `first: true`), trang **không** đặt `VGap` sau slot ⇒ khối tự ẩn bằng `SizedBox.shrink` không để khe (**sửa README 42**) | Khối nằm ở hai chỗ khác nhau theo khung |
| Q16 | Lỗi / không tìm thấy / không quyền giữ `PartnerDetailErrorState` + chữ cũ (prototype giữ `errorBody`); nút "Quay lại" = Q1. Đang tải: web xương 2 cột, iPhone xương `mdd` | `detail-web.js:119-131` |
| Q17 | Lịch sử thao tác: dòng thời gian nhóm theo tháng ("Tháng 11/2026"), chấm icon theo loại (ngừng / xoá vàng), thẻ: tiêu đề \| giờ; thay đổi "nhãn  cũ (gạch) → mới (đậm)", "Thêm mới" / "Đã xóa" là nhãn nhỏ; "Lý do: …" nghiêng; "bởi <8 ký tự>" (giữ README 53). Web giờ "yyyy-MM-dd HH:mm" (giữ README 54), iPhone "dd/MM · HH:mm"; tiêu đề tháng iPhone dính. **Mọi mốc giờ (tháng, giờ ngắn, giờ dài) tính trên `VDateTime.toIct(at)`** như `_formatDateTime` hiện tại, để nhóm tháng khớp giờ hiện. Web đầu trang "‹ Hồ sơ KH & NCC" + tên đối tác: bấm → `canPop() ? pop() : go('/partner/$partnerId')` (mở thẳng URL thì không pop được và mất `extra`; tên lấy mặc định "Đối tác" như router); iPhone `PartnerNarrowBar` + tên, ← cùng quy tắc. Route vẫn ngoài khung | `history-web.js`, `history-mobile.js` |
| Q18 | Xoá: `partner_detail_expandable_card.dart`, `partner_detail_header.dart` (gồm `PartnerDetailContactQuickRow`), `partner_detail_status_banners.dart`, `partner_detail_main_info_card.dart`, `partner_detail_invoice_card.dart`, `partner_detail_delivery_card.dart`, `partner_detail_note_card.dart`, `partner_detail_system_card.dart`, `partner_detail_loading_skeleton.dart` (Task 3); `partner_detail_action_sheet.dart`, `partner_deactivate_confirmation_sheet.dart`, `partner_reactivate_confirmation_sheet.dart` (Task 4, thay bằng `partner_actions_sheet.dart`, `partner_status_confirm_sheet.dart`); `partner_change_history_card.dart` (Task 5). Gỡ export tương ứng trong `lib/features/partner/presentation.dart` (dòng 20, 30, 35, 47–52 và dòng export hai sheet ngừng / kích hoạt) và thêm export file mới. Grep tên lớp trước khi xoá | Thay bằng narrow / wide |
| Q19 | **Khung trang hồ sơ:** bỏ `VPageScaffold` (luôn có `VAppBar` và giới hạn nội dung 720 ở desktop — gốc README 35). Dùng `Scaffold(key: Key('wgt_e01_u04_fr01_01'), backgroundColor: colors.background)`: hẹp `appBar: PartnerNarrowBar(...)`, `bottomNavigationBar: PartnerDetailFooter` (khi đã tải, `!dto.isSystem`); rộng không `appBar`, thân bắt đầu bằng `PartnerDetailWideHeader`, nội dung tràn hết vùng nội dung (lề 32 như `.wd-wrap`), không giới hạn 720. Trang lịch sử làm cùng cách (giữ `Key('partner_change_history_page')` trên `Scaffold`). Nhãn trạng thái của khối dùng chung: `ProfileBlockTag(label, tone: ProfileBlockTone {success, warning, danger, info})` trong `core/widgets/profile_block/` (← `.wd-tag`) | `detail-web.js:32`, README 35 |
| Q20 | **Cách làm toast (Q5):** trang hồ sơ bọc `Scaffold` bằng `ScaffoldMessenger(key: _messengerKey)` riêng ⇒ SnackBar nổi của trang hiện trong `Scaffold` hồ sơ, tự nằm trên `bottomNavigationBar` (hàng nút đáy) thay vì ở `ErpTabScaffold`. Hàm mới `showPartnerToast(BuildContext context, {required String title, required String message, required VToastType type, ScaffoldMessengerState? messenger, GlobalKey? areaKey})` ở `partner/presentation/shared/partner_toast.dart`: `SnackBar(content: VToast(...), behavior: floating, backgroundColor: transparent, elevation: 0, padding: zero)`; hẹp: `margin` mặc định; rộng: `margin: EdgeInsets.only(left: max(24, w - 360 - 24), right: 24, bottom: 24)` với `w` = bề rộng `areaKey` (Scaffold hồ sơ), không đo được → `MediaQuery.sizeOf(context).width`. Sửa các hàm toast trong `partner_create_success_toast.dart`, `partner_transform_success_toast.dart`, `VToast.show` trong `partner_detail_page.dart`, `partner_detail_soft_delete_flow.dart`, `partner_detail_add_contact_flow.dart` gọi `showPartnerToast` (nhận thêm `messenger` / `areaKey` tuỳ chọn; `partner_contacts_page.dart` giữ `VToast.show`). **Chọn messenger:** `BlocListener` của `PartnerStatusCubit` nằm **trên** messenger riêng ⇒ toast ngừng / kích hoạt / lỗi phải truyền `messenger: _messengerKey.currentState`; toast **xoá thành công** truyền `ScaffoldMessenger.of(context)` (messenger ngoài) vì trang đóng ngay sau đó (Review Focus 3). Chưa chạy thử — Task 3 có test kiểm vị trí | README 36 |

## Ảnh

Nguồn: `tools/proto-final/`, chép 2026-11-27. Chụp lại ở Task 1: `detail__toast-*` (Q5). Cột Flutter: golden `img/10-8n/flutter-<ca>-{390,1280}.png`.

| Ca | Proto 390 | Flutter 390 | Proto 1280 | Flutter 1280 |
|---|---|---|---|---|
| detail__org-both | ![](img/10-8n/proto-detail__org-both-390.png) | ![](img/10-8n/flutter-detail__org-both-390.png) | ![](img/10-8n/proto-detail__org-both-1280.png) | ![](img/10-8n/flutter-detail__org-both-1280.png) |
| detail__org-both-end | ![](img/10-8n/proto-detail__org-both-end-390.png) | ![](img/10-8n/flutter-detail__org-both-end-390.png) | ![](img/10-8n/proto-detail__org-both-end-1280.png) | ![](img/10-8n/flutter-detail__org-both-end-1280.png) |
| detail__blocks-loading | ![](img/10-8n/proto-detail__blocks-loading-390.png) | ![](img/10-8n/flutter-detail__blocks-loading-390.png) | ![](img/10-8n/proto-detail__blocks-loading-1280.png) | ![](img/10-8n/flutter-detail__blocks-loading-1280.png) |
| detail__programs-error | ![](img/10-8n/proto-detail__programs-error-390.png) | ![](img/10-8n/flutter-detail__programs-error-390.png) | ![](img/10-8n/proto-detail__programs-error-1280.png) | ![](img/10-8n/flutter-detail__programs-error-1280.png) |
| detail__person-missing | ![](img/10-8n/proto-detail__person-missing-390.png) | ![](img/10-8n/flutter-detail__person-missing-390.png) | ![](img/10-8n/proto-detail__person-missing-1280.png) | ![](img/10-8n/flutter-detail__person-missing-1280.png) |
| detail__supplier-empty | ![](img/10-8n/proto-detail__supplier-empty-390.png) | ![](img/10-8n/flutter-detail__supplier-empty-390.png) | ![](img/10-8n/proto-detail__supplier-empty-1280.png) | ![](img/10-8n/flutter-detail__supplier-empty-1280.png) |
| detail__person-both | ![](img/10-8n/proto-detail__person-both-390.png) | ![](img/10-8n/flutter-detail__person-both-390.png) | ![](img/10-8n/proto-detail__person-both-1280.png) | ![](img/10-8n/flutter-detail__person-both-1280.png) |
| detail__inactive | ![](img/10-8n/proto-detail__inactive-390.png) | ![](img/10-8n/flutter-detail__inactive-390.png) | ![](img/10-8n/proto-detail__inactive-1280.png) | ![](img/10-8n/flutter-detail__inactive-1280.png) |
| detail__system | ![](img/10-8n/proto-detail__system-390.png) | ![](img/10-8n/flutter-detail__system-390.png) | ![](img/10-8n/proto-detail__system-1280.png) | ![](img/10-8n/flutter-detail__system-1280.png) |
| detail__system-end | ![](img/10-8n/proto-detail__system-end-390.png) | ![](img/10-8n/flutter-detail__system-end-390.png) | ![](img/10-8n/proto-detail__system-end-1280.png) | ![](img/10-8n/flutter-detail__system-end-1280.png) |
| detail__loading | ![](img/10-8n/proto-detail__loading-390.png) | ![](img/10-8n/flutter-detail__loading-390.png) | ![](img/10-8n/proto-detail__loading-1280.png) | ![](img/10-8n/flutter-detail__loading-1280.png) |
| detail__error | ![](img/10-8n/proto-detail__error-390.png) | ![](img/10-8n/flutter-detail__error-390.png) | ![](img/10-8n/proto-detail__error-1280.png) | ![](img/10-8n/flutter-detail__error-1280.png) |
| detail__not-found | ![](img/10-8n/proto-detail__not-found-390.png) | ![](img/10-8n/flutter-detail__not-found-390.png) | ![](img/10-8n/proto-detail__not-found-1280.png) | ![](img/10-8n/flutter-detail__not-found-1280.png) |
| detail__no-permission | ![](img/10-8n/proto-detail__no-permission-390.png) | ![](img/10-8n/flutter-detail__no-permission-390.png) | ![](img/10-8n/proto-detail__no-permission-1280.png) | ![](img/10-8n/flutter-detail__no-permission-1280.png) |
| detail__toast-created | ![](img/10-8n/proto-detail__toast-created-390.png) | ![](img/10-8n/flutter-detail__toast-created-390.png) | ![](img/10-8n/proto-detail__toast-created-1280.png) | ![](img/10-8n/flutter-detail__toast-created-1280.png) |
| detail__toast-updated | ![](img/10-8n/proto-detail__toast-updated-390.png) | ![](img/10-8n/flutter-detail__toast-updated-390.png) | ![](img/10-8n/proto-detail__toast-updated-1280.png) | ![](img/10-8n/flutter-detail__toast-updated-1280.png) |
| detail__toast-deactivated | ![](img/10-8n/proto-detail__toast-deactivated-390.png) | ![](img/10-8n/flutter-detail__toast-deactivated-390.png) | ![](img/10-8n/proto-detail__toast-deactivated-1280.png) | ![](img/10-8n/flutter-detail__toast-deactivated-1280.png) |
| detail__toast-failed | ![](img/10-8n/proto-detail__toast-failed-390.png) | ![](img/10-8n/flutter-detail__toast-failed-390.png) | ![](img/10-8n/proto-detail__toast-failed-1280.png) | ![](img/10-8n/flutter-detail__toast-failed-1280.png) |
| detail__toast-transformed | ![](img/10-8n/proto-detail__toast-transformed-390.png) | ![](img/10-8n/flutter-detail__toast-transformed-390.png) | ![](img/10-8n/proto-detail__toast-transformed-1280.png) | ![](img/10-8n/flutter-detail__toast-transformed-1280.png) |
| detail-sheet__actions-person | ![](img/10-8n/proto-detail-sheet__actions-person-390.png) | ![](img/10-8n/flutter-detail-sheet__actions-person-390.png) | ![](img/10-8n/proto-detail-sheet__actions-person-1280.png) | ![](img/10-8n/flutter-detail-sheet__actions-person-1280.png) |
| detail-sheet__actions-org | ![](img/10-8n/proto-detail-sheet__actions-org-390.png) | ![](img/10-8n/flutter-detail-sheet__actions-org-390.png) | ![](img/10-8n/proto-detail-sheet__actions-org-1280.png) | ![](img/10-8n/flutter-detail-sheet__actions-org-1280.png) |
| detail-sheet__actions-inactive | ![](img/10-8n/proto-detail-sheet__actions-inactive-390.png) | ![](img/10-8n/flutter-detail-sheet__actions-inactive-390.png) | ![](img/10-8n/proto-detail-sheet__actions-inactive-1280.png) | ![](img/10-8n/flutter-detail-sheet__actions-inactive-1280.png) |
| detail-sheet__deactivate | ![](img/10-8n/proto-detail-sheet__deactivate-390.png) | ![](img/10-8n/flutter-detail-sheet__deactivate-390.png) | ![](img/10-8n/proto-detail-sheet__deactivate-1280.png) | ![](img/10-8n/flutter-detail-sheet__deactivate-1280.png) |
| detail-sheet__deactivate-primary | ![](img/10-8n/proto-detail-sheet__deactivate-primary-390.png) | ![](img/10-8n/flutter-detail-sheet__deactivate-primary-390.png) | ![](img/10-8n/proto-detail-sheet__deactivate-primary-1280.png) | ![](img/10-8n/flutter-detail-sheet__deactivate-primary-1280.png) |
| detail-sheet__reactivate | ![](img/10-8n/proto-detail-sheet__reactivate-390.png) | ![](img/10-8n/flutter-detail-sheet__reactivate-390.png) | ![](img/10-8n/proto-detail-sheet__reactivate-1280.png) | ![](img/10-8n/flutter-detail-sheet__reactivate-1280.png) |
| detail-sheet__delete-confirm | ![](img/10-8n/proto-detail-sheet__delete-confirm-390.png) | ![](img/10-8n/flutter-detail-sheet__delete-confirm-390.png) | ![](img/10-8n/proto-detail-sheet__delete-confirm-1280.png) | ![](img/10-8n/flutter-detail-sheet__delete-confirm-1280.png) |
| detail-sheet__delete-blocked | ![](img/10-8n/proto-detail-sheet__delete-blocked-390.png) | ![](img/10-8n/flutter-detail-sheet__delete-blocked-390.png) | ![](img/10-8n/proto-detail-sheet__delete-blocked-1280.png) | ![](img/10-8n/flutter-detail-sheet__delete-blocked-1280.png) |
| detail-sheet__delete-blocked-inactive | ![](img/10-8n/proto-detail-sheet__delete-blocked-inactive-390.png) | ![](img/10-8n/flutter-detail-sheet__delete-blocked-inactive-390.png) | ![](img/10-8n/proto-detail-sheet__delete-blocked-inactive-1280.png) | ![](img/10-8n/flutter-detail-sheet__delete-blocked-inactive-1280.png) |
| detail-sheet__delete-primary-blocked | ![](img/10-8n/proto-detail-sheet__delete-primary-blocked-390.png) | ![](img/10-8n/flutter-detail-sheet__delete-primary-blocked-390.png) | ![](img/10-8n/proto-detail-sheet__delete-primary-blocked-1280.png) | ![](img/10-8n/flutter-detail-sheet__delete-primary-blocked-1280.png) |
| detail-sheet__transform-primary-blocked | ![](img/10-8n/proto-detail-sheet__transform-primary-blocked-390.png) | ![](img/10-8n/flutter-detail-sheet__transform-primary-blocked-390.png) | ![](img/10-8n/proto-detail-sheet__transform-primary-blocked-1280.png) | ![](img/10-8n/flutter-detail-sheet__transform-primary-blocked-1280.png) |
| detail-sheet__add-contact-method | ![](img/10-8n/proto-detail-sheet__add-contact-method-390.png) | ![](img/10-8n/flutter-detail-sheet__add-contact-method-390.png) | ![](img/10-8n/proto-detail-sheet__add-contact-method-1280.png) | ![](img/10-8n/flutter-detail-sheet__add-contact-method-1280.png) |
| history__loaded | ![](img/10-8n/proto-history__loaded-390.png) | ![](img/10-8n/flutter-history__loaded-390.png) | ![](img/10-8n/proto-history__loaded-1280.png) | ![](img/10-8n/flutter-history__loaded-1280.png) |
| history__loading | ![](img/10-8n/proto-history__loading-390.png) | ![](img/10-8n/flutter-history__loading-390.png) | ![](img/10-8n/proto-history__loading-1280.png) | ![](img/10-8n/flutter-history__loading-1280.png) |
| history__empty | ![](img/10-8n/proto-history__empty-390.png) | ![](img/10-8n/flutter-history__empty-390.png) | ![](img/10-8n/proto-history__empty-1280.png) | ![](img/10-8n/flutter-history__empty-1280.png) |
| history__error | ![](img/10-8n/proto-history__error-390.png) | ![](img/10-8n/flutter-history__error-390.png) | ![](img/10-8n/proto-history__error-1280.png) | ![](img/10-8n/flutter-history__error-1280.png) |

## Code prototype (chép nguyên văn, token thay bằng giá trị)

### iPhone

`app/detail-mobile.js:1-178`

```js
// PT-07 Hồ sơ KH & NCC — bố cục iPhone "Mở sẵn, kiểu danh bạ" (người dùng chọn qua /impeccable live, 2026-11-27).
// Đầu trang: avatar 56 + tên + "Loại · Vai trò" + chấm trạng thái; dòng nhanh SĐT / email / MST có icon. Thẻ Công nợ nổi ngay sau đầu
// (icon ví vàng, số tiền 16/700, "N đơn · Quá hạn N ngày"). Mọi mục mở sẵn: tiêu đề nhóm + thẻ trắng các dòng nhãn | giá trị kẻ mảnh
// (bỏ đóng / mở từng thẻ — lệch PartnerDetailExpandableCard). Khối NCC (Chương trình ưu đãi, Lịch sử nhập hàng) cùng kiểu thẻ;
// "Lịch sử thao tác" là dòng chevron cuối. Hàng nút đáy "Chỉnh sửa" (icon bút) | "Thao tác ˄"; đối tác hệ thống không có hàng nút.
// Chữ, nhãn, điều kiện hiện khối theo detail.js. CSS: styles/detail-mobile.css (tiền tố mdd-).
import { icon } from '../shared/icons.js';
import { banner, button, centerLoading, esc, initials, skeleton, textArea } from './ds.js';
import { DETAILS, ERRORS, errorBody, invoiceBadge, missingDescription, sheetActions } from './detail.js';

const roleText = (r) => (r.includes('customer') && r.includes('supplier') ? 'KH & NCC' : r.includes('customer') ? 'Khách hàng' : r.includes('supplier') ? 'Nhà cung cấp' : 'Chưa có vai trò');
const tag = (text, tone) => `<span class="mdd-tag mdd-tag--${tone}">${esc(text)}</span>`;
const kv = (label, value, mono = false) => `<div class="mdd-kv"><dt>${esc(label)}</dt><dd${mono ? ' class="is-mono"' : ''}>${value ? esc(value) : '<span class="mdd-dash">—</span>'}</dd></div>`;
// Ẩn ô trống (chọn qua /impeccable live 2026-11-27): chỉ vẽ dòng có giá trị; mục trống hẳn gom vào khối "Chưa có thông tin".
const kvs = (rows) => `<dl>${rows.filter(([, v]) => v).map(([l, v, m]) => kv(l, v, m)).join('')}</dl>`;
const allEmpty = (rows) => rows.every(([, v]) => !v);
const section = (title, body, extra = '') => `<section class="mdd-sec"><div class="mdd-sh"><h3>${esc(title)}</h3>${extra}</div><div class="mdd-card">${body}</div></section>`;
const seeAll = '<button type="button" class="mdd-link">Xem tất cả</button>';

function hero(d) {
  const st = d.status === 'active' ? '<span class="mdd-status"><i></i>Đang hoạt động</span>' : '<span class="mdd-status is-off"><i></i>Ngừng hoạt động</span>';
  return `<section class="mdd-hero"><span class="mdd-av" aria-hidden="true">${esc(initials(d.name))}</span><div class="mdd-hero__t"><h2>${esc(d.name)}</h2><p>${d.type === 'person' ? 'Cá nhân' : 'Tổ chức'} · ${esc(roleText(d.roles))}</p>${st}</div></section>`;
}

function quick(d) {
  const x = d.type === 'person' ? d.person : d.org;
  const items = [[x.phone, 'phone'], [x.email, 'mail'], [d.taxCode && `MST ${d.taxCode}`, 'receipt']].filter(([v]) => v);
  return items.length ? `<div class="mdd-quick">${items.map(([v, ic]) => `<span>${icon(ic)}${esc(v)}</span>`).join('')}</div>` : '';
}

/** Công nợ (Theme 6): đang tải → không vẽ; không nợ → "Không còn nợ"; quá hạn → nhãn vàng. */
function receivable(r) {
  if (!r || r.loading) return '';
  const has = !!r.owed;
  const due = has && r.overdue > 0 ? ` · <em>${icon('alert')}Quá hạn ${r.overdue} ngày</em>` : '';
  return `<button type="button" class="mdd-recv"><span class="mdd-recv__ic${has ? '' : ' is-ok'}">${icon('wallet')}</span><span class="mdd-recv__t"><small>Công nợ</small><b>${has ? `Còn nợ ${esc(r.owed)}` : 'Không còn nợ'}</b>${has ? `<span>${r.orders} đơn${due}</span>` : ''}</span>${icon('chevronRight')}</button>`;
}

function mainInfo(d) {
  const p = d.person; const o = d.org;
  const rows = d.type === 'person'
    ? [['Danh xưng', p.title], ['Họ và tên', p.fullName], ['Tên thường gọi', p.nickname], ['SĐT chính', p.phone], ['SĐT phụ', p.phone2], ['Email', p.email]]
    : [['Loại tổ chức', o.type], ['Tên tổ chức', o.name], ['Tên viết tắt', o.shortName], ['Tên quốc tế', o.intlName], ['SĐT chính', o.phone], ['Email', o.email]];
  return section(d.type === 'person' ? 'Thông tin cá nhân' : 'Thông tin tổ chức', kvs(rows));
}

function contacts(d) {
  const n = d.contacts.length;
  const list = n
    ? `<ul class="mdd-list">${[...d.contacts].sort((a, b) => (b.primary ? 1 : 0) - (a.primary ? 1 : 0)).slice(0, 2).map((c) => `<li><span class="mdd-cav" aria-hidden="true">${esc(initials(c.name))}</span><div><b>${esc(c.name)}${c.primary ? '<span class="mdd-chip">Chính</span>' : ''}</b><small>${esc([c.role, c.phone, c.email].filter(Boolean).join(' · '))}</small></div></li>`).join('')}</ul>`
    : '<p class="mdd-empty">Chưa có người liên hệ.</p>';
  const acts = `<div class="mdd-acts"><button type="button">${icon('plusCircle')}<span>Thêm người liên hệ</span></button><button type="button"><span>${n ? `Xem tất cả (${n})` : 'Tất cả'}</span>${icon('chevronRight')}</button></div>`;
  return section('Người liên hệ', list + acts, n ? `<span class="mdd-count">${n}</span>` : tag('Chưa có', 'warning'));
}

const invoiceRows = (d) => [['MST', d.taxCode, true], ['Tên xuất hóa đơn', d.invoice.name], ['Email nhận hóa đơn', d.invoice.email], ['Địa chỉ xuất hóa đơn', d.invoice.address]];
const deliveryRows = (d) => [['Tỉnh / Thành phố', d.delivery.province], ['Xã / Phường', d.delivery.commune], ['Địa chỉ chi tiết', d.delivery.address]];

/** Ba mục có thể trống hẳn: [tiêu đề, trống?, html khi có, chữ phụ đỏ khi trống]. */
function optionalSections(d) {
  const b = invoiceBadge(d);
  return [
    ['Hóa đơn / thuế', allEmpty(invoiceRows(d)), () => section('Hóa đơn / thuế', kvs(invoiceRows(d)), b ? tag(b, 'danger') : ''), b],
    ['Địa chỉ giao hàng', allEmpty(deliveryRows(d)), () => section('Địa chỉ giao hàng', kvs(deliveryRows(d)))],
    ['Ghi chú', !d.note, () => section('Ghi chú', `<p class="mdd-note">${esc(d.note)}</p>`)],
  ];
}

/** Khối "Chưa có thông tin": mỗi mục trống một dòng; được sửa → "+ Thêm" (mở màn sửa), không (đối tác hệ thống) → "Chưa có". */
function emptyGroup(items, canEdit) {
  if (!items.length) return '';
  const trail = canEdit ? `<em>${icon('plus')}Thêm</em>` : '<em class="is-off">Chưa có</em>';
  return section('Chưa có thông tin', items.map(([t, , , sub]) => `<button type="button" class="mdd-erow"${canEdit ? '' : ' disabled'}><span><b>${esc(t)}</b>${sub ? `<small>${esc(sub)}</small>` : ''}</span>${trail}</button>`).join(''));
}

/** Banner thiếu thông tin có nút "Bổ sung" (mở màn sửa). */
const missingBanner = (desc) => `<div class="mdd-warn" role="status"><span class="mdd-warn__ic">${icon('alert')}</span><div><b>Hồ sơ còn thiếu thông tin</b><p>${esc(desc.trim())}</p></div><button type="button" class="mdd-warn__btn">Bổ sung</button></div>`;

/** Chương trình ưu đãi (Theme 7): đang tải → khối xám; lỗi → câu + "Thử lại"; rỗng → câu + "Tạo chương trình"; có → dòng tên · loại · tóm tắt + nhãn. */
function programs(list, { loading = false, error = false } = {}) {
  let body;
  if (loading) body = `<div class="mdd-pad">${skeleton(44, { radius: 4 })}</div>`;
  else if (error) body = `<div class="mdd-pad mdd-row2"><p>Không tải được chương trình ưu đãi.</p>${button('Thử lại', { variant: 'tertiary' })}</div>`;
  else if (!list.length) body = `<div class="mdd-pad"><p class="mdd-muted">Chưa có chương trình đang chạy.</p>${button('Tạo chương trình', { variant: 'tertiary', cls: 't3-btn--lead mdd-create' }).replace('<span>', `${icon('plus')}<span>`)}</div>`;
  else {
    body = `<ul class="mdd-list">${list.map((p) => {
      const below = p.progress
        ? `<span class="mdd-prog"><span class="mdd-prog__bar"><i style="width:${Math.min(1, p.progress[0]) * 100}%"></i></span><span class="is-mono">${esc(p.progress[1])}</span></span>`
        : `<small>${esc(p.summary)}</small>`;
      return `<li><div><b>${esc(p.name)}</b><small>${esc(p.kind)}</small>${below}</div><span class="t3-badge t3-badge--${p.status[1]} t3-badge--sm">${esc(p.status[0])}</span></li>`;
    }).join('')}</ul>`;
  }
  return section('Chương trình ưu đãi', body, seeAll);
}

/** Lịch sử nhập hàng (Theme 7): đang tải → vòng xoay; rỗng / lỗi → một dòng chữ; có → dòng số phiếu · ngày · dòng (lô) | tổng tiền. */
function receipts(list, { loading = false } = {}) {
  if (loading) return section('Lịch sử nhập hàng', `<div class="mdd-pad">${centerLoading({ material: true })}</div>`);
  if (!list.length) return `<p class="mdd-plain">Chưa có lịch sử nhập hàng từ nhà cung cấp này.</p>`;
  return section('Lịch sử nhập hàng', `<ul class="mdd-list">${list.map((r) => `<li class="is-tap"><div><b class="is-mono">${esc(r.no)}</b><small>${esc(r.date)} · ${r.lines} dòng (${r.lots} lô)</small></div><strong class="is-mono">${esc(r.total)}</strong>${icon('chevronRight')}</li>`).join('')}</ul>`, seeAll);
}

function loaded(d, o) {
  const desc = missingDescription(d);
  const parts = [hero(d), quick(d)];
  if (d.status === 'inactive') parts.push(banner('warning', 'KH & NCC này sẽ không được chọn cho giao dịch mới.'));
  if (d.system) parts.push(banner('info', 'Đối tác hệ thống, dùng cho phiếu nhận mua lẻ. Không sửa hoặc xoá được.'));
  else if (desc && d.status === 'active') parts.push(missingBanner(desc));
  if (!d.system && d.roles.includes('customer')) parts.push(receivable(o.blocksLoading ? { loading: true } : d.receivable));
  parts.push(mainInfo(d));
  if (d.type === 'organization') parts.push(contacts(d));
  const opt = optionalSections(d);
  parts.push(...opt.filter(([, empty]) => !empty).map(([, , html]) => html()));
  parts.push(emptyGroup(opt.filter(([, empty]) => empty), !d.system && d.actions.includes('update')));
  if (!d.system && d.roles.includes('supplier')) parts.push(programs(d.programs || [], { loading: o.blocksLoading, error: o.programsError }), receipts(d.receipts || [], { loading: o.blocksLoading }));
  parts.push(`<button type="button" class="mdd-rowlink">${icon('settings')}<span>Lịch sử thao tác</span>${icon('chevronRight')}</button>`);
  const bar = d.system ? '' : `<footer class="mdd-foot">${button('Chỉnh sửa', { variant: 'secondary', full: true, disabled: !d.actions.includes('update') }).replace('<span>', `${icon('edit')}<span>`)}${button('Thao tác', { full: true, cls: 't3-btn--trail' }).replace('</span></button>', `</span>${icon('chevronUp')}</button>`)}</footer>`;
  return `<div class="mdd-scroll"${o.scrollEnd ? ' data-scroll-end' : ''}>${parts.filter(Boolean).join('')}</div>${bar}`;
}

function skeletonBody() {
  const sec = (rows) => `<div class="mdd-sec">${skeleton(16, { w: '120px', radius: 4 })}<div class="mdd-card mdd-skcard">${Array.from({ length: rows }, () => `<div class="mdd-skrow">${skeleton(12, { w: '96px', radius: 4 })}${skeleton(14, { w: '55%', radius: 4 })}</div>`).join('')}</div></div>`;
  return `<div class="mdd-scroll" aria-hidden="true"><div class="mdd-hero">${skeleton(56, { w: '56px', radius: 28 })}<div class="mdd-hero__t">${skeleton(18, { w: '180px', radius: 4 })}${skeleton(14, { w: '120px', radius: 4 })}${skeleton(12, { w: '90px', radius: 4 })}</div></div>${skeleton(68, { radius: 12 })}${sec(4)}${sec(3)}</div>`;
}

/** PartnerDetailPage khổ iPhone (không chia cột). Lỗi / không tìm thấy / không có quyền giữ errorBody của detail.js. */
export function detailPageMobile(o) {
  const head = `<header class="mdd-bar"><button type="button" class="mdd-back" aria-label="Quay lại">${icon('chevronLeft')}</button><h1>Hồ sơ KH &amp; NCC</h1></header>`;
  let body;
  if (o.kind === 'loading') body = skeletonBody();
  else if (ERRORS[o.kind]) body = `<div class="t3-form t3-form--center">${errorBody(o.kind)}</div>`;
  else body = loaded(DETAILS[o.id], o);
  return `<div class="t3-page mdd">${head}${body}</div>`;
}

/**
 * Sheet "Thao tác hồ sơ" khổ iPhone (chọn qua /impeccable live 2026-11-27): tiêu đề 18/700 + nút Đóng (X) 44 thay nút "Hủy";
 * các thao tác thường (Chuyển thành tổ chức, Ngừng hoạt động / Kích hoạt lại) chung một khối trắng kẻ mảnh;
 * "Xóa hồ sơ" chữ đỏ tách khối riêng bên dưới. Điều kiện hiện từng thao tác: sheetActions (detail.js).
 */
export function actionSheetMobile(d) {
  const a = sheetActions(d);
  const inactive = d.status === 'inactive';
  const row = (ic, tone, title, sub, cls = '') => `<button type="button" class="mda-row ${cls}"><span class="mda-ic mda-ic--${tone}">${icon(ic)}</span><span class="mda-t"><b>${esc(title)}</b><small>${esc(sub)}</small></span>${icon('chevronRight')}</button>`;
  const main = [
    a.transform ? row('building', 'success', 'Chuyển thành tổ chức', 'Chuyển hồ sơ cá nhân hiện tại sang hồ sơ tổ chức.') : '',
    a.toggle ? (inactive ? row('power', 'success', 'Kích hoạt lại', 'Cho phép sử dụng lại trong hệ thống.') : row('pause', 'warning', 'Ngừng hoạt động', 'Tạm ngừng sử dụng trong hệ thống.')) : '',
  ].join('');
  return `<div class="t3-actsheet mda">
    <header class="mda-head"><h2>Thao tác hồ sơ</h2><button type="button" class="mda-x" aria-label="Đóng">${icon('close')}</button></header>
    ${main ? `<div class="mda-group">${main}</div>` : ''}
    ${a.del ? `<div class="mda-group">${row('trash', 'danger', 'Xóa hồ sơ', 'Xóa mềm, không hiển thị trong danh sách.', 'is-danger')}</div>` : ''}
  </div>`;
}

/**
 * Sheet "Ngừng hoạt động KH & NCC?" khổ iPhone (chọn qua /impeccable live 2026-11-27): căn trái; đầu sheet ô icon tròn vàng 40 + tiêu đề 18/700
 * + nút Đóng (X); hai dòng hậu quả (⊘ không còn được chọn cho giao dịch mới / ✓ hồ sơ và lịch sử vẫn giữ); [banner liên hệ chính];
 * "Lý do (không bắt buộc)" + ô 3 dòng + "0/200"; "Hủy" | "Ngừng hoạt động" (nút chính xanh, như đặc tả).
 */
export function deactivateSheetMobile(primaryOf = null) {
  // Câu nằm cùng hàng icon (bản Flutter để tiêu đề rỗng → hàng icon trơ, câu thụt xuống dòng dưới).
  const warn = primaryOf ? `<div class="mdc-warn" role="status">${icon('alert')}<p>Người này đang là liên hệ chính của “${esc(primaryOf)}”. Sau khi ngừng hoạt động, tổ chức sẽ không còn người liên hệ chính.</p></div>` : '';
  return `<div class="t3-confirm mdc">
    <header class="mdc-head"><span class="mdc-ic">${icon('pause')}</span><h2>Ngừng hoạt động KH &amp; NCC?</h2><button type="button" class="mdc-x" aria-label="Đóng">${icon('close')}</button></header>
    <ul class="mdc-cons"><li>${icon('ban')}<span>KH &amp; NCC này sẽ không còn được chọn cho giao dịch mới.</span></li><li class="is-ok">${icon('checkCircle')}<span>Hồ sơ và lịch sử vẫn được giữ lại.</span></li></ul>
    ${warn}
    <div class="mdc-reason"><span class="mdc-label">Lý do (không bắt buộc)</span>${textArea({ hint: 'Nhập lý do (nếu có)', minLines: 3 })}<span class="mdc-count">0/200</span></div>
    <div class="mdc-btns">${button('Hủy', { variant: 'secondary', full: true })}${button('Ngừng hoạt động', { full: true })}</div>
  </div>`;
}

/** Sheet "Kích hoạt lại KH & NCC?" khổ iPhone (chọn qua /impeccable live 2026-11-27): cùng mẫu sheet ngừng — ô icon nguồn tròn xanh + tiêu đề + X; một dòng ✓; "Hủy" | "Kích hoạt lại". */
export const reactivateSheetMobile = () => `<div class="t3-confirm mdc">
  <header class="mdc-head"><span class="mdc-ic mdc-ic--ok">${icon('power')}</span><h2>Kích hoạt lại KH &amp; NCC?</h2><button type="button" class="mdc-x" aria-label="Đóng">${icon('close')}</button></header>
  <ul class="mdc-cons"><li class="is-ok">${icon('checkCircle')}<span>KH &amp; NCC này sẽ có thể được chọn lại cho giao dịch mới.</span></li></ul>
  <div class="mdc-btns">${button('Hủy', { variant: 'secondary', full: true })}${button('Kích hoạt lại', { full: true })}</div>
</div>`;
```

`styles/detail-mobile.css:1-141`

```css
/* PT-07 Hồ sơ KH & NCC — iPhone "Mở sẵn, kiểu danh bạ" (app/detail-mobile.js). Token Mosaic, tiền tố mdd-. */
.mdd { background: #F6F8F9 /*surface-canvas*/; }
.mdd button { font-family: inherit; cursor: pointer; }
.mdd :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mdd h1, .mdd h2, .mdd h3, .mdd p, .mdd dl, .mdd dd { margin: 0; }
.mdd .is-mono { font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-weight: 500; }

.mdd-bar { flex: 0 0 auto; display: flex; align-items: center; gap: 4px; min-height: 56px; padding: 0 8px 0 4px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.mdd-bar h1 { font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mdd-back { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #0E1116 /*text-primary*/; font-size: 24px; }

.mdd-scroll { flex: 1; min-height: 0; overflow-y: auto; display: flex; flex-direction: column; gap: 16px; padding: 16px; }
.mdd-hero { display: flex; align-items: center; gap: 14px; }
.mdd-av { display: grid; place-items: center; flex: 0 0 56px; width: 56px; height: 56px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; font-size: 20px; font-weight: 700; }
.mdd-hero__t { min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.mdd-hero h2 { font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mdd-hero p { font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mdd-status { display: inline-flex; align-items: center; gap: 6px; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #2F7A3A /*text-success*/; }
.mdd-status i { width: 8px; height: 8px; border-radius: 999px /*radius-pill*/; background: #2F7A3A /*action-primary-default*/; }
.mdd-status.is-off { color: #935A0A /*text-warning*/; }
.mdd-status.is-off i { background: #935A0A /*text-warning*/; }
.mdd-quick { display: flex; flex-wrap: wrap; gap: 6px 14px; margin-top: -4px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #0E1116 /*text-primary*/; font-variant-numeric: tabular-nums; }
.mdd-quick span { display: inline-flex; align-items: center; gap: 6px; }
.mdd-quick .icon { font-size: 14px; color: #6B7480 /*icon-secondary*/; }

.mdd-recv { display: flex; align-items: center; gap: 12px; width: 100%; padding: 14px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; text-align: left; font-size: 20px; color: #6B7480 /*icon-secondary*/; }
.mdd-recv__ic { display: grid; place-items: center; flex: 0 0 40px; width: 40px; height: 40px; border-radius: 12px /*radius-icon-box*/; background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; font-size: 20px; }
.mdd-recv__ic.is-ok { background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; }
.mdd-recv__t { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.mdd-recv small { font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mdd-recv b { font-size: 16px; line-height: 24px; font-weight: 700; color: #0E1116 /*text-primary*/; font-variant-numeric: tabular-nums; }
.mdd-recv__t > span { font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mdd-recv em { display: inline-flex; align-items: center; gap: 4px; font-style: normal; font-weight: 600; color: #935A0A /*text-warning*/; }
.mdd-recv em .icon { font-size: 14px; }

.mdd-sec { display: flex; flex-direction: column; gap: 8px; }
.mdd-sh { display: flex; align-items: center; justify-content: space-between; gap: 8px; min-height: 24px; margin: 0 4px; }
.mdd-sh h3 { font-size: 15px; line-height: 22px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mdd-link { min-height: 44px; margin: -10px -8px; padding: 0 8px; border: 0; background: transparent; font-size: 13px /*fs-sm*/; font-weight: 600; color: #26612F /*text-brand*/; }
.mdd-count { padding: 0 8px; border-radius: 999px /*radius-pill*/; background: #F1F3F5 /*neutral-150*/; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mdd-tag { padding: 0 8px; border-radius: 999px /*radius-pill*/; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; }
.mdd-tag--warning { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.mdd-tag--danger { background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; }
.mdd-card { overflow: hidden; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.mdd-kv { display: flex; gap: 12px; padding: 12px 14px; }
.mdd-kv + .mdd-kv { border-top: 1px solid #E5E8EB /*border-default*/; }
.mdd-kv dt { flex: 0 0 112px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mdd-kv dd { flex: 1; min-width: 0; overflow-wrap: anywhere; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mdd-dash { color: #6B7480 /*text-muted*/; }
.mdd-note { padding: 12px 14px; font-size: 14px /*fs-md*/; line-height: 22px; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mdd-empty, .mdd-muted { padding: 12px 14px 4px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mdd-pad { padding: 12px 14px; }
.mdd-pad .mdd-muted { padding: 0 0 4px; }
.mdd-row2 { display: flex; align-items: center; gap: 8px; }
.mdd-row2 p { flex: 1; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mdd-create { margin-left: -16px; }
.mdd-plain { margin: 0 4px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #4A535E /*text-secondary*/; }

.mdd-list { margin: 0; padding: 0; list-style: none; }
.mdd-list li { display: flex; align-items: center; gap: 12px; min-height: 56px; padding: 10px 14px; }
.mdd-list li + li { border-top: 1px solid #E5E8EB /*border-default*/; }
.mdd-list li.is-tap { cursor: pointer; font-size: 18px; color: #6B7480 /*icon-secondary*/; }
.mdd-list li > div { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.mdd-list b { display: flex; align-items: center; gap: 8px; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mdd-list small { font-size: 13px /*fs-sm*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mdd-list strong { font-size: 14px /*fs-md*/; color: #0E1116 /*text-primary*/; }
.mdd-cav { display: grid; place-items: center; flex: 0 0 36px; width: 36px; height: 36px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; font-size: 13px; font-weight: 600; }
.mdd-chip { padding: 0 6px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-success*/; font-size: 11px /*fs-label-sm*/; line-height: 16px; font-weight: 600; color: #2F7A3A /*text-success*/; }
.mdd-prog { display: flex; align-items: center; gap: 8px; margin-top: 2px; font-size: 12px /*fs-xs*/; color: #4A535E /*text-secondary*/; }
.mdd-prog__bar { flex: 1; height: 6px; overflow: hidden; border-radius: 3px; background: #E5E8EB /*border-default*/; }
.mdd-prog__bar i { display: block; height: 100%; background: #2F7A3A /*action-primary-default*/; }
.mdd-acts { display: flex; justify-content: space-between; border-top: 1px solid #E5E8EB /*border-default*/; }
.mdd-acts button { display: inline-flex; align-items: center; gap: 6px; min-height: 44px; padding: 0 14px; border: 0; background: transparent; font-size: 13px /*fs-sm*/; font-weight: 600; color: #26612F /*text-brand*/; }
.mdd-acts .icon { font-size: 16px; }
.mdd-rowlink { display: flex; align-items: center; gap: 12px; width: 100%; min-height: 52px; padding: 0 14px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; font-size: 20px; color: #6B7480 /*icon-secondary*/; }
.mdd-rowlink span { flex: 1; text-align: left; font-size: 14px /*fs-md*/; font-weight: 600; color: #0E1116 /*text-primary*/; }

.mdd-foot { flex: 0 0 auto; display: grid; grid-template-columns: 1fr 1fr; gap: 12px; padding: 12px 16px; background: #FFFFFF /*surface-default*/; border-top: 1px solid #E5E8EB /*border-default*/; }
.mdd-foot .icon { font-size: 18px; }

.mdd-skcard { padding: 4px 0; }
.mdd-skrow { display: flex; align-items: center; gap: 16px; padding: 12px 14px; }

/* Ẩn ô trống: banner "Bổ sung" + khối "Chưa có thông tin" */
.mdd-warn { display: flex; align-items: center; gap: 12px; padding: 12px 12px 12px 14px; border: 1px solid #935A0A /*border-warning*/; border-radius: 12px /*radius-card*/; background: #F9F1E2 /*surface-warning*/; }
.mdd-warn__ic { display: grid; flex: 0 0 auto; font-size: 20px; color: #935A0A /*text-warning*/; }
.mdd-warn > div { flex: 1; min-width: 0; }
.mdd-warn b { display: block; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #935A0A /*text-warning*/; }
.mdd-warn p { font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mdd-warn__btn { flex: 0 0 auto; min-height: 36px; padding: 0 12px; border: 1px solid #935A0A /*border-warning*/; border-radius: 8px /*radius-button*/; background: #FFFFFF /*surface-default*/; font-size: 13px /*fs-sm*/; font-weight: 600; color: #935A0A /*text-warning*/; }
.mdd-erow { display: flex; align-items: center; gap: 12px; width: 100%; min-height: 52px; padding: 8px 14px; border: 0; background: transparent; text-align: left; }
.mdd-erow + .mdd-erow { border-top: 1px solid #E5E8EB /*border-default*/; }
.mdd-erow:disabled { cursor: default; }
.mdd-erow > span { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.mdd-erow b { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mdd-erow small { font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #B53232 /*text-danger*/; }
.mdd-erow em { display: inline-flex; align-items: center; gap: 4px; font-style: normal; font-size: 13px /*fs-sm*/; font-weight: 600; color: #26612F /*text-brand*/; }
.mdd-erow em.is-off { color: #4A535E /*text-secondary*/; }
.mdd-erow em .icon { font-size: 16px; }

/* Sheet "Thao tác hồ sơ" (actionSheetMobile) */
.mda { padding: 0 16px 16px; }
.mda button { font-family: inherit; cursor: pointer; }
.mda :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: -2px; }
.mda-head { display: flex; align-items: center; justify-content: space-between; margin: 0 -8px 8px 0; }
.mda-head h2 { margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mda-x { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 22px; }
.mda-group { overflow: hidden; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.mda-group + .mda-group { margin-top: 12px; }
.mda-row { display: flex; align-items: center; gap: 12px; width: 100%; min-height: 60px; padding: 10px 12px 10px 14px; border: 0; background: transparent; text-align: left; font-size: 20px; color: #6B7480 /*icon-secondary*/; }
.mda-row + .mda-row { border-top: 1px solid #E5E8EB /*border-default*/; }
.mda-row:active { background: #F8FAFB /*neutral-50*/; }
.mda-ic { display: grid; place-items: center; flex: 0 0 36px; width: 36px; height: 36px; border-radius: 999px /*radius-pill*/; font-size: 18px; }
.mda-ic--success { background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; }
.mda-ic--warning { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.mda-ic--danger { background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; }
.mda-t { flex: 1; min-width: 0; display: flex; flex-direction: column; gap: 2px; }
.mda-t b { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mda-t small { font-size: 13px /*fs-sm*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mda-row.is-danger .mda-t b { color: #B53232 /*text-danger*/; }

/* Sheet "Ngừng hoạt động KH & NCC?" (deactivateSheetMobile) */
.mdc { display: flex; flex-direction: column; gap: 16px; padding: 0 16px 16px; }
.mdc button { font-family: inherit; cursor: pointer; }
.mdc :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mdc-head { display: flex; align-items: center; gap: 12px; }
.mdc-head h2 { flex: 1; margin: 0; font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mdc-ic { display: grid; place-items: center; flex: 0 0 40px; width: 40px; height: 40px; border-radius: 999px /*radius-pill*/; background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; font-size: 20px; }
.mdc-x { display: grid; place-items: center; flex: 0 0 44px; width: 44px; height: 44px; margin-right: -8px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #4A535E /*text-secondary*/; font-size: 22px; }
.mdc-cons { display: flex; flex-direction: column; gap: 10px; margin: 0; padding: 0; list-style: none; }
.mdc-cons li { display: flex; gap: 10px; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 500; color: #0E1116 /*text-primary*/; }
.mdc-cons .icon { flex: 0 0 auto; margin-top: 1px; font-size: 18px; color: #935A0A /*text-warning*/; }
.mdc-cons li.is-ok .icon { color: #2F7A3A /*action-primary-default*/; }
.mdc-reason { display: flex; flex-direction: column; gap: 8px; margin-top: 4px; }
.mdc-label { font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 600; color: #0E1116 /*text-primary*/; }
.mdc-count { align-self: flex-end; margin-top: -4px; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mdc-btns { display: grid; grid-template-columns: 1fr 1fr; gap: 12px; margin-top: 4px; }
.mdc-ic--ok { background: #EBF4EE /*surface-success*/; color: #2F7A3A /*action-primary-default*/; }
.mdc-warn { display: flex; gap: 10px; padding: 12px 14px; border: 1px solid #935A0A /*border-warning*/; border-radius: 12px /*radius-card*/; background: #F9F1E2 /*surface-warning*/; }
.mdc-warn .icon { flex: 0 0 auto; margin-top: 1px; font-size: 18px; color: #935A0A /*text-warning*/; }
.mdc-warn p { margin: 0; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; color: #0E1116 /*text-primary*/; }
```

`app/history-mobile.js:1-45`

```js
// PT-12 Lịch sử thao tác — bố cục iPhone "Dòng thời gian" (người dùng chọn qua /impeccable live, 2026-11-27), cùng hướng bản web.
// Đầu trang: nút ‹ 44 + "Lịch sử thao tác" + tên đối tác. Nhóm theo tháng (tiêu đề dính); đường kẻ dọc + chấm icon theo loại
// (ngừng hoạt động / xoá tô vàng, cập nhật xám); mỗi mục một thẻ: tiêu đề | "dd/MM · HH:mm"; thay đổi: nhãn nhỏ, cũ (gạch) → mới (đậm),
// "Thêm mới" / "Đã xóa" là nhãn nhỏ; "Lý do: …" nghiêng; "bởi 3f9a2c1b". Chữ lấy đúng history.js. CSS: styles/history-mobile.css (tiền tố mh-).
import { icon } from '../shared/icons.js';
import { button, centerLoading, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap } from './ds.js';
import { ENTRIES, actorDisplay, summaryFor } from './history.js';

const TYPE_IC = { create: 'plusCircle', update: 'edit', addContact: 'userPlus', removeContact: 'userX', transform: 'building', deactivate: 'pause', reactivate: 'power', delete: 'trash' };
const month = (at) => { const [y, m] = at.split('-'); return `Tháng ${Number(m)}/${y}`; };
/** "2026-11-21 16:40" → "21/11 · 16:40" (năm đã có ở tiêu đề tháng). */
const shortAt = (at) => { const [d, t] = at.split(' '); const [, m, dd] = d.split('-'); return `${dd}/${m} · ${t}`; };

function change(c) {
  const v = c.kind === 'added' ? `<span class="mh-after">${esc(c.after)}</span><em>Thêm mới</em>`
    : c.kind === 'removed' ? `<span class="mh-before">${esc(c.before)}</span><em>Đã xóa</em>`
      : `<span class="mh-before">${esc(c.before)}</span>${icon('arrowRight')}<span class="mh-after">${esc(c.after)}</span>`;
  return `<li><span class="mh-lbl">${esc(c.label)}</span><span class="mh-v">${v}</span></li>`;
}

const entry = (e) => `<li class="mh-ev mh-ev--${e.type}"><span class="mh-dot" aria-hidden="true">${icon(TYPE_IC[e.type])}</span><div class="mh-card">
  <div class="mh-h"><b>${esc(summaryFor(e.type, e.changes))}</b><time class="mh-mono" datetime="${esc(e.at)}">${esc(shortAt(e.at))}</time></div>
  ${e.changes.length ? `<ul class="mh-ch">${e.changes.map(change).join('')}</ul>` : ''}
  ${e.reason ? `<p class="mh-reason">Lý do: ${esc(e.reason)}</p>` : ''}
  <span class="mh-by">${icon('user')}bởi <span class="mh-mono">${esc(actorDisplay(e.actor))}</span></span></div></li>`;

function timeline(list) {
  const groups = [];
  for (const e of list) {
    const m = month(e.at);
    if (!groups.length || groups[groups.length - 1][0] !== m) groups.push([m, []]);
    groups[groups.length - 1][1].push(e);
  }
  return `<div class="mh-scroll">${groups.map(([m, items]) => `<h2 class="mh-month">${esc(m)}</h2><ol class="mh-tl">${items.map(entry).join('')}</ol>`).join('')}</div>`;
}

export function historyPageMobile(kind) {
  const head = `<header class="mh-bar"><button type="button" class="mh-back" aria-label="Quay lại">${icon('chevronLeft')}</button><div><h1>Lịch sử thao tác</h1><p>Công ty TNHH Thú y An Phát</p></div></header>`;
  let body;
  if (kind === 'loading') body = centerLoading({ material: true });
  else if (kind === 'error') body = emptyState({ tone: 'danger', header: [emptyMedia('alert'), emptyTitle('Không thể tải lịch sử thao tác'), emptyDesc('Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.')], content: `${gap(32)}${button('Thử lại')}` });
  else if (kind === 'empty') body = emptyState({ header: [emptyMedia('history'), emptyTitle('Chưa có lịch sử thao tác nào'), emptyDesc('Các thay đổi của KH & NCC sẽ xuất hiện tại đây.')] });
  else body = timeline(ENTRIES);
  return `<div class="t3-page mh">${head}${body}</div>`;
}
```

`styles/history-mobile.css:1-33`

```css
/* PT-12 Lịch sử thao tác — iPhone "Dòng thời gian" (app/history-mobile.js). Token Mosaic, tiền tố mh-. */
.mh { background: #F6F8F9 /*surface-canvas*/; }
.mh button { font-family: inherit; cursor: pointer; }
.mh :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.mh h1, .mh h2, .mh p { margin: 0; }
.mh-mono { font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-weight: 500; }
.mh-bar { flex: 0 0 auto; display: flex; align-items: center; gap: 4px; min-height: 60px; padding: 4px 8px 4px 4px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.mh-bar h1 { font-size: 18px /*fs-h3*/; line-height: 26px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mh-bar p { font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mh-back { display: grid; place-items: center; width: 44px; height: 44px; padding: 0; border: 0; border-radius: 999px /*radius-pill*/; background: transparent; color: #0E1116 /*text-primary*/; font-size: 24px; }
.mh-scroll { flex: 1; min-height: 0; overflow-y: auto; padding: 8px 16px 24px; }
.mh-month { position: sticky; top: -8px; z-index: 1; margin: 0 -16px; padding: 12px 20px 8px; background: #F6F8F9 /*surface-canvas*/; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 700; color: #4A535E /*text-secondary*/; }
.mh-tl { position: relative; margin: 0 0 8px; padding: 0; list-style: none; }
.mh-tl::before { content: ""; position: absolute; top: 8px; bottom: 8px; left: 15px; width: 2px; background: #E5E8EB /*border-default*/; }
.mh-ev { position: relative; display: flex; gap: 12px; padding: 6px 0; }
.mh-dot { position: relative; z-index: 1; display: grid; place-items: center; flex: 0 0 32px; width: 32px; height: 32px; margin: -2px; border: 2px solid #F6F8F9 /*surface-canvas*/; border-radius: 999px /*radius-pill*/; box-sizing: content-box; background: #EBF4EE /*surface-brand*/; color: #2F7A3A /*action-primary-default*/; font-size: 16px; }
.mh-ev--deactivate .mh-dot, .mh-ev--delete .mh-dot { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.mh-ev--update .mh-dot { background: #F1F3F5 /*neutral-150*/; color: #4A535E /*text-secondary*/; }
.mh-card { flex: 1; min-width: 0; padding: 12px 14px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.mh-h { display: flex; align-items: baseline; gap: 8px; }
.mh-h b { flex: 1; font-size: 14px /*fs-md*/; line-height: 20px; font-weight: 700; color: #0E1116 /*text-primary*/; }
.mh-h time { flex: 0 0 auto; font-size: 12px /*fs-xs*/; color: #4A535E /*text-secondary*/; }
.mh-ch { display: flex; flex-direction: column; gap: 6px; margin: 8px 0 0; padding: 0; list-style: none; }
.mh-ch li { display: flex; flex-direction: column; gap: 2px; }
.mh-lbl { font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mh-v { display: flex; flex-wrap: wrap; align-items: center; gap: 4px 6px; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; }
.mh-v .icon { font-size: 14px; color: #6B7480 /*icon-secondary*/; }
.mh-before { color: #4A535E /*text-secondary*/; text-decoration: line-through; }
.mh-after { font-weight: 600; color: #0E1116 /*text-primary*/; }
.mh-v em { padding: 0 6px; border-radius: 999px /*radius-pill*/; background: #F1F3F5 /*neutral-150*/; font-style: normal; font-size: 11px /*fs-label-sm*/; line-height: 16px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.mh-reason { margin-top: 8px !important; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 500; font-style: italic; color: #4A535E /*text-secondary*/; }
.mh-by { display: inline-flex; align-items: center; gap: 4px; margin-top: 8px; font-size: 12px /*fs-xs*/; line-height: 18px; font-weight: 500; color: #4A535E /*text-secondary*/; }
.mh-by .icon { font-size: 13px; }
```


### Rule `t3.css` dùng chung mà code trên dùng (không có widget DS tương ứng)

`styles/t3.css:13-15`

```css
.t3-page { position: relative; flex: 1; min-height: 0; display: flex; flex-direction: column; background: #F6F8F9 /*surface-canvas*/; }
.t3-page button { font-family: inherit; }
.t3-page :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
```

`styles/t3.css:20-20`

```css
.t3-gap { display: block; flex: 0 0 auto; }
```

`styles/t3.css:120-121`

```css
.t3-badge { display: inline-flex; flex: 0 0 auto; align-self: flex-start; padding: 6px 10px; border-radius: 999px /*radius-pill*/; font-size: 13px /*fs-sm*/; line-height: 20px; font-weight: 600; white-space: nowrap; }
.t3-badge--sm { padding: 2px 8px; font-size: 12px /*fs-xs*/; line-height: 18px; }
```

`styles/t3.css:239-239`

```css
.t3-form { flex: 1; min-height: 0; display: flex; flex-direction: column; }
```

`styles/t3.css:321-321`

```css
.t3-form--center { justify-content: center; }
```

`styles/t3.css:378-379`

```css
.t3-btn--lead { padding-left: 12px; }
.t3-btn--trail .icon { order: 2; }
```

`styles/t3.css:417-417`

```css
.t3-confirm { display: flex; flex-direction: column; padding: 8px 16px 16px; }
```

`styles/t3.css:535-535`

```css
.sh-app[data-device="iphone"][data-layout="bare"] .t3-form > .t3-dbar { padding-bottom: 50px; }   /* PT-10 ngoài khung: SafeArea 34 */
```


### Web

`app/detail-web.js:1-198`

```js
// PT-07 Hồ sơ KH & NCC — bố cục web ≥ 1024 "Hai cột" (người dùng chọn qua /impeccable live, 2026-11-27).
// Toàn trang (không chia cột với danh sách — khớp bảng PT-01 web). Đầu trang: đường dẫn "‹ KH & NCC / Hồ sơ KH & NCC", avatar, tên,
// "Loại · Vai trò" + trạng thái, dòng SĐT · email · MST; nút "Lịch sử thao tác", "Thao tác ▾", "Chỉnh sửa" (nút chính).
// Thân: trái = Thông tin, Hóa đơn / thuế, Địa chỉ giao hàng, Ghi chú (luôn mở); phải = Công nợ, Người liên hệ, Chương trình ưu đãi,
// Lịch sử nhập hàng. Lệch so với Flutter: bỏ thẻ đóng / mở, bỏ hàng nút đáy, "Chỉnh sửa" thành nút chính, "Lịch sử thao tác" lên đầu trang.
// Chữ lấy đúng detail.js. iPhone giữ detailPage (detail.js). CSS: styles/detail-web.css (tiền tố wd-).
import { icon } from '../shared/icons.js';
import { banner, button, esc, initials, skeleton } from './ds.js';
import { addMethodMenu } from './contacts-web.js';
import { DETAILS, ERRORS, errorBody, invoiceBadge, missingDescription, sheetActions } from './detail.js';

const roleText = (r) => (r.includes('customer') && r.includes('supplier') ? 'KH & NCC' : r.includes('customer') ? 'Khách hàng' : r.includes('supplier') ? 'Nhà cung cấp' : 'Chưa có vai trò');
const kv = (rows) => `<dl class="wd-kv">${rows.map(([k, v, mono]) => `<div><dt>${esc(k)}</dt><dd${mono && v ? ' class="wd-mono"' : ''}>${v ? esc(v) : '<span class="wd-dash">—</span>'}</dd></div>`).join('')}</dl>`;
const tag = (text, tone) => `<span class="wd-tag wd-tag--${tone}">${esc(text)}</span>`;
const link = (t, ic = 'chevronRight') => `<button type="button" class="wd-link">${t}${icon(ic)}</button>`;
const card = (title, ic, body, extra = '') => `<section class="wd-card"><header><h2>${icon(ic)}${esc(title)}</h2>${extra}</header>${body}</section>`;
const crumb = `<nav class="wd-crumb" aria-label="Đường dẫn"><button type="button">${icon('chevronLeft')}KH &amp; NCC</button><span>/</span><b>Hồ sơ KH &amp; NCC</b></nav>`;

/** "Thao tác ▾" mở menu thả xuống ngay dưới nút (chọn qua /impeccable live, 2026-11-27) — thay sheet "Thao tác hồ sơ" + "Hủy" trên web. */
function actionMenu(d) {
  const a = sheetActions(d);
  const inactive = d.status === 'inactive';
  const item = (ic, tone, t, sub) => `<button type="button" role="menuitem" class="wd-mi wd-mi--${tone}"><span class="wd-mi__ic">${icon(ic)}</span><span class="wd-mi__t"><b>${esc(t)}</b><small>${esc(sub)}</small></span></button>`;
  const top = [
    a.transform && item('building', 'neutral', 'Chuyển thành tổ chức', 'Chuyển hồ sơ cá nhân hiện tại sang hồ sơ tổ chức.'),
    a.toggle && (inactive ? item('power', 'neutral', 'Kích hoạt lại', 'Cho phép sử dụng lại trong hệ thống.') : item('pause', 'neutral', 'Ngừng hoạt động', 'Tạm ngừng sử dụng trong hệ thống.')),
  ].filter(Boolean).join('');
  const del = a.del ? item('trash', 'danger', 'Xóa hồ sơ', 'Xóa mềm, không hiển thị trong danh sách.') : '';
  return `<div class="wd-menu" role="menu" aria-label="Thao tác hồ sơ">${top}${top && del ? '<hr>' : ''}${del}</div>`;
}

function head(d, menuOpen = false) {
  const st = d.status === 'active' ? '<span class="wd-status wd-status--on"><i></i>Đang hoạt động</span>' : '<span class="wd-status wd-status--off"><i></i>Ngừng hoạt động</span>';
  const phone = d.type === 'person' ? d.person.phone : d.org.phone;
  const email = d.type === 'person' ? d.person.email : d.org.email;
  const quick = [phone && `${icon('phone')}<span class="wd-mono">${esc(phone)}</span>`, email && `${icon('mail')}<span>${esc(email)}</span>`, d.taxCode && `<span>MST <span class="wd-mono">${esc(d.taxCode)}</span></span>`].filter(Boolean);
  const acts = d.system
    ? `<div class="wd-acts">${button('Lịch sử thao tác', { variant: 'secondary', cls: 'wd-b' })}</div>`
    : `<div class="wd-acts">${button('Lịch sử thao tác', { variant: 'secondary', cls: 'wd-b' })}<span class="wd-menuwrap">${button('Thao tác', { variant: 'secondary', cls: `wd-b${menuOpen ? ' is-open' : ''}`, attrs: `aria-haspopup="menu" aria-expanded="${menuOpen}"` }).replace('</span></button>', `</span>${icon(menuOpen ? 'chevronUp' : 'chevronDown')}</button>`)}${menuOpen ? actionMenu(d) : ''}</span>${button('Chỉnh sửa', { cls: 'wd-b', disabled: !d.actions.includes('update') })}</div>`;
  return `<header class="wd-head">${crumb}<div class="wd-head__row"><span class="wd-av">${esc(initials(d.name))}</span>
    <div class="wd-head__t"><h1>${esc(d.name)}</h1><p>${d.type === 'person' ? 'Cá nhân' : 'Tổ chức'} · ${esc(roleText(d.roles))} ${st}</p>
    ${quick.length ? `<p class="wd-quick">${quick.join('<span class="wd-sep"></span>')}</p>` : ''}</div>${acts}</div></header>`;
}

// ---------------------------------------------------------------- khối

function mainInfo(d) {
  const p = d.person; const o = d.org;
  return d.type === 'person'
    ? card('Thông tin cá nhân', 'user', kv([['Danh xưng', p.title], ['Họ và tên', p.fullName], ['Tên thường gọi', p.nickname], ['SĐT chính', p.phone, true], ['SĐT phụ', p.phone2, true], ['Email', p.email]]))
    : card('Thông tin tổ chức', 'building', kv([['Loại tổ chức', o.type], ['Tên tổ chức', o.name], ['Tên viết tắt', o.shortName], ['Tên quốc tế', o.intlName], ['SĐT chính', o.phone, true], ['Email', o.email]]));
}
function invoiceCard(d) {
  const b = invoiceBadge(d);
  return card('Hóa đơn / thuế', 'receipt', kv([['MST', d.taxCode, true], ['Tên xuất hóa đơn', d.invoice.name], ['Email nhận hóa đơn', d.invoice.email], ['Địa chỉ xuất hóa đơn', d.invoice.address]]), b ? tag(b, 'danger') : '');
}
function deliveryCard(d) {
  const x = d.delivery;
  const empty = !x.province && !x.commune && !x.address;
  return card('Địa chỉ giao hàng', 'mapPin', kv([['Tỉnh / Thành phố', x.province], ['Xã / Phường', x.commune], ['Địa chỉ chi tiết', x.address]]), empty ? tag('Chưa có', 'warning') : '');
}
const noteCard = (d) => card('Ghi chú', 'stickyNote', d.note ? `<p class="wd-note">${esc(d.note)}</p>` : '<p class="wd-note wd-dash">—</p>', d.note ? '' : tag('Chưa có', 'warning'));

function receivableCard(d, loading) {
  if (loading) return card('Công nợ', 'wallet', `${skeleton(32, { w: '60%', radius: 4 })}<i class="t3-gap" style="height:8px"></i>${skeleton(14, { w: '40%', radius: 4 })}`);
  const r = d.receivable || {};
  const body = r.owed
    ? `<p class="wd-amt-lg wd-mono">${esc(r.owed)}</p><p class="wd-sub">Còn nợ · ${r.orders} đơn</p>${r.overdue > 0 ? `<p class="wd-due">${icon('alert')}Quá hạn ${r.overdue} ngày</p>` : ''}`
    : '<p class="wd-sub">Không còn nợ</p>';
  return card('Công nợ', 'wallet', body, link('Xem'));
}
function contactsCard(d, addMenu = false) {
  const n = d.contacts.length;
  const list = n ? `<ul class="wd-contacts">${[...d.contacts].sort((a, b) => (b.primary ? 1 : 0) - (a.primary ? 1 : 0)).slice(0, 2).map((c) => `<li><span class="wd-av wd-av--sm">${esc(initials(c.name))}</span><div><b>${esc(c.name)}${c.primary ? ' <em>Chính</em>' : ''}</b><small>${[c.role && esc(c.role), c.phone && `<span class="wd-mono">${esc(c.phone)}</span>`, c.email && esc(c.email)].filter(Boolean).join(' · ')}</small></div></li>`).join('')}</ul>`
    : '<p class="wd-sub">Chưa có người liên hệ.</p>';
  return card('Người liên hệ', 'users', `${list}<div class="wd-cardfoot"><span class="wd-menuwrap">${link('Thêm người liên hệ', 'plusCircle')}${addMenu ? addMethodMenu('wd-menu--left') : ''}</span>${link(n ? `Xem tất cả (${n})` : 'Tất cả')}</div>`, n ? `<span class="wd-count">${n}</span>` : tag('Chưa có', 'warning'));
}
function programsCard(list, { loading, error }) {
  let body;
  if (loading) body = skeleton(44, { radius: 4 });
  else if (error) body = `<div class="wd-inline"><p class="wd-sub">Không tải được chương trình ưu đãi.</p>${button('Thử lại', { variant: 'tertiary', size: 'small' })}</div>`;
  else if (!list.length) body = `<p class="wd-sub">Chưa có chương trình đang chạy.</p><div class="wd-cardfoot">${link('Tạo chương trình', 'plus')}</div>`;
  else {
    body = `<ul class="wd-rows">${list.map((p) => `<li><div><b>${esc(p.name)}</b><small>${esc(p.kind)}</small>${p.progress
      ? `<span class="wd-prog"><span class="wd-prog__bar"><i style="width:${Math.min(1, p.progress[0]) * 100}%"></i></span><span class="wd-mono">${esc(p.progress[1])}</span></span>`
      : `<small>${esc(p.summary)}</small>`}</div><span class="wd-tag wd-tag--${p.status[1]}">${esc(p.status[0])}</span></li>`).join('')}</ul>`;
  }
  return card('Chương trình ưu đãi', 'tag', body, link('Xem tất cả'));
}
function receiptsCard(list, { loading }) {
  let body;
  if (loading) body = `${skeleton(40, { radius: 4 })}<i class="t3-gap" style="height:8px"></i>${skeleton(40, { radius: 4 })}`;
  else if (!list.length) body = '<p class="wd-sub">Chưa có lịch sử nhập hàng từ nhà cung cấp này.</p>';
  else body = `<ul class="wd-rows">${list.map((r) => `<li><div><b class="wd-mono">${esc(r.no)}</b><small>${esc(r.date)} · ${r.lines} dòng (${r.lots} lô)</small></div><span class="wd-mono wd-amt">${esc(r.total)}</span></li>`).join('')}</ul>`;
  return card('Lịch sử nhập hàng', 'download', body, list.length && !loading ? link('Xem tất cả') : '');
}

// ---------------------------------------------------------------- trang

function loadedBody(d, o) {
  const notes = [];
  if (d.status === 'inactive') notes.push(banner('warning', 'KH & NCC này sẽ không được chọn cho giao dịch mới.'));
  const desc = missingDescription(d);
  if (d.system) notes.push(banner('info', 'Đối tác hệ thống, dùng cho phiếu nhận mua lẻ. Không sửa hoặc xoá được.'));
  else if (desc && d.status === 'active') notes.push(banner('warning', 'Hồ sơ còn thiếu thông tin', desc));
  const left = [mainInfo(d), invoiceCard(d), deliveryCard(d), noteCard(d)];
  const right = [];
  if (!d.system && d.roles.includes('customer')) right.push(receivableCard(d, o.blocksLoading));
  if (d.type === 'organization') right.push(contactsCard(d, o.addMenu));
  if (!d.system && d.roles.includes('supplier')) {
    right.push(programsCard(d.programs || [], { loading: o.blocksLoading, error: o.programsError }), receiptsCard(d.receipts || [], { loading: o.blocksLoading }));
  }
  const cols = right.length
    ? `<div class="wd-cols"><div class="wd-stack">${left.join('')}</div><div class="wd-stack">${right.join('')}</div></div>`
    : `<div class="wd-cols wd-cols--one"><div class="wd-stack">${left.join('')}</div></div>`;
  return `${head(d, o.menu)}<div class="wd-scroll"${o.scrollEnd ? ' data-scroll-end' : ''}><div class="wd-wrap">${notes.length ? `<div class="wd-notes">${notes.join('')}</div>` : ''}${cols}</div></div>`;
}

function loadingBody() {
  const sk = (h, w = '100%', r = 4) => skeleton(h, { w, radius: r });
  const box = (n) => `<section class="wd-card">${sk(18, '40%')}<i class="t3-gap" style="height:16px"></i>${Array.from({ length: n }, () => sk(14, '80%')).join('<i class="t3-gap" style="height:12px"></i>')}</section>`;
  return `<header class="wd-head">${crumb}<div class="wd-head__row">${sk(56, '56px', 28)}<div class="wd-head__t">${sk(22, '280px')}<i class="t3-gap" style="height:8px"></i>${sk(14, '180px')}</div></div></header>
    <div class="wd-scroll"><div class="wd-wrap"><div class="wd-cols"><div class="wd-stack">${box(4)}${box(3)}</div><div class="wd-stack">${box(2)}${box(2)}</div></div></div></div>`;
}

export function detailPageWeb(o) {
  let body;
  if (o.kind === 'loading') body = loadingBody();
  else if (ERRORS[o.kind]) body = `<header class="wd-head wd-head--bare">${crumb}</header><div class="t3-form t3-form--center">${errorBody(o.kind)}</div>`;
  else body = loadedBody(DETAILS[o.id], o);
  return `<div class="t3-page wd">${body}</div>`;
}

// ---------------------------------------------------------------- Hộp xác nhận web — liệt kê hệ quả (chọn qua /impeccable live, 2026-11-27)
// Mẫu chung: tiêu đề + nút Đóng; các dòng hệ quả (icon theo tone); [banner]; "+ Thêm lý do (không bắt buộc)" thu gọn (mở ô lý do 0/200);
// nút canh phải "Hủy" | nút xác nhận theo tone (cảnh báo / nguy hiểm — không dùng nút xanh cho thao tác phá).
export function confirmDialogWeb({ title, items, warn = '', confirm, tone, reason = true }) {
  const li = ([cls, ic, text]) => `<li class="is-${cls}">${icon(ic)}${esc(text)}</li>`;
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog wdc" role="alertdialog" aria-modal="true" aria-label="${esc(title)}">
    <header class="wdc-top"><h2>${esc(title)}</h2><button type="button" class="wpc-x" aria-label="Đóng">${icon('close')}</button></header>
    <div class="wdc-body"><ul class="wdc-list">${items.map(li).join('')}</ul>
      ${warn ? `<div class="wdc-warn">${warn}</div>` : ''}${reason ? `<button type="button" class="wdc-add" aria-expanded="false">${icon('plus')}Thêm lý do (không bắt buộc)</button>` : ''}</div>
    <footer class="wdc-foot">${button('Hủy', { variant: 'secondary' })}${button(confirm, { tone })}</footer>
  </section></div>`;
}

/** "Ngừng hoạt động KH & NCC?" — primaryOf → banner liên hệ chính. */
export const deactivateDialogWeb = (primaryOf = null) => confirmDialogWeb({
  title: 'Ngừng hoạt động KH & NCC?',
  items: [['off', 'ban', 'KH & NCC này sẽ không còn được chọn cho giao dịch mới.'], ['keep', 'check', 'Hồ sơ và lịch sử vẫn được giữ lại.']],
  warn: primaryOf ? banner('warning', '', `Người này đang là liên hệ chính của “${primaryOf}”. Sau khi ngừng hoạt động, tổ chức sẽ không còn người liên hệ chính.`) : '',
  confirm: 'Ngừng hoạt động',
  tone: 'warning',
});

/** "Xóa hồ sơ KH & NCC?" */
export const softDeleteDialogWeb = () => confirmDialogWeb({
  title: 'Xóa hồ sơ KH & NCC?',
  items: [['del', 'trash', 'Hồ sơ sẽ bị xóa khỏi danh sách làm việc và không còn được chọn cho giao dịch mới.'], ['keep', 'check', 'Thao tác này không xóa giao dịch hoặc chứng từ đã phát sinh.']],
  confirm: 'Xóa hồ sơ',
  tone: 'danger',
});

// ---------------------------------------------------------------- Hộp cảnh báo canh trái (chọn qua /impeccable live, 2026-11-27)
// Biểu tượng tròn theo tone bên trái + tiêu đề + câu mô tả, một nút Đóng, nút canh phải. Dùng cho "Kích hoạt lại KH & NCC?".
export function alertDialogWeb({ ic, tone, title, desc, actions }) {
  return `<div class="sh-scrim sh-scrim--dialog"><section class="t3-dialog wrc" role="alertdialog" aria-modal="true" aria-label="${esc(title)}">
    <div class="wrc-top"><span class="wrc-ic wrc-ic--${tone}">${icon(ic)}</span><div><h2>${esc(title)}</h2>${desc}</div><button type="button" class="wpc-x" aria-label="Đóng">${icon('close')}</button></div>
    <footer class="wdc-foot">${actions}</footer></section></div>`;
}

/** "Kích hoạt lại KH & NCC?" */
export const reactivateDialogWeb = () => alertDialogWeb({
  ic: 'power', tone: 'success', title: 'Kích hoạt lại KH & NCC?',
  desc: '<p>KH &amp; NCC này sẽ có thể được chọn lại cho giao dịch mới.</p>',
  actions: `${button('Hủy', { variant: 'secondary' })}${button('Kích hoạt lại')}`,
});

/** "Không thể xóa hồ sơ" (có giao dịch). canDeactivate → thêm câu gợi ý + nút "Ngừng hoạt động". */
export const deleteBlockedDialogWeb = (canDeactivate) => alertDialogWeb({
  ic: 'alert', tone: 'warning', title: 'Không thể xóa hồ sơ',
  desc: `<p>KH &amp; NCC đã phát sinh giao dịch hoặc chứng từ liên quan nên không thể xóa.</p>${canDeactivate ? '<p>Bạn có thể ngừng hoạt động để tránh sử dụng trong giao dịch mới.</p>' : ''}`,
  actions: canDeactivate ? `${button('Quay lại', { variant: 'secondary' })}${button('Ngừng hoạt động', { tone: 'warning' })}` : button('Quay lại', { variant: 'secondary' }),
});

/** "Không thể xóa hồ sơ" (đang là liên hệ chính của tổ chức khác). */
export const deletePrimaryBlockedDialogWeb = (org) => alertDialogWeb({
  ic: 'trash', tone: 'danger', title: 'Không thể xóa hồ sơ',
  desc: `<p>Hồ sơ này đang là người liên hệ chính của “${esc(org)}”. Hãy đổi hoặc gỡ người liên hệ chính trước khi xóa hồ sơ.</p>`,
  actions: `${button('Đóng', { variant: 'secondary' })}${button('Xem tổ chức')}`,
});

/** "Không thể chuyển thành tổ chức" (đang là liên hệ chính của tổ chức khác). */
export const transformPrimaryBlockedDialogWeb = (org) => alertDialogWeb({
  ic: 'building', tone: 'warning', title: 'Không thể chuyển thành tổ chức',
  desc: `<p>Hồ sơ này đang là người liên hệ chính của “${esc(org)}”. Hãy đổi người liên hệ chính của tổ chức trước khi thực hiện chuyển đổi.</p>`,
  actions: `${button('Đóng', { variant: 'secondary' })}${button('Xem tổ chức')}`,
});
```

`styles/detail-web.css:1-151`

```css
/* PT-07 web ≥ 1024 "Hai cột" (app/detail-web.js). Chỉ token c45-v2; tiền tố wd-. */
.wd { background: #F6F8F9 /*surface-canvas*/; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; font-feature-settings: 'tnum'; }
.wd button { font-family: inherit; }
.wd .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wd :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wd-mono { font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-size: 13px; }
.wd-dash { color: #6B7480 /*text-muted*/; }
.wd-scroll { flex: 1; min-height: 0; overflow: auto; }
.wd-wrap { max-width: 1120px; margin: 0 auto; padding: 24px 32px 32px; display: flex; flex-direction: column; gap: 16px; }
.wd-notes { display: flex; flex-direction: column; gap: 8px; }

/* đầu trang */
.wd-head { flex: 0 0 auto; padding: 12px 32px 20px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wd-head--bare { padding-bottom: 12px; }
.wd-head--bare .wd-crumb { margin-bottom: 0; }
.wd-crumb { display: flex; align-items: center; gap: 8px; margin-bottom: 12px; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wd-crumb button { display: inline-flex; align-items: center; gap: 2px; margin-left: -6px; padding: 2px 6px; border: 0; border-radius: 6px; background: transparent; color: #26612F /*text-brand*/; font-size: 13px; font-weight: 600; cursor: pointer; }
.wd-crumb button:hover { background: #EBF4EE /*surface-success*/; }
.wd-crumb b { font-weight: 600; color: #0E1116 /*text-primary*/; }
.wd-head__row { display: flex; align-items: center; gap: 16px; }
.wd-av { display: grid; place-items: center; width: 56px; height: 56px; flex: 0 0 auto; border-radius: 50%; background: #EBF4EE /*surface-success*/; color: #26612F /*text-brand*/; font-size: 20px; font-weight: 700; }
.wd-av--sm { width: 36px; height: 36px; font-size: 13px; }
.wd-head__t { flex: 1; min-width: 0; }
.wd-head__t h1 { margin: 0; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; }
.wd-head__t p { display: flex; align-items: center; flex-wrap: wrap; gap: 10px; margin: 0; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wd-quick { margin-top: 6px !important; color: #0E1116 /*text-primary*/ !important; }
.wd-quick .icon { color: #4A535E /*text-secondary*/; font-size: 14px; }
.wd-quick > span:not(.wd-sep), .wd-quick { gap: 6px; }
.wd-sep { width: 1px; height: 14px; background: #D0D5DA /*border-strong*/; }
.wd-status { display: inline-flex; align-items: center; gap: 6px; font-weight: 600; }
.wd-status i { width: 8px; height: 8px; border-radius: 50%; background: currentColor; }
.wd-status--on { color: #2F7A3A /*text-success*/; }
.wd-status--off { color: #935A0A /*text-warning*/; }
.wd-status--off i { background: transparent; box-shadow: inset 0 0 0 2px currentColor; }
.wd-acts { display: flex; gap: 8px; align-self: flex-start; }
.wd-acts .wd-b { height: 40px; padding: 0 14px; }
.wd-acts .wd-b .icon { font-size: 16px; }

/* thân */
.wd-cols { display: grid; grid-template-columns: minmax(0, 1.5fr) minmax(0, 1fr); gap: 16px; align-items: start; }
.wd-cols--one { grid-template-columns: minmax(0, 720px); }
.wd-stack { display: flex; flex-direction: column; gap: 16px; }
.wd-card { padding: 16px 20px 20px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.wd-card > header { display: flex; align-items: center; gap: 8px; margin-bottom: 12px; }
.wd-card h2 { flex: 1; display: flex; align-items: center; gap: 8px; margin: 0; font-size: 15px; line-height: 22px; font-weight: 700; }
.wd-card h2 .icon { color: #4A535E /*text-secondary*/; font-size: 16px; }
.wd-count { padding: 0 7px; border-radius: 999px /*radius-pill*/; background: #E5E8EB /*surface-subtle*/; font-size: 12px; line-height: 20px; color: #4A535E /*text-secondary*/; }
.wd-tag { padding: 0 8px; border-radius: 999px /*radius-pill*/; font-size: 12px; line-height: 22px; font-weight: 600; white-space: nowrap; }
.wd-tag--danger { background: #F8ECEC /*surface-danger*/; color: #B53232 /*text-danger*/; }
.wd-tag--warning { background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.wd-tag--info { background: #EBF0F8 /*surface-info*/; color: #2559C4 /*text-info*/; }
.wd-tag--success { background: #EBF4EE /*surface-success*/; color: #2F7A3A /*text-success*/; }
.wd-link { display: inline-flex; align-items: center; gap: 4px; padding: 0; border: 0; background: none; color: #26612F /*text-brand*/; font-size: 13px; font-weight: 600; cursor: pointer; }
.wd-link:hover { text-decoration: underline; text-underline-offset: 3px; }
.wd-link .icon { font-size: 14px; }
.wd-kv { display: grid; grid-template-columns: 1fr 1fr; gap: 12px 20px; margin: 0; }
.wd-kv dt { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wd-kv dd { margin: 0; font-weight: 600; overflow-wrap: anywhere; }
.wd-note { margin: 0; }
.wd-sub { margin: 0; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wd-amt-lg { margin: 0; font-size: 24px; line-height: 32px; font-weight: 600; }
.wd-due { display: inline-flex; align-items: center; gap: 6px; margin: 6px 0 0; color: #935A0A /*text-warning*/; font-size: 13px; font-weight: 600; }
.wd-contacts, .wd-rows { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; }
.wd-contacts { gap: 12px; }
.wd-contacts li { display: flex; align-items: center; gap: 12px; }
.wd-contacts li > div { display: flex; flex-direction: column; min-width: 0; }
.wd-contacts b { font-weight: 600; }
.wd-contacts em { margin-left: 4px; padding: 0 6px; border-radius: 999px /*radius-pill*/; background: #EBF4EE /*surface-brand*/; color: #26612F /*text-brand*/; font-style: normal; font-size: 11px; line-height: 18px; }
.wd-contacts small, .wd-rows small { font-size: 12px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wd-cardfoot { display: flex; justify-content: space-between; margin-top: 14px; padding-top: 12px; border-top: 1px solid #E5E8EB /*border-default*/; }
.wd-rows li { display: flex; align-items: center; gap: 12px; padding: 10px 0; border-top: 1px solid #E5E8EB /*border-default*/; }
.wd-rows li:first-child { padding-top: 0; border-top: 0; }
.wd-rows li > div { flex: 1; min-width: 0; display: flex; flex-direction: column; }
.wd-rows b { font-weight: 600; }
.wd-amt { font-weight: 600; white-space: nowrap; }
.wd-prog { display: flex; align-items: center; gap: 8px; margin-top: 4px; font-size: 12px; }
.wd-prog__bar { flex: 1; height: 6px; border-radius: 3px; background: #E5E8EB /*surface-subtle*/; overflow: hidden; }
.wd-prog__bar i { display: block; height: 100%; background: #2F7A3A /*action-primary-default*/; }
.wd-inline { display: flex; align-items: center; justify-content: space-between; gap: 8px; }

/* "Thao tác ▾" — menu thả xuống (actionMenu) */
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

/* Hộp xác nhận liệt kê hệ quả (confirmDialogWeb: Ngừng hoạt động, Xóa hồ sơ) */
.wdc { max-width: 460px; overflow: hidden; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; }
.wdc button { font-family: inherit; }
.wdc .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wdc :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wdc-top { display: flex; align-items: center; gap: 12px; padding: 18px 12px 0 24px; }
.wdc-top h2 { flex: 1; margin: 0; font-size: 18px; line-height: 26px; font-weight: 700; letter-spacing: -0.2px; }
.wdc-body { padding: 16px 24px 20px; }
.wdc-list { list-style: none; margin: 0; padding: 0; display: flex; flex-direction: column; gap: 10px; }
.wdc-list li { display: flex; align-items: flex-start; gap: 10px; }
.wdc-list .icon { margin-top: 3px; font-size: 16px; }
.wdc-list .is-off .icon { color: #935A0A /*text-warning*/; }
.wdc-list .is-keep .icon { color: #2F7A3A /*text-success*/; }
.wdc-list .is-del .icon { color: #B53232 /*text-danger*/; }
.wdc-warn { margin-top: 16px; }
.wdc-add { display: inline-flex; align-items: center; gap: 6px; margin-top: 16px; padding: 4px 0; border: 0; background: none; color: #26612F /*text-brand*/; font-size: 13px; font-weight: 600; cursor: pointer; }
.wdc-add:hover { text-decoration: underline; text-underline-offset: 3px; }
.wdc-foot { display: flex; justify-content: flex-end; gap: 8px; padding: 12px 24px; border-top: 1px solid #E5E8EB /*border-default*/; }
.wdc-foot .t3-btn { height: 40px; }
.wdc-foot .t3-btn--primary.t3-btn--warning { background: #935A0A /*warning-500*/; }
.wdc-foot .t3-btn--primary.t3-btn--warning:hover { background: #70450C /*warning-800*/; }

/* ---------- PT-12 Lịch sử thao tác — dòng thời gian (app/history-web.js) */
.wh { background: #F6F8F9 /*surface-canvas*/; color: #0E1116 /*text-primary*/; font-size: 14px; line-height: 22px; font-weight: 500; font-feature-settings: 'tnum'; }
.wh button { font-family: inherit; }
.wh .icon { width: 1em; height: 1em; flex: 0 0 auto; }
.wh :focus-visible { outline: 2px solid #2F7A3A /*focus-ring*/; outline-offset: 2px; }
.wh-mono { font-family: "JetBrains Mono",ui-monospace,SFMono-Regular,Menlo,monospace /*font-mono*/; font-size: 12.5px; }
.wh-head { flex: 0 0 auto; padding: 12px 32px 16px; background: #FFFFFF /*surface-default*/; border-bottom: 1px solid #E5E8EB /*border-default*/; }
.wh-crumb button { display: inline-flex; align-items: center; gap: 2px; margin: 0 0 8px -6px; padding: 2px 6px; border: 0; border-radius: 6px; background: transparent; color: #26612F /*text-brand*/; font-size: 13px; font-weight: 600; cursor: pointer; }
.wh-crumb button:hover { background: #EBF4EE /*surface-success*/; }
.wh-head h1 { margin: 0; font-size: 22px; line-height: 32px; font-weight: 700; letter-spacing: -0.3px; }
.wh-head p { margin: 0; font-size: 13px; color: #4A535E /*text-secondary*/; }
.wh-scroll { flex: 1; min-height: 0; overflow: auto; }
.wh-col { max-width: 760px; margin: 0 auto; padding: 24px 32px 40px; }
.wh-month { margin: 0 0 12px; font-size: 12px; line-height: 18px; font-weight: 600; color: #4A535E /*text-secondary*/; }
.wh-tl + .wh-month { margin-top: 8px; }
.wh-tl { position: relative; list-style: none; margin: 0 0 16px; padding: 0; }
.wh-tl::before { content: ''; position: absolute; top: 8px; bottom: 24px; left: 15px; width: 1px; background: #D0D5DA /*border-strong*/; }
.wh-ev { position: relative; display: flex; gap: 16px; padding-bottom: 16px; }
.wh-dot { position: relative; z-index: 1; display: grid; place-items: center; width: 32px; height: 32px; flex: 0 0 auto; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 50%; background: #FFFFFF /*surface-default*/; color: #4A535E /*text-secondary*/; font-size: 15px; }
.wh-ev--deactivate .wh-dot { border-color: #F7D48E /*warning-200*/; background: #F9F1E2 /*surface-warning*/; color: #935A0A /*text-warning*/; }
.wh-ev__b { flex: 1; min-width: 0; padding: 12px 16px; border: 1px solid #D0D5DA /*border-strong*/; border-radius: 12px /*radius-card*/; background: #FFFFFF /*surface-default*/; }
.wh-ev__h { display: flex; align-items: baseline; justify-content: space-between; gap: 12px; }
.wh-ev__h b { font-weight: 700; }
.wh-ev__h time { flex: 0 0 auto; color: #4A535E /*text-secondary*/; }
.wh-ch { list-style: none; margin: 8px 0 0; padding: 0; display: flex; flex-direction: column; gap: 4px; font-size: 13px; }
.wh-ch li { display: flex; align-items: center; flex-wrap: wrap; gap: 6px; }
.wh-ch .icon { font-size: 12px; color: #6B7480 /*text-muted*/; }
.wh-lbl { min-width: 120px; color: #4A535E /*text-secondary*/; }
.wh-before { color: #4A535E /*text-secondary*/; text-decoration: line-through; text-decoration-color: #868E98 /*border-input*/; }
.wh-after { font-weight: 600; }
.wh-ch em { padding: 0 6px; border-radius: 999px /*radius-pill*/; background: #E5E8EB /*surface-subtle*/; font-style: normal; font-size: 11px; line-height: 18px; color: #4A535E /*text-secondary*/; }
.wh-reason { margin: 6px 0 0; font-size: 13px; font-style: italic; color: #4A535E /*text-secondary*/; }
.wh-by { display: inline-flex; align-items: center; gap: 4px; margin-top: 8px; font-size: 12px; color: #4A535E /*text-secondary*/; }

```

`app/history-web.js:1-44`

```js
// PT-12 Lịch sử thao tác — bố cục web ≥ 1024 "Dòng thời gian" (người dùng chọn qua /impeccable live, 2026-11-27).
// Đầu trang: "‹ Hồ sơ KH & NCC" + "Lịch sử thao tác" + tên đối tác. Thân cột 760: nhóm theo tháng ("Tháng 11/2026"), mỗi mục một chấm
// biểu tượng theo loại (ngừng hoạt động tô vàng) + thẻ: tiêu đề | ngày giờ; thay đổi "Nhãn  cũ (gạch) → mới (đậm)", "Thêm mới" / "Đã xóa"
// là nhãn nhỏ; "Lý do: …"; "bởi 3f9a2c1b". Chữ lấy đúng history.js. iPhone giữ historyPage. CSS: styles/detail-web.css (tiền tố wh-).
import { icon } from '../shared/icons.js';
import { button, centerLoading, emptyDesc, emptyMedia, emptyState, emptyTitle, esc, gap } from './ds.js';
import { ENTRIES, actorDisplay, summaryFor } from './history.js';

const TYPE_IC = { create: 'plusCircle', update: 'edit', addContact: 'userPlus', removeContact: 'userX', transform: 'building', deactivate: 'pause', reactivate: 'power', delete: 'trash' };
const month = (at) => { const [y, m] = at.split('-'); return `Tháng ${Number(m)}/${y}`; };

function change(c) {
  const v = c.kind === 'added' ? `<span class="wh-after">${esc(c.after)}</span><em>Thêm mới</em>`
    : c.kind === 'removed' ? `<span class="wh-before">${esc(c.before)}</span><em>Đã xóa</em>`
      : `<span class="wh-before">${esc(c.before)}</span>${icon('arrowRight')}<span class="wh-after">${esc(c.after)}</span>`;
  return `<li><span class="wh-lbl">${esc(c.label)}</span>${v}</li>`;
}

const entry = (e) => `<li class="wh-ev wh-ev--${e.type}"><span class="wh-dot">${icon(TYPE_IC[e.type])}</span><div class="wh-ev__b">
  <div class="wh-ev__h"><b>${esc(summaryFor(e.type, e.changes))}</b><time class="wh-mono">${esc(e.at)}</time></div>
  ${e.changes.length ? `<ul class="wh-ch">${e.changes.map(change).join('')}</ul>` : ''}
  ${e.reason ? `<p class="wh-reason">Lý do: ${esc(e.reason)}</p>` : ''}
  <span class="wh-by">${icon('user')}bởi <span class="wh-mono">${esc(actorDisplay(e.actor))}</span></span></div></li>`;

function timeline(list) {
  const groups = [];
  for (const e of list) {
    const m = month(e.at);
    if (!groups.length || groups[groups.length - 1][0] !== m) groups.push([m, []]);
    groups[groups.length - 1][1].push(e);
  }
  return groups.map(([m, es]) => `<h2 class="wh-month">${esc(m)}</h2><ol class="wh-tl">${es.map(entry).join('')}</ol>`).join('');
}

export function historyPageWeb(kind) {
  let body;
  if (kind === 'loading') body = centerLoading({ material: true });
  else if (kind === 'error') {
    body = emptyState({ tone: 'danger', header: [emptyMedia('alert'), emptyTitle('Không thể tải lịch sử thao tác'), emptyDesc('Không thể kết nối đến máy chủ. Vui lòng kiểm tra lại mạng.')], content: `${gap(32)}${button('Thử lại')}` });
  } else if (kind === 'empty') {
    body = emptyState({ header: [emptyMedia('history'), emptyTitle('Chưa có lịch sử thao tác nào'), emptyDesc('Các thay đổi của KH & NCC sẽ xuất hiện tại đây.')] });
  } else body = `<div class="wh-scroll"><div class="wh-col">${timeline(ENTRIES)}</div></div>`;
  return `<div class="t3-page wh"><header class="wh-head"><nav class="wh-crumb"><button type="button">${icon('chevronLeft')}Hồ sơ KH &amp; NCC</button></nav><h1>Lịch sử thao tác</h1><p>Công ty TNHH Thú y An Phát</p></header>${body}</div>`;
}
```


### Ánh xạ phần tử → Flutter

| Prototype | Flutter |
|---|---|
| `.wd-wrap` | `Scaffold` (Q19) không `appBar`, thân `SingleChildScrollView` đệm 32 ngang, **không** giới hạn 720 |
| `.wd-head` | `PartnerDetailWideHeader`: `PartnerWebCrumbHeader(crumb: 'KH & NCC', current: 'Hồ sơ KH & NCC', leading: avatar, title: …, trailing: nút)` (10-8m), hàng avatar 56 (`PartnerInitialsAvatar`) + tên `fontSize 22 w700` + dòng phụ + `PartnerStatusDot`; dòng nhanh icon 16 + chữ, vạch ngăn 1 × 14 `borderDefault` |
| `.wd-card` | `ProfileBlock(layout: wide)`: `surface` viền `borderStrong` bo `card` đệm 20, đầu icon 18 (`VIcons`) + tiêu đề `bodyDefault` w700, `trailing` phải, khe đầu → thân 12; lề trên = khe giữa khối (Q15), `first: true` tắt |
| `.wd-kv` | `ProfileKeyValueList(rows, layout: wide)`: lưới 2 cột, nhãn `bodySmall` `textSecondary`, giá trị `bodyDefault` w600, "—" `textMuted`; mono → `fontFamily` mono |
| `.wd-tag` | `ProfileBlockTag(label, tone)` (core, Q19): `ProfileBlockTone.success / warning / danger / info` ↔ `wd-tag--*` (nền `successBg` / `warningBg` / `dangerBg` / `infoBg`, chữ `success` / `warning` / `danger` / `info`, caption w600, bo pill) |
| `.wd-link` | `ProfileBlockLink(label, icon)`: `bodySmall` w600 `textBrand` + `VIcon` 16 |
| `.mdd-hero`, `.mdd-quick` | `PartnerDetailHero` (avatar 56, tên `headingH3` 20 w700, dòng phụ, chấm trạng thái), `PartnerQuickLine` (Wrap khe 6 / 16, icon 16 `textSecondary`) |
| `.mdd-sec` / `.mdd-sh` / `.mdd-card` / `.mdd-kv` | `ProfileBlock(layout: narrow)`: tiêu đề nhóm `bodyDefault` w700 ngoài thẻ + `trailing`; thẻ `surface` viền `borderStrong` bo `card`; `ProfileKeyValueList(layout: narrow)` dòng nhãn 120 \| giá trị, gạch mảnh |
| `.mdd-recv` | `CustomerReceivableSummaryCard(layout: narrow)` (feature receivable, `ProfileBlock` không tiêu đề; giữ `Key('wgt_pt07_receivable_card')`) |
| `.mdd-erow` | `PartnerMissingRow(title, subtitle, canEdit, onTap)` |
| `.mdd-warn` | `PartnerMissingBanner(desc, onFill)` |
| `.mdd-foot` | `PartnerDetailFooter` (hai nút đầy ngang, khe 12, `SafeArea`) đặt ở `Scaffold.bottomNavigationBar` (Q19, Q20) |
| `.mda-*` | `PartnerActionsSheet` (thay `PartnerDetailActionSheet`; giữ `Key` ở Global Constraints) |
| `.mdc-*` | `PartnerStatusConfirmSheet(kind: deactivate / reactivate, primaryOf)` (thay sheet ngừng + kích hoạt cũ; giữ `Key`) |
| `.wdc-*` | `showPartnerConsequenceDialog({title, items, Widget? warn, confirmLabel, PartnerTone tone, bool reason = true}) → Future<PartnerConsequenceResult?>` (`reason`) — 10-8o dùng cho "Gỡ người liên hệ?" |
| `.wrc-*` | `showPartnerAlertDialog` (10-8m) |
| `.wh-*`, `.mh-*` | `PartnerHistoryTimeline(entries, layout)`: nhóm tháng (`SliverPersistentHeader` dính ở iPhone), đường dọc 2 `borderDefault`, chấm 28 tròn (`VColors.neutral150` / `warningBg`) + `VIcon(partnerHistoryIcon(type))`, thẻ `surface` viền |

## Bảng "Đang làm gì"

| Thứ bị thay | Đang làm gì | Sau khi sửa | Test giữ hành vi |
|---|---|---|---|
| Thẻ đóng / mở | Bấm mở từng thẻ | Mở sẵn (**đổi có chủ đích**) | `partner_detail_e2e_test` ca mở thẻ viết lại |
| Hàng nút đáy | Chỉnh sửa \| Thao tác (sheet) | iPhone giữ (chuyển vào `bottomNavigationBar`); web nút đầu trang + menu | `partner_detail_action_sheet_test` (đổi tên `partner_actions_sheet_test`), `partner_status_lifecycle_e2e_test` |
| Ngừng / kích hoạt / xoá | Sheet → `PartnerStatusCubit` → toast, `onMutated`; xoá xong về danh sách | Nguyên; web hộp thoại | `partner_status_lifecycle_e2e_test`, `partner_deactivate_confirmation_sheet_test` + `partner_reactivate_confirmation_sheet_test` (gộp thành `partner_status_confirm_sheet_test`), `partner_soft_delete_confirmation_sheet_test` |
| Chặn xoá / chặn chuyển (liên hệ chính) | Sheet → "Xem tổ chức" mở hồ sơ tổ chức | Nguyên; web hộp cảnh báo; web `go`, hẹp `push` | `partner_4w_behavior_preservation_test.dart` nhóm "W7: sheet chặn → Xem tổ chức" (dòng 158); `partner_primary_contact_blocked_sheets_test` |
| Thêm người liên hệ | Sheet 2 lựa chọn → form / chọn từ cá nhân; xong tải lại | Nguyên; web menu chọn trước, flow bỏ qua sheet | `partner_4w_behavior_preservation_test.dart` nhóm "R1-2 — thao tác người liên hệ làm mới danh sách" (dòng 283) |
| Khối Theme 6 / 7 | Công nợ ẩn khi tải / lỗi; chương trình thử lại; phiếu nhập mở chi tiết | Nguyên (web Công nợ có xương khi tải) + lỗi phiếu nhập có "Thử lại" | `partner_detail_customer_section_test`, test khối ở `test/features/receivable`, `test/features/inventory` (grep tên widget) |
| Toast | `VToast.show` → SnackBar ở `ErpTabScaffold`, che hàng nút | Messenger riêng của hồ sơ, nổi trên hàng nút; web góc phải (**sửa README 36**) | ca toast ở Task 3; Task 0 "T0: edit success…" |
| Lịch sử thao tác | Trang đầu 20 dòng, thử lại | Nguyên | `partner_change_history_cubit_test`, `partner_change_history_widgets_test` |

## Review Focus

1. **Web, hồ sơ đối tác hệ thống có vai trò NCC:** không có "Thao tác", "Chỉnh sửa", "Thêm người liên hệ"; vẫn có "Lịch sử thao tác"; không có khối NCC (giữ `!d.system`). Test ở Task 3.
2. **Ngừng hoạt động trên web, gõ lý do 200 ký tự rồi xác nhận:** `deactivate(reason: …)` nhận đúng chuỗi; đóng hộp bằng Esc không gọi RPC. Test ở Task 4.
3. **Xoá hồ sơ mở bằng `go` trên web:** xong về `/partner`, toast hiện ở danh sách (messenger ngoài, Q20), danh sách tải lại một lần. Test ở Task 4.
4. **Khối Công nợ tải lỗi:** không để lại khe trống hai lần ở cột phải / dòng iPhone (README 42; khe nằm trong `ProfileBlock`, Q15). Test **mức trang** ở Task 3.
5. **iPhone chữ to 2.0 ở 320:** hero, dòng nhãn | giá trị, hàng nút đáy không tràn. Test ở Task 3.
6. **Toast ngừng hoạt động (iPhone 390):** hiện **trên** hàng nút đáy, không ở `ErpTabScaffold`; web 1280 nằm góc dưới phải, rộng 360. Test ở Task 3.

---

### Task 0: Test giữ hành vi trên code cũ

**Files:**
- Modify: `apps/erp/test/features/partner/presentation/pages/partner_detail_e2e_test.dart`

- [ ] **Step 1: Viết ca** (theo chữ / `Key`, 390 × 844):

```dart
testWidgets('T0: deactivate with reason calls RPC once and shows toast', …)
testWidgets('T0: delete blocked offers deactivate when active', …)
testWidgets('T0: primary-contact delete block opens the organization', …)
testWidgets('T0: edit success shows the updated toast and calls onMutated', …)
testWidgets('T0: system partner has no action bar', …)
```

- [ ] **Step 2: Chạy, phải xanh trên code cũ** — `cd apps/erp && flutter test test/features/partner/presentation/pages/partner_detail_e2e_test.dart`

### Task 1: Prototype toast (Q5) + ảnh

**Files:**
- Modify: `specs/themes/theme-03/03.design/prototype/html/app/{main.js,detail.js,cases.js}`, `styles/{detail-mobile.css,detail-web.css}`, `README.md`

- [ ] **Step 1:** iPhone: toast đặt trên hàng nút đáy (`bottom: <cao hàng nút> + 8`); web: toast góc dưới phải vùng nội dung, rộng 360, cách mép 24. Sửa mô tả 5 ca `detail__toast-*`; README điểm 35, 36, 38, 41, 42, 43, 44, 48, 49, 76: "sửa ở 10-8n".
- [ ] **Step 2:** `node --test` PASS; `node tools/capture.mjs detail__toast`; chép lại `proto-detail__toast-*` vào `img/10-8n/`.

### Task 2: Khung khối dùng chung + khối Theme 6 / 7

**Files:**
- Create: `apps/erp/lib/core/widgets/profile_block/{profile_block,profile_key_value,profile_block_tag}.dart`
- Modify: `apps/erp/lib/features/receivable/presentation/widgets/customer_receivable_summary_card.dart`, `apps/erp/lib/features/inventory/presentation/supplier_program/supplier_programs_section.dart`, `apps/erp/lib/features/inventory/presentation/goods_receipt/receipt_history_section.dart`
- Test: Create `apps/erp/test/core/widgets/profile_block_test.dart`; Modify test hiện có của ba widget (grep `CustomerReceivableSummaryCard|SupplierProgramsSection|ReceiptHistorySection` trong `test/`)

**Interfaces:**
- Produces:

```dart
enum ProfileBlockLayout { narrow, wide }
class ProfileBlock extends StatelessWidget {
  const ProfileBlock({super.key, required ProfileBlockLayout layout, String? title, VIcons? icon, Widget? trailing, required Widget child, EdgeInsets? padding, bool first = false});
} // narrow: tiêu đề ngoài thẻ; wide: tiêu đề trong thẻ có icon; title null → chỉ thẻ; lề trên = khe giữa khối, first → 0 (Q15)
class ProfileBlockLink extends StatelessWidget { const ProfileBlockLink({super.key, required String label, VIcons icon = VIcons.chevronRight, required VoidCallback onTap, bool leadingIcon = false}); }
enum ProfileBlockTone { success, warning, danger, info }
class ProfileBlockTag extends StatelessWidget { const ProfileBlockTag({super.key, required String label, ProfileBlockTone tone = ProfileBlockTone.info}); }
class ProfileKeyValueRow { const ProfileKeyValueRow(this.label, this.value, {this.mono = false}); }
class ProfileKeyValueList extends StatelessWidget { const ProfileKeyValueList({super.key, required List<ProfileKeyValueRow> rows, required ProfileBlockLayout layout, bool hideEmpty = false}); } // wide: lưới 2 cột; narrow: dòng nhãn | giá trị kẻ mảnh
// CustomerReceivableSummaryCard({..., ProfileBlockLayout layout = ProfileBlockLayout.narrow, bool first = false}) — bấm vẫn openCustomerReceivable (không thêm onOpen)
// SupplierProgramsSection({..., ProfileBlockLayout layout = ProfileBlockLayout.narrow})
// ReceiptHistorySection({..., ProfileBlockLayout layout = ProfileBlockLayout.narrow})
// inventory dùng ProfileBlockTag / MoneyFormatter (core), KHÔNG import partner/ hay receivable/
```

- [ ] **Step 1: Viết test**

```dart
testWidgets('profile block wide has icon title inside the card; narrow title outside', …)
testWidgets('profile block adds the inter-block gap on top unless first', …)
testWidgets('key value list hides empty rows when asked and shows — otherwise', …)
testWidgets('block tag renders the four tones', …)
testWidgets('receivable narrow: loading and error render SizedBox.shrink', …)
testWidgets('receivable wide: loading shows a skeleton block; error renders SizedBox.shrink', …)
testWidgets('receivable wide: amount, orders, overdue', …)                      // '18.000.000 ₫', 'Còn nợ · 3 đơn', 'Quá hạn 8 ngày'
testWidgets('receivable keeps wgt_pt07_receivable_card and opens the receivable on tap', …)
testWidgets('programs: error shows Thử lại and retries', …)
testWidgets('programs: status tag uses the info tone for Đang chạy', …)
testWidgets('receipts: date dd/MM/yyyy and money with ₫', …)                  // '18/11/2026 · 3 dòng (4 lô)', '12.500.000 ₫'
testWidgets('receipts: empty businessDate drops the date part; bad date shows raw', …)
testWidgets('receipts: load error shows Thử lại, not the empty text', …)       // Q14 sửa kèm
testWidgets('receipts narrow empty is a plain line without a card', …)
```

- [ ] **Step 2: Chạy → FAIL** — `flutter test test/core/widgets/profile_block_test.dart` và test ba widget (đường dẫn grep được)
- [ ] **Step 3: Cài đặt** Q13, Q14, phần `ProfileBlock` / `ProfileBlockTag` của Q15, Q19.
- [ ] **Step 4: Chạy → PASS** (lệnh Step 2); `dart run tool/check_feature_imports.dart` không vi phạm mới

### Task 3: Trang hồ sơ hai khung (PT-07)

**Files:**
- Create: `presentation/widgets/detail/{partner_detail_narrow,partner_detail_wide,partner_detail_hero,partner_missing,partner_detail_footer,partner_detail_skeleton}.dart`; `presentation/shared/partner_toast.dart` (Q20)
- Modify: `pages/partner_detail_page.dart` (Q19 bỏ `VPageScaffold`, Q20 messenger riêng), `widgets/partner_detail_contacts_card.dart` (bỏ `PartnerDetailExpandableCard`; `layout`; Q12 ẩn nút thêm khi `dto.isSystem`; `onAdd(AddContactMethod?)` — web menu ở Task 4), `widgets/{partner_create_success_toast,partner_transform_success_toast}.dart` (gọi `showPartnerToast`), `widgets/partner_detail_formatters.dart` (`partnerInvoiceBadgeLabel`), `logic/partner_rules.dart` (`partnerMissingDescription`), `lib/features/partner/presentation.dart` (gỡ export file xoá, thêm export file mới), `apps/erp/lib/core/router/app_router.dart:600-640` (slot Q15)
- Delete (Q18): `widgets/{partner_detail_expandable_card,partner_detail_header,partner_detail_status_banners,partner_detail_main_info_card,partner_detail_invoice_card,partner_detail_delivery_card,partner_detail_note_card,partner_detail_system_card,partner_detail_loading_skeleton}.dart`
- Test:
  - Modify: `test/features/partner/presentation/pages/partner_detail_e2e_test.dart`, `presentation/partner_detail_system_test.dart`, `presentation/partner_detail_customer_section_test.dart` (slot mới), `presentation/pages/partner_status_lifecycle_e2e_test.dart` (vẫn tìm `wgt_e02_u01_fr02_01`), `presentation/partner_wide_layout_test.dart` (10-8l), `test/features/partner/logic/partner_rules_test.dart`
  - Delete (thay bằng ca narrow / wide ở `partner_detail_e2e_test`): `presentation_module/widgets/{partner_detail_header_test,partner_detail_inactive_banner_test,partner_detail_main_info_card_test,partner_detail_invoice_card_test}.dart` — chép các ý kiểm còn đúng sang ca mới trước khi xoá

**Interfaces:**
- Consumes: Task 2; 10-8l, 10-8m shared.
- Produces:

```dart
class PartnerDetailPage extends StatefulWidget {
  const PartnerDetailPage({super.key, required String partnerId, required PartnerRepository repository, bool showCreateSuccessToast = false, bool showTransformSuccessToast = false, VoidCallback? onMutated,
    Widget Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)? customerSection, List<Widget> Function(BuildContext, PartnerDetailDto, ProfileBlockLayout)? supplierSections});
}
String? partnerMissingDescription(PartnerDetailDto d); // logic/partner_rules.dart; null khi đủ; đã bỏ dấu cách cuối (Q3)
String? partnerInvoiceBadgeLabel(PartnerDetailDto d);  // widgets/partner_detail_formatters.dart, chuyển từ _invoiceBadgeLabel, giữ chữ
bool partnerDetailHasSideColumn(PartnerDetailDto d, {required bool hasCustomerSection, required bool hasSupplierSections}); // Q2, quyết định tĩnh
void showPartnerToast(BuildContext context, {required String title, required String message, required VToastType type, ScaffoldMessengerState? messenger, GlobalKey? areaKey}); // Q20
```

- [ ] **Step 1: Viết test**

```dart
test('missing description has no trailing space; null when complete', …)               // partner_rules_test
test('side column is decided by type and roles, not by loading', …)                    // partner_rules_test
testWidgets('invoice badge label keeps the old wording', …)                           // chuyển từ partner_detail_invoice_card_test
testWidgets('390: everything open; empty info rows hidden; empty sections grouped as Chưa có thông tin', …)
testWidgets('390: Chưa có thông tin + Thêm opens edit', …)
testWidgets('390: missing banner Bổ sung opens edit', …)
testWidgets('390: receivable row sits right after the banners', …)
testWidgets('390: receivable error leaves a single gap between neighbours', …)         // Review Focus 4, đo getTopLeft / getBottomLeft hai khối kề
testWidgets('1280: receivable error leaves no double gap in the side column', …)
testWidgets('1280: crumb, header actions, two columns, no bottom bar, no app bar', …)
testWidgets('1280: content is wider than 720', …)                                       // Q19
testWidgets('1280: person customer with only receivable keeps two columns after receivable error', …)
testWidgets('1280: system partner shows only Lịch sử thao tác and no add contact', …)
testWidgets('390: system organization contacts card has no Thêm người liên hệ', …)     // Q12
testWidgets('1280: Chỉnh sửa disabled without update permission; Thao tác hidden with no actions', …)
testWidgets('1280: crumb goes to /partner', …)
testWidgets('1280: inactive shows warning banner (wgt_e02_u01_fr02_01) and Kích hoạt lại in the menu', …)
testWidgets('390: toast sits above the action bar, not over it', …)                    // getRect(VToast).bottom <= getRect(footer).top - 8
testWidgets('1280: toast sits bottom-right, 360 wide', …)
testWidgets('delete success toast still shows after the page is gone', …)              // messenger ngoài
testWidgets('320 at text scale 2.0 does not overflow', …)
```

- [ ] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation/pages/partner_detail_e2e_test.dart test/features/partner/presentation/partner_detail_system_test.dart test/features/partner/presentation/partner_detail_customer_section_test.dart test/features/partner/logic/partner_rules_test.dart`
- [ ] **Step 3: Cài đặt** Q1–Q5, Q12, Q15, Q16, Q18 (phần Task 3), Q19, Q20. Router: `customerSection: (ctx, dto, layout) => CustomerReceivableSummaryCard(customerId: dto.partnerId, layout: layout)`; `supplierSections: (ctx, dto, layout) => [SupplierProgramsSection(partnerId: dto.partnerId, layout: layout), ReceiptHistorySection(supplierId: dto.partnerId, repository: getIt<GoodsReceiptRepository>(), onViewAll: …, onOpenReceipt: …, layout: layout)]` (bỏ `Column` + `SizedBox(height: space4)` đang bọc).
- [ ] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/presentation/partner_wide_layout_test.dart test/features/partner/presentation/pages/partner_status_lifecycle_e2e_test.dart`

### Task 4: Thao tác hồ sơ — menu, sheet, hộp xác nhận (Q6–Q11)

**Files:**
- Create: `apps/erp/lib/features/partner/presentation/shared/partner_consequence_dialog.dart`; `widgets/detail/{partner_actions_sheet,partner_status_confirm_sheet,partner_detail_actions}.dart`
- Modify: `pages/partner_detail_page.dart` (`_showActionSheet`, `_handleAction`, `_handleTransform`, `_handlePrimaryContactDeleteBlock`, `_showAddMethodSheet`, `_openOrganization` → `isWideLayout`), `widgets/partner_detail_soft_delete_flow.dart` (Q9: rẽ sheet / hộp thoại), `widgets/partner_detail_add_contact_flow.dart` (Q11: tham số `AddContactMethod? method`), `widgets/partner_detail_contacts_card.dart` (Q11 menu web), `logic/partner_rules.dart` (`PartnerDetailAction` chuyển sang + `partnerDetailActionsFor`), `widgets/{partner_soft_delete_confirmation_sheet,partner_delete_blocked_sheet,partner_delete_primary_contact_blocked_sheet,partner_transform_primary_contact_blocked_sheet}.dart` (Q10), `lib/features/partner/presentation.dart` (export)
- Delete: `widgets/{partner_detail_action_sheet,partner_deactivate_confirmation_sheet,partner_reactivate_confirmation_sheet}.dart`
- Test:
  - Rename + sửa: `presentation_module/widgets/partner_detail_action_sheet_test.dart` → `partner_actions_sheet_test.dart`; `partner_deactivate_confirmation_sheet_test.dart` + `partner_reactivate_confirmation_sheet_test.dart` → gộp `partner_status_confirm_sheet_test.dart` (giữ `Key` cũ)
  - Modify: `presentation_module/widgets/partner_soft_delete_confirmation_sheet_test.dart` (bỏ `soft_delete_close`), `partner_delete_blocked_sheet_test.dart`, `partner_primary_contact_blocked_sheets_test.dart`, `presentation/pages/partner_status_lifecycle_e2e_test.dart`, `test/features/partner/logic/partner_rules_test.dart`

**Interfaces:**
- Produces:

```dart
// logic/partner_rules.dart
enum PartnerDetailAction { transform, toggleStatus, delete } // giữ nguyên, chỉ chuyển file
List<PartnerDetailAction> partnerDetailActionsFor(PartnerDetailDto dto); // điều kiện như PartnerDetailActionSheet hiện tại
// presentation
enum PartnerConsequenceKind { off, keep, del } // off vàng, keep xanh, del đỏ
class PartnerConsequence { const PartnerConsequence(this.kind, this.icon, this.text); final PartnerConsequenceKind kind; final VIcons icon; final String text; }
class PartnerConsequenceResult { const PartnerConsequenceResult({this.reason}); final String? reason; }
Future<PartnerConsequenceResult?> showPartnerConsequenceDialog({required BuildContext context, required String title, required List<PartnerConsequence> items, Widget? warn,
  required String confirmLabel, required PartnerTone tone, bool reason = true, String cancelLabel = 'Hủy'});
Future<PartnerDetailAction?> showPartnerActionsSheet(BuildContext context, PartnerDetailDto dto);
enum PartnerStatusConfirmKind { deactivate, reactivate }
Future<String?> showPartnerStatusConfirmSheet(BuildContext context, {required PartnerStatusConfirmKind kind, String? primaryOf}); // trả reason ('' khi không nhập; reactivate luôn ''); null = huỷ
Future<void> runPartnerDetailAddContactFlow({required BuildContext context, required String partnerId, required PartnerRepository repository, required Future<void> Function() onReload, List<String> excludePersonPartnerIds = const [], AddContactMethod? method});
```

- [ ] **Step 1: Viết test**

```dart
test('actions for person / organization / inactive / no permission', …)          // partner_rules_test
testWidgets('1280: Thao tác menu lists actions with descriptions; delete is red after a divider', …)
testWidgets('1280: deactivate dialog has two consequences, reason collapsed, warning confirm', …)
testWidgets('1280: Thêm lý do opens the field and passes the reason', …)
testWidgets('1280: Esc closes the deactivate dialog without calling the RPC', …)
testWidgets('1280: primary contact warning sits on the icon row', …)
testWidgets('1280: delete dialog confirm is danger and returns to /partner', …)
testWidgets('1280: delete blocked alert offers Ngừng hoạt động only when active', …)
testWidgets('1280: Xem tổ chức goes to the organization', …)
testWidgets('1280: add contact menu opens create / select without the method sheet', …)
testWidgets('390: actions sheet has a close button, no Hủy, delete in its own block; keeps action_* keys', …)
testWidgets('390: deactivate sheet reason counter and primary warning on the icon row; keeps deactivate_* keys', …)
testWidgets('390: reactivate sheet keeps reactivate_* keys and returns empty reason', …)
testWidgets('390: blocked sheets have a single drag handle', …)          // đếm hộp 40 × 4 (`find.byWidgetPredicate` + `tester.getSize`) == 1 (tay kéo của `VBottomSheet`)
testWidgets('390: soft delete and delete blocked sheets have no extra close button', …)
```

- [ ] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation_module/widgets test/features/partner/presentation/pages/partner_status_lifecycle_e2e_test.dart test/features/partner/logic/partner_rules_test.dart`
- [ ] **Step 3: Cài đặt** Q6–Q11, Q18 (phần Task 4).
- [ ] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/presentation/partner_4w_behavior_preservation_test.dart` (W7, R1-2)

### Task 5: Lịch sử thao tác (PT-12)

**Files:**
- Create: `widgets/history/{partner_history_timeline,partner_history_narrow,partner_history_wide}.dart`
- Modify: `pages/partner_change_history_page.dart` (Q19 `Scaffold`, giữ `Key('partner_change_history_page')`), `widgets/partner_change_history_body.dart`, `lib/features/partner/presentation.dart` (export)
- Delete: `widgets/partner_change_history_card.dart`
- Test: `presentation/widgets/partner_change_history_widgets_test.dart`, `logic/partner_change_history_cubit_test.dart` (không đổi)

**Interfaces:**
- Produces:

```dart
String partnerHistoryMonth(DateTime at);      // 'Tháng 11/2026' (theo VDateTime.toIct)
String partnerHistoryShortAt(DateTime at);    // '21/11 · 16:40' (ICT)
String partnerHistoryLongAt(DateTime at);     // '2026-11-21 16:40' (ICT, giữ chữ hiện tại)
VIcons partnerHistoryIcon(PartnerActionType t); // create addCircle, update edit, addContact personAdd, removeContact personRemove, transform apartment, deactivate pause, reactivate power, delete delete
```

- [ ] **Step 1: Viết test**

```dart
test('month and time labels use ICT', …)                     // 2026-11-30T17:30:00Z → 'Tháng 12/2026', '01/12 · 00:30'
testWidgets('groups entries by month with one header each', …)
testWidgets('change row shows before struck through and after bold; added / removed tags', …)
testWidgets('deactivate dot uses warning colors', …)
testWidgets('keeps partner_change_history_entry_<id> and partner_change_<id>_<i> keys', …)
testWidgets('1280: crumb back pops to the profile', …)
testWidgets('1280: opened by URL, crumb goes to /partner/<id>', …)
testWidgets('error retries; empty shows the empty text', …)
```

- [ ] **Step 2: Chạy → FAIL** — `flutter test test/features/partner/presentation/widgets/partner_change_history_widgets_test.dart`
- [ ] **Step 3: Cài đặt** Q17.
- [ ] **Step 4: Chạy → PASS** (lệnh Step 2) và `flutter test test/features/partner/logic/partner_change_history_cubit_test.dart`

### Task 6: Golden + đối chiếu ảnh

**Files:**
- Create: `apps/erp/test/features/partner/presentation/partner_detail_golden_test.dart`

- [ ] **Step 1: Golden** theo khuôn 10-8l Task 5; dữ liệu `detail.js` (`DETAILS` p1, p2, p5, p7, hệ thống), `history.js` (`ENTRIES`); khối Theme 6 / 7: `CustomerReceivableSummaryCard` nhận `repository` giả qua tham số; `SupplierProgramsSection` lấy `getIt<SupplierProgramRepository>()` → đăng ký bản giả trong `setUp` (`getIt.registerSingleton`, `tearDown` gỡ); `ReceiptHistorySection` nhận `repository` giả. Số liệu đúng prototype. Mọi ca ở mục Ảnh × 390 / 1280 → `img/10-8n/flutter-<ca>-<rộng>.png`; ca `*-end` cuộn tới cuối.
- [ ] **Step 2: Chạy** — `flutter test test/features/partner/presentation/partner_detail_golden_test.dart --update-goldens`
- [ ] **Step 3: So từng cặp**, sửa lệch > 2 px; ghi lệch chấp nhận ở mục Kết quả.
- [ ] **Step 4: Kiểm toàn phạm vi**

Run: `cd apps/erp && flutter test test/features/partner test/features/receivable test/features/inventory test/core/widgets && dart analyze lib test && dart run tool/check_feature_imports.dart`
Expected: PASS; không info / warning mới ở `features/partner`, `features/receivable`, `features/inventory`, `core/widgets`; không vi phạm import mới.

## Kiểm tay (người dùng)

- [ ] iPhone: hồ sơ KH, NCC, KH & NCC, ngừng hoạt động, đối tác hệ thống; "Bổ sung", "+ Thêm"; Thao tác (chuyển, ngừng có lý do, kích hoạt, xoá, chặn xoá, chặn chuyển → Xem tổ chức); thêm người liên hệ; toast nổi trên hàng nút, không che.
- [ ] Web 1280 và 900: đường dẫn, menu Thao tác (Esc, phím mũi tên), hộp ngừng có / không lý do, xoá về danh sách (toast ở danh sách), Công nợ "Xem", Chương trình "Xem tất cả", phiếu nhập mở chi tiết; toast góc dưới phải; Lịch sử thao tác ‹ (cả khi mở thẳng URL).
- [ ] CHECKLIST PT-07, PT-12 cột "Mới".

## Kết quả

<!-- người làm ghi -->

## Review

Review 2026-11-28 (code chưa commit trên `dev`). Kiểm: `flutter test test/features/partner test/features/receivable test/features/inventory test/core/widgets` → toàn bộ test partner / core / test khối Theme 6–7 **xanh**; 37 lỗi đều là golden: `receivable_golden_test` 1280 (26, **trên HEAD cũng lỗi**, không do plan này), `stocktake` / `costing` / `supplier_rebate` golden (11; các màn này không dùng `SupplierProgramsSection` / `ReceiptHistorySection` / `ProfileBlock` ⇒ không liên quan). Golden `T7/img/G5-2b/flutter-NCC-SECTION-390.png` bị chụp lại theo bố cục mới — báo người giữ tài liệu T7. `check_feature_imports`: 4 vi phạm R1 ở `inventory/data/reports`, `pricing/data` — có sẵn, không do plan này.

| # | Mức | Vấn đề | Cách sửa |
|---|---|---|---|
| R1 | Lỗi | **Cột phải web thấp hơn cột trái 16 px** khi khối đầu cột phải là Công nợ hoặc khối NCC (ảnh `flutter-detail__org-both-1280`: Thông tin y=165, Công nợ y=181; proto cùng hàng). Router không truyền `first` cho `CustomerReceivableSummaryCard`, khối NCC không có `first`; thêm nữa `PartnerDetailContactsCard(first: !showCustomer)` vẫn có khe khi Công nợ lỗi tự ẩn | Không dựa vào `first` cho cột phải (khối đầu có thể tự ẩn). Ở `partner_detail_wide.dart`: bỏ `first: true` ở cột trái, để mọi khối đều có lề trên 16, rồi trừ 16 ở chỗ chứa (lề trên thân 24 → 8, khe sau banner 16 → 0). Thêm ca test so `getTopLeft` khối đầu hai cột (org có Công nợ, và Công nợ lỗi) |
| R2 | Lỗi | **Dòng nhãn \| giá trị iPhone sai bố cục**: `_NarrowRow` dùng `Flexible(4)` / `Expanded(6)` + `TextAlign.right`, w600, đệm 11 / 16 ⇒ giá trị trôi giữa thẻ (ảnh `flutter-detail__toast-created-390`). Proto `.mdd-kv`: nhãn cố định **112**, giá trị `flex:1` canh trái, w500, đệm 12 / 14 (bảng ánh xạ ghi 120 cũng lệch) | `profile_key_value.dart`: `SizedBox(width: 112)` cho nhãn, `Expanded` giá trị canh trái, `fontWeight w500`, `EdgeInsets.symmetric(horizontal: 14, vertical: 12)`; chụp lại golden 390 |
| R3 | Lệch proto (lỗi plan) | `.wd-wrap { max-width: 1120px; margin: 0 auto }` — thân web phải giới hạn 1120 và canh giữa; Q19 viết "tràn hết vùng nội dung" là sai. Code hiện không giới hạn ⇒ màn 1920 thẻ kéo dài | Bọc thân (không phải đầu trang) bằng `Center` + `ConstrainedBox(maxWidth: 1120)`, giữ đệm 32. Ca test "content is wider than 720" vẫn đúng |
| R4 | Thiếu ảnh | Bảng Ảnh có `flutter-detail__toast-{updated,deactivated,failed}-{390,1280}` nhưng golden test không có ca nào ⇒ 6 ảnh không tồn tại | Thêm 3 ca vào `partner_detail_golden_test.dart` (gọi `showPartnerToast` / cubit giả) |
| R5 | Thiếu test | Không tìm thấy (theo tên / nội dung) các ca plan yêu cầu: "delete success toast still shows after the page is gone" (**Review Focus 3**: toast ở danh sách, `onMutated` một lần — ca "delete dialog… returns to /partner" không kiểm toast lẫn số lần tải. Thêm: toast xoá trên web không truyền `areaKey` ⇒ lề tính theo `MediaQuery` (cả rail) nên rộng ≠ 360 khi danh sách nằm cạnh rail; test phải đo bề rộng `VToast` ở 1280); "person customer with only receivable keeps two columns after receivable error"; "Chỉnh sửa disabled…; Thao tác hidden…"; "1280: inactive shows warning banner… Kích hoạt lại in the menu"; "1280: Xem tổ chức goes to the organization"; "1280: add contact menu opens create / select without the method sheet"; "390: receivable row sits right after the banners" | Viết bổ sung vào `partner_detail_e2e_test` / `presentation_module/widgets` |
| R6 | Analyze | Cảnh báo mới: `unused_import` ×4 (`partner_detail_golden_test.dart:7,16,21`, `partner_status_lifecycle_e2e_test.dart:14`), `unused_element_parameter` ×2 (`partner_detail_golden_test.dart:265,294`); info `use_null_aware_elements` ×2 (`profile_block.dart:65,100`), `unnecessary_import` ×4 (golden test, `partner_detail_e2e_test.dart:7`). Task 6 Step 4 yêu cầu không có info / warning mới | Xoá import thừa, tham số `error` không dùng; `profile_block.dart` dùng `?trailing` |
| R7 | Lệch proto nhỏ | Web: nhóm nút đầu trang canh giữa theo chiều dọc, proto `.wd-acts { align-self: flex-start }` (canh trên). iPhone: "Bổ sung" là `TextButton`, proto `.mdd-warn__btn` là nút viền vàng nền trắng cao 36. Web: "Thêm người liên hệ ⊕" proto icon **sau** chữ, Flutter icon trước | Sửa khi chụp lại golden (R1–R3) |
| R8 | Cần xác nhận | Công nợ web/iPhone: "Quá hạn 8 ngày" Flutter màu đỏ, proto vàng (`detail__org-both`). Màu do `ReceivableDueBadge` (Theme 6) quyết định — nếu rule TH-06 là đỏ khi quá hạn thì proto sai, ngược lại sửa badge | Đối chiếu TH-06 rồi sửa một phía |
| R9 | Dọn | `_mainInfoRows` / `_invoiceRows` / `_deliveryRows` chép y hệt ở `partner_detail_wide.dart` và `partner_detail_narrow.dart` | Chuyển một bản vào `widgets/detail/` (vd. `partner_detail_rows.dart`) |
| R11 | Lỗi (có từ trước, nay rõ hơn) | `PartnerDetailCubit.loadDetail` luôn `emit(PartnerDetailLoading())` ⇒ sau sửa / ngừng / kích hoạt / chuyển / thêm liên hệ, trang nháy xương, mất vị trí cuộn, hàng nút đáy biến mất một nhịp nên toast vừa đặt trên hàng nút bị tụt xuống (đi ngược Q5) | Thêm `refresh` không phát `Loading` khi đã `Loaded` (giữ dữ liệu cũ, thay khi có kết quả); trang gọi `refresh` sau thao tác. Test: sau ngừng hoạt động không thấy `PartnerDetailSkeleton`, footer còn |
| R10 | Sổ sách | Checkbox Task 0–6 chưa tick, mục Kết quả trống (PLAN.md đã ghi trạng thái review), CHECKLIST PT-07 / PT-12 chưa cập nhật | Cập nhật sau khi sửa R1–R6, R11 |

Đã đúng (đã đọc code): toast hồ sơ dùng messenger riêng, nổi trên hàng nút đáy (ảnh 390 khớp), toast xoá dùng messenger ngoài (`ScaffoldMessenger.maybeOf` lấy trước khi pop); flow xoá / chặn xoá / chặn chuyển rẽ sheet ↔ hộp thoại theo `isWideLayout`; `partnerDetailActionsFor` dùng chung sheet + menu; hộp hệ quả giới hạn 200 ký tự, Esc không gọi RPC (có test); trang lịch sử `canPop ? pop : go('/partner/<id>')`, mốc giờ theo `VDateTime.toIct`; router truyền `layout` cho cả ba khối, bỏ `Column` + khe cũ.

**Đã sửa 2026-11-28 (R1–R6, R11):**
- R1, R3: `partner_detail_wide.dart` — bỏ `first` ở cả hai cột, mọi khối lề trên 16, đệm trên thân 24 − 16; thân bọc `Center` + `ConstrainedBox(maxWidth: 1120 − 64)` (đầu trang vẫn tràn). Ảnh `org-both-1280`: hai cột cùng y=165.
- R2: `profile_key_value.dart` `_NarrowRow` — nhãn 112, giá trị trái w500, đệm 12 / 14; `profile_block.dart` dùng `?trailing`.
- R4: thêm golden `detail__toast-{updated,deactivated,failed}` (tham số `act` trong `snap`); chụp lại toàn bộ `flutter-*` của 10-8n.
- R5: nhóm test "Review 10-8n" trong `partner_detail_e2e_test.dart` (11 ca: hai cột thẳng hàng ×2, giới hạn 1120 ở 1920, hai cột khi Công nợ lỗi, Chỉnh sửa tắt / Thao tác ẩn, ngừng hoạt động + Kích hoạt lại trong menu, Xem tổ chức, menu thêm liên hệ bỏ sheet, Công nợ ngay sau banner, R11, xoá → danh sách + toast 360 sát phải 24 + `onMutated` một lần). Lo ngại `areaKey` của toast xoá không thành lỗi: messenger ngoài hiện toast trong `Scaffold` gốc rộng bằng cửa sổ, test đo đúng 360. Sửa kèm: `partner_detail_add_contact_flow.dart` còn 3 chỗ `VToast.show` (Q20 yêu cầu `showPartnerToast`) → đổi, nhận `messenger` / `areaKey` từ trang.
- R6: xoá import thừa / tham số `error` không dùng; `dart analyze lib test` không còn mục nào ở partner / `core/widgets` / ba khối Theme 6–7 (248 → 236 mục, phần còn lại có sẵn).
- R11: `PartnerDetailCubit.refresh` (giữ `Loaded` đến khi có dữ liệu mới); trang dùng `refresh` sau sửa / chuyển / ngừng / kích hoạt / thêm liên hệ / kéo làm mới; test `logic/partner_detail_cubit_test.dart` (mới) + ca e2e R11.
- Kiểm: `flutter test test/features/partner test/core/widgets` + test ba khối Theme 6–7 → 624 xanh. `check_feature_imports`: 6 vi phạm đều có sẵn, không file nào plan này sửa.
- Còn mở: R7, R8, R9, R10.
