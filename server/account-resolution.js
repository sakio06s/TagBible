'use strict';
// Intentionally inert even when a privileged key is configured. Old clients
// cannot preview, clean up data, delete users or transfer provider identities.
function createHandler(){return async function(req,res){
 res.setHeader('Cache-Control','no-store');
 res.setHeader('Content-Type','application/json; charset=utf-8');
 res.statusCode=410;res.end(JSON.stringify({enabled:false,error:'feature_disabled'}));
}}
module.exports={createHandler};
