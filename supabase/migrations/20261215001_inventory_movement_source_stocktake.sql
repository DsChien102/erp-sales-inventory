-- Title: movement source stocktake target session_id
-- Kind: schema
-- Intent: inventory_movement_source_stocktake
-- Context: T7-F11 D1 (SCR-056 mở phiếu gốc kết quả phiên kiểm kê)
-- Touches: inventory._movement_source
-- Safety: one-shot ; replaces helper function only
-- Depends on: 20261119001_inventory_reports

create or replace function inventory._movement_source(
  p_tenant_id uuid,
  p_intent_type text,
  p_intent_id uuid
)
returns jsonb
language plpgsql
stable
security definer
set search_path = inventory, iam, catalog, sales, partner, pg_temp
as $$
declare
  v_code text;
  v_order_id uuid;
  v_return_id uuid;
begin
  if p_intent_type = 'GOODS_RECEIPT' then
    select gr.receipt_no
    into v_code
    from inventory.goods_receipts gr
    where gr.tenant_id = p_tenant_id
      and gr.id = p_intent_id;

    if found then
      return jsonb_build_object(
        'kind', 'RECEIPT',
        'doc_code', v_code,
        'target', jsonb_build_object('receipt_id', p_intent_id)
      );
    end if;
  elsif p_intent_type = 'SALES_ORDER' then
    select so.order_code
    into v_code
    from sales.sales_orders so
    where so.tenant_id = p_tenant_id
      and so.id = p_intent_id;

    if found then
      return jsonb_build_object(
        'kind', 'ORDER',
        'doc_code', v_code,
        'target', jsonb_build_object('order_id', p_intent_id)
      );
    end if;
  elsif p_intent_type = 'SALES_CANCELLATION' then
    select so.order_code, so.id
    into v_code, v_order_id
    from sales.sales_order_cancellations sc
    join sales.sales_orders so
      on so.tenant_id = sc.tenant_id
     and so.id = sc.sales_order_id
    where sc.tenant_id = p_tenant_id
      and sc.id = p_intent_id;

    if found then
      return jsonb_build_object(
        'kind', 'CANCELLATION',
        'doc_code', v_code,
        'target', jsonb_build_object('order_id', v_order_id)
      );
    end if;
  elsif p_intent_type = 'RETURN_EXCHANGE' then
    select so.order_code, so.id, rx.id
    into v_code, v_order_id, v_return_id
    from sales.return_exchange_orders rx
    join sales.sales_orders so
      on so.tenant_id = rx.tenant_id
     and so.id = rx.sales_order_id
    where rx.tenant_id = p_tenant_id
      and rx.id = p_intent_id;

    if found then
      return jsonb_build_object(
        'kind', 'RETURN_EXCHANGE',
        'doc_code', v_code,
        'target', jsonb_build_object('order_id', v_order_id, 'return_id', v_return_id)
      );
    end if;
  elsif p_intent_type = 'STOCKTAKE' then
    select ss.code
    into v_code
    from inventory.stocktake_sessions ss
    where ss.tenant_id = p_tenant_id
      and ss.id = p_intent_id;

    if found then
      return jsonb_build_object(
        'kind', 'STOCKTAKE',
        'doc_code', v_code,
        'target', jsonb_build_object('session_id', p_intent_id)
      );
    end if;
  end if;

  return jsonb_build_object('kind', 'OTHER', 'doc_code', '', 'target', null);
end;
$$;

revoke all on function inventory._movement_source(uuid, text, uuid) from public, anon, authenticated;
