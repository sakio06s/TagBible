(async function(){
'use strict';
const KEY='tagbible.resolution.flow',AUTH='tagbible.resolution.auth',status=document.getElementById('resolutionCallbackStatus');
try{const flow=JSON.parse(sessionStorage.getItem(KEY)||'null');if(!flow||flow.phase!=='verify'||Date.now()-flow.created>15*60000)throw Error();const cfg=window.EYEBIBLE_CLOUD,client=supabase.createClient(cfg.url,cfg.publishableKey,{auth:{storageKey:AUTH,storage:sessionStorage,persistSession:true,autoRefreshToken:false,detectSessionInUrl:true,flowType:'pkce'}});const {data,error}=await client.auth.getSession();if(error||!data.session?.user?.id)throw Error();flow.phase='verified';sessionStorage.setItem(KEY,JSON.stringify(flow));location.replace('/?account_resolution=return')}
catch(_){status.textContent='未能完成 LINE 驗證。請回到原本的瀏覽器重新操作；兩邊帳號與資料都未刪除。';for(const key of Object.keys(sessionStorage))if(key.startsWith(AUTH))sessionStorage.removeItem(key);sessionStorage.removeItem(KEY)}
})();
