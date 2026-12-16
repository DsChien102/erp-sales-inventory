# Mosaic Retail

Hệ thống ERP cho phòng khám thú y và cửa hàng bán lẻ thú y, nhiều cửa hàng dùng chung một hệ thống (multi-tenant). Một app Flutter chạy trên iPhone và web, backend là Supabase.

Chức năng chính: tổ chức và người dùng, sản phẩm và giá, đối tác, bán hàng và đổi trả, kho và giá vốn, công nợ phải thu, hoá đơn điện tử (MISA meInvoice), trợ lý AI "Hỏi Mosaic Retail".

## Tech stack

| Thành phần | Công nghệ |
| ---------- | --------- |
| Client | Flutter 3.x, Dart SDK ≥ 3.11 |
| State / routing | flutter_bloc, go_router |
| DI | get_it |
| Backend | Supabase (Auth, Postgres, Storage, Edge Functions, `pg_cron`) |
| Dịch vụ ngoài | MISA meInvoice (HĐĐT), Resend (email), Claude (trợ lý AI) |
| Monorepo | Dart pub workspace |

## Cấu trúc repository

```text
├── apps/erp/                # App Flutter duy nhất (iPhone + web)
│   └── lib/
│       ├── core/            # supabase, router, session, errors, formatting
│       └── features/        # mỗi feature: data/ · logic/ · presentation/
├── packages/
│   ├── c45_design_system/   # Design system
│   └── c45_lints/           # Luật lint
├── supabase/
│   ├── migrations/          # Schema, RLS, RPC
│   ├── functions/           # ai-assistant, einvoice-processor, send-email, invitation-signup
│   └── tests/               # Test SQL
├── docs/                    # Đặc tả nghiệp vụ, kế hoạch, vận hành
├── specs/                   # Prototype HTML từng theme
├── tools/                   # db_check.sh
└── pubspec.yaml             # Dart pub workspace
```

## Yêu cầu

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (stable, khớp `sdk: ^3.11.1` trong `apps/erp/pubspec.yaml`)
- [Dart SDK](https://dart.dev/get-dart) ≥ 3.11
- (Tuỳ chọn) Docker và [Supabase CLI](https://supabase.com/docs/guides/cli) — chạy DB local
- (Tuỳ chọn) [Deno](https://deno.com) — test Edge Function
- (Tuỳ chọn) Xcode — build iOS

## Cài đặt nhanh

```bash
# 1. Clone rồi vào thư mục gốc của repo

# 2. Cài dependency workspace
dart pub get

# 3. Cấu hình môi trường: tạo apps/erp/.env với APP_ENV, SUPABASE_CONNECTION_URL, SUPABASE_ANON_KEY
#    (Supabase local: http://127.0.0.1:54421, lấy key bằng `supabase status`)

# 4. Chạy app
cd apps/erp
flutter run --flavor development --dart-define-from-file=.env             # iPhone
flutter run -d chrome --flavor development --dart-define-from-file=.env   # web
```

Chi tiết: [apps/erp/README.md](apps/erp/README.md). Trong VS Code có sẵn các cấu hình chạy **ERP · development / local / staging / production**.

Chi tiết flavor, bundle ID: [docs/operations/environments.md](docs/operations/environments.md).

**Config:** `--dart-define` / `--dart-define-from-file` (compile-time).

## Supabase

Schema và RPC nằm trong `supabase/`. Chạy local:

```bash
supabase start           # API: http://127.0.0.1:54421 — lấy anon key bằng `supabase status`
supabase db reset        # dựng lại DB LOCAL từ migration + seed (xoá dữ liệu local)
tools/db_check.sh        # reset local + kiểm mọi hàm plpgsql + chạy supabase/tests
```

Các lệnh ghi lên project đang link (`supabase db push`, `supabase functions deploy <tên>`, `supabase secrets set`) tác động môi trường thật: kiểm project trước khi chạy. Cấu hình HĐĐT và email: [RUNBOOK-einvoice](docs/operations/RUNBOOK-einvoice.md), [RUNBOOK-email](docs/operations/RUNBOOK-email.md).

App Flutter chỉ dùng **anon key**; mutation nghiệp vụ quan trọng đi qua **Postgres RPC** (defense in depth + RLS).

Tổ chức tạo bằng **Đăng ký cửa hàng mới** trên màn đăng nhập.

## Lệnh phát triển

```bash
dart pub get                                                       # Link lại packages sau khi đổi pubspec
(cd apps/erp && dart run build_runner build --delete-conflicting-outputs)   # codegen
dart analyze apps/erp packages/c45_design_system packages/c45_lints   # analyze
(cd apps/erp && flutter test)                                      # unit + widget test
(cd apps/erp && dart run tool/check_feature_imports.dart)          # kiểm phụ thuộc giữa các feature
(cd supabase/functions/ai-assistant && deno test --allow-env)                  # test từng Edge Function
```

**AI agents:** đọc [AGENTS.md](AGENTS.md) trước khi implement.

## Versioning & changelog (ship units)

Ship units có version/changelog riêng: `erp`, `c45_design_system`.

```bash
# Ghi note vào <unit>/CHANGELOG.md → ## [Unreleased] khi làm feature
./apps/erp/scripts/bump_version.sh --patch --dry-run
./packages/c45_design_system/scripts/bump_version.sh --patch --dry-run
```

Chi tiết (framework flat `flutter_exec` / `dart_lib` / …): [docs/operations/app_versioning.md](docs/operations/app_versioning.md).

## Build iOS

```bash
./apps/erp/scripts/build_ios.sh --env staging   # chỉ build
```

## CI

Chưa cấu hình CI/CD. Kiểm tra local trước khi push: `dart analyze apps/erp packages/c45_design_system packages/c45_lints` và `cd apps/erp && flutter test`.

## Tài liệu

| Tài liệu | Nội dung |
| -------- | -------- |
| [DATN.md](DATN.md) | Báo cáo đồ án đã nộp: kiến trúc (mục 3.3), cơ sở dữ liệu (3.4), luồng nghiệp vụ (3.5), kiểm thử (4.3) |
| [AGENTS.md](AGENTS.md) | Onboarding cho AI coding agents |
| [docs/PLAN.md](docs/PLAN.md) | Trạng thái dự án, việc còn lại, quyết định còn hiệu lực |
| [docs/requirements/](docs/requirements/) | Đặc tả nghiệp vụ chuẩn TH-01…08 |
| [docs/operations/](docs/operations/) | Môi trường, đánh số phiên bản, runbook email và hoá đơn điện tử |
| [apps/erp/README.md](apps/erp/README.md) | Ghi chú riêng cho Flutter shell |

## Kiến trúc tóm tắt

```text
Page → Cubit → Repository → supabase.schema('<schema>').rpc(...) → Postgres
```

- Trong một feature: `presentation → logic → data`. Feature khác chỉ dùng repository (`data/`) của nhau.
- Nghiệp vụ và kiểm tra quyền nằm trong RPC Postgres; app chỉ hiển thị. Dữ liệu từng tổ chức được cô lập bằng RLS.
- Dịch vụ ngoài được gọi qua Edge Function, kích hoạt bởi app hoặc `pg_cron`.

Kiến trúc đầy đủ và sơ đồ: chương 3 của [DATN.md](DATN.md).

## License

Proprietary — Agapi / internal use.
