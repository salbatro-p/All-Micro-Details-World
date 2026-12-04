extends RefCounted
## Optional coastal waymark. Does not unlock the arch, give supplies, or change the seed.
const Art=preload("res://presentation/art.gd")
const Solid=preload("res://physics/world_solids.gd")
const Build=preload("res://construction/build_ledger.gd")
const CENTER := Vector2(26.7,4.0)
const TRAIL := [Vector2(9.0,5.7),Vector2(14.0,3.4),Vector2(19.0,2.8),Vector2(23.3,3.15),CENTER]

static func site_clear(state: RefCounted) -> bool:
	for r: Dictionary in Build.existing(state).values():
		var spot:=Build.origin(r)
		if CENTER.distance_to(Vector2(spot.x,spot.z))<5.0:
			return false
	var where: Array=state.world().position
	var previous:=Vector2(float(where[0]),float(where[2]))
	# Do not retrofit a pillar into an old save. Standing between the columns is safe.
	for side: float in [-1.0,1.0]:
		var offset:=previous-(CENTER+Vector2(0,side*2.15))
		if absf(offset.x)<1.25 and absf(offset.y)<1.25:
			return false
	return true

static func solid_piece(body: StaticBody3D, p: Vector3, dimensions: Vector3, tone: String) -> void:
	Solid.box(body,p,dimensions)
	Art.box(body,p,dimensions,tone).material_override=Art.masonry(Color(tone))

static func place(game: Node3D,parent: Node3D) -> void:
	if not site_clear(game.state):
		return
	var stage:=Node3D.new()
	stage.name="LanternHeadland"
	parent.add_child(stage)
	var y: float=game.ground(CENTER.x,CENTER.y)
	stage.position=Vector3(CENTER.x,y,CENTER.y)
	var structure:=Solid.body(stage,"LanternStonework")
	for side: float in [-1.0,1.0]:
		var at:=Vector3(0,0,side*2.15)
		var slope: float=game.ground(CENTER.x,CENTER.y+at.z)-y
		var plinth:=minf(-.65,slope-.35)
		solid_piece(structure,at+Vector3(0,(plinth+.64)*.5,0),Vector3(1.70,.64-plinth,1.72),"#393f48")
		solid_piece(structure,at+Vector3(0,4.04,0),Vector3(.91,6.82,1.05),"#8f8a7a")
		solid_piece(structure,at+Vector3(0,7.56,0),Vector3(1.19,.24,1.29),"#394b50")
		for row in range(13):
			var h:=.83+row*.50
			Art.box(structure,at+Vector3(-.461,h,0),Vector3(.033,.034,1.04),"#4c5350")
		Art.box(structure,at+Vector3(-.49,3.23,0),Vector3(.083,3.24,.41),"#235450")
		Art.box(structure,at+Vector3(-.54,3.23,0),Vector3(.023,2.90,.073),"#e4b472")
		Art.ruin_motif(structure,at+Vector3(-.566,4.92,0),Vector3(0,-PI*.5,0),1.25)
	solid_piece(structure,Vector3(0,7.67,0),Vector3(1.15,.35,4.72),"#6e746e")
	# High triangular lantern assembly is a distinct silhouette, not the sealed stone gateway.
	for side: float in [-1.0,1.0]:
		Art.tube(stage,Vector3(0,7.79,side*2.32),Vector3(0,10.23,0),.15,"#475c59")
		Art.tube(stage,Vector3(0,7.79,side*1.06),Vector3(0,10.03,0),.046,"#d8a46b")
	var lens:=Art.sphere(stage,Vector3(0,8.77,0),Vector3(.97,1.26,.97),"#edb86e",true)
	var glow:=StandardMaterial3D.new()
	glow.albedo_color=Color("#ffd18d")
	glow.emission_enabled=true
	glow.emission=Color("#fcb96e")
	glow.emission_energy_multiplier=1.0
	lens.material_override=glow
	for leg in range(TRAIL.size()-1):
		var a: Vector2=TRAIL[leg]
		var b: Vector2=TRAIL[leg+1]
		var direction: Vector2=(b-a).normalized()
		for prop in range(2):
			var point:=a.lerp(b,.24+float(prop)*.48)+direction.orthogonal()*(1.25 if (leg+prop)%2==0 else -1.25)
			var base:=Vector3(point.x-CENTER.x,game.ground(point.x,point.y)-y,point.y-CENTER.y)
			var post:=Art.box(stage,base+Vector3.UP*.26,Vector3(.27,.51,.31),"#59675f")
			post.rotation.y=atan2(direction.x,direction.y)
			var cap:=Art.box(stage,base+Vector3.UP*.544,Vector3(.30,.055,.33),"#d7ab72")
			cap.rotation.y=post.rotation.y

