const fs=require('fs'),path=require('path'),root=path.join(__dirname,'..'),c=require('../limited/config');
const rows=(table,items,key)=>'insert into '+table+' values\n'+items.map(b=>"('"+b[key]+"','"+JSON.stringify(b).replaceAll("'","''")+"'::jsonb)").join(',\n')+'\non conflict do update set '+(table.endsWith('limited_activities')?'definition=excluded.definition':'definition=excluded.definition')+';';
// Explicit conflict target keeps repeated migrations safe.
const seed=rows('tagbible_ach.limited_activities',c.activities,'activity_id').replace('on conflict do','on conflict(activity_id) do')+'\n'+rows('tagbible_ach.config',c.badges,'id').replace('on conflict do','on conflict(id) do');
fs.writeFileSync(path.join(root,'cloud/upgrade-limited-activities.sql'),fs.readFileSync(path.join(root,'limited/schema.sql'),'utf8').replace('-- LIMITED_SEED',seed));
