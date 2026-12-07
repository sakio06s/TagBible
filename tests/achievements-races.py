"""Disposable Docker fixture only; concurrent claim and snapshot writers."""
import subprocess,concurrent.futures,json
C='tagbible-resolution-test'
def sql(s):
 r=subprocess.run(['docker','exec','-i',C,'psql','-U','postgres','-At','-v','ON_ERROR_STOP=1'],input=s,text=True,capture_output=True)
 if r.returncode:raise RuntimeError(r.stderr)
 return r.stdout.strip()
A='00000000-0000-0000-0000-000000000005'
setup=f"""begin;select tagbible_ach.emit('race-fixture','badge','{A}',null,'{{"achievementId":"reading_1"}}');commit;"""
sql(setup)
eid=sql("select id from tagbible_ach.events where event_key='race-fixture'")
def claim(i):
 s=f"""begin;set local role authenticated;set local request.jwt.claim.sub='{A}';set local request.jwt.claim.role='authenticated';select public.achievement_action('claim','{{"ids":["{eid}"]}}');commit;"""
 return [json.loads(x) for x in sql(s).splitlines() if x.startswith('{')][0]
try:
 with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:r=list(pool.map(claim,range(2)))
 assert sorted(len(x['claimed']) for x in r)==[0,1],r
 assert sql(f"select count(*) from tagbible_ach.notifications where user_id='{A}' and event_id='{eid}' and popup_shown_at is not null")=='1'
 print('PASS achievements concurrency: two authenticated devices claim one popup exactly once')
finally:sql("delete from tagbible_ach.events where event_key='race-fixture'")
