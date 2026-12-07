(function(r,f){const api=f(typeof module==='object'&&module.exports?require('./config'):r.TagBibleAchievementConfig);if(typeof module==='object'&&module.exports)module.exports=api;else r.TagBibleAchievementsCore=api})(typeof globalThis!=='undefined'?globalThis:this,cfg=>{
'use strict';
cfg=cfg||{halos:[],timeZone:'Asia/Taipei'};
function day(date){if(typeof date!=='string'||!/^\d{4}-\d{2}-\d{2}$/.test(date))return null;const ms=Date.parse(date+'T00:00:00Z');return Number.isFinite(ms)&&new Date(ms).toISOString().slice(0,10)===date?ms/86400000:null}
const date=n=>new Date(n*86400000).toISOString().slice(0,10);
function taipei(value=new Date()){const p=Object.fromEntries(new Intl.DateTimeFormat('en-US',{timeZone:cfg.timeZone,year:'numeric',month:'2-digit',day:'2-digit'}).formatToParts(value).map(x=>[x.type,x.value]));return p.year+'-'+p.month+'-'+p.day}
function stats(input,today=taipei()){const end=day(today),days=[...new Set((input||[]).map(day).filter(n=>n!==null&&n<=end))].sort((a,b)=>a-b),set=new Set(days);let longest=0,run=0;for(let i=0;i<days.length;i++){run=i&&days[i]===days[i-1]+1?run+1:1;longest=Math.max(longest,run)}const last=days.at(-1);let streak=0;run=0;for(let i=0;i<days.length;i++){run=i&&days[i]===days[i-1]+1?run+1:1;if(days[i]>=end-3)streak=Math.max(streak,run)}const level=cfg.halos.filter(h=>h.days<=streak).at(-1)?.level||0;return {total:days.length,streak,longest,level,last:last===undefined?null:date(last),next:cfg.halos.find(h=>h.days>streak)||null,remaining:cfg.halos.find(h=>h.days>streak)?.days-streak||0}}
function week(value=taipei()){const n=day(value);return date(n-new Date(n*86400000).getUTCDay())}
return {day,date,taipei,stats,week,config:cfg};
});
