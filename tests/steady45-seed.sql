-- Disposable database only; deliberately install legacy awards before the focused migration.
create or replace function tagbible_ach.today() returns date language sql stable as $$select '2027-04-15'::date$$;
delete from tagbible_ach.config where id='_steady_45_reset_v1';
insert into tagbible_ach.readings(user_id,day,personal)
select ('00000000-0000-0000-0000-'||lpad(u::text,12,'0'))::uuid,tagbible_ach.today()-i,true
from generate_series(1,4) u cross join generate_series(0,44)i
where (u=1 and i<44) or u=2 or (u=3 and i<>1) or (u=4 and i%2=0);
select tagbible_ach.award(('00000000-0000-0000-0000-'||lpad(u::text,12,'0'))::uuid,null,'steady_21',clock_timestamp()) from generate_series(1,4)u;
select tagbible_ach.award('00000000-0000-0000-0000-000000000001',null,'reading_1',clock_timestamp());
