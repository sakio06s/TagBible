'use strict';
const {randomBytes,createHash}=require('node:crypto');
const URL_ROOT='https://mddbzoagloktnwoszuvj.supabase.co';
const PUBLIC_KEY='sb_publishable_XjntXt30I6CC7DIES89Y8A_Db-K47qN';
const ORIGIN='https://tagbible.vercel.app',uuid=/^[a-f0-9]{8}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{4}-[a-f0-9]{12}$/i;
class Failure extends Error{constructor(status,code){super(code);this.status=status;this.code=code}}
function createHandler({fetch=global.fetch,env=process.env}={}){
 const secret=env.SUPABASE_SECRET_KEY||env.SUPABASE_SERVICE_ROLE_KEY;
 const adminHeaders=()=>({apikey:secret,...(secret?.startsWith('sb_secret_')?{}:{Authorization:'Bearer '+secret}),'Content-Type':'application/json'});
 async function upstream(path,{token=secret,method='GET',body,admin=false}={}){let r;try{r=await fetch(URL_ROOT+path,{method,headers:admin?adminHeaders():{apikey:PUBLIC_KEY,Authorization:'Bearer '+token,'Content-Type':'application/json'},...(body?{body:JSON.stringify(body)}:{}),signal:AbortSignal.timeout(10000)})}catch(_){throw new Failure(503,'service_unavailable')}let data;try{data=await r.json()}catch(_){data={}}if(!r.ok){if(!admin)throw new Failure(401,'authentication_required');const status=data.code==='40001'?409:data.code==='23514'?409:data.code==='P0001'?429:data.code==='42501'?403:data.code==='22023'?400:503;throw new Failure(status,data.code==='40001'?'preview_changed':data.code==='23514'?'protected_account':data.code==='P0001'?'rate_limited':data.code==='22023'?'proof_expired':'service_unavailable')}return data}
 const rpc=(action,data)=>upstream('/rest/v1/rpc/account_resolution_service',{method:'POST',admin:true,body:{p_action:action,p_data:data}});
 async function verified(token){if(typeof token!=='string'||token.length<1||token.length>16000)throw new Failure(401,'authentication_required');const user=await upstream('/auth/v1/user',{token});if(!uuid.test(user.id||''))throw new Failure(401,'authentication_required');return user}
 return async function handler(req,res){res.setHeader('Cache-Control','no-store');res.setHeader('Content-Type','application/json; charset=utf-8');try{
  if(!secret||!(secret.startsWith('sb_secret_')||secret.split('.').length===3))throw new Failure(503,'setup_required');
  if(req.method==='GET'){await rpc('capabilities',{});return res.status(200).json({enabled:true,version:1})}
  if(req.method!=='POST'){res.setHeader('Allow','GET, POST');throw new Failure(405,'method_not_allowed')}
  if(req.headers.origin!==ORIGIN)throw new Failure(403,'invalid_origin');
  if(!/^application\/json(?:;|$)/i.test(req.headers['content-type']||''))throw new Failure(415,'json_required');
  let body=req.body;if(typeof body==='string'){if(Buffer.byteLength(body)>32768)throw new Failure(413,'request_too_large');try{body=JSON.parse(body)}catch(_){throw new Failure(400,'invalid_request')}}
  if(!body||Array.isArray(body)||typeof body!=='object'||Buffer.byteLength(JSON.stringify(body))>32768)throw new Failure(400,'invalid_request');
  const token=/^Bearer (.+)$/.exec(req.headers.authorization||'')?.[1],user=await verified(token);
  if(body.action==='preview'){
   const other=await verified(body.otherToken);
   if(user.id===other.id)throw new Failure(400,'same_account');
   if(!user.identities?.some(i=>i.provider==='google')||!other.identities?.some(i=>i.provider==='custom:line'))throw new Failure(403,'provider_mismatch');
   const proof=randomBytes(32).toString('hex'),proof_hash=createHash('sha256').update(proof).digest('hex');
   const preview=await rpc('preview',{actor:user.id,other:other.id,proof_hash});
   return res.status(200).json({...preview,proof});
  }
  if(!['status','commit'].includes(body.action)||!uuid.test(body.id||'')||!/^[a-f0-9]{64}$/.test(body.proof||''))throw new Failure(400,'invalid_request');
  const proof_hash=createHash('sha256').update(body.proof).digest('hex'),data={id:body.id,actor:user.id,proof_hash};
  if(body.action==='status')return res.status(200).json(await rpc('status',data));
  if(body.keep!==user.id)throw new Failure(403,'keeper_required');
  if(!uuid.test(body.discard||'')||body.discard===body.keep||body.confirm!==true)throw new Failure(400,'confirmation_required');
  const receipt=await rpc('prepare',{...data,keep:user.id,discard:body.discard,confirm:true});
  if(receipt.keeper&&receipt.keeper!==user.id||receipt.keep!==user.id||receipt.discard!==body.discard)throw new Failure(403,'invalid_receipt');
  if(receipt.status==='prepared'){
   // All deletion IDs come from the service-only verified receipt. No auth schema edits.
   let deletion;try{deletion=await fetch(URL_ROOT+'/auth/v1/admin/users/'+receipt.discard,{method:'DELETE',headers:adminHeaders(),body:JSON.stringify({should_soft_delete:false}),signal:AbortSignal.timeout(10000)})}catch(_){}
   if(!deletion||!deletion.ok&&deletion.status!==404)return res.status(202).json({...receipt,retry:true});
   await rpc('finish',data);
  }
  return res.status(200).json({...receipt,status:'complete',nextProvider:user.identities?.some(i=>i.provider==='custom:line')?'google':'custom:line'});
 }catch(error){return res.status(error instanceof Failure?error.status:503).json({error:error instanceof Failure?error.code:'service_unavailable'})}}
}
module.exports={createHandler};
