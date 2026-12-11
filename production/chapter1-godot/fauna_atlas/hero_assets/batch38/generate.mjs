import {writeFileSync} from "node:fs";
function generate(id,l){
// Illustrative artistic dimensions in metres; no scientific reconstruction approval.
const cfg={
raphus_cucullatus:{H:.61,L:.36,w:.23,d:.27,neck:.27,r:.105,bill:.20,leg:.30,fur:[.43,.47,.49],skin:[.49,.39,.28],beak:[.64,.56,.29],tail:.17},
aepyornis_maximus:{H:1.72,L:.79,w:.48,d:.56,neck:1.04,r:.14,bill:.22,leg:.95,fur:[.37,.30,.23],skin:[.47,.39,.30],beak:[.39,.35,.29],tail:.27},
dinornis_robustus:{H:1.52,L:.64,w:.36,d:.43,neck:1.36,r:.115,bill:.19,leg:1.03,fur:[.37,.29,.20],skin:[.49,.43,.34],beak:[.37,.35,.30],tail:.20}
}[id];if(!cfg)throw Error("unknown species");
const {H,L,w,d,neck,r,bill,leg,fur,skin,beak,tail}=cfg;
const dodo=id.startsWith("raphus"),moa=id.startsWith("dinornis"),n=[20,12,7][l],m=[13,8,5][l],tau=2*Math.PI;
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



const root=bone("root",[0,0,0]),pelvis=bone("pelvis",[0,H,-L*.28],root,"pelvis"),chest=bone("chest",[0,H,L*.35],pelvis,"chest");
const dark=mul(fur,.63),pale=mul(fur,1.24),black=[.018,.015,.012];
ell([0,H,0],[w,d,L],pelvis,fur,[0,0,1],true);
ell([0,H+d*.10,L*.40],[w*.85,d*.86,L*.73],chest,mul(fur,1.07),[0,0,1],true);
const np=[],nj=[];let par=chest;
for(let i=0;i<7;i++){let t=i/6,at=[0,H+d*.47+neck*t,L*.65+neck*(dodo?.42:.15)*t+neck*.09*Math.sin(Math.PI*t)];np.push(at);par=bone("neck_"+i,at,par,"neck",i*.24);nj.push(par);}
tube(np,nj,np.map((_,i)=>{let rr=r*(dodo?1.16:.97)*(1.35-.60*i/6);return [rr,rr*1.10]}),fur,true,[5,3,2][l]);
const hp=add(np.at(-1),[0,r*.18,r*.10]),head=bone("head",hp,nj.at(-1),"head"),jaw=bone("jaw",add(hp,[0,-r*.39,r*.35]),head,"jaw");
ell(hp,[r*.88,r,r*1.22],head,dodo?skin:fur,[0,0,1],true);
const a=add(hp,[0,-r*.06,r*.58]),b=add(hp,[0,-r*.15,bill*.70+r*.55]),tip=add(hp,[0,-r*(dodo?.85:.23),bill+r*.55]);
tube([a,b,tip],[head,head,head],[[r*.68,r*.53],[r*(dodo?.49:.30),r*.34],[.004,.004]],beak,true,[6,4,2][l]);
tube([add(a,[0,-r*.48,0]),add(b,[0,-r*.31,0]),add(tip,[0,-r*.045,0])],[jaw,jaw,jaw],[[r*.57,r*.19],[r*.30,r*.12],[.004,.004]],mul(beak,.78),false,[5,3,2][l]);
for(const side of [-1,1]){let e=add(hp,[side*r*.77,r*.20,r*.25]);ell(e,[r*.20,r*.24,r*.23],head,[.68,.44,.18]);ell(add(e,[side*r*.14,0,r*.05]),[r*.09,r*.13,r*.13],head,black);ell(add(e,[0,r*.20,0]),[r*.23,r*.07,r*.25],head,mul(skin,.66));ell(add(b,[side*r*.32,r*.14,-bill*.24]),[r*.053,r*.038,r*.10],head,black);}
const tailBase=[0,H+d*.12,-L*.78],tailBone=bone("tail",tailBase,pelvis,"tail");
// Layered feather vanes represented by tapered ellipsoids, not final textured cards.
function feather(p,q,width,j,col){let axis=sub(q,p);ell(add(p,mul(axis,.50)),[width,width*.28,Math.hypot(...axis)*.54],j,col,axis,true,[9,6,5][l],[6,4,3][l]);}
for(let i=0;i<(dodo?7:5);i++){let v=(i-(dodo?3:2))/(dodo?3:2),q=add(tailBase,[v*w*.55,tail*(dodo?.85:.18),-tail*(1-.13*Math.abs(v))]);feather(tailBase,q,w*.14,tailBone,dodo?pale:dark);}
for(const side of [-1,1]){
const hip=[side*w*.67,H-d*.18,-L*.11],knee=[side*w*.76,leg*.76,L*.18],hock=[side*w*.81,leg*.31,-L*.11],foot=[side*w*.84,r*.24,L*.01];
const phase=side===1?0:Math.PI,thigh=bone("thigh_"+side,hip,pelvis,"thigh",phase,side),shin=bone("shin_"+side,knee,thigh,"shin",phase+.5,side),ankle=bone("ankle_"+side,hock,shin,"ankle",phase,side),feet=bone("foot_"+side,foot,ankle,"foot",phase,side);
ell(add(hip,mul(sub(knee,hip),.30)),[w*.31,w*.34,Math.hypot(...sub(knee,hip))*.50],thigh,fur,sub(knee,hip),true);
const rr=dodo?.037:moa?.065:.096;
tube([knee,hock,foot],[shin,ankle,feet],[[rr*1.15,rr],[rr*.79,rr*.81],[rr*.81,rr*.74]],skin,true,[7,4,2][l]);
for(let i=0;i<3;i++){let t=i-1,p=add(foot,[t*rr*.65,0,rr*.20]),q=add(p,[t*rr*.78,-r*.14,rr*(i===1?2.6:2.1)]),z=bone("toe_"+side+"_"+i,p,feet,"toe",phase,side);tube([p,q],[z,z],[[rr*.42,rr*.36],[rr*.25,rr*.23]],skin,true,[4,3,2][l],[10,7,5][l]);tube([q,add(q,[t*rr*.11,-r*.04,rr*.54])],[z,z],[[rr*.23,rr*.19],[.003,.003]],dark,false,[3,2,1][l],[8,6,5][l]);}
// Dodo and elephant bird have reduced wing structures; moa deliberately has no external wings.
if(!moa){let p=[side*w*.85,H+d*.21,L*.20],q=add(p,[side*w*.15,-d*.38,-L*.55]),j=bone("wing_"+side,p,chest,"wing",0,side);ell(add(p,mul(sub(q,p),.4)),[w*.15,d*.23,L*.41],j,mul(fur,.87),sub(q,p),true);for(let i=0;i<7;i++){let a=add(p,[side*w*.08,-d*.025*i,-L*.06*i]),b=add(a,[side*w*.11,-d*(.35+.04*i),-L*.34]);feather(a,b,w*.075,j,mul(fur,.76+.04*i));}}
// Species-specific flank feather layering, with deterministic LOD counts.
const count=[18,10,5][l];for(let i=0;i<count;i++){let t=(i+.5)/count,az=(i%3-1)*.13,p=[side*w*(.86+az),H+d*(.45-.65*t),L*(.51-.95*t)],q=add(p,[side*w*.035,-d*.19,-L*.19]);feather(p,q,w*.085,pelvis,mul(fur,.84+.20*Math.sin(i*2.4)**2));}
}
const V=P.length/3,min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];for(let i=0;i<P.length;i++){min[i%3]=Math.min(min[i%3],P[i]);max[i%3]=Math.max(max[i%3],P[i]);}
const chunks=[],views=[],accessors=[];let bytes=0;function acc(arr,type,count,componentType,target,extra={}){const pad=(4-bytes%4)%4;if(pad){chunks.push(new Uint8Array(pad));bytes+=pad;}const data=new Uint8Array(arr.buffer,arr.byteOffset,arr.byteLength),v=views.length;views.push({buffer:0,byteOffset:bytes,byteLength:data.length,...(target?{target}:{})});chunks.push(data);bytes+=data.length;const i=accessors.length;accessors.push({bufferView:v,componentType,count,type,...extra});return i;}
const attributes={POSITION:acc(new Float32Array(P),"VEC3",V,5126,34962,{min,max}),NORMAL:acc(new Float32Array(N),"VEC3",V,5126,34962),TEXCOORD_0:acc(new Float32Array(U),"VEC2",V,5126,34962),COLOR_0:acc(new Float32Array(C),"VEC4",V,5126,34962),JOINTS_0:acc(new Uint16Array(J),"VEC4",V,5123,34962),WEIGHTS_0:acc(new Float32Array(W),"VEC4",V,5126,34962)},indices=acc(new Uint32Array(I),"SCALAR",I.length,5125,34963),mat=[];for(const b of B)mat.push(1,0,0,0,0,1,0,0,0,0,1,0,-b.at[0],-b.at[1],-b.at[2],1);
const inverseBindMatrices=acc(new Float32Array(mat),"MAT4",B.length,5126),clips=["idle","walk","run","flee","alert","feed","defend","bite","drink","warn","charge","recover","peck","scratch"],animations=[];
for(const name of clips){const gait=["walk","run","flee","charge"].includes(name),fast=["run","flee","charge"].includes(name),dur=gait?(fast?(dodo?.85:1.2):(dodo?1.25:1.85)):name==="peck"?.85:3.0,count=25,input=acc(new Float32Array(Array.from({length:count},(_,i)=>dur*i/(count-1))),"SCALAR",count,5126,undefined,{min:[0],max:[dur]}),channels=[],samplers=[];
for(let j=1;j<B.length;j++){let b=B[j],vals=[];for(let k=0;k<count;k++){let t=k/(count-1),cy=Math.sin(tau*t+b.phase),pulse=Math.sin(Math.PI*t)**2,a=0,axis=[1,0,0];switch(b.kind){
case "thigh":a=gait?(fast?.56:.31)*cy:name==="scratch"&&b.side===1?.28*pulse:0;break;
case "shin":a=gait?-(fast?.68:.41)*Math.max(0,cy):name==="scratch"&&b.side===1?-.40*pulse:0;break;
case "ankle":a=gait?.21*cy:0;break;
case "foot":a=gait?-.13*cy:0;break;
case "toe":a=gait?.12*Math.max(0,cy):0;break;
case "neck":a=(["feed","drink","peck"].includes(name)?(dodo?.24:.32)*pulse:name==="alert"?-.09*pulse:name==="warn"?-.10*pulse:gait?.026*cy:.013*cy);break;
case "head":a=["feed","drink","peck"].includes(name)?.20*pulse:name==="warn"?-.15*pulse:.025*cy;break;
case "jaw":a=["bite","peck","warn","feed"].includes(name)?-.22*pulse:0;break;
case "wing":axis=[0,0,1];a=b.side*(name==="warn"?.30*pulse:name==="defend"?.40*pulse:.022*cy);break;
case "tail":a=.06*cy;break;
case "pelvis":axis=[0,0,1];a=gait?.035*cy:0;break;
case "chest":a=gait?.04*cy:name==="recover"?.06*pulse:0;break;}
vals.push(...mul(axis,Math.sin(a/2)),Math.cos(a/2));}let output=acc(new Float32Array(vals),"VEC4",count,5126);channels.push({sampler:samplers.length,target:{node:j,path:"rotation"}});samplers.push({input,output,interpolation:"LINEAR"});}animations.push({name,samplers,channels});}
for(const node of nodes)if(!node.children.length)delete node.children;const meshNode=nodes.length;nodes.push({name:id+"_mesh",mesh:0,skin:0});const g={asset:{version:"2.0",generator:"WILDHAVEN P05 batch38"},scene:0,scenes:[{nodes:[0,meshNode]}],nodes,meshes:[{name:id,primitives:[{attributes,indices,material:0}]}],skins:[{name:id+"_rig",joints:B.map((_,i)=>i),skeleton:0,inverseBindMatrices}],materials:[{name:"Species vertex pigments",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:.85},doubleSided:true}],animations,accessors,bufferViews:views,buffers:[{byteLength:bytes}]};const json=Uint8Array.from(JSON.stringify(g),s=>s.charCodeAt(0)),jp=(4-json.length%4)%4,bp=(4-bytes%4)%4,total=28+json.length+jp+bytes+bp,out=new Uint8Array(total),dv=new DataView(out.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,total,true);dv.setUint32(12,json.length+jp,true);dv.setUint32(16,0x4e4f534a,true);out.set(json,20);out.fill(32,20+json.length,20+json.length+jp);let off=20+json.length+jp;dv.setUint32(off,bytes+bp,true);dv.setUint32(off+4,0x004e4942,true);off+=8;for(const ch of chunks){out.set(ch,off);off+=ch.length;}
if([...P,...N,...C].some(v=>!Number.isFinite(v))||I.some(v=>v<0||v>=V)||J.some(v=>v<0||v>=B.length)||W.length!==V*4||dv.getUint32(8,true)!==out.length)throw Error("invalid "+id);for(let i=0;i<W.length;i+=4)if(Math.abs(W[i]+W[i+1]+W[i+2]+W[i+3]-1)>1e-6||W[i]<0||W[i+1]<0)throw Error("weights");
return {out,stats:{vertices:V,triangles:I.length/3,joints:B.length,clips,bytes:total,rig_signature:JSON.stringify(B.map(b=>[b.name,b.at,b.parent]))}};
}
function verify(out){const v=new DataView(out.buffer,out.byteOffset,out.byteLength);if(v.getUint32(0,true)!==0x46546c67||v.getUint32(4,true)!==2||v.getUint32(8,true)!==out.length||v.getUint32(16,true)!==0x4e4f534a)throw Error("GLB header");const jl=v.getUint32(12,true);let js="";for(let i=20;i<20+jl;i+=8192)js+=String.fromCharCode(...out.subarray(i,Math.min(i+8192,20+jl)));const j=JSON.parse(js);const bo=28+jl,bl=v.getUint32(20+jl,true);if(v.getUint32(24+jl,true)!==0x004e4942||bo+bl!==out.length||j.buffers[0].byteLength>bl)throw Error("binary bounds");const width={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16},size={5123:2,5125:4,5126:4};for(const bv of j.bufferViews)if(bv.byteOffset<0||bv.byteOffset%4!==0||bv.byteOffset+bv.byteLength>j.buffers[0].byteLength)throw Error("view bounds");for(const a of j.accessors){const bv=j.bufferViews[a.bufferView];if(!bv||a.count*width[a.type]*size[a.componentType]+(a.byteOffset||0)>bv.byteLength)throw Error("accessor bounds");}const prim=j.meshes[0].primitives[0];const pos=j.accessors[prim.attributes.POSITION],norm=j.accessors[prim.attributes.NORMAL],nv=j.bufferViews[norm.bufferView];if(pos.count!==norm.count)throw Error("attribute count");for(let i=0;i<norm.count;i++){let len=0;for(let k=0;k<3;k++)len+=v.getFloat32(bo+nv.byteOffset+i*12+k*4,true)**2;if(Math.abs(len-1)>1e-5)throw Error("normal");}for(const a of j.animations)for(const ch of a.channels){const sam=a.samplers[ch.sampler],ac=j.accessors[sam.output],bv=j.bufferViews[ac.bufferView],ti=j.accessors[sam.input],tv=j.bufferViews[ti.bufferView];if(ti.count!==ac.count)throw Error("key count");let prev=-1;for(let i=0;i<ac.count;i++){let tm=v.getFloat32(bo+tv.byteOffset+i*4,true);if(!Number.isFinite(tm)||tm<=prev)throw Error("time");prev=tm;let norm=0;for(let q=0;q<4;q++)norm+=v.getFloat32(bo+bv.byteOffset+i*16+q*4,true)**2;if(Math.abs(norm-1)>1e-5)throw Error("quaternion");}}}



// Verify serialized skin and topology rather than only generator-side arrays.
function verifySkin(out){const v=new DataView(out.buffer,out.byteOffset,out.byteLength),jl=v.getUint32(12,true);let str="";for(let i=20;i<20+jl;i+=8192)str+=String.fromCharCode(...out.subarray(i,Math.min(i+8192,20+jl)));const g=JSON.parse(str),bo=28+jl,p=g.meshes[0].primitives[0],a=g.accessors;const addr=(id)=>bo+g.bufferViews[a[id].bufferView].byteOffset+(a[id].byteOffset||0),N=a[p.attributes.POSITION].count,J=a[p.attributes.JOINTS_0],W=a[p.attributes.WEIGHTS_0],jc=g.skins[0].joints.length;
if(J.count!==N||W.count!==N||a[g.skins[0].inverseBindMatrices].count!==jc||g.animations.length!==14)throw Error("skin count");
for(let i=0;i<N;i++){let sum=0;for(let j=0;j<4;j++){let w=v.getFloat32(addr(p.attributes.WEIGHTS_0)+16*i+4*j,true),k=v.getUint16(addr(p.attributes.JOINTS_0)+8*i+2*j,true);if(!Number.isFinite(w)||w<0||w>1||k>=jc)throw Error("skin value");sum+=w;}if(Math.abs(sum-1)>1e-5)throw Error("skin normalized");}
const ix=a[p.indices],start=addr(p.indices);if(ix.count%3)throw Error("triangle count");for(let i=0;i<ix.count;i+=3){let x=v.getUint32(start+4*i,true),y=v.getUint32(start+4*i+4,true),z=v.getUint32(start+4*i+8,true);if(x>=N||y>=N||z>=N||x===y||x===z||y===z)throw Error("triangle index");}
return {min:a[p.attributes.POSITION].min,max:a[p.attributes.POSITION].max};}



for(const id of ["raphus_cucullatus","aepyornis_maximus","dinornis_robustus"]){let last=Infinity,rig,bounds0;for(let l=0;l<3;l++){const {out,stats}=generate(id,l);verify(out);const bounds=verifySkin(out);if(stats.triangles>=last||rig&&stats.rig_signature!==rig)throw Error("LOD rig");if(bounds0)for(let k=0;k<3;k++)if(Math.abs(bounds.min[k]-bounds0.min[k])>.12||Math.abs(bounds.max[k]-bounds0.max[k])>.12)throw Error("LOD bounds");last=stats.triangles;rig=stats.rig_signature;bounds0??=bounds;writeFileSync(new URL(id+(l?"_lod"+l:"")+".glb",import.meta.url),out);console.log(id,l,stats.triangles);}}
