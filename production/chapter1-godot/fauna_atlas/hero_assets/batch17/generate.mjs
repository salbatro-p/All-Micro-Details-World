const rows=[
  [
    "carcharodon_carcharias",
    "shark",
    4.9,
    0.55,
    0.57,
    "pointed",
    [
      0.39,
      0.48,
      0.53
    ],
    [
      0.82,
      0.85,
      0.8
    ],
    1.45
  ],
  [
    "galeocerdo_cuvier",
    "shark",
    6.375,
    0.68,
    0.765,
    "stripe",
    [
      0.39,
      0.46,
      0.46
    ],
    [
      0.81,
      0.82,
      0.73
    ],
    1.75
  ],
  [
    "sphyrna_mokarran",
    "shark",
    6.1875,
    0.66,
    0.7425,
    "hammer",
    [
      0.48,
      0.56,
      0.53
    ],
    [
      0.82,
      0.85,
      0.76
    ],
    1.65
  ],
  [
    "rhincodon_typus",
    "shark",
    14.625,
    1.56,
    1.755,
    "spot",
    [
      0.27,
      0.4,
      0.44
    ],
    [
      0.76,
      0.8,
      0.76
    ],
    2.65
  ],
  [
    "mobula_birostris",
    "ray",
    5.25,
    1.9,
    0.375,
    "wing",
    [
      0.24,
      0.34,
      0.39
    ],
    [
      0.83,
      0.86,
      0.82
    ],
    2.4
  ],
  [
    "salmo_salar",
    "fish",
    1.218,
    0.154,
    0.238,
    "speckle",
    [
      0.47,
      0.58,
      0.58
    ],
    [
      0.77,
      0.82,
      0.81
    ],
    0.95
  ]
];
function build(d,level=0){
const [id,kind,L,w,h,shape,coat,belly,pace]=d,ray=kind==="ray",fish=kind==="fish",P=[],C=[],U=[],J=[],W=[],I=[],bones=[],world=[],tau=2*Math.PI,cl=x=>Math.max(0,Math.min(1,x)),mix=(a,b,t)=>a.map((x,i)=>x+(b[i]-x)*t),sub=(a,b)=>a.map((x,i)=>x-b[i]),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],norm=a=>{let l=Math.hypot(...a);return l<1e-10?[0,1,0]:a.map(x=>x/l)},smooth=x=>{let t=cl(x);return t*t*(3-2*t)},res=[40,24,12][level],rings=[64,36,18][level];
function bone(name,p,parent=-1){let i=bones.length;world.push(p);bones.push({name,parent,t:parent<0?p:sub(p,world[parent])});return i}
let root=bone("Root",[0,0,0]),body=bone("Body",[0,0,.1*L],root),head=bone("Head",[0,0,.30*L],body),tail=[],parent=body;for(let i=0;i<4;i++){parent=bone("Tail_"+i,[0,0,(-.06-i*.10)*L],parent);tail.push(parent)}
let fins=[];for(let s of [-1,1]){let j=bone("Pectoral_"+s,[s*w*.28,0,.12*L],body),k=bone("Pectoral_tip_"+s,[s*w*(ray?1.25:.65),0,-.03*L],j);fins.push([j,k])}
let dorsal=bone("Dorsal",[0,h*.35,.02*L],body),caudal=bone("Caudal",[0,0,-.43*L],tail[3]),jaw=bone("Jaw",[0,-h*.16,.36*L],head);
function v(p,c,uv,j,k=j,t=0){P.push(...p);C.push(...c.map(x=>Math.round(cl(x)*255)),255);U.push(...uv);J.push(j,k,0,0);let a=Math.round(cl(t)*255);W.push(255-a,a,0,0)}
function grid(r,s,fn,rev=false){let a=P.length/3;for(let i=0;i<=r;i++)for(let j=0;j<=s;j++)v(...fn(i/r,j/s));for(let i=0;i<r;i++)for(let j=0;j<s;j++){let x=a+i*(s+1)+j,y=x+1,z=x+s+1,q=z+1;I.push(...(rev?[x,z,y,y,z,q]:[x,y,z,y,q,z]))}}
function color(t,a){let y=Math.sin(a),c=mix(coat,belly,smooth((-y+.1)*1.6));if(shape==="stripe")c=mix(c,[.17,.23,.22],smooth((Math.cos(t*63+Math.sin(a*3)*1.3)-.52)*3)*smooth((y+.2)*2)*.7);if(shape==="spot"||shape==="speckle"){let u=t*(shape==="spot"?20:26),v=a/tau*12,dx=u-Math.floor(u)-.5,dy=v-Math.floor(v)-.5;c=mix(c,shape==="spot"?[.84,.86,.76]:[.18,.23,.22],smooth((.30-Math.hypot(dx,dy))*10)*smooth((y+.2)*3))}return c.map(x=>cl(x+.022*Math.sin(t*127+a*9)))}
function radius(t){let pts=shape==="spot"?[[0,.04],[.15,.10],[.35,.40],[.55,.84],[.74,1],[.92,.86],[1,.25]]:[[0,.035],[.14,.12],[.32,.44],[.55,.92],[.73,1],[.88,.72],[1,.005]];for(let i=1;i<pts.length;i++)if(t<=pts[i][0]){let [a,x]=pts[i-1],[b,y]=pts[i];return x+(y-x)*smooth((t-a)/(b-a))}return .005}
function weights(t){if(t>.77)return[body,head,smooth((t-.77)/.15)];if(t>.43)return[body,body,0];let f=cl((.43-t)/.39)*4,i=Math.min(3,Math.floor(f));return[i===0?body:tail[i-1],tail[i],f-i]}
grid(rings,res,(t,u)=>{let a=u*tau,r=radius(t),x=Math.cos(a)*w*.5*r,y=Math.sin(a)*h*.5*r;if(ray&&t<.38){x*=.15;y*=.30}let [j,k,b]=weights(t);return[[x,y,(t-.5)*L],color(t,a),[t,u],j,k,b]});
function foil(base,tip,chord,thick,j,k,col,vertical=false){grid(Math.max(5,Math.floor(rings*.32)),Math.max(8,Math.floor(res*.55)),(t,u)=>{let a=u*tau,p=mix(base,tip,t),c=chord*(.018+.982*Math.pow(1-t,.72)),r=thick*(.02+.98*Math.sin(Math.PI*(.12+.88*t)));p[2]+=Math.cos(a)*c*.5;p[vertical?0:1]+=Math.sin(a)*r;return[p,mix(col,belly,smooth(-Math.sin(a))*.32),[t,u],j,k,t]},vertical?tip[1]<base[1]:tip[0]>base[0])}
function ell(center,scale,col,j){grid(Math.max(5,Math.floor(res*.36)),Math.max(8,Math.floor(res*.6)),(t,u)=>{let a=u*tau,b=t*Math.PI;return[[center[0]+scale[0]*Math.sin(b)*Math.cos(a),center[1]+scale[1]*Math.cos(b),center[2]+scale[2]*Math.sin(b)*Math.sin(a)],col,[t,u],j,j,0]},true)}
for(let i=0;i<2;i++){let s=i===0?-1:1,[j,k]=fins[i];foil([s*w*.29,0,.12*L],[s*w*(ray?1.85:fish?.95:1.25),ray?h*.03:-h*.15,(ray?-.025:-.13)*L],(ray?.39:fish?.14:.23)*L,h*(ray?.18:.10),j,k,coat);if(!ray&&!fish)foil([s*w*.20,-h*.12,-.14*L],[s*w*.59,-h*.16,-.24*L],.10*L,h*.04,tail[0],tail[0],coat)}
if(!ray){foil([0,h*.32,.045*L],[0,h*.40+(shape==="hammer"?.19:fish?.12:.14)*L,-.075*L],.20*L,w*.085,dorsal,dorsal,coat,true);if(!fish)foil([0,h*.1,-.28*L],[0,h*.1+.045*L,-.34*L],.07*L,w*.035,tail[2],tail[2],coat,true);foil([0,0,-.46*L],[0,.15*L,-.58*L],.12*L,w*.075,caudal,caudal,coat,true);foil([0,0,-.46*L],[0,-(fish?.135:.108)*L,-.57*L],.11*L,w*.075,caudal,caudal,coat,true)}
if(shape==="hammer")ell([0,0,.40*L],[w*1.18,h*.19,L*.085],coat,head);
if(shape==="spot"||shape==="stripe")ell([0,0,.43*L],[w*(shape==="spot"?.46:.34),h*.22,L*.073],coat,head);
if(ray)for(let s of [-1,1])foil([s*w*.24,0,.34*L],[s*w*.37,h*.15,.52*L],.15*L,h*.13,head,head,coat);
let ex=w*(shape==="hammer"?1.12:shape==="spot"?.42:ray?.40:.31),ez=L*(shape==="hammer"?.41:ray?.31:.37),er=h*(fish?.10:.055);for(let s of [-1,1]){ell([s*ex,h*.09,ez],[er*.55,er,er*1.1],[.10,.12,.11],head);ell([s*(ex+er*.37),h*.09,ez],[er*.26,er*.67,er*.67],[.018,.024,.021],head);if(!ray)for(let g=0;g<(fish?1:5);g++)ell([s*w*.43,-h*.06,L*(.235-g*.018)],[w*.016,h*.21,L*.003],[.15,.21,.20],body)}
if(!fish&&!ray)ell([0,-h*.22,L*.405],[w*.25,h*.025,L*.045],[.14,.17,.15],jaw);
let N=new Float32Array(P.length);for(let i=0;i<I.length;i+=3){let a=I[i]*3,b=I[i+1]*3,c=I[i+2]*3,n=cross(sub(P.slice(b,b+3),P.slice(a,a+3)),sub(P.slice(c,c+3),P.slice(a,a+3)));for(let k of [a,b,c])for(let q=0;q<3;q++)N[k+q]+=n[q]}for(let i=0;i<N.length;i+=3)N.set(norm(Array.from(N.slice(i,i+3))),i);
function png(data,n){let u32=v=>[(v>>>24)&255,(v>>>16)&255,(v>>>8)&255,v&255];function crc(a){let c=0xffffffff;for(let x of a){c^=x;for(let k=0;k<8;k++)c=(c>>>1)^((c&1)?0xedb88320:0)}return(c^0xffffffff)>>>0}function chunk(tag,body){let a=Array.from(tag,c=>c.charCodeAt(0)).concat(Array.from(body));return u32(body.length).concat(a,u32(crc(a)))}let z=[120,1],a=1,b=0;for(let i=0;i<data.length;i+=65535){let l=Math.min(65535,data.length-i),inv=(~l)&65535;z.push(i+l===data.length?1:0,l&255,l>>>8,inv&255,inv>>>8);for(let k=i;k<i+l;k++){let v=data[k];z.push(v);a=(a+v)%65521;b=(b+a)%65521}}z.push(...u32((b<<16)|a));return Uint8Array.from([137,80,78,71,13,10,26,10].concat(chunk("IHDR",[...u32(n),...u32(n),8,2,0,0,0]),chunk("IDAT",z),chunk("IEND",[])))}
let size=64,maps=[0,1,2].map(()=>new Uint8Array(size*(size*3+1)));function height(x,y){return .5+.19*Math.cos(tau*(x*8+y*4)/size)+.12*Math.sin(tau*(x*13-y*9)/size)}
for(let y=0;y<size;y++)for(let x=0;x<size;x++){let a=height(x,y),i=y*(size*3+1)+1+x*3,g=Math.round(238+16*a),dx=(height(x+1,y)-height(x-1,y))*.4,dy=(height(x,y+1)-height(x,y-1))*.4,l=Math.hypot(dx,dy,1);maps[0].set([g,g,g],i);maps[1].set([255,Math.round(255*((fish?.37:.48)+.12*(.5-a))),0],i);maps[2].set([Math.round(127.5*(1-dx/l)),Math.round(127.5*(1-dy/l)),Math.round(127.5*(1+1/l))],i)}
let chunks=[],views=[],acc=[],offset=0;function bytes(arr,target){let pad=(4-offset%4)%4;if(pad){chunks.push(new Uint8Array(pad));offset+=pad}let v={buffer:0,byteOffset:offset,byteLength:arr.length};if(target)v.target=target;chunks.push(arr);offset+=arr.length;return views.push(v)-1}
function put(a,kind,type,normalized=false,target=0,limits=false){let size=kind==="f"?4:kind==="s"?2:1,arr=new Uint8Array(a.length*size),dv=new DataView(arr.buffer);a.forEach((x,i)=>kind==="f"?dv.setFloat32(i*4,x,true):kind==="s"?dv.setUint16(i*2,x,true):arr[i]=x);let n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16}[type],q={bufferView:bytes(arr,target),componentType:kind==="f"?5126:kind==="s"?5123:5121,count:a.length/n,type};if(normalized)q.normalized=true;if(limits){q.min=Array(n).fill(Infinity);q.max=Array(n).fill(-Infinity);for(let i=0;i<a.length;i++){q.min[i%n]=Math.min(q.min[i%n],a[i]);q.max[i%n]=Math.max(q.max[i%n],a[i])}}return acc.push(q)-1}
if(P.length/3>65535||P.some(x=>!Number.isFinite(x))||I.some(x=>x>=P.length/3)||J.some(x=>x>=bones.length))throw Error("geometry");for(let i=0;i<W.length;i+=4)if(W.slice(i,i+4).reduce((a,b)=>a+b,0)!==255)throw Error("weights");
const attrs={POSITION:put(P,"f","VEC3",false,34962,true),NORMAL:put(N,"f","VEC3",false,34962),COLOR_0:put(C,"b","VEC4",true,34962),TEXCOORD_0:put(U,"f","VEC2",false,34962),JOINTS_0:put(J,"b","VEC4",false,34962),WEIGHTS_0:put(W,"b","VEC4",true,34962)},indices=put(I,"s","SCALAR",false,34963);let ib=[];for(let p of world)ib.push(1,0,0,0,0,1,0,0,0,0,1,0,-p[0],-p[1],-p[2],1);
const ibm=put(ib,"f","MAT4"),nodes=bones.map((b,i)=>{let n={name:b.name,translation:b.t},c=bones.map((x,k)=>x.parent===i?k:-1).filter(k=>k>=0);if(c.length)n.children=c;return n});nodes.push({name:id+"_Skin",mesh:0,skin:0});
let clips=[["idle",pace*2],["swim",pace],["flee",pace*.60],["alert",pace*1.2],["feed",pace*1.5],...(kind==="shark"&&shape!=="spot"?[["bite",.8]]:[])],animations=[];for(let [name,dur] of clips){let K=25,input=put(Array.from({length:K},(_,i)=>dur*i/(K-1)),"f","SCALAR",false,0,true),samplers=[],channels=[];function ch(j,axis,fn){let a=[];for(let i=0;i<K;i++){let v=fn(i/(K-1))*.5;a.push(...axis.map(x=>x*Math.sin(v)),Math.cos(v))}let output=put(a,"f","VEC4"),s=samplers.push({input,output,interpolation:"LINEAR"})-1;channels.push({sampler:s,target:{node:j,path:"rotation"}})}let a=name==="flee"?.25:name==="swim"?.15:name==="idle"?.025:.055;tail.forEach((j,i)=>ch(j,[0,1,0],t=>Math.sin(t*tau-i*.63)*a*(.6+i*.19)*(ray?.3:1)));ch(caudal,[0,1,0],t=>Math.sin(t*tau-2.5)*a*.65);fins.forEach(([j,k],i)=>{let s=i===0?-1:1;ch(j,[0,0,1],t=>s*Math.sin(t*tau)*(ray?(name==="flee"?.8:name==="swim"?.52:.13):.04));ch(k,[0,0,1],t=>s*Math.sin(t*tau-.45)*(ray?.30:.025))});ch(head,[1,0,0],t=>name==="feed"?-.08*Math.sin(Math.PI*t)**2:.014*Math.sin(t*tau));ch(jaw,[1,0,0],t=>name==="bite"?-.35*Math.sin(Math.PI*t)**4:name==="feed"?-.15*Math.sin(Math.PI*t)**2:0);animations.push({name,samplers,channels})}
let images=maps.map(a=>({bufferView:bytes(png(a,size)),mimeType:"image/png"})),mat={name:id+"_surface",doubleSided:true,pbrMetallicRoughness:{baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:1,metallicRoughnessTexture:{index:1}},normalTexture:{index:2,scale:.4}};
let bin=new Uint8Array((offset+3)&~3),at=0;for(let c of chunks){bin.set(c,at);at+=c.length}let doc={asset:{version:"2.0",generator:"WILDHAVEN P05 batch17 aquatic parametric candidate",extras:{species:id,lod:level,review:"unverified"}},scene:0,scenes:[{nodes:[0,bones.length]}],nodes,meshes:[{name:id,primitives:[{attributes:attrs,indices,material:0}]}],materials:[mat],images,textures:images.map((_,i)=>({source:i,sampler:0})),samplers:[{magFilter:9729,minFilter:9987,wrapS:10497,wrapT:10497}],skins:[{name:"Skeleton",inverseBindMatrices:ibm,skeleton:0,joints:bones.map((_,i)=>i)}],animations,buffers:[{byteLength:bin.length}],bufferViews:views,accessors:acc};
let json=JSON.stringify(doc),jlen=(json.length+3)&~3,glb=new Uint8Array(28+jlen+bin.length),dv=new DataView(glb.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,glb.length,true);dv.setUint32(12,jlen,true);dv.setUint32(16,0x4e4f534a,true);glb.fill(32,20,20+jlen);for(let i=0;i<json.length;i++)glb[20+i]=json.charCodeAt(i);dv.setUint32(20+jlen,bin.length,true);dv.setUint32(24+jlen,0x004e4942,true);glb.set(bin,28+jlen);return{glb,vertices:P.length/3,triangles:I.length/3,joints:bones.length,clips:clips.map(x=>x[0]),texture_size:size};
}
export {rows,build};
