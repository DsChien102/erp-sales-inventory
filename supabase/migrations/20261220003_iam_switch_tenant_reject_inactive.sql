-- Title: Reject switching to a tenant with an inactive or removed membership
-- Kind: patch
-- Intent: iam_switch_tenant_reject_inactive
-- Context: TH-01 US-04.1, BR-54
-- Touches: iam.switch_tenant_context
-- Safety: idempotent; low (chữ ký và dữ liệu của thành viên đang hoạt động giữ nguyên)
-- Depends on: 20260811024_iam_patch_owner_role_canonicalization.sql, 20260811014_iam_tenant_membership_lifecycle.sql

create or replace function iam.switch_tenant_context(p_target_tenant_id uuid)
returns jsonb
language plpgsql
security definer
set search_path = iam, pg_temp
as $$
declare
  v_user_id uuid := auth.uid();
  v_role text;
  v_membership_status text;
  v_is_owner boolean;
  v_tenant_name text;
  v_permissions text[];
begin
  if v_user_id is null then
    raise exception 'not authenticated';
  end if;

  if p_target_tenant_id is null then
    raise exception 'TENANT_ACCESS_DENIED';
  end if;

  select m.role, m.is_owner, t.display_name, iam._membership_status_code(m.is_active, m.removed_at)
  into v_role, v_is_owner, v_tenant_name, v_membership_status
  from iam.memberships m
  join iam.tenants t on t.id = m.tenant_id
  where m.user_id = v_user_id
    and m.tenant_id = p_target_tenant_id;

  if v_role is null then
    raise exception 'TENANT_ACCESS_DENIED';
  end if;

  if v_membership_status = 'removed' then
    raise exception 'MEMBERSHIP_REMOVED';
  end if;

  if v_membership_status <> 'active' then
    raise exception 'MEMBERSHIP_INACTIVE';
  end if;

  if coalesce(v_is_owner, false) then
    v_permissions := array[]::text[];
  else
    select coalesce(array_agg(rp.permission order by rp.permission), array[]::text[])
    into v_permissions
    from iam.role_permissions rp
    where rp.role = v_role;
  end if;

  return jsonb_build_object(
    'status', 'valid',
    'user_id', v_user_id,
    'tenant_id', p_target_tenant_id,
    'tenant_name', v_tenant_name,
    'role', v_role,
    'is_owner', coalesce(v_is_owner, false),
    'permissions', to_jsonb(v_permissions)
  );
end;
$$;

revoke all on function iam.switch_tenant_context(uuid) from public, anon;
grant execute on function iam.switch_tenant_context(uuid) to authenticated;
