const assert=require('node:assert/strict'),core=require('../achievements/core'),cfg=core.config,icons=require('../achievements/icons');
const today='2026-12-07',n=core.day(today),run=k=>Array.from({length:k},(_,i)=>core.date(n-i));
for(const d of [0,2,3,5,6,8,9,11,12,14,15,17,18,20,21,23,24,26,27,29,30,31,32,33,34,365])assert.equal(core.stats(run(d),today).level,Math.min(11,Math.floor(d/3)),'level '+d);
assert.equal(core.stats(run(400),today).total,400);assert.equal(core.stats(run(400),today).next,null);
for(const gap of [1,2,3])assert.equal(core.stats(run(15).map(d=>core.date(core.day(d)-gap)),today).level,5,'grace day '+gap);
assert.equal(core.stats(run(15).map(d=>core.date(core.day(d)-4)),today).level,0,'oldest repairable date elapsed');
assert.equal(core.stats([today,...run(15).map(d=>core.date(core.day(d)-2))],today).level,5,'recent missing day can still be repaired');
assert.equal(core.day('2026-02-30'),null);assert.equal(core.day('2024-02-29')!==null,true);assert.equal(core.week('2027-01-01'),'2026-12-27');assert.equal(core.week('2026-12-06'),'2026-12-06');
assert.equal(core.stats([today,today,'2099-01-01','bad'],today).total,1);assert.equal(cfg.badges.length,41);assert.equal(cfg.badges.filter(b=>['reading','special','member'].includes(b.kind)).length,27);assert.equal(cfg.badges.find(b=>b.id==='restart_3').public,false);
assert.equal(new Set(cfg.badges.map(b=>b.id)).size,41);assert(cfg.halos.every(h=>h.weight===2),'all halo strokes stay 2px');assert.equal(new Set(icons.ids).size,41);for(const b of cfg.badges)assert(icons.svg(b).includes('data-medal-id="'+b.id+'"'),'each configured badge selects its own illustration');for(const b of cfg.badges){assert(icons.motifs[b.motif]);assert(icons.svg(b).includes('<svg'));assert(!/filter=/.test(icons.svg(b)))}
console.log('PASS achievements core: all halo boundaries, 3-day grace and repair, leap/year/week dates, unique 41 SVG medals, 27 personal badges and private restart');

assert.equal(cfg.badges.find(b=>b.id==='steady_21').threshold,45);assert.equal(cfg.badges.find(b=>b.id==='steady_21').condition,'完成連續45天每日讀經');assert.equal(core.stats(run(44),today).longest,44);assert.equal(core.stats(run(45),today).longest,45);assert.equal(core.stats(run(45).filter(d=>d!==core.date(n-2)),today).longest,42);
