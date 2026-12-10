extends RefCounted
## Canonical deterministic geography, without a repeating ocean/land grid.
const Starter=preload("res://frontier/starter_island.gd")
const SEA:=.15
const DEEP:=-5.5
# cx, cz, horizontal radius, transverse radius, orientation x,z.
const SHAPES=[
	[0,0,255,230,1.0,0.0],
	[-1250,-780,530,345,.8,.6],
	[1120,-1320,660,410,.6,-.8],
	[1630,730,780,470,.8,.6],
	[-2220,1180,700,430,.6,-.8],
	[-420,2050,460,320,.8,.6],
	[3200,-2150,690,430,.8,-.6],
	[2850,2410,440,280,.6,.8],
	[-3450,-2200,380,240,.8,.6]
]
static func lattice(ix: int,iz: int,seed_id: int)->float:
	var n:int=(ix*374761393+iz*668265263+seed_id*69069)&0x7fffffff
	n=((n^(n>>13))*1274126177)&0x7fffffff
	return float(n^(n>>16))/1073741823.5-1.0

static func noise(x: float,z: float,seed_id: int,spacing: float)->float:
	var a:=x/spacing
	var bb:=z/spacing
	var i:=floori(a)
	var j:=floori(bb)
	var u:=smoothstep(0.0,1.0,a-i)
	var v:=smoothstep(0.0,1.0,bb-j)
	return lerpf(lerpf(lattice(i,j,seed_id),lattice(i+1,j,seed_id),u),lerpf(lattice(i,j+1,seed_id),lattice(i+1,j+1,seed_id),u),v)

static func island_height(x: int,z: int,seed_id: int,id: int)->float:
	var shape: Array=SHAPES[id]
	var dx:float=float(x)-float(shape[0])
	var dz:float=float(z)-float(shape[1])
	var rx:float=shape[2]
	var rz:float=shape[3]
	var ux:float=shape[4]
	var uz:float=shape[5]
	var bound:=maxf(rx,rz)*1.7+40.0
	if dx*dx+dz*dz>bound*bound:return DEEP
	var a:=dx*ux+dz*uz
	var bb:=-dx*uz+dz*ux
	var warp:=minf(rx,rz)*.16
	var sk:=seed_id+id*7919
	a+=warp*noise(dx,dz,sk+11,rx*.55)
	bb+=warp*noise(dx,dz,sk+29,rx*.60)
	var shore:=1.0-sqrt((a/rx)*(a/rx)+(bb/rz)*(bb/rz))+.09*noise(dx,dz,sk+71,rx*.24)
	if shore<=0.0:return maxf(DEEP,SEA+shore*22.0)
	var inland:=smoothstep(.06,.55,shore)
	var ridge:=1.0-absf(noise(dx,dz,sk+103,rx*.34))
	var valley:=smoothstep(.1,.65,absf(noise(dx,dz,sk+137,rx*.18)))
	var h:=SEA+5.2*shore+inland*(3.0+6.5*ridge*ridge-1.8*valley+.7*noise(dx,dz,sk+181,rx*.09))
	# Preserve the established lowland profile, then add broad orographic relief.
	if h>12.0:h=12.0+1.5*(1.0-exp(-(h-12.0)/1.5))
	var upland:=pow(maxf(0.0,shore),1.12)
	if id==0:
		var radius:=Vector2(x,z).length()
		return h+.75*rz*upland*(.85+.15*ridge)*smoothstep(64.0,118.0,radius)
	return h+minf(440.0,rz*.91)*upland*(.82+.18*ridge)

static func legacy(x: int,z: int,seed_id: int,world: String)->float:
	var phase:=float(posmod(seed_id,104729))*.011
	if world!="overworld":phase+=2.7
	var land:=4.5+3.2*sin(float(x)*.044+phase)+3.1*cos(float(z)*.048-phase)
	land+=1.25*sin(float(x+z)*.081+phase)
	return maxf(land-3.6,Starter.starter(float(x),float(z)))

static func height(x: int,z: int,seed_id: int,world: String)->float:
	if world!="overworld":return legacy(x,z,seed_id,world)
	var r2:=float(x)*float(x)+float(z)*float(z)
	if r2<=4096.0:return legacy(x,z,seed_id,world)
	if absi(x)>5000 or absi(z)>5000:return DEEP
	var h:=DEEP
	for id: int in range(SHAPES.size()):
		h=maxf(h,island_height(x,z,seed_id,id))
	if r2<48400.0:
		var r:=sqrt(r2)
		h=maxf(h,lerpf(DEEP,2.0,1.0-smoothstep(175.0,215.0,r)))
		var prior:=Starter.expand(legacy(x,z,seed_id,world),x,z,world)
		var merged:=maxf(prior,lerpf(prior,h,smoothstep(64.0,90.0,r)))
		h=lerpf(merged,h,smoothstep(165.0,220.0,r))
	return h
