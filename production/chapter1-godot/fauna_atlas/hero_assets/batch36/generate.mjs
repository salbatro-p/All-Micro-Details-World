import {writeFileSync} from "node:fs";


function generate(id,l){
// Illustrative dimensions in metres; not specimen measurements.
const cfg={
parasaurolophus_walkeri:[2.65,2.10,1.75,.65,.92,1.02,.53,.33,3.65,[.37,.46,.32]],
edmontosaurus_annectens:[3.02,2.43,2.02,.78,1.08,1.12,.65,.40,4.25,[.42,.38,.25]],
maiasaura_peeblesorum:[2.48,1.93,1.69,.62,.89,.94,.49,.31,3.32,[.48,.34,.24]],
iguanodon_bernissartensis:[2.73,2.26,1.78,.69,.96,.85,.55,.36,3.57,[.31,.43,.38]]
}[id];if(!cfg)throw Error("unknown species");
const [H,F,L,w,d,reach,sk,limb,tailLen,fur]=cfg;
const para=id.startsWith("parasaurolophus"),ed=id.startsWith("edmontosaurus"),maia=id.startsWith("maiasaura"),ig=id.startsWith("iguanodon"),n=[24,14,8][l],m=[15,9,5][l],tau=2*Math.PI;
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


const hip=[0,H,-L*.49],mid=[0,(H+F)/2+.10*d,0],shoulder=[0,F,L*.58],root=bone("root",[0,0,0]),pelvis=bone("pelvis",hip,root,"spine"),spine=bone("spine",mid,pelvis,"spine",.5),chest=bone("chest",shoulder,spine,"spine",1);
const dark=mul(fur,.68),skin=mul(fur,.83),belly=fur.map((x,i)=>Math.min(1,x+.12)),beak=ig?[.31,.27,.19]:[.38,.30,.19],claw=[.20,.18,.14],black=[.012,.012,.009];
tube([[0,H,-L*.98],hip,mid,shoulder,[0,F,L*.92]],[pelvis,pelvis,spine,chest,chest],[[.22*w,.30*d],[.92*w,.90*d],[w,d],[.73*w,.78*d],[.37*w,.43*d]],fur,true);
const np=[],nj=[];let par=chest;
for(let i=0;i<6;i++){const f=i/5,at=[0,F+.13*d+.49*d*Math.sin(f*Math.PI*.72),L*.73+reach*f];np.push(at);par=bone("neck_"+i,at,par,"neck",i*.25);nj.push(par);}
tube(np,nj,np.map((_,i)=>{let f=i/5,r=sk*(.80-.37*f);return [r*.80,r*1.13];}),fur,true);
const hp=add(np.at(-1),[0,.07*sk,.14*sk]),head=bone("head",hp,nj.at(-1),"head"),jaw=bone("jaw",add(hp,[0,-sk*.24,.11*sk]),head,"jaw");
ell(hp,[sk*.55,sk*.59,sk*.78],head,fur,[0,0,1],true);
const muzzle=add(hp,[0,-sk*.17,sk*.76]),tip=add(hp,[0,-sk*.24,sk*(ed?1.71:ig?1.18:1.43)]),bw=sk*(ed?.62:ig?.31:.49);
tube([hp,muzzle,tip],[head,head,head],[[sk*.48,sk*.36],[bw*.78,sk*.24],[bw,sk*.14]],fur,true);
ell(tip,[bw,sk*.145,sk*.20],head,beak);
const jawEnd=add(tip,[0,-sk*.18,-sk*.04]);
tube([add(hp,[0,-sk*.26,sk*.06]),add(muzzle,[0,-sk*.20,0]),jawEnd],[jaw,jaw,jaw],[[sk*.42,sk*.14],[bw*.85,sk*.105],[bw*.87,sk*.065]],skin);
ell(jawEnd,[bw*.85,sk*.074,sk*.15],jaw,beak);
if(para){ // Cranial crest is one continuous tapered, backward-projecting tube.
const a=add(hp,[0,sk*.43,sk*.22]),b=add(hp,[0,sk*.95,-sk*.25]),c=add(hp,[0,sk*1.48,-sk*1.12]),e=add(hp,[0,sk*1.45,-sk*2.45]),f=add(hp,[0,sk*1.19,-sk*2.78]);
tube([a,b,c,e,f],[head,head,head,head,head],[[sk*.30,sk*.34],[sk*.25,sk*.29],[sk*.20,sk*.22],[sk*.13,sk*.15],[sk*.035,sk*.05]],[.54,.30,.17],true,[9,5,3][l]);}
if(maia){ell(add(hp,[0,sk*.55,sk*.09]),[sk*.29,sk*.22,sk*.38],head,[.55,.32,.20],[0,0,1],true);}
for(const side of [-1,1]){const e=add(hp,[side*sk*.47,sk*.14,sk*.22]);
ell(add(e,[side*sk*.04,0,0]),[sk*.097,sk*.115,sk*.12],head,[.59,.40,.14]);
ell(add(e,[side*sk*.102,0,sk*.023]),[sk*.055,sk*.070,sk*.074],head,black);
ell(add(e,[0,sk*.105,-sk*.02]),[sk*.15,sk*.058,sk*.15],head,dark);
ell(add(muzzle,[side*bw*.67,sk*.14,sk*.12]),[sk*.061,sk*.037,sk*.085],head,black);
}
function point(a,b,r,j,col){tube([a,add(a,mul(sub(b,a),.53)),b],[j,j,j],[[r,r*.85],[r*.56,r*.48],[.004,.004]],col,true,[5,3,2][l],[12,8,5][l]);}
for(const front of [false,true])for(const side of [-1,1]){
const y=front?F:H,z=L*(front?.57:-.49),x=side*w*(front?.57:.68),r=limb*(front?(ig?.69:.55):1.12),phase=front?(side===1?Math.PI*.72:Math.PI*1.72):(side===1?0:Math.PI),parent=front?chest:pelvis;
const a=[x,y-.21*d,z],b=[x*(front?1.10:1.06),y*(front?.54:.55),z+(front?-.28:.39)*d],cc=[x*(front?1.02:.98),y*(front?.18:.21),z+(front?.02:-.22)*d],dd=[x*(front?1.02:.98),r*.55,z+(front?.17:-.06)*d];
const j1=bone((front?"fore":"hind")+"_upper_"+side,a,parent,front?"fore_upper":"hind_upper",phase,side),j2=bone((front?"fore":"hind")+"_lower_"+side,b,j1,front?"fore_lower":"hind_lower",phase+.73,side),j3=bone("ankle_"+front+"_"+side,cc,j2,front?"fore_ankle":"hind_ankle",phase+1.1,side),j4=bone("foot_"+front+"_"+side,dd,j3,"paw",phase,side);
ell(add(a,[0,-.17*d,0]),[r*(front?1.25:1.67),d*(front?.29:.46),r*(front?1.27:1.69)],j1,fur,[0,1,0],true);
tube([a,b,cc,dd],[j1,j2,j3,j4],[[r*1.28,r*1.34],[r*.83,r*.92],[r*.52,r*.69],[r*.76,r*.70]],fur,true);
ell(dd,[r*.80,r*.55,r*(front?.85:1.16)],j4,skin);
const toes=3;
for(let k=0;k<toes;k++){const offset=(k-1)*r*.44,at=add(dd,[offset,-r*.12,r*(front?.65:.90)]),end=add(at,[offset*.20,-r*.30,r*(front?.33:.51)]);
tube([at,end],[j4,j4],[[r*.21,r*.19],[r*.15,r*.10]],skin,false,[4,3,2][l],[12,8,5][l]);ell(end,[r*.17,r*.12,r*.25],j4,claw);}
if(front&&ig){let a0=add(dd,[-side*r*.67,r*.12,r*.03]),b0=add(dd,[-side*r*1.38,r*.92,r*.19]);point(a0,b0,r*.22,j4,beak);}
}
const tp=[],tj=[];par=pelvis;
for(let i=0;i<13;i++){const f=i/12,at=[0,H+.06*d-H*.22*f+.07*d*Math.sin(Math.PI*f),-L*.77-tailLen*f];tp.push(at);par=bone("tail_"+i,at,par,"tail",i*.39);tj.push(par);}
tube(tp,tj,tp.map((_,i)=>{let f=i/12,r=w*.58*Math.pow(1-f,1.38)+.009;return [r,r*(ed?1.66:1.48)];}),fur,true,[5,3,2][l]);
// Distinct dorsal bands and countershaded ventral skin, generated in world anatomy coordinates.
for(let i=0;i<P.length/3;i++){const x=P[3*i],y=P[3*i+1],z=P[3*i+2];let dorsal=smooth((H+F)/2-.18*d,(H+F)/2+.60*d,y),bar=0;
if(para)bar=.20*Math.pow(Math.max(0,Math.cos(z*4.5+Math.abs(x)*2.8)),3);
else if(ed)bar=.15*Math.pow(Math.max(0,Math.sin(z*3.0+y*2.5)),4);
else if(maia)bar=.24*Math.pow(Math.max(0,Math.sin(z*5.2+y*2.1)),4);
else bar=.19*Math.pow(Math.max(0,Math.cos(z*4.1-y*3)),3);
let factor=1-dorsal*(.14+bar);
if(Math.abs(z)<L*.9&&y>(H+F)/2-.75*d&&y<(H+F)/2-.36*d)factor+=.11;
for(let k=0;k<3;k++)C[4*i+k]=Math.min(1,C[4*i+k]*factor);}
const V=P.length/3,min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];for(let i=0;i<P.length;i++){min[i%3]=Math.min(min[i%3],P[i]);max[i%3]=Math.max(max[i%3],P[i]);}
const chunks=[],views=[],accessors=[];let bytes=0;function acc(arr,type,count,componentType,target,extra={}){const pad=(4-bytes%4)%4;if(pad){chunks.push(new Uint8Array(pad));bytes+=pad;}const data=new Uint8Array(arr.buffer,arr.byteOffset,arr.byteLength),v=views.length;views.push({buffer:0,byteOffset:bytes,byteLength:data.length,...(target?{target}:{})});chunks.push(data);bytes+=data.length;const i=accessors.length;accessors.push({bufferView:v,componentType,count,type,...extra});return i;}
const attributes={POSITION:acc(new Float32Array(P),"VEC3",V,5126,34962,{min,max}),NORMAL:acc(new Float32Array(N),"VEC3",V,5126,34962),TEXCOORD_0:acc(new Float32Array(U),"VEC2",V,5126,34962),COLOR_0:acc(new Float32Array(C),"VEC4",V,5126,34962),JOINTS_0:acc(new Uint16Array(J),"VEC4",V,5123,34962),WEIGHTS_0:acc(new Float32Array(W),"VEC4",V,5126,34962)},indices=acc(new Uint32Array(I),"SCALAR",I.length,5125,34963),mat=[];for(const b of B)mat.push(1,0,0,0,0,1,0,0,0,0,1,0,-b.at[0],-b.at[1],-b.at[2],1);
const inverseBindMatrices=acc(new Float32Array(mat),"MAT4",B.length,5126),clips=["idle","walk","run","flee","alert","feed","defend","bite","drink","warn","charge","recover"],animations=[];
for(const name of clips){const fast=["run","flee","charge"].includes(name),gait=fast||name==="walk",dur=fast?(ed?1.55:ig?1.30:1.38):name==="walk"?(ed?2.45:ig?2.12:2.22):name==="feed"?3.8:name==="drink"?4.6:3.4,count=25,input=acc(new Float32Array(Array.from({length:count},(_,i)=>dur*i/(count-1))),"SCALAR",count,5126,undefined,{min:[0],max:[dur]}),channels=[],samplers=[];
for(let j=1;j<B.length;j++){const b=B[j];let vals=[];for(let k=0;k<count;k++){let t=k/(count-1),ph=tau*t+b.phase,cycle=Math.sin(ph),lift=Math.max(0,Math.sin(ph)),pulse=Math.sin(Math.PI*t)**2,a=0,axis=[1,0,0];switch(b.kind){
case "fore_upper":a=gait?(fast?-.18+.22*cycle:.18*cycle):.012*cycle;break;
case "fore_lower":a=gait?(fast?.31:.16)*lift:.007*cycle;break;
case "hind_upper":a=gait?(fast?.39:.23)*cycle:.011*cycle;break;
case "hind_lower":a=gait?(fast?.39:.20)*lift:.008*cycle;break;
case "fore_ankle":case "hind_ankle":a=gait?-(fast?.19:.11)*cycle:.006*cycle;break;
case "paw":a=gait?.05*cycle:0;break;
case "spine":a=gait?(fast?.035:.021)*cycle:name==="recover"?.035*pulse:.009*cycle;break;
case "neck":a=(name==="drink"?.15*pulse:name==="feed"?.09*pulse:name==="alert"?-.045*pulse:name==="warn"?-.055*pulse:0)+.009*cycle;break;
case "head":a=(name==="drink"?.24*pulse:name==="feed"?.10*pulse:name==="alert"?-.12*pulse:name==="warn"?-.17*pulse:name==="defend"&&ig?-.13*pulse:0)+.025*cycle;break;
case "jaw":a=(name==="feed"||name==="bite")?-.17*pulse*(.5+.5*Math.sin(tau*t*3)):name==="warn"?-.18*pulse:-.008*cycle;break;
case "tail":axis=[0,1,0];a=(gait?(fast?.032:.019):.012)*cycle+(name==="defend"?.055*pulse*Math.sin(b.phase):0);break;
default:a=.006*cycle;
}if(name==="defend"&&ig&&b.kind==="fore_upper")a-=.36*pulse;if(name==="defend"&&ig&&b.kind==="fore_lower")a+=.26*pulse;
vals.push(...mul(axis,Math.sin(a/2)),Math.cos(a/2));}let output=acc(new Float32Array(vals),"VEC4",count,5126);channels.push({sampler:samplers.length,target:{node:j,path:"rotation"}});samplers.push({input,output,interpolation:"LINEAR"});}animations.push({name,samplers,channels});}
for(const node of nodes)if(!node.children.length)delete node.children;const meshNode=nodes.length;nodes.push({name:id+"_mesh",mesh:0,skin:0});const g={asset:{version:"2.0",generator:"WILDHAVEN P05 batch36"},scene:0,scenes:[{nodes:[0,meshNode]}],nodes,meshes:[{name:id,primitives:[{attributes,indices,material:0}]}],skins:[{name:id+"_rig",joints:B.map((_,i)=>i),skeleton:0,inverseBindMatrices}],materials:[{name:"Species vertex pigments",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:.85},doubleSided:true}],animations,accessors,bufferViews:views,buffers:[{byteLength:bytes}]};const json=Uint8Array.from(JSON.stringify(g),s=>s.charCodeAt(0)),jp=(4-json.length%4)%4,bp=(4-bytes%4)%4,total=28+json.length+jp+bytes+bp,out=new Uint8Array(total),dv=new DataView(out.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,total,true);dv.setUint32(12,json.length+jp,true);dv.setUint32(16,0x4e4f534a,true);out.set(json,20);out.fill(32,20+json.length,20+json.length+jp);let off=20+json.length+jp;dv.setUint32(off,bytes+bp,true);dv.setUint32(off+4,0x004e4942,true);off+=8;for(const ch of chunks){out.set(ch,off);off+=ch.length;}
if([...P,...N,...C].some(v=>!Number.isFinite(v))||I.some(v=>v<0||v>=V)||J.some(v=>v<0||v>=B.length)||W.length!==V*4||dv.getUint32(8,true)!==out.length)throw Error("invalid "+id);for(let i=0;i<W.length;i+=4)if(Math.abs(W[i]+W[i+1]+W[i+2]+W[i+3]-1)>1e-6||W[i]<0||W[i+1]<0)throw Error("weights");
return {out,stats:{vertices:V,triangles:I.length/3,joints:B.length,clips,bytes:total,rig_signature:JSON.stringify(B.map(b=>[b.name,b.at,b.parent]))}};
}
function verify(out){const v=new DataView(out.buffer,out.byteOffset,out.byteLength);if(v.getUint32(0,true)!==0x46546c67||v.getUint32(4,true)!==2||v.getUint32(8,true)!==out.length||v.getUint32(16,true)!==0x4e4f534a)throw Error("GLB header");const jl=v.getUint32(12,true);let js="";for(let i=20;i<20+jl;i+=8192)js+=String.fromCharCode(...out.subarray(i,Math.min(i+8192,20+jl)));const j=JSON.parse(js);const bo=28+jl,bl=v.getUint32(20+jl,true);if(v.getUint32(24+jl,true)!==0x004e4942||bo+bl!==out.length||j.buffers[0].byteLength>bl)throw Error("binary bounds");const width={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16},size={5123:2,5125:4,5126:4};for(const bv of j.bufferViews)if(bv.byteOffset<0||bv.byteOffset%4!==0||bv.byteOffset+bv.byteLength>j.buffers[0].byteLength)throw Error("view bounds");for(const a of j.accessors){const bv=j.bufferViews[a.bufferView];if(!bv||a.count*width[a.type]*size[a.componentType]+(a.byteOffset||0)>bv.byteLength)throw Error("accessor bounds");}const prim=j.meshes[0].primitives[0];const pos=j.accessors[prim.attributes.POSITION],norm=j.accessors[prim.attributes.NORMAL],nv=j.bufferViews[norm.bufferView];if(pos.count!==norm.count)throw Error("attribute count");for(let i=0;i<norm.count;i++){let len=0;for(let k=0;k<3;k++)len+=v.getFloat32(bo+nv.byteOffset+i*12+k*4,true)**2;if(Math.abs(len-1)>1e-5)throw Error("normal");}for(const a of j.animations)for(const ch of a.channels){const sam=a.samplers[ch.sampler],ac=j.accessors[sam.output],bv=j.bufferViews[ac.bufferView],ti=j.accessors[sam.input],tv=j.bufferViews[ti.bufferView];if(ti.count!==ac.count)throw Error("key count");let prev=-1;for(let i=0;i<ac.count;i++){let tm=v.getFloat32(bo+tv.byteOffset+i*4,true);if(!Number.isFinite(tm)||tm<=prev)throw Error("time");prev=tm;let norm=0;for(let q=0;q<4;q++)norm+=v.getFloat32(bo+bv.byteOffset+i*16+q*4,true)**2;if(Math.abs(norm-1)>1e-5)throw Error("quaternion");}}}



// Verify serialized skin and topology rather than only generator-side arrays.
function verifySkin(out){const v=new DataView(out.buffer,out.byteOffset,out.byteLength),jl=v.getUint32(12,true);let str="";for(let i=20;i<20+jl;i+=8192)str+=String.fromCharCode(...out.subarray(i,Math.min(i+8192,20+jl)));const g=JSON.parse(str),bo=28+jl,p=g.meshes[0].primitives[0],a=g.accessors;const addr=(id)=>bo+g.bufferViews[a[id].bufferView].byteOffset+(a[id].byteOffset||0),N=a[p.attributes.POSITION].count,J=a[p.attributes.JOINTS_0],W=a[p.attributes.WEIGHTS_0],jc=g.skins[0].joints.length;
if(J.count!==N||W.count!==N||a[g.skins[0].inverseBindMatrices].count!==jc||g.animations.length!==12)throw Error("skin count");
for(let i=0;i<N;i++){let sum=0;for(let j=0;j<4;j++){let w=v.getFloat32(addr(p.attributes.WEIGHTS_0)+16*i+4*j,true),k=v.getUint16(addr(p.attributes.JOINTS_0)+8*i+2*j,true);if(!Number.isFinite(w)||w<0||w>1||k>=jc)throw Error("skin value");sum+=w;}if(Math.abs(sum-1)>1e-5)throw Error("skin normalized");}
const ix=a[p.indices],start=addr(p.indices);if(ix.count%3)throw Error("triangle count");for(let i=0;i<ix.count;i+=3){let x=v.getUint32(start+4*i,true),y=v.getUint32(start+4*i+4,true),z=v.getUint32(start+4*i+8,true);if(x>=N||y>=N||z>=N||x===y||x===z||y===z)throw Error("triangle index");}
return {min:a[p.attributes.POSITION].min,max:a[p.attributes.POSITION].max};}

// CLI
for(const id of ["parasaurolophus_walkeri","edmontosaurus_annectens","maiasaura_peeblesorum","iguanodon_bernissartensis"]){let prev=Infinity,sig,extent;for(let l=0;l<3;l++){const {out,stats}=generate(id,l);verify(out);const bounds=verifySkin(out);if(stats.triangles>=prev||(sig&&sig!==stats.rig_signature))throw Error("LOD incompatible");if(extent)for(let k=0;k<3;k++){if(Math.abs(bounds.min[k]-extent.min[k])>.18||Math.abs(bounds.max[k]-extent.max[k])>.18)throw Error("LOD extent");}else extent=bounds;prev=stats.triangles;sig=stats.rig_signature;writeFileSync(new URL(id+(l?"_lod"+l:"")+".glb",import.meta.url),out);console.log(id,l,stats.triangles);}}
