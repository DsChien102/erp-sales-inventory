-- Dựng dữ liệu cho kịch bản test tay TH-05 (docs/testing/TH-05-ban-hang.md) trên Dev.
-- Tổ chức "Đất" (bdfd60eb-…), chạy với quyền Owner dccd44f0-… qua RPC thật (không insert thẳng bảng).
-- Chạy trong SQL Editor của Dev. Chạy lại được: bước nào đã có thì bỏ qua.
-- Muốn chạy thử: đổi "commit;" cuối file thành "rollback;".
--
-- Việc script làm:
--  1. "Thuốc Tẩy Giun" cũ (ĐVCS chai, SKU TG-01) không đổi được ĐVCS → đổi tên "Thuốc Tẩy Giun (cũ – chai)",
--     bỏ SKU/barcode, ngừng KD.
--  2. Tạo "Thuốc tẩy giun": TG-01, barcode 8930000000017, ĐVCS viên, giá cơ sở 1.000, khung cửa hàng;
--     thêm hộp = 10 viên (khung cửa hàng) → viên 1.300/1.100, hộp 13.000/11.000.
--  3. "Vòng cổ" (đã có, cái): giá cơ sở 20.000, tự động riêng lãi 50 % / sàn 20 % → 30.000/24.000.
--  4. Tạo "Dây dắt" (cái, giá cơ sở 10.000, khung cửa hàng → 13.000/11.000).
--  5. Tạo "Hàng công nợ" (cái, giá cơ sở 400.000, thủ công 500.000/450.000).
--  6. Anh Tuấn chưa có vai trò khách hàng → gán vai trò customer.
--  7. Tạo NCC A (tổ chức, nhà cung cấp) nếu chưa có.
--  8. Giá riêng Anh Tuấn – Thuốc tẩy giun – hộp 12.000 từ hôm nay.
--  9. Phiếu nhận NCC A: Thuốc tẩy giun 60 hộp × 8.000, Hàng công nợ 120 × 400.000,
--     Vòng cổ 60 × 10.000, Dây dắt 40 × 10.000.

begin;

do $$
declare
  c_tenant constant uuid := 'bdfd60eb-0417-4321-b49d-ac3b596b9181';
  c_owner  constant uuid := 'dccd44f0-72a1-44ad-9ada-4b031ea01b72';
  v_today date := (now() at time zone 'Asia/Ho_Chi_Minh')::date;
  v_unit_cai uuid;
  v_old_tg uuid;
  v_tg uuid;
  v_tg_vien uuid;
  v_tg_hop uuid;
  v_vc uuid;
  v_vc_cai uuid;
  v_dd uuid;
  v_dd_cai uuid;
  v_hcn uuid;
  v_hcn_cai uuid;
  v_tuan uuid;
  v_ncc uuid;
  v_res jsonb;
  v_pid uuid;
begin
  perform set_config('request.jwt.claims',
    json_build_object('sub', c_owner::text, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', c_owner::text, true);

  select id into v_unit_cai from catalog.tenant_measurement_units
  where tenant_id = c_tenant and name = 'cái' and is_active;

  -- 1. Thuốc Tẩy Giun cũ (ĐVCS chai)
  select p.id into v_old_tg
  from catalog.products p
  where p.tenant_id = c_tenant and p.deleted_at is null and p.sku = 'TG-01'
    and exists (select 1 from catalog.product_units u
                where u.product_id = p.id and u.is_base_unit and u.unit_name = 'chai');
  if v_old_tg is not null then
    perform catalog.update_product_profile(
      p_tenant_id => c_tenant, p_product_id => v_old_tg,
      p_name => 'Thuốc Tẩy Giun (cũ – chai)', p_actor_id => c_owner,
      p_sku => null::text, p_barcode => null::text,
      p_tracking_mode => null::text, p_expiry_required => null::boolean);
    perform catalog.deactivate_product(
      p_tenant_id => c_tenant, p_product_id => v_old_tg, p_actor_id => c_owner,
      p_reason => 'Thay bằng SP test TH-05 (ĐVCS viên)',
      p_confirm_acknowledge_warnings => true);
    raise notice '1. Đổi tên + ngừng KD Thuốc Tẩy Giun cũ %', v_old_tg;
  end if;

  -- 2. Thuốc tẩy giun mới
  select id into v_tg from catalog.products
  where tenant_id = c_tenant and deleted_at is null and sku = 'TG-01';
  if v_tg is null then
    v_res := catalog.create_guided_product(
      p_tenant_id => c_tenant, p_actor_id => c_owner,
      p_name => 'Thuốc tẩy giun', p_reference_id => 'seed-th05-tg',
      p_sku => 'TG-01', p_barcode => '8930000000017',
      p_new_unit_name => case when exists (select 1 from catalog.tenant_measurement_units
                                           where tenant_id = c_tenant and name = 'viên') then null else 'viên' end,
      p_tenant_unit_id => (select id from catalog.tenant_measurement_units
                           where tenant_id = c_tenant and name = 'viên' and is_active),
      p_base_price_after_vat => 1000, p_use_store_price_rule => true);
    v_tg := (v_res->>'product_id')::uuid;
    raise notice '2. Tạo Thuốc tẩy giun %', v_res;
  end if;
  select id into v_tg_vien from catalog.product_units where product_id = v_tg and is_base_unit;
  select id into v_tg_hop from catalog.product_units where product_id = v_tg and unit_name = 'hộp';
  if v_tg_hop is null then
    perform catalog.add_product_conversion_unit(c_tenant, v_tg, 'hộp', 10);
    select id into v_tg_hop from catalog.product_units where product_id = v_tg and unit_name = 'hộp';
    perform catalog.set_product_unit_price_band(
      p_tenant_id => c_tenant, p_product_id => v_tg, p_product_unit_id => v_tg_hop,
      p_list_price_before_vat => 0, p_list_price_after_vat => 0,
      p_floor_price_before_vat => 0, p_floor_price_after_vat => 0,
      p_source_type => 'ruleBased');
    raise notice '2. Thêm hộp = 10 viên';
  end if;

  -- 3. Vòng cổ (đã có)
  select id into v_vc from catalog.products
  where tenant_id = c_tenant and deleted_at is null and name = 'Vòng cổ';
  if v_vc is null then
    v_res := catalog.create_guided_product(
      p_tenant_id => c_tenant, p_actor_id => c_owner,
      p_name => 'Vòng cổ', p_reference_id => 'seed-th05-vc', p_tenant_unit_id => v_unit_cai);
    v_vc := (v_res->>'product_id')::uuid;
  end if;
  select id into v_vc_cai from catalog.product_units where product_id = v_vc and is_base_unit;
  if not exists (select 1 from catalog.product_base_price_profiles
                 where product_id = v_vc and base_price_after_vat is not null) then
    perform catalog.set_manual_base_price(c_tenant, v_vc, 'manual', 20000, 'VND');
    perform catalog.set_product_unit_price_band(
      p_tenant_id => c_tenant, p_product_id => v_vc, p_product_unit_id => v_vc_cai,
      p_list_price_before_vat => 0, p_list_price_after_vat => 0,
      p_floor_price_before_vat => 0, p_floor_price_after_vat => 0,
      p_source_type => 'customConfig', p_list_markup_ratio => 0.5, p_floor_markup_ratio => 0.2);
    raise notice '3. Vòng cổ: giá cơ sở 20.000, khung 50 %% / 20 %%';
  end if;

  -- 4. Dây dắt
  select id into v_dd from catalog.products
  where tenant_id = c_tenant and deleted_at is null and name = 'Dây dắt';
  if v_dd is null then
    v_res := catalog.create_guided_product(
      p_tenant_id => c_tenant, p_actor_id => c_owner,
      p_name => 'Dây dắt', p_reference_id => 'seed-th05-dd', p_tenant_unit_id => v_unit_cai,
      p_base_price_after_vat => 10000, p_use_store_price_rule => true);
    v_dd := (v_res->>'product_id')::uuid;
    raise notice '4. Tạo Dây dắt %', v_res;
  end if;
  select id into v_dd_cai from catalog.product_units where product_id = v_dd and is_base_unit;

  -- 5. Hàng công nợ
  select id into v_hcn from catalog.products
  where tenant_id = c_tenant and deleted_at is null and name = 'Hàng công nợ';
  if v_hcn is null then
    v_res := catalog.create_guided_product(
      p_tenant_id => c_tenant, p_actor_id => c_owner,
      p_name => 'Hàng công nợ', p_reference_id => 'seed-th05-hcn', p_tenant_unit_id => v_unit_cai,
      p_base_price_after_vat => 400000,
      p_list_price_before_vat => 500000, p_floor_price_before_vat => 450000);
    v_hcn := (v_res->>'product_id')::uuid;
    raise notice '5. Tạo Hàng công nợ %', v_res;
  end if;
  select id into v_hcn_cai from catalog.product_units where product_id = v_hcn and is_base_unit;

  -- readiness
  perform catalog._refresh_product_readiness(c_tenant, x)
  from unnest(array[v_tg, v_vc, v_dd, v_hcn]) x;

  -- 6. Anh Tuấn: vai trò khách hàng
  select partner_id into v_tuan from partner.partners
  where tenant_id = c_tenant and display_name = 'Anh Tuấn' and status = 'active';
  if v_tuan is null then
    raise exception 'Không tìm thấy khách Anh Tuấn đang hoạt động';
  end if;
  if not exists (select 1 from partner.partner_roles
                 where partner_id = v_tuan and role = 'customer' and is_active) then
    perform partner._upsert_roles(c_tenant, v_tuan, array['customer']::partner.partner_role_type[]);
    raise notice '6. Gán vai trò customer cho Anh Tuấn';
  end if;

  -- 7. NCC A
  select p.partner_id into v_ncc from partner.partners p
  where p.tenant_id = c_tenant and p.display_name = 'NCC A' and p.status = 'active';
  if v_ncc is null then
    select r.partner_id into v_ncc from partner.create_partner(
      p_tenant_id => c_tenant, p_actor_id => c_owner,
      p_partner_type => 'organization', p_roles => array['supplier'],
      p_organization_profile => jsonb_build_object(
        'organization_name', 'NCC A', 'organization_type', 'company',
        'phone', '0900000001'),
      p_confirm_duplicate => true) r;
    raise notice '7. Tạo NCC A %', v_ncc;
  end if;

  -- 8. Giá riêng Anh Tuấn – Thuốc tẩy giun – hộp 12.000
  if not exists (select 1 from pricing.customer_price_rules
                 where tenant_id = c_tenant and customer_id = v_tuan and product_id = v_tg
                   and product_unit_id = v_tg_hop and status = 'active' and deleted_at is null) then
    v_res := pricing.create_customer_price_rule(
      p_tenant_id => c_tenant, p_rule_id => gen_random_uuid(),
      p_customer_id => v_tuan, p_product_id => v_tg, p_product_unit_id => v_tg_hop,
      p_rule_price_minor => 12000, p_currency_code => 'VND',
      p_effective_from => v_today, p_idempotency_key => 'seed-th05-rule-tuan-tg-hop');
    raise notice '8. Giá riêng Anh Tuấn %', v_res;
  end if;

  -- 9. Phiếu nhận (chỉ tạo khi 4 SP chưa có tồn)
  if not exists (select 1 from inventory.stock_balances
                 where tenant_id = c_tenant and product_id in (v_tg, v_vc, v_dd, v_hcn)
                   and physical_quantity <> 0) then
    v_res := inventory.record_goods_receipt(c_tenant, 'seed-th05-receipt-1', jsonb_build_object(
      'supplier_id', v_ncc,
      'lines', jsonb_build_array(
        jsonb_build_object('product_id', v_tg,  'unit_id', v_tg_hop,  'unit_price_vnd', 8000,
                           'lots', jsonb_build_array(jsonb_build_object('quantity', 60))),
        jsonb_build_object('product_id', v_hcn, 'unit_id', v_hcn_cai, 'unit_price_vnd', 400000,
                           'lots', jsonb_build_array(jsonb_build_object('quantity', 120))),
        jsonb_build_object('product_id', v_vc,  'unit_id', v_vc_cai,  'unit_price_vnd', 10000,
                           'lots', jsonb_build_array(jsonb_build_object('quantity', 60))),
        jsonb_build_object('product_id', v_dd,  'unit_id', v_dd_cai,  'unit_price_vnd', 10000,
                           'lots', jsonb_build_array(jsonb_build_object('quantity', 40)))
      )));
    raise notice '9. Phiếu nhận %', v_res->>'receipt_no';
  end if;
end;
$$;

-- Kiểm tra: mong đợi
--   Thuốc tẩy giun  viên 1300/1100, hộp 13000/11000, tồn 600 (viên), ready
--   Vòng cổ         cái 30000/24000, tồn 60, ready
--   Dây dắt         cái 13000/11000, tồn 40, ready
--   Hàng công nợ    cái 500000/450000, tồn 120, ready
select p.name, p.sku, p.business_status, p.is_ready_to_sell,
       (select string_agg(u.unit_name || ' ' || b.list_price_before_vat || '/' || b.floor_price_before_vat, ', ')
          from catalog.product_units u
          left join catalog.product_unit_price_bands b on b.product_unit_id = u.id and b.status = 'active'
         where u.product_id = p.id) as khung_gia,
       (select coalesce(sum(physical_quantity), 0) from inventory.stock_balances s where s.product_id = p.id) as ton_goc
from catalog.products p
where p.tenant_id = 'bdfd60eb-0417-4321-b49d-ac3b596b9181' and p.deleted_at is null
order by p.name;

commit;
