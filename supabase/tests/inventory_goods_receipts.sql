-- Test suite for inventory_goods_receipts (T7-G5-3)
-- Run via: psql -f supabase/tests/inventory_goods_receipts.sql

create or replace function pg_temp.expect_err(p_sql text, p_code text, p_case text)
returns void
language plpgsql
as $$
begin
  execute p_sql;
  raise exception 'FAIL: %: expected % but no error', p_case, p_code;
exception when others then
  if sqlerrm like 'FAIL: %' then
    raise;
  end if;
  if sqlerrm not like '%' || p_code || '%' then
    raise exception 'FAIL: %: expected %, got %', p_case, p_code, sqlerrm;
  end if;
end;
$$;

do $$
declare
  v_tenant_id uuid := gen_random_uuid();
  v_owner_id uuid := gen_random_uuid();
  v_store_id uuid := gen_random_uuid();
  v_warehouse_id uuid := gen_random_uuid();

  v_sup_a uuid := gen_random_uuid();
  v_sup_b uuid := gen_random_uuid();
  v_sup_invalid uuid := gen_random_uuid();
  v_walk_in uuid;

  v_p1 uuid := gen_random_uuid();
  v_p2 uuid := gen_random_uuid();
  v_p3 uuid := gen_random_uuid();
  v_p_lot uuid := gen_random_uuid();
  v_p_unit uuid := gen_random_uuid();

  v_u1_base uuid := gen_random_uuid();
  v_u2_base uuid := gen_random_uuid();
  v_u3_base uuid := gen_random_uuid();
  v_u_lot_base uuid := gen_random_uuid();
  v_u_box_base uuid := gen_random_uuid();
  v_u_crate uuid := gen_random_uuid(); -- conversion rate 10

  v_prog_tier uuid := gen_random_uuid();
  v_prog_rebate uuid := gen_random_uuid();

  v_res jsonb;
  v_payload_spec jsonb;
  v_receipt_spec uuid;
  v_receipt_id uuid;
  v_line_rec record;
  v_rc_header record;
  v_today date := inventory._today();
begin
  -- 1. Setup Auth, Tenant, Warehouse -----------------------------------------
  insert into auth.users (
    id, instance_id, aud, role, email,
    raw_app_meta_data, raw_user_meta_data,
    email_confirmed_at, created_at, updated_at
  ) values (
    v_owner_id, '00000000-0000-0000-0000-000000000000'::uuid, 'authenticated', 'authenticated',
    'owner-gr-' || substr(v_owner_id::text, 1, 8) || '@example.com',
    '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(), now()
  );

  insert into iam.tenants (id, display_name) values (v_tenant_id, 'Goods Receipt Tenant');
  insert into iam.memberships (tenant_id, user_id, role, is_owner)
  values (v_tenant_id, v_owner_id, 'store_owner', true);
  insert into iam.stores (id, tenant_id, code, display_name, status)
  values (v_store_id, v_tenant_id, 'GR01', 'Cửa hàng chính GR', 'active');
  insert into inventory.warehouses (id, tenant_id, display_name, status)
  values (v_warehouse_id, v_tenant_id, 'Kho chính GR', 'active');
  insert into inventory.store_warehouse_assignments (tenant_id, store_id, warehouse_id, status)
  values (v_tenant_id, v_store_id, v_warehouse_id, 'active');

  -- Set auth context
  perform set_config('request.jwt.claims', json_build_object('sub', v_owner_id::text, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', v_owner_id::text, true);

  -- Cost policy (kỳ được _ensure_open_period tự mở)
  insert into inventory.cost_policies (tenant_id, method, changed_by)
  values (v_tenant_id, 'MOVING', v_owner_id)
  on conflict (tenant_id) do nothing;

  -- 2. Setup Suppliers -------------------------------------------------------
  v_walk_in := inventory._ensure_walk_in_supplier(v_tenant_id);

  insert into partner.partners (partner_id, tenant_id, partner_type, display_name, status, created_by, updated_by)
  values
    (v_sup_a, v_tenant_id, 'organization', 'Nhà cung cấp Á Châu', 'active', v_owner_id, v_owner_id),
    (v_sup_b, v_tenant_id, 'organization', 'Nhà cung cấp Bình Minh', 'active', v_owner_id, v_owner_id),
    (v_sup_invalid, v_tenant_id, 'person', 'Khách hàng lẻ', 'active', v_owner_id, v_owner_id);
  insert into partner.partner_roles (partner_id, tenant_id, role)
  values
    (v_sup_a, v_tenant_id, 'supplier'),
    (v_sup_b, v_tenant_id, 'supplier'),
    (v_sup_invalid, v_tenant_id, 'customer');

  -- 3. Setup Products & Units ------------------------------------------------
  insert into catalog.products (id, tenant_id, name, sku, barcode, tracking_mode, expiry_required, business_status, reference_id, created_by, updated_by)
  values
    (v_p1, v_tenant_id, 'Nobivac DHPPi', 'SP-01', '8930001', 'none', false, 'active', 'GR-SP-01', v_owner_id, v_owner_id),
    (v_p2, v_tenant_id, 'Oxytetracycline LA', 'SP-02', '8930002', 'none', false, 'active', 'GR-SP-02', v_owner_id, v_owner_id),
    (v_p3, v_tenant_id, 'Vitamin C', 'SP-03', '8930003', 'none', false, 'active', 'GR-SP-03', v_owner_id, v_owner_id),
    (v_p_lot, v_tenant_id, 'Vắc xin Dại', 'SP-LOT', '8930004', 'lot', true, 'active', 'GR-SP-LOT', v_owner_id, v_owner_id),
    (v_p_unit, v_tenant_id, 'Men tiêu hóa', 'SP-UNIT', '8930005', 'none', false, 'active', 'GR-SP-UNIT', v_owner_id, v_owner_id);
  insert into catalog.product_units (id, tenant_id, product_id, unit_name, conversion_rate_to_base, is_base_unit)
  values
    (v_u1_base, v_tenant_id, v_p1, 'hộp', 1, true),
    (v_u2_base, v_tenant_id, v_p2, 'hộp', 1, true),
    (v_u3_base, v_tenant_id, v_p3, 'hộp', 1, true),
    (v_u_lot_base, v_tenant_id, v_p_lot, 'hộp', 1, true),
    (v_u_box_base, v_tenant_id, v_p_unit, 'hộp', 1, true),
    (v_u_crate, v_tenant_id, v_p_unit, 'thùng', 10, false);

  -- 4. Setup Programs --------------------------------------------------------
  -- Tier discount program on v_sup_a for v_p1
  insert into inventory.supplier_programs (
    id, tenant_id, supplier_id, name, kind, status, started_on, created_by, updated_by
  ) values (
    v_prog_tier, v_tenant_id, v_sup_a, 'Ưu đãi Nobivac Bậc', 'TIER_DISCOUNT', 'ACTIVE', v_today, v_owner_id, v_owner_id
  );
  insert into inventory.supplier_program_products (program_id, tenant_id, product_id)
  values (v_prog_tier, v_tenant_id, v_p1);
  insert into inventory.supplier_program_tiers (program_id, tenant_id, min_qty, discount_percent)
  values (v_prog_tier, v_tenant_id, 100, 3.00), (v_prog_tier, v_tenant_id, 300, 5.00);

  -- Volume rebate program on v_sup_b for v_p3
  insert into inventory.supplier_programs (
    id, tenant_id, supplier_id, name, kind, status, started_on, target_qty, rebate_percent, progress_qty, created_by, updated_by
  ) values (
    v_prog_rebate, v_tenant_id, v_sup_b, 'Tích lũy Vitamin C', 'VOLUME_REBATE', 'ACTIVE', v_today, 1000, 10.00, 0, v_owner_id, v_owner_id
  );
  insert into inventory.supplier_program_products (program_id, tenant_id, product_id)
  values (v_prog_rebate, v_tenant_id, v_p3);

  -- =========================================================================
  -- TEST CASE: spec_example_4_1
  -- 2 sản phẩm không lô, hộp, paid 6 × 100.000, paid 4 × 100.000; F 50.000, D 20.000
  -- Kỳ vọng: a 600.000 / 400.000, f 30.000 / 20.000, k 12.000 / 8.000, g 618.000 / 412.000
  -- =========================================================================
  v_payload_spec := jsonb_build_object(
      'supplier_id', v_sup_a,
      'freight_cost_vnd', 50000,
      'trade_discount_vnd', 20000,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p1, 'unit_id', v_u1_base, 'unit_price_vnd', 100000,
          'free_qty', 0, 'program_id', v_prog_tier, 'tier_discount_percent', 0,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 6))
        ),
        jsonb_build_object(
          'product_id', v_p2, 'unit_id', v_u2_base, 'unit_price_vnd', 100000,
          'free_qty', 0, 'program_id', null,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 4))
        )
      )
    );
  v_res := inventory.record_goods_receipt(v_tenant_id, 'key-spec-4-1', v_payload_spec);

  v_receipt_id := (v_res->>'receipt_id')::uuid;
  v_receipt_spec := v_receipt_id;
  if (v_res->>'landed_total_vnd')::bigint <> 1030000 then
    raise exception 'FAIL: spec_example_4_1 landed_total mismatch %', v_res->>'landed_total_vnd';
  end if;

  select * into v_line_rec from inventory.goods_receipt_lines where receipt_id = v_receipt_id and product_id = v_p1;
  if v_line_rec.purchase_amount_vnd <> 600000 or v_line_rec.allocated_freight_vnd <> 30000 or v_line_rec.allocated_discount_vnd <> 12000 or v_line_rec.landed_amount_vnd <> 618000 or v_line_rec.landed_unit_cost <> 103000 then
    raise exception 'FAIL: spec_example_4_1 line 1 calc mismatch';
  end if;

  select * into v_line_rec from inventory.goods_receipt_lines where receipt_id = v_receipt_id and product_id = v_p2;
  if v_line_rec.purchase_amount_vnd <> 400000 or v_line_rec.allocated_freight_vnd <> 20000 or v_line_rec.allocated_discount_vnd <> 8000 or v_line_rec.landed_amount_vnd <> 412000 or v_line_rec.landed_unit_cost <> 103000 then
    raise exception 'FAIL: spec_example_4_1 line 2 calc mismatch';
  end if;

  -- =========================================================================
  -- TEST CASE: tier_case12
  -- 1 dòng paid 300 × 100.000, bậc 5% -> gross 30.000.000, tier 1.500.000, g 28.500.000
  -- =========================================================================
  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'key-tier-12',
    jsonb_build_object(
      'supplier_id', v_sup_a,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p1, 'unit_id', v_u1_base, 'unit_price_vnd', 100000,
          'free_qty', 0, 'program_id', v_prog_tier, 'tier_discount_percent', 5.00,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 300))
        )
      )
    )
  );

  v_receipt_id := (v_res->>'receipt_id')::uuid;
  select * into v_line_rec from inventory.goods_receipt_lines where receipt_id = v_receipt_id and product_id = v_p1;
  if v_line_rec.gross_amount_vnd <> 30000000 or v_line_rec.tier_discount_vnd <> 1500000 or v_line_rec.landed_amount_vnd <> 28500000 or v_line_rec.landed_unit_cost <> 95000 then
    raise exception 'FAIL: tier_case12 line calc mismatch';
  end if;

  -- =========================================================================
  -- TEST CASE: buy_x_get_y_case13
  -- kho trước có 20 hộp bq 50.000. Phiếu mới: lô 11 hộp, free 1, giá 50.000
  -- landed_unit_cost = 45.454,5455
  -- =========================================================================
  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'key-buy-x-13',
    jsonb_build_object(
      'supplier_id', v_sup_b,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p2, 'unit_id', v_u2_base, 'unit_price_vnd', 50000,
          'free_qty', 1,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 11))
        )
      )
    )
  );

  v_receipt_id := (v_res->>'receipt_id')::uuid;
  select * into v_line_rec from inventory.goods_receipt_lines where receipt_id = v_receipt_id and product_id = v_p2;
  if v_line_rec.paid_qty <> 10 or v_line_rec.landed_amount_vnd <> 500000 or v_line_rec.landed_unit_cost <> 45454.5455 then
    raise exception 'FAIL: buy_x_get_y_case13 line calc mismatch';
  end if;

  -- =========================================================================
  -- TEST CASE: allocation_rounding
  -- 3 sản phẩm; dòng 1 có 3 lô 1/1/1 × 111.112 (a 333.336), dòng 2, 3 mỗi dòng 1 × 333.332
  -- A 1.000.000, F 100.000, D 10.001 -> f 33.334 / 33.333 / 33.333; k 3.335 / 3.333 / 3.333
  -- =========================================================================
  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'key-alloc-round',
    jsonb_build_object(
      'supplier_id', v_sup_a,
      'freight_cost_vnd', 100000,
      'trade_discount_vnd', 10001,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p_lot, 'unit_id', v_u_lot_base, 'unit_price_vnd', 111112,
          'free_qty', 0,
          'lots', jsonb_build_array(
            jsonb_build_object('lot_code', 'LOT-01', 'expiry_date', '2026-12-31', 'quantity', 1),
            jsonb_build_object('lot_code', 'LOT-02', 'expiry_date', '2026-12-31', 'quantity', 1),
            jsonb_build_object('lot_code', 'LOT-03', 'expiry_date', '2026-12-31', 'quantity', 1)
          )
        ),
        jsonb_build_object(
          'product_id', v_p2, 'unit_id', v_u2_base, 'unit_price_vnd', 333332,
          'free_qty', 0,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 1))
        ),
        jsonb_build_object(
          'product_id', v_p3, 'unit_id', v_u3_base, 'unit_price_vnd', 333332,
          'free_qty', 0,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 1))
        )
      )
    )
  );

  v_receipt_id := (v_res->>'receipt_id')::uuid;
  select * into v_line_rec from inventory.goods_receipt_lines where receipt_id = v_receipt_id and product_id = v_p_lot;
  if v_line_rec.allocated_freight_vnd <> 33334 or v_line_rec.allocated_discount_vnd <> 3335 or v_line_rec.landed_amount_vnd <> 363335 or v_line_rec.landed_unit_cost <> 121111.6667 then
    raise exception 'FAIL: allocation_rounding line 1 calc mismatch: % % % %',
      v_line_rec.allocated_freight_vnd, v_line_rec.allocated_discount_vnd, v_line_rec.landed_amount_vnd, v_line_rec.landed_unit_cost;
  end if;

  -- =========================================================================
  -- TEST CASE: unit_conversion_landed_cost
  -- ĐVT thùng (rate 10), lô 2 thùng, giá 500.000 / thùng -> landed_unit_cost 50.000 / hộp
  -- =========================================================================
  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'key-unit-conv',
    jsonb_build_object(
      'supplier_id', v_sup_b,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p_unit, 'unit_id', v_u_crate, 'unit_price_vnd', 500000,
          'free_qty', 0,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 2))
        )
      )
    )
  );

  v_receipt_id := (v_res->>'receipt_id')::uuid;
  select * into v_line_rec from inventory.goods_receipt_lines where receipt_id = v_receipt_id and product_id = v_p_unit;
  if v_line_rec.landed_amount_vnd <> 1000000 or v_line_rec.landed_unit_cost <> 50000 then
    raise exception 'FAIL: unit_conversion_landed_cost mismatch';
  end if;

  -- =========================================================================
  -- TEST CASE: walk_in_supplier_ok
  -- =========================================================================
  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'key-walk-in',
    jsonb_build_object(
      'supplier_id', v_walk_in,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p2, 'unit_id', v_u2_base, 'unit_price_vnd', 50000,
          'free_qty', 0,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 1))
        )
      )
    )
  );

  -- =========================================================================
  -- TEST CASE: Error Cases (expect_err)
  -- =========================================================================
  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'err-sup-req', '{"lines":[]}'),
    'SUPPLIER_REQUIRED',
    'supplier_required'
  );

  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'err-sup-inv', jsonb_build_object('supplier_id', v_sup_invalid, 'lines', jsonb_build_array(jsonb_build_object('product_id', v_p1, 'unit_id', v_u1_base, 'unit_price_vnd', 1000, 'lots', jsonb_build_array(jsonb_build_object('quantity', 1)))))),
    'SUPPLIER_INVALID',
    'supplier_invalid'
  );

  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'err-prog-chg', jsonb_build_object('supplier_id', v_sup_a, 'lines', jsonb_build_array(jsonb_build_object('product_id', v_p1, 'unit_id', v_u1_base, 'unit_price_vnd', 1000, 'program_id', gen_random_uuid(), 'lots', jsonb_build_array(jsonb_build_object('quantity', 1)))))),
    'RECEIPT_PROGRAM_CHANGED',
    'program_changed_rejected'
  );

  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'err-tier-inv', jsonb_build_object('supplier_id', v_sup_b, 'lines', jsonb_build_array(jsonb_build_object('product_id', v_p2, 'unit_id', v_u2_base, 'unit_price_vnd', 1000, 'tier_discount_percent', 5, 'lots', jsonb_build_array(jsonb_build_object('quantity', 1)))))),
    'CONTEXT_INVALID',
    'tier_percent_without_tier_program'
  );

  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'err-disc-large', jsonb_build_object('supplier_id', v_sup_b, 'trade_discount_vnd', 200000, 'lines', jsonb_build_array(jsonb_build_object('product_id', v_p2, 'unit_id', v_u2_base, 'unit_price_vnd', 100000, 'lots', jsonb_build_array(jsonb_build_object('quantity', 1)))))),
    'RECEIPT_DISCOUNT_TOO_LARGE',
    'discount_too_large'
  );

  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'err-free-tot', jsonb_build_object('supplier_id', v_sup_b, 'lines', jsonb_build_array(jsonb_build_object('product_id', v_p2, 'unit_id', v_u2_base, 'unit_price_vnd', 100000, 'free_qty', 2, 'lots', jsonb_build_array(jsonb_build_object('quantity', 2)))))),
    'CONTEXT_INVALID',
    'free_not_less_than_total'
  );

  -- =========================================================================
  -- TEST CASE: volume_rebate_reached
  -- Tiền đề: v_p3 target 1000. Nhập 950 rồi nhập 80 -> REACHED (progress 1030)
  -- =========================================================================
  perform inventory.record_goods_receipt(
    v_tenant_id,
    'key-rebate-950',
    jsonb_build_object(
      'supplier_id', v_sup_b,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p3, 'unit_id', v_u3_base, 'unit_price_vnd', 10000,
          'program_id', v_prog_rebate,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 950))
        )
      )
    )
  );

  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'key-rebate-80',
    jsonb_build_object(
      'supplier_id', v_sup_b,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p3, 'unit_id', v_u3_base, 'unit_price_vnd', 10000,
          'program_id', v_prog_rebate,
          'lots', jsonb_build_array(jsonb_build_object('quantity', 80))
        )
      )
    )
  );

  if jsonb_array_length(v_res->'reached_programs') <> 1 then
    raise exception 'FAIL: volume_rebate_reached should report reached_programs';
  end if;

  select * into v_rc_header from inventory.supplier_programs where id = v_prog_rebate;
  if v_rc_header.status <> 'REACHED' or v_rc_header.progress_qty <> 1030 then
    raise exception 'FAIL: volume_rebate_reached program state mismatch';
  end if;

  -- =========================================================================
  -- TEST CASE: program_locked_after_receipt
  -- =========================================================================
  if not inventory._program_is_locked(v_prog_tier) then
    raise exception 'FAIL: program_locked_after_receipt v_prog_tier should be locked';
  end if;

  -- =========================================================================
  -- TEST CASE: lot_conflict_rolls_back
  -- LOT-01 đã có với HSD 2026-12-31. Gửi lại với HSD 2027-01-01 -> LOT_ATTRIBUTE_CONFLICT
  -- =========================================================================
  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'err-lot-conflict', jsonb_build_object('supplier_id', v_sup_a, 'lines', jsonb_build_array(jsonb_build_object('product_id', v_p_lot, 'unit_id', v_u_lot_base, 'unit_price_vnd', 50000, 'lots', jsonb_build_array(jsonb_build_object('lot_code', 'LOT-01', 'expiry_date', '2027-01-01', 'quantity', 5)))))),
    'LOT_ATTRIBUTE_CONFLICT',
    'lot_conflict_rolls_back'
  );

  -- =========================================================================
  -- TEST CASE: record_idempotent_replay
  -- =========================================================================
  declare
    v_replay jsonb;
  begin
    -- Gửi lại cùng khoá + cùng payload ⇒ trả lại đúng phiếu cũ, không ghi thêm
    v_replay := inventory.record_goods_receipt(v_tenant_id, 'key-spec-4-1', v_payload_spec);
    if (v_replay->>'receipt_id')::uuid is distinct from v_receipt_spec then
      raise exception 'FAIL: record_idempotent_replay returned % instead of %', v_replay->>'receipt_id', v_receipt_spec;
    end if;
    if (select count(*) from inventory.goods_receipts where tenant_id = v_tenant_id and id = v_receipt_spec) <> 1 then
      raise exception 'FAIL: record_idempotent_replay duplicated receipt';
    end if;
    -- Cùng khoá, payload khác ⇒ IDEMPOTENCY_CONFLICT
    perform pg_temp.expect_err(
      format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'key-spec-4-1', jsonb_build_object('dummy', 1)),
      'IDEMPOTENCY_CONFLICT',
      'record_idempotent_conflict'
    );
  end;

  -- =========================================================================
  -- TEST CASE: receipt_no_sequence
  -- =========================================================================
  select receipt_no into v_rc_header from inventory.goods_receipts where id = v_receipt_spec; -- phiếu ghi đầu tiên (created_at bằng nhau trong một giao dịch)
  if v_rc_header.receipt_no not like 'PN-%-01' then
    raise exception 'FAIL: receipt_no_sequence first receipt was %', v_rc_header.receipt_no;
  end if;

  -- =========================================================================
  -- TEST CASE: list_and_get
  -- =========================================================================
  v_res := inventory.list_goods_receipts(v_tenant_id, v_sup_a);
  if jsonb_array_length(v_res->'receipts') < 1 then
    raise exception 'FAIL: list_goods_receipts should return receipts for v_sup_a';
  end if;

  v_res := inventory.get_goods_receipt(v_tenant_id, (v_res->'receipts'->0->>'receipt_id')::uuid);
  if v_res->'receipt'->>'receipt_no' is null or jsonb_array_length(v_res->'lines') < 1 then
    raise exception 'FAIL: get_goods_receipt invalid result';
  end if;

  -- Phiếu không thuộc tenant (mã lạ) ⇒ CONTEXT_INVALID
  perform pg_temp.expect_err(
    format('select inventory.get_goods_receipt(%L, %L)', v_tenant_id, gen_random_uuid()),
    'CONTEXT_INVALID',
    'get_goods_receipt unknown receipt'
  );
  -- Tenant không phải thành viên ⇒ PERMISSION_DENIED (chặn ở _assert_actor)
  perform pg_temp.expect_err(
    format('select inventory.get_goods_receipt(%L, %L)', gen_random_uuid(), (v_res->'receipt'->>'receipt_id')::uuid),
    'PERMISSION_DENIED',
    'get_goods_receipt cross tenant blocked'
  );

  -- Test get_receipt_lots_keep_entry_order
  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'order-test-key-1',
    jsonb_build_object(
      'supplier_id', v_sup_a,
      'supplier_doc_no', 'HD-ORDER-1',
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p_lot,
          'unit_id', v_u_lot_base,
          'unit_price_vnd', 100000,
          'free_qty', 0,
          'lots', jsonb_build_array(
            jsonb_build_object('lot_code', 'LOT_B', 'expiry_date', '2027-01-01', 'expiry_precision', 'DAY', 'quantity', 10),
            jsonb_build_object('lot_code', 'LOT_A', 'expiry_date', '2027-01-01', 'expiry_precision', 'DAY', 'quantity', 10),
            jsonb_build_object('lot_code', 'LOT_C', 'expiry_date', '2027-01-01', 'expiry_precision', 'DAY', 'quantity', 10)
          )
        )
      )
    )
  );

  v_res := inventory.get_goods_receipt(v_tenant_id, (v_res->>'receipt_id')::uuid);
  if (v_res->'lines'->0->'lots'->0->>'lot_code') <> 'LOT_B' or
     (v_res->'lines'->0->'lots'->1->>'lot_code') <> 'LOT_A' or
     (v_res->'lines'->0->'lots'->2->>'lot_code') <> 'LOT_C' then
    raise exception 'FAIL: get_receipt_lots_keep_entry_order lots did not preserve entry order';
  end if;

  -- =========================================================================
  -- TEST CASE: get_receipt_lots_return_manufacture_date_and_amount (G5-8 R1 #1)
  -- Mỗi lô trả đủ manufacture_date và allocated_landed_cost_vnd; tổng tiền lô = landed_amount_vnd của dòng.
  -- =========================================================================
  v_res := inventory.record_goods_receipt(
    v_tenant_id,
    'g58-lot-fields-key-1',
    jsonb_build_object(
      'supplier_id', v_sup_a,
      'lines', jsonb_build_array(
        jsonb_build_object(
          'product_id', v_p_lot,
          'unit_id', v_u_lot_base,
          'unit_price_vnd', 50000,
          'free_qty', 0,
          'lots', jsonb_build_array(
            jsonb_build_object('lot_code', 'LOT_MFG_1', 'expiry_date', '2027-06-01', 'expiry_precision', 'MONTH', 'manufacture_date', '2026-05-01', 'quantity', 4),
            jsonb_build_object('lot_code', 'LOT_MFG_2', 'expiry_date', '2027-06-01', 'expiry_precision', 'MONTH', 'quantity', 3)
          )
        )
      )
    )
  );

  v_res := inventory.get_goods_receipt(v_tenant_id, (v_res->>'receipt_id')::uuid);
  if (v_res->'lines'->0->'lots'->0->>'manufacture_date') is distinct from '2026-05-01' then
    raise exception 'FAIL: get_receipt_lots_return_manufacture_date lot 1 got %', v_res->'lines'->0->'lots'->0->>'manufacture_date';
  end if;
  if not (v_res->'lines'->0->'lots'->1 ? 'manufacture_date') then
    raise exception 'FAIL: get_receipt_lots_return_manufacture_date lot 2 thiếu khoá manufacture_date';
  end if;
  if (v_res->'lines'->0->'lots'->0->>'allocated_landed_cost_vnd') is null
     or (v_res->'lines'->0->'lots'->1->>'allocated_landed_cost_vnd') is null then
    raise exception 'FAIL: get_receipt_lots_return_amount thiếu allocated_landed_cost_vnd';
  end if;
  if (v_res->'lines'->0->'lots'->0->>'allocated_landed_cost_vnd')::bigint
     + (v_res->'lines'->0->'lots'->1->>'allocated_landed_cost_vnd')::bigint
     is distinct from (v_res->'lines'->0->>'landed_amount_vnd')::bigint then
    raise exception 'FAIL: get_receipt_lots_return_amount tổng tiền lô % khác landed_amount_vnd %',
      (v_res->'lines'->0->'lots'->0->>'allocated_landed_cost_vnd')::bigint
      + (v_res->'lines'->0->'lots'->1->>'allocated_landed_cost_vnd')::bigint,
      v_res->'lines'->0->>'landed_amount_vnd';
  end if;

  -- =========================================================================
  -- TEST CASE: invalid_expiry_precision_rejected (G5-8 R1 #3)
  -- Giá trị ngoài DAY / MONTH / YEAR ⇒ CONTEXT_INVALID (không phải check_violation thô)
  -- =========================================================================
  perform pg_temp.expect_err(
    format('select inventory.record_goods_receipt(%L, %L, %L::jsonb)', v_tenant_id, 'g58-bad-precision-key', jsonb_build_object('supplier_id', v_sup_a, 'lines', jsonb_build_array(jsonb_build_object('product_id', v_p_lot, 'unit_id', v_u_lot_base, 'unit_price_vnd', 50000, 'lots', jsonb_build_array(jsonb_build_object('lot_code', 'LOT_WEEK', 'expiry_date', '2027-06-01', 'expiry_precision', 'WEEK', 'quantity', 2)))))),
    'CONTEXT_INVALID',
    'invalid_expiry_precision_rejected'
  );

  -- =========================================================================
  -- TEST CASE: lot_count_skips_untracked & list_returns_lots_and_receiver (T7-F4 Q1, Q2)
  -- =========================================================================
  declare
    v_mixed_id uuid;
    v_walk_in_receipt_id uuid;
    v_row jsonb;
  begin
    -- Set display name on auth.users so iam._member_display_name returns 'Phạm Thu Hà'
    update auth.users
    set raw_user_meta_data = '{"last_name":"Phạm Thu","first_name":"Hà"}'::jsonb
    where id = v_owner_id;

    -- Mixed: v_p_lot (2 lots) + v_p2 (untracked, không có chương trình NCC) => lot_count = 2
    v_res := inventory.record_goods_receipt(
      v_tenant_id,
      't7f4-mixed-lots-key',
      jsonb_build_object(
        'supplier_id', v_sup_a,
        'lines', jsonb_build_array(
          jsonb_build_object(
            'product_id', v_p_lot,
            'unit_id', v_u_lot_base,
            'unit_price_vnd', 100000,
            'free_qty', 0,
            'lots', jsonb_build_array(
              jsonb_build_object('lot_code', 'T7F4_L1', 'expiry_date', '2027-11-30', 'expiry_precision', 'DAY', 'quantity', 10),
              jsonb_build_object('lot_code', 'T7F4_L2', 'expiry_date', '2027-12-31', 'expiry_precision', 'DAY', 'quantity', 5)
            )
          ),
          jsonb_build_object(
            'product_id', v_p2,
            'unit_id', v_u2_base,
            'unit_price_vnd', 90000,
            'free_qty', 0,
            'lots', jsonb_build_array(
              jsonb_build_object('quantity', 4)
            )
          )
        )
      )
    );
    if (v_res->>'lot_count')::int <> 2 then
      raise exception 'FAIL: t7f4 mixed receipt lot_count expected 2, got %', v_res->>'lot_count';
    end if;
    v_mixed_id := (v_res->>'receipt_id')::uuid;
    if (select lot_count from inventory.goods_receipts where id = v_mixed_id) <> 2 then
      raise exception 'FAIL: t7f4 goods_receipts.lot_count expected 2';
    end if;
    v_res := inventory.get_goods_receipt(v_tenant_id, v_mixed_id);
    if (v_res->'receipt'->>'lot_count')::int <> 2 then
      raise exception 'FAIL: t7f4 get_goods_receipt lot_count expected 2, got %', v_res->'receipt'->>'lot_count';
    end if;

    -- Untracked only (walk-in supplier) => lot_count = 0
    v_res := inventory.record_goods_receipt(
      v_tenant_id,
      't7f4-untracked-only-key',
      jsonb_build_object(
        'supplier_id', v_walk_in,
        'lines', jsonb_build_array(
          jsonb_build_object(
            'product_id', v_p1,
            'unit_id', v_u1_base,
            'unit_price_vnd', 90000,
            'free_qty', 0,
            'lots', jsonb_build_array(
              jsonb_build_object('quantity', 3)
            )
          )
        )
      )
    );
    if (v_res->>'lot_count')::int <> 0 then
      raise exception 'FAIL: t7f4 untracked only lot_count expected 0, got %', v_res->>'lot_count';
    end if;
    v_walk_in_receipt_id := (v_res->>'receipt_id')::uuid;

    -- list_goods_receipts returns lot_count, created_by_name, supplier_is_system (lookup by receipt_id)
    v_res := inventory.list_goods_receipts(v_tenant_id, null, 200);

    select e into v_row
    from jsonb_array_elements(v_res->'receipts') e
    where e->>'receipt_id' = v_mixed_id::text;
    if v_row is null
       or (v_row->>'lot_count')::int <> 2
       or (v_row->>'supplier_is_system')::boolean is not false
       or v_row->>'created_by_name' is distinct from 'Phạm Thu Hà' then
      raise exception 'FAIL: t7f4 list_goods_receipts mixed row invalid: %', v_row;
    end if;

    select e into v_row
    from jsonb_array_elements(v_res->'receipts') e
    where e->>'receipt_id' = v_walk_in_receipt_id::text;
    if v_row is null
       or (v_row->>'lot_count')::int <> 0
       or (v_row->>'supplier_is_system')::boolean is not true
       or v_row->>'created_by_name' is distinct from 'Phạm Thu Hà' then
      raise exception 'FAIL: t7f4 list_goods_receipts walk-in row invalid: %', v_row;
    end if;
  end;

  -- 15. T7-F5: form options last_receipt_date, program_status, order ---------
  declare
    v_t5 uuid := gen_random_uuid();
    v_u5 uuid := gen_random_uuid();
    v_s5 uuid := gen_random_uuid();
    v_w5 uuid := gen_random_uuid();
    v_sup5_a uuid := gen_random_uuid();
    v_sup5_b uuid := gen_random_uuid();
    v_sup5_c uuid := gen_random_uuid();
    v_sup5_d uuid := gen_random_uuid();
    v_walk5 uuid;
    v_p5 uuid := gen_random_uuid();
    v_u5_base uuid := gen_random_uuid();
    v_rc_ids uuid[] := '{}';
    v_sups jsonb;
  begin
    insert into auth.users (
      id, instance_id, aud, role, email,
      raw_app_meta_data, raw_user_meta_data,
      email_confirmed_at, created_at, updated_at
    ) values (
      v_u5, '00000000-0000-0000-0000-000000000000'::uuid, 'authenticated', 'authenticated',
      'owner-f5-' || substr(v_u5::text, 1, 8) || '@example.com',
      '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(), now()
    );
    insert into iam.tenants (id, display_name) values (v_t5, 'F5 Form Options Tenant');
    insert into iam.memberships (tenant_id, user_id, role, is_owner)
    values (v_t5, v_u5, 'store_owner', true);
    insert into iam.stores (id, tenant_id, code, display_name, status)
    values (v_s5, v_t5, 'F501', 'Cửa hàng F5', 'active');
    insert into inventory.warehouses (id, tenant_id, display_name, status)
    values (v_w5, v_t5, 'Kho F5', 'active');
    insert into inventory.store_warehouse_assignments (tenant_id, store_id, warehouse_id, status)
    values (v_t5, v_s5, v_w5, 'active');

    perform set_config('request.jwt.claims', json_build_object('sub', v_u5::text, 'role', 'authenticated')::text, true);
    perform set_config('request.jwt.claim.sub', v_u5::text, true);

    insert into inventory.cost_policies (tenant_id, method, changed_by)
    values (v_t5, 'MOVING', v_u5)
    on conflict (tenant_id) do nothing;

    v_walk5 := inventory._ensure_walk_in_supplier(v_t5);

    insert into partner.partners (partner_id, tenant_id, partner_type, display_name, status, created_by, updated_by)
    values
      (v_sup5_a, v_t5, 'organization', 'NCC A', 'active', v_u5, v_u5),
      (v_sup5_b, v_t5, 'organization', 'NCC B', 'active', v_u5, v_u5),
      (v_sup5_c, v_t5, 'organization', 'NCC C', 'active', v_u5, v_u5),
      (v_sup5_d, v_t5, 'organization', 'NCC D', 'active', v_u5, v_u5);
    insert into partner.partner_roles (partner_id, tenant_id, role)
    values
      (v_sup5_a, v_t5, 'supplier'),
      (v_sup5_b, v_t5, 'supplier'),
      (v_sup5_c, v_t5, 'supplier'),
      (v_sup5_d, v_t5, 'supplier');

    insert into catalog.products (id, tenant_id, name, sku, barcode, tracking_mode, expiry_required, business_status, reference_id, created_by, updated_by)
    values (v_p5, v_t5, 'SP F5', 'SP-F5', '8935555', 'none', false, 'active', 'GR-F5-01', v_u5, v_u5);
    insert into catalog.product_units (id, tenant_id, product_id, unit_name, conversion_rate_to_base, is_base_unit)
    values (v_u5_base, v_t5, v_p5, 'hộp', 1, true);

    insert into inventory.supplier_programs (
      id, tenant_id, supplier_id, name, kind, status, started_on, target_qty, rebate_percent, created_by, updated_by
    ) values
      (gen_random_uuid(), v_t5, v_sup5_a, 'CT Reached A', 'VOLUME_REBATE', 'REACHED', date '2026-11-01', 100, 5, v_u5, v_u5),
      (gen_random_uuid(), v_t5, v_sup5_a, 'CT Ended A', 'TIER_DISCOUNT', 'ENDED', date '2026-10-01', null, null, v_u5, v_u5),
      (gen_random_uuid(), v_t5, v_sup5_b, 'CT Active B', 'TIER_DISCOUNT', 'ACTIVE', date '2026-11-01', null, null, v_u5, v_u5),
      (gen_random_uuid(), v_t5, v_sup5_d, 'CT Ended D', 'TIER_DISCOUNT', 'ENDED', date '2026-10-01', null, null, v_u5, v_u5);

    -- A: 2 receipts (2026-12-01, 2026-11-20)
    v_res := inventory.record_goods_receipt(v_t5, 'f5-a1', jsonb_build_object(
      'supplier_id', v_sup5_a,
      'lines', jsonb_build_array(jsonb_build_object('product_id', v_p5, 'unit_id', v_u5_base, 'unit_price_vnd', 10000, 'free_qty', 0, 'lots', jsonb_build_array(jsonb_build_object('quantity', 1))))
    ));
    v_rc_ids := v_rc_ids || (v_res->>'receipt_id')::uuid;

    v_res := inventory.record_goods_receipt(v_t5, 'f5-a2', jsonb_build_object(
      'supplier_id', v_sup5_a,
      'lines', jsonb_build_array(jsonb_build_object('product_id', v_p5, 'unit_id', v_u5_base, 'unit_price_vnd', 10000, 'free_qty', 0, 'lots', jsonb_build_array(jsonb_build_object('quantity', 1))))
    ));
    v_rc_ids := v_rc_ids || (v_res->>'receipt_id')::uuid;

    -- B: 1 receipt (2026-11-28)
    v_res := inventory.record_goods_receipt(v_t5, 'f5-b1', jsonb_build_object(
      'supplier_id', v_sup5_b,
      'lines', jsonb_build_array(jsonb_build_object('product_id', v_p5, 'unit_id', v_u5_base, 'unit_price_vnd', 10000, 'free_qty', 0, 'lots', jsonb_build_array(jsonb_build_object('quantity', 1))))
    ));
    v_rc_ids := v_rc_ids || (v_res->>'receipt_id')::uuid;

    -- Walk-in: 1 receipt (2026-11-15)
    v_res := inventory.record_goods_receipt(v_t5, 'f5-w1', jsonb_build_object(
      'supplier_id', v_walk5,
      'lines', jsonb_build_array(jsonb_build_object('product_id', v_p5, 'unit_id', v_u5_base, 'unit_price_vnd', 10000, 'free_qty', 0, 'lots', jsonb_build_array(jsonb_build_object('quantity', 1))))
    ));
    v_rc_ids := v_rc_ids || (v_res->>'receipt_id')::uuid;

    -- Lùi ngày sau khi tạo đủ phiếu: số phiếu đếm theo ngày, lùi giữa chừng sẽ trùng số.
    update inventory.goods_receipts r
    set business_date = d.day
    from unnest(
      v_rc_ids,
      array[date '2026-11-20', date '2026-12-01', date '2026-11-28', date '2026-11-15']
    ) as d(id, day)
    where r.id = d.id;

    v_res := inventory.get_goods_receipt_form_options(v_t5);
    v_sups := v_res->'suppliers';
    if jsonb_array_length(v_sups) <> 5 then
      raise exception 'FAIL: t7f5 expected 5 suppliers, got %', jsonb_array_length(v_sups);
    end if;
    if v_sups->0->>'partner_id' <> v_sup5_a::text
       or v_sups->1->>'partner_id' <> v_sup5_b::text
       or v_sups->2->>'partner_id' <> v_walk5::text
       or v_sups->3->>'partner_id' <> v_sup5_c::text
       or v_sups->4->>'partner_id' <> v_sup5_d::text then
      raise exception 'FAIL: t7f5 supplier order mismatch: %', v_sups;
    end if;
    if v_sups->0->>'last_receipt_date' <> '2026-12-01'
       or v_sups->0->>'program_status' <> 'REACHED'
       or v_sups->1->>'program_status' <> 'ACTIVE'
       or v_sups->3->>'last_receipt_date' is not null
       or v_sups->3->>'program_status' is not null
       or v_sups->4->>'program_status' is not null then
      raise exception 'FAIL: t7f5 supplier metadata mismatch: %', v_sups;
    end if;
  end;

  raise notice 'ALL GOODS RECEIPT SQL TESTS PASSED!';
end;
$$;

