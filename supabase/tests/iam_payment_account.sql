-- Test: tài khoản nhận tiền của tổ chức (20261221001_iam_payment_account)
-- Chạy: tools/db_check.sh iam_payment_account

begin;

do $$
declare
  v_tenant uuid := gen_random_uuid();
  v_owner uuid := gen_random_uuid();
  v_staff uuid := gen_random_uuid();
  v_stranger uuid := gen_random_uuid();
  v_id uuid;
  v_res jsonb;
  v_msg text;
begin
  foreach v_id in array array[v_owner, v_staff, v_stranger] loop
    insert into auth.users (
      id, instance_id, aud, role, email,
      raw_app_meta_data, raw_user_meta_data, email_confirmed_at, created_at, updated_at
    ) values (
      v_id, '00000000-0000-0000-0000-000000000000'::uuid, 'authenticated', 'authenticated',
      'pa-' || substr(v_id::text, 1, 8) || '@example.com',
      '{"provider":"email","providers":["email"]}'::jsonb, '{}'::jsonb, now(), now(), now()
    );
  end loop;
  insert into iam.tenants (id, display_name) values (v_tenant, 'Payment Account Tenant');
  insert into iam.memberships (tenant_id, user_id, role, is_owner)
  values (v_tenant, v_owner, 'store_owner', true), (v_tenant, v_staff, 'staff', false);

  -- Chủ: chưa cài → null
  perform set_config('request.jwt.claims', json_build_object('sub', v_owner, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', v_owner::text, true);
  v_res := iam.get_payment_account(v_tenant);
  if v_res->>'account' is not null then raise exception 'FAIL: phải null khi chưa cài: %', v_res; end if;

  -- Lưu lần đầu: chuẩn hoá khoảng trắng + chữ hoa
  v_res := iam.save_payment_account(v_tenant, '970436', '0071 0012 34567', ' nguyen  van a ', 0);
  if v_res->'account'->>'account_number' <> '0071001234567'
     or v_res->'account'->>'account_name' <> 'NGUYEN VAN A'
     or (v_res->'account'->>'version')::int <> 1 then
    raise exception 'FAIL: lưu lần đầu: %', v_res;
  end if;

  -- Phiên bản cũ → STATE_CHANGED
  begin
    perform iam.save_payment_account(v_tenant, '970407', '123456', 'A', 0);
    raise exception 'FAIL: phiên bản cũ vẫn lưu được';
  exception when others then
    get stacked diagnostics v_msg = message_text;
    if v_msg <> 'STATE_CHANGED' then raise; end if;
  end;

  -- Dữ liệu sai → VALIDATION_ERROR
  begin
    perform iam.save_payment_account(v_tenant, '9704', '123456', 'A', 1);
    raise exception 'FAIL: BIN sai vẫn lưu được';
  exception when others then
    get stacked diagnostics v_msg = message_text;
    if v_msg <> 'VALIDATION_ERROR' then raise; end if;
  end;

  v_res := iam.save_payment_account(v_tenant, '970407', '19036', 'NGUYEN VAN B', 1);
  if (v_res->'account'->>'version')::int <> 2 then raise exception 'FAIL: sửa: %', v_res; end if;

  -- Nhật ký: 2 dòng, không lộ số tài khoản
  if (select count(*) from iam.audit_logs l
      where l.tenant_id = v_tenant and l.event_code = 'iam.tenant.payment_account_updated') <> 2 then
    raise exception 'FAIL: thiếu dòng nhật ký';
  end if;
  if exists (select 1 from iam.audit_logs l
             where l.tenant_id = v_tenant and l.source_event_refs::text like '%0071001234567%') then
    raise exception 'FAIL: nhật ký lộ số tài khoản';
  end if;

  -- Nhân viên: đọc được, không lưu được
  perform set_config('request.jwt.claims', json_build_object('sub', v_staff, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', v_staff::text, true);
  v_res := iam.get_payment_account(v_tenant);
  if v_res->'account'->>'bank_bin' <> '970407' then raise exception 'FAIL: NV đọc: %', v_res; end if;
  begin
    perform iam.save_payment_account(v_tenant, '970436', '123456', 'X', 2);
    raise exception 'FAIL: NV lưu được';
  exception when others then
    get stacked diagnostics v_msg = message_text;
    if v_msg <> 'PERMISSION_DENIED' then raise; end if;
  end;

  -- Người ngoài tổ chức: không đọc được
  perform set_config('request.jwt.claims', json_build_object('sub', v_stranger, 'role', 'authenticated')::text, true);
  perform set_config('request.jwt.claim.sub', v_stranger::text, true);
  begin
    perform iam.get_payment_account(v_tenant);
    raise exception 'FAIL: người ngoài đọc được';
  exception when others then
    get stacked diagnostics v_msg = message_text;
    if v_msg <> 'PERMISSION_DENIED' then raise; end if;
  end;

  raise notice 'iam_payment_account: OK';
end;
$$;

rollback;
