const rows=[
  [
    "oncorhynchus_mykiss",
    "fish",
    1.044,
    0.132,
    0.204,
    "trout",
    [
      0.45,
      0.57,
      0.49
    ],
    [
      0.8,
      0.83,
      0.77
    ],
    0.86
  ],
  [
    "thunnus_thynnus",
    "fish",
    3.306,
    0.52,
    0.65,
    "tuna",
    [
      0.19,
      0.34,
      0.47
    ],
    [
      0.69,
      0.78,
      0.83
    ],
    0.74
  ],
  [
    "gadus_morhua",
    "fish",
    1.392,
    0.176,
    0.272,
    "cod",
    [
      0.42,
      0.43,
      0.27
    ],
    [
      0.72,
      0.73,
      0.57
    ],
    1.12
  ],
  [
    "pygocentrus_nattereri",
    "fish",
    0.4176,
    0.075,
    0.18,
    "piranha",
    [
      0.46,
      0.53,
      0.49
    ],
    [
      0.77,
      0.32,
      0.18
    ],
    0.68
  ],
  [
    "arapaima_gigas",
    "fish",
    3.132,
    0.396,
    0.5,
    "arapaima",
    [
      0.31,
      0.4,
      0.3
    ],
    [
      0.65,
      0.67,
      0.48
    ],
    1.85
  ],
  [
    "latimeria_chalumnae",
    "fish",
    2.175,
    0.275,
    0.425,
    "coelacanth",
    [
      0.2,
      0.3,
      0.43
    ],
    [
      0.49,
      0.56,
      0.64
    ],
    1.9
  ],
  [
    "electrophorus_electricus",
    "eel",
    1.65,
    0.1,
    0.14,
    "electric",
    [
      0.35,
      0.3,
      0.19
    ],
    [
      0.68,
      0.5,
      0.28
    ],
    1.35
  ],
  [
    "protopterus_annectens",
    "eel",
    1.05,
    0.056,
    0.075,
    "lungfish",
    [
      0.36,
      0.34,
      0.23
    ],
    [
      0.67,
      0.62,
      0.42
    ],
    1.55
  ]
];
function build(d,level=0){
const [id,kind,L,w,h,shape,coat,belly,pace]=d,ray=kind==="ray",fish=kind==="fish",eel=kind==="eel",P=[],C=[],U=[],J=[],W=[],I=[],bones=[],world=[],tau=2*Math.PI,cl=x=>Math.max(0,Math.min(1,x)),mix=(a,b,t)=>a.map((x,i)=>x+(b[i]-x)*t),sub=(a,b)=>a.map((x,i)=>x-b[i]),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],norm=a=>{let l=Math.hypot(...a);return l<1e-10?[0,1,0]:a.map(x=>x/l)},smooth=x=>{let t=cl(x);return t*t*(3-2*t)},res=[40,24,12][level],rings=[64,36,18][level];
function bone(name,p,parent=-1){let i=bones.length;world.push(p);bones.push({name,parent,t:parent<0?p:sub(p,world[parent])});return i}
let root=bone("Root",[0,0,0]),body=bone("Body",[0,0,.1*L],root),head=bone("Head",[0,0,.30*L],body),tail=[],parent=body;for(let i=0;i<4;i++){parent=bone("Tail_"+i,[0,0,(-.06-i*.10)*L],parent);tail.push(parent)}
let fins=[];for(let s of [-1,1]){let j=bone("Pectoral_"+s,[s*w*.28,0,.12*L],body),k=bone("Pectoral_tip_"+s,[s*w*(ray?1.25:.65),0,-.03*L],j);fins.push([j,k])}
let dorsal=bone("Dorsal",[0,h*.35,.02*L],body),caudal=bone("Caudal",[0,0,-.43*L],tail[3]),jaw=bone("Jaw",[0,-h*.16,.36*L],head);
function v(p,c,uv,j,k=j,t=0){P.push(...p);C.push(...c.map(x=>Math.round(cl(x)*255)),255);U.push(...uv);J.push(j,k,0,0);let a=Math.round(cl(t)*255);W.push(255-a,a,0,0)}
function grid(r,s,fn,rev=false){let a=P.length/3;for(let i=0;i<=r;i++)for(let j=0;j<=s;j++)v(...fn(i/r,j/s));for(let i=0;i<r;i++)for(let j=0;j<s;j++){let x=a+i*(s+1)+j,y=x+1,z=x+s+1,q=z+1;I.push(...(rev?[x,z,y,y,z,q]:[x,y,z,y,q,z]))}}
function color(t,a){
let y=Math.sin(a),c=mix(coat,belly,smooth((-y+.1)*1.5)),u=t*35,v=a/tau*16,dx=u-Math.floor(u)-.5,dy=v-Math.floor(v)-.5;
if(shape==="trout"){c=mix(c,[.68,.32,.44],Math.exp(-Math.pow(y/.22,2))*.62);c=mix(c,[.10,.15,.13],smooth((.22-Math.hypot(dx,dy))*12)*smooth((y+.4)*2));}
if(shape==="cod"||shape==="lungfish"||shape==="coelacanth"){let n=Math.sin(t*77+a*11)*Math.cos(t*33-a*13);c=mix(c,shape==="coelacanth"?[.68,.72,.72]:[.18,.21,.13],smooth((n-.35)*2)*.72);}
if(shape==="tuna")c=mix(c,[.71,.76,.75],smooth((.32-y)*4)*.45);
if(shape==="arapaima"&&t<.56){let row=Math.floor(v),cell=Math.abs(Math.sin(Math.PI*(u+(row%2)*.5)));c=mix(c,[.65,.20,.12],smooth((.32-cell)*4)*smooth((.60-t)*3));}
if(shape==="piranha")c=mix(c,[.82,.32,.16],smooth((-y-.10)*3)*smooth((t-.22)*4));
if(eel)c=mix(c,[.25,.20,.13],.12*(1+Math.sin(t*38+a*3)));
return c.map(x=>cl(x+.025*Math.sin(t*127+a*9)));
}
function radius(t){
let pts=eel?[[0,.01],[.08,.32],[.25,.66],[.52,.86],[.78,1],[.93,.90],[1,.20]]:shape==="piranha"?[[0,.02],[.14,.14],[.32,.48],[.52,1],[.76,.94],[.91,.65],[1,.04]]:shape==="arapaima"?[[0,.03],[.13,.30],[.30,.65],[.50,.88],[.76,1],[.94,.65],[1,.04]]:shape==="cod"?[[0,.02],[.13,.17],[.30,.49],[.55,.85],[.78,1],[.93,.78],[1,.04]]:[[0,.025],[.14,.12],[.32,.44],[.55,.92],[.73,1],[.88,.72],[1,.008]];
for(let i=1;i<pts.length;i++)if(t<=pts[i][0]){let [a,x]=pts[i-1],[b,y]=pts[i];return x+(y-x)*smooth((t-a)/(b-a))}return .005;
}
function weights(t){if(t>.77)return[body,head,smooth((t-.77)/.15)];if(t>.43)return[body,body,0];let f=cl((.43-t)/.39)*4,i=Math.min(3,Math.floor(f));return[i===0?body:tail[i-1],tail[i],f-i]}
grid(rings,res,(t,u)=>{let a=u*tau,r=radius(t),x=Math.cos(a)*w*.5*r,y=Math.sin(a)*h*.5*r;if(shape==="tuna"){y*=1.04;x*=1.12}if(shape==="piranha")y*=1.12;if(eel)y*=.88;let [j,k,b]=weights(t);return[[x,y,(t-.5)*L],color(t,a),[t,u],j,k,b]});
function foil(base,tip,chord,thick,j,k,col,vertical=false){grid(Math.max(5,Math.floor(rings*.32)),Math.max(8,Math.floor(res*.55)),(t,u)=>{let a=u*tau,p=mix(base,tip,t),c=chord*(.018+.982*Math.pow(1-t,.72)),r=thick*(.02+.98*Math.sin(Math.PI*(.12+.88*t)));p[2]+=Math.cos(a)*c*.5;p[vertical?0:1]+=Math.sin(a)*r;return[p,mix(col,belly,smooth(-Math.sin(a))*.32),[t,u],j,k,t]},vertical?tip[1]<base[1]:tip[0]>base[0])}
function ell(center,scale,col,j){grid(Math.max(5,Math.floor(res*.36)),Math.max(8,Math.floor(res*.6)),(t,u)=>{let a=u*tau,b=t*Math.PI;return[[center[0]+scale[0]*Math.sin(b)*Math.cos(a),center[1]+scale[1]*Math.cos(b),center[2]+scale[2]*Math.sin(b)*Math.sin(a)],col,[t,u],j,j,0 ]},false)}

// Species-specific fin arrangements; all appendages share the skinned mesh.
if(!eel){
for(let i=0;i<2;i++){let s=i===0?-1:1,[j,k]=fins[i],long=shape==="coelacanth"?1.28:shape==="tuna"?1.30:.91;
if(shape==="coelacanth")ell([s*w*.36,-h*.14,.10*L],[w*.30,h*.15,L*.075],coat,j);
foil([s*w*.29,-h*.13,.12*L],[s*w*long,-h*.23,-.09*L],(shape==="tuna"?.22:.15)*L,h*.075,j,k,coat);
foil([s*w*.16,-h*.34,-.02*L],[s*w*.54,-h*.57,-.16*L],.105*L,h*.04,body,body,coat);
}
function df(z,hh,ch,j=dorsal,col=coat){foil([0,h*.32,z*L],[0,h*.32+hh*L,(z-.045)*L],ch*L,w*.06,j,j,col,true)}
function af(z,hh,ch,j=tail[0]){foil([0,-h*.31,z*L],[0,-h*.31-hh*L,(z-.055)*L],ch*L,w*.055,j,j,belly,true)}
if(shape==="cod"){df(.22,.10,.18);df(-.01,.085,.19);df(-.23,.07,.15,tail[1]);af(-.03,.075,.20);af(-.24,.055,.15,tail[1]);}
else if(shape==="tuna"){df(.12,.16,.20);df(-.14,.10,.11,tail[0]);af(-.14,.10,.11);for(let n=0;n<6;n++){let z=-.21-n*.034,j=tail[Math.min(3,Math.floor(n/2))];df(z,.030*(1-n*.07),.035,j,[.80,.67,.21]);af(z,.026*(1-n*.07),.03,j);}}
else if(shape==="arapaima"){df(-.20,.075,.29,tail[1]);af(-.20,.074,.29,tail[1]);}
else if(shape==="coelacanth"){df(.14,.115,.20);df(-.16,.08,.13,tail[1]);af(-.20,.085,.14,tail[1]);}
else {df(.06,shape==="piranha"?.14:.10,.18);df(-.24,.033,.075,tail[1]);af(-.17,shape==="piranha"?.13:.09,shape==="piranha"?.24:.16);}
let span=shape==="tuna"?.22:shape==="coelacanth"?.115:shape==="arapaima"?.12:.15, swept=shape==="tuna"?-.63:shape==="arapaima"?-.53:-.58;
foil([0,0,-.46*L],[0,span*L,swept*L],.12*L,w*.075,caudal,caudal,coat,true);
foil([0,0,-.46*L],[0,-span*L,swept*L],.12*L,w*.075,caudal,caudal,coat,true);
if(shape==="coelacanth")ell([0,0,-.55*L],[w*.19,h*.30,L*.10],coat,caudal);
}else{
// Extended ribbon fin driven by the same axial weights; electric eel has no dorsal fin.
let r=Math.max(20,rings),k=Math.max(8,Math.floor(res*.5));
grid(r,k,(a,u)=>{let t=.035+a*.75,angle=u*tau,rr=radius(t),z=(t-.5)*L,dep=h*.43*Math.sin(Math.PI*a)**.6;let [j,b,wgt]=weights(t);return [[Math.cos(angle)*h*.045,-h*.35*rr-dep*(.55+.45*Math.sin(angle)),z],mix(coat,belly,.55),[a,u],j,b,wgt]});
if(shape==="lungfish"){grid(r,k,(a,u)=>{let t=.04+a*.41,angle=u*tau,rr=radius(t),dep=h*.38*Math.sin(Math.PI*a)**.7;let [j,b,wgt]=weights(t);return [[Math.cos(angle)*h*.036,h*.35*rr+dep*(.55+.45*Math.sin(angle)),(t-.5)*L],coat,[a,u],j,b,wgt]});for(let s of [-1,1]){let [j,k]=fins[s<0?0:1];foil([s*w*.32,0,.17*L],[s*w*1.7,-h*.50,-.03*L],L*.024,h*.05,j,k,coat);foil([s*w*.22,-h*.19,-.14*L],[s*w*1.2,-h*.60,-.34*L],L*.018,h*.035,tail[0],tail[1],coat);}}
else for(let s of [-1,1]){let [j,k]=fins[s<0?0:1];foil([s*w*.36,0,.33*L],[s*w*.83,-h*.14,.25*L],.08*L,h*.045,j,k,coat);}
}
let ex=w*(eel?.36:.35),ez=L*(eel?.43:.38),er=h*(eel?.067:.09);
for(let s of [-1,1]){
ell([s*ex,h*.09,ez],[er*.55,er,er*1.1],[.14,.16,.12],head);
ell([s*(ex+er*.37),h*.09,ez],[er*.26,er*.67,er*.67],[.018,.024,.021],head);
ell([s*w*.43,-h*.06,L*.235],[w*.016,h*.22,L*.003],[.15,.21,.20],body);}
if(shape==="cod")foil([0,-h*.22,.46*L],[0,-h*.58,.43*L],L*.02,w*.025,jaw,jaw,belly,true);
if(shape==="piranha")ell([0,-h*.18,.435*L],[w*.25,h*.22,L*.065],belly,jaw);
let N=new Float32Array(P.length);for(let i=0;i<I.length;i+=3){let a=I[i]*3,b=I[i+1]*3,c=I[i+2]*3,n=cross(sub(P.slice(b,b+3),P.slice(a,a+3)),sub(P.slice(c,c+3),P.slice(a,a+3)));for(let k of [a,b,c])for(let q=0;q<3;q++)N[k+q]+=n[q]}for(let i=0;i<N.length;i+=3)N.set(norm(Array.from(N.slice(i,i+3))),i);
function png(data,n){let u32=v=>[(v>>>24)&255,(v>>>16)&255,(v>>>8)&255,v&255];function crc(a){let c=0xffffffff;for(let x of a){c^=x;for(let k=0;k<8;k++)c=(c>>>1)^((c&1)?0xedb88320:0)}return(c^0xffffffff)>>>0}function chunk(tag,body){let a=Array.from(tag,c=>c.charCodeAt(0)).concat(Array.from(body));return u32(body.length).concat(a,u32(crc(a)))}let z=[120,1],a=1,b=0;for(let i=0;i<data.length;i+=65535){let l=Math.min(65535,data.length-i),inv=(~l)&65535;z.push(i+l===data.length?1:0,l&255,l>>>8,inv&255,inv>>>8);for(let k=i;k<i+l;k++){let v=data[k];z.push(v);a=(a+v)%65521;b=(b+a)%65521}}z.push(...u32((b<<16)|a));return Uint8Array.from([137,80,78,71,13,10,26,10].concat(chunk("IHDR",[...u32(n),...u32(n),8,2,0,0,0]),chunk("IDAT",z),chunk("IEND",[])))}
let size=128,maps=[0,1,2].map(()=>new Uint8Array(size*(size*3+1)));function height(x,y){let u=x/size,v=y/size;if(eel)return cl(.5+.09*Math.cos(tau*(u*12+v*7))+.06*Math.sin(tau*(u*21-v*13)));let r=Math.floor(v*16),a=(u*16+(r%2)*.5)%1-.5,b=(v*16)%1-.5;return cl(.26+.55*Math.pow(cl(1-2*Math.hypot(a,b*.7)),.7)+.08*Math.sin(tau*(u*7+v*11)));}
for(let y=0;y<size;y++)for(let x=0;x<size;x++){let a=height(x,y),i=y*(size*3+1)+1+x*3,g=Math.round(238+16*a),dx=(height(x+1,y)-height(x-1,y))*.4,dy=(height(x,y+1)-height(x,y-1))*.4,l=Math.hypot(dx,dy,1);maps[0].set([g,g,g],i);maps[1].set([255,Math.round(255*((fish?.37:.48)+.12*(.5-a))),0],i);maps[2].set([Math.round(127.5*(1-dx/l)),Math.round(127.5*(1-dy/l)),Math.round(127.5*(1+1/l))],i)}
let chunks=[],views=[],acc=[],offset=0;function bytes(arr,target){let pad=(4-offset%4)%4;if(pad){chunks.push(new Uint8Array(pad));offset+=pad}let v={buffer:0,byteOffset:offset,byteLength:arr.length};if(target)v.target=target;chunks.push(arr);offset+=arr.length;return views.push(v)-1}
function put(a,kind,type,normalized=false,target=0,limits=false){let size=kind==="f"?4:kind==="s"?2:1,arr=new Uint8Array(a.length*size),dv=new DataView(arr.buffer);a.forEach((x,i)=>kind==="f"?dv.setFloat32(i*4,x,true):kind==="s"?dv.setUint16(i*2,x,true):arr[i]=x);let n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16}[type],q={bufferView:bytes(arr,target),componentType:kind==="f"?5126:kind==="s"?5123:5121,count:a.length/n,type};if(normalized)q.normalized=true;if(limits){q.min=Array(n).fill(Infinity);q.max=Array(n).fill(-Infinity);for(let i=0;i<a.length;i++){q.min[i%n]=Math.min(q.min[i%n],a[i]);q.max[i%n]=Math.max(q.max[i%n],a[i])}}return acc.push(q)-1}
if(P.length/3>65535||P.some(x=>!Number.isFinite(x))||I.some(x=>x>=P.length/3)||J.some(x=>x>=bones.length))throw Error("geometry");for(let i=0;i<W.length;i+=4)if(W.slice(i,i+4).reduce((a,b)=>a+b,0)!==255)throw Error("weights");
const attrs={POSITION:put(P,"f","VEC3",false,34962,true),NORMAL:put(N,"f","VEC3",false,34962),COLOR_0:put(C,"b","VEC4",true,34962),TEXCOORD_0:put(U,"f","VEC2",false,34962),JOINTS_0:put(J,"b","VEC4",false,34962),WEIGHTS_0:put(W,"b","VEC4",true,34962)},indices=put(I,"s","SCALAR",false,34963);let ib=[];for(let p of world)ib.push(1,0,0,0,0,1,0,0,0,0,1,0,-p[0],-p[1],-p[2],1);
const ibm=put(ib,"f","MAT4"),nodes=bones.map((b,i)=>{let n={name:b.name,translation:b.t},c=bones.map((x,k)=>x.parent===i?k:-1).filter(k=>k>=0);if(c.length)n.children=c;return n});nodes.push({name:id+"_Skin",mesh:0,skin:0});
let clips=[["idle",pace*2],["swim",pace],["flee",pace*.60],["alert",pace*1.2],["feed",pace*1.5],...(shape==="piranha"?[["bite",.8]]:[])],animations=[];for(let [name,dur] of clips){let K=25,input=put(Array.from({length:K},(_,i)=>dur*i/(K-1)),"f","SCALAR",false,0,true),samplers=[],channels=[];function ch(j,axis,fn){let a=[];for(let i=0;i<K;i++){let v=fn(i/(K-1))*.5;a.push(...axis.map(x=>x*Math.sin(v)),Math.cos(v))}let output=put(a,"f","VEC4"),s=samplers.push({input,output,interpolation:"LINEAR"})-1;channels.push({sampler:s,target:{node:j,path:"rotation"}})}let a=name==="flee"?.25:name==="swim"?.15:name==="idle"?.025:.055;tail.forEach((j,i)=>ch(j,[0,1,0],t=>Math.sin(t*tau-i*.63)*a*(.6+i*.19)*(eel?1.8:1)));ch(caudal,[0,1,0],t=>Math.sin(t*tau-2.5)*a*.65);fins.forEach(([j,k],i)=>{let s=i===0?-1:1;ch(j,[0,0,1],t=>s*Math.sin(t*tau)*(ray?(name==="flee"?.8:name==="swim"?.52:.13):.04));ch(k,[0,0,1],t=>s*Math.sin(t*tau-.45)*(ray?.30:.025))});ch(head,[1,0,0],t=>name==="feed"?-.08*Math.sin(Math.PI*t)**2:.014*Math.sin(t*tau));ch(jaw,[1,0,0],t=>name==="bite"?-.35*Math.sin(Math.PI*t)**4:name==="feed"?-.15*Math.sin(Math.PI*t)**2:0);animations.push({name,samplers,channels})}
let images=maps.map(a=>({bufferView:bytes(png(a,size)),mimeType:"image/png"})),mat={name:id+"_surface",doubleSided:true,pbrMetallicRoughness:{baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:1,metallicRoughnessTexture:{index:1}},normalTexture:{index:2,scale:.4}};
let bin=new Uint8Array((offset+3)&~3),at=0;for(let c of chunks){bin.set(c,at);at+=c.length}let doc={asset:{version:"2.0",generator:"WILDHAVEN P05 batch18 fish/eel parametric candidate",extras:{species:id,lod:level,review:"unverified"}},scene:0,scenes:[{nodes:[0,bones.length]}],nodes,meshes:[{name:id,primitives:[{attributes:attrs,indices,material:0}]}],materials:[mat],images,textures:images.map((_,i)=>({source:i,sampler:0})),samplers:[{magFilter:9729,minFilter:9987,wrapS:10497,wrapT:10497}],skins:[{name:"Skeleton",inverseBindMatrices:ibm,skeleton:0,joints:bones.map((_,i)=>i)}],animations,buffers:[{byteLength:bin.length}],bufferViews:views,accessors:acc};
let json=JSON.stringify(doc),jlen=(json.length+3)&~3,glb=new Uint8Array(28+jlen+bin.length),dv=new DataView(glb.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,glb.length,true);dv.setUint32(12,jlen,true);dv.setUint32(16,0x4e4f534a,true);glb.fill(32,20,20+jlen);for(let i=0;i<json.length;i++)glb[20+i]=json.charCodeAt(i);dv.setUint32(20+jlen,bin.length,true);dv.setUint32(24+jlen,0x004e4942,true);glb.set(bin,28+jlen);return{glb,vertices:P.length/3,triangles:I.length/3,joints:bones.length,clips:clips.map(x=>x[0]),texture_size:size};
}
export {rows,build};
