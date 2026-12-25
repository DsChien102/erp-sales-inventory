-- Title: Require an active price band when saving or reenabling customer price rules
-- Kind: patch
-- Intent: pricing_require_price_band
-- Context: TH-04 BR-05 (sản phẩm và đơn vị phải có khung giá hợp lệ khi tạo / sửa / bật lại)
-- Touches: create_customer_price_rule, update_customer_price_rule, _customer_price_rule_reenable_context
-- Safety: idempotent; low (chỉ thêm điều kiện chặn: đơn vị không có khung giá hiện hành → REFERENCE_INVALID / product_unit_reference_invalid)
-- Depends on: 20260810001_pricing_patch_overwrite_disabled_rules.sql, 20260725009_pricing_customer_price_rule_reenable_s7.sql
-- Ghi chú: không sửa catalog._get_product_price_band_snapshot_for_pricing vì màn bán hàng
-- (preview_sales_working_state_pricing) và chi tiết giá riêng cũng dùng khoá 'sellable' của nó.

create or replace function pricing.create_customer_price_rule(
  p_tenant_id uuid,
  p_rule_id uuid,
  p_customer_id uuid,
  p_product_id uuid,
  p_product_unit_id uuid,
  p_rule_price_minor bigint,
  p_currency_code text,
  p_effective_from date,
  p_idempotency_key text,
  p_effective_to date default null,
  p_note text default null,
  p_acknowledge_floor_warning boolean default false,
  p_acknowledge_overwrite boolean default false
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_customer jsonb;
  v_product jsonb;
  v_conflicting_rule_id uuid;
  v_can_override_floor boolean := false;
  v_floor_price_minor bigint;
  v_list_price_minor bigint;
  v_is_below_floor boolean := false;
  v_warning_codes jsonb := '[]'::jsonb;
  v_review_status text := 'clear';
  v_price_check_status text := 'normal';
  v_payload_hash text;
  v_existing record;
  v_disabled_count integer := 0;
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

  if p_tenant_id is null
    or p_rule_id is null
    or p_customer_id is null
    or p_product_id is null
    or p_product_unit_id is null
    or p_rule_price_minor is null
    or p_rule_price_minor <= 0
    or nullif(btrim(coalesce(p_currency_code, '')), '') is null
    or p_effective_from is null
    or nullif(btrim(coalesce(p_idempotency_key, '')), '') is null
    or (p_effective_to is not null and p_effective_to < p_effective_from)
    or (p_note is not null and char_length(p_note) > 500) then
    perform pricing._raise_pricing_error(
      'VALIDATION_ERROR',
      'Invalid create customer price rule payload.'
    );
  end if;

  v_payload_hash := encode(
    extensions.digest(
      concat_ws(
        ':',
        p_tenant_id::text,
        p_customer_id::text,
        p_product_id::text,
        p_product_unit_id::text,
        p_rule_price_minor::text,
        upper(p_currency_code),
        p_effective_from::text,
        coalesce(p_effective_to::text, ''),
        coalesce(p_note, '')
      ),
      'sha256'
    ),
    'hex'
  );

  select *
  into v_existing
  from pricing.customer_price_rules r
  where r.tenant_id = p_tenant_id
    and r.idempotency_key = btrim(p_idempotency_key);

  if found then
    if v_existing.payload_hash = v_payload_hash then
      v_can_override_floor := iam.has_permission(
        p_tenant_id,
        'pricing.customer_price_rule.override_floor_price'
      );
      return pricing._customer_price_rule_result(
        v_existing.id,
        v_can_override_floor
      );
    else
      perform pricing._raise_pricing_error(
        'IDEMPOTENCY_CONFLICT',
        'Idempotency key reuse with different payload.'
      );
    end if;
  end if;

  v_customer := partner._get_customer_snapshot_for_pricing(
    p_tenant_id,
    p_customer_id
  );
  v_product := catalog._get_product_price_band_snapshot_for_pricing(
    p_tenant_id,
    p_product_id,
    p_product_unit_id
  );

  if not coalesce((v_customer ->> 'exists')::boolean, false)
    or not coalesce((v_customer ->> 'is_customer')::boolean, false)
    or coalesce(v_customer ->> 'status', '') <> 'active' then
    perform pricing._raise_pricing_error(
      'REFERENCE_INVALID',
      'Customer is not valid for pricing.',
      jsonb_build_object('reference', 'customer')
    );
  end if;

  if not coalesce((v_product ->> 'exists')::boolean, false)
    or not coalesce((v_product ->> 'sellable')::boolean, false)
    or not coalesce((v_product ->> 'minor_units_valid')::boolean, false)
    or nullif(v_product ->> 'list_price_minor', '') is null
    or coalesce(v_product ->> 'currency_code', '') <> p_currency_code then
    perform pricing._raise_pricing_error(
      'REFERENCE_INVALID',
      'Product unit or price band is not valid for pricing.',
      jsonb_build_object('reference', 'productUnit')
    );
  end if;

  v_can_override_floor := iam.has_permission(
    p_tenant_id,
    'pricing.customer_price_rule.override_floor_price'
  );
  v_floor_price_minor := (v_product ->> 'floor_price_minor')::bigint;
  v_list_price_minor := (v_product ->> 'list_price_minor')::bigint;
  v_is_below_floor := v_floor_price_minor is not null
    and p_rule_price_minor < v_floor_price_minor;

  if v_is_below_floor
    and not coalesce(p_acknowledge_floor_warning, false) then
    perform pricing._raise_pricing_error(
      'BELOW_FLOOR_BLOCKED',
      'Below-floor price requires acknowledgement.',
      jsonb_build_object('reason', 'acknowledgementRequired')
    );
  end if;

  if v_is_below_floor and not v_can_override_floor then
    perform pricing._raise_pricing_error(
      'BELOW_FLOOR_BLOCKED',
      'Below-floor price requires override permission.',
      jsonb_build_object('reason', 'overridePermissionRequired')
    );
  end if;

  if v_is_below_floor then
    v_warning_codes := jsonb_build_array('below_floor_price');
    v_price_check_status := 'override_allowed';
    v_review_status := 'warning';
  elsif v_floor_price_minor is not null then
    v_price_check_status := 'normal';
  end if;

  perform pg_advisory_xact_lock(
    hashtextextended(
      p_tenant_id::text || ':rule:' || p_customer_id::text || ':'
        || p_product_id::text || ':' || p_product_unit_id::text,
      0
    )
  );

  select r.id
  into v_conflicting_rule_id
  from pricing.customer_price_rules r
  where r.tenant_id = p_tenant_id
    and r.customer_id = p_customer_id
    and r.product_id = p_product_id
    and r.product_unit_id = p_product_unit_id
    and r.status in ('active', 'disabled')
    and r.effective_from <= coalesce(p_effective_to, 'infinity'::date)
    and p_effective_from <= coalesce(r.effective_to, 'infinity'::date)
  order by (case when r.status = 'active' then 0 else 1 end), r.created_at desc
  limit 1
  for update;

  if v_conflicting_rule_id is not null then
    if not coalesce(p_acknowledge_overwrite, false) then
      perform pricing._raise_pricing_error(
        'DUPLICATE_ACTIVE_RULE',
        'An active or disabled customer price rule already overlaps this period.',
        jsonb_build_object(
          'conflictingRuleId', v_conflicting_rule_id,
          'reason', 'overwriteRequired',
          'conflictingRule', (
            select jsonb_build_object(
              'id', c.id,
              'rulePriceMinor', c.rule_price_minor,
              'currencyCode', c.currency_code,
              'effectiveFrom', c.effective_from,
              'effectiveTo', c.effective_to,
              'derivedStatus', case
                when c.status = 'disabled' then 'disabled'
                when c.status = 'needs_review'
                  or c.review_status in ('blocked', 'needs_review')
                  or jsonb_array_length(c.blocking_codes) > 0 then 'needs_review'
                when c.effective_to is not null and c.effective_to < current_date then 'expired'
                when c.effective_from > current_date then 'not_yet_effective'
                else 'applying'
              end
            )
            from pricing.customer_price_rules c
            where c.id = v_conflicting_rule_id
          )
        )
      );
    end if;
  end if;

  v_disabled_count := pricing._auto_disable_overlapping_customer_price_rules(
    p_tenant_id,
    p_rule_id,
    p_customer_id,
    p_product_id,
    p_product_unit_id,
    p_effective_from,
    p_effective_to,
    v_actor_id,
    'create_customer_price_rule'
  );

  insert into pricing.customer_price_rules (
    id,
    tenant_id,
    customer_id,
    product_id,
    product_unit_id,
    customer_display_name_snapshot,
    customer_phone_snapshot,
    customer_status_snapshot,
    product_name_snapshot,
    product_reference_id_snapshot,
    product_sku_snapshot,
    unit_name_snapshot,
    sellable_status_snapshot,
    rule_price_minor,
    currency_code,
    review_status,
    effective_from,
    effective_to,
    list_price_snapshot_minor,
    floor_price_snapshot_minor,
    price_check_status,
    warning_codes,
    note,
    created_by,
    updated_by,
    idempotency_key,
    payload_hash
  ) values (
    p_rule_id,
    p_tenant_id,
    p_customer_id,
    p_product_id,
    p_product_unit_id,
    v_customer ->> 'display_name',
    coalesce(v_customer ->> 'phone', partner._profile_phone(p_customer_id)),
    v_customer ->> 'status',
    v_product ->> 'product_name',
    v_product ->> 'product_reference_id',
    v_product ->> 'sku',
    v_product ->> 'unit_name',
    v_product ->> 'sellable_status',
    p_rule_price_minor,
    p_currency_code,
    v_review_status,
    p_effective_from,
    p_effective_to,
    v_list_price_minor,
    v_floor_price_minor,
    v_price_check_status,
    v_warning_codes,
    nullif(btrim(p_note), ''),
    v_actor_id,
    v_actor_id,
    btrim(p_idempotency_key),
    v_payload_hash
  );

  insert into pricing.customer_price_rule_activities (
    tenant_id,
    customer_price_rule_id,
    activity_type,
    old_value,
    new_value,
    created_by
  ) values (
    p_tenant_id,
    p_rule_id,
    'created',
    jsonb_build_object('status', 'none'),
    jsonb_build_object(
      'status', 'active',
      'review_status', v_review_status,
      'rule_price_minor', p_rule_price_minor,
      'currency_code', p_currency_code,
      'effective_from', p_effective_from,
      'effective_to', p_effective_to,
      'disabled_overlapping_count', v_disabled_count
    ),
    v_actor_id
  );

  return pricing._customer_price_rule_result(p_rule_id, v_can_override_floor);
end;
$$;

revoke all on function pricing.create_customer_price_rule(
  uuid, uuid, uuid, uuid, uuid, bigint, text, date, text, date, text, boolean, boolean
) from public, anon;
grant execute on function pricing.create_customer_price_rule(
  uuid, uuid, uuid, uuid, uuid, bigint, text, date, text, date, text, boolean, boolean
) to authenticated, service_role;


create or replace function pricing.update_customer_price_rule(
  p_tenant_id uuid,
  p_rule_id uuid,
  p_expected_version integer,
  p_rule_price_minor bigint,
  p_effective_from date,
  p_effective_to date default null,
  p_note text default null,
  p_acknowledge_floor_warning boolean default false,
  p_acknowledge_overwrite boolean default false,
  p_reason text default null
)
returns jsonb
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_actor_id uuid := auth.uid();
  v_rule pricing.customer_price_rules%rowtype;
  v_customer jsonb;
  v_product jsonb;
  v_conflicting_rule_id uuid;
  v_can_override_floor boolean := false;
  v_floor_price_minor bigint;
  v_list_price_minor bigint;
  v_warning_codes jsonb := '[]'::jsonb;
  v_price_check_status text := 'normal';
  v_review_status text := 'clear';
  v_next_status text;
  v_disabled_count integer := 0;
begin
  if v_actor_id is null
    or not iam.has_permission(
      p_tenant_id,
      'pricing.customer_price_rule.update'
    ) then
    perform pricing._raise_pricing_error(
      'NO_PERMISSION',
      'Permission denied.',
      jsonb_build_object('permission', 'pricing.customer_price_rule.update')
    );
  end if;

  if p_tenant_id is null
    or p_rule_id is null
    or p_expected_version is null
    or p_expected_version <= 0
    or p_rule_price_minor is null
    or p_rule_price_minor <= 0
    or p_effective_from is null
    or (p_effective_to is not null and p_effective_to < p_effective_from)
    or (p_note is not null and char_length(p_note) > 500)
    or (p_reason is not null and char_length(btrim(p_reason)) > 200) then
    perform pricing._raise_pricing_error(
      'VALIDATION_ERROR',
      'Invalid update customer price rule payload.'
    );
  end if;

  select *
  into v_rule
  from pricing.customer_price_rules r
  where r.tenant_id = p_tenant_id
    and r.id = p_rule_id
    and r.status <> 'deleted'
  for update;

  if not found then
    perform pricing._raise_pricing_error(
      'NOT_FOUND',
      'Customer price rule was not found.'
    );
  end if;

  if v_rule.version <> p_expected_version then
    perform pricing._raise_pricing_error(
      'STATE_CHANGED',
      'Customer price rule version changed.',
      jsonb_build_object(
        'expectedVersion', p_expected_version,
        'currentVersion', v_rule.version
      )
    );
  end if;

  v_customer := partner._get_customer_snapshot_for_pricing(
    p_tenant_id,
    v_rule.customer_id
  );
  v_product := catalog._get_product_price_band_snapshot_for_pricing(
    p_tenant_id,
    v_rule.product_id,
    v_rule.product_unit_id
  );

  if not coalesce((v_customer ->> 'exists')::boolean, false)
    or not coalesce((v_customer ->> 'is_customer')::boolean, false)
    or coalesce(v_customer ->> 'status', '') <> 'active' then
    perform pricing._raise_pricing_error(
      'REFERENCE_INVALID',
      'Customer is not valid for pricing.',
      jsonb_build_object('reference', 'customer')
    );
  end if;

  if not coalesce((v_product ->> 'exists')::boolean, false)
    or not coalesce((v_product ->> 'sellable')::boolean, false)
    or not coalesce((v_product ->> 'minor_units_valid')::boolean, false)
    or nullif(v_product ->> 'list_price_minor', '') is null
    or upper(coalesce(v_product ->> 'currency_code', '')) <> v_rule.currency_code then
    perform pricing._raise_pricing_error(
      'REFERENCE_INVALID',
      'Product unit or price band is not valid for pricing.',
      jsonb_build_object('reference', 'productUnit')
    );
  end if;

  v_can_override_floor := iam.has_permission(
    p_tenant_id,
    'pricing.customer_price_rule.override_floor_price'
  );
  v_floor_price_minor := nullif(v_product ->> 'floor_price_minor', '')::bigint;
  v_list_price_minor := nullif(v_product ->> 'list_price_minor', '')::bigint;

  if v_floor_price_minor is not null
    and p_rule_price_minor < v_floor_price_minor
    and not coalesce(p_acknowledge_floor_warning, false) then
    perform pricing._raise_pricing_error(
      'BELOW_FLOOR_BLOCKED',
      'Below-floor price requires acknowledgement.',
      jsonb_build_object('reason', 'acknowledgementRequired')
    );
  end if;

  if v_floor_price_minor is not null
    and p_rule_price_minor < v_floor_price_minor
    and not v_can_override_floor then
    perform pricing._raise_pricing_error(
      'BELOW_FLOOR_BLOCKED',
      'Below-floor price requires override permission.',
      jsonb_build_object('reason', 'overridePermissionRequired')
    );
  end if;

  if v_floor_price_minor is not null
    and p_rule_price_minor < v_floor_price_minor then
    v_warning_codes := jsonb_build_array('below_floor_price');
    v_price_check_status := 'override_allowed';
    v_review_status := 'warning';
  elsif v_floor_price_minor is not null then
    v_price_check_status := 'normal';
  end if;

  if v_rule.status <> 'disabled' then
    perform pg_advisory_xact_lock(
      hashtextextended(
        p_tenant_id::text || ':rule:' || v_rule.customer_id::text || ':'
          || v_rule.product_id::text || ':' || v_rule.product_unit_id::text,
        0
      )
    );

    select r.id
    into v_conflicting_rule_id
    from pricing.customer_price_rules r
    where r.tenant_id = p_tenant_id
      and r.id <> p_rule_id
      and r.customer_id = v_rule.customer_id
      and r.product_id = v_rule.product_id
      and r.product_unit_id = v_rule.product_unit_id
      and r.status in ('active', 'disabled')
      and r.effective_from <= coalesce(p_effective_to, 'infinity'::date)
      and p_effective_from <= coalesce(r.effective_to, 'infinity'::date)
    order by (case when r.status = 'active' then 0 else 1 end), r.created_at desc
    limit 1
    for update;

    if v_conflicting_rule_id is not null then
      if not coalesce(p_acknowledge_overwrite, false) then
        perform pricing._raise_pricing_error(
          'DUPLICATE_ACTIVE_RULE',
          'An active or disabled customer price rule already overlaps this period.',
          jsonb_build_object(
            'conflictingRuleId', v_conflicting_rule_id,
            'reason', 'overwriteRequired',
            'conflictingRule', (
              select jsonb_build_object(
                'id', c.id,
                'rulePriceMinor', c.rule_price_minor,
                'currencyCode', c.currency_code,
                'effectiveFrom', c.effective_from,
                'effectiveTo', c.effective_to,
                'derivedStatus', case
                  when c.status = 'disabled' then 'disabled'
                  when c.status = 'needs_review'
                    or c.review_status in ('blocked', 'needs_review')
                    or jsonb_array_length(c.blocking_codes) > 0 then 'needs_review'
                  when c.effective_to is not null and c.effective_to < current_date then 'expired'
                  when c.effective_from > current_date then 'not_yet_effective'
                  else 'applying'
                end
              )
              from pricing.customer_price_rules c
              where c.id = v_conflicting_rule_id
            )
          )
        );
      end if;
    end if;

    v_disabled_count := pricing._auto_disable_overlapping_customer_price_rules(
      p_tenant_id,
      p_rule_id,
      v_rule.customer_id,
      v_rule.product_id,
      v_rule.product_unit_id,
      p_effective_from,
      p_effective_to,
      v_actor_id,
      'updated'
    );
  end if;

  v_next_status := case
    when v_rule.status = 'disabled' then 'disabled'
    else 'active'
  end;

  update pricing.customer_price_rules
  set rule_price_minor = p_rule_price_minor,
      effective_from = p_effective_from,
      effective_to = p_effective_to,
      note = nullif(btrim(p_note), ''),
      status = v_next_status,
      review_status = v_review_status,
      price_check_status = v_price_check_status,
      warning_codes = v_warning_codes,
      blocking_codes = '[]'::jsonb,
      list_price_snapshot_minor = v_list_price_minor,
      floor_price_snapshot_minor = v_floor_price_minor,
      customer_phone_snapshot = coalesce(
        customer_phone_snapshot,
        partner._profile_phone(v_rule.customer_id)
      ),
      updated_by = v_actor_id,
      updated_at = statement_timestamp(),
      version = v_rule.version + 1
  where id = p_rule_id;

  insert into pricing.customer_price_rule_activities (
    tenant_id,
    customer_price_rule_id,
    activity_type,
    old_value,
    new_value,
    created_by
  ) values (
    p_tenant_id,
    p_rule_id,
    'updated',
    jsonb_build_object(
      'rule_price_minor', v_rule.rule_price_minor,
      'effective_from', v_rule.effective_from,
      'effective_to', v_rule.effective_to,
      'note', v_rule.note,
      'version', v_rule.version
    ),
    jsonb_build_object(
      'rule_price_minor', p_rule_price_minor,
      'effective_from', p_effective_from,
      'effective_to', p_effective_to,
      'note', nullif(btrim(p_note), ''),
      'reason', nullif(btrim(p_reason), ''),
      'version', v_rule.version + 1,
      'disabled_overlapping_count', v_disabled_count
    ),
    v_actor_id
  );

  return pricing._customer_price_rule_result(
    p_rule_id,
    v_can_override_floor
  ) -> 'rule';
end;
$$;

revoke all on function pricing.update_customer_price_rule(
  uuid, uuid, integer, bigint, date, date, text, boolean, boolean, text
) from public, anon;
grant execute on function pricing.update_customer_price_rule(
  uuid, uuid, integer, bigint, date, date, text, boolean, boolean, text
) to authenticated, service_role;

create or replace function pricing._customer_price_rule_reenable_context(
  p_tenant_id uuid,
  p_rule_id uuid,
  p_actor_id uuid,
  p_business_date date
)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_rule pricing.customer_price_rules%rowtype;
  v_customer jsonb;
  v_product jsonb;
  v_can_override_floor boolean := false;
  v_floor_price_minor bigint;
  v_list_price_minor bigint;
  v_warning_codes text[] := '{}';
  v_blocking_codes text[] := '{}';
  v_outcome_state text;
  v_is_below_floor boolean := false;
  v_is_expired boolean := false;
  v_fingerprint_payload jsonb;
  v_hmac_secret text;
  v_precheck_token text;
  v_validation_outcome jsonb;
begin
  select r.*
  into v_rule
  from pricing.customer_price_rules r
  where r.tenant_id = p_tenant_id
    and r.id = p_rule_id
    and r.status <> 'deleted';

  if not found then
    perform pricing._raise_pricing_error(
      'NOT_FOUND',
      'Customer price rule was not found.'
    );
  end if;

  v_customer := partner._get_customer_snapshot_for_pricing(
    p_tenant_id,
    v_rule.customer_id
  );
  v_product := catalog._get_product_price_band_snapshot_for_pricing(
    p_tenant_id,
    v_rule.product_id,
    v_rule.product_unit_id
  );

  v_can_override_floor := iam.has_permission(
    p_tenant_id,
    'pricing.customer_price_rule.override_floor_price'
  );

  v_floor_price_minor := nullif(v_product ->> 'floor_price_minor', '')::bigint;
  v_list_price_minor := nullif(v_product ->> 'list_price_minor', '')::bigint;

  if not coalesce((v_customer ->> 'exists')::boolean, false)
    or not coalesce((v_customer ->> 'is_customer')::boolean, false)
    or coalesce(v_customer ->> 'status', 'missing') <> 'active' then
    v_blocking_codes := array_append(
      v_blocking_codes,
      'customer_reference_invalid'
    );
  end if;

  if coalesce(v_product ->> 'sellable_status', 'missing') <> 'active'
    or v_list_price_minor is null then
    v_blocking_codes := array_append(
      v_blocking_codes,
      'product_unit_reference_invalid'
    );
  end if;

  if nullif(v_product ->> 'currency_code', '') is null
    or upper(v_product ->> 'currency_code') <> v_rule.currency_code then
    v_blocking_codes := array_append(v_blocking_codes, 'currency_mismatch');
  end if;

  if v_rule.effective_to is not null
    and v_rule.effective_to < p_business_date then
    v_blocking_codes := array_append(v_blocking_codes, 'effective_period_expired');
    v_is_expired := true;
  end if;

  if v_floor_price_minor is not null
    and v_rule.rule_price_minor < v_floor_price_minor then
    v_is_below_floor := true;
    if v_can_override_floor then
      v_warning_codes := array_append(v_warning_codes, 'below_floor_price');
    else
      v_blocking_codes := array_append(
        v_blocking_codes,
        'override_permission_required'
      );
    end if;
  end if;

  select coalesce(array_agg(distinct code order by code), '{}')
  into v_blocking_codes
  from unnest(v_blocking_codes) as code;

  select coalesce(array_agg(distinct code order by code), '{}')
  into v_warning_codes
  from unnest(v_warning_codes) as code;

  v_outcome_state := case
    when cardinality(v_blocking_codes) > 0 then 'blocked'
    when cardinality(v_warning_codes) > 0 then 'warning'
    else 'valid'
  end;

  v_fingerprint_payload := jsonb_build_object(
    'schemaVersion', 'pricing-reenable-s7-v1',
    'tenantId', p_tenant_id,
    'actorId', p_actor_id,
    'rule', jsonb_build_object(
      'id', v_rule.id,
      'version', v_rule.version,
      'status', v_rule.status,
      'customerId', v_rule.customer_id,
      'productId', v_rule.product_id,
      'productUnitId', v_rule.product_unit_id,
      'rulePriceMinor', v_rule.rule_price_minor,
      'currencyCode', v_rule.currency_code,
      'effectiveFrom', v_rule.effective_from,
      'effectiveTo', v_rule.effective_to
    ),
    'businessDate', p_business_date,
    'customer', jsonb_build_object(
      'exists', coalesce((v_customer ->> 'exists')::boolean, false),
      'isCustomer', coalesce((v_customer ->> 'is_customer')::boolean, false),
      'status', coalesce(v_customer ->> 'status', 'missing')
    ),
    'productUnit', jsonb_build_object(
      'sellableStatus', coalesce(v_product ->> 'sellable_status', 'missing'),
      'currencyCode', upper(coalesce(v_product ->> 'currency_code', '')),
      'listPriceMinor', v_list_price_minor,
      'floorPriceMinor', v_floor_price_minor
    ),
    'permissions', jsonb_build_object(
      'canOverrideFloor', v_can_override_floor
    ),
    'outcome', jsonb_build_object(
      'state', v_outcome_state,
      'warningCodes', to_jsonb(v_warning_codes),
      'blockingCodes', to_jsonb(v_blocking_codes)
    )
  );

  select s.decrypted_secret
  into v_hmac_secret
  from vault.decrypted_secrets s
  where s.name = 'pricing_reenable_fingerprint_hmac_v1';

  if nullif(btrim(v_hmac_secret), '') is null then
    perform pricing._raise_pricing_error(
      'SYSTEM_ERROR',
      'Pricing reenable fingerprint secret is not configured.'
    );
  end if;

  v_precheck_token := pg_catalog.encode(
    extensions.hmac(
      pg_catalog.convert_to(v_fingerprint_payload::text, 'UTF8'),
      pg_catalog.convert_to(v_hmac_secret, 'UTF8'),
      'sha256'
    ),
    'hex'
  );

  v_validation_outcome := jsonb_build_object(
    'outcome', v_outcome_state,
    'warning_codes', to_jsonb(v_warning_codes),
    'blocking_codes', to_jsonb(v_blocking_codes),
    'list_price', case
      when v_list_price_minor is not null then jsonb_build_object(
        'amount_minor', v_list_price_minor,
        'currency_code', v_rule.currency_code
      )
      else null
    end,
    'floor_price', case
      when v_can_override_floor and v_floor_price_minor is not null then
        jsonb_build_object(
          'amount_minor', v_floor_price_minor,
          'currency_code', v_rule.currency_code
        )
      else null
    end,
    'floor_price_hidden', v_floor_price_minor is not null
      and not v_can_override_floor
  );

  return jsonb_build_object(
    'validation_outcome', v_validation_outcome,
    'precheck_token', v_precheck_token,
    'rule_version', v_rule.version,
    'business_date', p_business_date,
    'can_override_floor', v_can_override_floor,
    'is_expired', v_is_expired,
    'is_below_floor', v_is_below_floor,
    'has_floor_price', v_floor_price_minor is not null,
    'customer_snapshot', v_customer,
    'product_unit_snapshot', v_product
  );
end;
$$;

revoke all on function pricing._customer_price_rule_reenable_context(
  uuid, uuid, uuid, date
) from public, anon, authenticated, service_role;
