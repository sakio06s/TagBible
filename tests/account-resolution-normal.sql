-- Normal authenticated writes must work with retirement protection installed.
begin;
insert into public.eyebible_groups(id,name,owner_id,invite_code) values('10000000-0000-0000-0000-000000000009','Normal group','00000000-0000-0000-0000-000000000003','normal-invite');
set local role authenticated;
set local request.jwt.claim.role='authenticated';
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
select public.save_personal_state(0,'{"schemaVersion":1,"records":{}}');
select public.group_action('join','{"code":"normal-invite","profile":{"name":"New member"}}');
select public.group_action('profile','{"group_id":"10000000-0000-0000-0000-000000000009","operation_id":"90000000-0000-0000-0000-000000000001","profile":{"name":"Updated member"}}');
select public.group_action('complete',jsonb_build_object('group_id','10000000-0000-0000-0000-000000000009','operation_id','90000000-0000-0000-0000-000000000002','date',(now() at time zone 'Asia/Taipei')::date,'active',true));
reset role;
do $$begin
 if not exists(select 1 from public.eyebible_members where name='Updated member') then raise exception 'normal membership missing';end if;
 if not exists(select 1 from public.eyebible_completions where user_id='00000000-0000-0000-0000-000000000001') then raise exception 'normal completion missing';end if;
end$$;
set local role authenticated;
select public.group_action('complete',jsonb_build_object('group_id','10000000-0000-0000-0000-000000000009','operation_id','90000000-0000-0000-0000-000000000003','date',(now() at time zone 'Asia/Taipei')::date,'active',false));
select public.group_action('leave','{"group_id":"10000000-0000-0000-0000-000000000009"}');
reset role;
insert into tagbible_account_private.retired(user_id) values('00000000-0000-0000-0000-000000000002');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000003';
do $$begin
 begin
 update public.eyebible_groups set owner_id='00000000-0000-0000-0000-000000000002' where id='10000000-0000-0000-0000-000000000009';
 raise exception 'retired ownership accepted';
 exception when insufficient_privilege then null;end;
end$$;
rollback;
