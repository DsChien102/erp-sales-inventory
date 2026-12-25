# Môi trường ERP (development / staging / production)

## Tổng quan

| Flavor | `APP_ENV` | Bundle ID | Supabase |
|---|---|---|---|
| `development` | `development` | `com.dschien.erp.dev` | `supabase start` trên máy, hoặc database chính thức |
| `staging` | `staging` | `com.dschien.erp.staging` | Chưa có project riêng |
| `production` | `production` | `com.dschien.erp` | Database chính thức `pzlsjedtsntkarkivhve` |

Từ 2026-12-25 chỉ có một database remote, `pzlsjedtsntkarkivhve` (tên trên Supabase: "Đồ án tốt nghiệp", tài liệu cũ gọi là "Dev"). `APP_ENV` chỉ đổi tên app và dải DEV / STAGING, không đổi database.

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

## Web prod (Vercel)

<https://mosaic-retail-erp.vercel.app>: project `mosaic-retail-erp`, scope `dschien`, tài khoản cá nhân `dschien102`. Không nối GitHub nên sửa code xong phải build và deploy lại.

```bash
cd apps/erp
flutter build web --release --dart-define-from-file=.env --dart-define=APP_ENV=production
vercel deploy build/web --prod --yes --project mosaic-retail-erp --scope dschien
```

Trước khi deploy: `vercel whoami` phải ra `dschien102`, và `.env` phải trỏ tới `pzlsjedtsntkarkivhve` với key `anon`, vì key nằm công khai trong bản web. App dùng đường dẫn `/#/…` nên không cần cấu hình rewrite.

## Build iOS

```bash
./apps/erp/scripts/build_ios.sh --env staging     # build IPA
```

`build_ios.sh` đọc `apps/erp/.env.<env>`, không có thì dùng `apps/erp/.env`; ghi đè bằng `ERP_ENV_FILE=/đường/dẫn/file.env`.

## iOS flavors

Schemes: `development`, `staging`, `production` trong `apps/erp/ios/Runner.xcodeproj/xcshareddata/xcschemes/`.
