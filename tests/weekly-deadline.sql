-- Isolated fixture only; all changes roll back.
begin;
create or replace function tagbible_ach.today() returns date language sql stable as $$select '2026-12-06'::date$$;
insert into public.eyebible_groups(id,name,owner_id) values('10000000-0000-0000-0000-000000000071','Deadline','00000000-0000-0000-0000-000000000001');
insert into public.eyebible_members(user_id,group_id,name,joined_at) values('00000000-0000-0000-0000-000000000001','10000000-0000-0000-0000-000000000071','Leader','2020-01-01');
insert into tagbible_ach.targets values('10000000-0000-0000-0000-000000000071','2026-11-29',1);
insert into tagbible_ach.contributions(group_id,user_id,day,credited_at) select '10000000-0000-0000-0000-000000000071','00000000-0000-0000-0000-000000000001','2026-12-03'::date+i,'2026-12-05T23:59:59+08' from generate_series(0,2)i;
-- A delayed delete must settle the on-time snapshot before changing history.
insert into public.eyebible_completions values('10000000-0000-0000-0000-000000000071','00000000-0000-0000-0000-000000000001','2026-12-05');
delete from public.eyebible_completions where group_id='10000000-0000-0000-0000-000000000071';
insert into public.eyebible_completions values('10000000-0000-0000-0000-000000000071','00000000-0000-0000-0000-000000000001','2026-12-05');
do $$declare g uuid:='10000000-0000-0000-0000-000000000071';begin
 if not exists(select 1 from tagbible_ach.weeks where group_id=g and week='2026-11-29' and completed=3 and finalized_at='2026-12-06T00:00:00+08') then raise exception 'late write changed settled total';end if;
 if not exists(select 1 from tagbible_ach.contributions where group_id=g and day='2026-12-05' and active and credited_at>='2026-12-06T00:00:00+08') then raise exception 'reactivation reused old receipt';end if;
 if not exists(select 1 from tagbible_ach.participation where group_id=g and qualifying=3) then raise exception 'on-time participation lost';end if;
 -- Idempotent repeats retain their actual receipt timestamp.
end$$;
rollback;
