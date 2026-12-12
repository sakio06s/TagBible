-- Disposable DB only. Injectable server time is rolled back with all fixture writes.
begin;
create or replace function tagbible_ach.limited_now() returns timestamptz language sql volatile as $$select coalesce(nullif(current_setting('test.limited_now',true),'')::timestamptz,clock_timestamp())$$;
create or replace function tagbible_ach.today() returns date language sql stable as $$select (tagbible_ach.limited_now() at time zone 'Asia/Taipei')::date$$;
set local test.limited_now='2026-12-12T23:59:59+08';
do $$begin if tagbible_ach.limited_summary('00000000-0000-0000-0000-000000000001')->0->>'status'<>'upcoming' then raise exception 'event starts early';end if;end$$;
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000001','2026-12-12',true);
set local test.limited_now='2026-12-13T00:00:00+08';
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000001','2026-12-13',true);
update tagbible_ach.readings set personal=true,shared=true where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-13';
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000001','2026-12-14',true);
delete from tagbible_ach.readings where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-14';
do $$begin if (select count(*) from tagbible_ach.limited_checkins)<>1 then raise exception 'duplicate/future credit';end if;end$$;
update tagbible_ach.readings set personal=false,shared=false where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-13';
do $$begin if (tagbible_ach.limited_summary('00000000-0000-0000-0000-000000000001')->0->>'progress')::int<>0 then raise exception 'cancel did not reduce';end if;end$$;
update tagbible_ach.readings set personal=true where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-13';
do $$declare d date;u uuid:='00000000-0000-0000-0000-000000000001';begin
 for d in select generate_series('2026-12-14'::date,'2026-12-19'::date,interval '1 day')::date loop
  perform set_config('test.limited_now',d::text||'T12:00:00+08',true);insert into tagbible_ach.readings(user_id,day,personal) values(u,d,true);
 end loop;
end$$;
set local test.limited_now='2026-12-19T23:59:59.999999+08';
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000002','2026-12-17',true);
set local test.limited_now='2026-12-20T00:00:00+08';
-- Ordinary late backfill remains in the existing reading table but earns no event credit.
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000002','2026-12-18',true);
update tagbible_ach.readings set personal=false,shared=false where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-19';
update tagbible_ach.readings set personal=true where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-19';
do $$begin
 if (tagbible_ach.limited_summary('00000000-0000-0000-0000-000000000001')->0->>'progress')::int<>7 then raise exception 'week one not sealed';end if;
 if (tagbible_ach.limited_summary('00000000-0000-0000-0000-000000000002')->0->>'progress')::int<>1 then raise exception 'cross week backfill counted';end if;
end$$;
do $$declare d date;u uuid:='00000000-0000-0000-0000-000000000001';begin
 for d in select generate_series('2026-12-20'::date,'2026-12-22'::date,interval '1 day')::date loop
  perform set_config('test.limited_now',d::text||'T12:00:00+08',true);insert into tagbible_ach.readings(user_id,day,personal) values(u,d,true);
 end loop;
end$$;
set constraints all immediate;
do $$declare u uuid:='00000000-0000-0000-0000-000000000001';begin
 if (select count(*) from tagbible_ach.personal_awards where user_id=u and achievement_id='christmas_2026_10_reads')<>1 then raise exception '10th receipt not immediately awarded';end if;
 if (select count(*) from tagbible_ach.events where user_id=u and data->>'achievementId'='christmas_2026_10_reads')<>1 then raise exception 'not exactly one unlock event';end if;
end$$;
update tagbible_ach.readings set personal=false where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-22';
do $$begin if (tagbible_ach.limited_summary('00000000-0000-0000-0000-000000000001')->0->>'progress')::int<>9 then raise exception 'active cancellation wrong';end if;if not exists(select 1 from tagbible_ach.personal_awards where achievement_id='christmas_2026_10_reads') then raise exception 'valid permanent award revoked';end if;end$$;
update tagbible_ach.readings set personal=true where user_id='00000000-0000-0000-0000-000000000001' and day='2026-12-22';
-- User C stops at nine, then attempts an end-of-event late completion.
do $$declare d date;u uuid:='00000000-0000-0000-0000-000000000003';begin
 for d in select generate_series('2026-12-13'::date,'2026-12-21'::date,interval '1 day')::date loop
  perform set_config('test.limited_now',d::text||'T12:00:00+08',true);insert into tagbible_ach.readings(user_id,day,personal) values(u,d,true);
 end loop;
end$$;
set local test.limited_now='2026-12-26T23:59:59.999999+08';
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000002','2026-12-26',true);
set local test.limited_now='2026-12-27T00:00:00+08';
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000003','2026-12-26',true);
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000002','2026-12-25',true);
update tagbible_ach.readings set personal=false where user_id='00000000-0000-0000-0000-000000000002' and day='2026-12-26';
do $$declare s jsonb;begin
 s:=tagbible_ach.limited_summary('00000000-0000-0000-0000-000000000002')->0;if s->>'status'<>'ended' or s->>'progress'<>'2' then raise exception 'ended result changed %',s;end if;
 if exists(select 1 from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000003' and achievement_id='christmas_2026_10_reads') then raise exception 'late tenth receipt awarded';end if;
 if (select count(*) from tagbible_ach.events where data->>'achievementId'='christmas_2026_10_reads')<>1 then raise exception 'duplicate award';end if;
end$$;
insert into public.eyebible_groups(id,name,owner_id) values('10000000-0000-0000-0000-000000000083','Christmas','00000000-0000-0000-0000-000000000001');
insert into public.eyebible_members(user_id,group_id,name,joined_at) values('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000083','Owner','2020-01-01'),('00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000083','Peer','2020-01-01');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
set local role authenticated;
do $$declare r jsonb;begin
 begin perform * from tagbible_ach.limited_checkins;raise exception 'ledger exposed';exception when insufficient_privilege then null;end;
 r:=public.achievement_action('peer','{"userId":"00000000-0000-0000-0000-000000000001"}');if r::text not like '%christmas_2026_10_reads%' or r?'activities' then raise exception 'public peer limited award/privacy wrong';end if;
 r:=public.achievement_action('peer','{"userId":"00000000-0000-0000-0000-000000000002"}');if r::text like '%christmas_2026_10_reads%' then raise exception 'locked peer limited leaked';end if;
end$$;
reset role;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
set local role authenticated;
do $$declare r jsonb;eid text;begin
 r:=public.achievement_action();if r->>'limitedVersion'<>'1' or r->'activities'->0->>'progress'<>'10' or not(r?'serverNow') then raise exception 'overview missing server event summary';end if;
 select value->>'id' into eid from jsonb_array_elements(r->'notifications') where value->'data'->>'achievementId'='christmas_2026_10_reads';
 if jsonb_array_length(public.achievement_action('claim',jsonb_build_object('ids',jsonb_build_array(eid),'claimId','device-a'))->'claimed')<>1 then raise exception 'first claim failed';end if;
 if jsonb_array_length(public.achievement_action('claim',jsonb_build_object('ids',jsonb_build_array(eid),'claimId','device-b'))->'claimed')<>0 then raise exception 'second device popup repeated';end if;
 perform public.achievement_action('ack',jsonb_build_object('ids',jsonb_build_array(eid)));
end$$;
reset role;
rollback;
