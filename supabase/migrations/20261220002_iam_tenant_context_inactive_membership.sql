-- Title: Report inactive and removed memberships in get_tenant_context
-- Kind: patch
-- Intent: iam_tenant_context_inactive_membership
-- Context: TH-01 US-04.2, BR-34, BR-54
-- Touches: iam.get_tenant_context
-- Safety: idempotent; low (chữ ký và dữ liệu của thành viên đang hoạt động giữ nguyên)
-- Depends on: 20260811024_iam_patch_owner_role_canonicalization.sql, 20260811014_iam_tenant_membership_lifecycle.sql
-- Ghi chú: trước đây thành viên đã tạm ngừng / đã loại vẫn nhận `valid`, nên app không đưa họ ra
-- khỏi tổ chức và báo "Không thể tải danh sách".

create or replace function iam.get_tenant_context(p_tenant_id uuid default null)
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

  if p_tenant_id is null then
    return jsonb_build_object('status', 'none');
  end if;

  select m.role, m.is_owner, t.display_name, iam._membership_status_code(m.is_active, m.removed_at)
  into v_role, v_is_owner, v_tenant_name, v_membership_status
  from iam.tenants t
  left join iam.memberships m
    on m.tenant_id = t.id
   and m.user_id = v_user_id
  where t.id = p_tenant_id;

  if not found then
    return jsonb_build_object(
      'status', 'invalidated',
      'invalidation_reason', 'accessDenied',
      'blocked_error_code', 'TENANT_ACCESS_DENIED',
      'tenant_id', p_tenant_id
    );
  end if;

  if v_role is null or v_membership_status = 'removed' then
    return jsonb_build_object(
      'status', 'invalidated',
      'invalidation_reason', 'membershipRemoved',
      'blocked_error_code', 'MEMBERSHIP_REMOVED',
      'tenant_id', p_tenant_id,
      'tenant_name', v_tenant_name
    );
  end if;

  if v_membership_status <> 'active' then
    return jsonb_build_object(
      'status', 'invalidated',
      'invalidation_reason', 'membershipInactive',
      'blocked_error_code', 'MEMBERSHIP_INACTIVE',
      'tenant_id', p_tenant_id,
      'tenant_name', v_tenant_name
    );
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
    'tenant_id', p_tenant_id,
    'tenant_name', v_tenant_name,
    'role', v_role,
    'is_owner', coalesce(v_is_owner, false),
    'permissions', to_jsonb(v_permissions)
  );
end;
$$;

revoke all on function iam.get_tenant_context(uuid) from public, anon;
grant execute on function iam.get_tenant_context(uuid) to authenticated;
