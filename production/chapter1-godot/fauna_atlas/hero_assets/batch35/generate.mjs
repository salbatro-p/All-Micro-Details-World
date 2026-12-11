import {writeFileSync} from "node:fs";

function generate(id,l){
// Dimensions are illustrative art scale, not scientific measurements.
// H,F,L = hips, shoulder, trunk half-length; w,d = transverse, vertical radius.
const cfg={
stegosaurus_stenops:[2.45,1.57,1.65,.68,.93, .86,.54,.32,3.05,[.34,.43,.28]],
kentrosaurus_aethiopicus:[1.53,.98,1.12,.43,.60,.55,.34,.22,2.10,[.48,.33,.20]],
ankylosaurus_magniventris:[1.55,1.42,1.60,1.08,.73,.64,.57,.31,2.30,[.36,.32,.24]],
euoplocephalus_tutus:[1.33,1.20,1.28,.82,.63,.53,.43,.27,1.83,[.28,.39,.34]]
}[id];if(!cfg)throw Error("unknown species");
const [H,F,L,w,d,reach,sk,limb,tailLen,fur]=cfg;
const steg=id.startsWith("stegosaurus"),kent=id.startsWith("kentrosaurus"),armored=!steg&&!kent,anky=id.startsWith("ankylosaurus"),n=[24,14,8][l],m=[14,9,5][l],tau=2*Math.PI;
// Legacy clip timing flags: slow heavy quadrupeds.
const titan=armored,brach=false,dip=false,apa=false;
const P=[],N=[],U=[],C=[],J=[],W=[],I=[],B=[],nodes=[];
const add=(a,b)=>a.map((v,i)=>v+b[i]),sub=(a,b)=>a.map((v,i)=>v-b[i]),mul=(a,s)=>a.map(v=>v*s),dot=(a,b)=>a.reduce((r,v,i)=>r+v*b[i],0),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],unit=a=>mul(a,1/(Math.hypot(...a)||1));
function bone(name,at,parent=-1,kind="",phase=0,side=0){const i=B.length;B.push({name,at,parent,kind,phase,side});nodes.push({name,translation:parent<0?at:sub(at,B[parent].at),children:[]});if(parent>=0)nodes[parent].children.push(i);return i;}
function vert(p,no,u,v,c,j,k=j,t=0){let i=P.length/3;P.push(...p);N.push(...unit(no));U.push(u,v);C.push(...c.map(x=>Math.max(0,Math.min(1,x))),1);J.push(j,k,0,0);W.push(1-t,t,0,0);return i;}
function tri(a,b,c){const q=P.slice(a*3,a*3+3),r=P.slice(b*3,b*3+3),s=P.slice(c*3,c*3+3),cr=cross(sub(r,q),sub(s,q));if(Math.hypot(...cr)<1e-10)return;const no=add(N.slice(a*3,a*3+3),add(N.slice(b*3,b*3+3),N.slice(c*3,c*3+3)));I.push(a,...(dot(cr,no)<0?[c,b]:[b,c]));}
function grid(s,rows,cols){for(let a=0;a<rows;a++)for(let b=0;b<cols;b++){let q=s+a*(cols+1)+b,k=q+cols+1;tri(q,k,q+1);tri(q+1,k,k+1);}}
function pigment(t,a){return mul(fur,.83+.13*Math.sin(a*19+t*9)+.055*Math.sin(a*37+t*53)+.04*Math.cos(t*80));}
function ell(c,r,j,col,axis=[0,0,1],pat=false,nn=n,mm=m){const z=unit(axis),x=unit(cross(Math.abs(z[1])>.94?[1,0,0]:[0,1,0],z)),y=cross(z,x),s=P.length/3;for(let a=0;a<=mm;a++){let t=Math.PI*a/mm;for(let b=0;b<=nn;b++){let f=tau*b/nn,h=[Math.sin(t)*Math.cos(f),Math.sin(t)*Math.sin(f),Math.cos(t)],p=add(c,add(mul(x,h[0]*r[0]),add(mul(y,h[1]*r[1]),mul(z,h[2]*r[2])))),no=add(mul(x,h[0]/r[0]),add(mul(y,h[1]/r[1]),mul(z,h[2]/r[2])));vert(p,no,b/nn,a/mm,pat?mul(col,.89+.08*Math.sin(t*31+f*11)+.035*Math.cos(t*61-f*29)):col,j);}}grid(s,mm,nn);}
function tube(points,joints,radii,col,pat=false,steps=[8,5,3][l],nn=n){let s=P.length/3,rows=(points.length-1)*steps;for(let k=0;k<=rows;k++){let f=k/steps,a=Math.min(points.length-2,Math.floor(f)),t=f-a,q=add(points[a],mul(sub(points[a+1],points[a]),t)),z=unit(sub(points[Math.min(a+2,points.length-1)],points[Math.max(0,a-1)])),x=unit(cross(Math.abs(z[1])>.94?[1,0,0]:[0,1,0],z)),y=cross(z,x),rr=add(mul(radii[a],1-t),mul(radii[a+1],t));for(let i=0;i<=nn;i++){let theta=tau*i/nn,co=Math.cos(theta),si=Math.sin(theta),no=add(mul(x,co/Math.max(rr[0],.001)),mul(y,si/Math.max(rr[1],.001)));vert(add(q,add(mul(x,co*rr[0]),mul(y,si*rr[1]))),no,i/nn,k/rows,pat?mul(col,.89+.08*Math.sin(k/rows*31+theta*11)+.035*Math.cos(k/rows*61-theta*29)):col,joints[a],joints[a+1],t);}}grid(s,rows,nn);}


const hip=[0,H,-L*.50],mid=[0,(H+F)/2+.17*d,0],shoulder=[0,F,L*.60],root=bone("root",[0,0,0]),pelvis=bone("pelvis",hip,root,"spine"),spine=bone("spine",mid,pelvis,"spine",.5),chest=bone("chest",shoulder,spine,"spine",1);
const bodyColor=fur,armor=mul(fur,.63),horn=[.50,.40,.25],skin=mul(fur,.80),black=[.012,.011,.009],ivory=[.58,.48,.31];
tube([[0,H,-L*.93],hip,mid,shoulder,[0,F,L*.95]],[pelvis,pelvis,spine,chest,chest],[[.26*w,.30*d],[.82*w,.83*d],[w,d],[.81*w,.83*d],[.40*w,.40*d]],bodyColor,true);
const np=[],nj=[];let par=chest;
for(let i=0;i<4;i++){let f=i/3,at=[0,F-.14*d-.30*d*f,L*.72+reach*f];np.push(at);par=bone("neck_"+i,at,par,"neck",i*.34);nj.push(par);}
tube(np,nj,np.map((_,i)=>{let r=sk*(.66-.23*i/3);return [r*(armored?1.15:.72),r];}),fur,true);
const hp=add(np.at(-1),[0,-sk*.08,sk*.25]),head=bone("head",hp,nj.at(-1),"head"),jaw=bone("jaw",add(hp,[0,-sk*.23,sk*.06]),head,"jaw");
ell(hp,[sk*(armored?1.04:.48),sk*.53,sk*.74],head,fur,[0,0,1],true);
const tip=add(hp,[0,-sk*.25,sk*.99]);
tube([hp,add(hp,[0,-sk*.15,sk*.58]),tip],[head,head,head],[[sk*(armored?.83:.46),sk*.32],[sk*(armored?.58:.32),sk*.23],[sk*.23,sk*.12]],fur,true);
ell(tip,[sk*.25,sk*.15,sk*.20],head,ivory);
ell(add(hp,[0,-sk*.30,sk*.48]),[sk*(armored?.53:.30),sk*.12,sk*.53],jaw,skin);
function spike(a,b,r,j,col){tube([a,add(a,mul(sub(b,a),.52)),b],[j,j,j],[[r,r*.85],[r*.55,r*.44],[.004,.004]],col,true,[5,3,2][l],[14,8,5][l]);}
for(const side of [-1,1]){
const e=add(hp,[side*sk*(armored?.88:.43),sk*.12,sk*.18]);
ell(e,[sk*.10,sk*.11,sk*.12],head,[.56,.37,.12]);
ell(add(e,[side*sk*.065,0,sk*.024]),[sk*.055,sk*.073,sk*.071],head,black);
ell(add(e,[0,sk*.10,0]),[sk*.16,sk*.065,sk*.15],head,armor);
ell(add(tip,[side*sk*.18,sk*.10,-sk*.10]),[sk*.045,sk*.032,sk*.068],head,black);
if(armored){spike(add(hp,[side*sk*.72,sk*.26,-sk*.39]),add(hp,[side*sk*(anky?1.51:1.18),sk*(anky?.52:.36),-sk*.82]),sk*.29,head,horn);spike(add(hp,[side*sk*.75,-sk*.08,-sk*.15]),add(hp,[side*sk*1.19,-sk*.38,-sk*.33]),sk*.22,head,horn);}
}
for(const front of [false,true])for(const side of [-1,1]){
const y=front?F:H,z=L*(front?.53:-.55),x=side*w*(armored?.80:.68),phase=(front?(side===1?0:Math.PI):(side===1?Math.PI*.64:Math.PI*1.64)),par=front?chest:pelvis,r=limb*(front?.86:1.12),a=[x,y-.23*d,z],b=[x*1.03,y*.50,z+(front?-.22:.28)*d],cc=[x,y*.16,z+(front?.10:-.10)*d],dd=[x,r*.63,z+r*.15];
const j1=bone((front?"fore":"hind")+"_upper_"+side,a,par,"upper",phase),j2=bone("lower_"+front+"_"+side,b,j1,"lower",phase+.65),j3=bone("ankle_"+front+"_"+side,cc,j2,"ankle",phase+1),j4=bone("foot_"+front+"_"+side,dd,j3,"paw",phase);
ell(add(a,[0,-.17*d,0]),[r*1.42,.41*d,r*1.42],j1,fur,[0,1,0],true);
tube([a,b,cc,dd],[j1,j2,j3,j4],[[r*1.30,r*1.30],[r*.93,r],[r*.72,r*.80],[r*.91,r]],fur,true);
ell(dd,[r*1.08,r*.63,r*1.25],j4,skin);
for(let k=0;k<(front?4:3);k++){const off=(k-(front?1.5:1))*r*.39;ell(add(dd,[off,-r*.27,r*.91]),[r*.19,r*.25,r*.34],j4,ivory);}
}
const tp=[],tj=[];par=pelvis;
for(let i=0;i<11;i++){let f=i/10,at=[0,H-.22*d-H*.36*f+.09*d*Math.sin(Math.PI*f),-L*.77-tailLen*f];tp.push(at);par=bone("tail_"+i,at,par,"tail",i*.42);tj.push(par);}
tube(tp,tj,tp.map((_,i)=>{let f=i/10,r=armored?(i>6?.12*w:.48*w*Math.pow(1-f,1.05)+.08*w):.42*w*Math.pow(1-f,1.25)+.012;return [r,r*.91];}),fur,true,[5,3,2][l]);
// Individual sagittal plates, not a shared ellipsoid or generic ridge.
function plate(c,height,half,thick,j,lean){const xy=[[-half,0],[-half*.86,height*.42],[-half*.30,height*.79],[half*.17,height],[half*.69,height*.61],[half,0]];const face=(a,b,c0)=>{let no=unit(cross(sub(b,a),sub(c0,a)));let i=vert(a,no,0,0,armor,j),k=vert(b,no,1,0,mul(horn,.88),j),q=vert(c0,no,.5,1,horn,j);I.push(i,k,q);};const layers=[-1,1].map(side=>xy.map(([z,y])=>[c[0]+side*thick*(1-.70*y/height),c[1]+y,c[2]+z+lean*y]));for(let side=0;side<2;side++){let a=layers[side];for(let i=1;i<5;i++)side?face(a[0],a[i],a[i+1]):face(a[0],a[i+1],a[i]);}for(let i=0;i<6;i++){let k=(i+1)%6;face(layers[0][i],layers[0][k],layers[1][k]);face(layers[0][i],layers[1][k],layers[1][i]);}}
if(!armored){const count=steg?15:8;for(let i=0;i<count;i++){let f=i/(count-1),z=L*(.81-1.72*f),y=(H+F)/2+(H-F)*(.5-f)*-1+d*(.73+.25*Math.sin(Math.PI*f)),j=f<.32?chest:f<.67?spine:pelvis;let h=(steg?1.16:.46)*d*(.39+.61*Math.sin(Math.PI*f));plate([w*.14*(i%2?1:-1),y,z],h,L/(count*.72),d*.042,j,-.12);}
for(let i=0;i<(steg?2:5);i++){let k=steg?8+i:5+i;for(const side of [-1,1])spike(add(tp[k],[side*w*.12,0,0]),add(tp[k],[side*d*(steg?.68:.76),d*(steg?.30:.53),-d*.20]),d*(steg?.10:.085),tj[k],horn);}
if(kent)for(const side of [-1,1])spike([side*w*.72,H+d*.23,-L*.27],[side*w*1.52,H+d*.83,-L*.51],d*.13,pelvis,horn);
}else{
// Broad osteoderm mosaic; lower tiers retain the defining armor silhouette.
const rows=[12,8,5][l],cols=[7,5,3][l];
for(let i=0;i<rows;i++){let f=(i+.5)/rows,z=L*(.81-1.65*f),j=f<.32?chest:f<.67?spine:pelvis;for(let k=0;k<cols;k++){let ang=(k/(cols-1)-.5)*Math.PI*.86,x=w*.88*Math.sin(ang),y=(H+F)/2+(H-F)*(f-.5)+d*.87*Math.cos(ang);ell([x,y,z],[w*.27,d*(anky?.17:.22),L*.12],j,armor,[0,0,1],true,[12,8,5][l],[7,5,3][l]);}}
for(const side of [-1,1])for(let i=0;i<6;i++){let f=i/5,z=L*(.65-1.30*f),j=f<.32?chest:f<.67?spine:pelvis;spike([side*w*.80,(H+F)/2+.16*d,z],[side*w*(anky?1.28:1.16),(H+F)/2+.27*d,z-L*.12],w*.17,j,armor);}
let club=tp[9],joint=tj[9];ell(add(club,[0,0,-tailLen*.08]),[w*(anky?.48:.43),d*.34,w*.48],joint,armor,[0,0,1],true);for(const side of [-1,1])ell(add(club,[side*w*.25,0,-tailLen*.09]),[w*.29,d*.30,w*.34],joint,horn,[0,0,1],true);
}
for(let i=0;i<P.length/3;i++){const x=P[3*i],y=P[3*i+1],z=P[3*i+2];let pigment=1;if(y>(H+F)/2+.25*d&&Math.abs(z)<L*.8)pigment=.76+.24*Math.pow(Math.sin(z*8/L+x*4/w),2);if(z<-L*.85&&dip)pigment=.80+.20*Math.pow(Math.cos(z*2.4),2);for(let q=0;q<3;q++)C[4*i+q]*=pigment;}
const V=P.length/3,min=[Infinity,Infinity,Infinity],max=[-Infinity,-Infinity,-Infinity];for(let i=0;i<P.length;i++){min[i%3]=Math.min(min[i%3],P[i]);max[i%3]=Math.max(max[i%3],P[i]);}
const chunks=[],views=[],accessors=[];let bytes=0;function acc(arr,type,count,componentType,target,extra={}){const pad=(4-bytes%4)%4;if(pad){chunks.push(new Uint8Array(pad));bytes+=pad;}const data=new Uint8Array(arr.buffer,arr.byteOffset,arr.byteLength),v=views.length;views.push({buffer:0,byteOffset:bytes,byteLength:data.length,...(target?{target}:{})});chunks.push(data);bytes+=data.length;const i=accessors.length;accessors.push({bufferView:v,componentType,count,type,...extra});return i;}
const attributes={POSITION:acc(new Float32Array(P),"VEC3",V,5126,34962,{min,max}),NORMAL:acc(new Float32Array(N),"VEC3",V,5126,34962),TEXCOORD_0:acc(new Float32Array(U),"VEC2",V,5126,34962),COLOR_0:acc(new Float32Array(C),"VEC4",V,5126,34962),JOINTS_0:acc(new Uint16Array(J),"VEC4",V,5123,34962),WEIGHTS_0:acc(new Float32Array(W),"VEC4",V,5126,34962)},indices=acc(new Uint32Array(I),"SCALAR",I.length,5125,34963),mat=[];for(const b of B)mat.push(1,0,0,0,0,1,0,0,0,0,1,0,-b.at[0],-b.at[1],-b.at[2],1);
const inverseBindMatrices=acc(new Float32Array(mat),"MAT4",B.length,5126),clips=["idle","walk","run","flee","alert","feed","defend","bite","drink","warn","charge","recover"],animations=[];
for(const name of clips){let fast=["run","flee","charge"].includes(name),gait=fast||name==="walk",dur=fast?(titan?2.25:brach?1.90:1.64):name==="walk"?(titan?3.25:brach?2.75:2.40):4.0,count=13,input=acc(new Float32Array(Array.from({length:count},(_,i)=>dur*i/(count-1))),"SCALAR",count,5126,undefined,{min:[0],max:[dur]}),channels=[],samplers=[];for(let j=1;j<B.length;j++){const b=B[j];let amp=.018,axis=[1,0,0],offset=0;switch(b.kind){case "upper":amp=gait?(fast?.18:.12):.009;break;case "lower":amp=gait?(fast?.13:.075):.007;offset=gait?.045:0;break;case "ankle":case "paw":amp=gait?.055:.006;break;case "spine":amp=gait?.014:.006;break;case "neck":amp=name==="defend"?.025:.009;offset=name==="drink"?(brach?.055:.028):name==="feed"?(brach?-.012:.015):0;break;case "head":amp=name==="warn"?.07:.018;offset=name==="drink"?.10:0;break;case "jaw":amp=name==="feed"||name==="bite"?.11:.01;break;case "ear":amp=name==="alert"?.22:.065;axis=[0,1,0];break;case "tail":amp=name==="defend"?(armored?.12:.10):gait?.028:.014;axis=[0,1,0];break;case "trunk":amp=name==="feed"||name==="drink"?.19:name==="warn"?.16:.07;offset=name==="feed"?-.10:name==="drink"?.10:0;break;}let vals=[];for(let k=0;k<count;k++){const a=offset+amp*Math.sin(tau*k/(count-1)+b.phase);vals.push(...mul(axis,Math.sin(a/2)),Math.cos(a/2));}let output=acc(new Float32Array(vals),"VEC4",count,5126);channels.push({sampler:samplers.length,target:{node:j,path:"rotation"}});samplers.push({input,output,interpolation:"LINEAR"});}animations.push({name,samplers,channels});}
for(const node of nodes)if(!node.children.length)delete node.children;const meshNode=nodes.length;nodes.push({name:id+"_mesh",mesh:0,skin:0});const g={asset:{version:"2.0",generator:"WILDHAVEN P05 batch35"},scene:0,scenes:[{nodes:[0,meshNode]}],nodes,meshes:[{name:id,primitives:[{attributes,indices,material:0}]}],skins:[{name:id+"_rig",joints:B.map((_,i)=>i),skeleton:0,inverseBindMatrices}],materials:[{name:"Species vertex pigments",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],metallicFactor:0,roughnessFactor:.85},doubleSided:true}],animations,accessors,bufferViews:views,buffers:[{byteLength:bytes}]};const json=Uint8Array.from(JSON.stringify(g),s=>s.charCodeAt(0)),jp=(4-json.length%4)%4,bp=(4-bytes%4)%4,total=28+json.length+jp+bytes+bp,out=new Uint8Array(total),dv=new DataView(out.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,total,true);dv.setUint32(12,json.length+jp,true);dv.setUint32(16,0x4e4f534a,true);out.set(json,20);out.fill(32,20+json.length,20+json.length+jp);let off=20+json.length+jp;dv.setUint32(off,bytes+bp,true);dv.setUint32(off+4,0x004e4942,true);off+=8;for(const ch of chunks){out.set(ch,off);off+=ch.length;}
if([...P,...N,...C].some(v=>!Number.isFinite(v))||I.some(v=>v<0||v>=V)||J.some(v=>v<0||v>=B.length)||W.length!==V*4||dv.getUint32(8,true)!==out.length)throw Error("invalid "+id);for(let i=0;i<W.length;i+=4)if(Math.abs(W[i]+W[i+1]+W[i+2]+W[i+3]-1)>1e-6||W[i]<0||W[i+1]<0)throw Error("weights");
return {out,stats:{vertices:V,triangles:I.length/3,joints:B.length,clips,bytes:total,rig_signature:JSON.stringify(B.map(b=>[b.name,b.at,b.parent]))}};
}
function verify(out){const v=new DataView(out.buffer,out.byteOffset,out.byteLength);if(v.getUint32(0,true)!==0x46546c67||v.getUint32(4,true)!==2||v.getUint32(8,true)!==out.length||v.getUint32(16,true)!==0x4e4f534a)throw Error("GLB header");const jl=v.getUint32(12,true);let js="";for(let i=20;i<20+jl;i+=8192)js+=String.fromCharCode(...out.subarray(i,Math.min(i+8192,20+jl)));const j=JSON.parse(js);const bo=28+jl,bl=v.getUint32(20+jl,true);if(v.getUint32(24+jl,true)!==0x004e4942||bo+bl!==out.length||j.buffers[0].byteLength>bl)throw Error("binary bounds");const width={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16},size={5123:2,5125:4,5126:4};for(const bv of j.bufferViews)if(bv.byteOffset<0||bv.byteOffset%4!==0||bv.byteOffset+bv.byteLength>j.buffers[0].byteLength)throw Error("view bounds");for(const a of j.accessors){const bv=j.bufferViews[a.bufferView];if(!bv||a.count*width[a.type]*size[a.componentType]+(a.byteOffset||0)>bv.byteLength)throw Error("accessor bounds");}const prim=j.meshes[0].primitives[0];const pos=j.accessors[prim.attributes.POSITION],norm=j.accessors[prim.attributes.NORMAL],nv=j.bufferViews[norm.bufferView];if(pos.count!==norm.count)throw Error("attribute count");for(let i=0;i<norm.count;i++){let len=0;for(let k=0;k<3;k++)len+=v.getFloat32(bo+nv.byteOffset+i*12+k*4,true)**2;if(Math.abs(len-1)>1e-5)throw Error("normal");}for(const a of j.animations)for(const ch of a.channels){const sam=a.samplers[ch.sampler],ac=j.accessors[sam.output],bv=j.bufferViews[ac.bufferView],ti=j.accessors[sam.input],tv=j.bufferViews[ti.bufferView];if(ti.count!==ac.count)throw Error("key count");let prev=-1;for(let i=0;i<ac.count;i++){let tm=v.getFloat32(bo+tv.byteOffset+i*4,true);if(!Number.isFinite(tm)||tm<=prev)throw Error("time");prev=tm;let norm=0;for(let q=0;q<4;q++)norm+=v.getFloat32(bo+bv.byteOffset+i*16+q*4,true)**2;if(Math.abs(norm-1)>1e-5)throw Error("quaternion");}}}


// CLI
for(const id of ["stegosaurus_stenops","kentrosaurus_aethiopicus","ankylosaurus_magniventris","euoplocephalus_tutus"]){let prev=Infinity,sig;for(let l=0;l<3;l++){const {out,stats}=generate(id,l);verify(out);if(stats.triangles>=prev||(sig&&sig!==stats.rig_signature))throw Error("LOD incompatible");prev=stats.triangles;sig=stats.rig_signature;writeFileSync(new URL(id+(l?"_lod"+l:"")+".glb",import.meta.url),out);console.log(id,l,stats.triangles);}}
