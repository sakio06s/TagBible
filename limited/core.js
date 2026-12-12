(function(r,f){const c=f();if(typeof module==='object'&&module.exports)module.exports=c;else r.TagBibleLimitedCore=c})(typeof globalThis!=='undefined'?globalThis:this,()=>{
'use strict';
function phase(a,now=Date.now()){const n=Number(now);if(!Number.isFinite(n))return 'upcoming';return n<Date.parse(a.start_at)?'upcoming':n>=Date.parse(a.close_at)?'ended':'active'}
function theme(preference,systemDark){return preference==='system'?(systemDark?'dark':'light'):preference==='dark'?'dark':'light'}
// Reference rule for tests and explanation only. Actual awards use the server ledger.
function eligible(a,day,received){const t=Date.parse(received),w=a.weekly_cutoff.find(w=>day>=w.start_date&&day<=w.end_date);if(!w||!Number.isFinite(t)||t<Date.parse(a.start_at)||t>=Date.parse(a.close_at)||t>=Date.parse(w.close_at))return false;const local=new Date(t+8*3600000).toISOString().slice(0,10),age=(Date.parse(local)-Date.parse(day))/86400000;return age>=0&&age<=2}
return {phase,theme,eligible};
});
