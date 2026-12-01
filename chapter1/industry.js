/* Resource-limited, deterministic game-unit industry. No real-world process instructions. */
(function(root,factory){const a=factory();if(typeof module==="object"&&module.exports)module.exports=a;else root.WildIndustry=a})(globalThis,function(){
"use strict";
const CAP=160,ENERGY_CAP=48,MAX_JOBS=8,MAX_WEAR=6;
const definitions={iron:{input:{ironOre:3,coal:1},output:{iron:1,slag:2},duration:4,energy:3},copper:{input:{copperOre:3,coal:1},output:{copper:1,slag:2},duration:4,energy:3},glass:{input:{sand:3,limestone:1,coal:1},output:{glass:3,slag:1},duration:5,energy:4}};
const items=["ironOre","copperOre","sand","limestone","coal","salvage","iron","copper","glass","slag","water","seed","berries"];
const own=(o,k)=>Object.prototype.hasOwnProperty.call(o,k);
const integer=(v,min=0,max=1e9)=>Number.isSafeInteger(v)&&v>=min&&v<=max;
const total=o=>Object.values(o).reduce((a,b)=>a+b,0);
const has=(o,need)=>Object.entries(need).every(([k,v])=>(o[k]||0)>=v);
function subtract(o,need){for(const [k,v] of Object.entries(need))o[k]-=v}
function add(o,out){for(const [k,v] of Object.entries(out))o[k]=(o[k]||0)+v}
function init(){return {stock:{},energy:0,generatorOn:false,jobs:[],nextId:1,cycles:0,fuelUsed:0,energyUsed:0}}
function validate(d){if(!d||!d.stock||typeof d.stock!=="object"||Array.isArray(d.stock)||!integer(d.energy,0,ENERGY_CAP)||typeof d.generatorOn!=="boolean"||!Array.isArray(d.jobs)||d.jobs.length>MAX_JOBS||!integer(d.nextId,1)||!integer(d.cycles)||!integer(d.fuelUsed)||!integer(d.energyUsed))throw Error("Invalid industry state");for(const [k,v] of Object.entries(d.stock))if(!items.includes(k)||!integer(v,0,CAP))throw Error("Invalid industrial stock");if(total(d.stock)>CAP)throw Error("Capacity exceeded");let ids=new Set();for(const j of d.jobs){if(!j||!own(definitions,j.type)||!integer(j.id,1)||j.id>=d.nextId||ids.has(j.id)||!integer(j.progress,0,definitions[j.type].duration-1)||!integer(j.wear,0,MAX_WEAR)||!integer(j.completed)||typeof j.enabled!=="boolean")throw Error("Invalid industrial job");ids.add(j.id)}return d}
const installed=(w,id)=>w.buildings.some(b=>b.id===id);
const ready=w=>["factory","generator","automation"].every(id=>installed(w,id));
const closeTo=(w,id)=>w.buildings.some(b=>b.id===id&&Math.hypot(w.position.x-b.x,w.position.z-b.z)<=5);
function access(s){const w=s.worlds[s.active];return !s.prologue&&s.health>0&&closeTo(w,"factory")}
function transfer(s,item,amount,deposit){if(!items.includes(item)||!integer(amount,1,CAP)||!access(s))return false;const d=s.worlds[s.active].industry,from=deposit?s.inventory:d.stock,to=deposit?d.stock:s.inventory;if((from[item]||0)<amount||deposit&&total(d.stock)+amount>CAP)return false;from[item]-=amount;to[item]=(to[item]||0)+amount;return true}
function toggleGenerator(s){const w=s.worlds[s.active];if(s.prologue||s.health<=0||!closeTo(w,"generator"))return false;w.industry.generatorOn=!w.industry.generatorOn;return true}
function authorize(s,type){const w=s.worlds[s.active],d=w.industry;if(!access(s)||!ready(w)||!own(definitions,type)||d.jobs.length>=MAX_JOBS||!(s.knowledge[type]||[]).includes("mastered"))return false;d.jobs.push({id:d.nextId++,type,progress:0,wear:0,completed:0,enabled:true});return true}
function diagnosis(w,j){let d=w.industry,r=definitions[j.type];if(!ready(w))return "Missing local factory, generator or automation";if(!j.enabled)return "Paused by player";if(j.wear>=MAX_WEAR)return "Maintenance required: 1 salvage";if(!has(d.stock,r.input))return "Insufficient input: "+Object.entries(r.input).filter(([k,v])=>(d.stock[k]||0)<v).map(([k,v])=>k+" "+(v-(d.stock[k]||0))).join(", ");if(d.energy<r.energy)return "Insufficient stored energy";if(total(d.stock)-total(r.input)+total(r.output)>CAP)return "Output storage full";return "Ready"}
function toggleJob(s,id){if(!access(s))return false;let j=s.worlds[s.active].industry.jobs.find(j=>j.id===id);if(!j)return false;j.enabled=!j.enabled;return true}
function repair(s,id){if(!access(s))return false;let d=s.worlds[s.active].industry,j=d.jobs.find(j=>j.id===id);if(!j||j.wear===0||(d.stock.salvage||0)<1)return false;d.stock.salvage--;j.wear=0;return true}
function removeJob(s,id){if(!access(s))return false;let d=s.worlds[s.active].industry,i=d.jobs.findIndex(j=>j.id===id);if(i<0)return false;d.jobs.splice(i,1);return true}
function step(w,dt){if(!integer(dt,0,3600))throw Error("Invalid industry interval");const d=w.industry;if(!d||dt===0)return;for(let t=0;t<dt;t++){if(d.generatorOn&&installed(w,"generator")&&d.energy<=ENERGY_CAP-8&&(d.stock.coal||0)>0){d.stock.coal--;d.energy+=8;d.fuelUsed++}
for(const j of d.jobs){if(diagnosis(w,j)!=="Ready")continue;const r=definitions[j.type];j.progress++;if(j.progress===r.duration){subtract(d.stock,r.input);d.energy-=r.energy;add(d.stock,r.output);j.progress=0;j.wear++;j.completed++;d.cycles++;d.energyUsed+=r.energy}}}}
function plan(w){const d=w.industry;return {stock:total(d.stock),capacity:CAP,energy:d.energy,energyCapacity:ENERGY_CAP,generatorOn:d.generatorOn,cycles:d.cycles,fuelUsed:d.fuelUsed,energyUsed:d.energyUsed,jobs:d.jobs.map(j=>({...j,duration:definitions[j.type].duration,status:diagnosis(w,j)}))}}
return {CAP,ENERGY_CAP,MAX_JOBS,MAX_WEAR,definitions,items,init,validate,transfer,toggleGenerator,authorize,toggleJob,repair,removeJob,step,plan};
});