-- Title: Pricing search products with units and prices for price rule picker
-- Kind: patch
-- Intent: pricing_price_rule_product_options
-- Context: TH-04 / US-02.2
-- Touches: _search_product_options_for_pricing, search_products_for_price_rule
-- Safety: idempotent ; read-only security-definer functions
-- Depends on: 20260725002_catalog_pricing_price_band_snapshot.sql, 20260805003_catalog_search_products_summary_counts.sql

create or replace function catalog._search_product_options_for_pricing(
  p_tenant_id uuid,
  p_keyword text default null,
  p_product_id uuid default null,
  p_limit integer default 30
)
returns jsonb
language plpgsql
stable
security definer
set search_path = catalog, pg_temp
as $$
declare
  v_limit int := least(greatest(coalesce(p_limit, 30), 1), 50);
  v_keyword text;
  v_sku_keyword text;
  v_keyword_unaccented text;
  v_keyword_pattern text;
  v_items jsonb;
begin
  v_keyword := nullif(btrim(coalesce(p_keyword, '')), '');
  v_sku_keyword := catalog._normalize_product_sku(v_keyword);
  v_keyword_unaccented := nullif(
    lower(btrim(catalog.unaccent_immutable(coalesce(v_keyword, '')))),
    ''
  );
  v_keyword_pattern := case
    when v_keyword_unaccented is null then null
    else '%'
      || replace(
        replace(replace(v_keyword_unaccented, '\', '\\'), '%', '\%'),
        '_',
        '\_'
      )
      || '%'
  end;

  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'product_id', sp.id,
        'product_name', sp.name,
        'currency_code', sp.currency_code,
        'units', sp.units
      )
      order by sp.updated_at desc, sp.id asc
    ),
    '[]'::jsonb
  )
  into v_items
  from (
    select
      p.id,
      p.name,
      p.updated_at,
      upper(coalesce(bp.currency, 'VND')) as currency_code,
      coalesce(
        (
          select jsonb_agg(
            jsonb_build_object(
              'product_unit_id', u.id,
              'unit_name', u.unit_name,
              'is_base_unit', u.is_base_unit,
              'list_price_minor', case
                when u.minor_units_valid then u.list_price_before_vat::bigint
                else null
              end,
              'floor_price_minor', case
                when u.minor_units_valid then u.floor_price_before_vat::bigint
                else null
              end,
              'floor_price_hidden', false
            )
            order by u.is_base_unit desc, u.unit_name asc
          )
          from (
            select
              pu.id,
              pu.unit_name,
              pu.is_base_unit,
              pb.list_price_before_vat,
              pb.floor_price_before_vat,
              (
                (pb.list_price_before_vat is null
                  or pb.list_price_before_vat = trunc(pb.list_price_before_vat))
                and
                (pb.floor_price_before_vat is null
                  or pb.floor_price_before_vat = trunc(pb.floor_price_before_vat))
              ) as minor_units_valid
            from catalog.product_units pu
            left join catalog.product_unit_price_bands pb
              on pb.tenant_id = p.tenant_id
             and pb.product_id = p.id
             and pb.product_unit_id = pu.id
             and pb.status = 'active'
             and pb.effective_from <= now()
             and (pb.effective_to is null or pb.effective_to > now())
            where pu.tenant_id = p.tenant_id
              and pu.product_id = p.id
              and pu.is_active = true
          ) u
        ),
        '[]'::jsonb
      ) as units
    from catalog.products p
    left join catalog.product_base_price_profiles bp
      on bp.tenant_id = p.tenant_id
     and bp.product_id = p.id
    where p.tenant_id = p_tenant_id
      and p.business_status = 'active'::catalog.product_business_status
      and (p_product_id is null or p.id = p_product_id)
      and (
        v_keyword is null
        or (
          v_keyword_pattern is not null
          and p.search_text like v_keyword_pattern escape '\'
        )
        or (v_sku_keyword is not null and p.sku = v_sku_keyword)
        or (v_keyword is not null and p.barcode = btrim(v_keyword))
        or (
          v_sku_keyword is not null
          and length(v_sku_keyword) >= 1
          and p.sku like v_sku_keyword || '%'
        )
      )
    order by p.updated_at desc, p.id asc
    limit v_limit
  ) sp;

  return jsonb_build_object('items', v_items);
end;
$$;

revoke all on function catalog._search_product_options_for_pricing(
  uuid, text, uuid, integer
) from public, anon, authenticated, service_role;

create or replace function pricing.search_products_for_price_rule(
  p_tenant_id uuid,
  p_keyword text default null,
  p_product_id uuid default null,
  p_limit integer default 30
)
returns jsonb
language plpgsql
security definer
set search_path = pricing, iam, pg_temp
as $$
declare
  v_actor_id uuid := auth.uid();
  v_limit int := least(greatest(coalesce(p_limit, 30), 1), 50);
  v_can_override_floor boolean;
  v_raw jsonb;
  v_items jsonb;
begin
  if v_actor_id is null
    or not iam.has_permission(
      p_tenant_id,
      'pricing.customer_price_rule.create'
    ) then
    perform pricing._raise_pricing_error(
      'NO_PERMISSION',
      'Permission denied.',
      jsonb_build_object('permission', 'pricing.customer_price_rule.create')
    );
  end if;

  v_can_override_floor := iam.has_permission(
    p_tenant_id,
    'pricing.customer_price_rule.override_floor_price'
  );

  v_raw := catalog._search_product_options_for_pricing(
    p_tenant_id,
    p_keyword,
    p_product_id,
    v_limit
  );

  if v_can_override_floor then
    return v_raw;
  end if;

  select coalesce(
    jsonb_agg(
      jsonb_build_object(
        'product_id', item -> 'product_id',
        'product_name', item -> 'product_name',
        'currency_code', item -> 'currency_code',
        'units', coalesce(
          (
            select jsonb_agg(
              jsonb_build_object(
                'product_unit_id', u -> 'product_unit_id',
                'unit_name', u -> 'unit_name',
                'is_base_unit', u -> 'is_base_unit',
                'list_price_minor', u -> 'list_price_minor',
                'floor_price_minor', null,
                'floor_price_hidden', jsonb_typeof(u -> 'floor_price_minor') <> 'null'
              )
              order by u_ord
            )
            from jsonb_array_elements(coalesce(item -> 'units', '[]'::jsonb))
              with ordinality as ue(u, u_ord)
          ),
          '[]'::jsonb
        )
      )
      -- Giữ thứ tự helper (sản phẩm updated_at desc, đơn vị cơ bản đầu).
      order by item_ord
    ),
    '[]'::jsonb
  )
  into v_items
  from jsonb_array_elements(coalesce(v_raw -> 'items', '[]'::jsonb))
    with ordinality as ie(item, item_ord);

  return jsonb_build_object('items', v_items);
end;
$$;

revoke all on function pricing.search_products_for_price_rule(
  uuid, text, uuid, integer
) from public, anon;
grant execute on function pricing.search_products_for_price_rule(
  uuid, text, uuid, integer
) to authenticated;
