// P05 production coverage audit. Run: node wildlife/ecosystem/audit_production_scope.mjs
// No dependencies; reads the source catalog and owner-directed roster. Does not change runtime.
import { readFileSync, existsSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { resolve, dirname } from "node:path";
function audit(catalog, roster) {
  const fail=[];
  const demand=(ok,msg)=>{if(!ok)fail.push(msg)};
  const list=(name)=>{const m=roster.match(new RegExp("const\\s+"+name+"\\s*(?::=|=)\\s*(\\[[^\\n]+\\])"));if(!m)throw Error("Missing roster list "+name);return JSON.parse(m[1])};
  const rows=catalog.species, excluded=list("EXCLUDED"), ids=new Set(rows.map(x=>x.id)), blocked=new Set(excluded);
  const m=roster.match(/const\s+PLAYABLE_COUNT\s*(?::=|=)\s*(\d+)/);if(!m)throw Error("Missing playable count");
  demand(ids.size===rows.length,"duplicate catalog ID");demand(blocked.size===excluded.length,"duplicate exclusion");demand(excluded.every(id=>ids.has(id)),"unknown excluded ID");
  demand(rows.length===291,"archive count changed: requires scope approval");
  const play=rows.filter(x=>!blocked.has(x.id));demand(play.length===Number(m[1]),"playable count disagrees with roster");
  for(const x of rows){const a=x.art||{};demand(typeof x.id==="string"&&x.id.length>0,"invalid ID");demand(Array.isArray(x.habitat_candidates)&&x.habitat_candidates.length>0,x.id+": missing habitat");demand(!a.hero_asset||(/^res:\/\/fauna_atlas\/hero_assets\/[^/]+\/[^/]+\.glb$/.test(a.hero_asset)),x.id+": invalid hero path");demand(a.status!=="skinned_asset_candidate"||!!a.hero_asset,x.id+": skinned status lacks hero path");demand(a.status!=="procedural_review_candidate"||!a.hero_asset,x.id+": procedural status has hero path");}
  const marine=x=>x.habitat_candidates.length>0&&x.habitat_candidates.every(h=>h==="ocean"||h==="coast");
  const stats=xs=>({total:xs.length,hero_declared:xs.filter(x=>!!x.art.hero_asset).length,pending:xs.filter(x=>!x.art.hero_asset).map(x=>x.id).sort(),approved_and_enabled:xs.filter(x=>x.art.status==="approved"&&x.release.enabled).length});
  const a=stats(rows),p=stats(play),sea=stats(play.filter(marine)),land=stats(play.filter(x=>!marine(x))),out=stats(rows.filter(x=>blocked.has(x.id)));
  demand(p.total===sea.total+land.total,"partition total mismatch");demand(p.hero_declared===sea.hero_declared+land.hero_declared,"partition asset mismatch");
  // Historic production target keeps completed marine work and defers only unresolved marine entries.
  const revised={total:p.total-sea.pending.length,hero_declared:p.hero_declared,pending:land.pending.length};
  demand(revised.total===revised.hero_declared+revised.pending,"revised scope mismatch");
  return {archive:a,excluded:out,playable:p,marine:sea,nonmarine:land,revised_production_target:revised,failures:fail,scope:"Catalog references only; not import, gameplay, science, or visual certification. Marine = ocean/coast-only catalog habitat hints."};
}
const root=resolve(dirname(fileURLToPath(import.meta.url)),"../..");
const catalog=JSON.parse(readFileSync(resolve(root,"fauna_atlas/catalog.json"),"utf8"));
const roster=readFileSync(resolve(root,"wildlife/ecosystem/flight_roster.gd"),"utf8");
const result=audit(catalog,roster);
for(const x of catalog.species){
 const path=x.art?.hero_asset;
 if(path&&/^res:\/\/fauna_atlas\/hero_assets\/[^/]+\/[^/]+\.glb$/.test(path)&&!existsSync(resolve(root,path.slice(6)))) result.failures.push(x.id+": declared hero file missing");
}
console.log(JSON.stringify(result,null,2));
if(result.failures.length)process.exitCode=1;
