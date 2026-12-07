-- Additive setup only. No existing account or content is deleted by running this file.
begin;
create schema if not exists tagbible_account_private;
revoke all on schema tagbible_account_private from public,anon,authenticated,service_role;
create table if not exists tagbible_account_private.tickets(
 id uuid primary key default gen_random_uuid(),proof_hash text not null check(proof_hash ~ '^[a-f0-9]{64}$'),
 a uuid not null,b uuid not null check(a<>b),a_snapshot jsonb not null,b_snapshot jsonb not null,
 created_at timestamptz not null default clock_timestamp(),expires_at timestamptz not null default clock_timestamp()+interval '10 minutes',
 status text not null default 'preview' check(status in ('preview','prepared','complete')),
 keeper uuid,discarded uuid,finished_at timestamptz,check(keeper is null or keeper in (a,b)),check(discarded is null or discarded in (a,b)),check(keeper is null or keeper<>discarded)
);
create index if not exists tagbible_resolution_actor on tagbible_account_private.tickets(a,created_at);
create table if not exists tagbible_account_private.retired(user_id uuid primary key,retired_at timestamptz not null default clock_timestamp());
alter table tagbible_account_private.tickets enable row level security;
alter table tagbible_account_private.retired enable row level security;
revoke all on all tables in schema tagbible_account_private from public,anon,authenticated,service_role;

create or replace function tagbible_account_private.snapshot(u uuid) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare records jsonb;personal jsonb;posts jsonb;replies jsonb;members jsonb;extras jsonb;reports jsonb;summary jsonb;
begin
 select to_jsonb(s),s.payload->'records' into personal,records from public.personal_states s where user_id=u;
 select coalesce(jsonb_agg(to_jsonb(p) order by p.id),'[]') into posts from public.eyebible_posts p where author_id=u;
 select coalesce(jsonb_agg(to_jsonb(r) order by r.id),'[]') into replies from public.eyebible_replies r where author_id=u;
 select coalesce(jsonb_agg(to_jsonb(m) order by m.group_id),'[]') into members from public.eyebible_members m where user_id=u;
 select jsonb_build_object('checks',(select coalesce(jsonb_agg(to_jsonb(x) order by group_id,date),'[]') from public.eyebible_completions x where user_id=u),'likes',(select coalesce(jsonb_agg(to_jsonb(x) order by post_id),'[]') from public.eyebible_reactions x where user_id=u),'replyLikes',(select coalesce(jsonb_agg(to_jsonb(x) order by reply_id),'[]') from public.eyebible_reply_reactions x where user_id=u)) into extras;
 select coalesce(jsonb_agg(to_jsonb(f) order by id),'[]') into reports from public.eyebible_feedback f where provided_by=u;
 summary:=jsonb_build_object('name',coalesce(records->>'["setting","name"]',(select name from public.eyebible_members where user_id=u),'未設定名稱'),
 'notes',(select count(*) from jsonb_each(coalesce(records,'{}')) where key like '["note",%'),
 'marks',(select count(*) from jsonb_each(coalesce(records,'{}')) where key like '["fullMarks",%' or key like '["highlights",%'),
 'checkins',(select count(*) from jsonb_each(coalesce(records,'{}')) where key like '["checkins",%' and value='true'::jsonb),
 'posts',jsonb_array_length(posts),'replies',jsonb_array_length(replies),
 'group',coalesce((select g.name from public.eyebible_members m join public.eyebible_groups g on g.id=m.group_id where m.user_id=u),''),
 'blocked',exists(select 1 from public.eyebible_groups where owner_id=u) or exists(select 1 from public.eyebible_app_admins where user_id=u));
 return summary||jsonb_build_object('fingerprint',md5(jsonb_build_array(personal,posts,replies,members,extras,reports)::text));
end$$;
revoke all on function tagbible_account_private.snapshot(uuid) from public,anon,authenticated,service_role;

-- Old requests/JWTs cannot recreate retired data after cleanup. Take the same actor
-- lock as group_action before checking, including writes queued before retirement.
create or replace function tagbible_account_private.guard_retired() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor uuid:=auth.uid();role_name text:=coalesce(nullif(current_setting('request.jwt.claim.role',true),''),nullif(current_setting('request.jwt.claims',true),'')::jsonb->>'role');
begin
 if role_name is distinct from 'service_role' and actor is not null then
  perform pg_advisory_xact_lock(hashtextextended(actor::text,0));
  if exists(select 1 from tagbible_account_private.retired where user_id=actor) then raise exception 'Account retired' using errcode='42501';end if;
  -- Resolve owner_id only for group rows; SQL AND does not guard record fields.
  if TG_TABLE_NAME='eyebible_groups' and TG_OP<>'DELETE' then
   if exists(select 1 from tagbible_account_private.retired where user_id=NEW.owner_id) then raise exception 'Owner retired' using errcode='42501';end if;
  end if;
 end if;
 if TG_OP='DELETE' then return OLD;else return NEW;end if;
end$$;
revoke all on function tagbible_account_private.guard_retired() from public,anon,authenticated,service_role;
do $$declare t text;begin
 foreach t in array array['personal_states','eyebible_groups','eyebible_members','eyebible_blocks','eyebible_posts','eyebible_replies','eyebible_reactions','eyebible_reply_reactions','eyebible_completions','eyebible_seen','eyebible_operations','eyebible_feedback','eyebible_feedback_reads'] loop
  if to_regclass('public.'||t) is null then raise exception 'Install cloud/group/support setup first: %',t;end if;
  execute format('create or replace trigger account_retirement_guard before insert or update or delete on public.%I for each row execute function tagbible_account_private.guard_retired()',t);
 end loop;
end$$;

create or replace function public.account_resolution_service(p_action text,p_data jsonb) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare r tagbible_account_private.tickets;actor uuid;a_id uuid;b_id uuid;kept uuid;gone uuid;u uuid;gid uuid;first_state jsonb;second_state jsonb;fingerprint text;proof text;
begin
 if coalesce(nullif(current_setting('request.jwt.claim.role',true),''),nullif(current_setting('request.jwt.claims',true),'')::jsonb->>'role') is distinct from 'service_role' then raise exception 'Service only' using errcode='42501';end if;
 if p_action='capabilities' then return '{"version":1}'::jsonb;end if;
 if jsonb_typeof(p_data) is distinct from 'object' or octet_length(p_data::text)>4096 then raise exception 'Invalid request' using errcode='22023';end if;
 actor:=(p_data->>'actor')::uuid;proof:=p_data->>'proof_hash';
 if actor is null or proof is null or proof !~ '^[a-f0-9]{64}$' then raise exception 'Invalid proof' using errcode='22023';end if;
 if p_action='preview' then
  a_id:=actor;b_id:=(p_data->>'other')::uuid;
  if b_id is null or a_id=b_id then raise exception 'Two accounts required' using errcode='22023';end if;
  perform pg_advisory_xact_lock(hashtextextended('resolution:'||actor::text,0));
  if (select count(*) from tagbible_account_private.tickets where a=actor and created_at>clock_timestamp()-interval '10 minutes')>=5 then raise exception 'Too many previews' using errcode='P0001';end if;
  if (select count(*) from auth.users where id in(a_id,b_id))<>2 or exists(select 1 from tagbible_account_private.retired where user_id in(a_id,b_id)) then raise exception 'Account unavailable' using errcode='42501';end if;
  delete from tagbible_account_private.tickets where status='preview' and expires_at<clock_timestamp()-interval '1 day';
  first_state:=tagbible_account_private.snapshot(a_id);second_state:=tagbible_account_private.snapshot(b_id);
  insert into tagbible_account_private.tickets(proof_hash,a,b,a_snapshot,b_snapshot) values(proof,a_id,b_id,first_state,second_state) returning * into r;
 else
  select * into r from tagbible_account_private.tickets where id=(p_data->>'id')::uuid and proof_hash=proof for update;
  if not found or actor not in(r.a,r.b) then raise exception 'Invalid proof' using errcode='42501';end if;
  if p_action='prepare' then
   kept:=(p_data->>'keep')::uuid;gone:=case when kept=r.a then r.b else r.a end;
   if kept is null or kept not in(r.a,r.b) or actor<>kept or (p_data->>'discard')::uuid is distinct from gone or p_data->'confirm' is distinct from 'true'::jsonb then raise exception 'Invalid choice' using errcode='42501';end if;
   if r.status<>'preview' then
    if r.keeper<>kept then raise exception 'Choice already committed' using errcode='42501';end if;
   else
    if r.expires_at<=clock_timestamp() then raise exception 'Proof expired' using errcode='22023';end if;
    -- Sorted locks plus auth/personal rows serialize all app writes and auth deletion.
    for u in select x from unnest(array[r.a,r.b]) x order by x loop
     perform pg_advisory_xact_lock(hashtextextended(u::text,0));
     perform 1 from auth.users where id=u for update;
     if not found then raise exception 'Account unavailable' using errcode='42501';end if;
     perform 1 from public.personal_states where user_id=u for update;
    end loop;
    for gid in select id from public.eyebible_groups where id in(select group_id from public.eyebible_members where user_id in(r.a,r.b)) or owner_id in(r.a,r.b) order by id loop
     perform 1 from public.eyebible_groups where id=gid for update;
    end loop;
    if exists(select 1 from tagbible_account_private.retired where user_id in(r.a,r.b)) then raise exception 'Account unavailable' using errcode='42501';end if;
    first_state:=tagbible_account_private.snapshot(gone);
    if (first_state->>'blocked')::boolean then raise exception 'Transfer group ownership or admin role first' using errcode='23514';end if;
    fingerprint:=case when gone=r.a then r.a_snapshot->>'fingerprint' else r.b_snapshot->>'fingerprint' end;
    if first_state->>'fingerprint' is distinct from fingerprint then raise exception 'Account changed; preview again' using errcode='40001';end if;
    insert into tagbible_account_private.retired(user_id) values(gone);
    delete from public.personal_states where user_id=gone;
    -- Preserve other authors' discussion rows, but purge discarded author's content.
    update public.eyebible_replies set text='[帳號已刪除]',author='{}',author_id=null,deleted_at=coalesce(deleted_at,clock_timestamp()) where author_id=gone;
    update public.eyebible_posts set text='[帳號已刪除]',author='{}',author_id=null,reference='',quote='',reading=null,verse=null,deleted_at=coalesce(deleted_at,clock_timestamp()) where author_id=gone;
    delete from public.eyebible_feedback where provided_by=gone;
    delete from public.eyebible_reply_reactions where user_id=gone;
    delete from public.eyebible_reactions where user_id=gone;
    delete from public.eyebible_completions where user_id=gone;
    delete from public.eyebible_seen where user_id=gone;
    delete from public.eyebible_operations where user_id=gone;
    delete from public.eyebible_blocks where user_id=gone;
    delete from public.eyebible_members where user_id=gone;
    update tagbible_account_private.tickets set a_snapshot=(a_snapshot-'name'-'group'-'fingerprint')||'{"name":"[帳號已刪除]","group":""}'::jsonb where a=gone;
    update tagbible_account_private.tickets set b_snapshot=(b_snapshot-'name'-'group'-'fingerprint')||'{"name":"[帳號已刪除]","group":""}'::jsonb where b=gone;
    update tagbible_account_private.tickets set keeper=kept,discarded=gone,status='prepared' where id=r.id returning * into r;
   end if;
  elsif p_action='finish' then
   if r.keeper is distinct from actor or r.status='preview' or exists(select 1 from auth.users where id=r.discarded) then raise exception 'Auth deletion incomplete' using errcode='42501';end if;
   update tagbible_account_private.tickets set status='complete',finished_at=coalesce(finished_at,clock_timestamp()) where id=r.id returning * into r;
  elsif p_action<>'status' then raise exception 'Invalid action' using errcode='22023';
  end if;
 end if;
 return jsonb_build_object('id',r.id,'status',r.status,'expiresAt',r.expires_at,'a',jsonb_build_object('id',r.a,'summary',r.a_snapshot-'fingerprint'),'b',jsonb_build_object('id',r.b,'summary',r.b_snapshot-'fingerprint'),'keep',r.keeper,'discard',r.discarded);
end$$;
revoke all on function public.account_resolution_service(text,jsonb) from public,anon,authenticated;
grant execute on function public.account_resolution_service(text,jsonb) to service_role;
commit;
notify pgrst,'reload schema';
