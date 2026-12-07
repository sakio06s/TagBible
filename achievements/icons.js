(function(r,f){const a=f();if(typeof module==='object'&&module.exports)module.exports=a;else r.TagBibleAchievementIcons=a})(typeof globalThis!=='undefined'?globalThis:this,()=>{
'use strict';
// Each motif has its own geometry; all fills use the medal's palette.
const motifs={
seed:'<path d="M29 49C9 36 23 19 44 22c8 21 2 35-15 27Z"/><path d="m25 45 14-17"/>',
sprout:'<path d="M32 52V32M31 38C9 40 14 20 17 19c15-1 19 8 14 19Zm1-6c-2-17 12-21 21-18-1 13-7 20-21 18Z"/>',
book:'<path d="M9 18q14-5 23 3 9-8 23-3v32q-14-4-23 3-9-7-23-3Zm23 3v32M16 27l9 2m-9 6 9 2m14-8 9-2m-9 10 9-2"/>',
roots:'<path d="M32 12v23m0-9L20 16m12 7 12-9M12 35h40M32 35l-9 9-7 9m16-18 9 9 8 8m-26-8-8-1m26 0 10-3M32 35v20"/>',
stream:'<path d="M9 47q12-10 23-1t23-1M10 55q12-10 23-1t22-1M22 39V23M11 25l11-15 11 15Z M43 40V20m-9 4 9-13 10 13Z"/>',
tree:'<path d="M32 55V33m0 11L20 32m12 7 12-13M17 39C3 32 12 17 21 18c2-14 24-14 25 0 15 2 14 21 2 23Z"/>',
sunrise:'<path d="M7 46h50M12 51h40M17 42a15 15 0 0 1 30 0M32 8v9M8 20l7 7m34-7-7 7M3 36h9m40 0h9"/>',
leaves:'<path d="M18 54 43 13M25 44C5 45 7 30 12 27c15 0 17 6 13 17Zm8-13C16 31 17 17 22 15c13 0 16 6 11 16Zm-6 12c2-18 16-20 24-14-2 13-11 16-24 14Zm10-17c2-17 14-17 20-10-3 10-10 13-20 10Z"/>',
path:'<path d="M12 55q42-14 16-28T41 9M17 49l10-3M31 38l7-6"/><ellipse cx="19" cy="22" rx="4" ry="7" transform="rotate(-25 19 22)"/><ellipse cx="47" cy="43" rx="4" ry="7" transform="rotate(25 47 43)"/>',
seasons:'<path d="M32 10v44M10 32h44M16 19q10-13 10 7-12 1-10-7ZM38 14l9 2 3 9-10-1ZM15 40l8-3 5 10-8 6ZM44 38v15m-7-7h14m-13-5 11 10m0-10-11 10"/>',
fruit:'<path d="M32 22q-17-14-23 5c-5 15 9 31 23 24 14 7 28-9 23-24-6-19-23-5-23-5Zm0 0q-1-13 9-16M34 16q7-15 20-7-5 13-20 7Z"/>',
annual:'<path d="m11 23 9 4 12-16 12 16 9-4-5 26H16ZM17 54h30M32 27l3 6 7 1-5 5 1 7-6-3-6 3 1-7-5-5 7-1Z"/><path d="m7 9 3 3m44-3-3 3M4 43l5-1m51 1-5-1"/>',
gem:'<path d="m13 19 12-8h15l12 8 7 13-27 26L5 32Zm-8 13h54M25 11l-9 21 16 26 16-26-8-21M16 32h32"/>',
hands:'<path d="m5 36 15-13 11 5 13-5 15 13-17 18-10-3-9 3Zm17 2 8-9 12 5-9 8 8 5m-19-9 10 13M10 30l12 16m32-16L42 46"/>',
heartbook:'<path d="M8 27q14-5 24 3 10-8 24-3v27q-14-5-24 3-10-8-24-3Zm24 3v27M32 22C5 8 27-5 32 9 37-5 59 8 32 22Z"/>',
lantern:'<path d="M22 13v-2a10 10 0 0 1 20 0v2M16 18h32l-4 30H20Zm5 36h22M25 18l-3 30m17-30 3 30M32 23c-13 14-9 20 0 20s13-6 0-20Z"/>',
bridge:'<path d="M6 52V27m52 25V27M6 34q26-39 52 0M6 44q26-27 52 0M14 26v22m12-31v26m12-26v26m12-17v22M3 52h58"/>',
renewal:'<path d="M12 30A21 21 0 0 1 48 16l6 7m0-13v13H41M53 36A21 21 0 0 1 17 50l-6-7m0 13V43h13M32 44V30m0 6c-14 1-14-12-11-13 9 0 12 4 11 13Zm0-6c-1-11 8-14 14-10-1 8-5 11-14 10Z"/>',
calendar:'<path d="M10 14h44v42H10Zm0 11h44M21 8v13M43 8v13M20 34h6m12 0h6m-24 9h6m9 0 4 4 9-10"/>',
compass:'<circle cx="32" cy="33" r="22"/><path d="m40 15-3 23-20 11 9-23ZM26 26l11 12M32 5v6m0 44v6M4 33h6m44 0h6"/>',
pair:'<circle cx="21" cy="19" r="7"/><circle cx="44" cy="19" r="7"/><path d="M8 49V38q13-15 26 0v11m-4-11q14-15 26 0v11M21 39v17m23-17v17M27 37l11 5"/>',
linked:'<path d="M28 21 16 33a10 10 0 0 0 14 14l11-11M36 43l12-12a10 10 0 0 0-14-14L23 28M23 41l18-18M8 14l8 6m40 30-8-6M9 54l6-9m40-36-6 9"/>',
shelter:'<path d="M5 29 32 7l27 22M13 26v30h38V26M23 40v16m18-16v16"/><circle cx="23" cy="33" r="4"/><circle cx="41" cy="33" r="4"/><path d="m27 43 5 4 5-4"/>',
grove:'<path d="M18 54V37M46 54V37M32 55V26M7 37l11-20 11 20Zm28 0 11-20 11 20ZM18 29 32 7l14 22ZM7 57h50"/>',
wreath:'<path d="M27 56C-4 42 10 12 19 8M37 56C68 42 54 12 45 8M13 21 4 16m10 17L3 30m16 14-11 3m43-26 9-5m-10 17 11-3m-16 14 11 3M22 57h20M32 15l4 8 9 1-7 7 2 9-8-4-8 4 2-9-7-7 9-1Z"/>',
dove:'<path d="M11 45q19 4 25-13C11 36 8 18 9 11q17 9 24 13 4-16 14-15 10 3 5 14l9 3-12 7q-4 22-38 12ZM13 48l-5 9m7-4 6 3M46 17h1"/>',
crown:'<path d="m8 20 12 9L32 9l12 20 12-9-6 30H14Zm8 37h32M18 42h28M32 28v14m-7-7h14"/><circle cx="8" cy="17" r="3"/><circle cx="56" cy="17" r="3"/>'};
function svg(b){const group=['group','groupWeekly'].includes(b.kind),gold=b.threshold>=100||b.threshold>=30&&['member','groupWeekly'].includes(b.kind),color=group?'#258bc3':gold?'#dba832':'#52a174',accent=gold?'#fff2ad':'#c7f4de';const frame=group?'<path d="M32 3 57 17v29L32 61 7 46V17Z"/>':'<circle cx="32" cy="32" r="29"/>';
return `<svg class="achievement-medal" viewBox="0 0 64 64" role="img" aria-label="${b.name}" xmlns="http://www.w3.org/2000/svg"><g fill="${color}" stroke="${accent}" stroke-width="1.4">${frame}</g><circle cx="32" cy="32" r="25" fill="#fff9e8" stroke="${color}" stroke-width="1.5"/><path d="M13 20Q32 0 51 20" fill="none" stroke="#fff" stroke-opacity=".7" stroke-width="2"/><g transform="translate(7 7) scale(.78)" fill="${color}" fill-opacity=".16" stroke="${gold?'#876015':'#286e57'}" stroke-width="2.3" stroke-linecap="round" stroke-linejoin="round">${motifs[b.motif]||motifs.seed}</g>${gold?'<path d="m9 12 2-4 2 4 4 2-4 2-2 4-2-4-4-2Zm43 39 1-3 2 3 3 1-3 2-2 3-1-3-3-2Z" fill="#fff4b0"/>':''}</svg>`}
return {svg,motifs};
});
