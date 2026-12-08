extends RefCounted
## Original source-only props, aligned to existing conservative collider bounds.
const Art=preload("res://presentation/art.gd")
const P02=preload("res://art/p02/kit.gd")
const GroundFinish=preload("res://presentation/ground_detail.gd")
static func camp(parent:Node3D,p:Vector3) -> void:
	if not P02.attach(parent,"camp_hearth",p,Vector3(.88,1,.88)):
		for i in range(9):
			var a:float=float(i)*TAU/9.0
			Art.sphere(parent,p+Vector3(cos(a)*.29,.09,sin(a)*.29),Vector3(.20,.17,.18),"#8f9588",true)
		for i in range(3):
			var a:float=float(i)*TAU/3.0
			var side:=Vector3(cos(a),0,sin(a))*.23
			Art.tube(parent,p+Vector3.UP*.10-side,p+Vector3.UP*.15+side,.065,"#79573d")
	if not P02.attach_fire(parent,p+Vector3.UP*.075):
		Art.sphere(parent,p+Vector3.UP*.20,Vector3(.26,.29,.25),"#e28c50",true)
		Art.emissive(parent,p+Vector3.UP*.29,Vector3(.095,.19,.10),Color("#ffd48f"))
	var glow:=OmniLight3D.new()
	glow.name="CampWarmthVisual"
	glow.position=p+Vector3.UP*.55
	glow.light_color=Color("#ffb36e")
	glow.light_energy=.45
	glow.omni_range=3.8
	glow.omni_attenuation=1.8
	glow.shadow_enabled=false
	parent.add_child(glow)
static func bench(parent:Node3D,p:Vector3) -> void:
	if P02.attach(parent,"workshop_bench",p):
		if "--shore-detail" in OS.get_cmdline_user_args() and not "--qa-no-shore-detail" in OS.get_cmdline_user_args(): GroundFinish.apron(parent,p)
		return
	for x:float in [-.34,.34]:
		for z:float in [-.19,.19]:
			Art.box(parent,p+Vector3(x,.25,z),Vector3(.095,.52,.095),"#7b5d44")
	Art.box(parent,p+Vector3.UP*.69,Vector3(.90,.12,.52),"#c09b71")
	Art.box(parent,p+Vector3(0,.30,.13),Vector3(.78,.08,.13),"#9d7959")
	Art.box(parent,p+Vector3(.28,.77,0),Vector3(.23,.13,.30),"#6c8286",.35)
	Art.box(parent,p+Vector3(-.24,.77,-.12),Vector3(.20,.08,.14),"#a8a58b")
static func kiln(parent:Node3D,p:Vector3) -> void:
	if P02.attach(parent,"field_kiln",p,Vector3(.86,1,.86)):
		Art.emissive(parent,p+Vector3(0,.13,-.31),Vector3(.16,.065,.02),Color("#ed9f62"))
		return
	Art.sphere(parent,p+Vector3.UP*.55,Vector3(.90,1.05,.88),"#99664f",true)
	Art.box(parent,p+Vector3(0,.18,-.44),Vector3(.36,.30,.04),"#372d2b")
	Art.emissive(parent,p+Vector3(0,.13,-.47),Vector3(.16,.065,.02),Color("#ed9f62"))
	Art.tube(parent,p+Vector3.UP*.91,p+Vector3.UP*1.10,.16,"#a8795b")
	for i in range(3):
		var y:float=.34+i*.19
		Art.tube(parent,p+Vector3(-.28,y,-.32),p+Vector3(-.17,y,-.40),.013,"#6a5147",0)
static func forage(parent:Node3D,p:Vector3,id:String) -> void:
	match id:
		"berries":
			if P02.attach(parent,"berry_shrub",p,Vector3(.72,.82,.72)): return
			for j in range(5):
				var a:float=float(j)*2.399
				var stem:=Vector3(cos(a)*.16,.29+(j%2)*.06,sin(a)*.16)
				Art.tube(parent,p,p+stem,.017,"#617753",0)
				Art.sphere(parent,p+stem,Vector3(.31,.13,.25),"#618960",true)
				Art.sphere(parent,p+stem+Vector3.UP*.04,Vector3(.11,.10,.11),"#b95c71")
		"water":
			Art.sphere(parent,p+Vector3.UP*.04,Vector3(.64,.07,.52),"#74abb4",true)
			for j in range(5):
				var a:float=float(j)*TAU/5.0
				Art.sphere(parent,p+Vector3(cos(a)*.31,.06,sin(a)*.25),Vector3(.12,.12,.13),"#7b8a82",true)
		_:
			if P02.attach(parent,"reed_clump",p,Vector3(.68,.65,.68)): return
			for j in range(6):
				var a:float=float(j)*2.399
				Art.tube(parent,p+Vector3(cos(a)*.09,0,sin(a)*.09),p+Vector3(cos(a)*.26,.34+(j%3)*.04,sin(a)*.26),.014,"#b9bd75",0)
