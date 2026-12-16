# Môi trường ERP (development / staging / production)

## Tổng quan

| Flavor | `APP_ENV` | Bundle ID | Supabase |
|---|---|---|---|
| `development` | `development` | `com.dschien.erp.dev` | Dev project (remote) hoặc `supabase start` trên máy |
| `staging` | `staging` | `com.dschien.erp.staging` | Staging project |
| `production` | `production` | `com.dschien.erp` | Production project |

Không còn worker chạy riêng (`apps/messaging_worker` đã xoá ở 8-D): email qua Edge Function `send-email` (2-B2); e-invoice chạy bằng Edge Function `einvoice-processor`. Secrets của Edge Function (MISA, Resend, service role…) đặt trên Supabase (`supabase secrets set`), không nằm trong file `.env` của app.

## File cấu hình

```
apps/erp/.env              # development (gitignored)
apps/erp/.env.staging      # staging (gitignored, tuỳ chọn)
apps/erp/.env.production   # production (gitignored, tuỳ chọn)
```

File `.env` của app viết tay, gồm các key:

| Key | Bắt buộc | Ghi chú |
|---|---|---|
| `APP_ENV` | Có | `development` / `staging` / `production` |
| `SUPABASE_CONNECTION_URL` | Có | URL project Supabase |
| `SUPABASE_ANON_KEY` | Có | anon/public key |
| `LOG_LEVEL` | Không | mặc định `INFO` |
| `MESSAGING_CLIENT_POLL_ENABLED` | Không | mặc định `false` |

**Runtime:** `--dart-define-from-file` khi `flutter run` / `flutter build` — key bake vào binary lúc compile.

## Chạy local

```bash
cd apps/erp
flutter run --flavor development --dart-define-from-file=.env
flutter run -d chrome --flavor development --dart-define-from-file=.env
```

Dùng Supabase local: `supabase start`, rồi lấy URL + anon key từ `supabase status` điền vào `apps/erp/.env`.

## Build iOS

```bash
./apps/erp/scripts/build_ios.sh --env staging     # build IPA
```

`build_ios.sh` đọc `apps/erp/.env.<env>`, không có thì dùng `apps/erp/.env`; ghi đè bằng `ERP_ENV_FILE=/đường/dẫn/file.env`.

## iOS flavors

Schemes: `development`, `staging`, `production` trong `apps/erp/ios/Runner.xcodeproj/xcshareddata/xcschemes/`.
