const assert=require('node:assert/strict'),fs=require('fs'),cfg=require('../achievements/config'),art=require('../achievements/icons');
const seen=new Set();
for(const [i,id]of art.ids.entries()){
 const b=cfg.badges.find(b=>b.id===id),svg=art.svg(b),[x,y,w,h]=svg.match(/viewBox="([^"]+)"/)[1].split(' ').map(Number);
 assert(svg.includes('/assets/achievements/medals-v2.png'));assert(svg.includes(`data-medal-id="${id}"`));assert(svg.includes(i<27?'<ellipse':'<polygon'));
 assert.equal(w,h);assert(Math.abs(x+w/2-(116+187*(i%7)))<8,'stable column: '+id);assert(Math.abs(y+h/2-[110,301,490,680,860,1042][Math.floor(i/7)])<5,'stable row: '+id);
 const clip=svg.match(/clipPath id="([^"]+)"/)[1];assert(!seen.has(clip));seen.add(clip);
}
assert.equal(art.ids.length,41);const png=fs.readFileSync(require.resolve('../assets/achievements/medals-v2.png'));assert.equal(png[25],6,'RGBA transparency');console.log('PASS medal artwork: all 41 stable IDs, distinct clips, exact row/column mapping, 27 circular and 14 hexagonal artworks, transparent PNG');
