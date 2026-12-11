// P05 batch16: original family-directed parametric candidate assets. Not hand sculpted.
const rows=[
  {
    "id": "varanus_komodoensis",
    "kind": "lizard",
    "L": 1.612,
    "w": 0.338,
    "h": 0.338,
    "leg": 0.49400000000000005,
    "tail": 1.612,
    "variant": "robust",
    "pattern": "scales",
    "coat": [
      0.5411764705882353,
      0.5450980392156862,
      0.4392156862745098
    ],
    "dark": [
      0.30196078431372547,
      0.38823529411764707,
      0.32941176470588235
    ],
    "belly": [
      0.621764705882353,
      0.624313725490196,
      0.5554901960784314
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "varanus_niloticus",
    "kind": "lizard",
    "L": 0.992,
    "w": 0.20800000000000002,
    "h": 0.20800000000000002,
    "leg": 0.30400000000000005,
    "tail": 0.992,
    "variant": "long_tail",
    "pattern": "spots",
    "coat": [
      0.48627450980392156,
      0.5019607843137255,
      0.396078431372549
    ],
    "dark": [
      0.30196078431372547,
      0.38823529411764707,
      0.32941176470588235
    ],
    "belly": [
      0.5860784313725491,
      0.5962745098039216,
      0.5274509803921569
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "iguana_iguana",
    "kind": "lizard",
    "L": 0.868,
    "w": 0.182,
    "h": 0.182,
    "leg": 0.26599999999999996,
    "tail": 0.868,
    "variant": "crest",
    "pattern": "scales",
    "coat": [
      0.5215686274509804,
      0.6274509803921569,
      0.41568627450980394
    ],
    "dark": [
      0.30196078431372547,
      0.38823529411764707,
      0.32941176470588235
    ],
    "belly": [
      0.6090196078431374,
      0.677843137254902,
      0.5401960784313726
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "chamaeleo_chamaeleon",
    "kind": "lizard",
    "L": 0.3038,
    "w": 0.0637,
    "h": 0.0637,
    "leg": 0.0931,
    "tail": 0.3038,
    "variant": "curled_tail",
    "pattern": "scales",
    "coat": [
      0.5333333333333333,
      0.6431372549019608,
      0.4745098039215686
    ],
    "dark": [
      0.30196078431372547,
      0.38823529411764707,
      0.32941176470588235
    ],
    "belly": [
      0.6166666666666667,
      0.6880392156862746,
      0.5784313725490196
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "pogona_vitticeps",
    "kind": "lizard",
    "L": 0.3968,
    "w": 0.08320000000000001,
    "h": 0.08320000000000001,
    "leg": 0.1216,
    "tail": 0.3968,
    "variant": "spines",
    "pattern": "scales",
    "coat": [
      0.7098039215686275,
      0.6313725490196078,
      0.5019607843137255
    ],
    "dark": [
      0.30196078431372547,
      0.38823529411764707,
      0.32941176470588235
    ],
    "belly": [
      0.7313725490196079,
      0.6803921568627451,
      0.5962745098039216
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "gekko_gecko",
    "kind": "lizard",
    "L": 0.2728,
    "w": 0.0572,
    "h": 0.0572,
    "leg": 0.08360000000000001,
    "tail": 0.2728,
    "variant": "wide_toes",
    "pattern": "spots",
    "coat": [
      0.5450980392156862,
      0.6784313725490196,
      0.6862745098039216
    ],
    "dark": [
      0.30196078431372547,
      0.38823529411764707,
      0.32941176470588235
    ],
    "belly": [
      0.624313725490196,
      0.7109803921568628,
      0.716078431372549
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "chelonia_mydas",
    "kind": "turtle",
    "L": 0.9799999999999999,
    "w": 0.33599999999999997,
    "h": 0.322,
    "leg": 0.21,
    "tail": 0.21,
    "variant": "flippers",
    "pattern": "shell",
    "coat": [
      0.5254901960784314,
      0.5882352941176471,
      0.4588235294117647
    ],
    "dark": [
      0.6901960784313725,
      0.6313725490196078,
      0.47058823529411764
    ],
    "belly": [
      0.6115686274509804,
      0.6523529411764706,
      0.5682352941176471
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "dermochelys_coriacea",
    "kind": "turtle",
    "L": 1.47,
    "w": 0.504,
    "h": 0.48300000000000004,
    "leg": 0.315,
    "tail": 0.315,
    "variant": "flippers",
    "pattern": "shell",
    "coat": [
      0.34509803921568627,
      0.4196078431372549,
      0.4549019607843137
    ],
    "dark": [
      0.6901960784313725,
      0.6313725490196078,
      0.47058823529411764
    ],
    "belly": [
      0.4943137254901961,
      0.5427450980392157,
      0.5656862745098039
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "caretta_caretta",
    "kind": "turtle",
    "L": 0.9799999999999999,
    "w": 0.33599999999999997,
    "h": 0.322,
    "leg": 0.21,
    "tail": 0.21,
    "variant": "flippers",
    "pattern": "shell",
    "coat": [
      0.6705882352941176,
      0.5411764705882353,
      0.4196078431372549
    ],
    "dark": [
      0.6901960784313725,
      0.6313725490196078,
      0.47058823529411764
    ],
    "belly": [
      0.7058823529411764,
      0.621764705882353,
      0.5427450980392157
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "testudo_graeca",
    "kind": "turtle",
    "L": 0.238,
    "w": 0.0816,
    "h": 0.0782,
    "leg": 0.051000000000000004,
    "tail": 0.051000000000000004,
    "variant": "high_shell",
    "pattern": "shell",
    "coat": [
      0.6470588235294118,
      0.6078431372549019,
      0.40784313725490196
    ],
    "dark": [
      0.6901960784313725,
      0.6313725490196078,
      0.47058823529411764
    ],
    "belly": [
      0.6905882352941177,
      0.6650980392156862,
      0.5350980392156863
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "chelonoidis_niger",
    "kind": "turtle",
    "L": 1.1549999999999998,
    "w": 0.39599999999999996,
    "h": 0.3795,
    "leg": 0.24749999999999997,
    "tail": 0.24749999999999997,
    "variant": "high_shell",
    "pattern": "shell",
    "coat": [
      0.5098039215686274,
      0.48627450980392156,
      0.4117647058823529
    ],
    "dark": [
      0.6901960784313725,
      0.6313725490196078,
      0.47058823529411764
    ],
    "belly": [
      0.6013725490196078,
      0.5860784313725491,
      0.5376470588235294
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "chelydra_serpentina",
    "kind": "turtle",
    "L": 0.45499999999999996,
    "w": 0.156,
    "h": 0.14950000000000002,
    "leg": 0.0975,
    "tail": 0.0975,
    "variant": "long_tail",
    "pattern": "shell",
    "coat": [
      0.49019607843137253,
      0.5098039215686274,
      0.4117647058823529
    ],
    "dark": [
      0.6901960784313725,
      0.6313725490196078,
      0.47058823529411764
    ],
    "belly": [
      0.5886274509803922,
      0.6013725490196078,
      0.5376470588235294
    ],
    "rough": 0.77,
    "pace": 1
  },
  {
    "id": "rana_temporaria",
    "kind": "frog",
    "L": 0.096,
    "w": 0.0408,
    "h": 0.036,
    "leg": 0.043199999999999995,
    "tail": 0,
    "variant": "plain",
    "pattern": "spots",
    "coat": [
      0.6274509803921569,
      0.5411764705882353,
      0.3843137254901961
    ],
    "dark": [
      0.7647058823529411,
      0.6549019607843137,
      0.4235294117647059
    ],
    "belly": [
      0.677843137254902,
      0.621764705882353,
      0.5198039215686274
    ],
    "rough": 0.43,
    "pace": 1
  },
  {
    "id": "bufo_bufo",
    "kind": "frog",
    "L": 0.12,
    "w": 0.051000000000000004,
    "h": 0.045,
    "leg": 0.054,
    "tail": 0,
    "variant": "robust",
    "pattern": "spots",
    "coat": [
      0.6274509803921569,
      0.5764705882352941,
      0.4666666666666667
    ],
    "dark": [
      0.7647058823529411,
      0.6549019607843137,
      0.4235294117647059
    ],
    "belly": [
      0.677843137254902,
      0.6447058823529412,
      0.5733333333333334
    ],
    "rough": 0.43,
    "pace": 1
  },
  {
    "id": "dendrobates_tinctorius",
    "kind": "frog",
    "L": 0.048,
    "w": 0.0204,
    "h": 0.018,
    "leg": 0.021599999999999998,
    "tail": 0,
    "variant": "plain",
    "pattern": "patches",
    "coat": [
      0.32941176470588235,
      0.47843137254901963,
      0.6235294117647059
    ],
    "dark": [
      0.7647058823529411,
      0.6549019607843137,
      0.4235294117647059
    ],
    "belly": [
      0.48411764705882354,
      0.5809803921568628,
      0.6752941176470588
    ],
    "rough": 0.43,
    "pace": 1
  },
  {
    "id": "ambystoma_mexicanum",
    "kind": "salamander",
    "L": 0.252,
    "w": 0.039599999999999996,
    "h": 0.0324,
    "leg": 0.0504,
    "tail": 0.20879999999999999,
    "variant": "gills",
    "pattern": "plain",
    "coat": [
      0.8235294117647058,
      0.6470588235294118,
      0.6666666666666666
    ],
    "dark": [
      0.8352941176470589,
      0.6823529411764706,
      0.3333333333333333
    ],
    "belly": [
      0.8052941176470588,
      0.6905882352941177,
      0.7033333333333334
    ],
    "rough": 0.5,
    "pace": 1
  },
  {
    "id": "salamandra_salamandra",
    "kind": "salamander",
    "L": 0.182,
    "w": 0.0286,
    "h": 0.0234,
    "leg": 0.0364,
    "tail": 0.1508,
    "variant": "plain",
    "pattern": "spots",
    "coat": [
      0.20784313725490197,
      0.24705882352941178,
      0.23921568627450981
    ],
    "dark": [
      0.8352941176470589,
      0.6823529411764706,
      0.3333333333333333
    ],
    "belly": [
      0.4050980392156863,
      0.4305882352941177,
      0.4254901960784314
    ],
    "rough": 0.5,
    "pace": 1
  },
  {
    "id": "andrias_japonicus",
    "kind": "salamander",
    "L": 1.1549999999999998,
    "w": 0.1815,
    "h": 0.1485,
    "leg": 0.231,
    "tail": 0.9569999999999999,
    "variant": "robust",
    "pattern": "spots",
    "coat": [
      0.5215686274509804,
      0.4627450980392157,
      0.3607843137254902
    ],
    "dark": [
      0.8352941176470589,
      0.6823529411764706,
      0.3333333333333333
    ],
    "belly": [
      0.6090196078431374,
      0.5707843137254902,
      0.5045098039215686
    ],
    "rough": 0.5,
    "pace": 1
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
const turtle=d.kind==="turtle",frog=d.kind==="frog",salamander=d.kind==="salamander",marine=d.variant==="flippers",shellHigh=d.variant==="high_shell",chameleon=d.variant==="curled_tail",gecko=d.variant==="wide_toes",bearded=d.variant==="spines";
const cy=turtle?H*(marine?.85:1.05):frog?H*.85:H*.90+Math.min(d.leg*.45,H*.65);
const bodyLen=L*(frog?.70:turtle?.78:.77),bodyFront=-bodyLen*.47,bodyRear=bodyLen*.49;
function color(p,u,t,sn){let c=mix(d.coat,d.belly,cl((-sn-.12)*1.10));let z=Math.sin(t*61+Math.cos(u*tau*3)*2),q=Math.cos(t*43-u*tau*4);if(d.pattern==="spots"||d.pattern==="patches")c=mix(c,d.dark,cl((z*q-.36)*2.3)*.8);if(d.id==="salamandra_salamandra")c=mix(c,[.95,.72,.10],cl((z*q-.38)*4)*.95);if(d.id==="dendrobates_tinctorius")c=mix(c,[.045,.055,.11],cl((z*q-.12)*2.6)*.92);return c.map(v=>cl(v*(.96+.035*Math.sin(t*95+u*83))));}
let center=[0,cy,0],headP=[0,cy+H*(frog?.20:chameleon?.50:.05),bodyFront-L*(turtle?.10:.06)];
if(turtle){
 let sh=H*(shellHigh?1.40:marine?.67:1.0),shell=[];
 for(let i=0;i<=rings;i++){let t=i/rings,z=bodyFront+bodyLen*t,r=Math.max(.01,Math.sin(Math.PI*t)**.62);shell.push({p:[0,cy,z],rx:R*.97*r,ry:sh*r,j:spine});}
 tube(shell,res,(p,u,t,sn)=>{let c=mix(d.coat,d.belly,cl((-sn+.06)*1.2));let u2=u*8,v=t*6,edge=Math.min(frac(u2),1-frac(u2),frac(v),1-frac(v));if(d.id==="dermochelys_coriacea"){let ridge=Math.pow(.5+.5*Math.cos(u*tau*7),12);return mix(c,d.dark,ridge*.47)}return mix(c,d.dark,(1-cl(edge*13))*.65)});
 ell([0,cy-H*.25,0],[R*.83,H*.34,bodyLen*.43],spine,d.belly);
 if(d.id==="dermochelys_coriacea"){for(let q=-3;q<=3;q++){let arr=[];for(let i=0;i<=12;i++){let t=i/12,s=Math.sin(Math.PI*t);arr.push({p:[q*R*.22*s,cy+sh*s*Math.sqrt(Math.max(.1,1-(q*.22)**2)),bodyFront+bodyLen*t],rx:R*.036,ry:H*.035,j:spine})}tube(arr,6,d.dark)}}
}else{
 let arr=[];for(let i=0;i<=rings;i++){let t=i/rings,r=Math.max(.012,Math.sin(Math.PI*t)**(frog?.48:.65));arr.push({p:[0,cy+H*.04*Math.sin(t*Math.PI),bodyFront+bodyLen*t],rx:R*(frog?1.1:.85)*r,ry:H*(frog?.88:.76)*r,j:spine});}tube(arr,res,color);
}
let neck=bone("Neck",[0,cy,bodyFront],spine);head=bone("Head",headP,neck);jaw=bone("Jaw",add(headP,[0,-H*.2,-L*.025]),head);
let headWidth=R*(frog?.78:chameleon?.51:turtle?(d.id==="caretta_caretta"?.56:.37):bearded?.75:.46),headDepth=H*(frog?.55:chameleon?.88:turtle?.40:.49),headLength=L*(frog?.19:turtle?.12:chameleon?.14:.17);
limb([0,cy,bodyFront+L*.04],headP,headWidth*.75,headWidth*.8,neck,d.coat);
ell(headP,[headWidth,headDepth,headLength],head,d.coat);
let muzzle=add(headP,[0,-headDepth*.25,-headLength*.62]);ell(muzzle,[headWidth*.80,headDepth*.46,headLength*.58],jaw,d.belly);
for(let side of [-1,1]){
 let eye=add(headP,[side*headWidth*.79,headDepth*(frog?.80:.40),-headLength*.35]),er=headWidth*(chameleon?.37:frog?.28:gecko?.30:.16);
 ell(eye,[er,er,er],head,d.coat,Math.max(8,res/2),Math.max(5,res/3));
 ell(add(eye,[side*er*.63,0,-er*.30]),[er*.55,er*.67,er*.58],head,[.68,.55,.22],8,6);
 ell(add(eye,[side*er*.86,0,-er*.43]),[er*.24,er*.58,er*.36],head,[.022,.025,.018],8,6);
}
if(d.variant==="gills"){for(let side of [-1,1])for(let q=0;q<3;q++){let at=add(headP,[side*headWidth*.67,headDepth*.25,headLength*.55]),end=add(at,[side*headWidth*(.9+.18*q),headDepth*(.55+.6*q),headLength*(.2+.3*q)]),j=bone("Gill"+side+"_"+q,at,head);limb(at,end,R*.13,R*.023,j,[.78,.24,.38],8);for(let f=1;f<=4;f++){let base=mix(at,end,f/5);limb(base,add(base,[side*R*.32,H*.18,0]),R*.025,R*.007,j,[.91,.39,.49],6)}axial.push(j)}}
if(d.variant==="crest"||bearded){for(let i=0;i<(level===0?15:level===1?8:4);i++){let t=(i+.5)/(level===0?15:level===1?8:4),z=bodyFront+bodyLen*t,y=cy+H*.76*Math.sin(Math.PI*t);limb([0,y,z],[0,y+H*(bearded?.27:.65)*Math.sin(Math.PI*t),z+L*.018],R*.085,R*.008,spine,d.dark,6)}if(bearded)for(let side of [-1,1])for(let i=0;i<5;i++){let at=add(headP,[side*headWidth*.74,-headDepth*.38,headLength*(i-2)*.23]);limb(at,add(at,[side*headWidth*.58,-headDepth*.30,headLength*.12]),R*.06,R*.007,jaw,d.dark,6)}}
if(chameleon){limb(add(headP,[0,headDepth*.45,headLength*.3]),add(headP,[0,headDepth*1.45,headLength*.60]),headWidth*.40,headWidth*.015,head,d.coat,8)}
for(let row=0;row<2;row++)for(let side of [-1,1]){
 let z=row===0?bodyFront+bodyLen*.16:bodyRear-bodyLen*.16,hip=[side*R*.62,cy-H*.15,z],leg=Math.max(H*.40,d.leg),wide=R*(frog?1.28:marine?2.2:1.12);
 let knee=[side*wide,Math.max(H*.12,cy-leg*.46),z+(row===0?-leg*.36:frog?leg*.55:leg*.24)],foot=[side*wide*(marine?1.35:1.15),H*.09,z+(row===0?-leg*.55:frog?-leg*.12:leg*.40)];
 let j=bone("Limb"+row+"_"+side,hip,spine),k=bone("Knee"+row+"_"+side,knee,j),f=bone("Foot"+row+"_"+side,foot,k);legs.push([j,k,f]);
 if(marine){let tip=[side*R*(row===0?2.7:1.7),cy-H*.30,z+L*(row===0?.10:.14)];limb(hip,knee,R*.37,R*.31,j,d.coat,res/2);ell(mix(knee,tip,.47),[R*(row===0?.71:.45),H*.12,L*(row===0?.21:.13)],k,d.coat);limb(knee,tip,R*.31,R*.04,k,d.coat,res/2);flippers.push([j,k]);}
 else{let thick=R*(frog&&row===1?.37:turtle?.25:.19);limb(hip,knee,thick,thick*.72,j,d.coat);limb(knee,foot,thick*.73,thick*.38,k,d.coat);ell(foot,[R*.18,H*.12,R*.22],f,d.belly,8,5);let toes=gecko?5:frog?4:5;for(let q=0;q<toes;q++){let off=(q-(toes-1)/2)*R*.105,end=add(foot,[off+side*R*.08,H*.005,-R*(.25+.10*Math.sin(q/(toes-1)*Math.PI))]);limb(add(foot,[off*.5,0,-R*.07]),end,R*.045,R*.018,f,d.dark,6);if(gecko)ell(end,[R*.07,H*.043,R*.075],f,d.belly,8,5)}}
}
if(!frog&&d.tail>0){let count=12,tailLen=d.tail*(turtle?.65:1),parent=spine,points=[];function tailPath(t){let z=bodyRear+tailLen*t,y=cy-H*.45*t,x=0;if(chameleon){let a=t*tau*1.06;z=bodyRear+tailLen*.28*Math.sin(a);y=cy+tailLen*.25*(1-Math.cos(a));x=R*.05*t}return[x,y,z]}
 for(let i=0;i<=count;i++){let p=tailPath(i/count),j=bone("Tail"+i,p,parent);axial.push(j);parent=j}
 let tailJoints=axial.slice(-count-1),num=Math.max(12,rings);for(let i=0;i<=num;i++){let t=i/num,p=tailPath(t),r=R*(turtle?.23:salamander?.50:.42)*Math.pow(1-t,.82)+R*.008;points.push({p,rx:r,ry:r*(salamander?1.45:.8),j:tailJoints[Math.min(count,Math.floor(t*count))]})}
 tube(points,res,color,(q,t)=>{let i=Math.min(count,Math.floor(t*count));return[tailJoints[i],tailJoints[Math.min(count,i+1)],t*count-i]});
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
const clips=d.kind==="frog"?[["idle",3],["hop",.75],["swim",1.3],["alert",1.5],["feed",2]]:d.kind==="turtle"?[["idle",3],["walk",2],["swim",1.8],["alert",1.4],["feed",2.3]]:d.kind==="lizard"||d.kind==="salamander"?[["idle",3],["walk",1.5],["run",.9],["swim",1.4],["alert",1.4],["feed",2.2]]:d.kind==="croc"?[["idle",3],["walk",1.6],["run",.85],["swim",1.8],["alert",1.3],["bite",.75],["feed",2.4]]:d.kind==="snake"?[["idle",3],["slither",2.0],["alert",1.5],["strike",.62],["feed",2.5]]:[["idle",3],["walk",1.25],["swim",1.05],["alert",1.4],["feed",1.8]];
const animations=[];for(let [name,dur] of clips){dur/=d.pace;const K=37,input=put(Array.from({length:K},(_,i)=>dur*i/(K-1)),"f","SCALAR",false,0,true),samplers=[],channels=[];
function ch(j,axis,fn){if(j<0)return;let a=[];for(let i=0;i<K;i++){let v=fn(i/(K-1))/2;a.push(...axis.map(x=>x*Math.sin(v)),Math.cos(v));}let output=put(a,"f","VEC4"),s=samplers.push({input,output,interpolation:"LINEAR"})-1;channels.push({sampler:s,target:{node:j,path:"rotation"}});}
let locom=["walk","run","swim","slither","hop"].includes(name);
axial.forEach((j,i)=>ch(j,[0,1,0],t=>locom?Math.sin(t*tau-i*.45)*(d.kind==="snake"?.085:name==="swim"?.13:.065):.012*Math.sin(t*tau-i*.28)));
legs.forEach(([a,b,c],i)=>{let o=d.kind==="frog"?(i<2?0:Math.PI):(i===0||i===3)?0:Math.PI;if(d.variant==="flippers")return;if(a===b){ch(a,[1,0,0],t=>name==="walk"?.35*Math.sin(t*tau+o):0);return}ch(a,[1,0,0],t=>locom&&name!=="swim"?(name==="hop"?.85:name==="run"?.53:.30)*Math.sin(t*tau+o):0);ch(b,[1,0,0],t=>locom&&name!=="swim"?.36*Math.max(0,Math.sin(t*tau+o)):0);ch(c,[1,0,0],t=>locom&&name!=="swim"?-.22*Math.sin(t*tau+o):0);});
flippers.forEach(([a,b],i)=>{let s=i%2===0?-1:1;ch(a,[0,0,1],t=>s*(name==="swim"?.75*Math.sin(t*tau):name==="walk"?.09*Math.sin(t*tau):.03*Math.sin(t*tau)));ch(b,[0,0,1],t=>s*(name==="swim"?.28*Math.sin(t*tau-.4):0));});
ch(spine,[0,0,1],t=>name==="walk"&&d.kind==="penguin"?.09*Math.sin(t*tau):0);
ch(head,[1,0,0],t=>name==="strike"?-.44*Math.sin(Math.PI*t)**6:name==="feed"?.23*Math.sin(Math.PI*t)**2:name==="alert"?-.13*Math.sin(Math.PI*t)**2:.018*Math.sin(t*tau));
ch(jaw,[1,0,0],t=>["bite","strike"].includes(name)?-.65*Math.sin(Math.PI*t)**4:name==="feed"?-.28*Math.sin(t*tau)**2:0);
animations.push({name,samplers,channels});}
const textures=makeTextures(d);let img=Object.values(textures).map(bytes=>({bufferView:image(bytes),mimeType:"image/png"}));const mat={name:d.id+"_painted_surface",pbrMetallicRoughness:{baseColorFactor:[1,1,1,1],baseColorTexture:{index:0},metallicFactor:0,roughnessFactor:1,metallicRoughnessTexture:{index:1}},normalTexture:{index:2,scale:.55}};
let bin=new Uint8Array((offset+3)&~3),at=0;for(let c of chunks){bin.set(c,at);at+=c.length}
let doc={asset:{version:"2.0",generator:"WILDHAVEN P05 batch16 reptile/amphibian candidate",extras:{species:d.id,lod:level,review:"unverified"}},scene:0,scenes:[{nodes:[0,bones.length]}],nodes,meshes:[{name:d.id,primitives:[{attributes:attrs,indices,material:0}]}],materials:[mat],images:img,textures:img.map((_,i)=>({source:i,sampler:0})),samplers:[{magFilter:9729,minFilter:9987,wrapS:10497,wrapT:10497}],skins:[{name:"Skeleton",inverseBindMatrices:ibm,skeleton:0,joints:bones.map((_,i)=>i)}],animations,buffers:[{byteLength:bin.length}],bufferViews:views,accessors:acc};
let json=JSON.stringify(doc),jlen=(json.length+3)&~3,glb=new Uint8Array(28+jlen+bin.length),dv=new DataView(glb.buffer);dv.setUint32(0,0x46546c67,true);dv.setUint32(4,2,true);dv.setUint32(8,glb.length,true);dv.setUint32(12,jlen,true);dv.setUint32(16,0x4e4f534a,true);glb.fill(32,20,20+jlen);for(let i=0;i<json.length;i++)glb[20+i]=json.charCodeAt(i);dv.setUint32(20+jlen,bin.length,true);dv.setUint32(24+jlen,0x004e4942,true);glb.set(bin,28+jlen);
return {glb,vertices:N,triangles:I.length/3,joints:bones.length,clips:clips.length,texture_count:3};
}
function makeTextures(d,N=256){
const cl=x=>Math.max(0,Math.min(1,x)),frac=x=>x-Math.floor(x),tau=Math.PI*2,seed=[...d.id].reduce((a,c)=>(a*31+c.charCodeAt(0))>>>0,7)%997;
function height(x,y){let u=((x%N)+N)%N/N,v=((y%N)+N)%N/N,n=.5+.5*Math.sin(tau*(u*7+v*9)+seed);if(d.kind==="penguin"){let a=Math.abs(Math.sin(tau*(u*13+Math.sin(v*tau*3)*.05)));return .35+.38*a+.13*n}if(d.kind==="frog"||d.kind==="salamander")return cl(.45+.17*n+.13*Math.sin(tau*(u*31+v*19)));let row=Math.floor(v*8),a=frac(u*8+(row%2)*.5)-.5,b=frac(v*8)-.5,r=d.kind==="snake"?Math.sqrt(a*a+b*b*1.4):Math.max(Math.abs(a),Math.abs(b));return cl(.26+.68*Math.pow(cl(1-r*2),.47)+.05*n);}
let base=new Uint8Array(N*(N*3+1)),rough=new Uint8Array(base.length),normal=new Uint8Array(base.length);for(let y=0;y<N;y++)for(let x=0;x<N;x++){let h=height(x,y),i=y*(N*3+1)+1+x*3;let g=Math.round(255*cl(.83+.17*h));base.set([g,g,g],i);rough.set([255,Math.round(255*cl(d.rough+(.5-h)*.16)),0],i);let dx=(height(x+1,y)-height(x-1,y))*.8,dy=(height(x,y+1)-height(x,y-1))*.8,l=Math.hypot(dx,dy,1);normal.set([Math.round(255*(.5-.5*dx/l)),Math.round(255*(.5-.5*dy/l)),Math.round(255*(.5+.5/l))],i);}
return{albedo:png(base,N),rough:png(rough,N),normal:png(normal,N)};}
function png(data,N){const u32=v=>[(v>>>24)&255,(v>>>16)&255,(v>>>8)&255,v&255];let crc=a=>{let c=0xffffffff;for(let b of a){c^=b;for(let i=0;i<8;i++)c=(c>>>1)^((c&1)?0xedb88320:0)}return(c^0xffffffff)>>>0};let chunk=(tag,body)=>{let a=[...tag].map(c=>c.charCodeAt(0)).concat(Array.from(body));return[...u32(body.length),...a,...u32(crc(a))]};let z=[0x78,0x01],a=1,b=0;for(let i=0;i<data.length;i+=65535){let n=Math.min(65535,data.length-i),inv=(~n)&65535;z.push(i+n===data.length?1:0,n&255,n>>>8,inv&255,inv>>>8);for(let j=i;j<i+n;j++){let x=data[j];z.push(x);a=(a+x)%65521;b=(b+a)%65521}}z.push(...u32((b<<16)|a));return Uint8Array.from([137,80,78,71,13,10,26,10,...chunk("IHDR",[...u32(N),...u32(N),8,2,0,0,0]),...chunk("IDAT",z),...chunk("IEND",[])])}
function verify(a){
const v=new DataView(a.glb.buffer);if(v.getUint32(0,true)!==0x46546c67||v.getUint32(8,true)!==a.glb.length)throw Error("header");let n=v.getUint32(12,true),str="";for(let i=20;i<20+n;i++)str+=String.fromCharCode(a.glb[i]);const j=JSON.parse(str),p=j.meshes[0].primitives[0],acc=k=>j.accessors[p.attributes[k]],b=28+n,w=j.bufferViews[acc("WEIGHTS_0").bufferView],jj=j.bufferViews[acc("JOINTS_0").bufferView],ii=j.bufferViews[j.accessors[p.indices].bufferView];if(j.images.length!==3||j.skins[0].joints.length!==a.joints||j.animations.length!==a.clips)throw Error("structure");for(let i=0;i<a.vertices;i++){let sum=0;for(let k=0;k<4;k++){sum+=a.glb[b+w.byteOffset+4*i+k];if(a.glb[b+jj.byteOffset+4*i+k]>=a.joints)throw Error("joint range")}if(sum!==255)throw Error("weights")}for(let i=0;i<a.triangles*3;i++)if(v.getUint16(b+ii.byteOffset+i*2,true)>=a.vertices)throw Error("indices");for(let image of j.images){let x=b+j.bufferViews[image.bufferView].byteOffset;if(a.glb[x]!==137||a.glb[x+1]!==80)throw Error("PNG")}}





export {rows,build,verify};
