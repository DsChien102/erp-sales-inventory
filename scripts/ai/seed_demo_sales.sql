-- Lịch sử bán MÔ PHỎNG 12 tuần (28/09 – 20/12/2026) cho tổ chức "Đất" trên Supabase Dev, để thử trợ lý AI.
-- Chạy MỘT lần: dán cả file vào SQL Editor của project Dev rồi Run. Chạy lại thì bỏ qua, chỉ in bảng kết quả.
-- Không thêm begin / rollback: SQL Editor gửi cả file trong một lô, rollback sẽ huỷ luôn dữ liệu vừa tạo.
--
-- Dùng hàng, khách, giá bán, giá vốn và hai thành viên đang có của "Đất"; không tạo cửa hàng, hàng hay tài khoản mới.
--   * Chỉ thêm đơn ở những ngày trước đơn thật đầu tiên (21/12/2026); đơn, phiếu nhập, kiểm kê thật giữ nguyên.
--   * Mỗi mặt hàng có một dòng nhập ngày 27/09 đúng bằng tổng sẽ bán, nên tồn và giá trị tồn hiện tại KHÔNG đổi.
--   * Thêm 2 đơn nợ: ABC 600.000 (hẹn 15/12, quá hạn) và Công ty Thử 1.000.000 (hẹn 31/01/2027).
--   * Đặt ngưỡng nhập cho 4 mặt hàng chưa có ngưỡng: Thức ăn B, Bát ăn, Dây dắt, Sữa tắm C.
--   * Đơn mô phỏng có ghi chú "Dữ liệu mô phỏng"; không gửi lệnh xuất hoá đơn điện tử cho các đơn này.
-- Cả phần dựng nằm trong một khối: lỗi hoặc lệch số ở bước tự kiểm thì không lưu gì.
-- Lưu ý: sổ kho là sổ chỉ ghi thêm, nạp rồi không có nút hoàn tác. Script khoá sổ kho tới khi xong, chạy lúc không ai dùng Dev.

create or replace function pg_temp.demo_finalize(
  p_tenant uuid, p_actor uuid, p_store uuid, p_lines jsonb, p_key text, p_note text,
  p_method text, p_paid bigint default null, p_customer uuid default null, p_due date default null
)
returns jsonb
language plpgsql
as $$
declare
  v_priced jsonb;
  v_lines jsonb;
  v_snap_lines jsonb;
  v_total bigint;
  v_paid bigint;
begin
  perform set_config('request.jwt.claims', json_build_object('sub', p_actor::text, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', p_actor::text, true);

  -- Lấy đúng giá màn bán hàng đang dùng (kể cả giá riêng của khách)
  v_priced := pricing.preview_sales_working_state_pricing(
    p_tenant, p_store, p_customer, 'VND', 0, now(),
    (select jsonb_agg(jsonb_build_object(
       'local_line_id', l.ordinality::text, 'product_id', l.value ->> 'product_id',
       'product_unit_id', l.value ->> 'product_unit_id',
       'quantity_micros', (l.value ->> 'quantity_micros')::bigint) order by l.ordinality)
     from jsonb_array_elements(p_lines) with ordinality as l(value, ordinality))) -> 'lines';

  select jsonb_agg(l.value || jsonb_build_object('unit_price', jsonb_build_object(
           'amount_minor', (pr.value ->> 'applied_unit_price_minor')::bigint, 'currency_code', 'VND')) order by l.ordinality),
         jsonb_agg(jsonb_build_object(
           'lineId', 'line-' || l.ordinality::text,
           'product', jsonb_build_object('productId', l.value ->> 'product_id', 'displayName', p.name, 'sku', p.sku),
           'unit', jsonb_build_object('productUnitId', l.value ->> 'product_unit_id', 'unitName', pu.unit_name),
           'quantityMicros', (l.value ->> 'quantity_micros')::bigint,
           'lineTotal', jsonb_build_object('amountMinor', (pr.value ->> 'line_total_minor')::bigint)) order by l.ordinality),
         sum((pr.value ->> 'line_total_minor')::bigint)
  into v_lines, v_snap_lines, v_total
  from jsonb_array_elements(p_lines) with ordinality as l(value, ordinality)
  join jsonb_array_elements(v_priced) as pr(value) on pr.value ->> 'local_line_id' = l.ordinality::text
  join catalog.products p on p.id = (l.value ->> 'product_id')::uuid
  join catalog.product_units pu on pu.id = (l.value ->> 'product_unit_id')::uuid;

  v_paid := coalesce(p_paid, v_total);

  return sales.finalize_sales_order(
    p_command_id => gen_random_uuid(),
    p_tenant_id => p_tenant,
    p_actor_id => p_actor,
    p_store_id => p_store,
    p_source_draft_id => null,
    p_customer_id => p_customer,
    p_currency_code => 'VND',
    p_order_note => p_note,
    p_commercial_snapshot => jsonb_build_object(
      'store', (select jsonb_build_object('storeId', id::text, 'storeCode', code, 'displayName', display_name)
        from iam.stores where id = p_store),
      'seller', jsonb_build_object('actorId', p_actor::text, 'displayName', iam._member_display_name(p_actor)),
      'customer', case when p_customer is null then null
        else jsonb_build_object('customerId', p_customer::text,
          'displayName', (select display_name from partner.partners where partner_id = p_customer)) end,
      'lines', v_snap_lines),
    p_lines => v_lines,
    p_payment_intents => case when v_paid <= 0 then '[]'::jsonb
      else jsonb_build_array(jsonb_build_object('method', p_method,
        'amount', jsonb_build_object('amount_minor', v_paid, 'currency_code', 'VND'))) end,
    p_idempotency_key => p_key,
    p_payload_hash => 'h',
    p_correlation_id => gen_random_uuid()::text,
    p_payment_due_date => p_due
  );
end;
$$;


do $$
declare
  v_t constant uuid := 'bdfd60eb-0417-4321-b49d-ac3b596b9181';
  v_note constant text := 'Dữ liệu mô phỏng';
  v_tu constant date := date '2026-09-28';
  v_den constant date := date '2026-12-20';
  v_today date := inventory._today();
  v_abc constant uuid := 'e55d9995-62d1-45c1-a92f-f2cb3dfa1667';
  v_cty constant uuid := '93b7c52b-d06d-411e-94c5-d85553f1c316';
  v_tuan constant uuid := 'd414205a-cea4-4d19-bb1c-6eeadb87c3d4';
  v_owner uuid;
  v_staff uuid;
  v_store uuid;
  v_wh uuid;
  v_counter bigint;
  v_p record;
  v_o record;
  v_d date;
  v_rate numeric;
  v_q int;
  v_orders int;
  v_n int := 0;
  v_moves jsonb;
  v_lines jsonb;
  v_res jsonb;
  v_id uuid;
  v_at timestamptz;
  v_seq int;
  v_last date;
  v_bad text;
begin
  if not exists (select 1 from iam.tenants where id = v_t and display_name = 'Đất') then
    raise exception 'seed: không thấy tổ chức "Đất" — sai project? Chỉ chạy trên Dev.';
  end if;
  if exists (select 1 from sales.sales_orders where tenant_id = v_t and internal_note = v_note) then
    raise notice 'Đã nạp trước đó — bỏ qua phần dựng dữ liệu.';
    return;
  end if;
  if exists (select 1 from sales.sales_orders where tenant_id = v_t
             and (completed_at at time zone 'Asia/Ho_Chi_Minh')::date <= v_den) then
    raise exception 'seed: đã có đơn thật từ % trở về trước — dừng để không trộn vào ngày thật.', v_den;
  end if;

  select user_id into strict v_owner from iam.memberships where tenant_id = v_t and is_owner and is_active;
  select user_id into v_staff from iam.memberships
  where tenant_id = v_t and not is_owner and is_active order by created_at limit 1;
  v_staff := coalesce(v_staff, v_owner);
  select store_id, warehouse_id into strict v_store, v_wh
  from inventory.store_warehouse_assignments where tenant_id = v_t and status = 'active';

  perform setseed(0.42);

  -- Ảnh chụp trước khi nạp, để tự kiểm ở cuối
  create temp table demo_truoc on commit drop as
    select product_id, quantity_on_hand, ledger_value_vnd, moving_avg_cost, official_unit_cost
    from inventory.product_costs where tenant_id = v_t;
  create temp table demo_ton_truoc on commit drop as
    select product_id, lot_key, physical_quantity from inventory.stock_balances where tenant_id = v_t;
  select next_value into v_counter from sales.sales_order_number_counters
  where tenant_id = v_t and store_id = v_store and period_key = to_char(v_today, 'YYYYMMDD');

  -- Hàng đem bán: kiểu bán và số đơn vị bán mỗi ngày (đầu kỳ → cuối kỳ)
  create temp table demo_sp (
    idx int primary key, product_id uuid, unit_id uuid, kind text, rate_lo numeric, rate_hi numeric,
    quy_doi numeric, gia_von numeric
  ) on commit drop;
  insert into demo_sp (idx, product_id, unit_id, kind, rate_lo, rate_hi) values
    (1, '50755119-0719-426e-a36a-6cb80ab2dbfa', '2c9e9d88-fd22-4d6d-a28a-3c40f827d496', 'even',    4,   4),    -- Thức ăn B
    (2, '0d4debac-3afa-469a-a641-48d13e01c5cc', 'ec380b65-5018-4e83-b178-314d5775923b', 'erratic', 3,   3),    -- Thuốc A
    (3, '52a27166-7a41-4d61-90bf-0a3d126862d1', '2b17bfeb-d0ba-4853-a14a-d3f53f759980', 'even',    2.5, 2.5),  -- Sữa tắm C
    (4, 'a3e6ae09-4dc7-4108-a98b-aa6d0c9af02b', '92622c8d-81f5-4cf8-b486-b31618899632', 'slow',    1.5, 1.5),  -- Thuốc Muỗi
    (5, '0aef7ef9-f6b4-456e-9020-8e6b73ed3f46', '3ba450e0-e71d-4d19-a00c-f845978e9d4b', 'even',    3,   7),    -- Vòng cổ (tăng dần)
    (6, 'f4d14fdb-946b-4e6c-bec5-8adaec2ddeef', '1b2174a5-9fdb-4cf2-8903-1a186b42d4ca', 'even',    5,   5),    -- Bát ăn
    (7, '103d02d2-b57f-4544-bc0d-0bac0b519c6d', '0e5fdbe4-5dc0-4b2d-a584-19c612fc5353', 'even',    2,   6),    -- Dây dắt (tăng dần)
    (8, '7ee58c54-382f-4976-823d-4907b2e1f65f', '33d24aed-4338-4d6b-ab69-5f61dbb787ba', 'even',    5,   5);    -- Thuốc tẩy giun (hộp 10 viên)
  update demo_sp s
  set quy_doi = u.conversion_rate_to_base,
      gia_von = case when inventory._cost_method(v_t) = 'PERIODIC' then coalesce(c.official_unit_cost, c.moving_avg_cost)
                     else c.moving_avg_cost end
  from catalog.product_units u, inventory.product_costs c
  where u.id = s.unit_id and u.product_id = s.product_id and u.tenant_id = v_t and u.is_active
    and c.tenant_id = v_t and c.product_id = s.product_id;
  if exists (select 1 from demo_sp where quy_doi is null or coalesce(gia_von, 0) <= 0) then
    raise exception 'seed: có mặt hàng thiếu đơn vị bán hoặc giá vốn — dữ liệu "Đất" đã đổi, cần xem lại script.';
  end if;

  -- Kế hoạch: mỗi ngày 2–5 đơn; mỗi mặt hàng của ngày rơi vào một đơn
  create temp table demo_don (
    don int primary key, ngay date, khach uuid, ban uuid, cach text, tra bigint, hen date, luc time
  ) on commit drop;
  create temp table demo_dong (don int, idx int, qty int) on commit drop;
  for v_d in select g::date from generate_series(v_tu, v_den, interval '1 day') g loop
    v_orders := 2 + floor(random() * 4)::int;
    for v_q in 1..v_orders loop
      insert into demo_don (don, ngay, khach, ban, cach, luc)
      select (v_d - v_tu) * 10 + v_q, v_d,
             case when r.a < 0.08 then v_tuan when r.a < 0.14 then v_abc when r.a < 0.20 then v_cty end,
             case when r.b < 0.30 then v_staff else v_owner end,
             case when r.c < 0.30 then 'manualBankTransfer' else 'cash' end,
             time '08:00' + floor(r.d * 720) * interval '1 minute'
      from (select random() a, random() b, random() c, random() d) r;
    end loop;
    for v_p in select * from demo_sp order by idx loop
      v_rate := v_p.rate_lo + (v_p.rate_hi - v_p.rate_lo) * (v_d - v_tu) / (v_den - v_tu)::numeric;
      v_q := case v_p.kind
        when 'even'    then round(v_rate * (0.7 + 0.6 * random()))
        when 'erratic' then case when random() < 0.3 then round(v_rate * 3 * (0.7 + 0.6 * random())) else 0 end
        else                case when random() < v_rate / 2.0 then round(2 * (0.7 + 0.6 * random())) else 0 end
      end;
      if v_q > 0 then
        insert into demo_dong values ((v_d - v_tu) * 10 + 1 + floor(random() * v_orders)::int, v_p.idx, v_q);
      end if;
    end loop;
  end loop;
  delete from demo_don d where not exists (select 1 from demo_dong l where l.don = d.don);
  -- Hai đơn còn nợ
  insert into demo_don values
    (9001, date '2026-12-05', v_abc, v_staff, 'cash', 0,      date '2026-12-15', time '16:40'),
    (9002, date '2026-12-12', v_cty, v_owner, 'cash', 300000, date '2027-01-31', time '10:15');
  insert into demo_dong values (9001, 1, 4), (9002, 2, 10);

  -- Nhập đầu kỳ = tổng sẽ bán, giá trị = đúng tổng giá vốn sẽ xuất → tồn và giá trị tồn hiện tại không đổi
  select jsonb_agg(jsonb_build_object('product_id', x.product_id, 'quantity_delta', x.sl, 'unit_cost', x.gia_von,
                                      'amount_vnd', x.gt, 'movement_kind', 'RECEIPT'))
  into v_moves
  from (
    select s.product_id, s.gia_von, sum(l.qty * s.quy_doi) as sl, sum(round(l.qty * s.quy_doi * s.gia_von))::bigint as gt
    from demo_dong l join demo_sp s on s.idx = l.idx group by s.product_id, s.gia_von
  ) x;
  v_id := gen_random_uuid();
  perform inventory._post_movements(v_t, v_wh, 'SETUP', v_id, v_today, v_moves, v_owner);

  create temp table demo_ngay (movement_intent uuid primary key, luc timestamptz) on commit drop;
  insert into demo_ngay values (v_id, (v_tu - 1 + time '08:00') at time zone 'Asia/Ho_Chi_Minh');

  -- Chốt từng đơn bằng đúng hàm app dùng, rồi đưa về ngày và mã đơn của ngày đó
  for v_o in select * from demo_don order by ngay, luc, don loop
    v_n := v_n + 1;
    v_seq := case when v_o.ngay = v_last then v_seq + 1 else 1 end;
    v_last := v_o.ngay;
    select jsonb_agg(jsonb_build_object('product_id', s.product_id, 'product_unit_id', s.unit_id,
                                        'quantity_micros', l.qty * 1000000::bigint) order by s.idx)
    into v_lines
    from demo_dong l join demo_sp s on s.idx = l.idx where l.don = v_o.don;
    v_res := pg_temp.demo_finalize(v_t, v_o.ban, v_store, v_lines, 'ai-demo-dat-' || v_o.don, v_note,
                                   v_o.cach, v_o.tra, v_o.khach, case when v_o.hen is not null then v_today + 1 end);
    if v_res ->> 'status' is distinct from 'succeeded' then
      raise exception 'seed: đơn % ngày % lỗi: %', v_o.don, v_o.ngay, v_res;
    end if;
    v_id := (v_res ->> 'salesOrderId')::uuid;
    v_at := (v_o.ngay + v_o.luc) at time zone 'Asia/Ho_Chi_Minh';
    insert into demo_ngay values (v_id, v_at);
    update sales.sales_orders
    set completed_at = v_at, created_at = v_at, updated_at = v_at,
        order_code = 'DH' || to_char(v_o.ngay, 'YYYYMMDD') || lpad(v_seq::text, 4, '0')
    where tenant_id = v_t and id = v_id;
    if v_o.hen is not null then
      update receivable.sales_order_settlements set payment_due_date = v_o.hen
      where tenant_id = v_t and sales_order_id = v_id;
    end if;
  end loop;

  update sales.sales_order_lines l set created_at = n.luc
  from demo_ngay n where l.tenant_id = v_t and l.sales_order_id = n.movement_intent;
  update receivable.sales_payment_transactions pt set occurred_at = n.luc, created_at = n.luc
  from receivable.sales_order_settlements s join demo_ngay n on n.movement_intent = s.sales_order_id
  where pt.tenant_id = v_t and pt.sales_order_settlement_id = s.id;
  update receivable.sales_order_settlements s
  set created_at = n.luc, updated_at = n.luc, settled_at = case when s.settled_at is not null then n.luc end
  from demo_ngay n where s.tenant_id = v_t and s.sales_order_id = n.movement_intent;

  -- Trả lại bộ đếm mã đơn của hôm nay
  if v_counter is null then
    delete from sales.sales_order_number_counters
    where tenant_id = v_t and store_id = v_store and period_key = to_char(v_today, 'YYYYMMDD');
  else
    update sales.sales_order_number_counters set next_value = v_counter
    where tenant_id = v_t and store_id = v_store and period_key = to_char(v_today, 'YYYYMMDD');
  end if;

  -- Bỏ lệnh xuất hoá đơn điện tử và sự kiện của các đơn mô phỏng (cùng giao dịch nên bộ xử lý không kịp thấy)
  delete from einvoice.internal_commands c using demo_ngay n
  where c.tenant_id = v_t and c.payload ->> 'sales_order_id' = n.movement_intent::text;
  delete from sales.outbox_messages m using demo_ngay n
  where m.tenant_id = v_t and m.payload ->> 'salesOrderId' = n.movement_intent::text;

  -- Đưa sổ kho và sổ giá trị về ngày của đơn. Sổ chỉ cho ghi thêm nên tạm tắt đúng hai trigger chặn sửa.
  alter table inventory.stock_movements disable trigger trg_stock_movements_forbid_mutation;
  alter table inventory.value_movements disable trigger trg_value_movements_forbid_mutation;
  update inventory.stock_movements sm
  set business_date = (n.luc at time zone 'Asia/Ho_Chi_Minh')::date, created_at = n.luc
  from demo_ngay n where sm.tenant_id = v_t and sm.intent_id = n.movement_intent;
  update inventory.value_movements vm
  set business_date = sm.business_date, created_at = sm.created_at
  from inventory.stock_movements sm join demo_ngay n on n.movement_intent = sm.intent_id
  where vm.tenant_id = v_t and sm.tenant_id = v_t and vm.movement_id = sm.id;
  alter table inventory.stock_movements enable trigger trg_stock_movements_forbid_mutation;
  alter table inventory.value_movements enable trigger trg_value_movements_forbid_mutation;

  update inventory.product_costs c set moving_avg_cost = b.moving_avg_cost
  from demo_truoc b where c.tenant_id = v_t and c.product_id = b.product_id;

  -- Ngưỡng nhập cho hàng chưa đặt
  insert into inventory.product_stock_policies (tenant_id, product_id, reorder_threshold, target_level, updated_by)
  values (v_t, '50755119-0719-426e-a36a-6cb80ab2dbfa', 15, 60, v_owner),    -- Thức ăn B
         (v_t, 'f4d14fdb-946b-4e6c-bec5-8adaec2ddeef', 40, 100, v_owner),   -- Bát ăn
         (v_t, '103d02d2-b57f-4544-bc0d-0bac0b519c6d', 30, 100, v_owner),   -- Dây dắt
         (v_t, '52a27166-7a41-4d61-90bf-0a3d126862d1', 20, 80, v_owner)     -- Sữa tắm C
  on conflict (tenant_id, product_id) do nothing;

  perform set_config('request.jwt.claims', '', true);
  perform set_config('request.jwt.claim.sub', '', true);

  -- Tự kiểm: lệch thì huỷ cả khối
  select string_agg(p.name, ', ') into v_bad
  from demo_truoc b
  join inventory.product_costs c on c.tenant_id = v_t and c.product_id = b.product_id
  join catalog.products p on p.id = b.product_id
  where (c.quantity_on_hand, c.ledger_value_vnd, c.moving_avg_cost, c.official_unit_cost)
        is distinct from (b.quantity_on_hand, b.ledger_value_vnd, b.moving_avg_cost, b.official_unit_cost);
  if v_bad is not null then
    raise exception 'seed: giá trị tồn bị đổi ở: %', v_bad;
  end if;
  if exists (
    (select product_id, lot_key, physical_quantity from inventory.stock_balances where tenant_id = v_t and physical_quantity <> 0
     except select product_id, lot_key, physical_quantity from demo_ton_truoc)
    union all
    (select product_id, lot_key, physical_quantity from demo_ton_truoc where physical_quantity <> 0
     except select product_id, lot_key, physical_quantity from inventory.stock_balances where tenant_id = v_t)) then
    raise exception 'seed: số tồn bị đổi.';
  end if;
  if exists (select 1 from sales.sales_orders where tenant_id = v_t and internal_note = v_note
             and (completed_at at time zone 'Asia/Ho_Chi_Minh')::date not between v_tu and v_den)
     or exists (select 1 from inventory.stock_movements sm join demo_ngay n on n.movement_intent = sm.intent_id
                where sm.tenant_id = v_t and sm.business_date > v_den) then
    raise exception 'seed: có đơn hoặc dòng kho chưa về đúng ngày.';
  end if;

  raise notice 'Đã tạo % đơn mô phỏng từ % đến %.', v_n, v_tu, v_den;
end;
$$;

-- Kết quả -----------------------------------------------------------------------
-- Một câu lệnh duy nhất: giả lập phiên của chủ cửa hàng rồi đọc dự báo nhập hàng.
with who as materialized (
  select m.tenant_id,
         set_config('request.jwt.claims', json_build_object('sub', m.user_id::text, 'role', 'authenticated')::text, true) as claims,
         set_config('request.jwt.claim.sub', m.user_id::text, true) as sub
  from iam.memberships m
  where m.tenant_id = 'bdfd60eb-0417-4321-b49d-ac3b596b9181' and m.is_owner
)
select e->>'name' as ten, e->>'available' as ton, e->>'reorder_threshold' as nguong, e->>'daily_rate' as ban_ngay,
       e->>'days_left' as con_ngay, e->>'suggest_qty' as nen_nhap,
       (select count(*) from sales.sales_orders so
        where so.tenant_id = w.tenant_id and so.internal_note = 'Dữ liệu mô phỏng') as so_don_mo_phong
from who w,
     lateral jsonb_array_elements(
       inventory.get_purchase_forecast(
         case when w.claims is not null and w.sub is not null then w.tenant_id end, null, false, 20)->'rows') e;
