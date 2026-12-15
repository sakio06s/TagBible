-- TagBible: revise only 不住前行. Back up and recall its old awards once.
-- Run as the database owner in Supabase SQL Editor. No reading/checkin data is deleted.
begin;
do $$begin if not exists(select 1 from tagbible_ach.config where id='steady_21') then raise exception 'Install the achievement system before applying this rule update';end if;end$$;
create table if not exists tagbible_ach.rule_resets(user_id uuid references auth.users(id) on delete cascade,achievement_id text references tagbible_ach.config(id),rule_version text,reset_at timestamptz not null,reading_cutoff date,award jsonb not null,post_reset_days date[] not null default '{}',events jsonb not null default '[]',notifications jsonb not null default '[]',primary key(user_id,achievement_id,rule_version));
alter table tagbible_ach.rule_resets enable row level security;
revoke all on tagbible_ach.rule_resets from public,anon,authenticated,service_role;
create or replace function tagbible_ach.steady_days(u uuid,p_reaward boolean default false) returns integer language sql stable security definer set search_path=pg_catalog,public as $$
 with boundary as(select post_reset_days from tagbible_ach.rule_resets where user_id=u and achievement_id='steady_21' and rule_version='consecutive_45_v1'),
 ordered as(select day,day-(row_number() over(order by day))::integer segment from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today()),
 runs as(select count(*) n,bool_or(day=any(coalesce((select post_reset_days from boundary),'{}'::date[]))) changed from ordered group by segment)
 select coalesce(max(n),0)::integer from runs where not p_reaward or not exists(select 1 from boundary) or changed
$$;
create or replace function tagbible_ach.steady_activation() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$begin
 if (new.personal or new.shared) and new.day<=tagbible_ach.today() then
  if tg_op='INSERT' or not(old.personal or old.shared) then
   update tagbible_ach.rule_resets set post_reset_days=array_append(post_reset_days,new.day)
   where user_id=new.user_id and achievement_id='steady_21' and rule_version='consecutive_45_v1' and not(new.day=any(post_reset_days));
  end if;
 end if;return new;
end$$;
drop trigger if exists ach_steady_activation on tagbible_ach.readings;
create trigger ach_steady_activation after insert or update of personal,shared on tagbible_ach.readings for each row execute function tagbible_ach.steady_activation();
create or replace function tagbible_ach.stats(u uuid) returns jsonb language plpgsql stable security definer set search_path=pg_catalog,public as $$
declare total integer;last_day date;streak integer:=0;longest integer:=0;level integer:=0;d date;run integer:=0;previous date;restart_run boolean:=false;steady integer:=0;begin
 select count(*),max(day) into total,last_day from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today();
 for d in select day from tagbible_ach.readings where user_id=u and (personal or shared) and day<=tagbible_ach.today() order by day loop if previous is not null and d-previous>=8 then restart_run:=true;elsif d is distinct from previous+1 then restart_run:=false;end if;run:=case when d=previous+1 then run+1 else 1 end;longest:=greatest(longest,run);previous:=d;if d>=tagbible_ach.today()-3 then streak:=greatest(streak,run);end if;end loop;
 steady:=longest;
 select coalesce(max((definition->>'level')::integer),0) into level from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'days')::integer<=streak;
 return jsonb_build_object('total',total,'last',last_day,'streak',streak,'longest',longest,'level',level,'participation',(select count(*) from tagbible_ach.participation where user_id=u),'metrics',jsonb_build_object('steady',steady,'restart',case when restart_run and last_day>=tagbible_ach.today()-3 then least(run,3) else 0 end,'month',(select count(*) from (select date_trunc('month',day)::date m,count(*) c from tagbible_ach.readings where user_id=u and (personal or shared) group by 1)x where c=extract(day from m+interval '1 month -1 day')),'highlight',(select count(*) from tagbible_ach.activity where user_id=u and kind='highlight'),'share',(select count(*) from tagbible_ach.activity where user_id=u and kind='share'),'reply',(select count(*) from tagbible_ach.activity where user_id=u and kind='reply')));
end$$;
create or replace function tagbible_ach.recompute_user(u uuid,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare s jsonb;def record;metric integer;qual boolean;d date;prev date;run integer:=0;restart boolean:=false;lev integer;n integer;award_time timestamptz;begin
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));s:=tagbible_ach.stats(u);
 for def in select id,definition b from tagbible_ach.config where definition->>'kind' in ('reading','special','member') loop
  metric:=0;qual:=false;
  if def.b->>'kind'='reading' then metric:=(s->>'total')::integer;
  elsif def.b->>'kind'='member' then select count(*) into metric from tagbible_ach.participation where user_id=u;
  elsif def.b->>'metric' in ('highlight','share','reply') then select count(*) into metric from tagbible_ach.activity where user_id=u and kind=def.b->>'metric';
  elsif def.b->>'metric'='month' then select count(*) into metric from (select date_trunc('month',day)::date m,count(*) c from tagbible_ach.readings where user_id=u and (personal or shared) group by 1) x where c=extract(day from m+interval '1 month -1 day');
  elsif def.b->>'metric'='steady' then metric:=tagbible_ach.steady_days(u,true);
  elsif def.b->>'metric'='restart' then
   prev:=null;run:=0;restart:=false;
   for d in select day from tagbible_ach.readings where user_id=u and (personal or shared) order by day loop
    if prev is not null and d-prev>=8 then restart:=true;run:=1;elsif d=prev+1 then run:=run+1;else restart:=false;run:=1;end if;
    if restart and run>=3 then metric:=3;exit;end if;prev:=d;
   end loop;
  end if;
  if metric>=(def.b->>'threshold')::integer then
   award_time:=clock_timestamp();
   if def.b->>'kind'='member' then select achieved_at into award_time from tagbible_ach.participation where user_id=u order by achieved_at,week offset ((def.b->>'threshold')::integer-1) limit 1;end if;
   perform tagbible_ach.award(u,null,def.id,award_time,silent);
  end if;
 end loop;
 -- Historical longest runs seed all prior levels without replaying low-level popups.
 for lev in select (definition->>'level')::integer from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'days')::integer<=case when silent then (s->>'longest')::integer else (s->>'streak')::integer end loop
  insert into tagbible_ach.halos values(u,lev,clock_timestamp()) on conflict do nothing;get diagnostics n=row_count;
  if n>0 then perform tagbible_ach.emit('halo:'||u||':'||lev,'halo',u,null,jsonb_build_object('level',lev,'days',(s->>'streak')::integer),silent);end if;
 end loop;
end$$;
revoke all on function tagbible_ach.steady_activation() from public,anon,authenticated,service_role;
revoke all on function tagbible_ach.steady_days(uuid,boolean) from public,anon,authenticated,service_role;
update tagbible_ach.config set definition='{"id":"steady_21","name":"不住前行","threshold":45,"motif":"compass","condition":"完成連續45天每日讀經","metric":"steady","kind":"special","verse":"加拉太書 6:9","public":true}'::jsonb where id='steady_21';
-- Serialize with in-flight completion/award writes, then preserve complete original rows.
-- Re-running this migration never recalls awards legitimately earned under the new rule.
lock table tagbible_ach.readings,tagbible_ach.personal_awards,tagbible_ach.events,tagbible_ach.notifications in share row exclusive mode;
do $$begin
 if not exists(select 1 from tagbible_ach.config where id='_steady_45_reset_v1') then
  insert into tagbible_ach.rule_resets(user_id,achievement_id,rule_version,reset_at,reading_cutoff,award,events,notifications)
  select a.user_id,a.achievement_id,'consecutive_45_v1',clock_timestamp(),
   (select max(day) from tagbible_ach.readings where user_id=a.user_id and (personal or shared) and day<=tagbible_ach.today()),to_jsonb(a),
   coalesce((select jsonb_agg(to_jsonb(e)) from tagbible_ach.events e where e.user_id=a.user_id and e.kind='badge' and e.data->>'achievementId'='steady_21'),'[]'::jsonb),
   coalesce((select jsonb_agg(to_jsonb(n)) from tagbible_ach.notifications n join tagbible_ach.events e on e.id=n.event_id where e.user_id=a.user_id and e.kind='badge' and e.data->>'achievementId'='steady_21'),'[]'::jsonb)
  from tagbible_ach.personal_awards a where achievement_id='steady_21'
  on conflict do nothing;
  -- The event-key must also be cleared so the new qualifying award can notify once.
  delete from tagbible_ach.events where kind='badge' and data->>'achievementId'='steady_21';
  delete from tagbible_ach.personal_awards where achievement_id='steady_21';
  insert into tagbible_ach.config values('_steady_45_reset_v1',jsonb_build_object('ruleVersion','consecutive_45_v1','appliedAt',clock_timestamp()));
 end if;
end$$;

commit;
