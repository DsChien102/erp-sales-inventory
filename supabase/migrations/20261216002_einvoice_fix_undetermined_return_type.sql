-- Title: record_issuance_undetermined returns correlation_id with the declared type
-- Kind: patch
-- Intent: einvoice_undetermined_return_type
-- Context: gọi lại khi lần phát hành đã RECONCILING bị lỗi "structure of query does not match function result type" (text so với varchar(100)); db_check 2026-12-16
-- Touches: record_issuance_undetermined
-- Safety: idempotent ; low (chỉ ép kiểu cột trả về)
-- Depends on: 20261031009_einvoice_issuance_reconciliation_rpcs

create or replace function einvoice.record_issuance_undetermined(
  p_tenant_id uuid,
  p_attempt_id uuid,
  p_idempotency_key varchar(150),
  p_payload_hash varchar(128),
  p_reason_code varchar(100)
) returns table(
  attempt_status text,
  reconciliation_case_id uuid,
  correlation_id varchar(100)
) language plpgsql security definer set search_path = einvoice, public as $$
declare
  v_attempt einvoice.issuance_attempts%rowtype;
  v_issuance einvoice.invoice_issuances%rowtype;
  v_case_id uuid;
  v_case_correlation_id varchar(100);
  v_existing_case einvoice.invoice_reconciliation_cases%rowtype;
  v_next_check timestamptz;
  v_cmd_id uuid;
begin
  select ia.*
  into v_attempt
  from einvoice.issuance_attempts ia
  where ia.id = p_attempt_id
    and ia.tenant_id = p_tenant_id
  for update;

  if not found then
    raise exception 'NOT_FOUND: issuance attempt';
  end if;

  if v_attempt.idempotency_key <> p_idempotency_key
     or v_attempt.canonical_payload_hash <> p_payload_hash then
    raise exception 'STATE_CHANGED: attempt identity mismatch';
  end if;

  select ii.*
  into v_issuance
  from einvoice.invoice_issuances ii
  where ii.id = v_attempt.invoice_issuance_id;

  if v_attempt.status = 'RECONCILING' then
    select irc.*
    into v_existing_case
    from einvoice.invoice_reconciliation_cases irc
    where irc.tenant_id = p_tenant_id
      and irc.target_type = 'ISSUANCE_ATTEMPT'
      and irc.target_id = p_attempt_id
      and irc.status = 'PENDING'
    limit 1;

    return query select
      v_attempt.status,
      v_existing_case.id,
      v_existing_case.correlation_id::varchar(100);
    return;
  end if;

  if v_attempt.status not in ('WAITING_RESULT', 'SUBMITTED') then
    raise exception 'INVALID_STATUS: %', v_attempt.status;
  end if;

  update einvoice.issuance_attempts
  set status = 'RECONCILING',
      failure_code = null,
      failure_message = null,
      version = version + 1
  where id = p_attempt_id;

  select irc.*
  into v_existing_case
  from einvoice.invoice_reconciliation_cases irc
  where irc.tenant_id = p_tenant_id
    and irc.target_type = 'ISSUANCE_ATTEMPT'
    and irc.target_id = p_attempt_id
    and irc.status = 'PENDING'
  for update;

  if found then
    v_case_id := v_existing_case.id;
    v_case_correlation_id := v_existing_case.correlation_id;
  else
    v_case_id := gen_random_uuid();
    v_case_correlation_id := 'einvoice:reconcile:' || v_case_id::text;
    v_next_check := now() + interval '30 seconds';

    insert into einvoice.invoice_reconciliation_cases (
      id,
      tenant_id,
      target_type,
      target_id,
      provider_connection_id,
      reason_code,
      status,
      check_count,
      next_check_at,
      correlation_id,
      version
    ) values (
      v_case_id,
      p_tenant_id,
      'ISSUANCE_ATTEMPT',
      p_attempt_id,
      v_attempt.provider_connection_id,
      coalesce(nullif(p_reason_code, ''), 'PROVIDER_TIMEOUT'),
      'PENDING',
      0,
      v_next_check,
      v_case_correlation_id,
      0
    );

    v_cmd_id := einvoice._reconciliation_poll_command_id(v_case_id, 1);
    insert into einvoice.internal_commands (
      id,
      tenant_id,
      command_type,
      payload,
      source_event_id,
      enqueued_at
    ) values (
      v_cmd_id,
      p_tenant_id,
      'einvoice.poll_issuance_status',
      jsonb_build_object(
        'tenant_id', p_tenant_id,
        'case_id', v_case_id,
        'attempt_id', p_attempt_id,
        'correlation_id', v_case_correlation_id
      ),
      v_cmd_id,
      v_next_check
    )
    on conflict (id) do nothing;
  end if;

  return query select
    'RECONCILING'::text,
    v_case_id,
    v_case_correlation_id;
end;
$$;
