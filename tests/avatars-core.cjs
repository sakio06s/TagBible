const assert=require('node:assert/strict'),a=require('../avatars/catalog');
const expected=[['🌿','sprig'],['🌻','sunflower'],['🐻','bear'],['🐱','cat'],['🦊','fox'],['🌸','blossom'],['🐼','panda'],['🍀','clover'],['🐰','rabbit'],['🐶','dog'],['🐨','koala'],['🐯','tiger'],['🦁','lion'],['🐧','penguin'],['🦉','owl'],['🦋','butterfly'],['🌷','tulip'],['🌞','sunrise'],['🐸','frog'],['🐢','turtle'],['🐬','dolphin'],['🐳','whale'],['🦄','unicorn'],['🐝','bee'],['🐞','ladybug'],['🦜','bird'],['🌵','cactus'],['🌈','rainbow'],['⭐','star'],['🍎','apple']];
const extra=[['🦌','deer'],['🐿','squirrel'],['🦔','hedgehog'],['🕊','dove'],['🐑','lamb'],['🦦','otter'],['🏔','mountains'],['🌙','moon'],['📖','bible'],['🫒','olive-branch'],['🍓','strawberry'],['🪐','planet']];assert.deepEqual(a.items.slice(0,30).map(x=>[x.key,x.id]),expected);assert.deepEqual(a.items.slice(30).map(x=>[x.key,x.id]),extra);assert.equal(new Set(a.items.map(x=>x.id)).size,42);expected.push(...extra);
for(const [key,id]of expected){assert.equal(a.lookup(key).id,id);assert.equal(a.lookup(key+'\ufe0f').id,id);assert(a.content(key).includes('data-avatar-art="'+id+'"'));assert(!a.content(key).includes('>'+key+'<'));const [x,y,w,h]=a.lookup(key).box;const asset=a.atlases[a.lookup(key).atlas||'original'];assert(x>=0&&y>=0&&x+w<=asset.width&&y+h<=asset.height);assert(a.content(key).includes(asset.src));assert([...key].length<=32)}
const photo='data:image/png;base64,test';assert(a.content('🐳',photo).includes('src="'+photo+'"'));assert(!a.content('🐳',photo).includes('avatar-art'));assert.equal(a.lookup('unknown'),null);assert(a.content('unknown').includes('avatar-unknown'));assert(!a.content('unknown').includes('sprig'));assert(a.content('🌿','x" onerror="bad').includes('&quot;'));
console.log('PASS avatar mapping: 30 historical keys unchanged plus 12 distinct new avatars; variation selectors and per-atlas bounds, photos and unknown-value safety');

const fs=require('node:fs'),path=require('node:path'),crypto=require('node:crypto');
const source=fs.readFileSync(path.join(__dirname,'../assets/avatars/shane-sheet-v2.jpeg'));
assert.equal(crypto.createHash('sha256').update(source).digest('hex'),'6302995f48367908723575c8805e7ec386c18dabcaf5b6c95ada89a569aff0d2','the supplied JPEG remains byte-for-byte unchanged');
assert.equal(a.atlases.original.width,1122);assert.equal(a.atlases.original.height,1402);
assert.equal(new Set(a.items.map(x=>x.box.join(','))).size,42);
const columns=[128,302,475,648,820,994],rows=[151,335,518,702,886,1071,1259];
a.items.forEach((item,i)=>assert.deepEqual(item.box,[columns[i%6]-79,rows[Math.floor(i/6)]-79,158,158]));
console.log('PASS original JPEG digest, all 42 grid positions and complete single-atlas mapping');

const transparent=fs.readFileSync(path.join(__dirname,'../assets/avatars/shane-sheet-v3.png'));assert.equal(transparent[25],6,'RGBA atlas');assert.equal(transparent.readUInt32BE(16),1122);assert.equal(transparent.readUInt32BE(20),1402);assert.equal(a.atlases.original.src,'/assets/avatars/shane-sheet-v3.png');
