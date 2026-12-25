# Agent onboarding — ERP Đồ án (Flutter + Supabase)

Điểm vào cho AI coding agent. Thông tin không có trong repo coi như không tồn tại.

## Đọc trước

Refactor sang kiến trúc đơn giản đã xong trên branch `dev`; dự án ở bước kiểm thử và sửa lỗi. Mốc code cũ: tag `v-legacy-arch`. Báo cáo đã nộp: `DATN.md`, `DATN_DoSyChien.docx` — **chỉ đọc, không sửa**.

| Cần | Đọc |
|---|---|
| Trạng thái, việc còn lại, quyết định còn hiệu lực | [docs/PLAN.md](docs/PLAN.md) |
| **Đặc tả nghiệp vụ chuẩn** (source of truth) | [docs/requirements/](docs/requirements/) — TH-01…08; TH-07 trỏ sang `specs/themes/theme-07` và chứa đặc tả giá vốn (Phần B); trợ lý AI: `AI-0-yeu-cau.md` |

## Kiến trúc

```text
apps/erp/lib/
  core/        supabase, router (guard), session (SessionController), errors (AppException), formatting
  features/<feature>/
    data/          models/ + <feature>_repository.dart  → SupabaseRpc → supabase.schema('<schema>').rpc(...)
    logic/         cubit + state; rule nghiệp vụ phía client (hàm thuần)
    presentation/  pages/, widgets/
```

- Luồng: `Page → Cubit → Repository → RPC`. Không CommandBus/QueryBus, không mediator, không module package mới.
- Phụ thuộc: `presentation → logic → data`. Feature khác chỉ dùng **repository** (`data/`) của nhau, không import `logic/`/`presentation/` của nhau. Kiểm bằng `cd apps/erp && dart run tool/check_feature_imports.dart`.
- Page được import kiểu repository (`data/`) **chỉ để tạo cubit** (`BlocProvider(create: (_) => XCubit(repository: …))`); mọi lời gọi dữ liệu đi qua cubit.
- Lỗi: repository ném `AppException` (`core/errors`), UI hiển thị `e.userMessage()`.
- Nghiệp vụ và kiểm tra quyền nằm trong RPC Postgres (`iam.has_permission`); app chỉ hiển thị.
- Gọi dịch vụ ngoài (MISA meInvoice, email) qua **Supabase Edge Function** (`supabase/functions/*`), kích hoạt bởi app và `pg_cron`. Không có worker chạy riêng (TH-08 KI-20).

## Quy tắc làm việc

- Trả lời người dùng bằng tiếng Việt.
- **Không tự commit**: agent không chạy `git commit` / `--amend` / `push`; để thay đổi ở working tree, báo file đã sửa và gợi ý message. Chỉ người dùng commit (trừ khi người dùng bảo rõ trong lượt đó).
- Làm theo `docs/requirements`. Mục 🔧 = code cũ sai, phải sửa; 🆕 = chưa có, phải làm. Không chép lỗi cũ.
- Giữ chữ ký RPC hiện có trừ khi tài liệu TH ghi sửa.
- **Phạm vi kiểm thử:** khi sửa từng lỗi, **chỉ chạy test trong phạm vi đang sửa** (chạy trong `apps/erp`: file/thư mục test liên quan trực tiếp của feature, `dart analyze lib test`, `dart run tool/check_feature_imports.dart`). **Không chạy test toàn app** (`flutter test`) ở từng lần sửa để tránh mất thời gian; chỉ chạy khi người dùng yêu cầu rõ hoặc trước khi merge. Mốc 2026-12-16: 8.463 đạt / 0 lỗi, nên test nào lỗi cũng là lỗi mới.

## Supabase

| Môi trường | Project | Ghi chú |
|---|---|---|
| Local | `supabase start` | `supabase db reset` dựng lại từ `supabase/migrations/` |
| **Chính thức** | `pzlsjedtsntkarkivhve` (Đồ án tốt nghiệp) | Đang link; app và web prod đều dùng; URL và key đọc từ `apps/erp/.env` (tạo tay) |

- Từ 2026-12-25 chỉ còn một database remote và nó là **database chính thức**. Tài liệu và script còn ghi "Dev" là chỉ database này. Project Prod cũ đã bỏ.
- **Không bao giờ chạy `supabase db reset --linked`**: lệnh xoá sạch dữ liệu chính thức. Thử nghiệm thì dùng local.

- Migration mới: `supabase/migrations/YYYYMMDDxxx_<scope>_<mô_tả>.sql`, không sửa migration đã áp.
- `supabase db push` / `supabase config push` ghi lên remote: **hỏi người dùng trước**. `config push` áp ngay, không có bước xem trước.
- Không in hay commit key; file `apps/*/.env*` đã nằm trong `.gitignore`.
- Web prod: <https://mosaic-retail-erp.vercel.app>, deploy tay, **hỏi người dùng trước**: [docs/operations/environments.md](docs/operations/environments.md#web-prod-vercel). Đổi chữ ký RPC thì phải deploy lại web.

## Lệnh hay dùng

```bash
dart analyze apps/erp packages
cd apps/erp && flutter test test/features/<feature>  # test phạm vi đang sửa
cd apps/erp && flutter test                         # toàn app (mốc 2026-12-16: 0 lỗi)
cd apps/erp && dart run tool/check_feature_imports.dart
supabase db reset             # local
supabase migration list --linked
```
