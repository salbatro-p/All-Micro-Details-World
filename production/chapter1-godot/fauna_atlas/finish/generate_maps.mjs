// Original deterministic packed RGB detail tiles: pigment, roughness, relief.
export function makeMap(kind,N=128){
const tau=Math.PI*2,cl=v=>Math.max(0,Math.min(1,v)),frac=x=>x-Math.floor(x),hash=(x,y)=>frac(Math.sin(x*127.1+y*311.7)*43758.5453);
function noise(u,v,n){let x=u*n,y=v*n,i=Math.floor(x),j=Math.floor(y),a=frac(x),b=frac(y);a=a*a*(3-2*a);b=b*b*(3-2*b);let wrap=x=>((x%n)+n)%n,k=(i,j)=>hash(wrap(i),wrap(j));return(k(i,j)*(1-a)+k(i+1,j)*a)*(1-b)+(k(i,j+1)*(1-a)+k(i+1,j+1)*a)*b}
const data=new Uint8Array(N*(N*3+1));
for(let y=0;y<N;y++)for(let x=0;x<N;x++){let u=x/N,v=y/N,n=noise(u,v,8),fine=noise(u,v,32),h=.5;
if(["fine_fur","long_fur","bristle","down"].includes(kind)){let f=kind==="bristle"?26:kind==="long_fur"?14:kind==="down"?19:24,flow=u+Math.sin(v*tau*2)*.016+(n-.5)*.035;h=.20+.58*Math.pow(.5+.5*Math.cos(tau*f*flow),kind==="bristle"?5:2)+.22*fine;}
else if(kind==="feather"){let row=Math.floor(v*6),vv=frac(v*6),uu=frac(u*6+(row%2)*.5)-.5,shape=Math.sqrt((uu*1.75)**2+(vv*.94)**2),rim=Math.exp(-((shape-.77)**2)*75),shaft=Math.exp(-uu*uu*130)*(1-vv*.55),barbs=.5+.5*Math.cos(tau*(vv*11+Math.abs(uu)*8));h=cl(.28+.22*barbs+.28*shaft+.18*rim+.08*fine);}
else if(kind==="folded_skin"){let crease=Math.abs(Math.sin(tau*(u*4+v*2+(n-.5)*.20)));h=.28+.42*Math.pow(crease,.5)+.18*fine;}
else if(kind==="scute"){let row=Math.floor(v*8),xx=frac(u*8+(row%2)*.5)-.5,yy=frac(v*8)-.5;h=.22+.65*Math.pow(cl(1-Math.max(Math.abs(xx)*2,Math.abs(yy)*2)),.44)+.08*fine;}
else h=.35+.28*n+.09*fine+.05*Math.sin(tau*(u*3+v*2));
let i=y*(N*3+1)+1+3*x;data[i]=Math.round(cl(.62+.34*h+.08*n)*255);data[i+1]=Math.round(cl(.40+.35*(1-h)+.12*fine)*255);data[i+2]=Math.round(cl(h)*255);}
return data;}
export function png(data,N){const u32=v=>[(v>>>24)&255,(v>>>16)&255,(v>>>8)&255,v&255];let crc=a=>{let c=0xffffffff;for(let b of a){c^=b;for(let i=0;i<8;i++)c=(c>>>1)^((c&1)?0xedb88320:0)}return(c^0xffffffff)>>>0};let chunk=(tag,body)=>{let a=[...tag].map(c=>c.charCodeAt(0)).concat(Array.from(body));return[...u32(body.length),...a,...u32(crc(a))]};let z=[0x78,0x01],a=1,b=0;for(let i=0;i<data.length;i+=65535){let n=Math.min(65535,data.length-i),inv=(~n)&65535;z.push(i+n===data.length?1:0,n&255,n>>>8,inv&255,inv>>>8);for(let j=i;j<i+n;j++){let x=data[j];z.push(x);a=(a+x)%65521;b=(b+a)%65521}}z.push(...u32((b<<16)|a));return Uint8Array.from([137,80,78,71,13,10,26,10,...chunk("IHDR",[...u32(N),...u32(N),8,2,0,0,0]),...chunk("IDAT",z),...chunk("IEND",[])])}
