const assert=require('node:assert/strict');
const {createHandler}=require('../server/account-resolution');
(async()=>{let calls=0;const handler=createHandler({env:{SUPABASE_SECRET_KEY:'secret-test'},fetch:async()=>{calls++;throw Error('Must never reach Supabase')}});
for(const method of ['GET','POST','DELETE'])for(const action of ['preview','commit','finish']){let body,headers={};const res={setHeader:(k,v)=>headers[k]=v,end:v=>body=JSON.parse(v)};await handler({method,headers:{origin:'https://tagbible.vercel.app',authorization:'Bearer old-session'},body:{action,confirm:true}},res);assert.equal(res.statusCode,410);assert.equal(body.enabled,false);assert.equal(body.error,'feature_disabled');assert.equal(headers['Cache-Control'],'no-store')}
assert.equal(calls,0);console.log('PASS disabled account resolution: every action fails closed with no upstream requests or deletion')})().catch(e=>{console.error(e);process.exitCode=1});
