"""Only the isolated --network none tagbible-resolution-test container is used."""
import concurrent.futures,json,subprocess,time
DB='tagbible-resolution-test'
def sql(text,check=True):
 r=subprocess.run(['docker','exec','-i',DB,'psql','-qAt','-U','postgres','-v','ON_ERROR_STOP=1'],input=text,text=True,capture_output=True)
 if check and r.returncode:raise AssertionError(r.stderr)
 return r
A='00000000-0000-0000-0000-000000000004';B='00000000-0000-0000-0000-000000000005';proof='d'*64
payload={'actor':A,'other':B,'proof_hash':proof}
sql("insert into public.personal_states(user_id,revision,payload) values('"+A+"',1,'{\"schemaVersion\":1,\"records\":{}}');")
ticket=sql("set request.jwt.claim.role='service_role';select public.account_resolution_service('preview','"+json.dumps(payload)+"')->>'id';").stdout.strip()
payload={'id':ticket,'actor':A,'proof_hash':proof,'keep':A,'discard':B,'confirm':True}
cleanup="set application_name='resolution-cleanup-test';begin;set local request.jwt.claim.role='service_role';select public.account_resolution_service('prepare','"+json.dumps(payload)+"');select pg_sleep(2);commit;"
with concurrent.futures.ThreadPoolExecutor(max_workers=2) as pool:
 first=pool.submit(sql,cleanup)
 for _ in range(50):
  ready=sql("select exists(select 1 from pg_stat_activity where application_name='resolution-cleanup-test' and wait_event='PgSleep');").stdout.strip()
  if ready=='t':break
  time.sleep(.05)
 else:raise AssertionError('cleanup never reached barrier')
 late=pool.submit(sql,"set role authenticated;set request.jwt.claim.role='authenticated';set request.jwt.claim.sub='"+B+"';select public.save_personal_state(0,'{\"schemaVersion\":1,\"records\":{}}');",False)
 first.result();result=late.result()
 assert result.returncode and 'Account retired' in result.stderr,result.stderr
assert sql("select count(*) from public.personal_states where user_id='"+B+"';").stdout.strip()=='0'
assert sql("select count(*) from public.personal_states where user_id='"+A+"';").stdout.strip()=='1'
print('PASS concurrent retirement: pre-commit stale JWT write waits, then rejects without recreating discarded state; keeper remains')
