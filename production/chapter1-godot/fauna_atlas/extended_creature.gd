extends "res://fauna_atlas/creature.gd"
## Morphology-specific extensions for the atlas. Candidate rigs, not final skinned assets.
var extra: Array[Node3D]=[]
var extra_kind:=""
var home: Array[Vector3]=[]

func setup(d: Dictionary, stage: int=3) -> void:
	MeshKit.surface_kind=MeshKit.skin_for(str(d.kind))
	MeshKit.quality=mesh_quality
	phase=0.0
	clock=0.0
	animation_gain=0.0
	extra.clear()
	home.clear()
	extra_kind=""
	var k: String=d.kind
	if k in ["cat","canid","bear","elephant","rhino","equid","deer","giraffe","hippo","theropod","ceratopsian","stego","sauropod","croc","cetacean","shark","bird","dodo"]:
		super.setup(d,stage)
		decorate(d)
		return
	for n: Node in get_children():
		remove_child(n)
		n.queue_free()
	tails.clear()
	limbs.clear()
	lower.clear()
	wings.clear()
	limb_rest.clear()
	profile=d
	head=null
	var g: float=[.35,.60,.82,1.0][clampi(stage,0,3)]
	scale=Vector3.ONE*g
	var l: float=d.length
	var w: float=d.width
	var h: float=d.depth
	var leg: float=d.leg
	var coat:=Color(d.coat)
	var dark:=Color(d.detail)
	base_height=maxf(.0001,h*.42+leg)
	core=pivot(self,Vector3.UP*base_height)
	extra_kind=k
	match k:
		"snake","eel","worm","myriapod":
			base_height=w
			core.position.y=w
			var count:=20 if k=="myriapod" else 16
			var joint:=core
			for i: int in range(count):
				var r: float=w*(1.0-.65*pow(float(i)/float(count),2.0))
				var next:=pivot(joint,Vector3(0,0,l/float(count)) if i>0 else Vector3(0,0,-l*.45))
				extra.append(next)
				MeshKit.segment(next,Vector3.ZERO,Vector3(0,0,l/float(count)*1.12),r,r*.90,coat,dark,14)
				if k=="myriapod":
					for side: float in [-1.,1.]:
						MeshKit.segment(next,Vector3(side*r*.7,0,0),Vector3(side*r*2,-r*.8,l/float(count)*.3),r*.16,r*.05,dark,coat,8)
				joint=next
			head=extra[0]
			shape(head,Vector3(0,0,-w*.6),Vector3(w*2.2,w*1.4,w*2.5),coat,dark)
			eyes(head,w)
			if d.get("variant","")=="hood":
				shape(head,Vector3(0,0,w*.9),Vector3(w*4.1,w*2.1,w*.72),coat,dark,"scales")
		"fish","marine_reptile","ray","pinniped","sirenian","seahorse":
			base_height=maxf(h*2.1,.0001)
			core.position.y=base_height
			shape(core,Vector3.ZERO,Vector3(w*2,h*2,l),coat,dark,d.mark)
			head=pivot(core,Vector3(0,0,-l*.40))
			shape(head,Vector3.ZERO,Vector3(w*1.5,h*1.55,l*.3),coat,dark)
			eyes(head,w)
			if d.get("variant","")=="long_neck":
				MeshKit.segment(head,Vector3.ZERO,Vector3(0,h*.45,-l*.7),w*.40,w*.22,coat,dark)
				shape(head,Vector3(0,h*.45,-l*.7),Vector3(w*.63,h*.62,l*.16),coat,dark)
			for side: float in [-1.,1.]:
				var fin:=pivot(core,Vector3(side*w*.65,-h*.22,-l*.14))
				wings.append(fin)
				MeshKit.blade(fin,Vector3.ZERO,Vector3(side*w*(2.3 if k=="ray" else 1.6),-h*.18,l*.29),w*.47,coat,dark)
				if k in ["marine_reptile","pinniped"]:
					MeshKit.blade(core,Vector3(side*w*.55,-h*.22,l*.23),Vector3(side*w*1.35,-h*.25,l*.48),w*.35,coat,dark)
			if k=="fish":
				MeshKit.blade(core,Vector3(0,h*.6,0),Vector3(0,h*1.6,l*.19),w*.23,coat,dark)
			make_tail(core,Vector3(0,0,l*.46),maxf(l*.16,float(d.tail)),w*.35,coat,dark,d.mark,true)
		"turtle","armadillo","ankylosaur":
			shape(core,Vector3.ZERO,Vector3(w*2,h*1.7,l),coat,dark,"scales")
			for i: int in range(9):
				var a:=float(i)*TAU/9.0
				shape(core,Vector3(cos(a)*w*.67,h*.48,sin(a)*l*.30),Vector3(w*.65,h*.45,l*.23),coat.lightened(.08),dark,"scales")
			head=pivot(core,Vector3(0,-h*.1,-l*.52))
			shape(head,Vector3(0,0,-w*.25),Vector3(w*.75,w*.64,w),coat,dark)
			eyes(head,w*.45)
			for row: int in range(2):
				for side: float in [-1.,1.]:
					var at:=Vector3(side*w*.65,-h*.2,l*(-.30 if row==0 else .30))
					make_leg(core,at,maxf(leg,w*.25),w*.22,coat,dark,row)
			make_tail(core,Vector3(0,-h*.2,l*.43),maxf(w*.3,float(d.tail)),w*.28,coat,dark,d.mark,false)
			if d.get("variant","")=="club_tail":
				shape(tails[-1],Vector3(0,0,float(d.tail)*.2),Vector3(w*.9,w*.6,w*.8),dark,coat)
		"insect","butterfly","arachnid","crustacean":
			shape(core,Vector3(0,0,l*.17),Vector3(w*2,h*2,l*.58),coat,dark,d.mark)
			shape(core,Vector3(0,0,-l*.20),Vector3(w*1.38,h*1.35,l*.38),coat,dark)
			head=pivot(core,Vector3(0,0,-l*.43))
			shape(head,Vector3.ZERO,Vector3(w*1.25,h*1.25,l*.23),coat,dark)
			eyes(head,w*.58)
			var pairs:=4 if k=="arachnid" else (5 if k=="crustacean" else 3)
			for row: int in range(pairs):
				for side: float in [-1.,1.]:
					var at:=Vector3(side*w*.55,0,-l*.28+float(row)*l*.50/float(pairs))
					var joint:=pivot(core,at)
					extra.append(joint)
					var knee:=Vector3(side*w*1.1,h*.30,l*.12)
					MeshKit.segment(joint,Vector3.ZERO,knee,w*.17,w*.12,dark,coat,8)
					MeshKit.segment(joint,knee,knee+Vector3(side*w*.55,-base_height-h*.3,l*.12),w*.12,w*.06,dark,coat,8)
			if k in ["insect","butterfly"] and d.get("variant","") in ["bee","fly","dragonfly","wide_wings"]:
				for side: float in [-1.,1.]:
					var wing:=pivot(core,Vector3(side*w*.45,h*.4,-l*.18))
					wings.append(wing)
					MeshKit.blade(wing,Vector3.ZERO,Vector3(side*l*1.3,0,l*.6),l*.42,coat.lightened(.17),dark)
			if d.get("variant","") in ["claws","mandibles","raptorial"]:
				for side: float in [-1.,1.]:
					var a:=Vector3(side*w*.58,0,-l*.48)
					MeshKit.segment(core,a,a+Vector3(side*w*.48,0,-l*.3),w*.24,w*.12,dark,coat)
			if d.get("variant","")=="stinger":
				make_tail(core,Vector3(0,0,l*.42),l*.92,w*.35,coat,dark,"plain",false)
		"cephalopod","jelly","star","urchin","coral","sponge","shell","slug":
			base_height=h*.65
			core.position.y=base_height
			shape(core,Vector3.ZERO,Vector3(w*2,h*2,l),coat,dark,d.mark)
			var arms:=8 if k=="cephalopod" else (5 if k=="star" else (28 if k=="urchin" else (10 if k in ["coral","jelly"] else 0)))
			for i: int in range(arms):
				var a:=float(i)*TAU/float(arms)
				var root:=pivot(core,Vector3(cos(a)*w*.48,0,sin(a)*l*.30))
				extra.append(root)
				var spread: float=maxf(w*1.5,float(d.tail)*.85) if k in ["cephalopod","jelly"] else w*1.5
				var prev:=Vector3.ZERO
				for step: int in range(4):
					var t:=float(step+1)/4.0
					var y: float=h*t*2.2 if k=="coral" or k=="urchin" else (-h*t*1.4 if k=="jelly" else -h*t*.4)
					var next:=Vector3(cos(a)*spread*t,y,sin(a)*spread*t)
					MeshKit.segment(root,prev,next,maxf(.0002,w*.20*(1.0-t*.8)),maxf(.0001,w*.13*(1.0-t*.9)),coat,dark,10)
					prev=next
			if k in ["shell","slug"]:
				if d.get("variant","")=="spiral":
					for i: int in range(14):
						var a:=float(i)*.55
						var r:=w*(1.0-float(i)*.052)
						shape(core,Vector3(cos(a)*r,h*.3,sin(a)*r),Vector3(r*.9,r*.95,r*.85),coat.lightened(float(i)*.012),dark)
				elif k=="shell":
					shape(core,Vector3(0,h*.25,0),Vector3(w*1.8,h*.75,l*.95),dark,coat,"stripes")
			if k=="slug":
				head=pivot(core,Vector3(0,0,-l*.4))
				for side: float in [-1.,1.]:
					MeshKit.segment(head,Vector3(side*w*.3,0,0),Vector3(side*w*.5,h*.8,-w*.5),w*.08,w*.04,coat,dark)
		"bat","pterosaur","penguin","ratite":
			shape(core,Vector3.ZERO,Vector3(w*2,h*2,l),coat,dark,d.mark)
			var neck:=h*(2.4 if k=="ratite" else .75)
			head=pivot(core,Vector3(0,neck,-l*.32))
			MeshKit.segment(core,Vector3(0,h*.3,-l*.25),head.position,w*.48,w*.25,coat,dark)
			shape(head,Vector3.ZERO,Vector3(w*.9,w*.95,w*1.1),coat,dark)
			eyes(head,w*.45)
			MeshKit.segment(head,Vector3(0,0,-w*.4),Vector3(0,-w*.12,-w*(2.3 if k=="pterosaur" else 1.2)),w*.26,w*.035,dark,coat)
			for side: float in [-1.,1.]:
				var wing:=pivot(core,Vector3(side*w*.62,h*.1,-l*.15))
				wings.append(wing)
				var span: float=w*(5.0 if k in ["bat","pterosaur"] else 1.1)
				MeshKit.blade(wing,Vector3.ZERO,Vector3(side*span,-h*.2,l*.55),w*.65,coat,dark)
				if k!="bat": make_leg(core,Vector3(side*w*.4,-h*.3,l*.08),maxf(leg,w*.2),w*.18,coat,dark,1)
		_:
			# Terrestrial families: explicit body proportions and variant appendages.
			var biped:=k in ["marsupial","primate","hadrosaur"]
			shape(core,Vector3.ZERO,Vector3(w*2,h*2,l),coat,dark,d.mark)
			var top:=Vector3(0,h*.75 if biped else h*.38,-l*.46)
			MeshKit.segment(core,Vector3(0,0,-l*.25),top,w*.52,w*.32,coat,dark)
			head=pivot(core,top)
			var snout: float=w*(1.8 if d.get("variant","") in ["long_snout","proboscis","bill"] else .9)
			shape(head,Vector3(0,0,-w*.25),Vector3(w*1.6,w*1.45,w*1.7),coat,dark)
			shape(head,Vector3(0,-w*.18,-w*.72),Vector3(w*.96,w*.63,snout),coat.lightened(.08),dark)
			eyes(head,w*.7)
			for side: float in [-1.,1.]:
				if k not in ["frog","salamander","lizard","hadrosaur","prehistoric_quadruped"]:
					var ears: float=w*(2.1 if d.get("variant","") in ["long_ears","large_ears"] else .66)
					shape(head,Vector3(side*w*.50,ears*.48,0),Vector3(w*.48,ears,w*.24),coat,dark)
				for row: int in range(2):
					var at:=Vector3(side*w*.62,-h*.15,l*(-.32 if row==0 else .32))
					var leg_size:=maxf(w*.25,leg*(.64 if biped and row==0 else 1.0))
					make_leg(core,at,leg_size,w*(.29 if k=="frog" else .23),coat,dark,row)
			if float(d.tail)>.001: make_tail(core,Vector3(0,h*.1,l*.45),float(d.tail),w*.25,coat,dark,d.mark,false)
			decorate(d)

func eyes(parent: Node3D, w: float) -> void:
	for side: float in [-1.,1.]:
		shape(parent,Vector3(side*w*.73,w*.20,-w*.24),Vector3.ONE*maxf(.0002,w*.16),Color("#292a26"),Color("#72664e"))

func decorate(d: Dictionary) -> void:
	if not is_instance_valid(core): return
	var v: String=d.get("variant","")
	var w: float=d.width
	var h: float=d.depth
	var l: float=d.length
	var coat:=Color(d.coat)
	var dark:=Color(d.detail)
	if is_instance_valid(head):
		if d.mark=="horns" or v in ["two_horns","curved_horns","wide_horns","brow_horns","frill_spikes"]:
			for side: float in [-1.,1.]:
				var a:=Vector3(side*w*.44,w*.45,0)
				var b:=a+Vector3(side*w*(1.2 if v=="wide_horns" else .6),w*.65,-w*.23)
				MeshKit.segment(head,a,b,w*.16,w*.05,Color("#bcb09a"),dark)
				MeshKit.segment(head,b,b+Vector3(side*w*.18,w*.25,-w*.28),w*.05,.001,Color("#d1c4aa"),dark)
		if v in ["large_ears","ear_tufts","long_ears"]:
			for side: float in [-1.,1.]:
				shape(head,Vector3(side*w*.55,w*.75,0),Vector3(w*.55,w*1.3,w*.28),coat,dark)
		if v in ["tusks","tusk","sabers"]:
			for side: float in [-1.,1.]:
				MeshKit.segment(head,Vector3(side*w*.35,-w*.23,-w*.6),Vector3(side*w*.43,-w*.75,-w*1.15),w*.1,.001,Color("#e0d2b7"),dark)
	if v in ["hump","two_humps","shaggy"]:
		var count:=2 if v=="two_humps" else 1
		for i: int in range(count):
			shape(core,Vector3(0,h*.76,-l*.16+float(i)*l*.35),Vector3(w*1.2,h*.95,l*.42),coat,dark)
	if v in ["sail","crest","long_crest","armor","spines"]:
		for i: int in range(10):
			var a:=Vector3(0,h*.78,-l*.38+float(i)*l*.078)
			MeshKit.blade(core,a,a+Vector3(0,h*(1.05 if v=="sail" else .35),l*.025),w*.26,dark,coat)
	if v in ["white_head","color_face","mask","panda"] and is_instance_valid(head):
		var c:=Color("#e0d6bf") if v=="white_head" else (Color("#a76e65") if v=="color_face" else dark)
		for side: float in [-1.,1.]:
			shape(head,Vector3(side*w*.40,w*.10,-w*.35),Vector3(w*.42,w*.47,w*.32),c,coat)
	if v in ["wide_antlers","frill_spikes"] and is_instance_valid(head):
		for side: float in [-1.,1.]:
			for i: int in range(4):
				var a:=Vector3(side*w*.32,w*.48+float(i)*w*.22,0)
				MeshKit.segment(head,a,a+Vector3(side*w*(.75+float(i)*.13),w*.42,-w*.12),w*.055,w*.008,Color("#c1b59a"),dark)
	if v in ["tail_spikes","rattle"] and not tails.is_empty():
		for side: float in [-1.,1.]:
			MeshKit.segment(tails[-1],Vector3.ZERO,Vector3(side*w*.7,w*.25,w*.2),w*.09,w*.009,Color("#b7a389"),dark)
	if v in ["thick_tail","flat_tail","club_tail"] and not tails.is_empty():
		shape(tails[-1],Vector3(0,0,float(d.tail)*.12),Vector3(w*.8,w*(.18 if v=="flat_tail" else .7),w*.9),coat,dark)

func animate(dt: float, action: String) -> void:
	super.animate(dt,action)
	var moving:=action in ["walk","run","swim","fly"]
	for i: int in range(extra.size()):
		var joint: Node3D=extra[i]
		if extra_kind in ["snake","eel","worm","myriapod"]:
			joint.rotation.y=sin(clock*(5.0 if moving else .8)-float(i)*.48)*(.16 if moving else .025)
		elif extra_kind in ["insect","butterfly","arachnid","crustacean"]:
			joint.rotation.x=sin(phase+float(i%2)*PI+float(i/2)*.6)*(.34 if moving else .01)
		else:
			joint.rotation.x=sin(clock*2.1+float(i)*.8)*(.18 if moving else .035)
