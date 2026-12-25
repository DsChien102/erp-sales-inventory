-- Bù mã cửa hàng cho các đơn mô phỏng của tổ chức "Đất" (nạp ngày 25/12/2026 bị thiếu storeCode,
-- làm app không đọc được danh sách đơn). Chỉ sửa trường này; chạy lại không đổi gì thêm.
--   supabase db query --linked -f scripts/ai/fix_demo_store_code.sql
with da_sua as (
  update sales.sales_orders o
  set sales_context_snapshot = jsonb_set(o.sales_context_snapshot, '{store,storeCode}', to_jsonb(s.code))
  from iam.stores s
  where s.id = o.store_id
    and o.tenant_id = 'bdfd60eb-0417-4321-b49d-ac3b596b9181'
    and o.internal_note = 'Dữ liệu mô phỏng'
    and coalesce(o.sales_context_snapshot -> 'store' ->> 'storeCode', '') = ''
  returning 1
)
select count(*) as so_don_da_sua from da_sua;
