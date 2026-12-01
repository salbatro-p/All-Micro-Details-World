// Node.js, no dependencies. Mocked smoke test; does NOT render real WebGL.
const fs=require('node:fs'), path=require('node:path'), assert=require('node:assert/strict');
const h=fs.readFileSync(path.join(__dirname,'../game/index.html'),'utf8');
const src=h.split('<script>')[1].split('</script>')[0], noop=()=>{};
const ctx=new Proxy({}, {get:(o,k)=>o[k]??noop});
const gl=new Proxy({}, {get:(o,k)=>k==='getShaderParameter'||k==='getProgramParameter'?()=>true:k==='getAttribLocation'?()=>0:['createBuffer','createProgram','createShader','getUniformLocation'].includes(k)?()=>({}):noop});
const els={};
const get=id=>els[id]??(els[id]={style:{},dataset:{},clientWidth:800,clientHeight:600,getContext:t=>t==='webgl'?gl:ctx,addEventListener:noop});
const doc={getElementById:get,querySelectorAll:()=>[],exitPointerLock:noop};
const store={};const ls={setItem:(k,v)=>store[k]=v,getItem:k=>store[k]??null,removeItem:k=>delete store[k]};
const run=new Function('document','window','localStorage','requestAnimationFrame','devicePixelRatio',src+`
const out=[];function check(label,ok){out.push({label,ok:!!ok});if(!ok)throw Error(label)}
started=true;animals=[];check('initial gate',!eligible(CAST[0])&&!eligible(CAST[1]));render();
P.x=ruin.x;P.z=ruin.z;P.y=height(P.x,P.z);update(.016);check('ruins unlock Riven',P.discovered&&eligible(CAST[0]));
P.x=CAST[0].x;P.z=CAST[0].z;P.y=height(P.x,P.z);gather();check('Riven dialogue unlocks dash',P.story.dash&&P.xp===20);
check('axe gate',!eligible(CAST[1]));P.wood=20;P.stone=15;craft('axe');check('axe crafted',P.axe&&eligible(CAST[1]));
P.x=0;P.z=0;P.face=0;P.st=100;dash();check('dash movement and stamina',P.z>0&&P.st===80);
for(const c of CAST.slice(1)){if(c.id==='mechanist')P.shelter=1;check(c.id+' eligible',eligible(c));P.x=c.x;P.z=c.z;P.y=height(P.x,P.z);gather();check(c.id+' started',encounter&&encounter.id===c.id);if(c.id==='mechanist'){attackTime=0;const before=encounter.hp;attack();check('ward blocks attacks',encounter.hp===before)}for(let i=0;i<20&&encounter;i++){attackTime=0;warning=1;attack()}check(c.id+' defeated',P.story.won[c.id]);storyUpdate(.016);render()}
check('progress complete',Object.keys(P.story.won).length===3&&P.xp===200);check('save successful',saveGame(true));P.story={met:{},won:{},dash:false};P.xp=0;check('save restore',loadGame()&&P.story.dash&&P.story.won.sultan&&P.xp===200);return out;`);
const out=run(doc,{addEventListener:noop},ls,noop,1);
assert.equal(out.length,19);for(const t of out){assert.equal(t.ok,true,t.label);console.log('PASS '+t.label)}
console.log('19/19 mocked assertions passed. Actual browser rendering not tested.');
