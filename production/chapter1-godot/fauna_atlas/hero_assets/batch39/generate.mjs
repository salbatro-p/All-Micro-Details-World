import {writeFileSync} from "node:fs";
function generate(id,l){
// Art dimensions and pigmentation are illustrative, not measured fossil reconstructions.
const insect=id==="meganeura_monyi",sail=id==="dimetrodon_grandis";
if(!insect&&!sail&&id!=="inostrancevia_alexandri")throw Error("unknown species");
const fur=insect?[.23,.30,.18]:sail?[.34,.32,.24]:[.38,.30,.23],n=[20,12,7][l],m=[13,8,5][l],tau=2*Math.PI;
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




const root=bone("root",[0,0,0]),dark=mul(fur,.56),boneColor=[.78,.70,.53],black=[.012,.015,.011];
function taper(a,b,r,j,col){tube([a,add(a,mul(sub(b,a),.52)),b],[j,j,j],[[r,r],[r*.66,r*.62],[.001,.001]],col,false,[5,3,2][l],[10,7,5][l]);}
if(insect){
 const y=.115,thorax=bone("thorax",[0,y,0],root,"thorax"),head=bone("head",[0,y,.085],thorax,"head"),jaw=bone("mandibles",[0,y-.016,.117],head,"jaw");
 ell([0,y,0],[.045,.051,.084],thorax,fur,[0,0,1],true);
 ell([0,y,.087],[.043,.038,.033],head,mul(fur,1.25));
 for(const side of [-1,1]){
 let eye=[side*.034,y+.012,.101];ell(eye,[.023,.027,.024],head,[.14,.21,.18],[0,0,1],true);
 taper([side*.014,y-.016,.115],[side*.005,y-.025,.146],.008,jaw,dark);
 taper([side*.017,y+.027,.108],[side*.026,y+.057,.132],.002,head,dark);
 }
 let par=thorax;
 for(let i=0;i<10;i++){let z=-.061-.026*i,at=[0,y-.002*i,z],j=bone("abdomen_"+i,at,par,"abdomen",i*.34);par=j;let rr=.025*(1-.065*i);ell(at,[rr,rr*.86,.017],j,i%2?mul(fur,.79):fur,[0,0,1],true);if(i===9)for(const side of [-1,1])taper(add(at,[side*.006,0,-.01]),add(at,[side*.010,0,-.031]),.003,j,dark);}
 for(const side of [-1,1]){
  for(let i=0;i<3;i++){let a=[side*.029,y-.019,.039-.033*i],b=add(a,[side*.067,-.038,.021-.015*i]),c=add(b,[-side*.016,-.046,.028]),d=add(c,[side*.019,-.006,.027]);let phase=i*Math.PI+(side>0?0:Math.PI),j=bone("leg_"+side+"_"+i,a,thorax,"thigh",phase,side),k=bone("tibia_"+side+"_"+i,b,j,"shin",phase,side),f=bone("tarsus_"+side+"_"+i,c,k,"foot",phase,side);tube([a,b,c,d],[j,k,f,f],[[.008,.007],[.006,.005],[.0035,.003],[.0014,.0014]],dark,true,[4,3,2][l],[10,7,5][l]);for(let q=0;q<3;q++){let p=add(b,mul(sub(c,b),(q+1)/4));taper(p,add(p,[side*.009,.003,.004]),.0018,k,dark);}}
  for(let pair=0;pair<2;pair++){
   const a=[side*.029,y+.031,.035-.067*pair],b=[side*(pair?.32:.35),y+.040,.012-.078*pair],j=bone("wing_"+side+"_"+pair,a,thorax,"wing",pair*.70,side),tip=bone("wing_tip_"+side+"_"+pair,add(a,mul(sub(b,a),.62)),j,"wingtip",pair*.70,side);
   const rows=[24,14,8][l],cols=[10,6,4][l],start=P.length/3;
   // Four individually attached, cambered and pigmented wing surfaces. Solid stylized review material.
   function pt(t,v){let p=add(a,mul(sub(b,a),t)),ch=(pair?.093:.075)*Math.pow(Math.sin(Math.PI*t),.73);p[2]+=ch*(v-.68);p[1]+=.012*Math.sin(Math.PI*v)*Math.sin(Math.PI*t);return p;}
   for(let i=0;i<=rows;i++)for(let k=0;k<=cols;k++){let t=i/rows,v=k/cols,p=pt(t,v),d1=sub(pt(Math.min(1,t+.002),v),pt(Math.max(0,t-.002),v)),d2=sub(pt(t,Math.min(1,v+.002)),pt(t,Math.max(0,v-.002))),no=cross(d1,d2);if(Math.hypot(...no)<1e-10)no=[0,1,0];if(no[1]<0)no=mul(no,-1);let shade=.82+.12*Math.sin(t*22+v*12)**2;vert(p,no,t,v,mul([.55,.65,.49],shade),j,tip,smooth(.35,.95,t));}
   grid(start,rows,cols);
   // Distinct leading edge and 3 radial veins using the same skin weights.
   for(const v of [.12,.48,.85]){let pts=[0,.22,.43,.64,.82,.99].map(t=>add(pt(t,v),[0,.0014,0]));tube(pts,[j,j,j,tip,tip,tip],pts.map((_,i)=>[.0017-.00021*i,.0017-.00021*i]),mul(fur,.76),false,[3,2,1][l],[7,6,5][l]);}
  }
 }
}else{
 const H=sail?.70:.90,L=sail?.86:.78,w=sail?.29:.26,d=sail?.32:.35,r=sail?.20:.23;
 const pelvis=bone("pelvis",[0,H,-L*.48],root,"pelvis"),chest=bone("chest",[0,H,L*.38],pelvis,"chest");
 tube([[0,H,-L*.85],[0,H,-L*.52],[0,H,0],[0,H+.03,L*.48],[0,H+.04,L*.77]],[pelvis,pelvis,chest,chest,chest],[[w*.34,d*.39],[w*.94,d*.86],[w,d],[w*.91,d*.91],[w*.54,d*.54]],fur,true);
 const neckPos=[0,H+.04,L*.63],neck=bone("neck",neckPos,chest,"neck"),hp=[0,H+(sail?.10:.25),L*1.00],head=bone("head",hp,neck,"head"),jaw=bone("jaw",add(hp,[0,-r*.45,r*.09]),head,"jaw");
 tube([neckPos,hp],[neck,head],[[r*.95,r*1.02],[r*.68,r*.84]],fur,true);
 ell(hp,[r*.80,r*1.04,r*1.12],head,fur,[0,0,1],true);
 let muzzle=add(hp,[0,-r*.10,r*(sail?1.40:1.13)]),nose=add(muzzle,[0,-r*.09,r*.62]);
 tube([hp,muzzle,nose],[head,head,head],[[r*.65,r*.72],[r*.56,r*.48],[r*.30,r*.30]],fur,true);
 tube([add(hp,[0,-r*.55,.02]),add(muzzle,[0,-r*.51,0]),add(nose,[0,-r*.36,-r*.06])],[jaw,jaw,jaw],[[r*.56,r*.23],[r*.48,r*.19],[r*.22,r*.10]],mul(fur,.65),true);
 for(const side of [-1,1]){
  let e=add(hp,[side*r*.73,r*.34,r*.34]);ell(e,[r*.16,r*.18,r*.16],head,[.64,.39,.12]);ell(add(e,[side*r*.10,0,.01]),[r*.078,r*.13,r*.10],head,black);
  ell(add(nose,[side*r*.26,r*.14,0]),[r*.08,r*.043,r*.09],head,black);
  for(let i=0;i<9;i++){let z=r*(.42+i*.15),x=side*r*(.54-.019*i),p=add(hp,[x,-r*.43,z]),len=r*((i===4||i===5)?(sail?.62:1.18):.23+.06*Math.sin(i));taper(p,add(p,[0,-len,-r*.06]),r*(i===4?.10:.055),head,boneColor);let q=add(p,[0,-r*.24,.02]);taper(q,add(q,[0,r*.19,0]),r*.04,jaw,boneColor);}
 }
 const tailPts=[],tailJs=[];let parent=pelvis;
 for(let i=0;i<9;i++){let t=i/8,at=[0,H-.14-.36*t,-L*.72-(sail?1.60:.87)*t];tailPts.push(at);parent=bone("tail_"+i,at,parent,"tail",i*.29);tailJs.push(parent);}
 tube(tailPts,tailJs,tailPts.map((_,i)=>{let a=.13*(1-i/9);return [a,a*.94]}),fur,true,[4,3,2][l]);
 for(const side of [-1,1])for(let f=0;f<2;f++){
  const front=f===0,z=front?L*.55:-L*.53,p=[side*w*.70,H-.13,z],k=[side*w*(sail?1.82:1.12),H*.55,z+(front?.13:-.16)],h=[side*w*(sail?1.95:1.08),H*.18,z+(front?-.02:.08)],a=[h[0],.075,h[2]+.13],phase=(side>0?0:Math.PI)+(front?0:Math.PI);
  const j=bone("upper_"+side+"_"+f,p,front?chest:pelvis,"thigh",phase,side),j2=bone("lower_"+side+"_"+f,k,j,"shin",phase+.6,side),j3=bone("ankle_"+side+"_"+f,h,j2,"ankle",phase,side),j4=bone("foot_"+side+"_"+f,a,j3,"foot",phase,side);
  tube([p,k,h,a],[j,j2,j3,j4],[[.15,.17],[.095,.11],[.067,.073],[.081,.075]],fur,true);
  ell(add(p,mul(sub(k,p),.28)),[.135,.15,Math.hypot(...sub(k,p))*.55],j,fur,sub(k,p),true);
  for(let i=0;i<5;i++){let v=i-2,b=add(a,[v*.031,-.020,.045]),q=add(b,[v*.009,-.014,.095-Math.abs(v)*.013]);tube([b,q],[j4,j4],[[.021,.019],[.014,.012]],fur,true,[3,2,1][l],[8,6,5][l]);taper(q,add(q,[0,-.012,.042]),.014,j4,dark);}
 }
 if(sail){
  // Single continuous dorsal sail with radiating spine ribs anchored to the torso.
  const rows=[42,24,12][l],cols=[12,7,4][l],start=P.length/3;
  function sp(t,v){let z=-L*.78+L*1.40*t,y=H+d*.78+.95*Math.pow(Math.sin(Math.PI*t),.76)*v;return [.009*Math.sin(t*14)*v,y,z];}
  for(let i=0;i<=rows;i++)for(let k=0;k<=cols;k++){let t=i/rows,v=k/cols,p=sp(t,v),j=t<.5?pelvis:chest,kj=t<.5?chest:pelvis,wgt=t<.5?t:1-t;vert(p,[1,0,0],t,v,mul([.60,.34,.20],.73+.19*Math.sin(t*53)**2+.12*v),j,kj,wgt);}
  grid(start,rows,cols);
  for(let i=1;i<17;i++){let t=i/17,a=sp(t,0),b=sp(t,.98),j=t<.5?pelvis:chest;for(const side of [-1,1])tube([add(a,[side*.013,0,0]),add(b,[side*.013,0,0])],[j,j],[[.018,.018],[.008,.008]],mul(fur,.74),true,[5,3,2][l],[8,6,5][l]);}
 }else{
  // Low dorsal ridge and robust cheek masses; no invented sail.
  for(const side of [-1,1])ell(add(hp,[side*r*.57,-r*.12,-r*.18]),[r*.47,r*.67,r*.75],head,mul(fur,.92),[0,0,1],true);
 }
}
const V=P.length/3,min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];for(let i=0;i<P.length;i++){min[i%3]=Math.min(min[i%3],P[i]);max[i%3]=Math.max(max[i%3],P[i]);}
const chunks=[],views=[],accessors=[];let bytes=0;function acc(arr,type,count,componentType,target,extra={}){const pad=(4-bytes%4)%4;if(pad){chunks.push(new Uint8Array(pad));bytes+=pad;}const data=new Uint8Array(arr.buffer,arr.byteOffset,arr.byteLength),v=views.length;views.push({buffer:0,byteOffset:bytes,byteLength:data.length,...(target?{target}:{})});chunks.push(data);bytes+=data.length;const i=accessors.length;accessors.push({bufferView:v,componentType,count,type,...extra});return i;}
const attributes={POSITION:acc(new Float32Array(P),"VEC3",V,5126,34962,{min,max}),NORMAL:acc(new Float32Array(N),"VEC3",V,5126,34962),TEXCOORD_0:acc(new Float32Array(U),"VEC2",V,5126,34962),COLOR_0:acc(new Float32Array(C),"VEC4",V,5126,34962),JOINTS_0:acc(new Uint16Array(J),"VEC4",V,5123,34962),WEIGHTS_0:acc(new Float32Array(W),"VEC4",V,5126,34962)},indices=acc(new Uint32Array(I),"SCALAR",I.length,5125,34963),mat=[];for(const b of B)mat.push(1,0,0,0,0,1,0,0,0,0,1,0,-b.at[0],-b.at[1],-b.at[2],1);
const inverseBindMatrices=acc(new Float32Array(mat),"MAT4",B.length,5126),clips=["idle","walk","run","flee","alert","feed","defend","bite","drink","warn","charge","recover","takeoff","flight","glide","land","bank_left","bank_right"],animations=[];
for(const name of clips){const gait=["walk","run","flee","charge"].includes(name),fast=["run","flee","charge"].includes(name),flying=insect&&["takeoff","flight","glide","land","bank_left","bank_right","flee"].includes(name),flap=flying&&name!=="glide",dur=flying?.8:gait?(fast?.85:1.7):3,count=33,input=acc(new Float32Array(Array.from({length:count},(_,i)=>dur*i/(count-1))),"SCALAR",count,5126,undefined,{min:[0],max:[dur]}),channels=[],samplers=[];
for(let j=1;j<B.length;j++){const b=B[j],vals=[];for(let k=0;k<count;k++){let t=k/(count-1),cy=Math.sin(tau*t+b.phase),pulse=Math.sin(Math.PI*t)**2,a=0,axis=[1,0,0];switch(b.kind){
case "thigh":a=flying?-.42:gait?(fast?.52:.29)*cy:0;break;
case "shin":a=flying?.62:gait?.38*Math.max(0,cy):0;break;
case "ankle":case "foot":a=gait?-.16*cy:0;break;
case "neck":a=["feed","drink"].includes(name)?.29*pulse:name==="alert"?-.15*pulse:.025*cy;break;
case "head":a=name==="bite"?.19*pulse:name==="alert"?-.08*pulse:.022*cy;break;
case "jaw":a=["bite","feed","warn","defend"].includes(name)?-(insect?.30:.62)*pulse:0;break;
case "tail":case "abdomen":axis=[0,1,0];a=(gait||flying?.075:.035)*cy;break;
case "wing":axis=[0,0,1];a=b.side*(flap?.68*Math.sin(tau*t*4+b.phase):.02*cy);break;
case "wingtip":axis=[0,0,1];a=b.side*(flap?.15*Math.sin(tau*t*4+b.phase-.7):0);break;
case "thorax":axis=[0,0,1];a=name==="bank_left"?.22*pulse:name==="bank_right"?-.22*pulse:0;break;
case "chest":a=name==="charge"?-.10*pulse:.025*cy;break;
case "pelvis":axis=[0,0,1];a=gait?.027*cy:0;break;}
vals.push(...mul(axis,Math.sin(a/2)),Math.cos(a/2));}let output=acc(new Float32Array(vals),"VEC4",count,5126);channels.push({sampler:samplers.length,target:{node:j,path:"rotation"}});samplers.push({input,output,interpolation:"LINEAR"});}animations.push({name,samplers,channels});}
for(const node of nodes)if(!node.children.length)delete node.children;const meshNode=nodes.length;nodes.push({name:id+"_mesh",mesh:0,skin:0});const g={asset:{version:"2.0",generator:"WILDHAVEN P05 batch39"},scene:0,scenes:[{nodes:[0,meshNode]}],nodes,meshes:[{name:id,primitives:[{attributes,indices,material:0}]}],skins:[{name:id+"_rig",joints:B.map((_,i)=>i),skeleton:0,inverseBindMatrices}],materials:[{name:"Species vertex pigments",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:.85},doubleSided:true}],animations,accessors,bufferViews:views,buffers:[{byteLength:bytes}]};const json=Uint8Array.from(JSON.stringify(g),s=>s.charCodeAt(0)),jp=(4-json.length%4)%4,bp=(4-bytes%4)%4,total=28+json.length+jp+bytes+bp,out=new Uint8Array(total),dv=new DataView(out.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,total,true);dv.setUint32(12,json.length+jp,true);dv.setUint32(16,0x4e4f534a,true);out.set(json,20);out.fill(32,20+json.length,20+json.length+jp);let off=20+json.length+jp;dv.setUint32(off,bytes+bp,true);dv.setUint32(off+4,0x004e4942,true);off+=8;for(const ch of chunks){out.set(ch,off);off+=ch.length;}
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




for(const id of ["meganeura_monyi","dimetrodon_grandis","inostrancevia_alexandri"]){let last=Infinity,rig,bounds0;for(let l=0;l<3;l++){const {out,stats}=generate(id,l);verify(out);const bounds=verifySkin(out);if(stats.triangles>=last||rig&&stats.rig_signature!==rig)throw Error("LOD rig");if(bounds0)for(let k=0;k<3;k++)if(Math.abs(bounds.min[k]-bounds0.min[k])>.09||Math.abs(bounds.max[k]-bounds0.max[k])>.09)throw Error("LOD bounds");last=stats.triangles;rig=stats.rig_signature;bounds0??=bounds;writeFileSync(new URL(id+(l?"_lod"+l:"")+".glb",import.meta.url),out);console.log(id,l,stats.triangles);}}
