-- TagBible: strict weekly deadline. Run once in Supabase SQL Editor.
-- Keeps all existing sign-ins, notes and awarded medals. No data deletion.
begin;
-- Server receipt time of the latest activation, independent from scripture date.
alter table tagbible_ach.contributions add column if not exists credited_at timestamptz;
update tagbible_ach.contributions set credited_at=first_at where credited_at is null;
alter table tagbible_ach.contributions alter column credited_at set default clock_timestamp();
alter table tagbible_ach.contributions alter column credited_at set not null;

create or replace function tagbible_ach.sync_personal(u uuid,records jsonb,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare x record;p jsonb;d date;g uuid;completed date[]:='{}';canceled date[]:='{}';begin
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));
 for x in select key,value from jsonb_each(records) loop
  begin p:=x.key::jsonb;exception when others then continue;end;
  if p->>0='checkins' and x.value='true'::jsonb then d:=tagbible_ach.reading_day(records,p->>1);
   if d is not null and d<=tagbible_ach.today() and (silent or d>=tagbible_ach.today()-2 or exists(select 1 from tagbible_ach.readings where user_id=u and day=d)) then completed:=array_append(completed,d);end if;
  elsif p->>0 in ('fullMarks','highlights') and x.value not in ('null'::jsonb,'false'::jsonb,'[]'::jsonb,'{}'::jsonb,'""'::jsonb) then
   d:=tagbible_ach.reading_day(records,p->>1);if d is not null and d<=tagbible_ach.today() then insert into tagbible_ach.activity values(u,'highlight',d,clock_timestamp()) on conflict do nothing;end if;
  end if;
 end loop;
 with changes as (update tagbible_ach.readings set personal=false where user_id=u and personal and not(day=any(completed)) returning day) select coalesce(array_agg(day),'{}') into canceled from changes;
 insert into tagbible_ach.readings(user_id,day,personal,historical) select distinct u,dd.day_value,true,silent from unnest(completed) as dd(day_value) on conflict(user_id,day) do update set personal=true;
 -- Freeze closed weekly results before a late personal cancellation changes active history.
 for g in select distinct group_id from tagbible_ach.contributions where user_id=u and active and day=any(canceled) order by group_id loop perform tagbible_ach.recompute_group(g);end loop;
 -- Personal cancellation also corrects retained contribution records, including past groups.
 update tagbible_ach.contributions c set active=false where c.user_id=u and c.active and c.day=any(canceled);
 update tagbible_ach.readings r set shared=exists(select 1 from tagbible_ach.contributions c where c.user_id=u and c.day=r.day and c.active) where r.user_id=u;
 perform tagbible_ach.recompute_user(u,silent);
end$$;

create or replace function tagbible_ach.recompute_group(g uuid,silent boolean default false) returns void language plpgsql security definer set search_path=pg_catalog,public as $$
declare w date;start_week date;target_n integer;row_week tagbible_ach.weeks;done integer;at_time timestamptz;def record;total integer;wins integer;part record;begin
 -- Separate group namespace; all callers hold the actor lock before this lock.
 perform pg_advisory_xact_lock(hashtextextended('ach-group:'||g,0));
 select min(week) into start_week from tagbible_ach.targets where group_id=g;
 if start_week is not null then
  for w in select generate_series(start_week,tagbible_ach.week(tagbible_ach.today()),interval '7 days')::date loop
   select participants into target_n from tagbible_ach.targets where group_id=g and week<=w order by week desc limit 1;
   insert into tagbible_ach.weeks(group_id,week,target_participants,target) values(g,w,target_n,target_n*(select (definition->>'weeklyMultiplier')::integer from tagbible_ach.config where id='_rules')) on conflict do nothing;
   select * into row_week from tagbible_ach.weeks where group_id=g and week=w;
   if row_week.finalized_at is not null then continue;end if;
   select count(*) into done from tagbible_ach.contributions where group_id=g and active and day between w and w+6 and credited_at<((w+7)::timestamp at time zone 'Asia/Taipei');
   at_time:=case when done>=row_week.target then coalesce(row_week.achieved_at,clock_timestamp()) end;
   update tagbible_ach.weeks set completed=done,achieved_at=at_time,finalized_at=case when tagbible_ach.today()>=w+7 then ((w+7)::timestamp at time zone 'Asia/Taipei') end where group_id=g and week=w;
   if done>=row_week.target then perform tagbible_ach.emit('week:'||g||':'||w,'week',null,g,jsonb_build_object('week',w,'completed',done,'target',row_week.target),silent);end if;
   if tagbible_ach.today()>=w+7 and done>=row_week.target then
    insert into tagbible_ach.participation(user_id,week,group_id,qualifying,achieved_at) select user_id,w,g,count(*),((w+7)::timestamp at time zone 'Asia/Taipei') from tagbible_ach.contributions where group_id=g and active and day between w and w+6 and credited_at<((w+7)::timestamp at time zone 'Asia/Taipei') group by user_id on conflict(user_id,week) do nothing;
   end if;
  end loop;
 end if;
 select count(*) into total from tagbible_ach.contributions where group_id=g and active;
 select count(*) into wins from tagbible_ach.weeks where group_id=g and finalized_at is not null and achieved_at is not null;
 for def in select id,definition b from tagbible_ach.config where definition->>'kind' in ('group','groupWeekly') loop
  if (case when def.b->>'kind'='group' then total else wins end)>=(def.b->>'threshold')::integer then
   at_time:=clock_timestamp();if def.b->>'kind'='groupWeekly' then select finalized_at into at_time from tagbible_ach.weeks where group_id=g and finalized_at is not null and achieved_at is not null order by week offset ((def.b->>'threshold')::integer-1) limit 1;end if;
   perform tagbible_ach.award(null,g,def.id,at_time,silent);
  end if;
 end loop;
 -- Participant award calculation is performed by each recipient's refresh (avoids
 -- locking another user's state while a group transaction is in progress).
end$$;

create or replace function tagbible_ach.completion_changed() returns trigger language plpgsql security definer set search_path=pg_catalog,public as $$declare u uuid;g uuid;d date;begin
 if TG_OP='DELETE' then u:=OLD.user_id;g:=OLD.group_id;d:=OLD.date;else u:=NEW.user_id;g:=NEW.group_id;d:=NEW.date;end if;
 perform pg_advisory_xact_lock(hashtextextended(u::text,0));
 -- Settle elapsed weeks before a late insert/delete can affect their snapshot.
 perform tagbible_ach.recompute_group(g);
 if TG_OP='INSERT' then
  -- Preserve the original write/offline outbox behavior. A newly received expired
  -- date is retained by the original app, but cannot mint new weekly credit.
  if d<tagbible_ach.today()-2 or d>tagbible_ach.today() then return NEW;end if;
  if not exists(select 1 from public.eyebible_members where user_id=u and group_id=g and not exists(select 1 from tagbible_ach.readings rr where rr.user_id=u and rr.day=d and (rr.personal or rr.shared) and (rr.first_at<public.eyebible_members.joined_at or rr.historical and d<(public.eyebible_members.joined_at at time zone 'Asia/Taipei')::date))) then return NEW;end if;
  insert into tagbible_ach.contributions(group_id,user_id,day) values(g,u,d) on conflict(group_id,user_id,day) do update set active=true,credited_at=case when tagbible_ach.contributions.active then tagbible_ach.contributions.credited_at else clock_timestamp() end;
  insert into tagbible_ach.readings(user_id,day,shared) values(u,d,true) on conflict(user_id,day) do update set shared=true;
 else
  update tagbible_ach.contributions set active=false where user_id=u and group_id=g and day=d;
  update tagbible_ach.readings set shared=false where user_id=u and day=d;
 end if;
 perform tagbible_ach.recompute_user(u);perform tagbible_ach.recompute_group(g);
 if TG_OP='DELETE' then return OLD;else return NEW;end if;
end$$;

revoke all on function tagbible_ach.sync_personal(uuid,jsonb,boolean),tagbible_ach.recompute_group(uuid,boolean),tagbible_ach.completion_changed() from public,anon,authenticated,service_role;
-- Recalculate open weeks only; previously finalized results and permanent awards remain.
do $$declare g uuid;begin for g in select distinct group_id from tagbible_ach.targets order by group_id loop perform tagbible_ach.recompute_group(g,true);end loop;end$$;
commit;
notify pgrst,'reload schema';
