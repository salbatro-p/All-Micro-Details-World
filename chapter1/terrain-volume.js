/* Isolated smooth volumetric terrain experiment. Not the live world terrain. */
(function(root,factory){const a=factory();if(typeof module==="object"&&module.exports)module.exports=a;else root.WildVolume=a})(globalThis,function(){
"use strict";
const SIZE=8,MAX_EDITS=20000;
const key=(x,y,z)=>x+","+y+","+z,clamp=(x,a,b)=>Math.max(a,Math.min(b,x));
function hash(seed,x,z){let n=(seed^Math.imul(x,374761393)^Math.imul(z,668265263))>>>0;n=Math.imul(n^(n>>>13),1274126177);return ((n^(n>>>16))>>>0)/4294967296}
function noise(seed,x,z){let a=x/16,b=z/16,i=Math.floor(a),j=Math.floor(b),u=a-i,v=b-j;u=u*u*(3-2*u);v=v*v*(3-2*v);let l=(a,b,t)=>a+(b-a)*t;return l(l(hash(seed,i,j),hash(seed,i+1,j),u),l(hash(seed,i,j+1),hash(seed,i+1,j+1),u),v)}
function base(seed,x,y,z){return clamp(5+2*noise(seed,x,z)-y,-8,8)}
function create(seed=42){return {version:1,seed:seed|0,edits:{},stock:0}}
function density(w,x,y,z,baseline=base){let k=key(x,y,z);return Object.prototype.hasOwnProperty.call(w.edits,k)?w.edits[k]:baseline(w.seed,x,y,z)}
function brush(w,cx,cy,cz,r,mode,options={}){let baseline=options.baseline||base,protect=options.protect||((x,y,z)=>Math.hypot(x-2,z-2)<2&&y>=0&&y<=8);if(![cx,cy,cz,r].every(Number.isFinite)||r<.75||r>4||!["dig","fill"].includes(mode)||Math.max(Math.abs(cx),Math.abs(cy),Math.abs(cz))>100000)return {ok:false,reason:"Invalid brush"};let patches=[],removed=0,added=0;
for(let x=Math.floor(cx-r-1);x<=Math.ceil(cx+r+1);x++)for(let y=Math.floor(cy-r-1);y<=Math.ceil(cy+r+1);y++)for(let z=Math.floor(cz-r-1);z<=Math.ceil(cz+r+1);z++){let d=r-Math.hypot(x-cx,y-cy,z-cz);if(d<=-1)continue;let old=density(w,x,y,z,baseline),next=mode==="dig"?Math.min(old,-d):Math.max(old,d);next=clamp(next,-8,8);if(Math.abs(old-next)<1e-8)continue;if(protect(x,y,z))return {ok:false,reason:"Protected anchor footprint"};if(old>0&&next<=0)removed++;if(old<=0&&next>0)added++;patches.push({k:key(x,y,z),x,y,z,next})}
if(w.stock+removed<added)return {ok:false,reason:"Not enough excavated material"};if(Object.keys(w.edits).length+patches.length>MAX_EDITS)return {ok:false,reason:"Prototype delta budget"};for(let p of patches){if(Math.abs(p.next-baseline(w.seed,p.x,p.y,p.z))<1e-8)delete w.edits[p.k];else w.edits[p.k]=p.next}w.stock+=removed-added;return {ok:true,removed,added,changed:patches.length,stock:w.stock}}
const corners=[[0,0,0],[1,0,0],[1,1,0],[0,1,0],[0,0,1],[1,0,1],[1,1,1],[0,1,1]];
const tetra=[[0,5,1,6],[0,1,2,6],[0,2,3,6],[0,3,7,6],[0,7,4,6],[0,4,5,6]];
const lerp=(a,b,t)=>a.map((v,i)=>v+(b[i]-v)*t);
function intersection(a,b){return lerp(a.p,b.p,a.d/(a.d-b.d))}
function mesh(w,x0,y0,z0,n=SIZE,baseline=base){if(![x0,y0,z0,n].every(Number.isInteger)||n<1||n>16)throw Error("Invalid mesh bounds");let grid=new Map(),tri=[];const at=(x,y,z)=>{let k=key(x,y,z);if(!grid.has(k))grid.set(k,{p:[x,y,z],d:density(w,x,y,z,baseline)});return grid.get(k)};
for(let x=x0;x<x0+n;x++)for(let y=y0;y<y0+n;y++)for(let z=z0;z<z0+n;z++){let vs=corners.map(c=>at(x+c[0],y+c[1],z+c[2]));for(let t of tetra){let inside=t.map(i=>vs[i]).filter(v=>v.d>0),outside=t.map(i=>vs[i]).filter(v=>v.d<=0);if(!inside.length||!outside.length)continue;if(inside.length===1){tri.push(outside.map(b=>intersection(inside[0],b)))}else if(outside.length===1){tri.push(inside.map(a=>intersection(a,outside[0])).reverse())}else{let a=intersection(inside[0],outside[0]),b=intersection(inside[0],outside[1]),c=intersection(inside[1],outside[0]),d=intersection(inside[1],outside[1]);tri.push([a,b,c],[b,d,c])}}}
return tri.filter(t=>{let a=t[1].map((v,i)=>v-t[0][i]),b=t[2].map((v,i)=>v-t[0][i]);return Math.hypot(a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0])>1e-9})}
function decode(raw){let w=JSON.parse(raw);if(w.version!==1||!Number.isInteger(w.seed)||!Number.isSafeInteger(w.stock)||w.stock<0||!w.edits||typeof w.edits!=="object"||Array.isArray(w.edits)||Object.keys(w.edits).length>MAX_EDITS)throw Error("Invalid volume save");for(let [k,v] of Object.entries(w.edits))if(!/^-?\d+,-?\d+,-?\d+$/.test(k)||!Number.isFinite(v)||Math.abs(v)>8)throw Error("Invalid delta");return w}
return {SIZE,create,density,brush,mesh,encode:JSON.stringify,decode};
});