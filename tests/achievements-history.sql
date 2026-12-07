-- Run before installing achievement triggers, in disposable fixture only.
insert into public.personal_states(user_id,revision,payload)
select '00000000-0000-0000-0000-000000000001',1,jsonb_build_object('schemaVersion',1,'records',jsonb_object_agg('["checkins","'||d::date||'"]',true)||'{"[\"setting\",\"name\"]":"保留名稱","[\"note\",\"private\"]":{"text":"私人舊筆記","private":true},"[\"fullMarks\",\"2026-11-01\",\"1\"]":"yellow"}')
from generate_series((now() at time zone 'Asia/Taipei')::date-39,(now() at time zone 'Asia/Taipei')::date,interval '1 day')d;
insert into public.eyebible_groups(id,name,owner_id) values('10000000-0000-0000-0000-000000000009','Historical group','00000000-0000-0000-0000-000000000003');
-- Original group completions prove attribution even after members have left.
insert into public.eyebible_completions select '10000000-0000-0000-0000-000000000009','00000000-0000-0000-0000-000000000002',(now() at time zone 'Asia/Taipei')::date-i from generate_series(0,34)i;
create table public.ach_source_hash_fixture as select md5(string_agg(row_to_json(s)::text,',' order by user_id)) hash from public.personal_states s;
