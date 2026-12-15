do $$declare u uuid;begin
 if exists(select 1 from tagbible_ach.personal_awards where achievement_id='steady_21') then raise exception 'legacy awards not recalled';end if;
 if (select count(*) from tagbible_ach.rule_resets where achievement_id='steady_21')<>4 then raise exception 'missing private backups';end if;
 if exists(select 1 from tagbible_ach.events where data->>'achievementId'='steady_21') then raise exception 'legacy notification events remain';end if;
 if not exists(select 1 from tagbible_ach.personal_awards where achievement_id='reading_1') then raise exception 'other medal lost';end if;
 if (select sum(jsonb_array_length(events)) from tagbible_ach.rule_resets)<>4 or (select sum(jsonb_array_length(notifications)) from tagbible_ach.rule_resets)<>4 then raise exception 'event/notification backups incomplete';end if;
 for u in select user_id from tagbible_ach.rule_resets loop
  update tagbible_ach.readings set personal=true where user_id=u;
  perform tagbible_ach.recompute_user(u);
 end loop;
 if exists(select 1 from tagbible_ach.personal_awards where achievement_id='steady_21') then raise exception 'passive sync restored old award';end if;
 if tagbible_ach.steady_days('00000000-0000-0000-0000-000000000001')<>44 then raise exception '44-day progress lost';end if;
 if tagbible_ach.steady_days('00000000-0000-0000-0000-000000000002')<>45 then raise exception '45-day progress lost';end if;
 if tagbible_ach.steady_days('00000000-0000-0000-0000-000000000004')<>1 then raise exception 'nonconsecutive days counted';end if;
end$$;
-- A repair of a recent missing date must count, even when it does not extend max(day).
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000003',tagbible_ach.today()-1,true);
select tagbible_ach.recompute_user('00000000-0000-0000-0000-000000000003');
do $$begin if not exists(select 1 from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000003' and achievement_id='steady_21') then raise exception 'valid 45-day repair not awarded';end if;end$$;
-- Future dates cannot create a qualifying 45-day chain before the server day advances.
insert into tagbible_ach.readings(user_id,day,personal) values('00000000-0000-0000-0000-000000000001',tagbible_ach.today()+1,true);
select tagbible_ach.recompute_user('00000000-0000-0000-0000-000000000001');
do $$begin if exists(select 1 from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000001' and achievement_id='steady_21') then raise exception 'future reading counted';end if;end$$;
delete from tagbible_ach.readings where day>tagbible_ach.today();
create or replace function tagbible_ach.today() returns date language sql stable as $$select '2027-04-16'::date$$;
insert into tagbible_ach.readings(user_id,day,personal) select ('00000000-0000-0000-0000-'||lpad(u::text,12,'0'))::uuid,tagbible_ach.today(),true from generate_series(1,2)u;
select tagbible_ach.recompute_user(('00000000-0000-0000-0000-'||lpad(u::text,12,'0'))::uuid) from generate_series(1,2)u;
select tagbible_ach.recompute_user(('00000000-0000-0000-0000-'||lpad(u::text,12,'0'))::uuid) from generate_series(1,2)u;
do $$begin
 if (select count(*) from tagbible_ach.personal_awards where achievement_id='steady_21')<>3 then raise exception '45-day re-award incorrect';end if;
 if (select count(*) from tagbible_ach.events where data->>'achievementId'='steady_21')<>3 then raise exception 'new notifications missing/duplicated';end if;
 if (select count(*) from tagbible_ach.notifications n join tagbible_ach.events e on e.id=n.event_id where e.data->>'achievementId'='steady_21')<>3 then raise exception 'new notification delivery incorrect';end if;
end$$;
set role authenticated;
do $$begin
 begin perform tagbible_ach.steady_days('00000000-0000-0000-0000-000000000001');raise exception 'private helper exposed';exception when insufficient_privilege then null;end;
 begin perform * from tagbible_ach.rule_resets;raise exception 'backup exposed';exception when insufficient_privilege then null;end;
end$$;
reset role;
