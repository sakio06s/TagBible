begin;
do $$declare n integer;u uuid:='00000000-0000-0000-0000-000000000003';expected integer;notice_count integer;begin
 foreach n in array array[0,2,3,5,6,8,9,11,12,14,15,17,18,20,21,23,24,26,27,29,30,31,32,33,34,365] loop
  delete from tagbible_ach.readings where user_id=u;
  insert into tagbible_ach.readings(user_id,day,personal) select u,tagbible_ach.today()-i,true from generate_series(0,n-1)i;
  expected:=least(11,n/3);
  if (tagbible_ach.stats(u)->>'level')::integer<>expected or tagbible_ach.halo(u)<>expected then raise exception 'halo boundary mismatch at %',n;end if;
 end loop;
 -- The last old run can still be repaired through today/yesterday/day-before.
 delete from tagbible_ach.readings where user_id=u;
 insert into tagbible_ach.readings(user_id,day,personal) select u,tagbible_ach.today()-i-3,true from generate_series(0,364)i;
 if tagbible_ach.halo(u)<>11 then raise exception 'repair grace lost halo';end if;
 -- A new today checkin must not prematurely erase the repairable old run.
 insert into tagbible_ach.readings(user_id,day,personal) values(u,tagbible_ach.today(),true);
 if tagbible_ach.halo(u)<>11 then raise exception 'repairable gap reset halo';end if;
 perform tagbible_ach.recompute_user(u);select count(*) into notice_count from tagbible_ach.events where user_id=u;
 update tagbible_ach.readings set personal=false where user_id=u;perform tagbible_ach.recompute_user(u);
 update tagbible_ach.readings set personal=true where user_id=u;perform tagbible_ach.recompute_user(u);
 if (select count(*) from tagbible_ach.events where user_id=u)<>notice_count then raise exception 're-earned halo replayed popup';end if;
end$$;
rollback;
