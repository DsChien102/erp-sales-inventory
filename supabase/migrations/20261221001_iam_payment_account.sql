-- Title: Tenant receiving bank account for VietQR transfers
-- Kind: patch
-- Intent: iam_payment_account
-- Context: TH-05 BR-55, BR-56, US-02.7
-- Touches: iam.tenant_payment_accounts, iam.get_payment_account, iam.save_payment_account, iam._audit_event_category
-- Safety: idempotent; low (bảng mới; _audit_event_category chỉ thêm một mã)
-- Depends on: 20260811024_iam_patch_owner_role_canonicalization.sql, 20260826004_iam_audit_logs_v2_rebuild.sql
-- RLS: bật, không policy; app chỉ đọc/ghi qua RPC.

-- 1. Bảng: mỗi tổ chức một tài khoản nhận tiền
create table if not exists iam.tenant_payment_accounts (
  tenant_id uuid primary key references iam.tenants (id) on delete cascade,
  bank_bin text not null check (bank_bin ~ '^[0-9]{6}$'),
  account_number text not null check (account_number ~ '^[0-9A-Z]{4,19}$'),
  account_name text not null check (length(btrim(account_name)) between 1 and 100),
  version int not null default 1,
  updated_at timestamptz not null default now(),
  updated_by uuid not null
);

alter table iam.tenant_payment_accounts enable row level security;
revoke all on table iam.tenant_payment_accounts from public, anon, authenticated;

-- 2. Đọc: mọi thành viên đang hoạt động (nhân viên bán hàng cần để hiện mã).
--    Không dùng mã `tenant.*` ở đây vì mã đó chỉ Chủ có.
create or replace function iam.get_payment_account(p_tenant_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = iam, pg_temp
as $$
declare
  v_row iam.tenant_payment_accounts;
begin
  if auth.uid() is null then
    raise exception 'AUTHENTICATION_REQUIRED';
  end if;
  if not iam.has_permission(p_tenant_id, 'sales.payment.view') then
    raise exception 'PERMISSION_DENIED';
  end if;

  select * into v_row from iam.tenant_payment_accounts a where a.tenant_id = p_tenant_id;
  if not found then
    return jsonb_build_object('account', null);
  end if;

  return jsonb_build_object('account', jsonb_build_object(
    'bank_bin', v_row.bank_bin,
    'account_number', v_row.account_number,
    'account_name', v_row.account_name,
    'version', v_row.version
  ));
end;
$$;

revoke all on function iam.get_payment_account(uuid) from public, anon;
grant execute on function iam.get_payment_account(uuid) to authenticated;

-- 3. Mã sự kiện nhật ký mới (chép từ 20260826004, thêm payment_account_updated)
create or replace function iam._audit_event_category(p_event_code text)
returns text
language plpgsql
immutable
as $$
begin
  case p_event_code
    when 'iam.membership.deactivated',
         'iam.membership.reactivated',
         'iam.membership.removed',
         'iam.tenant.owner_activated',
         'iam.owner.activated' then return 'member';
    when 'iam.tenant.member_role_assigned',
         'iam.membership.role_changed' then return 'role';
    when 'iam.tenant.profile_updated',
         'iam.tenant.legal_profile_updated',
         'iam.tenant.payment_account_updated',
         'iam.tenant.activated',
         'iam.tenant.created',
         'iam.tenant.suspended',
         'iam.tenant.restored',
         'iam.tenant.closed',
         'iam.tenant.ownership_transferred' then return 'organization';
    when 'iam.tenant.invitation_created',
         'tenant.invitation.created',
         'iam.tenant.invitation_resent',
         'tenant.invitation.resent',
         'iam.tenant.invitation_revoked',
         'tenant.invitation.revoked',
         'iam.tenant.invitation_accepted',
         'tenant.invitation.accepted' then return 'invitation';
    when 'iam.account.profile_updated',
         'iam.user.profile_updated' then return 'account';
    when 'iam.account.password_reset_completed',
         'iam.account.signed_out',
         'iam.platform_user.suspended',
         'iam.platform_user.restored' then return 'security';
    else
      raise exception 'AUDIT_EVENT_UNREGISTERED:%', p_event_code;
  end case;
end;
$$;

-- 4. Lưu: chỉ Chủ. p_expected_version = 0 khi chưa có tài khoản.
create or replace function iam.save_payment_account(
  p_tenant_id uuid,
  p_bank_bin text,
  p_account_number text,
  p_account_name text,
  p_expected_version int
)
returns jsonb
language plpgsql
security definer
set search_path = iam, pg_temp
as $$
declare
  v_row iam.tenant_payment_accounts;
  v_before jsonb;
  v_bin text := btrim(coalesce(p_bank_bin, ''));
  v_number text := upper(regexp_replace(coalesce(p_account_number, ''), '\s', '', 'g'));
  v_name text := upper(btrim(regexp_replace(coalesce(p_account_name, ''), '\s+', ' ', 'g')));
  v_actor_membership_id uuid;
  v_actor_role text;
  v_actor_display_name text;
begin
  if auth.uid() is null then
    raise exception 'AUTHENTICATION_REQUIRED';
  end if;
  if not iam.has_permission(p_tenant_id, 'tenant.profile.update') then
    raise exception 'PERMISSION_DENIED';
  end if;
  if v_bin !~ '^[0-9]{6}$'
     or v_number !~ '^[0-9A-Z]{4,19}$'
     or length(v_name) not between 1 and 100 then
    raise exception 'VALIDATION_ERROR';
  end if;

  select * into v_row
  from iam.tenant_payment_accounts a
  where a.tenant_id = p_tenant_id
  for update;

  if coalesce(v_row.version, 0) <> coalesce(p_expected_version, 0) then
    raise exception 'STATE_CHANGED';
  end if;

  if v_row.tenant_id is null then
    insert into iam.tenant_payment_accounts
      (tenant_id, bank_bin, account_number, account_name, updated_by)
    values (p_tenant_id, v_bin, v_number, v_name, auth.uid())
    on conflict (tenant_id) do nothing
    returning * into v_row;
    if v_row.tenant_id is null then
      raise exception 'STATE_CHANGED';
    end if;
  else
    v_before := jsonb_build_object(
      'bank_bin', v_row.bank_bin,
      'account_number_masked', '***' || right(v_row.account_number, 3),
      'account_name', v_row.account_name
    );
    update iam.tenant_payment_accounts a
    set bank_bin = v_bin,
        account_number = v_number,
        account_name = v_name,
        version = a.version + 1,
        updated_at = now(),
        updated_by = auth.uid()
    where a.tenant_id = p_tenant_id
    returning * into v_row;
  end if;

  select
    m.id,
    m.role,
    coalesce(
      nullif(trim(concat_ws(' ', pup.family_middle_name, pup.given_name)), ''),
      nullif(trim(concat_ws(
        ' ',
        u.raw_user_meta_data->>'last_name',
        u.raw_user_meta_data->>'first_name'
      )), ''),
      nullif(trim(u.email::text), '')
    )
  into v_actor_membership_id, v_actor_role, v_actor_display_name
  from iam.memberships m
  left join iam.platform_user_profiles pup on pup.user_id = m.user_id
  left join auth.users u on u.id = m.user_id
  where m.tenant_id = p_tenant_id
    and m.user_id = auth.uid()
    and m.is_active
  limit 1;

  perform iam.append_audit_log(
    p_scope => 'tenant',
    p_tenant_id => p_tenant_id,
    p_actor_user_id => auth.uid(),
    p_event_code => 'iam.tenant.payment_account_updated',
    p_subject_type => 'tenant',
    p_subject_id => p_tenant_id::text,
    p_result => 'success',
    p_source => 'iam',
    p_tracking_id => p_tenant_id::text || ':payment_account:' || v_row.version::text,
    p_before => v_before,
    p_after => jsonb_build_object(
      'bank_bin', v_row.bank_bin,
      'account_number_masked', '***' || right(v_row.account_number, 3),
      'account_name', v_row.account_name
    ),
    p_actor_type => 'tenant_member',
    p_actor_membership_id => v_actor_membership_id,
    p_actor_display_name => v_actor_display_name,
    p_actor_context_label => case v_actor_role
      when 'store_owner' then 'Chủ sở hữu'
      else v_actor_role
    end
  );

  return iam.get_payment_account(p_tenant_id);
end;
$$;

revoke all on function iam.save_payment_account(uuid, text, text, text, int) from public, anon;
grant execute on function iam.save_payment_account(uuid, text, text, text, int) to authenticated;
