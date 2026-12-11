extends RefCounted
const CAP:=3
static func group_size(d: Dictionary) -> int:
	return clampi(int(d.get("group_min",1)),1,CAP)

static func social_offset(origin: Vector3, peers: Array[Vector3], spacing: float=2.0) -> Vector3:
	var center:=Vector3.ZERO
	var separation:=Vector3.ZERO
	var count:=0
	for p in peers:
		var v:=p-origin
		v.y=0.0
		var distance:=v.length()
		if distance>12.0: continue
		center+=v
		count+=1
		if distance>0.02 and distance<spacing:
			separation-=v.normalized()*(spacing-distance)
	if count==0: return Vector3.ZERO
	return (center/float(count)*0.25+separation*1.5).limit_length(3.0)
