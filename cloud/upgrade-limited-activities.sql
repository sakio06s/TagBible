-- Additive limited-time events. Requires the existing achievement installation.
begin;
create table if not exists tagbible_ach.limited_activities(activity_id text primary key,definition jsonb not null);
create table if not exists tagbible_ach.limited_checkins(user_id uuid references auth.users(id) on delete cascade,activity_id text references tagbible_ach.limited_activities(activity_id),scripture_date date,completed_at timestamptz not null,week_start date not null,close_at timestamptz not null,active boolean not null,primary key(user_id,activity_id,scripture_date));
create table if not exists tagbible_ach.limited_weeks(user_id uuid references auth.users(id) on delete cascade,activity_id text references tagbible_ach.limited_activities(activity_id),week_start date,completed integer not null default 0,finalized_at timestamptz,primary key(user_id,activity_id,week_start));
alter table tagbible_ach.limited_activities enable row level security;
alter table tagbible_ach.limited_checkins enable row level security;
alter table tagbible_ach.limited_weeks enable row level security;
revoke all on tagbible_ach.limited_activities,tagbible_ach.limited_checkins,tagbible_ach.limited_weeks from public,anon,authenticated,service_role;
insert into tagbible_ach.limited_activities values
('christmas_2026','{"activity_id":"christmas_2026","achievement_id":"christmas_2026_10_reads","activity_name":"聖誕同行 2026","type":"limited_time","description":"12/13–12/26 累積完成 10 次讀經，獲得聖誕限定勳章。","start_at":"2026-12-13T00:00:00+08:00","end_at":"2026-12-26T23:59:59+08:00","close_at":"2026-12-27T00:00:00+08:00","timezone":"Asia/Taipei","weekly_cutoff":[{"start_date":"2026-12-13","end_date":"2026-12-19","close_at":"2026-12-20T00:00:00+08:00"},{"start_date":"2026-12-20","end_date":"2026-12-26","close_at":"2026-12-27T00:00:00+08:00"}],"required_checkins":10,"theme_identifier":"christmas-2026","award_identifier":"christmas_2026_10_reads","status":"enabled"}'::jsonb)
on conflict(activity_id) do update set definition=excluded.definition;
insert into tagbible_ach.config values
('christmas_2026_10_reads','{"id":"christmas_2026_10_reads","name":"聖誕同行 2026","kind":"limited_time","activityId":"christmas_2026","threshold":10,"public":true,"iconSrc":"/assets/achievements/christmas-2026.png","condition":"12/13–12/26 累積完成 10 個不同經文日期的有效讀經打卡；每週六 23:59 截止，跨週補打卡不計入活動。","verse":"路加福音 2:10-11","message":"謝謝你在這個聖誕季，持續用神的話語與主同行。"}'::jsonb)
on conflict(id) do update set definition=excluded.definition;
-- Separate clock function permits exact boundary tests in an isolated transaction.
create or replace function tagbible_ach.limited_now() returns timestamptz language sql volatile as $$select clock_timestamp()$$;
create or replace function tagbible_ach.recompute_limited(u uuid,p_now timestamptz default null,p_award boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare a record;w jsonb;t timestamptz;done integer;total integer;start_day date;deadline timestamptz;frozen timestamptz;begin
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));t:=coalesce(p_now,tagbible_ach.limited_now());
 for a in select activity_id,definition d from tagbible_ach.limited_activities where definition->>'status'='enabled' loop
  if t<(a.d->>'start_at')::timestamptz then continue;end if;total:=0;
  for w in select value from jsonb_array_elements(a.d->'weekly_cutoff') loop
   start_day:=(w->>'start_date')::date;deadline:=(w->>'close_at')::timestamptz;
   if (t at time zone (a.d->>'timezone'))::date<start_day then continue;end if;
   insert into tagbible_ach.limited_weeks(user_id,activity_id,week_start) values(u,a.activity_id,start_day) on conflict do nothing;
   select finalized_at,completed into frozen,done from tagbible_ach.limited_weeks where user_id=u and activity_id=a.activity_id and week_start=start_day;
   if frozen is null then
    select count(*) into done from tagbible_ach.limited_checkins where user_id=u and activity_id=a.activity_id and week_start=start_day and active and completed_at<deadline;
    update tagbible_ach.limited_weeks set completed=done,finalized_at=case when t>=deadline then deadline end where user_id=u and activity_id=a.activity_id and week_start=start_day;
   end if;total:=total+done;
  end loop;
  if p_award and total>=(a.d->>'required_checkins')::integer then perform tagbible_ach.award(u,null,a.d->>'achievement_id',t,false);end if;
 end loop;
end$$;
create or replace function tagbible_ach.limited_reading_changed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$
declare a record;w jsonb;t timestamptz;local_day date;active_now boolean;active_before boolean;begin
 active_now:=NEW.personal or NEW.shared;active_before:=case when TG_OP='INSERT' then false else OLD.personal or OLD.shared end;
 if active_now=active_before then return NEW;end if;
 perform pg_advisory_xact_lock(hashtextextended(NEW.user_id::text,0));t:=tagbible_ach.limited_now();
 -- Seal expired weeks before cancellation/reactivation can touch history.
 perform tagbible_ach.recompute_limited(NEW.user_id,t);
 for a in select activity_id,definition d from tagbible_ach.limited_activities where definition->>'status'='enabled' loop
  if t<(a.d->>'start_at')::timestamptz or t>=(a.d->>'close_at')::timestamptz then continue;end if;
  local_day:=(t at time zone (a.d->>'timezone'))::date;
  for w in select value from jsonb_array_elements(a.d->'weekly_cutoff') loop
   if NEW.day<(w->>'start_date')::date or NEW.day>(w->>'end_date')::date or t>=(w->>'close_at')::timestamptz then continue;end if;
   if active_now then
    -- No trusted receipt before installation, no imported/offline historical assumptions.
    if NEW.historical or NEW.day>local_day or NEW.day<local_day-2 then continue;end if;
    insert into tagbible_ach.limited_checkins(user_id,activity_id,scripture_date,completed_at,week_start,close_at,active) values(NEW.user_id,a.activity_id,NEW.day,t,(w->>'start_date')::date,(w->>'close_at')::timestamptz,true) on conflict(user_id,activity_id,scripture_date) do update set completed_at=excluded.completed_at,active=true;
   else update tagbible_ach.limited_checkins set active=false where user_id=NEW.user_id and activity_id=a.activity_id and scripture_date=NEW.day;end if;
  end loop;
 end loop;
 perform tagbible_ach.recompute_limited(NEW.user_id,t);return NEW;
end$$;
create or replace trigger achievement_limited_reading after insert or update of personal,shared on tagbible_ach.readings for each row execute function tagbible_ach.limited_reading_changed();
-- Check the final transaction state: personal/shared updates may temporarily overlap.
create or replace function tagbible_ach.limited_award_committed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$begin
 perform tagbible_ach.recompute_limited(NEW.user_id,null,true);return NEW;
end$$;
do $$begin if not exists(select 1 from pg_trigger where tgrelid='tagbible_ach.limited_checkins'::regclass and tgname='achievement_limited_award') then execute 'create constraint trigger achievement_limited_award after insert or update on tagbible_ach.limited_checkins deferrable initially deferred for each row execute function tagbible_ach.limited_award_committed()';end if;end$$;
create or replace function tagbible_ach.limited_summary(u uuid) returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare result jsonb:='[]';a record;t timestamptz:=tagbible_ach.limited_now();n integer;awarded timestamptz;phase text;begin
 for a in select activity_id,definition d from tagbible_ach.limited_activities where definition->>'status'='enabled' loop
  select coalesce(sum(completed),0) into n from tagbible_ach.limited_weeks where user_id=u and activity_id=a.activity_id;
  select unlocked_at into awarded from tagbible_ach.personal_awards where user_id=u and achievement_id=a.d->>'achievement_id';
  phase:=case when t<(a.d->>'start_at')::timestamptz then 'upcoming' when t>=(a.d->>'close_at')::timestamptz then 'ended' else 'active' end;
  result:=result||jsonb_build_array(jsonb_build_object('activityId',a.activity_id,'achievementId',a.d->>'achievement_id','status',phase,'progress',least(n,(a.d->>'required_checkins')::integer),'required',(a.d->>'required_checkins')::integer,'unlockedAt',awarded,'weeks',coalesce((select jsonb_agg(jsonb_build_object('week',week_start,'progress',completed,'finalizedAt',finalized_at) order by week_start) from tagbible_ach.limited_weeks where user_id=u and activity_id=a.activity_id),'[]')));
 end loop;return result;
end$$;
-- Preserve the installed RPC implementation; reuse its membership checks and claim/ack rules.
do $$begin
 if pg_get_functiondef('public.achievement_action(text,jsonb)'::regprocedure) not like '%tagbible_ach.base_achievement_action%' then
  execute replace(pg_get_functiondef('public.achievement_action(text,jsonb)'::regprocedure),'FUNCTION public.achievement_action(','FUNCTION tagbible_ach.base_achievement_action(');
 end if;
end$$;
create or replace function public.achievement_action(p_action text default 'overview',p_data jsonb default '{}') returns jsonb language plpgsql security definer set search_path=pg_catalog,public as $$
declare actor uuid:=auth.uid();result jsonb;target uuid;begin
 if actor is null then raise exception 'Authentication required' using errcode='42501';end if;
 if p_action='overview' then perform tagbible_ach.recompute_limited(actor);end if;
 result:=tagbible_ach.base_achievement_action(p_action,p_data);
 if p_action='overview' then return result||jsonb_build_object('serverNow',tagbible_ach.limited_now(),'activities',tagbible_ach.limited_summary(actor),'limitedVersion',1);
 elsif p_action='peer' then
  target:=(result->>'userId')::uuid;perform tagbible_ach.recompute_limited(target);
  return tagbible_ach.base_achievement_action(p_action,p_data);
 end if;return result;
end$$;
revoke all on function tagbible_ach.limited_now(),tagbible_ach.recompute_limited(uuid,timestamptz,boolean),tagbible_ach.limited_reading_changed(),tagbible_ach.limited_award_committed(),tagbible_ach.limited_summary(uuid),tagbible_ach.base_achievement_action(text,jsonb) from public,anon,authenticated,service_role;
revoke all on function public.achievement_action(text,jsonb) from public,anon;
grant execute on function public.achievement_action(text,jsonb) to authenticated;
commit;
notify pgrst,'reload schema';
