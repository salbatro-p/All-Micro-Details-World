const rows=[
  [
    "octopus_vulgaris",
    "octopus",
    0.432,
    0.168,
    0.192,
    0.576,
    [
      0.58,
      0.35,
      0.3
    ],
    [
      0.82,
      0.64,
      0.55
    ],
    1.8
  ],
  [
    "architeuthis_dux",
    "squid",
    2.7,
    1.05,
    1.2,
    3.6,
    [
      0.52,
      0.3,
      0.29
    ],
    [
      0.79,
      0.58,
      0.49
    ],
    2.1
  ],
  [
    "sepia_officinalis",
    "cuttle",
    0.324,
    0.126,
    0.144,
    0.432,
    [
      0.54,
      0.45,
      0.3
    ],
    [
      0.83,
      0.76,
      0.56
    ],
    1.6
  ],
  [
    "nautilus_pompilius",
    "nautilus",
    0.2415,
    0.092,
    0.1035,
    0.085,
    [
      0.76,
      0.61,
      0.42
    ],
    [
      0.91,
      0.83,
      0.65
    ],
    2.2
  ],
  [
    "homarus_americanus",
    "lobster",
    0.39,
    0.156,
    0.13,
    0.182,
    [
      0.31,
      0.32,
      0.22
    ],
    [
      0.6,
      0.48,
      0.32
    ],
    1.5
  ],
  [
    "carcinus_maenas",
    "crab",
    0.15,
    0.12,
    0.05,
    0.07,
    [
      0.34,
      0.39,
      0.23
    ],
    [
      0.65,
      0.59,
      0.38
    ],
    1.25
  ]
];
function build(d,level=0){
const [id,shape,L,w,h,T,coat,belly,pace]=d,crust=shape==="lobster"||shape==="crab",fish=false,eel=false,P=[],C=[],U=[],J=[],W=[],I=[],bones=[],world=[],tau=Math.PI*2,cl=x=>Math.max(0,Math.min(1,x)),mix=(a,b,t)=>a.map((x,i)=>x+(b[i]-x)*t),sub=(a,b)=>a.map((x,i)=>x-b[i]),add=(a,b)=>a.map((x,i)=>x+b[i]),mul=(a,t)=>a.map(x=>x*t),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],norm=a=>{let l=Math.hypot(...a);return l<1e-10?[0,1,0]:mul(a,1/l)},res=[24,16,10][level],rings=[32,20,12][level];
function bone(name,p,parent=-1){let i=bones.length;world.push(p);bones.push({name,parent,t:parent<0?p:sub(p,world[parent])});return i}
let root=bone("Root",[0,0,0]),body=bone("Body",[0,0,0],root),head=bone("Head",[0,0,L*.22],body),arms=[],legs=[],claws=[],tail=[],fins=[],antennae=[];
function v(p,c,uv,j,k=j,t=0){P.push(...p);C.push(...c.map(x=>Math.round(cl(x)*255)),255);U.push(...uv);J.push(j,k,0,0);let a=Math.round(cl(t)*255);W.push(255-a,a,0,0)}
function grid(r,s,fn,rev=false){let a=P.length/3;for(let i=0;i<=r;i++)for(let j=0;j<=s;j++)v(...fn(i/r,j/s));for(let i=0;i<r;i++)for(let j=0;j<s;j++){let x=a+i*(s+1)+j,y=x+1,z=x+s+1,q=z+1;I.push(...(rev?[x,z,y,y,z,q]:[x,y,z,y,q,z]))}}
function pigment(t,u){let f=shape==="cuttle"?Math.pow(.5+.5*Math.cos(t*42+Math.sin(u*18)*2),3):shape==="octopus"?.5+.5*Math.sin(t*68+u*25)*Math.cos(u*40):shape==="squid"?.5+.5*Math.sin(t*31+u*19):.5+.5*Math.sin(t*35+u*27);return mix(coat,mix(coat,belly,.50),f*.55)}
function ell(p,s,c,j,detail=1){grid(Math.max(6,Math.round(res*detail)),Math.max(8,Math.round(res*detail)),(t,u)=>{let a=t*Math.PI,b=u*tau;return [[p[0]+s[0]*Math.sin(a)*Math.cos(b),p[1]+s[1]*Math.cos(a),p[2]+s[2]*Math.sin(a)*Math.sin(b)],typeof c==="function"?c(t,u):c,[t,u],j,j,0]})}
function tube(path,radius,c,js,rr=rings,rs=res){grid(rr,rs,(t,u)=>{let p=path(t),tan=norm(sub(path(Math.min(1,t+.001)),path(Math.max(0,t-.001)))),ref=Math.abs(tan[1])>.95?[1,0,0]:[0,1,0],a=norm(cross(ref,tan)),b=cross(tan,a),angle=u*tau,r=radius(t),f=t*(js.length-1),i=Math.min(js.length-2,Math.floor(f));return[add(p,add(mul(a,r*Math.cos(angle)),mul(b,r*Math.sin(angle)))),typeof c==="function"?c(t,u):c,[t,u],js[i],js[i+1],f-i]})}
function line(a,b,r0,r1,c,j,k=j){tube(t=>mix(a,b,t),t=>r0+(r1-r0)*t,c,[j,k],Math.max(5,Math.floor(rings*.32)),Math.max(8,Math.floor(res*.62)))}
function chain(label,path,count,parent){let out=[];for(let n=0;n<count;n++){parent=bone(label+"_"+n,path(n/(count-1)),parent);out.push(parent)}return out}
function eye(p,r,j){ell(p,[r,r,r],[.16,.12,.08],j,.65);ell([p[0]*1.025,p[1],p[2]+r*.65],[r*.68,r*.62,r*.47],[.018,.022,.017],j,.50)}
function sucker(p,r,j){grid(Math.max(5,Math.floor(res*.35)),Math.max(8,Math.floor(res*.55)),(t,u)=>{let a=t*tau,b=u*tau,R=r*(.74+.22*Math.cos(a));return[[p[0]+R*Math.cos(b),p[1]+r*.22*Math.sin(a),p[2]+R*Math.sin(b)],mix(belly,[.38,.22,.19],.25*(1+Math.cos(a))),[t,u],j,j,0]})}
if(!crust){
let oct=shape==="octopus",naut=shape==="nautilus",squid=shape==="squid",cut=shape==="cuttle";
if(naut){
// Expanding external shell: a logarithmic whorl, with aperture oriented forward.
let path=t=>{let a=-tau*1.12+t*tau*1.12,r=L*(.035+.275*Math.pow(t,1.7));return[0,r*Math.sin(a),r*Math.cos(a)]};
tube(path,t=>L*(.018+.145*Math.pow(t,1.4)),(t,u)=>mix(belly,[.43,.22,.10],Math.pow(.5+.5*Math.cos(t*75+Math.sin(u*tau)*.7),5)*.85),[body,body],rings*2,res);
ell([0,-h*.12,L*.32],[w*.36,h*.32,L*.18],coat,head);
}else{
ell([0,oct?h*.22:0,-L*.16],[w*(cut?.72:.61),h*(oct?.75:cut?.36:.48),L*(oct?.36:.58)],pigment,body,1.5);
ell([0,0,L*.30],[w*.57,h*.44,L*.20],pigment,head);
if(squid||cut)for(let sign of [-1,1]){
let a=bone("MantleFin_"+sign,[sign*w*.38,0,-L*.23],body),b=bone("MantleFinTip_"+sign,[sign*w*.90,0,-L*.28],a);fins.push([a,b]);
grid(rings,res,(t,u)=>{let ang=u*tau,spread=(cut?.77:.63)*Math.sin(Math.PI*t)**.66,zz=-L*.65+t*L*(cut?.95:.47);return[[sign*w*(.38+spread*(.65+.35*Math.cos(ang))),h*.025*Math.sin(ang),zz],pigment(t,u),[t,u],a,b,spread] },sign<0);
}
}
for(let sign of [-1,1])eye([sign*w*.48,h*.12,L*.37],w*(squid?.16:.13),head);
let n=naut?24:oct?8:10;
for(let i=0;i<n;i++){
let a=i*tau/n,extend=!oct&&!naut&&i>=8, len=naut?T*(.65+.35*Math.sin(i*2.1)**2):T*(extend?1.2:oct?.95:.48),rr=w*(naut?.048:extend?.07:.115);
let path=t=>{let s=Math.sin(a),c=Math.cos(a);return oct?[s*(w*.35+len*.82*t),-h*.17-h*.44*t+Math.sin(t*Math.PI)*h*.14,c*(w*.35+len*.82*t)+L*.26]:[s*w*(.23+.65*t)+s*len*.14*t,-h*.13+c*w*(.25+.65*t)+h*.09*Math.sin(t*Math.PI),L*.40+len*t]};
let js=chain("Arm"+i,path,naut?3:5,head);arms.push({js,angle:a,long:extend});
tube(path,t=>rr*(.05+.95*Math.pow(1-t,.65))*(extend&&t>.78?1.5:1),pigment,js,Math.max(14,rings),Math.max(8,Math.floor(res*.6)));
if(!naut&&level<2){let count=level===0?(extend?7:12):5;for(let k=0;k<count;k++){let t=.10+.80*k/count;if(extend)t=.73+.24*k/count;let p=path(t),r=rr*(.43+.45*(1-t)),j=js[Math.min(js.length-1,Math.round(t*(js.length-1)))];for(let side of [-1,1])sucker([p[0]+side*r*.72,p[1]-rr*.66*(1-t),p[2]],r,j)}}
}
}else{
let lobster=shape==="lobster",dark=mix(coat,[.12,.15,.09],.45);
ell([0,h*.12,lobster?L*.05:0],[w*(lobster?.57:.78),h*.53,L*(lobster?.30:.37)],pigment,body,1.4);
ell([0,h*.02,L*.22],[w*.42,h*.32,L*.17],coat,head);
for(let sign of [-1,1]){
let p=[sign*w*.40,h*.39,L*.31],q=[sign*w*.55,h*.57,L*.35];line(p,q,w*.047,w*.039,dark,head);eye(q,w*.08,head);
for(let i=0;i<4;i++){let z=L*(.20-i*.13),a=[sign*w*.42,-h*.10,z],b=[sign*w*.94,h*.03,z-.025*L],c=[sign*w*1.23,-h*.65,z-.10*L],e=[sign*w*1.40,-h*.76,z-.12*L],j=bone("Leg"+sign+"_"+i+"_Hip",a,body),k=bone("Leg"+sign+"_"+i+"_Knee",b,j),m=bone("Leg"+sign+"_"+i+"_Foot",c,k);legs.push({j,k,m,sign,i});line(a,b,w*.084,w*.066,coat,j,k);ell(b,[w*.075,w*.075,w*.075],dark,k,.5);line(b,c,w*.065,w*.037,coat,k,m);line(c,e,w*.039,w*.012,dark,m)}
let a=[sign*w*.34,-h*.02,L*.20],b=[sign*w*.88,-h*.05,L*.41],palm=[sign*w*1.02,0,L*.64],j=bone("ClawArm_"+sign,a,body),k=bone("ClawWrist_"+sign,b,j),m=bone("ClawPalm_"+sign,palm,k),n=bone("ClawFinger_"+sign,[palm[0]+sign*w*.10,palm[1],palm[2]+L*.09],m);claws.push({j,k,m,n,sign});
line(a,b,w*.12,w*.10,coat,j,k);line(b,palm,w*.11,w*.15,coat,k,m);let scale=lobster?(sign===1?1.3:1):.85;ell(palm,[w*.28*scale,h*.30,L*.20*scale],pigment,m);
for(let side of [-1,1]){let s=[palm[0]+side*w*.16*scale,0,palm[2]+L*.08],e=[palm[0]+side*w*.24*scale,0,palm[2]+L*.29*scale],tip=[palm[0]+side*w*.025,0,palm[2]+L*.38*scale];line(s,e,w*.12*scale,w*.07*scale,coat,side===sign?n:m);line(e,tip,w*.07*scale,w*.018,dark,side===sign?n:m)}
if(lobster){let path=t=>[sign*w*(.15+.58*t),h*.13+h*.14*Math.sin(t*Math.PI),L*.30+t*L*1.10],js=chain("Antenna"+sign,path,4,head);antennae.push(js);tube(path,t=>w*(.025-.021*t),dark,js,rings,8);}
}
if(lobster){let parent=body;for(let n=0;n<6;n++){let p=[0,-h*.015*n,-L*.18-T*.115*n],j=bone("Abdomen_"+n,p,parent);parent=j;tail.push(j);ell(p,[w*(.53-.047*n),h*(.40-.036*n),T*.13],pigment,j,.9)}let p=world[tail.at(-1)];for(let i=-2;i<=2;i++){let q=[i*w*.23,-h*.08,p[2]-T*.20];ell(q,[w*.17,h*.10,T*.23],coat,tail.at(-1),.8)}}
}
let N=new Float32Array(P.length);for(let i=0;i<I.length;i+=3){let a=I[i]*3,b=I[i+1]*3,c=I[i+2]*3,n=cross(sub(P.slice(b,b+3),P.slice(a,a+3)),sub(P.slice(c,c+3),P.slice(a,a+3)));for(let k of [a,b,c])for(let q=0;q<3;q++)N[k+q]+=n[q]}for(let i=0;i<N.length;i+=3)N.set(norm(Array.from(N.slice(i,i+3))),i);
function png(data,n){let u32=v=>[(v>>>24)&255,(v>>>16)&255,(v>>>8)&255,v&255];function crc(a){let c=0xffffffff;for(let x of a){c^=x;for(let k=0;k<8;k++)c=(c>>>1)^((c&1)?0xedb88320:0)}return(c^0xffffffff)>>>0}function chunk(tag,body){let a=Array.from(tag,c=>c.charCodeAt(0)).concat(Array.from(body));return u32(body.length).concat(a,u32(crc(a)))}let z=[120,1],a=1,b=0;for(let i=0;i<data.length;i+=65535){let l=Math.min(65535,data.length-i),inv=(~l)&65535;z.push(i+l===data.length?1:0,l&255,l>>>8,inv&255,inv>>>8);for(let k=i;k<i+l;k++){let v=data[k];z.push(v);a=(a+v)%65521;b=(b+a)%65521}}z.push(...u32((b<<16)|a));return Uint8Array.from([137,80,78,71,13,10,26,10].concat(chunk("IHDR",[...u32(n),...u32(n),8,2,0,0,0]),chunk("IDAT",z),chunk("IEND",[])))}
let size=128,maps=[0,1,2].map(()=>new Uint8Array(size*(size*3+1)));function height(x,y){let u=x/size,v=y/size;if(!crust)return cl(.5+.14*Math.sin(tau*(u*11+v*7))+.08*Math.cos(tau*(u*23-v*19)));let r=Math.floor(v*16),a=(u*16+(r%2)*.5)%1-.5,b=(v*16)%1-.5;return cl(.26+.55*Math.pow(cl(1-2*Math.hypot(a,b*.7)),.7)+.08*Math.sin(tau*(u*7+v*11)));}
for(let y=0;y<size;y++)for(let x=0;x<size;x++){let a=height(x,y),i=y*(size*3+1)+1+x*3,g=Math.round(238+16*a),dx=(height(x+1,y)-height(x-1,y))*.4,dy=(height(x,y+1)-height(x,y-1))*.4,l=Math.hypot(dx,dy,1);maps[0].set([g,g,g],i);maps[1].set([255,Math.round(255*((fish?.37:.48)+.12*(.5-a))),0],i);maps[2].set([Math.round(127.5*(1-dx/l)),Math.round(127.5*(1-dy/l)),Math.round(127.5*(1+1/l))],i)}
let chunks=[],views=[],acc=[],offset=0;function bytes(arr,target){let pad=(4-offset%4)%4;if(pad){chunks.push(new Uint8Array(pad));offset+=pad}let v={buffer:0,byteOffset:offset,byteLength:arr.length};if(target)v.target=target;chunks.push(arr);offset+=arr.length;return views.push(v)-1}
function put(a,kind,type,normalized=false,target=0,limits=false){let size=kind==="f"?4:kind==="s"?2:1,arr=new Uint8Array(a.length*size),dv=new DataView(arr.buffer);a.forEach((x,i)=>kind==="f"?dv.setFloat32(i*4,x,true):kind==="s"?dv.setUint16(i*2,x,true):arr[i]=x);let n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16}[type],q={bufferView:bytes(arr,target),componentType:kind==="f"?5126:kind==="s"?5123:5121,count:a.length/n,type};if(normalized)q.normalized=true;if(limits){q.min=Array(n).fill(Infinity);q.max=Array(n).fill(-Infinity);for(let i=0;i<a.length;i++){q.min[i%n]=Math.min(q.min[i%n],a[i]);q.max[i%n]=Math.max(q.max[i%n],a[i])}}return acc.push(q)-1}
if(P.length/3>65535||P.some(x=>!Number.isFinite(x))||I.some(x=>x>=P.length/3)||J.some(x=>x>=bones.length))throw Error("geometry");for(let i=0;i<W.length;i+=4)if(W.slice(i,i+4).reduce((a,b)=>a+b,0)!==255)throw Error("weights");
const attrs={POSITION:put(P,"f","VEC3",false,34962,true),NORMAL:put(N,"f","VEC3",false,34962),COLOR_0:put(C,"b","VEC4",true,34962),TEXCOORD_0:put(U,"f","VEC2",false,34962),JOINTS_0:put(J,"b","VEC4",false,34962),WEIGHTS_0:put(W,"b","VEC4",true,34962)},indices=put(I,"s","SCALAR",false,34963);let ib=[];for(let p of world)ib.push(1,0,0,0,0,1,0,0,0,0,1,0,-p[0],-p[1],-p[2],1);
const ibm=put(ib,"f","MAT4"),nodes=bones.map((b,i)=>{let n={name:b.name,translation:b.t},c=bones.map((x,k)=>x.parent===i?k:-1).filter(k=>k>=0);if(c.length)n.children=c;return n});nodes.push({name:id+"_Skin",mesh:0,skin:0});
let clips=crust?[["idle",pace*2],["walk",pace],["swim",pace*1.1],["flee",pace*.65],["alert",pace],["feed",pace*1.4],["defend",pace*.85]]:[["idle",pace*2],["swim",pace],["flee",pace*.64],["alert",pace],["feed",pace*1.5]],animations=[];
for(let [name,dur] of clips){let K=33,input=put(Array.from({length:K},(_,i)=>dur*i/(K-1)),"f","SCALAR",false,0,true),samplers=[],channels=[];
function ch(j,axis,fn){let a=[];for(let i=0;i<K;i++){let v=fn(i/(K-1))*.5;a.push(...axis.map(x=>x*Math.sin(v)),Math.cos(v))}let output=put(a,"f","VEC4"),s=samplers.push({input,output,interpolation:"LINEAR"})-1;channels.push({sampler:s,target:{node:j,path:"rotation"}})}
let moving=["walk","swim","flee"].includes(name),amp=name==="flee"?.36:moving?.23:.045;
for(let {js,angle,long} of arms)js.forEach((j,i)=>ch(j,[Math.cos(angle),0,-Math.sin(angle)],t=>amp*Math.sin(t*tau-i*.65+angle)*(long?.65:1)+(name==="feed"?.16*Math.sin(Math.PI*t):0)));
for(let [j,k] of fins){let sign=world[j][0]<0?-1:1;ch(j,[0,0,1],t=>sign*Math.sin(t*tau*2)*amp);ch(k,[0,0,1],t=>sign*Math.sin(t*tau*2-.6)*amp*.7)}
for(let {j,k,m,sign,i} of legs){let phase=i*Math.PI+sign*.5*Math.PI;ch(j,[0,1,0],t=>amp*Math.sin(t*tau+phase));ch(k,[0,0,1],t=>sign*amp*.55*Math.sin(t*tau+phase));ch(m,[0,0,1],t=>-sign*amp*.40*Math.sin(t*tau+phase))}
for(let {j,k,m,n,sign} of claws){ch(j,[0,1,0],t=>sign*(name==="defend"?.32*Math.sin(Math.PI*t):.04*Math.sin(t*tau)));ch(k,[1,0,0],t=>name==="defend"?-.35*Math.sin(Math.PI*t):.04*Math.sin(t*tau));ch(n,[0,1,0],t=>sign*(name==="feed"||name==="defend"?.55*Math.sin(Math.PI*t)**2:.08*Math.sin(t*tau)**2))}
tail.forEach((j,i)=>ch(j,[1,0,0],t=>amp*(name==="flee"?1.7:.35)*Math.sin(t*tau-i*.6)));
antennae.forEach(js=>js.forEach((j,i)=>ch(j,[0,1,0],t=>.06*Math.sin(t*tau-i*.35))));
ch(head,[1,0,0],t=>.035*Math.sin(t*tau));animations.push({name,samplers,channels})}
let images=maps.map(a=>({bufferView:bytes(png(a,size)),mimeType:"image/png"})),mat={name:id+"_surface",doubleSided:true,pbrMetallicRoughness:{baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:1,metallicRoughnessTexture:{index:1}},normalTexture:{index:2,scale:.4}};
let bin=new Uint8Array((offset+3)&~3),at=0;for(let c of chunks){bin.set(c,at);at+=c.length}let doc={asset:{version:"2.0",generator:"WILDHAVEN P05 batch20 marine invertebrate candidate",extras:{species:id,lod:level,review:"unverified"}},scene:0,scenes:[{nodes:[0,bones.length]}],nodes,meshes:[{name:id,primitives:[{attributes:attrs,indices,material:0}]}],materials:[mat],images,textures:images.map((_,i)=>({source:i,sampler:0})),samplers:[{magFilter:9729,minFilter:9987,wrapS:10497,wrapT:10497}],skins:[{name:"Skeleton",inverseBindMatrices:ibm,skeleton:0,joints:bones.map((_,i)=>i)}],animations,buffers:[{byteLength:bin.length}],bufferViews:views,accessors:acc};
let json=JSON.stringify(doc),jlen=(json.length+3)&~3,glb=new Uint8Array(28+jlen+bin.length),dv=new DataView(glb.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,glb.length,true);dv.setUint32(12,jlen,true);dv.setUint32(16,0x4e4f534a,true);glb.fill(32,20,20+jlen);for(let i=0;i<json.length;i++)glb[20+i]=json.charCodeAt(i);dv.setUint32(20+jlen,bin.length,true);dv.setUint32(24+jlen,0x004e4942,true);glb.set(bin,28+jlen);return{glb,vertices:P.length/3,triangles:I.length/3,joints:bones.length,clips:clips.map(x=>x[0]),texture_size:size};
}
export {rows,build};
