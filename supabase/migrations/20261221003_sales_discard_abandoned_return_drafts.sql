-- Tự bỏ phiếu đổi/trả nháp bị bỏ dở (TH-05 BR-41, BR-53).
--
-- "Tiếp tục" ở màn đổi/trả lưu phiếu nháp ngay. Tải lại trang, đóng tab hay mất mạng
-- thì app không kịp gọi cancel_return_exchange, nháp nằm lại và khoá luôn việc huỷ đơn
-- (DRAFT_RETURN_ACTIVE) dù không có chỗ nào mở lại nháp đó.
--
-- Từ đây: lập phiếu mới hoặc huỷ đơn thì nháp cũ của đơn tự chuyển `cancelled`; kiểm
-- trước khi huỷ không còn tính nháp là lý do chặn. Giữ nguyên chữ ký; phần còn lại của
-- ba hàm chép nguyên từ bản đang chạy trên Dev (pg_get_functiondef, 2026-12-21).

-- `skip locked`: confirm_return_exchange khoá phiếu trước rồi mới khoá đơn, còn hai hàm
-- gọi vào đây đã khoá đơn trước. Chờ khoá phiếu ở đây có thể gây deadlock.
create or replace function sales._discard_draft_return_exchanges(
  p_tenant_id uuid,
  p_sales_order_id uuid
)
returns void
language sql
security definer
set search_path = sales, pg_temp
as $$
  update sales.return_exchange_orders r
  set status = 'cancelled',
      version = r.version + 1,
      updated_at = now()
  where r.id in (
    select d.id
    from sales.return_exchange_orders d
    where d.tenant_id = p_tenant_id
      and d.sales_order_id = p_sales_order_id
      and d.status = 'draft'
    for update skip locked
  );
$$;

revoke all on function sales._discard_draft_return_exchanges(uuid, uuid)
  from public, anon, authenticated;

CREATE OR REPLACE FUNCTION sales.start_return_exchange(command_id text, tenant_id uuid, actor_id uuid, sales_order_id uuid, entry_source text, lines jsonb, idempotency_key text, payload_hash text, correlation_id text, causation_id text DEFAULT NULL::text, expected_source_version integer DEFAULT NULL::integer, reference_decision jsonb DEFAULT '{}'::jsonb, reason text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'sales', 'iam', 'public', 'pg_temp'
AS $function$
#variable_conflict use_column
declare
  v_order sales.sales_orders%rowtype;
  v_settlement receivable.sales_order_settlements%rowtype;
  v_session_id uuid := gen_random_uuid();
  v_reference_number text;
  v_seq bigint;
  v_line jsonb;
  v_kind text;
  v_role text;
  v_line_seq integer := 0;
  v_product_snapshot jsonb;
  v_unit_snapshot jsonb;
  v_unit_price_minor bigint;
  v_line_id uuid;
  v_orig uuid;
  v_src_exchange uuid;
  v_qty bigint;
  v_base_qty bigint;
  v_src_product_id uuid;
  v_src_product_unit_id uuid;
  v_idem jsonb;
  v_correlation uuid;
  v_result jsonb;
  v_product_src jsonb;
  v_unit_src jsonb;
  v_priced jsonb;
begin
  if auth.uid() is distinct from start_return_exchange.actor_id
    or iam.has_permission(
      start_return_exchange.tenant_id, 'sales.return_exchange.create'
    ) is not true then
    raise exception using message = jsonb_build_object(
      'code', 'PERMISSION_DENIED', 'message', 'Permission denied.'
    )::text;
  end if;

  if start_return_exchange.entry_source is distinct from 'standard'
    and start_return_exchange.entry_source is distinct from 'full_return_from_cancel_attempt' then
    raise exception using message = jsonb_build_object(
      'code', 'RETURN_EXCHANGE_BLOCKED',
      'message', 'entry_source must be standard or full_return_from_cancel_attempt.'
    )::text;
  end if;

  begin
    v_correlation := nullif(trim(coalesce(correlation_id, '')), '')::uuid;
  exception when others then
    raise exception using message = jsonb_build_object(
      'code', 'CONTEXT_INVALID', 'message', 'Correlation id is invalid.'
    )::text;
  end;
  if v_correlation is null then
    begin
      v_correlation := nullif(trim(coalesce(command_id, '')), '')::uuid;
    exception when others then
      v_correlation := gen_random_uuid();
    end;
  end if;

  perform pg_advisory_xact_lock(
    hashtextextended(
      start_return_exchange.tenant_id::text || ':start_return_exchange:' ||
      start_return_exchange.idempotency_key, 0
    )
  );

  v_idem := sales._begin_sales_idempotency(
    tenant_id, 'start_return_exchange', idempotency_key, payload_hash);
  if v_idem ->> 'decision' = 'replay' then
    return coalesce(v_idem -> 'result_snapshot', '{}'::jsonb);
  end if;
  if v_idem ->> 'decision' = 'in_progress' then
    raise exception using message = jsonb_build_object(
      'code', 'IN_PROGRESS', 'message', 'Return/exchange start is already in progress.'
    )::text;
  end if;

  select * into v_order
  from sales.sales_orders
  where sales_orders.id = start_return_exchange.sales_order_id
    and sales_orders.tenant_id = start_return_exchange.tenant_id
  for update;
  if not found then
    raise exception using message = jsonb_build_object(
      'code', 'NOT_FOUND', 'message', 'Sales order not found.',
      'details', jsonb_build_object('salesOrderId', start_return_exchange.sales_order_id)
    )::text;
  end if;

  perform sales._assert_sales_actor(
    tenant_id, actor_id, v_order.store_id, 'sales.return_exchange.create'
  );

  if expected_source_version is not null
     and v_order.version is distinct from expected_source_version then
    raise exception using message = jsonb_build_object(
      'code', 'STALE_VERSION', 'message', 'Sales order version is stale.'
    )::text;
  end if;

  if v_order.lifecycle_status is distinct from 'completed' then
    raise exception using message = jsonb_build_object(
      'code', 'RETURN_EXCHANGE_BLOCKED',
      'message', 'Only completed sales orders may start a return/exchange.'
    )::text;
  end if;

  if exists (
    select 1 from sales.sales_order_cancellations c
    where c.tenant_id = start_return_exchange.tenant_id
      and c.sales_order_id = v_order.id
      and c.status in ('requested', 'validating', 'confirmed', 'processing', 'completed')
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'RETURN_EXCHANGE_BLOCKED',
      'message', 'A competing cancellation blocks return/exchange entry.',
      'details', jsonb_build_object('reason', 'COMPETING_CANCELLATION')
    )::text;
  end if;

  select * into v_settlement
  from receivable.sales_order_settlements
  where sales_order_settlements.sales_order_id = v_order.id
    and sales_order_settlements.tenant_id = start_return_exchange.tenant_id
  order by version desc, id desc
  limit 1;

  if exists (
    select 1 from jsonb_array_elements(coalesce(start_return_exchange.lines, '[]'::jsonb)) elem
    where (elem ->> 'kind') = 'returnLine'
      and (nullif(elem ->> 'original_sales_order_line_id', '') is not null)
          = (nullif(elem ->> 'source_exchange_line_id', '') is not null)
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'RETURN_EXCHANGE_BLOCKED',
      'message', 'Returned lines require exactly one source: original or exchange.'
    )::text;
  end if;

  if exists (
    select 1 from jsonb_array_elements(coalesce(start_return_exchange.lines, '[]'::jsonb)) elem
    where (elem ->> 'kind') = 'exchangeLine'
      and (
        nullif(btrim(coalesce(elem ->> 'reason_code', '')), '') is not null
        or nullif(btrim(coalesce(elem ->> 'condition_code', '')), '') is not null
        or nullif(elem ->> 'original_sales_order_line_id', '') is not null
      )
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'RETURN_EXCHANGE_BLOCKED',
      'message', 'Exchange lines forbid reason_code, condition_code, and original_sales_order_line_id.'
    )::text;
  end if;

  if exists (
    select 1 from jsonb_array_elements(coalesce(start_return_exchange.lines, '[]'::jsonb)) elem
    where (elem ->> 'kind') = 'returnLine'
      and nullif(elem ->> 'original_sales_order_line_id', '') is not null
      and not exists (
        select 1 from sales.sales_order_lines sol
        where sol.id = (elem ->> 'original_sales_order_line_id')::uuid
          and sol.sales_order_id = v_order.id
          and sol.tenant_id = start_return_exchange.tenant_id
      )
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'RETURN_EXCHANGE_BLOCKED',
      'message', 'Returned lines must reference a line on the source sales order.'
    )::text;
  end if;

  -- Requested-vs-remaining guard for lines returning against an original sales
  -- order line. Lines carrying source_exchange_line_id (returning a previously
  -- exchanged-in unit) have a null original_line_id here, so the inner join
  -- below naturally excludes them; the strict remaining-quantity check for
  -- exchange-source lines is enforced in get_returnable/confirm (Tasks 3/5).
  if exists (
    select 1
    from (
      select (elem ->> 'original_sales_order_line_id')::uuid as original_line_id,
             sum((elem ->> 'quantity_micros')::bigint) as requested_micros
      from jsonb_array_elements(coalesce(start_return_exchange.lines, '[]'::jsonb)) elem
      where (elem ->> 'kind') = 'returnLine'
      group by 1
    ) req
    inner join sales.sales_order_lines sol
      on sol.id = req.original_line_id
     and sol.sales_order_id = v_order.id
    where req.requested_micros > greatest(
      sol.quantity_micros - coalesce((
        select sum(rl.quantity_micros)
        from sales.return_exchange_lines rl
        join sales.return_exchange_orders r
          on r.id = rl.return_exchange_order_id and r.tenant_id = rl.tenant_id
        where r.tenant_id = start_return_exchange.tenant_id
          and r.sales_order_id = v_order.id
          and r.status in ('confirmed', 'processing', 'completed')
          and rl.line_role = 'returned'
          and rl.original_sales_order_line_id = sol.id
          and rl.source_sales_order_id = v_order.id
      ), 0),
      0
    )
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'RETURN_QUANTITY_EXCEEDED',
      'message', 'Requested return quantity exceeds remaining returnable quantity.'
    )::text;
  end if;

  -- Per-order occurrence number: the Nth return/exchange opened against this
  -- source order (1-based, counting every status incl. cancelled so numbers
  -- are never reused). Serialise concurrent starts on the same source order so
  -- two sessions cannot claim the same suffix.
  perform pg_advisory_xact_lock(
    hashtextextended(
      start_return_exchange.tenant_id::text || ':start_return_exchange:order:' ||
      v_order.id::text, 0
    )
  );

  -- Phiếu nháp cũ của đơn (tải lại trang, đóng tab giữa chừng) không mở lại được
  -- từ app: phiếu mới thay phiếu cũ.
  perform sales._discard_draft_return_exchanges(
    start_return_exchange.tenant_id, v_order.id
  );

  select count(*) + 1
  into v_seq
  from sales.return_exchange_orders
  where return_exchange_orders.tenant_id = start_return_exchange.tenant_id
    and return_exchange_orders.sales_order_id = v_order.id;

  -- DT<source order code digits>-NN, e.g. DH202608190002 -> DT202608190002-01.
  v_reference_number := 'DT' || regexp_replace(v_order.order_code, '^DH', '')
    || '-' || lpad(v_seq::text, 2, '0');

  insert into sales.return_exchange_orders (
    id, tenant_id, sales_order_id, status, version, source_order_version,
    created_by_user_id, reason, currency_code,
    entry_source, source_settlement_version, reference_number, correlation_id
  ) values (
    v_session_id, start_return_exchange.tenant_id, v_order.id,
    'draft', 1, v_order.version, start_return_exchange.actor_id,
    nullif(btrim(start_return_exchange.reason), ''),
    v_order.currency_code,
    start_return_exchange.entry_source,
    coalesce(v_settlement.version, 1), v_reference_number,
    start_return_exchange.correlation_id
  );

  for v_line in
    select value from jsonb_array_elements(coalesce(start_return_exchange.lines, '[]'::jsonb))
  loop
    v_line_seq := v_line_seq + 1;
    v_kind := v_line ->> 'kind';
    v_role := case when v_kind = 'returnLine' then 'returned' else 'exchange' end;
    v_line_id := gen_random_uuid();
    v_orig := nullif(v_line ->> 'original_sales_order_line_id', '')::uuid;
    v_src_exchange := nullif(v_line ->> 'source_exchange_line_id', '')::uuid;
    v_qty := (v_line ->> 'quantity_micros')::bigint;
    v_unit_price_minor := 0;
    v_product_snapshot := '{}'::jsonb;
    v_unit_snapshot := '{}'::jsonb;

    if v_role = 'returned' then
      if v_src_exchange is not null then
        -- Returning a previously exchanged-in unit: snapshot/price come from
        -- the source exchange line, not from the original sales order line.
        select rl.unit_value_minor, rl.product_snapshot, rl.product_unit_snapshot,
               rl.product_id, rl.product_unit_id
          into v_unit_price_minor, v_product_snapshot, v_unit_snapshot,
               v_src_product_id, v_src_product_unit_id
        from sales.return_exchange_lines rl
        join sales.return_exchange_orders r
          on r.id = rl.return_exchange_order_id and r.tenant_id = rl.tenant_id
        where rl.id = v_src_exchange
          and rl.tenant_id = start_return_exchange.tenant_id
          and rl.line_role = 'exchange'
          and r.sales_order_id = v_order.id
          and r.status in ('confirmed', 'processing', 'completed');
        if v_unit_price_minor is null then
          raise exception using message = jsonb_build_object(
            'code', 'RETURN_EXCHANGE_BLOCKED',
            'message', 'Source exchange line snapshot is missing.'
          )::text;
        end if;
      else
        -- Giá trị 1 đơn vị hàng trả = giá khách thực trả (đã trừ chiết khấu),
        -- khớp tiền hoàn ở evaluate_return_exchange_valuation. Không chép
        -- unit_price_minor: với dòng có chiết khấu đó là giá niêm yết.
        select round(sol.line_total_minor::numeric * 1000000 / sol.quantity_micros)::bigint,
               sol.product_snapshot, sol.product_unit_snapshot,
               sol.product_id, sol.product_unit_id
          into v_unit_price_minor, v_product_snapshot, v_unit_snapshot,
               v_src_product_id, v_src_product_unit_id
        from sales.sales_order_lines sol
        where sol.id = v_orig
          and sol.sales_order_id = v_order.id
          and sol.tenant_id = start_return_exchange.tenant_id;
        if v_unit_price_minor is null then
          raise exception using message = jsonb_build_object(
            'code', 'RETURN_EXCHANGE_BLOCKED',
            'message', 'Returned line commercial unit price snapshot is missing.'
          )::text;
        end if;
      end if;
    else
      v_product_src := coalesce(
        start_return_exchange.reference_decision -> 'exchange_products_by_product_unit_id'
          -> (v_line ->> 'product_unit_id'),
        '{}'::jsonb
      );
      v_unit_src := coalesce(
        start_return_exchange.reference_decision -> 'exchange_units_by_product_unit_id'
          -> (v_line ->> 'product_unit_id'),
        '{}'::jsonb
      );
      v_priced := coalesce(
        start_return_exchange.reference_decision -> 'exchange_prices_by_product_unit_id'
          -> (v_line ->> 'product_unit_id'),
        '{}'::jsonb
      );
      v_product_snapshot := v_product_src;
      v_unit_snapshot := v_unit_src;
      -- Plan 2: server tự tính giá món đổi; giá app gửi chỉ để đối chiếu.
      v_unit_price_minor := sales._assert_exchange_price(
        start_return_exchange.tenant_id, v_order,
        (v_line ->> 'product_id')::uuid, (v_line ->> 'product_unit_id')::uuid,
        (v_priced ->> 'amountMinor')::bigint
      );
    end if;

    if v_role = 'returned'
       and (v_src_product_id is distinct from (v_line ->> 'product_id')::uuid
         or v_src_product_unit_id is distinct from (v_line ->> 'product_unit_id')::uuid) then
      raise exception using message = jsonb_build_object(
        'code', 'RETURN_EXCHANGE_BLOCKED',
        'message', 'Hàng trả phải cùng sản phẩm và đơn vị với dòng gốc.'
      )::text;
    end if;
    if v_role = 'exchange' then
      v_unit_snapshot := coalesce(v_unit_snapshot, '{}'::jsonb) || jsonb_build_object(
        'conversionRateToBase',
        sales._product_unit_conversion_rate(
          start_return_exchange.tenant_id,
          (v_line ->> 'product_id')::uuid,
          (v_line ->> 'product_unit_id')::uuid
        )
      );
    end if;
    v_base_qty := sales._base_quantity_micros(
      v_qty, (v_unit_snapshot ->> 'conversionRateToBase')::numeric
    );

    insert into sales.return_exchange_lines (
      id, tenant_id, return_exchange_order_id, source_sales_order_id, line_sequence,
      line_role, original_sales_order_line_id, source_exchange_line_id, product_id, product_unit_id,
      quantity_micros, base_quantity_micros, unit_value_minor,
      return_reason_code, return_condition_code, product_snapshot, product_unit_snapshot
    ) values (
      v_line_id, start_return_exchange.tenant_id, v_session_id, v_order.id, v_line_seq,
      v_role, v_orig, v_src_exchange, (v_line ->> 'product_id')::uuid, (v_line ->> 'product_unit_id')::uuid,
      v_qty, v_base_qty, v_unit_price_minor,
      case when v_role = 'returned' then upper(nullif(btrim(v_line ->> 'reason_code'), '')) else null end,
      case when v_role = 'returned' then upper(nullif(btrim(v_line ->> 'condition_code'), '')) else null end,
      coalesce(v_product_snapshot, '{}'::jsonb),
      coalesce(v_unit_snapshot, '{}'::jsonb)
    );
  end loop;

  v_result := sales._get_return_exchange_context(
    start_return_exchange.tenant_id, start_return_exchange.actor_id, v_session_id
  ) -> 'draft';
  perform sales._complete_sales_idempotency(
    tenant_id, 'start_return_exchange', trim(idempotency_key),
    'succeeded', v_result);
  return v_result;
end;
$function$;

CREATE OR REPLACE FUNCTION sales.confirm_sales_order_cancellation(command_id text, tenant_id uuid, actor_id uuid, sales_order_id uuid, reason_text text, idempotency_key text, payload_hash text, correlation_id text, causation_id text DEFAULT NULL::text, expected_order_version integer DEFAULT NULL::integer, expected_settlement_version integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'sales', 'iam', 'inventory', 'public', 'pg_temp'
AS $function$
declare
  v_order sales.sales_orders%rowtype;
  v_settlement receivable.sales_order_settlements%rowtype;
  v_inserted sales.sales_order_cancellations%rowtype;
  v_net_confirmed_collection_minor bigint;
  v_reason_text text;
  v_resulting_version bigint;
  v_outstanding_minor bigint := 0;
  v_decision_snapshot jsonb;
  v_idem jsonb;
  v_correlation uuid;
  v_result jsonb;
  v_id uuid := gen_random_uuid();
begin
  if tenant_id is null or nullif(btrim(idempotency_key), '') is null then
    raise exception using message = jsonb_build_object(
      'code', 'FIELD_NOT_ALLOWED',
      'message', 'Required cancellation identity is missing.'
    )::text;
  end if;

  begin
    v_correlation := nullif(trim(coalesce(correlation_id, '')), '')::uuid;
  exception when others then
    raise exception using message = jsonb_build_object(
      'code', 'CONTEXT_INVALID', 'message', 'Correlation id is invalid.'
    )::text;
  end;
  if v_correlation is null then
    begin
      v_correlation := nullif(trim(coalesce(command_id, '')), '')::uuid;
    exception when others then
      v_correlation := gen_random_uuid();
    end;
  end if;

  v_idem := sales._begin_sales_idempotency(
    tenant_id, 'confirm_sales_order_cancellation', idempotency_key, payload_hash);
  if v_idem ->> 'decision' = 'replay' then
    return coalesce(v_idem -> 'result_snapshot', '{}'::jsonb);
  end if;
  if v_idem ->> 'decision' = 'in_progress' then
    raise exception using message = jsonb_build_object(
      'code', 'IN_PROGRESS', 'message', 'Cancellation is already in progress.'
    )::text;
  end if;

  if nullif(btrim(command_id), '') is null
    or actor_id is null
    or sales_order_id is null
    or nullif(btrim(payload_hash), '') is null
    or nullif(btrim(correlation_id), '') is null
    or expected_order_version is null
    or expected_order_version <= 0
    or expected_settlement_version is null
    or expected_settlement_version <= 0 then
    raise exception using message = jsonb_build_object(
      'code', 'FIELD_NOT_ALLOWED',
      'message', 'Required cancellation arguments are missing or invalid.'
    )::text;
  end if;

  if auth.uid() is distinct from actor_id
    or iam.has_permission(tenant_id, 'sales.order.cancel') is not true then
    raise exception using message = jsonb_build_object(
      'code', 'PERMISSION_DENIED', 'message', 'Permission denied.'
    )::text;
  end if;

  select * into v_order
  from sales.sales_orders
  where sales_orders.id = confirm_sales_order_cancellation.sales_order_id
    and sales_orders.tenant_id = confirm_sales_order_cancellation.tenant_id
  for update;
  if not found then
    raise exception using message = jsonb_build_object(
      'code', 'NOT_FOUND', 'message', 'Sales order not found.',
      'details', jsonb_build_object('salesOrderId', sales_order_id)
    )::text;
  end if;

  perform sales._assert_sales_actor(
    tenant_id, actor_id, v_order.store_id, 'sales.order.cancel'
  );

  select * into v_settlement
  from receivable.sales_order_settlements
  where sales_order_settlements.sales_order_id = v_order.id
    and sales_order_settlements.tenant_id = confirm_sales_order_cancellation.tenant_id
  order by sales_order_settlements.version desc, sales_order_settlements.id desc
  limit 1
  for update;
  if not found then
    raise exception using message = jsonb_build_object(
      'code', 'DEPENDENCY_UNAVAILABLE',
      'message', 'Authoritative settlement is unavailable.'
    )::text;
  end if;

  if v_order.version is distinct from expected_order_version
    or v_settlement.version is distinct from expected_settlement_version then
    raise exception using message = jsonb_build_object(
      'code', 'STALE_VERSION',
      'message', 'Sales order or settlement version is stale.',
      'details', jsonb_build_object(
        'expectedOrderVersion', expected_order_version,
        'actualOrderVersion', v_order.version,
        'expectedSettlementVersion', expected_settlement_version,
        'actualSettlementVersion', v_settlement.version
      )
    )::text;
  end if;

  if v_order.lifecycle_status is distinct from 'completed' then
    raise exception using message = jsonb_build_object(
      'code', 'CANCELLATION_BLOCKED',
      'message', 'Only completed sales orders may be cancelled.',
      'details', jsonb_build_object(
        'reason', case
          when v_order.lifecycle_status = 'cancelled' then 'ORDER_ALREADY_CANCELLED'
          else 'INVALID_LIFECYCLE'
        end
      )
    )::text;
  end if;

  v_net_confirmed_collection_minor := coalesce(v_settlement.net_collected_amount_minor, 0);
  if v_net_confirmed_collection_minor <> 0 then
    raise exception using message = jsonb_build_object(
      'code', 'CANCELLATION_BLOCKED',
      'message', 'Net confirmed collection must be zero for EP-05 cancellation.',
      'details', jsonb_build_object(
        'reason', 'PAYMENT_ALREADY_COLLECTED',
        'netConfirmedCollectionMinor', v_net_confirmed_collection_minor
      )
    )::text;
  end if;

  if exists (
    select 1 from sales.sales_order_cancellations c
    where c.tenant_id = confirm_sales_order_cancellation.tenant_id
      and c.sales_order_id = confirm_sales_order_cancellation.sales_order_id
      and c.status in ('requested', 'validating', 'confirmed', 'processing', 'completed')
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'CANCELLATION_BLOCKED',
      'message', 'A competing sales order cancellation is already in progress or committed.',
      'details', jsonb_build_object('reason', 'COMPETING_CANCELLATION')
    )::text;
  end if;

  if exists (
    select 1 from sales.return_exchange_orders r
    where r.tenant_id = confirm_sales_order_cancellation.tenant_id
      and r.sales_order_id = confirm_sales_order_cancellation.sales_order_id
      and r.status in ('confirmed', 'processing', 'completed')
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'CANCELLATION_BLOCKED',
      'message', 'A confirmed, processing, or completed return/exchange blocks cancellation.',
      'details', jsonb_build_object('reason', 'RETURN_EXCHANGE_CONFLICT')
    )::text;
  end if;

  -- Bỏ phiếu đổi/trả nháp của đơn. Còn sót nghĩa là phiếu đang được lưu / xác nhận
  -- đúng lúc này: chặn như cũ.
  perform sales._discard_draft_return_exchanges(
    confirm_sales_order_cancellation.tenant_id, v_order.id
  );

  if exists (
    select 1 from sales.return_exchange_orders r
    where r.tenant_id = confirm_sales_order_cancellation.tenant_id
      and r.sales_order_id = confirm_sales_order_cancellation.sales_order_id
      and r.status = 'draft'
  ) then
    raise exception using message = jsonb_build_object(
      'code', 'CANCELLATION_BLOCKED',
      'message', 'Resolve or discard the draft return/exchange before cancelling.',
      'details', jsonb_build_object('reason', 'DRAFT_RETURN_ACTIVE')
    )::text;
  end if;

  v_reason_text := btrim(coalesce(reason_text, ''));

  v_outstanding_minor := coalesce(v_settlement.outstanding_amount_minor, 0);

  v_resulting_version := v_order.version + 1;
  v_decision_snapshot := jsonb_build_object(
    'netConfirmedCollectionMinor', v_net_confirmed_collection_minor,
    'sourceOrderVersion', v_order.version,
    'sourceSettlementVersion', v_settlement.version,
    'resultingOrderVersion', v_resulting_version,
    'payloadHash', payload_hash,
    'correlationId', correlation_id,
    'causationId', causation_id,
    'reasonText', v_reason_text,
    -- Model B handoff deferred: downstream impacts are not tracked by Sales.
    'impacts', jsonb_build_object(
      'inventory', 'not_required',
      'receivable', 'not_required',
      'eInvoice', 'not_required',
      'pricing', 'required',
      'reporting', 'required'
    )
  );

  insert into sales.sales_order_cancellations (
    id, tenant_id, sales_order_id, status, source_order_version,
    requested_by_user_id, reason, precheck_snapshot, confirmed_at
  ) values (
    v_id,
    confirm_sales_order_cancellation.tenant_id,
    confirm_sales_order_cancellation.sales_order_id,
    'confirmed',
    v_order.version,
    confirm_sales_order_cancellation.actor_id,
    nullif(v_reason_text, ''),
    v_decision_snapshot,
    now()
  )
  returning * into v_inserted;

  update sales.sales_orders
  set lifecycle_status = 'cancelled',
      cancelled_at = coalesce(cancelled_at, now()),
      version = v_resulting_version,
      updated_at = now()
  where id = confirm_sales_order_cancellation.sales_order_id
    and sales_orders.tenant_id = confirm_sales_order_cancellation.tenant_id;

  -- Reverse sale in inventory ledger
  perform inventory._reverse_sale(
    confirm_sales_order_cancellation.tenant_id,
    v_order.store_id,
    'SALES_CANCELLATION',
    v_inserted.id,
    (
      select jsonb_agg(jsonb_build_object(
        'line_id', sol.id,
        'source_intent_type', 'SALES_ORDER',
        'source_intent_line_id', sol.id,
        'product_id', sol.product_id,
        'base_qty', sol.base_quantity_micros::numeric / 1000000.0
      ))
      from sales.sales_order_lines sol
      where sol.tenant_id = confirm_sales_order_cancellation.tenant_id
        and sol.sales_order_id = v_order.id
    ),
    confirm_sales_order_cancellation.actor_id
  );

  -- B4b: huy don -> triet tieu nghia vu con lai (current_payable -> 0), mot lan/nguon
  -- (source_id = cancellation). Giu nguyen tien thuong mai goc; chi doi nghia vu.
  if v_settlement.id is not null then
    perform sales._apply_settlement_obligation_adjustment(
      confirm_sales_order_cancellation.tenant_id,
      v_settlement.id,
      'cancellation',
      v_inserted.id,
      -v_settlement.current_payable_amount_minor
    );
  end if;

  if v_settlement.id is not null then
    -- Money snapshot after cancellation obligation. sales_order_cancelled owns goods, not money.
    perform sales._emit_sales_settlement_changed(
      confirm_sales_order_cancellation.tenant_id,
      v_settlement.id,
      'cancellation',
      v_inserted.id::text,
      'confirm_sales_order_cancellation'
    );
  end if;

  -- Model B handoff deferred: cancellation only publishes Sales lifecycle facts.
  insert into sales.outbox_messages(id, tenant_id, event_type, payload)
  values (
    gen_random_uuid(),
    confirm_sales_order_cancellation.tenant_id,
    'sales_order_cancellation_confirmed.v1',
    jsonb_build_object(
      'cancellationId', v_inserted.id,
      'salesOrderId', v_inserted.sales_order_id,
      'salesOrderVersion', v_resulting_version,
      'correlationId', correlation_id,
      'impacts', v_decision_snapshot -> 'impacts'
    )
  );

  insert into sales.outbox_messages(id, tenant_id, event_type, payload)
  values (
    gen_random_uuid(),
    confirm_sales_order_cancellation.tenant_id,
    'sales_order_cancelled.v1',
    jsonb_build_object(
      'cancellationId', v_inserted.id,
      'salesOrderId', v_inserted.sales_order_id,
      'salesOrderVersion', v_resulting_version,
      'correlationId', correlation_id
    )
  );


  -- Deprecated transitional producer. No in-repo consumer. External consumers NOT RUN.
  -- Reporting must consume sales_order_cancelled.v1. Do not delete until that check is verified.
  insert into sales.outbox_messages(id, tenant_id, event_type, payload)
  values (
    gen_random_uuid(),
    confirm_sales_order_cancellation.tenant_id,
    'sales_reporting_cancellation_recorded.v1',
    jsonb_build_object(
      'cancellationId', v_inserted.id,
      'salesOrderId', v_inserted.sales_order_id,
      'correlationId', correlation_id
    )
  );

  v_result := jsonb_build_object(
    'cancellationId', v_inserted.id,
    'salesOrderId', v_inserted.sales_order_id,
    'salesOrderVersion', v_resulting_version,
    'status', v_inserted.status
  );
  perform sales._complete_sales_idempotency(
    tenant_id, 'confirm_sales_order_cancellation', trim(idempotency_key),
    'succeeded', v_result);
  return v_result;
end;
$function$;

CREATE OR REPLACE FUNCTION sales.precheck_sales_order_cancellation(query_id text, tenant_id uuid, actor_id uuid, sales_order_id uuid, expected_source_version integer DEFAULT NULL::integer)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'sales', 'iam', 'public', 'pg_temp'
AS $function$
declare
  v_order sales.sales_orders%rowtype;
  v_settlement receivable.sales_order_settlements%rowtype;
  v_net_confirmed_collection_minor bigint;
  v_blockers jsonb := '[]'::jsonb;
begin
  if auth.uid() is distinct from actor_id
    or iam.has_permission(tenant_id, 'sales.order.cancel') is not true then
    raise exception using message = jsonb_build_object(
      'code', 'PERMISSION_DENIED', 'message', 'Permission denied.'
    )::text;
  end if;

  select * into v_order
  from sales.sales_orders
  where sales_orders.id = precheck_sales_order_cancellation.sales_order_id
    and sales_orders.tenant_id = precheck_sales_order_cancellation.tenant_id;
  if not found then
    raise exception using message = jsonb_build_object(
      'code', 'NOT_FOUND', 'message', 'Sales order not found.',
      'details', jsonb_build_object('salesOrderId', sales_order_id)
    )::text;
  end if;

  if expected_source_version is not null
     and v_order.version is distinct from expected_source_version then
    raise exception using message = jsonb_build_object(
      'code', 'STALE_VERSION', 'message', 'Sales order version is stale.'
    )::text;
  end if;

  if not iam.can_access_store(precheck_sales_order_cancellation.tenant_id, v_order.store_id, precheck_sales_order_cancellation.actor_id) then
    raise exception using message = jsonb_build_object(
      'code', 'DATA_SCOPE_DENIED', 'message', 'Store scope denied.'
    )::text;
  end if;

  select * into v_settlement
  from receivable.sales_order_settlements
  where sales_order_settlements.sales_order_id = v_order.id
    and sales_order_settlements.tenant_id = precheck_sales_order_cancellation.tenant_id
  order by sales_order_settlements.version desc, sales_order_settlements.id desc
  limit 1;
  if not found then
    raise exception using message = jsonb_build_object(
      'code', 'DEPENDENCY_UNAVAILABLE',
      'message', 'Authoritative settlement is unavailable.'
    )::text;
  end if;

  v_net_confirmed_collection_minor := coalesce(v_settlement.net_collected_amount_minor, 0);

  if v_order.lifecycle_status = 'cancelled' then
    v_blockers := v_blockers || jsonb_build_array(jsonb_build_object(
      'code', 'ORDER_ALREADY_CANCELLED',
      'message', 'Sales order is already cancelled.',
      'field', 'lifecycleStatus'
    ));
  elsif v_order.lifecycle_status is distinct from 'completed' then
    v_blockers := v_blockers || jsonb_build_array(jsonb_build_object(
      'code', 'CANCELLATION_BLOCKED',
      'message', 'Only completed sales orders may be cancelled.',
      'field', 'lifecycleStatus'
    ));
  end if;

  if v_net_confirmed_collection_minor <> 0 then
    v_blockers := v_blockers || jsonb_build_array(jsonb_build_object(
      'code', 'PAYMENT_ALREADY_COLLECTED',
      'message', 'Net confirmed collection must be zero for EP-05 cancellation.',
      'field', 'settlement'
    ));
  end if;

  if exists (
    select 1 from sales.sales_order_cancellations c
    where c.tenant_id = precheck_sales_order_cancellation.tenant_id
      and c.sales_order_id = precheck_sales_order_cancellation.sales_order_id
      and c.status in ('requested', 'validating', 'confirmed', 'processing', 'completed')
  ) then
    v_blockers := v_blockers || jsonb_build_array(jsonb_build_object(
      'code', 'COMPETING_CANCELLATION',
      'message', 'A competing sales order cancellation is already in progress or committed.'
    ));
  end if;

  if exists (
    select 1 from sales.return_exchange_orders r
    where r.tenant_id = precheck_sales_order_cancellation.tenant_id
      and r.sales_order_id = precheck_sales_order_cancellation.sales_order_id
      and r.status in ('confirmed', 'processing', 'completed')
  ) then
    v_blockers := v_blockers || jsonb_build_array(jsonb_build_object(
      'code', 'RETURN_EXCHANGE_CONFLICT',
      'message', 'A confirmed, processing, or completed return/exchange blocks cancellation.'
    ));
  end if;

  -- Phiếu đổi/trả nháp không chặn: confirm_sales_order_cancellation tự bỏ nháp.

  return jsonb_build_object(
    'allowed', jsonb_array_length(v_blockers) = 0,
    'sourceVersion', v_order.version,
    'sourceSettlementVersion', v_settlement.version,
    'blockers', v_blockers
  );
end;
$function$;
