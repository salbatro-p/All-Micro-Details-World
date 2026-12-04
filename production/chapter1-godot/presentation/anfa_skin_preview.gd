extends Skeleton3D
## Opt-in candidate: actual weighted continuous clothing; existing IK is authoritative.
const Cloth=preload("res://presentation/anfa_cloth.gdshader")
const SIDES:=24
# Local y, transverse radii; the joint is at -segment length.
const SLEEVE: Array = [[.035,.064,.063],[-.015,.091,.088],[-.09,.092,.087],[-.16,.080,.081],[-.23,.078,.077],[-.275,.076,.076],[-.315,.075,.074],[-.355,.074,.075],[-.40,.075,.076],[-.47,.071,.073],[-.54,.068,.070],[-.59,.060,.061]]
const TROUSER: Array = [[.035,.105,.109],[-.055,.113,.118],[-.15,.117,.120],[-.25,.112,.116],[-.34,.101,.104],[-.383,.095,.099],[-.423,.091,.094],[-.463,.093,.097],[-.52,.100,.102],[-.61,.088,.091],[-.70,.080,.081],[-.79,.073,.074],[-.835,.071,.071]]
var source_nodes:Array[Node3D]=[]
var offsets:Array[Transform3D]=[]
var rest_world:Array[Transform3D]=[]
var replacements:Array[MeshInstance3D]=[]
var originals:Array[MeshInstance3D]=[]
var binding:Skin

func register_bone(label:String,parent_index:int,source:Node3D,offset:=Transform3D.IDENTITY) -> int:
	var index:int=get_bone_count()
	add_bone(label)
	if parent_index>=0: set_bone_parent(index,parent_index)
	var absolute:Transform3D=global_transform.affine_inverse()*source.global_transform*offset
	var local:Transform3D=absolute if parent_index<0 else rest_world[parent_index].affine_inverse()*absolute
	set_bone_rest(index,local)
	source_nodes.append(source)
	offsets.append(offset)
	rest_world.append(absolute)
	return index

func build(avatar:Node3D) -> void:
	name="AnfaSkeletonPreview"
	var root_id:=register_bone("root",-1,avatar)
	var chest:=register_bone("chest",root_id,avatar.torso)
	register_bone("head",chest,avatar.head_art)
	var pairs:Array=[]
	for i in range(2):
		var suffix:String="L" if i==0 else "R"
		var arm:=register_bone("upper_arm_"+suffix,chest,avatar.arms[i])
		var elbow:=register_bone("forearm_"+suffix,arm,avatar.forearms[i])
		register_bone("hand_"+suffix,elbow,avatar.forearms[i],Transform3D(Basis.IDENTITY,Vector3.DOWN*avatar.LOWER_ARM))
		var hip:=register_bone("thigh_"+suffix,root_id,avatar.legs[i])
		var knee:=register_bone("shin_"+suffix,hip,avatar.knees[i])
		register_bone("foot_"+suffix,knee,avatar.boots[i])
		pairs.append([arm,elbow,hip,knee])
	binding=Skin.new()
	for i in range(get_bone_count()):
		binding.add_bind(i,rest_world[i].affine_inverse())
	reset_bone_poses()
	for i in range(2):
		var ids:Array=pairs[i]
		add_cloth("Sleeve"+str(i),SLEEVE,ids[0],ids[1],avatar.UPPER_ARM,.065,Color("#d9d7ce"),1.0)
		add_cloth("Trouser"+str(i),TROUSER,ids[2],ids[3],.423,.085,Color("#292e34"),0.0)
		remember_shell(avatar.arms[i],"upper_sleeve")
		remember_shell(avatar.forearms[i],"lower_sleeve")
		remember_shell(avatar.legs[i],"thigh")
		remember_shell(avatar.knees[i],"shin")
	# Only replace originals when every expected mesh was found.
	set_preview_visible(originals.size()==8 and replacements.size()==4)
	sync_pose()

func remember_shell(parent_node:Node3D,id:String) -> void:
	var name_value:String=id.capitalize().replace(" ","")
	var mesh:=parent_node.get_node_or_null(NodePath(name_value)) as MeshInstance3D
	if mesh!=null: originals.append(mesh)

func set_preview_visible(active:bool) -> void:
	var ready_to_show:bool=active and originals.size()==8 and replacements.size()==4
	for shell in originals: shell.visible=not ready_to_show
	for garment in replacements: garment.visible=ready_to_show

static func lower_weight(y:float,length_value:float,width:float) -> float:
	return smoothstep(length_value-width,length_value+width,-y)

static func point(row:Array,i:int) -> Vector3:
	var angle:=TAU*float(i%SIDES)/float(SIDES)
	return Vector3(sin(angle)*float(row[1]),float(row[0]),-cos(angle)*float(row[2]))

func vertex(st:SurfaceTool,p:Vector3,uv:Vector2,upper:int,lower:int,length_value:float,width:float) -> void:
	var w:=lower_weight(p.y,length_value,width)
	st.set_uv(uv)
	st.set_bones(PackedInt32Array([upper,lower,0,0]))
	st.set_weights(PackedFloat32Array([1.0-w,w,0.0,0.0]))
	st.add_vertex(rest_world[upper]*p)

func triangle(st:SurfaceTool,a:Vector3,b:Vector3,c:Vector3,ua:Vector2,ub:Vector2,uc:Vector2,outward:Vector3,upper:int,lower:int,length_value:float,width:float) -> void:
	vertex(st,a,ua,upper,lower,length_value,width)
	if (c-a).cross(b-a).dot(outward)<0.0:
		vertex(st,c,uc,upper,lower,length_value,width)
		vertex(st,b,ub,upper,lower,length_value,width)
	else:
		vertex(st,b,ub,upper,lower,length_value,width)
		vertex(st,c,uc,upper,lower,length_value,width)

func add_cloth(label:String,rows:Array,upper:int,lower:int,length_value:float,width:float,tint:Color,quilt:float) -> void:
	var st:=SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	st.set_smooth_group(0)
	var y_top:float=rows[0][0]
	var y_bottom:float=rows[-1][0]
	for layer in range(rows.size()-1):
		var v0:float=.08+.84*(y_top-float(rows[layer][0]))/(y_top-y_bottom)
		var v1:float=.08+.84*(y_top-float(rows[layer+1][0]))/(y_top-y_bottom)
		for i in range(SIDES):
			var u0:=float(i)/SIDES
			var u1:=float(i+1)/SIDES
			var a:=point(rows[layer],i)
			var b:=point(rows[layer],i+1)
			var c:=point(rows[layer+1],i+1)
			var d:=point(rows[layer+1],i)
			var angle:=TAU*(float(i)+.5)/SIDES
			var outward:=Vector3(sin(angle),0,-cos(angle))
			triangle(st,a,b,c,Vector2(u0,v0),Vector2(u1,v0),Vector2(u1,v1),outward,upper,lower,length_value,width)
			triangle(st,a,c,d,Vector2(u0,v0),Vector2(u1,v1),Vector2(u0,v1),outward,upper,lower,length_value,width)
	# End caps close the garment; cuffs/hands and shoes stay on their old attachment points.
	st.set_smooth_group(-1)
	for end in [0,rows.size()-1]:
		var row:Array=rows[end]
		var center:=Vector3(0,row[0],0)
		var direction:=Vector3.UP if end==0 else Vector3.DOWN
		var cap_center:=Vector2(.5,.04 if end==0 else .96)
		for i in range(SIDES):
			var a:=TAU*float(i)/SIDES
			var b:=TAU*float(i+1)/SIDES
			var uv_a:=cap_center+Vector2(sin(a),cos(a))*.035
			var uv_b:=cap_center+Vector2(sin(b),cos(b))*.035
			triangle(st,center,point(row,i),point(row,i+1),cap_center,uv_a,uv_b,direction,upper,lower,length_value,width)
	st.generate_normals()
	var garment:=MeshInstance3D.new()
	garment.name=label
	garment.mesh=st.commit()
	garment.skin=binding
	garment.skeleton=NodePath("..")
	garment.custom_aabb=AABB(Vector3(-1.4,-.5,-1.4),Vector3(2.8,3.0,2.8))
	var mat:=ShaderMaterial.new()
	mat.shader=Cloth
	mat.set_shader_parameter("tint",tint)
	mat.set_shader_parameter("quilting",quilt)
	garment.material_override=mat
	add_child(garment)
	replacements.append(garment)

func sync_pose() -> void:
	var inverse:=global_transform.affine_inverse()
	var current:Array[Transform3D]=[]
	for i in range(source_nodes.size()):
		var absolute:Transform3D=inverse*source_nodes[i].global_transform*offsets[i]
		current.append(absolute)
		var parent_index:int=get_bone_parent(i)
		var local:Transform3D=absolute if parent_index<0 else current[parent_index].affine_inverse()*absolute
		set_bone_pose_position(i,local.origin)
		set_bone_pose_rotation(i,local.basis.get_rotation_quaternion())
		set_bone_pose_scale(i,Vector3.ONE)
