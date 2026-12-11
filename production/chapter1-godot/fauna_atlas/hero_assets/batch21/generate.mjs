// Deterministic candidate generator; run node generate.mjs from this directory.
import {writeFileSync} from "node:fs";
function generate(id,level){
const bee=id==="apis_mellifera",mantis=id==="mantis_religiosa",leaf=id==="atta_cephalotes",ant=!bee&&!mantis;
const n=[20,12,7][level],m=[14,8,5][level],tau=Math.PI*2;
const P=[],N=[],UV=[],C=[],J=[],W=[],I=[],bones=[],nodes=[],motion=[];
const add=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),mul=(a,s)=>a.map(v=>v*s),dot=(a,b)=>a.reduce((s,v,i)=>s+v*b[i],0),unit=a=>mul(a,1/(Math.hypot(...a)||1)),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]];
function bone(name,at,parent=-1,kind="",side=0,phase=0){const j=bones.length;bones.push({name,at,parent,kind,side,phase});nodes.push({name,translation:parent<0?at:sub(at,bones[parent].at),children:[]});if(parent>=0)nodes[parent].children.push(j);return j;}
const root=bone("body_root",[0,0,0]);
const dark=bee?[.12,.075,.028]:mantis?[.12,.24,.045]:leaf?[.22,.055,.028]:[.19,.032,.014],body=bee?[.72,.37,.065]:mantis?[.31,.48,.12]:leaf?[.53,.17,.072]:[.65,.19,.075],accent=bee?[.93,.64,.16]:mantis?[.61,.7,.25]:[.34,.085,.036],eye=[.018,.024,.019],wing=[.56,.70,.62];
function vert(pos,norm,u,v,color,j){const i=P.length/3;P.push(...pos);N.push(...unit(norm));UV.push(u,v);C.push(...color,1);J.push(j,0,0,0);W.push(1,0,0,0);return i;}
function surface(center,radii,j,color,axis=[0,0,1],pattern=null,nn=n,mm=m){
 const z=unit(axis),x=unit(cross(Math.abs(z[1])>.93?[1,0,0]:[0,1,0],z)),y=cross(z,x);
 const start=P.length/3;
 for(let a=0;a<=mm;a++){const t=Math.PI*a/mm;for(let b=0;b<=nn;b++){const f=tau*b/nn,u=Math.sin(t)*Math.cos(f),v=Math.sin(t)*Math.sin(f),w=Math.cos(t);const pos=add(center,add(mul(x,u*radii[0]),add(mul(y,v*radii[1]),mul(z,w*radii[2]))));const normal=add(mul(x,u/radii[0]),add(mul(y,v/radii[1]),mul(z,w/radii[2])));const col=pattern?pattern(t,f):color;vert(pos,normal,b/nn,a/mm,col,j);}}
 for(let a=0;a<mm;a++)for(let b=0;b<nn;b++){const q=start+a*(nn+1)+b,k=q+nn+1;if(a>0)I.push(q,k,q+1);if(a<mm-1)I.push(q+1,k,k+1);}
}
function segment(a,b,r1,r2,j,color,nn=Math.max(5,n-4)){const d=sub(b,a),z=unit(d),x=unit(cross(Math.abs(z[1])>.93?[1,0,0]:[0,1,0],z)),y=cross(z,x),start=P.length/3;for(let k=0;k<3;k++){const t=k/2,r=r1*(1-t)+r2*t;for(let i=0;i<=nn;i++){const f=tau*i/nn,norm=add(mul(x,Math.cos(f)),mul(y,Math.sin(f)));vert(add(add(a,mul(d,t)),mul(norm,r)),norm,i/nn,t,color,j);}}for(let k=0;k<2;k++)for(let i=0;i<nn;i++){const q=start+k*(nn+1)+i,r=q+nn+1;I.push(q,q+1,r,q+1,r+1,r);}}
const y=mantis?.28:.20,thor=[0,y,0],head=[0,y+(mantis?.12:.025),mantis?.34:.22],abd=[0,y-.015,mantis?-.35:-.29];
const th=bone("thorax",thor,root,"breath"),hd=bone("head",head,th,"head"),ab=bone("abdomen",abd,th,"breath");
surface(thor,mantis?[.061,.063,.27]:bee?[.115,.11,.16]:[.085,.08,.14],th,body);
surface(abd,mantis?[.10,.09,.29]:bee?[.14,.13,.28]:leaf?[.14,.115,.19]:[.108,.10,.16],ab,body,[0,0,1],bee?(t,f)=>Math.cos(t*9)>-.15?accent:dark:mantis?(t,f)=>Math.sin(t*15)>.72?accent:body:null);
if(ant){surface([0,y,-.12],[.055,.055,.075],th,dark);surface([0,y-.005,-.19],[.052,.05,.060],ab,body);}
surface(head,mantis?[.108,.075,.074]:leaf?[.148,.115,.13]:bee?[.105,.10,.105]:[.095,.083,.09],hd,body);
for(const s of [-1,1]){
surface(add(head,[s*(leaf?.105:.077),.04,.045]),bee?[.048,.064,.038]:mantis?[.048,.045,.042]:[.025,.033,.025],hd,eye);
const aa=add(head,[s*.045,.055,.08]),bb=add(aa,[s*.07,.09,.07]),cc=add(bb,[s*(ant?.095:.055),.035,.09]);
const j1=bone("antenna_"+s+"_base",aa,hd,"antenna",s),j2=bone("antenna_"+s+"_tip",bb,j1,"antenna",s,1);
segment(aa,bb,.012,.008,j1,dark);segment(bb,cc,.008,.004,j2,dark);
if(ant||mantis){const jaw=add(head,[s*.06,-.045,.075]),tip=add(jaw,[s*.025,-.02,leaf?.11:.065]),j=bone("mandible_"+s,jaw,hd,"jaw",s);segment(jaw,tip,leaf?.039:.022,.008,j,dark);segment(tip,add(tip,[-s*.045,0,.025]),.012,.004,j,dark);}
for(let k=0;k<3;k++){
 const z=mantis?[.19,.02,-.15][k]:[.10,0,-.10][k],a=[s*(mantis?.045:.065),y-.025,z],front=mantis&&k===0;
 const b=front?[s*.14,y+.10,z+.19]:[s*(bee?.22:.24),y+.045,z+(1-k)*.09],c=front?[s*.16,y-.025,z+.34]:[s*(mantis?.39:.32),.045,z+(1-k)*.20],d=front?[s*.085,y+.06,z+.25]:[s*(mantis?.48:.39),.008,z+(1-k)*.25];
 const j1=bone("leg_"+s+"_"+k+"_coxa",a,th,"leg",s,k),j2=bone("leg_"+s+"_"+k+"_femur",b,j1,"knee",s,k),j3=bone("leg_"+s+"_"+k+"_tibia",c,j2,"foot",s,k);
 segment(a,b,front?.032:.025,front?.026:.018,j1,body);surface(b,[.023,.023,.023],j2,dark);segment(b,c,front?.035:.017,.012,j2,front?accent:dark);segment(c,d,.013,.005,j3,dark);
 if(front)for(let q=1;q<=4;q++){const t=q/5,v=add(b,mul(sub(c,b),t));segment(v,add(v,[-s*.04,-.025,.015]),.008,.001,j2,dark,5);}
 if(bee&&k===2){surface(add(b,mul(sub(c,b),.35)),[.032,.045,.065],j2,accent,sub(c,b));}
 }
 if(bee||mantis){for(let k=0;k<2;k++){const a=[s*.06,y+.08,-.025-k*.09],j=bone("wing_"+s+"_"+k,a,th,"wing",s,k);const end=add(a,[s*(bee?.39:.20),.01,bee?-.16-k*.06:-.46]);surface(add(a,mul(sub(end,a),.5)),[bee?.08:.065,.008,Math.hypot(...sub(end,a))*.55],j,bee?wing:accent,sub(end,a));if(level<2){for(let q=1;q<=3;q++){const target=add(a,mul(sub(end,a),q/4));segment(a,target,.004,.001,j,bee?[.24,.38,.30]:dark,5);}}}}
}
const min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];for(let i=0;i<P.length;i++) {const k=i%3;min[k]=Math.min(min[k],P[i]);max[k]=Math.max(max[k],P[i]);}
const chunks=[],views=[],accessors=[];let bytes=0;
function append(arr,target){const data=new Uint8Array(arr.buffer,arr.byteOffset,arr.byteLength);const pad=(4-bytes%4)%4;if(pad){chunks.push(new Uint8Array(pad));bytes+=pad;}const view=views.length;views.push({buffer:0,byteOffset:bytes,byteLength:data.length,...(target?{target}:{})});chunks.push(data);bytes+=data.length;return view;}
function accessor(arr,type,count,componentType,target,extra={}){const v=append(arr,target),i=accessors.length;accessors.push({bufferView:v,componentType,count,type,...extra});return i;}
const V=P.length/3,attr={POSITION:accessor(new Float32Array(P),"VEC3",V,5126,34962,{min,max}),NORMAL:accessor(new Float32Array(N),"VEC3",V,5126,34962),TEXCOORD_0:accessor(new Float32Array(UV),"VEC2",V,5126,34962),COLOR_0:accessor(new Float32Array(C),"VEC4",V,5126,34962),JOINTS_0:accessor(new Uint16Array(J),"VEC4",V,5123,34962),WEIGHTS_0:accessor(new Float32Array(W),"VEC4",V,5126,34962)},indices=accessor(new Uint32Array(I),"SCALAR",I.length,5125,34963);
const matrices=[];for(const b of bones){matrices.push(1,0,0,0,0,1,0,0,0,0,1,0,-b.at[0],-b.at[1],-b.at[2],1);}const ibm=accessor(new Float32Array(matrices),"MAT4",bones.length,5126);
const clips=["idle","walk","run","flee","alert","feed","defend",...(bee?["fly"]:mantis?["attack"]:[])],animations=[];
for(const name of clips){const speed=name==="run"||name==="flee"?.4:name==="fly"?.22:name==="walk"?.8:1.6;const count=9,times=Array.from({length:count},(_,i)=>speed*i/(count-1)),input=accessor(new Float32Array(times),"SCALAR",count,5126,undefined,{min:[0],max:[speed]});const samplers=[],channels=[];
for(let j=1;j<bones.length;j++){const b=bones[j];let amplitude=0,axis=[0,0,1],phase=b.phase*Math.PI+b.side*Math.PI/2;
switch(b.kind){case "leg":amplitude=["walk","run","flee"].includes(name)?(name==="walk"?.38:.62):name==="defend"?.18:.04;axis=[0,1,0];break;case "knee":case "foot":amplitude=["walk","run","flee"].includes(name)?.28:.045;axis=[0,0,1];break;case "wing":amplitude=name==="fly"?1.12:mantis?.025:.06;axis=[0,0,b.side];break;case "antenna":amplitude=name==="alert"?.38:.13;axis=[1,0,0];break;case "head":amplitude=name==="feed"?.30:name==="alert"?.14:.045;axis=[1,0,0];break;case "jaw":amplitude=["feed","attack","defend"].includes(name)?.45:.03;axis=[0,b.side,0];break;case "breath":amplitude=.035;axis=[1,0,0];break;}
if(mantis&&b.kind==="leg"&&b.phase===0&&name==="attack"){amplitude=.75;axis=[1,0,0];}
const values=[];for(let k=0;k<count;k++){const angle=amplitude*Math.sin(tau*k/(count-1)+phase);const s=Math.sin(angle/2);values.push(...mul(axis,s),Math.cos(angle/2));}const output=accessor(new Float32Array(values),"VEC4",count,5126);channels.push({sampler:samplers.length,target:{node:j,path:"rotation"}});samplers.push({input,output,interpolation:"LINEAR"});}
animations.push({name,samplers,channels});}
for(const node of nodes)if(!node.children.length)delete node.children;
const meshNode=nodes.length;nodes.push({name:id+"_surface",mesh:0,skin:0});
const gltf={asset:{version:"2.0",generator:"WILDHAVEN P05 batch21 parametric articulated arthropod candidates"},scene:0,scenes:[{nodes:[0,meshNode]}],nodes,meshes:[{name:id,primitives:[{attributes:attr,indices,material:0}]}],skins:[{name:id+"_rig",joints:bones.map((_,i)=>i),skeleton:0,inverseBindMatrices:ibm}],materials:[{name:"Pigmented cuticle / opaque wing review",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:.0,roughnessFactor:bee?.72:.48},doubleSided:true}],animations,accessors,bufferViews:views,buffers:[{byteLength:bytes}]};
const enc=s=>{const a=[];for(let i=0;i<s.length;i++)a.push(s.charCodeAt(i));return new Uint8Array(a);};
const json=enc(JSON.stringify(gltf)),jp=(4-json.length%4)%4,bp=(4-bytes%4)%4,total=12+8+json.length+jp+8+bytes+bp,out=new Uint8Array(total),dv=new DataView(out.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,total,true);dv.setUint32(12,json.length+jp,true);dv.setUint32(16,0x4e4f534a,true);out.set(json,20);out.fill(32,20+json.length,20+json.length+jp);let offset=20+json.length+jp;dv.setUint32(offset,bytes+bp,true);dv.setUint32(offset+4,0x004e4942,true);offset+=8;for(const c of chunks){out.set(c,offset);offset+=c.length;}
if(P.some(v=>!Number.isFinite(v))||N.some(v=>!Number.isFinite(v))||I.some(v=>v<0||v>=V)||J.some(v=>v<0||v>=bones.length)||W.length!==V*4||dv.getUint32(8,true)!==out.length)throw Error("invalid "+id);
return {out,stats:{vertices:V,triangles:I.length/3,joints:bones.length,clips,bytes:total,bounds:{min,max},material:"vertex-pigmented PBR; no baked texture maps"}};
}
for (const id of ["apis_mellifera","mantis_religiosa","atta_cephalotes","solenopsis_invicta"]) for (let level=0;level<3;level++){const {out,stats}=generate(id,level);const file=id+(level?"_lod"+level:"")+".glb";writeFileSync(new URL(file,import.meta.url),out);console.log(file,stats);}
