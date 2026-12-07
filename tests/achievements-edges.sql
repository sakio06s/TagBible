begin;
-- Injectable clock only inside this rolled-back test transaction.
create or replace function tagbible_ach.today() returns date language sql stable as $$select coalesce(nullif(current_setting('test.ach_day',true),'')::date,(now() at time zone 'Asia/Taipei')::date)$$;
set local test.ach_day='2026-12-07';
insert into public.eyebible_groups(id,name,owner_id) values('10000000-0000-0000-0000-000000000002','Weekly','00000000-0000-0000-0000-000000000001');
insert into public.eyebible_members(user_id,group_id,name,joined_at) values('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000002','Leader',now()-interval '100 days');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
set local request.jwt.claim.role='authenticated';
do $$declare u uuid:=auth.uid();g uuid:='10000000-0000-0000-0000-000000000002';r jsonb;rec jsonb;before_notices integer;begin
 rec:=jsonb_build_object('["checkins","a"]',true,'["checkins","b"]',true,'["readings","a"]','{"date":"2026-12-07"}'::jsonb,'["readings","b"]','{"date":"2026-12-07"}'::jsonb);
 perform public.save_personal_state(0,jsonb_build_object('schemaVersion',1,'records',rec));
 if (tagbible_ach.stats(u)->>'total')::int<>1 then raise exception 'same-day aliases counted twice';end if;
 -- An imported old new checkin cannot bypass the original window.
 perform tagbible_ach.sync_personal(u,rec||'{"[\"checkins\",\"2020-01-01\"]":true}');
 if exists(select 1 from tagbible_ach.readings where user_id=u and day='2020-01-01') then raise exception 'expired new personal date accepted';end if;
 -- Highlight distinct dates persist after normal deletion, never count repeated operations.
 perform tagbible_ach.sync_personal(u,rec||'{"[\"fullMarks\",\"2026-12-07\",\"1\"]":"yellow"}');
 perform tagbible_ach.sync_personal(u,rec||'{"[\"fullMarks\",\"2026-12-07\",\"1\"]":"green"}');
 if (select count(*) from tagbible_ach.activity where user_id=u and kind='highlight')<>1 then raise exception 'highlight duplicates';end if;
 if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='highlight_first') then raise exception 'highlight first missing';end if;
 perform tagbible_ach.sync_personal(u,rec);
 if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='highlight_first') then raise exception 'ordinary deletion revoked permanent badge';end if;
 -- Last week's Saturday remains open through Monday, finalizes Tuesday.
 insert into tagbible_ach.targets values(g,'2026-11-29',1);
 insert into tagbible_ach.contributions(group_id,user_id,day) values(g,u,'2026-12-03'),(g,u,'2026-12-04'),(g,u,'2026-12-05');
 perform tagbible_ach.recompute_group(g);
 if not exists(select 1 from tagbible_ach.weeks where group_id=g and week='2026-11-29' and achieved_at is not null and finalized_at is null) then raise exception 'Monday grace wrong';end if;
 if exists(select 1 from tagbible_ach.participation where user_id=u) then raise exception 'provisional participation became permanent';end if;
 select count(*) into before_notices from tagbible_ach.events where event_key='week:'||g||':2026-11-29';
 update tagbible_ach.contributions set active=false where group_id=g and day='2026-12-05';perform tagbible_ach.recompute_group(g);
 if exists(select 1 from tagbible_ach.weeks where group_id=g and week='2026-11-29' and achieved_at is not null) then raise exception 'provisional canceled target stayed achieved';end if;
 update tagbible_ach.contributions set active=true where group_id=g and day='2026-12-05';perform tagbible_ach.recompute_group(g);
 if (select count(*) from tagbible_ach.events where event_key='week:'||g||':2026-11-29')<>before_notices then raise exception 'weekly popup replayed';end if;
 perform set_config('test.ach_day','2026-12-08',true);perform tagbible_ach.recompute_group(g);
 if not exists(select 1 from tagbible_ach.participation where user_id=u and week='2026-11-29') then raise exception 'Tuesday participation not finalized';end if;
 -- Backdating a changed target must not mutate the week's frozen goal.
 perform public.achievement_action('target','{"participants":10}');
 if (select target from tagbible_ach.weeks where group_id=g and week='2026-12-06')<>3 then raise exception 'changed existing target';end if;
end$$;
-- A restart following 7 missed days is private and permanent.
set local test.ach_day='2026-12-07';
do $$declare u uuid:='00000000-0000-0000-0000-000000000003';begin
 insert into tagbible_ach.readings(user_id,day,personal) values(u,'2026-11-27',true),(u,'2026-12-05',true),(u,'2026-12-06',true),(u,'2026-12-07',true);
 perform tagbible_ach.recompute_user(u);
 if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='restart_3') then raise exception '7-day restart missing';end if;
 update tagbible_ach.readings set personal=false where user_id=u;
 perform tagbible_ach.recompute_user(u);
 if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='restart_3') then raise exception 'interruption revoked badge';end if;
end$$;
-- No imported pre-join personal completion may acquire a new group's contribution.
insert into tagbible_ach.readings(user_id,day,personal,first_at) values('00000000-0000-0000-0000-000000000004','2026-12-07',true,now()-interval '1 day');
insert into public.eyebible_members(user_id,group_id,name) values('00000000-0000-0000-0000-000000000004','10000000-0000-0000-0000-000000000002','New');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000004';
insert into public.eyebible_completions values('10000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000004','2026-12-07');
do $$begin if exists(select 1 from tagbible_ach.contributions where user_id=auth.uid()) then raise exception 'pre-join completion attributed to group';end if;end$$;
-- A new member can still contribute a legitimate backfill made after joining.
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000005';
insert into public.eyebible_members(user_id,group_id,name) values('00000000-0000-0000-0000-000000000005','10000000-0000-0000-0000-000000000002','Backfill');
insert into public.eyebible_completions values('10000000-0000-0000-0000-000000000002','00000000-0000-0000-0000-000000000005','2026-12-06');
do $$begin if not exists(select 1 from tagbible_ach.contributions where user_id=auth.uid() and day='2026-12-06') then raise exception 'legitimate backfill after joining excluded';end if;end$$;
rollback;
