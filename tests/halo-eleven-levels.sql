begin;
do $$declare n integer;u uuid:='00000000-0000-0000-0000-000000000002';begin
 if (select count(*) from tagbible_ach.config where definition->>'kind'='halo')<>11 then raise exception 'missing stage';end if;
 if not exists(select 1 from tagbible_ach.halos where user_id='00000000-0000-0000-0000-000000000003' and level=10 and first_at='2020-01-01T00:00:00Z') then raise exception 'old unlock overwritten';end if;
 if (select jsonb_array_length(definition->'halos') from tagbible_ach.config where id='_halos_before_11_v1')<>10 then raise exception 'original config backup lost on rerun';end if;
 if (select array_agg((definition->>'days')::int order by (definition->>'level')::int) from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'level')::int>=7)<>array[21,24,27,30,33] then raise exception 'stage days wrong';end if;
 if (select array_agg((definition->>'rings')::int order by (definition->>'level')::int) from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'level')::int>=7)<>array[1,2,1,2,3] then raise exception 'ring counts wrong';end if;
 if (select array_agg((definition->>'stars')::int order by (definition->>'level')::int) from tagbible_ach.config where definition->>'kind'='halo' and (definition->>'level')::int>=7)<>array[0,1,1,2,3] then raise exception 'star counts wrong';end if;
 for n in 20..35 loop
  delete from tagbible_ach.readings where user_id=u;
  insert into tagbible_ach.readings(user_id,day,personal) select u,tagbible_ach.today()-i,true from generate_series(0,n-1)i;
  if (tagbible_ach.stats(u)->>'level')::int<>least(11,n/3) or tagbible_ach.halo(u)<>least(11,n/3) then raise exception 'server halo mismatch at %',n;end if;
  perform tagbible_ach.recompute_user(u);
 end loop;
 if not exists(select 1 from tagbible_ach.halos where user_id=u and level=11) then raise exception 'new level constraint still capped at ten';end if;
end$$;
rollback;
