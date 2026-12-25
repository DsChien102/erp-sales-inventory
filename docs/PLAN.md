# Trạng thái dự án

> Rút gọn 2026-12-16. Lịch sử chi tiết từng đợt làm (mã việc, plan, review): `git log -p -- docs/refactor/PLAN.md`.
> Mã việc cũ (`2-B1`, `G5-4`, `T7-F3`…) còn gặp trong migration, code và tài liệu TH chỉ để tra lịch sử.

Code đã xong, báo cáo đồ án đã nộp. Đang ở bước **kiểm thử trên Dev và sửa lỗi**.

## Trạng thái từng phần

| Phần | Đặc tả | Code (iPhone + web) | Còn lại |
|---|---|---|---|
| Theme 1 — Tổ chức & người dùng | [TH-01](requirements/TH-01-to-chuc-va-nguoi-dung.md) | ✅ | Kiểm tay |
| Theme 2 — Sản phẩm & giá bán | [TH-02](requirements/TH-02-san-pham-va-gia-ban.md) | ✅ | Kiểm tay |
| Theme 3 — Đối tác | [TH-03](requirements/TH-03-doi-tac-giao-dich.md) | ✅ | Kiểm tay |
| Theme 4 — Giá riêng | [TH-04](requirements/TH-04-chinh-sach-gia.md) | ✅ | Kiểm tay |
| Theme 5 — Bán hàng & đơn hàng | [TH-05](requirements/TH-05-ban-hang-va-don-hang.md) | ✅ | Kiểm tay |
| Theme 6 — Công nợ phải thu | [TH-06](requirements/TH-06-cong-no.md) | ✅ | Kiểm tay |
| Theme 7 — Kho & giá vốn | [TH-07](requirements/TH-07-kho.md) | ✅ | Web ✅ kiểm tay xong 2026-12-25; còn iPhone |
| Theme 8 — Hoá đơn điện tử | [TH-08](requirements/TH-08-hoa-don-dien-tu.md) | ✅ | Kiểm tay tới bước xem trước |
| Trợ lý AI | [AI-0](requirements/AI-0-yeu-cau.md) | ✅ | Web ✅ kiểm tay xong 2026-12-25; phần sửa góp ý đã deploy, chưa hỏi lại |
| Báo cáo đồ án, sơ đồ | [DATN.md](../DATN.md) | ✅ đã nộp | **Không sửa** `DATN.md`, `DATN_DoSyChien.docx` |

## Mốc kiểm thử 2026-12-16

- `flutter test` toàn app: **8.463 đạt / 0 lỗi**. Từ nay test nào lỗi cũng là lỗi mới.
- `tools/db_check.sh` (local): 32/32 file test SQL, không còn nợ đã biết.
- `ai-assistant`: 126 test Deno đạt (`deno test --allow-env`).
- `dart analyze`: không lỗi, không cảnh báo. `check_feature_imports`: còn 83 chỗ sai phân lớp có từ trước, để nguyên.
- Dev: đã áp migration tới `20261221003`, deploy `einvoice-processor` và `ai-assistant`, Vault đủ 4 khoá, 2 cron chạy.

## Việc còn lại

1. Người dùng test app trên Dev, báo lỗi để sửa.
2. Trợ lý AI: đã test tay trên web ngày 25/12/2026, đạt 26/27 câu ở mức `low` nên giữ `low` ([kết quả](testing/AI-tro-ly.md)). Đã sửa các góp ý sau khi test và gỡ log `ai-trace`. Bản sửa đã deploy ngày 25/12/2026, chưa hỏi lại trên trợ lý thật (người dùng bỏ qua).
3. Kịch bản demo bảo vệ (chờ chọn demo trên web hay iPhone).
4. Merge `dev` → `main`, gắn tag `v2.0.0` (người dùng tự quyết thời điểm).

## Quyết định còn hiệu lực

- **Lãi gộp, giá vốn:** chỉ chủ cửa hàng xem được, đúng báo cáo đã nộp. Áp cho cả báo cáo lãi gộp và trợ lý AI (`20261216001`).
- **Hoá đơn điện tử:** MISA đã bỏ môi trường thử, Dev dùng tài khoản thật. Demo chỉ tới **xem trước**, giữ `MISA_MEINVOICE_PUBLISH_ENABLED=false`. Vận hành: [RUNBOOK-einvoice](operations/RUNBOOK-einvoice.md).
- **Migration:** không gộp, không sửa file đã áp. Dev là database chính thức, nên mọi sửa đổi DB là migration mới rồi `supabase db push` (hỏi người dùng trước).
- **Giao diện:** người dùng tự kiểm UI trên app; không chạy đợt chỉnh giao diện mới. Prototype trong `specs/` là bản đã chốt.
- **Thiết bị:** iPhone và web đều là thiết bị chính ([PRODUCT.md](../PRODUCT.md)).
- **Ảnh mẫu golden:** ở `apps/erp/test/goldens/`, không lưu git, **không xoá**.
- **Database chính thức (chốt 2026-12-25):** `pzlsjedtsntkarkivhve`, tài liệu quen gọi là "Dev". Project Prod cũ đã bỏ. Không chạy `supabase db reset --linked`.
- **Web prod (2026-12-25):** <https://mosaic-retail-erp.vercel.app>, deploy tay lên Vercel ([cách làm](operations/environments.md#web-prod-vercel)).

## Theme 7: phạm vi đã rút gọn (chốt 2026-11-09)

Spec đầy đủ trong `specs/themes/theme-07` có 17 hành trình nghiệp vụ. Đồ án chỉ làm luồng một cửa hàng dùng hằng ngày, có lô, hạn dùng và giá vốn. Phần bỏ được ghi vào báo cáo là hướng phát triển.

| Bỏ | Thay bằng |
|---|---|
| Giữ hàng, lấy hàng & bàn giao (BJ-04, BJ-05) | Thanh toán đơn là xuất kho ngay |
| Màn hàng khách trả (BJ-06) | Đơn đổi / trả tự nhập lại kho |
| Trả nhà cung cấp (BJ-07) | — |
| Cách ly, hàng hỏng, tiêu huỷ (BJ-09, BJ-10) | Điều chỉnh giảm khi kiểm kê, có lý do |
| Huỷ & sửa sai chứng từ (BJ-11) | Phiếu đã ghi không sửa; sai thì kiểm kê điều chỉnh |
| Khởi tạo tồn đầu kỳ (BJ-12) | Kho bắt đầu trống, hàng vào qua phiếu nhận |
| Điều chỉnh giá trị hàng nhập (BJ-13) | Chi phí và chiết khấu nhập ngay trên phiếu nhận; trừ chiết khấu đạt mốc |
| Đối soát, xác minh lệnh chưa rõ (BJ-16, BJ-17) | Khoá chống ghi trùng + "Thử lại" |
| Lập → duyệt chứng từ | Ghi nhận thẳng sau bước rà soát |

Quyết định về giá vốn (hai phương pháp bình quân, giá gốc gồm VAT, ưu đãi nhà cung cấp, chốt kỳ): [TH-07 Phần B](requirements/TH-07-kho.md).
