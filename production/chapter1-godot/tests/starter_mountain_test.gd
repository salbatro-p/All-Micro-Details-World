extends SceneTree
const Land=preload("res://frontier/world_landforms.gd")
const State=preload("res://state.gd")
const Habitat=preload("res://flora/terrain_suitability.gd")

func _initialize()->void:
	var failures:Array[String]=[]
	for seed_id:int in [54321,100579,29764,8063,6262]:
		var state:=State.new()
		state.start(seed_id)
		var peak:=0.0
		var highland:=0
		var core_ok:=true
		var interior_wet:=0
		for z:int in range(-600,601,4):
			for x:int in range(-600,601,4):
				var r:=Vector2(x,z).length()
				var h:=state.baseline(x,z,"overworld")
				peak=maxf(peak,h)
				if h>=10.0:highland+=16
				if r<=64.0 and h!=Land.legacy(x,z,seed_id,"overworld"):core_ok=false
				if r>=82.0 and r<=170.0 and h<=Land.SEA:interior_wet+=1
		if not core_ok or interior_wet!=0 or peak<85.0 or peak>150.0 or highland<100000:failures.append("starter landform "+str(seed_id))
		# Trace the valley axis at metre spacing, independent of graph reachability.
		for sign:int in [-1,1]:
			var max_grade:=0.0
			var highest:=0.0
			for k:int in range(66,191):
				var z:=k*sign
				var x:=roundi(Land.valley_axis(z))
				var pz:=(k-1)*sign
				var px:=roundi(Land.valley_axis(pz))
				var h:=state.baseline(x,z,"overworld")
				max_grade=maxf(max_grade,absf(h-state.baseline(px,pz,"overworld"))/Vector2(x-px,z-pz).length())
				highest=maxf(highest,h)
				if k>=82 and h<=Land.SEA:failures.append("wet valley axis "+str(seed_id));break
			if max_grade>.62 or highest>16.0:failures.append("blocked valley "+str(seed_id))
		# Bounded 2 m flood from the spawn: both distant exits must be reachable
		# without a jump or climbing. This is a slope proxy, not navmesh/physics proof.
		var side:=201
		var samples:=PackedFloat32Array()
		samples.resize(side*side)
		var visited:=PackedByteArray()
		visited.resize(side*side)
		for z:int in range(side):
			for x:int in range(side):samples[z*side+x]=state.baseline((x-100)*2,(z-100)*2,"overworld")
		var queue:=PackedInt32Array([100*side+100])
		visited[queue[0]]=1
		var head:=0
		var north:=false
		var south:=false
		while head<queue.size():
			var i:=queue[head]
			head+=1
			var x:=i%side
			var z:=floori(float(i)/side)
			if z<=15:north=true
			if z>=185:south=true
			for d:Vector2i in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
				var nx:=x+d.x
				var nz:=z+d.y
				if nx<0 or nx>=side or nz<0 or nz>=side:continue
				var j:=nz*side+nx
				if visited[j]!=0 or samples[j]<.4 or absf(samples[j]-samples[i])>1.30:continue
				visited[j]=1
				queue.append(j)
		if not north or not south:failures.append("spawn surrounded "+str(seed_id))
		print("STARTER_VALLEY ",JSON.stringify({"seed":seed_id,"peak":peak,"north":north,"south":south,"walkable_sample_m2":queue.size()*4,"wet_interior":interior_wet}))
	if Habitat.allowed(15.0,1.1,true,true) or Habitat.allowed(90.0,.2,true,true) or not Habitat.allowed(15.0,.2,true,true):failures.append("vegetation rules")
	print("STARTER_MOUNTAIN failures=",failures)
	quit(0 if failures.is_empty() else 1)
