-- Dựng dữ liệu cho kịch bản test tay TH-07 (docs/testing/TH-07-kho.md) trên Dev.
-- Tổ chức "Đất" (bdfd60eb-…), chạy với quyền Owner dccd44f0-… qua RPC thật (không insert thẳng bảng).
-- Chạy trong SQL Editor của Dev (pzlsjedtsntkarkivhve), SAU seed_th05_dev.sql.
-- Chạy lại được: bước nào đã có thì bỏ qua.
-- Nên chạy thử trước: đổi "commit;" cuối file thành "rollback;", xem bảng kiểm tra, rồi đổi lại và chạy thật.
--
-- Việc script làm:
--  1. Nobivac      – lọ,  theo lô + bắt buộc hạn dùng, giá cơ sở 10.000, giá bán 20.000 / sàn 15.000
--  2. Thuốc A      – hộp, giá cơ sở 100.000, giá bán 130.000 / sàn 110.000
--  3. Thức ăn B    – hộp, giá cơ sở 100.000, giá bán 150.000 / sàn 120.000
--  4. Sữa tắm C    – hộp, giá cơ sở 50.000,  giá bán 70.000 / sàn 60.000
--  5. Bát ăn       – cái, giá cơ sở 10.000,  giá bán 15.000 / sàn 12.000
--  6. NCC B, NCC C – tổ chức, nhà cung cấp (mỗi NCC chỉ được một chương trình ưu đãi đang chạy)
-- KHÔNG tạo phiếu nhận, chương trình, đơn bán, kiểm kê: đó là phần bạn test trên app.

begin;

do $$
declare
  c_tenant constant uuid := 'bdfd60eb-0417-4321-b49d-ac3b596b9181';
  c_owner  constant uuid := 'dccd44f0-72a1-44ad-9ada-4b031ea01b72';
  v_item record;
  v_unit uuid;
  v_pid uuid;
  v_ncc uuid;
  v_res jsonb;
begin
  perform set_config('request.jwt.claims',
    json_build_object('sub', c_owner::text, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', c_owner::text, true);

  -- 1–5. Sản phẩm
  for v_item in
    select * from (values
      ('Nobivac',   'seed-th07-nobivac', 'lọ',   10000,  20000,  15000, 'lot',  true),
      ('Thuốc A',   'seed-th07-thuoc-a', 'hộp', 100000, 130000, 110000, 'none', false),
      ('Thức ăn B', 'seed-th07-thuc-an', 'hộp', 100000, 150000, 120000, 'none', false),
      ('Sữa tắm C', 'seed-th07-sua-tam', 'hộp',  50000,  70000,  60000, 'none', false),
      ('Bát ăn',    'seed-th07-bat-an',  'cái',  10000,  15000,  12000, 'none', false)
    ) as t(ten, ref, don_vi, gia_co_so, gia_ban, gia_san, theo_doi, bat_buoc_hsd)
  loop
    v_pid := null;
    select id into v_pid from catalog.products
    where tenant_id = c_tenant and deleted_at is null and name = v_item.ten
    limit 1;

    if v_pid is null then
      v_unit := null;
      select id into v_unit from catalog.tenant_measurement_units
      where tenant_id = c_tenant and name = v_item.don_vi and is_active
      limit 1;

      v_res := catalog.create_guided_product(
        p_tenant_id => c_tenant, p_actor_id => c_owner,
        p_name => v_item.ten, p_reference_id => v_item.ref,
        p_tenant_unit_id => v_unit,
        p_new_unit_name => case when v_unit is null then v_item.don_vi end,
        p_base_price_after_vat => v_item.gia_co_so,
        p_list_price_before_vat => v_item.gia_ban,
        p_floor_price_before_vat => v_item.gia_san,
        p_tracking_mode => v_item.theo_doi,
        p_expiry_required => v_item.bat_buoc_hsd);
      v_pid := (v_res->>'product_id')::uuid;
      raise notice 'Tạo % : %', v_item.ten, v_res;
    else
      raise notice 'Đã có %, bỏ qua', v_item.ten;
    end if;

    perform catalog._refresh_product_readiness(c_tenant, v_pid);
  end loop;

  -- 6. NCC B, NCC C
  for v_item in
    select * from (values ('NCC B', '0900000002'), ('NCC C', '0900000003')) as t(ten, sdt)
  loop
    v_ncc := null;
    select p.partner_id into v_ncc from partner.partners p
    where p.tenant_id = c_tenant and p.display_name = v_item.ten and p.status = 'active'
    limit 1;

    if v_ncc is null then
      select r.partner_id into v_ncc from partner.create_partner(
        p_tenant_id => c_tenant, p_actor_id => c_owner,
        p_partner_type => 'organization', p_roles => array['supplier'],
        p_organization_profile => jsonb_build_object(
          'organization_name', v_item.ten, 'organization_type', 'company',
          'phone', v_item.sdt),
        p_confirm_duplicate => true) r;
      raise notice 'Tạo % : %', v_item.ten, v_ncc;
    else
      raise notice 'Đã có %, bỏ qua', v_item.ten;
    end if;
  end loop;
end;
$$;

-- Kiểm tra: phải ra đúng 8 dòng
--   SP  Bát ăn     cái 15000/12000   none, HSD false   sẵn sàng bán true   tồn 0
--   SP  Nobivac    lọ  20000/15000   lot,  HSD true    sẵn sàng bán true   tồn 0
--   SP  Sữa tắm C  hộp 70000/60000   none, HSD false   sẵn sàng bán true   tồn 0
--   SP  Thuốc A    hộp 130000/110000 none, HSD false   sẵn sàng bán true   tồn 0
--   SP  Thức ăn B  hộp 150000/120000 none, HSD false   sẵn sàng bán true   tồn 0
--   NCC NCC A, NCC B, NCC C          supplier
select 'SP' as loai, p.name as ten,
       (select string_agg(u.unit_name || ' ' || b.list_price_before_vat || '/' || b.floor_price_before_vat, ', ')
          from catalog.product_units u
          left join catalog.product_unit_price_bands b on b.product_unit_id = u.id and b.status = 'active'
         where u.product_id = p.id) as gia_hoac_vai_tro,
       p.tracking_mode::text as theo_doi, p.expiry_required as bat_buoc_hsd,
       p.is_ready_to_sell as san_sang_ban,
       (select coalesce(sum(s.physical_quantity), 0) from inventory.stock_balances s
         where s.product_id = p.id) as ton
from catalog.products p
where p.tenant_id = 'bdfd60eb-0417-4321-b49d-ac3b596b9181' and p.deleted_at is null
  and p.name in ('Nobivac', 'Thuốc A', 'Thức ăn B', 'Sữa tắm C', 'Bát ăn')
union all
select 'NCC', p.display_name,
       (select string_agg(r.role::text, ', ') from partner.partner_roles r
         where r.partner_id = p.partner_id and r.is_active),
       null, null, null, null
from partner.partners p
where p.tenant_id = 'bdfd60eb-0417-4321-b49d-ac3b596b9181' and p.status = 'active'
  and p.display_name in ('NCC A', 'NCC B', 'NCC C')
order by 1 desc, 2;

commit;
