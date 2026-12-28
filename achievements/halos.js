(function(r){
'use strict';
let serial=0;
function star(x,y,s,color){return `<path d="M${x} ${y-s} Q${x+s*.18} ${y-s*.18} ${x+s} ${y} Q${x+s*.18} ${y+s*.18} ${x} ${y+s} Q${x-s*.18} ${y+s*.18} ${x-s} ${y} Q${x-s*.18} ${y-s*.18} ${x} ${y-s}Z" fill="${color}"/>`}
function svg(h,size=39){


 const gold=h.family==='gold',D=size+(gold?10:6),C=D/2,O=D/2,id='latest-'+serial++,double=h.rings===2;
 const circle=(r,w,stroke)=>`<circle cx="${C}" cy="${C}" r="${r}" stroke-width="${w}" stroke="${stroke}" fill="none"/>`;
 let defs='',drawing='';
 if(gold){
  defs=`<linearGradient id="${id}-inner" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#935613"/><stop offset=".22" stop-color="#e7bc55"/><stop offset=".42" stop-color="#fff0b8"/><stop offset=".58" stop-color="#ba791c"/><stop offset=".8" stop-color="#e9c169"/><stop offset="1" stop-color="#8e5010"/></linearGradient><linearGradient id="${id}-middle" x1="0" y1="1" x2="1" y2="0"><stop stop-color="#ce9d46"/><stop offset=".28" stop-color="#fff9de"/><stop offset=".58" stop-color="#f3d782"/><stop offset=".78" stop-color="#bd8123"/><stop offset="1" stop-color="#fff5cb"/></linearGradient><linearGradient id="${id}-outer" x1="0" y1="0" x2="1" y2="1"><stop stop-color="#72400d"/><stop offset=".22" stop-color="#c28b36"/><stop offset=".43" stop-color="#fff0b4"/><stop offset=".61" stop-color="#a36718"/><stop offset=".83" stop-color="#edca78"/><stop offset="1" stop-color="#78430c"/></linearGradient>`;
  // Total radial span: 2.2 + .35 + .95 + .35 + 1.15 = 5px.
  drawing=circle(O-3.9,2.2,`url(#${id}-inner)`)+circle(O-1.975,.95,`url(#${id}-middle)`)+circle(O-.575,1.15,`url(#${id}-outer)`);
 }else if(h.level<7){
  const double=h.rings===2;
  drawing=double?circle(O-.4,.8,h.accent)+circle(O-2.1,1.8,h.color):circle(O-1,2,h.color);
 }else{  defs=`<linearGradient id="${id}" x1="0" y1="0" x2="1" y2="1"><stop stop-color="${h.color}"/><stop offset=".4" stop-color="${h.color}"/><stop offset=".6" stop-color="${h.accent}"/><stop offset="1" stop-color="${h.accent}"/></linearGradient>`;
  drawing=double?circle(O-.4,.8,`url(#${id})`)+circle(O-2.1,1.8,`url(#${id})`):circle(O-1,2,`url(#${id})`);
 }
 const angles=h.stars===3?[-45,75,195]:h.stars===2?[-45,135]:h.stars===1?[-45]:[];
 for(const angle of angles){const t=angle*Math.PI/180,r=O,s=gold?4.1:h.stars===2?3.8:3.5,x=C+r*Math.cos(t),y=C+r*Math.sin(t),edge=gold?'#945b16':h.family==='pinkcyan'?'#d51b7c':'#7038b2';drawing+=star(x,y,s,gold?'#fff7d6':'#fff').replace('/>',` class="bright-star" style="--spark-color:${h.accent}" stroke="${edge}" stroke-width=".65" paint-order="stroke fill"/>`)}
 const inset=gold?5:3;
 return `<svg class="ach-ring" viewBox="0 0 ${D} ${D}" width="${D}" height="${D}" style="top:-${inset}px;left:-${inset}px" aria-hidden="true" focusable="false"><defs>${defs}</defs>${drawing}</svg>`;
}

const observed=new WeakSet();
const resize=typeof ResizeObserver==='function'?new ResizeObserver(entries=>{for(const {target}of entries)paint(target)}):null;
function paint(node){
 const h=r.TagBibleAchievementConfig.halos.find(h=>h.level===Number(node.dataset.achLevel));
 const size=node.offsetWidth;
 if(!h||!size){if(!h){node.querySelector(':scope > .ach-ring')?.remove();node.classList.remove('ach-aura');delete node.dataset.achRing;}return}
 const key=h.level+':'+size;
 if(node.dataset.achRing!==key||!node.querySelector(':scope > .ach-ring')){
  node.querySelector(':scope > .ach-ring')?.remove();node.insertAdjacentHTML('beforeend',svg(h,size));node.dataset.achRing=key;
 }
 node.style.setProperty('--ach-inset',h.family==='gold'?'-5px':'-3px');
 // Small header/feed avatars and settings never receive the diffuse aura.
 const aura=!!node.closest('#members')||(!node.closest('#profile,#feed,#groupHistory,.head')&&size>=46);
 node.classList.toggle('ach-aura',aura);
 if(!observed.has(node)){observed.add(node);resize?.observe(node)}
}
r.TagBibleHalo={svg,paint};
})(typeof globalThis!=='undefined'?globalThis:this);
