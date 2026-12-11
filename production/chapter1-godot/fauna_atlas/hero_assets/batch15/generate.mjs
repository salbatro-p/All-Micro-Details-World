// P05 batch15 derived from original batch14 generator. Candidate anatomy and texture, not validated.
const rows=[
  {
    "id": "malayopython_reticulatus",
    "kind": "snake",
    "L": 5.04,
    "w": 0.105,
    "h": 0.105,
    "snout": 0.38,
    "tail": 0.53,
    "pattern": "reticulate",
    "coat": [
      0.7,
      0.63,
      0.52
    ],
    "belly": [
      0.78,
      0.71,
      0.53
    ],
    "dark": [
      0.2,
      0.25,
      0.17
    ],
    "rough": 0.59,
    "pace": 0.85
  },
  {
    "id": "eunectes_murinus",
    "kind": "snake",
    "L": 4.8,
    "w": 0.16,
    "h": 0.16,
    "snout": 0.42,
    "tail": 0.46,
    "pattern": "spots",
    "coat": [
      0.49,
      0.55,
      0.34
    ],
    "belly": [
      0.78,
      0.71,
      0.53
    ],
    "dark": [
      0.2,
      0.25,
      0.17
    ],
    "rough": 0.59,
    "pace": 0.72
  },
  {
    "id": "crotalus_atrox",
    "kind": "snake",
    "L": 1.608,
    "w": 0.045,
    "h": 0.045,
    "snout": 0.38,
    "tail": 0.22,
    "pattern": "diamond",
    "coat": [
      0.73,
      0.64,
      0.5
    ],
    "belly": [
      0.78,
      0.71,
      0.53
    ],
    "dark": [
      0.24,
      0.21,
      0.16
    ],
    "rough": 0.59,
    "pace": 1
  },
  {
    "id": "vipera_berus",
    "kind": "snake",
    "L": 0.768,
    "w": 0.023,
    "h": 0.023,
    "snout": 0.38,
    "tail": 0.11,
    "pattern": "zigzag",
    "coat": [
      0.62,
      0.55,
      0.48
    ],
    "belly": [
      0.78,
      0.71,
      0.53
    ],
    "dark": [
      0.19,
      0.17,
      0.15
    ],
    "rough": 0.59,
    "pace": 1.12
  },
  {
    "id": "titanoboa_cerrejonensis",
    "kind": "snake",
    "L": 12.5,
    "w": 0.36,
    "h": 0.36,
    "snout": 0.4,
    "tail": 1.5,
    "pattern": "spots",
    "coat": [
      0.37,
      0.44,
      0.29
    ],
    "belly": [
      0.65,
      0.58,
      0.4
    ],
    "dark": [
      0.14,
      0.2,
      0.12
    ],
    "rough": 0.59,
    "pace": 0.63
  },
  {
    "id": "sarcosuchus_imperator",
    "kind": "croc",
    "L": 8.2,
    "w": 0.68,
    "h": 0.52,
    "snout": 0.98,
    "tail": 3.65,
    "pattern": "scales",
    "coat": [
      0.44,
      0.47,
      0.38
    ],
    "belly": [
      0.61,
      0.6,
      0.43
    ],
    "dark": [
      0.23,
      0.29,
      0.24
    ],
    "rough": 0.77,
    "pace": 0.68
  },
  {
    "id": "deinosuchus_riograndensis",
    "kind": "croc",
    "L": 8.5,
    "w": 0.93,
    "h": 0.6,
    "snout": 0.49,
    "tail": 3.75,
    "pattern": "scales",
    "coat": [
      0.44,
      0.48,
      0.4
    ],
    "belly": [
      0.61,
      0.6,
      0.43
    ],
    "dark": [
      0.23,
      0.29,
      0.24
    ],
    "rough": 0.77,
    "pace": 0.65
  },
  {
    "id": "pinguinus_impennis",
    "kind": "penguin",
    "L": 0.81,
    "w": 0.24,
    "h": 0.26,
    "snout": 0.15,
    "tail": 0.12,
    "pattern": "feathers",
    "coat": [
      0.07,
      0.085,
      0.095
    ],
    "belly": [
      0.88,
      0.87,
      0.81
    ],
    "dark": [
      0.035,
      0.052,
      0.075
    ],
    "rough": 0.76,
    "pace": 0.96
  }
];
function build(d,level=0){
const tau=Math.PI*2,cl=(v,a=0,b=1)=>Math.max(a,Math.min(b,v)),mix=(a,b,t)=>a.map((x,i)=>x+(b[i]-x)*t),add=(a,b)=>a.map((x,i)=>x+b[i]),sub=(a,b)=>a.map((x,i)=>x-b[i]),mul=(a,t)=>a.map(x=>x*t),dot=(a,b)=>a.reduce((r,x,i)=>r+x*b[i],0),cross=(a,b)=>[a[1]*b[2]-a[2]*b[1],a[2]*b[0]-a[0]*b[2],a[0]*b[1]-a[1]*b[0]],unit=a=>mul(a,1/Math.max(1e-9,Math.hypot(...a))),frac=x=>x-Math.floor(x);
const P=[],C=[],UV=[],J=[],W=[],I=[],bones=[],world=[],motion=[],legs=[],flippers=[],axial=[];const res=[32,16,8][level],rings=[64,32,16][level];
const bone=(name,p,parent=-1)=>{let i=bones.length;world.push(p);bones.push({name,parent,t:parent<0?p:sub(p,world[parent])});return i};
let root=bone("Root",[0,0,0]),spine=bone("Spine",[0,0,0],root),head=-1,jaw=-1;
function v(p,n,c,uv,j,k=j,t=0){let i=P.length/3;P.push(...p);C.push(...c.map(x=>Math.round(cl(x)*255)),255);UV.push(...uv);J.push(j,k,0,0);let w=Math.round(cl(t)*255);W.push(255-w,w,0,0);return i;}
function tri(a,b,c){if(a!==b&&b!==c&&c!==a)I.push(a,b,c)}
function pigmentation(u,t,side,kind){let c=mix(d.coat,d.belly,cl((-side-.12)*1.2));let n=.94+.06*Math.sin(t*82+u*41)+.025*Math.sin(u*173-t*137);
if(kind==="snake"){let z=Math.sin(t*55+Math.sin(u*tau*2)*1.7);if(d.id==="python_regius"){let mask=Math.sin(t*44+Math.cos(u*tau)*2.4)*Math.cos(u*tau*3+t*6);c=mix(c,d.dark,cl((mask+.24)*1.5)*.88)}else if(d.id==="ophiophagus_hannah")c=mix(c,d.dark,cl((z-.35)*1.4)*.64);else if(d.pattern==="reticulate"){let a=Math.sin(t*95+Math.cos(u*tau)*4),b=Math.cos(u*tau*4-t*45);c=mix(c,d.dark,cl((Math.abs(a*b)-.45)*2.6)*.83)}else if(d.pattern==="spots"){let a=Math.cos(t*60)*Math.cos(u*tau*3);c=mix(c,d.dark,cl((a-.28)*2.2)*.9)}else if(d.pattern==="diamond"){let a=Math.abs(Math.sin(t*48))+Math.abs(Math.sin(u*tau*2));c=mix(c,d.dark,cl((.95-a)*2.1)*.8)}else if(d.pattern==="zigzag"){let a=Math.abs(Math.sin(t*52+Math.sin(u*tau)*3));c=mix(c,d.dark,cl((.43-a)*3)*.85)}else c=mix(c,d.dark,cl((z-.7)*2)*.25);}
if(kind==="croc")c=mix(c,d.dark,cl((Math.sin(t*47+Math.cos(u*tau)*2)-.18)*.8)*.48);
return c.map(x=>cl(x*n));}
function tube(points,segments,tag,weights=null){
let start=P.length/3,N=points.length;
for(let q=0;q<N;q++){let a=points[q],t=q/(N-1),prev=points[Math.max(0,q-1)].p,next=points[Math.min(N-1,q+1)].p,T=unit(sub(next,prev)),A=unit(cross(T,Math.abs(T[1])>.92?[0,0,1]:[0,1,0])),B=unit(cross(T,A));for(let s=0;s<=segments;s++){let u=s/segments,cs=Math.cos(u*tau),sn=Math.sin(u*tau),p=add(a.p,add(mul(A,a.rx*cs),mul(B,a.ry*sn)));let col=typeof tag==="function"?tag(p,u,t,sn):tag;let ww=weights?weights(q,t):[a.j,a.j,0];v(p,null,col,[u,t],ww[0],ww[1],ww[2]);}}
for(let q=0;q<N-1;q++)for(let s=0;s<segments;s++){let a=start+q*(segments+1)+s,b=a+segments+1;tri(a,a+1,b);tri(a+1,b+1,b);}
}
function ell(center,r,j,col,seg=Math.max(8,Math.floor(res*.75)),nr=Math.max(5,Math.floor(res*.55))){
let a=[];for(let i=0;i<=nr;i++){let t=i/nr,phi=Math.PI*t,a1=Math.max(.001,Math.sin(phi));a.push({p:add(center,[0,-r[1]*Math.cos(phi),0]),rx:r[0]*a1,ry:r[2]*a1,j});}tube(a,seg,col);}
function limb(a,b,r1,r2,j,col,seg=Math.max(6,res/2)){tube([{p:a,rx:r1*.025,ry:r1*.025,j},{p:mix(a,b,.16),rx:r1,ry:r1*.76,j},{p:mix(a,b,.72),rx:r2,ry:r2*.8,j},{p:b,rx:r2*.035,ry:r2*.035,j}],Math.floor(seg),col);}
const L=d.L,R=d.w,H=d.h;
if(d.kind==="croc"){
let tailBase=L*.14,front=-L*.22,cy=H*.95;let sections=[{z:front,r:R*.40,h:H*.55},{z:-L*.13,r:R*.89,h:H*.90},{z:0,r:R,h:H},{z:tailBase,r:R*.63,h:H*.68}];
let last=spine;for(let i=0;i<9;i++){let t=i/8,z=tailBase+d.tail*t,j=bone("Tail"+i,[0,cy*(1-.55*t),z],last);axial.push(j);last=j;}
const body=[];for(let i=0;i<=Math.floor(rings*.5);i++){let t=i/Math.floor(rings*.5),z=front+(tailBase-front)*t,r=R*(.40+.60*Math.sin(t*Math.PI*.88)),h=H*(.55+.45*Math.sin(t*Math.PI*.88));body.push({p:[0,cy,z],rx:r,ry:h,j:spine});}
for(let i=1;i<=rings;i++){let t=i/rings,j=axial[Math.min(8,Math.floor(t*8))];body.push({p:[0,cy*(1-.55*t),tailBase+d.tail*t],rx:R*.63*Math.pow(1-t,.85)+R*.012,ry:H*.70*Math.pow(1-t,.9)+H*.008,j});}
tube(body,res,(p,u,t,sn)=>pigmentation(u,t,sn,"croc"),(q,t)=>{let j=body[q].j;if(j===spine)return [spine,spine,0];let i=axial.indexOf(j),next=axial[Math.min(8,i+1)];return[j,next,cl(((q-Math.floor(rings*.5))/rings)*8-i)];});
let hz=front-L*.035,hy=cy+H*.05;head=bone("Head",[0,hy,hz],spine);jaw=bone("Jaw",[0,hy-H*.18,hz],head);let sl=L*(.10+d.snout*.12),tip=hz-sl,wide=d.id==="sarcosuchus_imperator"?.23:d.id==="deinosuchus_riograndensis"?.91:.50;
let makeJaw=(lower)=>{let j=lower?jaw:head,ys=hy+(lower?-H*.25:H*.12),arr=[{p:[0,ys,hz+L*.045],rx:R*.10,ry:H*.08,j},{p:[0,ys,hz],rx:R*.79,ry:H*(lower?.30:.50),j}];for(let i=1;i<=Math.max(4,Math.floor(rings/5));i++){let t=i/Math.max(4,Math.floor(rings/5));arr.push({p:[0,ys+(lower?-.015:.01)*L*t,hz-sl*t],rx:R*(wide+(1-t)*(.78-wide))*(t===1?.78:1),ry:H*(lower?.18:.28)*(1-.42*t),j});}arr.push({p:[0,ys,tip-L*.012],rx:R*.012,ry:H*.012,j});tube(arr,res,(p,u,t,sn)=>mix(d.coat,d.belly,lower?.38:Math.max(0,-sn)*.25));};
makeJaw(false);makeJaw(true);
for(let side of [-1,1]){
let eye=[side*R*.58,hy+H*.42,hz-L*.018];ell(eye,[R*.23,H*.24,L*.027],head,d.coat);ell(add(eye,[side*R*.10,H*.04,-L*.005]),[R*.102,H*.105,L*.012],head,[.66,.49,.14]);ell(add(eye,[side*R*.17,H*.04,-L*.008]),[R*.038,H*.092,L*.006],head,[.025,.025,.014]);
let nost=[side*R*wide*.57,hy+H*.27,tip+sl*.13];ell(nost,[R*.10,H*.10,L*.009],head,d.dark);
for(let i=0;i<(level===0?13:level===1?7:3);i++){let t=(i+.6)/(level===0?13:level===1?7:3),x=side*R*(wide+(1-t)*(.75-wide))*.88,z=hz-sl*t,y=hy-H*.12;limb([x,y,z],[x,y-H*(.13+.06*Math.sin(i)),z-L*.004],R*.042,R*.007,head,[.82,.76,.61],6);}
for(let i=0;i<2;i++){let z=i===0?-L*.15:L*.10,a=[side*R*.67,cy-H*.10,z],b=[side*R*1.35,H*.43,z+L*(i===0?.045:-.03)],c=[side*R*1.48,H*.13,z-L*.015];let j=bone("Limb"+i+side,a,spine),k=bone("Hock"+i+side,b,j),f=bone("Foot"+i+side,c,k);legs.push([j,k,f]);limb(a,b,R*.23,R*.17,j,d.coat);limb(b,c,R*.16,R*.11,k,d.coat);ell(c,[R*.23,H*.10,L*.037],f,d.dark);for(let toe=0;toe<(i===0?5:4);toe++){let q=add(c,[(toe-(i===0?2:1.5))*R*.085,0,0]);limb(q,add(q,[side*R*.06,-H*.035,-L*.033]),R*.043,R*.008,f,d.dark,6);}}
}
if(d.id==="gavialis_gangeticus")ell([0,hy+H*.22,tip+sl*.10],[R*.27,H*.30,L*.021],head,d.coat);
if(d.id==="caiman_crocodilus")limb([-R*.45,hy+H*.43,hz],[R*.45,hy+H*.43,hz],H*.10,H*.10,head,d.dark);
let ridgeN=[19,11,6][level];for(let i=0;i<ridgeN;i++){let t=i/(ridgeN-1),z=-L*.13+(L*.27+d.tail*.79)*t,tailT=cl((z-tailBase)/d.tail),r=R*(z<tailBase?.86:.63*Math.pow(1-tailT,.85)),y=cy*(1-.55*tailT)+H*(z<tailBase?.90:.70*Math.pow(1-tailT,.9)),j=z<tailBase?spine:axial[Math.min(8,Math.floor(tailT*8))];for(let side of [-1,1]){let x=side*r*.39;ell([x,y,z],[r*.18,H*.19*(1-.65*tailT),L*.020],j,d.dark,level===0?8:6,5);}}
}else if(d.kind==="snake"){
let cobra=false,N=24,pts=[],parent=spine;
function path(t){if(cobra){let u=cl((t-.66)/.34),z=L*(.44-.77*t),y=R*.92+L*.23*Math.pow(u,1.55),x=L*.095*Math.sin(t*10)*(1-u);return[x,y,z]}let z=L*(.5-t),x=L*.055*Math.sin(t*tau*1.65);return[x,R*(1+.10*Math.sin(t*6)),z];}
for(let i=0;i<=N;i++){let t=i/N,j=bone("Body"+i,path(t),parent);axial.push(j);parent=j;}
let n=rings*2;for(let i=0;i<=n;i++){let t=i/n,p=path(t),hood=cobra?Math.exp(-(((t-.89)/.085)**2)):0,r=R*(.20+.80*Math.sin(Math.PI*cl(t*1.10))**.55),j=axial[Math.min(N,Math.floor(t*N))];pts.push({p,rx:r*(1+hood*(d.id==="naja_naja"?2.2:1.5)),ry:r*(1-.47*hood),j});}
tube(pts,res,(p,u,t,sn)=>{let c=pigmentation(u,t,sn,"snake");if(d.id==="naja_naja"&&t>.79&&t<.97&&sn>.1){let a=Math.abs(Math.cos(u*tau));let m=Math.exp(-(((a-.52)/.18)**2)-(((t-.89)/.042)**2));c=mix(c,d.dark,m*.96)}return c},(q,t)=>{let i=Math.min(N,Math.floor(t*N));return[axial[i],axial[Math.min(N,i+1)],t*N-i]});
let hp=path(1),direction=unit(sub(hp,path(.97)));head=bone("Head",hp,axial[N]);jaw=bone("Jaw",hp,head);let tip=add(hp,mul(direction,R*1.2)),side=unit(cross(direction,[0,1,0]));let hs=d.pattern==="diamond"||d.pattern==="zigzag"?1.45:1.15;
tube([{p:sub(hp,mul(direction,R*.5)),rx:R*.54,ry:R*.39,j:head},{p:hp,rx:R*hs,ry:R*.65,j:head},{p:add(hp,mul(direction,R*.65)),rx:R*.77,ry:R*.43,j:head},{p:tip,rx:R*.15,ry:R*.13,j:head}],res,d.coat);
ell(add(hp,[0,-R*.22,0]),[R*.65,R*.22,R*.73],jaw,d.belly);
if(d.pattern==="diamond"){for(let q=0;q<5;q++){let a=path(0);a[2]+=R*(q+.35)*.37;ell(a,[R*(.48-q*.055),R*(.36-q*.04),R*.25],axial[0],d.belly,8,5)}}
for(let sign of [-1,1]){let e=add(hp,add(mul(side,sign*R*.75),mul(direction,R*.47)));ell(e,[R*.19,R*.21,R*.20],head,[.67,.49,.19]);ell(add(e,mul(side,sign*R*.11)),[R*.10,R*(cobra?.11:.17),R*.11],head,d.dark);}
}else{
const cy=L*.44;let neck=bone("Neck",[0,L*.72,-L*.015],spine);head=bone("Head",[0,L*.83,-L*.035],neck);jaw=bone("Jaw",[0,L*.82,-L*.11],head);
const body=[];for(let i=0;i<=rings;i++){let t=i/rings,y=L*(.13+.64*t),r=Math.max(.007,Math.sin(Math.PI*t)**.72);body.push({p:[0,y,L*.03*(1-t)],rx:R*.70*r,ry:H*.63*r,j:spine});}
const pengColor=p=>p[2]<-H*.20&&p[1]<L*.69?d.belly:d.coat;tube(body,res,(p)=>pengColor(p));ell([0,L*.80,-L*.02],[R*.46,L*.13,H*.39],head,d.dark);
for(let side of [-1,1]){let e=[side*R*.39,L*.83,-H*.13];ell(e,[R*.15,L*.046,H*.12],head,d.belly);ell(add(e,[side*R*.045,0,-H*.02]),[R*.061,L*.017,H*.058],head,d.dark);
let a=[side*R*.53,L*.60,0],b=[side*R*.92,L*.41,L*.035],c=[side*R*1.17,L*.24,L*.10],j=bone("Flipper"+side,a,spine),k=bone("FlipperTip"+side,b,j);flippers.push([j,k]);limb(a,b,R*.22,R*.17,j,d.coat);limb(b,c,R*.16,R*.04,k,d.coat);
let hip=[side*R*.26,L*.21,0],ank=[side*R*.30,L*.045,-L*.04],f=bone("Foot"+side,ank,spine);legs.push([f,f,f]);ell(ank,[R*.23,L*.033,H*.34],f,[.31,.25,.21]);for(let q=0;q<3;q++)limb(add(ank,[(q-1)*R*.10,0,-H*.16]),add(ank,[(q-1)*R*.14,-L*.012,-H*.37]),R*.055,R*.015,f,[.27,.22,.19],6);}
limb([0,L*.80,-H*.30],[0,L*.78,-H*.62],R*.15,R*.022,head,[.22,.18,.15],res/2);limb([0,L*.20,H*.22],[0,L*.12,H*.56],R*.15,R*.025,spine,d.dark);
}
const N=P.length/3,norms=new Float32Array(P.length);
// Accumulate outward face normals for the transported ring basis.
for(let i=0;i<I.length;i+=3){let a=I[i]*3,b=I[i+1]*3,c=I[i+2]*3,A=P.slice(a,a+3),B=P.slice(b,b+3),D=P.slice(c,c+3),n=cross(sub(B,A),sub(D,A));for(let j of [a,b,c])for(let k=0;k<3;k++)norms[j+k]+=n[k];}
for(let i=0;i<N;i++){let n=unit(Array.from(norms.slice(i*3,i*3+3)));norms.set(n,i*3);}
if(!N||N>65535)throw Error("vertex budget "+d.id+" "+N);
let chunks=[],views=[],acc=[],offset=0;
function put(a,kind,type,normalized=false,target=0,limits=false){let size=kind==="f"?4:kind==="s"?2:1,pad=(4-offset%4)%4;if(pad){chunks.push(new Uint8Array(pad));offset+=pad}let arr=new Uint8Array(a.length*size),dv=new DataView(arr.buffer);a.forEach((v,i)=>kind==="f"?dv.setFloat32(i*4,v,true):kind==="s"?dv.setUint16(i*2,v,true):arr[i]=v);let view={buffer:0,byteOffset:offset,byteLength:arr.length};if(target)view.target=target;let vi=views.push(view)-1;chunks.push(arr);offset+=arr.length;let n={SCALAR:1,VEC2:2,VEC3:3,VEC4:4,MAT4:16}[type],q={bufferView:vi,componentType:kind==="f"?5126:kind==="s"?5123:5121,count:a.length/n,type};if(normalized)q.normalized=true;if(limits){q.min=Array(n).fill(Infinity);q.max=Array(n).fill(-Infinity);for(let i=0;i<a.length;i++){q.min[i%n]=Math.min(q.min[i%n],a[i]);q.max[i%n]=Math.max(q.max[i%n],a[i]);}}return acc.push(q)-1;}
function image(bytes){let pad=(4-offset%4)%4;if(pad){chunks.push(new Uint8Array(pad));offset+=pad}let i=views.push({buffer:0,byteOffset:offset,byteLength:bytes.length})-1;chunks.push(bytes);offset+=bytes.length;return i;}
const attrs={POSITION:put(P,"f","VEC3",false,34962,true),NORMAL:put(norms,"f","VEC3",false,34962),COLOR_0:put(C,"b","VEC4",true,34962),TEXCOORD_0:put(UV,"f","VEC2",false,34962),JOINTS_0:put(J,"b","VEC4",false,34962),WEIGHTS_0:put(W,"b","VEC4",true,34962)},indices=put(I,"s","SCALAR",false,34963);
let ib=[];for(let p of world)ib.push(1,0,0,0,0,1,0,0,0,0,1,0,-p[0],-p[1],-p[2],1);
const ibm=put(ib,"f","MAT4"),nodes=bones.map((b,i)=>({name:b.name,translation:b.t,children:bones.map((x,k)=>x.parent===i?k:-1).filter(x=>x>=0)}));for(let n of nodes)if(!n.children.length)delete n.children;nodes.push({name:d.id+"_Skin",mesh:0,skin:0});
const clips=d.kind==="croc"?[["idle",3],["walk",1.6],["run",.85],["swim",1.8],["alert",1.3],["bite",.75],["feed",2.4]]:d.kind==="snake"?[["idle",3],["slither",2.0],["alert",1.5],["strike",.62],["feed",2.5]]:[["idle",3],["walk",1.25],["swim",1.05],["alert",1.4],["feed",1.8]];
const animations=[];for(let [name,dur] of clips){dur/=d.pace;const K=37,input=put(Array.from({length:K},(_,i)=>dur*i/(K-1)),"f","SCALAR",false,0,true),samplers=[],channels=[];
function ch(j,axis,fn){if(j<0)return;let a=[];for(let i=0;i<K;i++){let v=fn(i/(K-1))/2;a.push(...axis.map(x=>x*Math.sin(v)),Math.cos(v));}let output=put(a,"f","VEC4"),s=samplers.push({input,output,interpolation:"LINEAR"})-1;channels.push({sampler:s,target:{node:j,path:"rotation"}});}
let locom=["walk","run","swim","slither"].includes(name);
axial.forEach((j,i)=>ch(j,[0,1,0],t=>locom?Math.sin(t*tau-i*.45)*(d.kind==="snake"?.085:name==="swim"?.13:.065):.012*Math.sin(t*tau-i*.28)));
legs.forEach(([a,b,c],i)=>{let o=(i===0||i===3)?0:Math.PI;if(a===b){ch(a,[1,0,0],t=>name==="walk"?.35*Math.sin(t*tau+o):0);return}ch(a,[1,0,0],t=>locom&&name!=="swim"?(name==="run"?.53:.30)*Math.sin(t*tau+o):0);ch(b,[1,0,0],t=>locom&&name!=="swim"?.36*Math.max(0,Math.sin(t*tau+o)):0);ch(c,[1,0,0],t=>locom&&name!=="swim"?-.22*Math.sin(t*tau+o):0);});
flippers.forEach(([a,b],i)=>{let s=i===0?-1:1;ch(a,[0,0,1],t=>s*(name==="swim"?.75*Math.sin(t*tau):name==="walk"?.09*Math.sin(t*tau):.03*Math.sin(t*tau)));ch(b,[0,0,1],t=>s*(name==="swim"?.28*Math.sin(t*tau-.4):0));});
ch(spine,[0,0,1],t=>name==="walk"&&d.kind==="penguin"?.09*Math.sin(t*tau):0);
ch(head,[1,0,0],t=>name==="strike"?-.44*Math.sin(Math.PI*t)**6:name==="feed"?.23*Math.sin(Math.PI*t)**2:name==="alert"?-.13*Math.sin(Math.PI*t)**2:.018*Math.sin(t*tau));
ch(jaw,[1,0,0],t=>["bite","strike"].includes(name)?-.65*Math.sin(Math.PI*t)**4:name==="feed"?-.28*Math.sin(t*tau)**2:0);
animations.push({name,samplers,channels});}
const textures=makeTextures(d);let img=Object.values(textures).map(bytes=>({bufferView:image(bytes),mimeType:"image/png"}));const mat={name:d.id+"_painted_surface",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:1,metallicRoughnessTexture:{index:1}},normalTexture:{index:2,scale:.55}};
let bin=new Uint8Array((offset+3)&~3),at=0;for(let c of chunks){bin.set(c,at);at+=c.length}
let doc={asset:{version:"2.0",generator:"WILDHAVEN P05 batch15 species-directed candidate",extras:{species:d.id,lod:level,review:"unverified"}},scene:0,scenes:[{nodes:[0,bones.length]}],nodes,meshes:[{name:d.id,primitives:[{attributes:attrs,indices,material:0}]}],materials:[mat],images:img,textures:img.map((_,i)=>({source:i,sampler:0})),samplers:[{magFilter:9729,minFilter:9987,wrapS:10497,wrapT:10497}],skins:[{name:"Skeleton",inverseBindMatrices:ibm,skeleton:0,joints:bones.map((_,i)=>i)}],animations,buffers:[{byteLength:bin.length}],bufferViews:views,accessors:acc};
let json=JSON.stringify(doc),jlen=(json.length+3)&~3,glb=new Uint8Array(28+jlen+bin.length),dv=new DataView(glb.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,glb.length,true);dv.setUint32(12,jlen,true);dv.setUint32(16,0x4e4f534a,true);glb.fill(32,20,20+jlen);for(let i=0;i<json.length;i++)glb[20+i]=json.charCodeAt(i);dv.setUint32(20+jlen,bin.length,true);dv.setUint32(24+jlen,0x004e4942,true);glb.set(bin,28+jlen);
return {glb,vertices:N,triangles:I.length/3,joints:bones.length,clips:clips.length,texture_count:3};
}
function makeTextures(d,N=128){
const cl=x=>Math.max(0,Math.min(1,x)),frac=x=>x-Math.floor(x),tau=Math.PI*2,seed=[...d.id].reduce((a,c)=>(a*31+c.charCodeAt(0))>>>0,7)%997;
function height(x,y){let u=((x%N)+N)%N/N,v=((y%N)+N)%N/N,n=.5+.5*Math.sin(tau*(u*7+v*9)+seed);if(d.kind==="penguin"){let a=Math.abs(Math.sin(tau*(u*13+Math.sin(v*tau*3)*.05)));return .35+.38*a+.13*n}let row=Math.floor(v*8),a=frac(u*8+(row%2)*.5)-.5,b=frac(v*8)-.5,r=d.kind==="snake"?Math.sqrt(a*a+b*b*1.4):Math.max(Math.abs(a),Math.abs(b));return cl(.26+.68*Math.pow(cl(1-r*2),.47)+.05*n);}
let base=new Uint8Array(N*(N*3+1)),rough=new Uint8Array(base.length),normal=new Uint8Array(base.length);for(let y=0;y<N;y++)for(let x=0;x<N;x++){let h=height(x,y),i=y*(N*3+1)+1+x*3;let g=Math.round(255*cl(.83+.17*h));base.set([g,g,g],i);rough.set([255,Math.round(255*cl(d.rough+(.5-h)*.16)),0],i);let dx=(height(x+1,y)-height(x-1,y))*.8,dy=(height(x,y+1)-height(x,y-1))*.8,l=Math.hypot(dx,dy,1);normal.set([Math.round(255*(.5-.5*dx/l)),Math.round(255*(.5-.5*dy/l)),Math.round(255*(.5+.5/l))],i);}
return{albedo:png(base,N),rough:png(rough,N),normal:png(normal,N)};}
function png(data,N){const u32=v=>[(v>>>24)&255,(v>>>16)&255,(v>>>8)&255,v&255];let crc=a=>{let c=0xffffffff;for(let b of a){c^=b;for(let i=0;i<8;i++)c=(c>>>1)^((c&1)?0xedb88320:0)}return(c^0xffffffff)>>>0};let chunk=(tag,body)=>{let a=[...tag].map(c=>c.charCodeAt(0)).concat(Array.from(body));return[...u32(body.length),...a,...u32(crc(a))]};let z=[0x78,0x01],a=1,b=0;for(let i=0;i<data.length;i+=65535){let n=Math.min(65535,data.length-i),inv=(~n)&65535;z.push(i+n===data.length?1:0,n&255,n>>>8,inv&255,inv>>>8);for(let j=i;j<i+n;j++){let x=data[j];z.push(x);a=(a+x)%65521;b=(b+a)%65521}}z.push(...u32((b<<16)|a));return Uint8Array.from([137,80,78,71,13,10,26,10,...chunk("IHDR",[...u32(N),...u32(N),8,2,0,0,0]),...chunk("IDAT",z),...chunk("IEND",[])])}
function verify(a){
const v=new DataView(a.glb.buffer);if(v.getUint32(0,true)!==0x46546c67||v.getUint32(8,true)!==a.glb.length)throw Error("header");let n=v.getUint32(12,true),str="";for(let i=20;i<20+n;i++)str+=String.fromCharCode(a.glb[i]);const j=JSON.parse(str),p=j.meshes[0].primitives[0],acc=k=>j.accessors[p.attributes[k]],b=28+n,w=j.bufferViews[acc("WEIGHTS_0").bufferView],jj=j.bufferViews[acc("JOINTS_0").bufferView],ii=j.bufferViews[j.accessors[p.indices].bufferView];if(j.images.length!==3||j.skins[0].joints.length!==a.joints||j.animations.length!==a.clips)throw Error("structure");for(let i=0;i<a.vertices;i++){let sum=0;for(let k=0;k<4;k++){sum+=a.glb[b+w.byteOffset+4*i+k];if(a.glb[b+jj.byteOffset+4*i+k]>=a.joints)throw Error("joint range")}if(sum!==255)throw Error("weights")}for(let i=0;i<a.triangles*3;i++)if(v.getUint16(b+ii.byteOffset+i*2,true)>=a.vertices)throw Error("indices");for(let image of j.images){let x=b+j.bufferViews[image.bufferView].byteOffset;if(a.glb[x]!==137||a.glb[x+1]!==80)throw Error("PNG")}}



export {rows,build,verify};
