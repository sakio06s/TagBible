-- Disposable database only. Every mutation is rolled back.
begin;
insert into public.eyebible_groups(id,name,owner_id) values('10000000-0000-0000-0000-000000000001','Together','00000000-0000-0000-0000-000000000001');
insert into public.eyebible_members(user_id,group_id,name,joined_at) values('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000001','Leader',now()-interval '500 days'),('00000000-0000-0000-0000-000000000002','10000000-0000-0000-0000-000000000001','Friend',now()-interval '500 days');
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
set local request.jwt.claim.role='authenticated';
set local role authenticated;
do $$begin begin perform tagbible_ach.stats(auth.uid());raise exception 'private function exposed';exception when insufficient_privilege then null;end;end$$;
select public.achievement_action('target','{"participants":1}');
select public.group_action('complete',jsonb_build_object('group_id','10000000-0000-0000-0000-000000000001','operation_id',gen_random_uuid(),'date',(now() at time zone 'Asia/Taipei')::date,'active',true));
select public.group_action('complete',jsonb_build_object('group_id','10000000-0000-0000-0000-000000000001','operation_id',gen_random_uuid(),'date',(now() at time zone 'Asia/Taipei')::date-1,'active',true));
select public.group_action('complete',jsonb_build_object('group_id','10000000-0000-0000-0000-000000000001','operation_id',gen_random_uuid(),'date',(now() at time zone 'Asia/Taipei')::date-2,'active',true));
do $$declare r jsonb;begin
 r:=public.achievement_action();
 if (r->'stats'->>'total')::int<>3 or (r->'stats'->>'level')::int<>1 then raise exception 'distinct completions/halo wrong: %',r;end if;
 if jsonb_array_length(r->'awards')<>2 then raise exception 'reading awards wrong';end if;
 if r->'group'->>'targetParticipants'<>'1' then raise exception 'target wrong';end if;
 perform public.achievement_action('target','{"participants":10}');
 r:=public.achievement_action();if r->'group'->>'targetParticipants'<>'1' or r->'group'->>'nextTarget'<>'10' then raise exception 'target snapshot changed';end if;
 begin perform public.achievement_action('peer','{"userId":"00000000-0000-0000-0000-000000000003"}');raise exception 'foreign peer exposed';exception when insufficient_privilege then null;end;
end$$;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000002';
do $$begin begin perform public.achievement_action('target','{"participants":100}');raise exception 'member changed goal';exception when insufficient_privilege then null;end;end$$;
reset role;
-- Seed trusted historical source records and silently recalculate; no front-end totals accepted.
do $$declare u uuid:='00000000-0000-0000-0000-000000000002';begin
 insert into tagbible_ach.readings(user_id,day,personal,historical) select u,tagbible_ach.today()-i,true,true from generate_series(0,399)i on conflict do nothing;
 perform tagbible_ach.recompute_user(u,true);
 if (tagbible_ach.stats(u)->>'total')::int<>400 then raise exception '365 incorrectly caps real total';end if;
 if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='reading_365') then raise exception '365 award absent';end if;
 if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='full_month') then raise exception 'calendar month absent';end if;
 if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='steady_21') then raise exception '45-day streak award absent';end if;
 if exists(select 1 from tagbible_ach.notifications n join tagbible_ach.events e on e.id=n.event_id where n.user_id=u and e.user_id=u) then raise exception 'historical notification flood';end if;
 insert into tagbible_ach.personal_awards values(u,'restart_3',now(),'{}') on conflict do nothing;
end$$;
set local role authenticated;
set local request.jwt.claim.sub='00000000-0000-0000-0000-000000000001';
do $$declare r jsonb;eid text;claim jsonb;begin
 r:=public.achievement_action('peer','{"userId":"00000000-0000-0000-0000-000000000002"}');
 if r::text like '%restart_3%' or r ? 'stats' or r ? 'dates' then raise exception 'private peer data exposed';end if;
 if r->'halo'->>'level'<>'10' then raise exception 'peer current halo wrong';end if;
 r:=public.achievement_action();eid:=r->'notifications'->0->>'id';
 claim:=public.achievement_action('claim',jsonb_build_object('ids',jsonb_build_array(eid)));
 if jsonb_array_length(claim->'claimed')<>1 then raise exception 'claim not accepted';end if;
 claim:=public.achievement_action('claim',jsonb_build_object('ids',jsonb_build_array(eid)));if jsonb_array_length(claim->'claimed')<>0 then raise exception 'popup claimed twice';end if;
 perform public.achievement_action('ack',jsonb_build_object('ids',jsonb_build_array(eid)));
 perform public.achievement_action('read',jsonb_build_object('ids',jsonb_build_array(eid)));
end$$;
reset role;
-- Formal weekly settlement, >100%, cancellation before settlement and contribution retention.
do $$declare g uuid:='10000000-0000-0000-0000-000000000001';u uuid:='00000000-0000-0000-0000-000000000002';w date:=tagbible_ach.week(tagbible_ach.today())-14;begin
 insert into tagbible_ach.targets values(g,w,1) on conflict do nothing;
 insert into tagbible_ach.contributions(group_id,user_id,day,credited_at) select g,u,w+i,((w+i)::timestamp at time zone 'Asia/Taipei') from generate_series(0,6)i on conflict do nothing;
 perform tagbible_ach.recompute_group(g);
 if not exists(select 1 from tagbible_ach.weeks where group_id=g and week=w and completed=7 and target=3 and finalized_at is not null and achieved_at is not null) then raise exception 'final settlement/over-target wrong';end if;
 if not exists(select 1 from tagbible_ach.participation where user_id=u and week=w) then raise exception 'participant absent';end if;
 perform tagbible_ach.recompute_group(g);if (select count(*) from tagbible_ach.participation where user_id=u and week=w)<>1 then raise exception 'duplicate participation';end if;
 perform tagbible_ach.recompute_user(u);if not exists(select 1 from tagbible_ach.personal_awards where user_id=u and achievement_id='member_weekly_1') then raise exception 'participant award absent';end if;
 delete from public.eyebible_members where user_id=u;
 if (select count(*) from tagbible_ach.contributions where group_id=g and user_id=u and active)<>7 then raise exception 'leaving erased contribution';end if;
end$$;
set local role authenticated;
do $$begin begin perform public.achievement_action('peer','{"userId":"00000000-0000-0000-0000-000000000002"}');raise exception 'former member data exposed';exception when insufficient_privilege then null;end;end$$;
reset role;
rollback;
