"""Only the named disposable Docker fixture is used; no production connection accepted."""
import subprocess,json
from concurrent.futures import ThreadPoolExecutor
C='tagbible-resolution-test';u4='00000000-0000-0000-0000-000000000004';u5='00000000-0000-0000-0000-000000000005'
def sql(s):
 r=subprocess.run(['docker','exec','-i',C,'psql','-U','postgres','-X','-A','-t','-v','ON_ERROR_STOP=1'],input=s,text=True,capture_output=True,timeout=25)
 if r.returncode:raise RuntimeError(r.stderr)
 return [x for x in r.stdout.splitlines() if x and x not in ['BEGIN','COMMIT','ROLLBACK','SET','DO'] and not x.startswith(('INSERT ','UPDATE ','DELETE '))]
cleanup=f"""delete from tagbible_ach.events where user_id in('{u4}','{u5}') and data->>'achievementId'='christmas_2026_10_reads';delete from tagbible_ach.personal_awards where user_id in('{u4}','{u5}') and achievement_id='christmas_2026_10_reads';delete from tagbible_ach.limited_checkins where user_id in('{u4}','{u5}');delete from tagbible_ach.limited_weeks where user_id in('{u4}','{u5}');delete from tagbible_ach.readings where user_id in('{u4}','{u5}') and day between '2026-12-13' and '2026-12-26';"""
try:
 sql("""create or replace function tagbible_ach.limited_now() returns timestamptz language sql volatile as $$select coalesce(nullif(current_setting('test.limited_now',true),'')::timestamptz,clock_timestamp())$$;""")
 sql('begin;'+cleanup+'commit;')
 for u in [u4,u5]:
  sql(f"""begin;do $$declare d date;begin for d in select generate_series('2026-12-13'::date,'2026-12-21'::date,interval '1 day')::date loop perform set_config('test.limited_now',d::text||'T12:00:00+08',true);insert into tagbible_ach.readings(user_id,day,personal)values('{u}',d,true);end loop;end$$;commit;""")
 # A single transaction briefly has ten, but ends with nine: no award or popup.
 sql(f"""begin;set local test.limited_now='2026-12-22T12:00:00+08';insert into tagbible_ach.readings(user_id,day,personal)values('{u4}','2026-12-22',true);update tagbible_ach.readings set personal=false where user_id='{u4}' and day='2026-12-21';commit;""")
 assert sql(f"select count(*) from tagbible_ach.personal_awards where user_id='{u4}' and achievement_id='christmas_2026_10_reads';")[-1]=='0'
 def complete(_):return sql(f"""begin;set local test.limited_now='2026-12-22T12:00:00+08';insert into tagbible_ach.readings(user_id,day,personal)values('{u5}','2026-12-22',true)on conflict(user_id,day)do update set personal=true;commit;""")
 with ThreadPoolExecutor(max_workers=2)as e:list(e.map(complete,range(2)))
 assert sql(f"select count(*) from tagbible_ach.limited_checkins where user_id='{u5}' and active;")[-1]=='10'
 assert sql(f"select count(*) from tagbible_ach.personal_awards where user_id='{u5}' and achievement_id='christmas_2026_10_reads';")[-1]=='1'
 eid=sql(f"select id from tagbible_ach.events where user_id='{u5}' and data->>'achievementId'='christmas_2026_10_reads';")[-1]
 def claim(i):return int(sql(f"""begin;set local request.jwt.claim.sub='{u5}';set local role authenticated;select jsonb_array_length(public.achievement_action('claim','{{"ids":["{eid}"],"claimId":"device-{i}"}}')->'claimed');commit;""")[-1])
 with ThreadPoolExecutor(max_workers=2)as e:counts=list(e.map(claim,range(2)))
 assert sorted(counts)==[0,1],counts
 print('PASS limited races: atomic add/cancel cannot mis-award, concurrent tenth checkin counts once, one award and one cross-device popup claim')
finally:
 sql('begin;'+cleanup+'commit;')
 sql('create or replace function tagbible_ach.limited_now() returns timestamptz language sql volatile as $$select clock_timestamp()$$;')
