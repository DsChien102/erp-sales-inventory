-- Test suite for iam.get_tenant_context theo trạng thái membership (TH-01 US-04.2)
-- Run via: tools/db_check.sh iam_tenant_context_status
-- Cases: c1_active, c2_inactive, c3_reactivated, c4_removed (mỗi ca kiểm cả switch_tenant_context)

begin;

create or replace function pg_temp.switch_error(p_tenant uuid)
returns text
language plpgsql
as $$
begin
  perform iam.switch_tenant_context(p_tenant);
  return null;
exception when others then
  return sqlerrm;
end;
$$;

do $$
declare
  v_user uuid := gen_random_uuid();
  v_tenant uuid := gen_random_uuid();
  v_res jsonb;
begin
  insert into auth.users (id, instance_id, aud, role, email, raw_app_meta_data, raw_user_meta_data, email_confirmed_at, created_at, updated_at)
  values (v_user, '00000000-0000-0000-0000-000000000000'::uuid, 'authenticated', 'authenticated',
    'ctx-status@example.com', '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(), now());
  insert into iam.tenants (id, display_name) values (v_tenant, 'Context Status Test');
  insert into iam.memberships (tenant_id, user_id, role, is_owner) values (v_tenant, v_user, 'staff', false);

  perform set_config('request.jwt.claims', json_build_object('sub', v_user::text, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', v_user::text, true);

  v_res := iam.get_tenant_context(v_tenant);
  if v_res ->> 'status' <> 'valid' then
    raise exception 'FAIL: c1_active: %', v_res;
  end if;
  if pg_temp.switch_error(v_tenant) is not null then
    raise exception 'FAIL: c1_active_switch: %', pg_temp.switch_error(v_tenant);
  end if;

  update iam.memberships set is_active = false where tenant_id = v_tenant and user_id = v_user;
  v_res := iam.get_tenant_context(v_tenant);
  if v_res ->> 'status' <> 'invalidated'
    or v_res ->> 'invalidation_reason' <> 'membershipInactive'
    or v_res ->> 'tenant_name' <> 'Context Status Test' then
    raise exception 'FAIL: c2_inactive: %', v_res;
  end if;
  if pg_temp.switch_error(v_tenant) is distinct from 'MEMBERSHIP_INACTIVE' then
    raise exception 'FAIL: c2_inactive_switch: %', pg_temp.switch_error(v_tenant);
  end if;

  update iam.memberships set is_active = true where tenant_id = v_tenant and user_id = v_user;
  v_res := iam.get_tenant_context(v_tenant);
  if v_res ->> 'status' <> 'valid' then
    raise exception 'FAIL: c3_reactivated: %', v_res;
  end if;
  if pg_temp.switch_error(v_tenant) is not null then
    raise exception 'FAIL: c3_reactivated_switch: %', pg_temp.switch_error(v_tenant);
  end if;

  update iam.memberships set is_active = false, removed_at = now() where tenant_id = v_tenant and user_id = v_user;
  v_res := iam.get_tenant_context(v_tenant);
  if v_res ->> 'status' <> 'invalidated' or v_res ->> 'invalidation_reason' <> 'membershipRemoved' then
    raise exception 'FAIL: c4_removed: %', v_res;
  end if;
  if pg_temp.switch_error(v_tenant) is distinct from 'MEMBERSHIP_REMOVED' then
    raise exception 'FAIL: c4_removed_switch: %', pg_temp.switch_error(v_tenant);
  end if;
end;
$$;

rollback;
