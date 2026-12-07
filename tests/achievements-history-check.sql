do $$begin
 if (select hash from public.ach_source_hash_fixture) is distinct from (select md5(string_agg(row_to_json(s)::text,',' order by user_id)) from public.personal_states s) then raise exception 'migration changed original state';end if;
 if (tagbible_ach.stats('00000000-0000-0000-0000-000000000001')->>'total')::int<>40 then raise exception 'historical personal total wrong';end if;
 if (select count(*) from tagbible_ach.contributions where group_id='10000000-0000-0000-0000-000000000009')<>35 then raise exception 'former member group history missing';end if;
 if not exists(select 1 from tagbible_ach.personal_awards where user_id='00000000-0000-0000-0000-000000000001' and achievement_id='reading_30' and metadata->>'historical'='true') then raise exception 'historical award missing';end if;
 if not exists(select 1 from tagbible_ach.group_awards where achievement_id='group_30') then raise exception 'historical group milestone missing';end if;
 if (select count(*) from tagbible_ach.halos where user_id='00000000-0000-0000-0000-000000000001')<>10 then raise exception 'historical halo first unlocks missing';end if;
 if exists(select 1 from tagbible_ach.events) or exists(select 1 from tagbible_ach.notifications) then raise exception 'migration flooded notices';end if;
 if exists(select 1 from tagbible_ach.targets) or exists(select 1 from tagbible_ach.weeks) then raise exception 'migration invented historical weekly targets';end if;
end$$;
