import {writeFileSync} from "node:fs";



function generate(id,l){
// Illustrative art dimensions, not a measured reconstruction.
const cfg={
quetzalcoatlus_northropi:[10.2,2.08,.86,.37,.51,1.55,.95,.24,[.46,.39,.28],[.36,.27,.20]],
pteranodon_longiceps:[6.4,1.13,.65,.25,.34,.46,.80,.13,[.30,.39,.42],[.26,.32,.36]],
anhanguera_blittersdorffi:[4.55,.94,.53,.22,.28,.40,.74,.12,[.48,.38,.25],[.42,.27,.17]]
}[id];if(!cfg)throw Error("unknown species");
const [span,H,L,w,d,neckLen,billLen,r,fur,membrane]=cfg;
const quetz=id.startsWith("quetzalcoatlus"),pter=id.startsWith("pteranodon"),anh=id.startsWith("anhanguera"),n=[24,14,8][l],m=[15,9,5][l],tau=2*Math.PI;
const smooth=(a,b,v)=>{let t=Math.max(0,Math.min(1,(v-a)/(b-a)));return t*t*(3-2*t);};
const P=[],N=[],U=[],C=[],J=[],W=[],I=[],B=[],nodes=[];
const add=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),mul=(a,s)=>a.map(v=>v*s),dot=(a,b)=>a.reduce((r,v,i)=>r+v*b[i],0),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],unit=a=>mul(a,1/(Math.hypot(...a)||1));
function bone(name,at,parent=-1,kind="",phase=0,side=0){const i=B.length;B.push({name,at,parent,kind,phase,side});nodes.push({name,translation:parent<0?at:sub(at,B[parent].at),children:[]});if(parent>=0)nodes[parent].children.push(i);return i;}
function vert(p,no,u,v,c,j,k=j,t=0){let i=P.length/3;P.push(...p);N.push(...unit(no));U.push(u,v);C.push(...c.map(x=>Math.max(0,Math.min(1,x))),1);J.push(j,k,0,0);W.push(1-t,t,0,0);return i;}
function tri(a,b,c){const q=P.slice(a*3,a*3+3),r=P.slice(b*3,b*3+3),s=P.slice(c*3,c*3+3),cr=cross(sub(r,q),sub(s,q));if(Math.hypot(...cr)<1e-10)return;const no=add(N.slice(a*3,a*3+3),add(N.slice(b*3,b*3+3),N.slice(c*3,c*3+3)));I.push(a,...(dot(cr,no)<0?[c,b]:[b,c]));}
function grid(s,rows,cols){for(let a=0;a<rows;a++)for(let b=0;b<cols;b++){let q=s+a*(cols+1)+b,k=q+cols+1;tri(q,k,q+1);tri(q+1,k,k+1);}}
function pigment(t,a){return mul(fur,.83+.13*Math.sin(a*19+t*9)+.055*Math.sin(a*37+t*53)+.04*Math.cos(t*80));}
function ell(c,r,j,col,axis=[0,0,1],pat=false,nn=n,mm=m){const z=unit(axis),x=unit(cross(Math.abs(z[1])>.94?[1,0,0]:[0,1,0],z)),y=cross(z,x),s=P.length/3;for(let a=0;a<=mm;a++){let t=Math.PI*a/mm;for(let b=0;b<=nn;b++){let f=tau*b/nn,h=[Math.sin(t)*Math.cos(f),Math.sin(t)*Math.sin(f),Math.cos(t)],p=add(c,add(mul(x,h[0]*r[0]),add(mul(y,h[1]*r[1]),mul(z,h[2]*r[2])))),no=add(mul(x,h[0]/r[0]),add(mul(y,h[1]/r[1]),mul(z,h[2]/r[2])));vert(p,no,b/nn,a/mm,pat?mul(col,.89+.08*Math.sin(t*31+f*11)+.035*Math.cos(t*61-f*29)):col,j);}}grid(s,mm,nn);}
function tube(points,joints,radii,col,pat=false,steps=[8,5,3][l],nn=n){let s=P.length/3,rows=(points.length-1)*steps;for(let k=0;k<=rows;k++){let f=k/steps,a=Math.min(points.length-2,Math.floor(f)),t=f-a,q=add(points[a],mul(sub(points[a+1],points[a]),t)),z=unit(sub(points[Math.min(a+2,points.length-1)],points[Math.max(0,a-1)])),x=unit(cross(Math.abs(z[1])>.94?[1,0,0]:[0,1,0],z)),y=cross(z,x),rr=add(mul(radii[a],1-t),mul(radii[a+1],t));for(let i=0;i<=nn;i++){let theta=tau*i/nn,co=Math.cos(theta),si=Math.sin(theta),no=add(mul(x,co/Math.max(rr[0],.001)),mul(y,si/Math.max(rr[1],.001)));vert(add(q,add(mul(x,co*rr[0]),mul(y,si*rr[1]))),no,i/nn,k/rows,pat?mul(col,.89+.08*Math.sin(k/rows*31+theta*11)+.035*Math.cos(k/rows*61-theta*29)):col,joints[a],joints[a+1],t);}}grid(s,rows,nn);}


const root=bone("root",[0,0,0]),pelvis=bone("pelvis",[0,H,-L*.45],root,"pelvis"),chest=bone("chest",[0,H,L*.34],pelvis,"chest");
const dark=mul(fur,.63),horn=[.35,.27,.18],black=[.012,.012,.01],tooth=[.76,.71,.58],skin=mul(fur,.78);
tube([[0,H,-L*.85],[0,H,-L*.44],[0,H,L*.05],[0,H+.06*d,L*.48],[0,H+.10*d,L*.82]],[pelvis,pelvis,chest,chest,chest],[[.12*w,.22*d],[w*.76,d*.75],[w,d],[w*.76,d*.78],[w*.36,d*.40]],fur,true);
const np=[],nj=[];let par=chest;
for(let i=0;i<8;i++){let t=i/7,at=[0,H+.08*d+neckLen*(quetz?.82:.62)*t, L*.56+neckLen*(quetz?.52:.78)*t];np.push(at);par=bone("neck_"+i,at,par,"neck",i*.2);nj.push(par);}
tube(np,nj,np.map((_,i)=>{let a=r*(.95-.46*i/7);return [a,a*1.13]}),fur,true,[5,3,2][l]);
const hp=add(np.at(-1),[0,r*.14,r*.22]),head=bone("head",hp,nj.at(-1),"head"),jaw=bone("jaw",add(hp,[0,-r*.40,r*.08]),head,"jaw");
ell(hp,[r*.88,r*1.04,r*1.50],head,fur,[0,0,1],true);
const muzzle=add(hp,[0,-r*.20,billLen*.42]),tip=add(hp,[0,-r*.48,billLen]),bw=r*(anh?.69:.56);
tube([hp,muzzle,tip],[head,head,head],[[bw,r*.65],[bw*.65,r*.35],[.008,.009]],horn,true,[8,5,3][l]);
tube([add(hp,[0,-r*.48,r*.06]),add(muzzle,[0,-r*.38,0]),add(tip,[0,-r*.10,0])],[jaw,jaw,jaw],[[bw*.83,r*.22],[bw*.45,r*.13],[.008,.008]],skin,false,[7,4,2][l]);
function spike(a,b,rr,j,col){tube([a,add(a,mul(sub(b,a),.54)),b],[j,j,j],[[rr,rr*.8],[rr*.49,rr*.42],[.002,.002]],col,false,[4,3,2][l],[10,7,5][l]);}
if(pter){tube([add(hp,[0,r*.69,.04]),add(hp,[0,r*2.1,-billLen*.42]),add(hp,[0,r*2.50,-billLen*1.10])],[head,head,head],[[r*.45,r*.65],[r*.24,r*.37],[.008,.009]],[.57,.33,.18],true,[8,5,3][l]);}
if(quetz){ell(add(hp,[0,r*.84,-r*.23]),[r*.22,r*.47,r*.69],head,[.51,.29,.18],[0,0,1],true);}
if(anh){ell(add(hp,[0,r*.51,billLen*.48]),[r*.22,r*.67,billLen*.22],head,[.63,.32,.16],[0,0,1],true);ell(add(hp,[0,-r*.70,billLen*.53]),[r*.17,r*.36,billLen*.18],jaw,horn,[0,0,1]);}
for(const side of [-1,1]){let e=add(hp,[side*r*.78,r*.23,r*.32]);ell(e,[r*.20,r*.22,r*.25],head,[.66,.42,.16]);ell(add(e,[side*r*.13,0,r*.05]),[r*.105,r*.14,r*.145],head,black);ell(add(e,[0,r*.20,0]),[r*.30,r*.10,r*.30],head,dark);
ell(add(muzzle,[side*bw*.63,r*.16,-billLen*.10]),[r*.07,r*.04,r*.12],head,black);
if(anh)for(let i=0;i<10;i++){let t=(i+1)/12,z=billLen*(.21+.69*t),x=side*bw*(.78-.47*t);let a=add(hp,[x,-r*.45,z]);spike(a,add(a,[0,-r*(.22-.09*t),r*.06]),r*.054,head,tooth);let b=add(hp,[x*.84,-r*.67,z+r*.06]);spike(b,add(b,[0,r*.18,r*.035]),r*.045,jaw,tooth);}}
const tailA=[0,H,-L*.72],tailB=[0,H-.05,-L*1.07],tail=bone("tail",tailA,pelvis,"tail");tube([tailA,tailB],[tail,tail],[[r*.39,r*.40],[.008,.008]],fur,true,[5,3,2][l]);
// Each side has a hind chain, shoulder, elbow, wrist, and four wing-finger joints.
// The membrane is a continuous shared grid per side, using a cambered trailing edge.
const half=span/2;
for(const side of [-1,1]){
const legA=[side*w*.70,H-.14*d,-L*.46],legB=[side*w*.82,H*.53,-L*.72],legC=[side*w*.95,r*.45,-L*.83],legD=[side*w*.95,r*.22,-L*.61];
const h1=bone("thigh_"+side,legA,pelvis,"thigh",side===1?0:Math.PI,side),h2=bone("shin_"+side,legB,h1,"shin",side===1?.6:Math.PI+.6,side),h3=bone("ankle_"+side,legC,h2,"ankle",0,side),h4=bone("foot_"+side,legD,h3,"foot",0,side);
tube([legA,legB,legC,legD],[h1,h2,h3,h4],[[r*.57,r*.63],[r*.34,r*.36],[r*.19,r*.24],[r*.25,r*.25]],fur,true);
for(let i=0;i<3;i++){let a=add(legD,[(i-1)*r*.19,0,0]),b=add(a,[(i-1)*r*.07,-r*.14,r*.57]);tube([a,b],[h4,h4],[[r*.11,r*.10],[r*.07,r*.05]],skin,false,[3,2,1][l],8);spike(b,add(b,[0,-r*.07,r*.18]),r*.065,h4,horn);}
const leading=[
[side*w*.72,H+.12*d,L*.37],
[side*half*.21,H+.05*d,L*.54],
[side*half*.40,H+.08*d,L*.84],
[side*half*.55,H+.05*d,L*.70],
[side*half*.72,H+.015*d,L*.36],
[side*half*.88,H-.035*d,-L*.12],
[side*half,H-.08*d,-L*.52]];
const kinds=["shoulder","elbow","wrist","finger1","finger2","finger3","finger4"],joints=[];let pj=chest;
for(let i=0;i<leading.length;i++){pj=bone(kinds[i]+"_"+side,leading[i],pj,kinds[i],i*.18,side);joints.push(pj);}
tube(leading,joints,leading.map((_,i)=>{let a=r*[.66,.47,.32,.23,.16,.10,.022][i];return [a,a*.83]}),skin,true,[5,3,2][l]);
const wrist=leading[2],wj=joints[2];for(let i=0;i<3;i++){let a=add(wrist,[side*r*(.05+i*.09),-r*.04,r*.10]),b=add(a,[side*r*(.18+i*.10),-r*.20,r*(.49-.09*i)]);tube([a,b],[wj,wj],[[r*.10,r*.095],[r*.065,r*.06]],skin,false,[3,2,1][l],8);spike(b,add(b,[side*r*.05,-r*.09,r*.18]),r*.057,wj,horn);}
const trailing=[
[side*w*.75,H-.20*d,-L*.62],
[side*half*.21,H-.13*d,-L*(quetz?1.04:1.24)],
[side*half*.40,H-.11*d,-L*(quetz?.87:1.08)],
[side*half*.55,H-.08*d,-L*.88],
[side*half*.72,H-.06*d,-L*.82],
[side*half*.88,H-.06*d,-L*.72],
[side*half,H-.08*d,-L*.52]];
const rows=6*[7,4,2][l],cols=[17,10,5][l],step=rows/6,start=P.length/3;
function sample(t,v){let f=Math.min(5,Math.floor(t)),a=t-f;let lead=add(leading[f],mul(sub(leading[f+1],leading[f]),a)),trail=add(trailing[f],mul(sub(trailing[f+1],trailing[f]),a));let p=add(lead,mul(sub(trail,lead),v));p[1]+=d*.25*Math.sin(Math.PI*v)*Math.sin(Math.PI*(t+.4)/6.4);return p;}
for(let k=0;k<=rows;k++){let t=k/step,f=Math.min(5,Math.floor(t)),a=t-f;for(let c=0;c<=cols;c++){let v=c/cols,p=sample(t,v),du=sub(sample(Math.min(6,t+.006),v),sample(Math.max(0,t-.006),v)),dv=sub(sample(t,Math.min(.999,v+.005)),sample(t,Math.max(0,v-.005))),normal=cross(du,dv);if(Math.hypot(...normal)<1e-8)normal=[0,1,0];if(normal[1]<0)normal=mul(normal,-1);
let vein=.09*Math.pow(Math.max(0,Math.cos(18*t+6*v+2*Math.sin(t*2))),8),pig=.76+.22*Math.sin(Math.PI*v)+.06*Math.cos(t*5+v*3)-vein;
if(pter)pig-=.13*smooth(.65,1,v);if(anh)pig-=.12*Math.pow(Math.max(0,Math.sin(t*4+v*2)),3);
let i=vert(p,normal,k/rows,v,mul(membrane,pig),joints[f],joints[f+1],a);
// Proximal trailing membrane blends into hip, keeping four normalized influences.
let anchor=.77*(1-smooth(0,1.6,t))*smooth(.48,1,v);W[4*i]*=1-anchor;W[4*i+1]*=1-anchor;J[4*i+2]=pelvis;W[4*i+2]=anchor;
}}
grid(start,rows,cols);
// Anterior propatagium between neck/chest, shoulder and wrist.
const p0=[side*w*.53,H+.12*d,L*.76],p1=leading[0],p2=leading[2],q0=vert(p0,[0,1,0],0,0,membrane,chest),q1=vert(p1,[0,1,0],0,1,membrane,joints[0]),q2=vert(p2,[0,1,0],1,0,membrane,joints[2]);tri(q0,q1,q2);
}
const V=P.length/3,min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];for(let i=0;i<P.length;i++){min[i%3]=Math.min(min[i%3],P[i]);max[i%3]=Math.max(max[i%3],P[i]);}
const chunks=[],views=[],accessors=[];let bytes=0;function acc(arr,type,count,componentType,target,extra={}){const pad=(4-bytes%4)%4;if(pad){chunks.push(new Uint8Array(pad));bytes+=pad;}const data=new Uint8Array(arr.buffer,arr.byteOffset,arr.byteLength),v=views.length;views.push({buffer:0,byteOffset:bytes,byteLength:data.length,...(target?{target}:{})});chunks.push(data);bytes+=data.length;const i=accessors.length;accessors.push({bufferView:v,componentType,count,type,...extra});return i;}
const attributes={POSITION:acc(new Float32Array(P),"VEC3",V,5126,34962,{min,max}),NORMAL:acc(new Float32Array(N),"VEC3",V,5126,34962),TEXCOORD_0:acc(new Float32Array(U),"VEC2",V,5126,34962),COLOR_0:acc(new Float32Array(C),"VEC4",V,5126,34962),JOINTS_0:acc(new Uint16Array(J),"VEC4",V,5123,34962),WEIGHTS_0:acc(new Float32Array(W),"VEC4",V,5126,34962)},indices=acc(new Uint32Array(I),"SCALAR",I.length,5125,34963),mat=[];for(const b of B)mat.push(1,0,0,0,0,1,0,0,0,0,1,0,-b.at[0],-b.at[1],-b.at[2],1);
const inverseBindMatrices=acc(new Float32Array(mat),"MAT4",B.length,5126),clips=["idle","walk","run","flee","alert","feed","defend","bite","drink","warn","charge","recover","takeoff","flight","glide","land","bank_left","bank_right"],animations=[];
for(const name of clips){const flying=["takeoff","flight","glide","land","bank_left","bank_right","flee"].includes(name),flap=["takeoff","flight","land","flee"].includes(name),gait=["walk","run","charge"].includes(name),dur=name==="flight"||name==="flee"?(quetz?2.20:pter?1.45:1.05):name==="takeoff"?3.2:name==="land"?3.6:name==="walk"?2.5:name==="run"?1.65:4.0,count=33,input=acc(new Float32Array(Array.from({length:count},(_,i)=>dur*i/(count-1))),"SCALAR",count,5126,undefined,{min:[0],max:[dur]}),channels=[],samplers=[];
for(let j=1;j<B.length;j++){const b=B[j];let vals=[];for(let k=0;k<count;k++){let t=k/(count-1),ph=tau*t+b.phase,cycle=Math.sin(ph),pulse=Math.sin(Math.PI*t)**2,fold=name==="takeoff"?1-smooth(0,.42,t):name==="land"?smooth(.55,1,t):flying?0:1,flight=1-fold,beat=flap?Math.sin(tau*t*(name==="takeoff"||name==="land"?2:1)):0,a=0,axis=[1,0,0];
switch(b.kind){
case "shoulder":axis=[0,0,1];a=b.side*(fold*.80+flight*(.12+(quetz?.53:.68)*beat));break;
case "elbow":axis=[0,1,0];a=b.side*(fold*1.17+flight*(.09+.13*beat));break;
case "wrist":axis=[0,1,0];a=b.side*(fold*1.13+flight*(.06-.12*beat));break;
case "finger1":case "finger2":case "finger3":case "finger4":axis=[0,0,1];a=b.side*(fold*-.24+flight*.075*Math.sin(tau*t-b.phase)*Number(flap));break;
case "thigh":a=flying?-.48*flight:gait?.31*cycle:0;break;
case "shin":a=flying?.55*flight:gait?.36*Math.max(0,cycle):0;break;
case "ankle":a=flying?-.30*flight:gait?-.14*cycle:0;break;
case "foot":a=flying?.18*flight:0;break;
case "neck":a=(name==="drink"?.22*pulse:name==="feed"?.14*pulse:name==="alert"?-.045*pulse:flying?.07*flight:0)+.006*cycle;break;
case "head":a=name==="drink"?.22*pulse:name==="feed"?.14*pulse:name==="warn"?-.10*pulse:.014*cycle;break;
case "jaw":a=name==="bite"||name==="feed"?-.24*pulse:name==="warn"?-.38*pulse:0;break;
case "chest":axis=[0,0,1];a=name==="bank_left"?.25*pulse:name==="bank_right"?-.25*pulse:0;break;
case "pelvis":a=name==="takeoff"?-.15*pulse:name==="land"?-.10*pulse:0;break;
case "tail":a=.05*cycle;break;
}
vals.push(...mul(axis,Math.sin(a/2)),Math.cos(a/2));}let output=acc(new Float32Array(vals),"VEC4",count,5126);channels.push({sampler:samplers.length,target:{node:j,path:"rotation"}});samplers.push({input,output,interpolation:"LINEAR"});}animations.push({name,samplers,channels});}
for(const node of nodes)if(!node.children.length)delete node.children;const meshNode=nodes.length;nodes.push({name:id+"_mesh",mesh:0,skin:0});const g={asset:{version:"2.0",generator:"WILDHAVEN P05 batch37"},scene:0,scenes:[{nodes:[0,meshNode]}],nodes,meshes:[{name:id,primitives:[{attributes,indices,material:0}]}],skins:[{name:id+"_rig",joints:B.map((_,i)=>i),skeleton:0,inverseBindMatrices}],materials:[{name:"Species vertex pigments",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:.85},doubleSided:true}],animations,accessors,bufferViews:views,buffers:[{byteLength:bytes}]};const json=Uint8Array.from(JSON.stringify(g),s=>s.charCodeAt(0)),jp=(4-json.length%4)%4,bp=(4-bytes%4)%4,total=28+json.length+jp+bytes+bp,out=new Uint8Array(total),dv=new DataView(out.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,total,true);dv.setUint32(12,json.length+jp,true);dv.setUint32(16,0x4e4f534a,true);out.set(json,20);out.fill(32,20+json.length,20+json.length+jp);let off=20+json.length+jp;dv.setUint32(off,bytes+bp,true);dv.setUint32(off+4,0x004e4942,true);off+=8;for(const ch of chunks){out.set(ch,off);off+=ch.length;}
if([...P,...N,...C].some(v=>!Number.isFinite(v))||I.some(v=>v<0||v>=V)||J.some(v=>v<0||v>=B.length)||W.length!==V*4||dv.getUint32(8,true)!==out.length)throw Error("invalid "+id);for(let i=0;i<W.length;i+=4)if(Math.abs(W[i]+W[i+1]+W[i+2]+W[i+3]-1)>1e-6||W[i]<0||W[i+1]<0)throw Error("weights");
return {out,stats:{vertices:V,triangles:I.length/3,joints:B.length,clips,bytes:total,rig_signature:JSON.stringify(B.map(b=>[b.name,b.at,b.parent]))}};
}
function verify(out){const v=new DataView(out.buffer,out.byteOffset,out.byteLength);if(v.getUint32(0,true)!==0x46546c67||v.getUint32(4,true)!==2||v.getUint32(8,true)!==out.length||v.getUint32(16,true)!==0x4e4f534a)throw Error("GLB header");const jl=v.getUint32(12,true);let js="";for(let i=20;i<20+jl;i+=8192)js+=String.fromCharCode(...out.subarray(i,Math.min(i+8192,20+jl)));const j=JSON.parse(js);const bo=28+jl,bl=v.getUint32(20+jl,true);if(v.getUint32(24+jl,true)!==0x004e4942||bo+bl!==out.length||j.buffers[0].byteLength>bl)throw Error("binary bounds");const width={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16},size={5123:2,5125:4,5126:4};for(const bv of j.bufferViews)if(bv.byteOffset<0||bv.byteOffset%4!==0||bv.byteOffset+bv.byteLength>j.buffers[0].byteLength)throw Error("view bounds");for(const a of j.accessors){const bv=j.bufferViews[a.bufferView];if(!bv||a.count*width[a.type]*size[a.componentType]+(a.byteOffset||0)>bv.byteLength)throw Error("accessor bounds");}const prim=j.meshes[0].primitives[0];const pos=j.accessors[prim.attributes.POSITION],norm=j.accessors[prim.attributes.NORMAL],nv=j.bufferViews[norm.bufferView];if(pos.count!==norm.count)throw Error("attribute count");for(let i=0;i<norm.count;i++){let len=0;for(let k=0;k<3;k++)len+=v.getFloat32(bo+nv.byteOffset+i*12+k*4,true)**2;if(Math.abs(len-1)>1e-5)throw Error("normal");}for(const a of j.animations)for(const ch of a.channels){const sam=a.samplers[ch.sampler],ac=j.accessors[sam.output],bv=j.bufferViews[ac.bufferView],ti=j.accessors[sam.input],tv=j.bufferViews[ti.bufferView];if(ti.count!==ac.count)throw Error("key count");let prev=-1;for(let i=0;i<ac.count;i++){let tm=v.getFloat32(bo+tv.byteOffset+i*4,true);if(!Number.isFinite(tm)||tm<=prev)throw Error("time");prev=tm;let norm=0;for(let q=0;q<4;q++)norm+=v.getFloat32(bo+bv.byteOffset+i*16+q*4,true)**2;if(Math.abs(norm-1)>1e-5)throw Error("quaternion");}}}



// Verify serialized skin and topology rather than only generator-side arrays.
function verifySkin(out){const v=new DataView(out.buffer,out.byteOffset,out.byteLength),jl=v.getUint32(12,true);let str="";for(let i=20;i<20+jl;i+=8192)str+=String.fromCharCode(...out.subarray(i,Math.min(i+8192,20+jl)));const g=JSON.parse(str),bo=28+jl,p=g.meshes[0].primitives[0],a=g.accessors;const addr=(id)=>bo+g.bufferViews[a[id].bufferView].byteOffset+(a[id].byteOffset||0),N=a[p.attributes.POSITION].count,J=a[p.attributes.JOINTS_0],W=a[p.attributes.WEIGHTS_0],jc=g.skins[0].joints.length;
if(J.count!==N||W.count!==N||a[g.skins[0].inverseBindMatrices].count!==jc||g.animations.length!==18)throw Error("skin count");
for(let i=0;i<N;i++){let sum=0;for(let j=0;j<4;j++){let w=v.getFloat32(addr(p.attributes.WEIGHTS_0)+16*i+4*j,true),k=v.getUint16(addr(p.attributes.JOINTS_0)+8*i+2*j,true);if(!Number.isFinite(w)||w<0||w>1||k>=jc)throw Error("skin value");sum+=w;}if(Math.abs(sum-1)>1e-5)throw Error("skin normalized");}
const ix=a[p.indices],start=addr(p.indices);if(ix.count%3)throw Error("triangle count");for(let i=0;i<ix.count;i+=3){let x=v.getUint32(start+4*i,true),y=v.getUint32(start+4*i+4,true),z=v.getUint32(start+4*i+8,true);if(x>=N||y>=N||z>=N||x===y||x===z||y===z)throw Error("triangle index");}
return {min:a[p.attributes.POSITION].min,max:a[p.attributes.POSITION].max};}


// CLI
for(const id of ["quetzalcoatlus_northropi","pteranodon_longiceps","anhanguera_blittersdorffi"]){let prev=Infinity,sig,extent;for(let l=0;l<3;l++){const {out,stats}=generate(id,l);verify(out);const bounds=verifySkin(out);if(stats.triangles>=prev||(sig&&sig!==stats.rig_signature))throw Error("LOD incompatible");if(extent){for(let k=0;k<3;k++){if(Math.abs(bounds.min[k]-extent.min[k])>.18||Math.abs(bounds.max[k]-extent.max[k])>.18)throw Error("LOD extent");}}else extent=bounds;prev=stats.triangles;sig=stats.rig_signature;writeFileSync(new URL(id+(l?"_lod"+l:"")+".glb",import.meta.url),out);console.log(id,l,stats.triangles);}}
