begin;
insert into public.eyebible_groups(id,name,owner_id) values('10000000-0000-0000-0000-000000000006','Milestones','00000000-0000-0000-0000-000000000001');
insert into tagbible_ach.contributions(group_id,user_id,day) select '10000000-0000-0000-0000-000000000006','00000000-0000-0000-0000-000000000003',tagbible_ach.today()-i from generate_series(0,3649)i;
insert into tagbible_ach.weeks(group_id,week,target_participants,target,completed,achieved_at,finalized_at)
select '10000000-0000-0000-0000-000000000006',tagbible_ach.week(tagbible_ach.today())-14-i*7,1,3,3,((tagbible_ach.week(tagbible_ach.today())-14-i*7+6)::timestamp at time zone 'Asia/Taipei'),((tagbible_ach.week(tagbible_ach.today())-14-i*7+9)::timestamp at time zone 'Asia/Taipei') from generate_series(0,51)i;
insert into tagbible_ach.participation(user_id,week,group_id,qualifying,achieved_at)
select '00000000-0000-0000-0000-000000000003',week,group_id,1,finalized_at from tagbible_ach.weeks where group_id='10000000-0000-0000-0000-000000000006';
do $$begin
 perform tagbible_ach.recompute_group('10000000-0000-0000-0000-000000000006');
 perform tagbible_ach.recompute_user('00000000-0000-0000-0000-000000000003');
 if (select count(*) from tagbible_ach.group_awards where group_id='10000000-0000-0000-0000-000000000006')<>14 then raise exception '3650 / 52-week group milestones wrong';end if;
 if (select count(*) from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000003' and achievement_id like 'member_weekly_%')<>7 then raise exception '52-week personal participation milestones wrong';end if;
end$$;
insert into tagbible_ach.readings(user_id,day,personal) select '00000000-0000-0000-0000-000000000004',d::date,true from generate_series('2024-02-01'::date,'2024-02-29'::date,interval '1 day')d;
do $$begin
 perform tagbible_ach.recompute_user('00000000-0000-0000-0000-000000000004',true);
 if not exists(select 1 from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000004' and achievement_id='full_month') then raise exception 'leap calendar month missing';end if;
end$$;
insert into tagbible_ach.readings(user_id,day,personal) select '00000000-0000-0000-0000-000000000005',tagbible_ach.today()-i,true from generate_series(0,29)i where i%3<>0;
do $$begin
 perform tagbible_ach.recompute_user('00000000-0000-0000-0000-000000000005',true);
 if exists(select 1 from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000005' and achievement_id='steady_21') then raise exception '20 of 30 incorrectly qualifies';end if;
 insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000005',tagbible_ach.today(),true);
 perform tagbible_ach.recompute_user('00000000-0000-0000-0000-000000000005',true);
 if exists(select 1 from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000005' and achievement_id='steady_21') then raise exception '21 of 30 still qualifies under new rule';end if;
end$$;
rollback;
