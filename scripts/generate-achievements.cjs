// Generate SQL seed from the same configuration used for rendering/previews.
const fs=require('fs'),path=require('path'),root=path.join(__dirname,'..'),c=require('../achievements/config');
const entries=[...c.badges,...c.halos.map(h=>({...h,id:'halo_'+h.level,kind:'halo'})),{id:'_rules',weeklyMultiplier:c.weeklyMultiplier}];
const seed='insert into tagbible_ach.config(id,definition) values\n'+entries.map(x=>`('${x.id}','${JSON.stringify(x).replaceAll("'","''")}'::jsonb)`).join(',\n')+'\non conflict(id) do update set definition=excluded.definition;';
const result=fs.readFileSync(path.join(root,'achievements/schema.sql'),'utf8').replace('-- CONFIG_SEED',seed);
require('./generate-steady45.cjs');
require('./generate-halo-levels.cjs');
fs.writeFileSync(path.join(root,'cloud/upgrade-achievements.sql'),result+(fs.existsSync(path.join(root,'cloud/upgrade-limited-activities.sql'))?'\n'+fs.readFileSync(path.join(root,'cloud/upgrade-limited-activities.sql'),'utf8'):'')+'\n'+fs.readFileSync(path.join(root,'cloud/upgrade-steady-45.sql'),'utf8'));
