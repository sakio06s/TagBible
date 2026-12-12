(function(r,f){const c=f();if(typeof module==='object'&&module.exports)module.exports=c;else r.TagBibleLimitedConfig=c})(typeof globalThis!=='undefined'?globalThis:this,()=>{
'use strict';
const activities=[{activity_id:'christmas_2026',achievement_id:'christmas_2026_10_reads',activity_name:'聖誕同行 2026',type:'limited_time',description:'12/13–12/26 累積完成 10 次讀經，獲得聖誕限定勳章。',start_at:'2026-12-13T00:00:00+08:00',end_at:'2026-12-26T23:59:59+08:00',close_at:'2026-12-27T00:00:00+08:00',timezone:'Asia/Taipei',weekly_cutoff:[{start_date:'2026-12-13',end_date:'2026-12-19',close_at:'2026-12-20T00:00:00+08:00'},{start_date:'2026-12-20',end_date:'2026-12-26',close_at:'2026-12-27T00:00:00+08:00'}],required_checkins:10,theme_identifier:'christmas-2026',award_identifier:'christmas_2026_10_reads',status:'enabled'}];
const badges=[{id:'christmas_2026_10_reads',name:'聖誕同行 2026',kind:'limited_time',activityId:'christmas_2026',threshold:10,public:true,iconSrc:'/assets/achievements/christmas-2026.png',condition:'12/13–12/26 累積完成 10 個不同經文日期的有效讀經打卡；每週六 23:59 截止，跨週補打卡不計入活動。',verse:'路加福音 2:10-11',message:'謝謝你在這個聖誕季，持續用神的話語與主同行。'}];
return {version:1,activities,badges};
});
