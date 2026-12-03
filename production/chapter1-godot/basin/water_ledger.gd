extends RefCounted
## Discrete teaching approximation. Water and material units only move on earned ticks.
const START_WATER := 18
const CAP_SOURCE := 18
const CAP_CISTERN := 7
const TARGET := 10
const RESERVE := 8
const FORD_CUTOFF := .62
const DEFAULT := {"clock":0,"wood":8,"stone":6,"cuts":0,"lined":false,"pump":0,"mode":"manual",
	"spring":START_WATER,"charge":0,"tank":0,"spent":0,"leak":0,"carry":0,
	"harvest":false,"scouted":false,"recoveries":0,
	"rain":RESERVE,"rain_key":false,"rain_open":false}
var s: Dictionary=DEFAULT.duplicate(true)
var rain_flow:=0

func snapshot() -> Dictionary:
	return s.duplicate(true)

static func number(v: Variant,lo: int,hi: int) -> bool:
	return (v is int or v is float) and is_finite(float(v)) and float(v)==floorf(float(v)) and v>=lo and v<=hi

func restore(v: Variant) -> bool:
	if not v is Dictionary or v.size()!=DEFAULT.size():
		return false
	for k in DEFAULT:
		if not v.has(k):
			return false
	for k in ["lined","harvest","scouted","rain_key","rain_open"]:
		if not v[k] is bool:
			return false
	var bounds: Dictionary={"clock":200000,"wood":8,"stone":6,"cuts":3,"pump":3,"spring":CAP_SOURCE,"charge":40000,
		"tank":CAP_CISTERN,"spent":TARGET,"leak":40018,"carry":2,"recoveries":1,"rain":RESERVE}
	for k in bounds:
		if not number(v[k],0,bounds[k]):
			return false
	if not v.mode in ["manual","gravity","pump"]:
		return false
	if v.charge>floori(float(v.clock)/5.0) or v.lined and v.cuts!=3 or v.recoveries>0 and (not v.lined or v.leak==0):
		return false
	if (v.mode=="gravity" and v.cuts!=3) or (v.mode=="pump" and v.pump!=3):
		return false
	if (v.harvest and v.spent!=TARGET) or (v.scouted and not v.harvest):
		return false
	var w:int=8-[0,3,5,6][int(v.pump)]-(2 if v.lined else 0)
	var t:int=6-[0,2,3,4][int(v.pump)]-(2 if v.lined else 0)
	if v.wood!=w or v.stone!=t:
		return false
	if (v.rain_open or v.rain<RESERVE) and not v.rain_key:
		return false
	if v.spring+v.rain+v.tank+v.spent+v.leak+v.carry!=START_WATER+RESERVE+v.charge:
		return false
	s=v.duplicate(true)
	rain_flow=0
	for k in bounds:
		s[k]=int(v[k])
	return true

static func tide(t: float) -> float:
	return .5-.5*cos(TAU*fposmod(t,26.0)/26.0)

static func wind(t: int) -> bool:
	return t%17 < 11

func advance() -> void:
	if s.clock>=200000:
		return
	s.clock+=1
	if s.clock%5==0 and s.spring < CAP_SOURCE:
		s.spring+=1
		s.charge+=1
	if s.mode=="gravity" and s.spring>0 and s.tank<CAP_CISTERN:
		if not s.lined and tide(float(s.clock))>FORD_CUTOFF:
			s.spring-=1
			s.leak+=1
		else:
			transfer(mini(2,int(s.spring)))
	elif s.mode=="pump" and wind(int(s.clock)):
		transfer(1)
	rain_flow=0
	if s.rain_open and s.spent<TARGET:
		rain_flow=mini(2,mini(int(s.rain),CAP_CISTERN-int(s.tank)))
		s.rain-=rain_flow
		s.tank+=rain_flow
	if s.clock%2==0 and s.spent<TARGET and s.tank>0:
		s.tank-=1
		s.spent+=1

func transfer(amount: int) -> void:
	var n:=mini(amount,mini(int(s.spring),CAP_CISTERN-int(s.tank)))
	if n>0:
		s.spring-=n
		s.tank+=n

func pay(wood: int,stone: int) -> bool:
	if s.wood<wood or s.stone<stone:
		return false
	s.wood-=wood
	s.stone-=stone
	return true

func act(id: String, observed_tide: float=-1.0) -> String:
	if id in ["cut0","cut1","cut2"]:
		var index:=int(id.right(1))
		if index!=s.cuts:
			return "Follow the notches from spring to orchard."
		if index==1 and (observed_tide if observed_tide>=0.0 else tide(float(s.clock)))>FORD_CUTOFF:
			return "The tide covers the middle plug. Wait on the bank."
		s.cuts+=1
		if s.cuts==3:
			s.mode="gravity"
			return "Channel open. Watch the middle joint when the tide rises."
		return "Silt plug removed. Continue toward the orchard."
	if id in ["pump0","pump1","pump2"]:
		var stage:=int(id.right(1))
		if stage!=s.pump or stage not in [0,1,2]:
			return "Build the intake, then the span, then its outlet."
		var w:int=[3,2,1][stage]
		var t:int=[2,1,1][stage]
		if not pay(w,t):
			return "Need %d timber and %d stone. Hand carrying still works." % [w,t]
		s.pump+=1
		if s.pump==3:
			s.mode="pump"
			return "Pump connected. The bypass stays high and dry."
		return ["Intake mounted. Build the high span next.","Dry span built. Attach the orchard outlet next."][stage]
	match id:
		"rain_key":
			if s.rain_key:
				return "The brass handle has already been recovered."
			s.rain_key=true
			return "Recovered a brass valve handle. Its three notches match the rainworks above the orchard."
		"rain_valve":
			if not s.rain_key:
				return "Handle missing. Three brass notches match the sheltered repair shelf across the inlet."
			if s.rain==0:
				return "The old rain reserve is empty. The spring still supplies fresh water."
			s.rain_open=not s.rain_open
			return "Rain reserve released downhill. It will run until empty or the tank fills." if s.rain_open else "Valve shut. The remaining rainwater stays above the orchard."
		"seal":
			if s.cuts!=3 or s.lined:
				return "The channel joint does not need work."
			if not pay(2,2):
				return "The stone liner needs 2 timber and 2 stone."
			s.lined=true
			if s.leak>0:
				s.recoveries=1
			return "Joint lined. Water stays in the flume at high tide."
		"source":
			var amount:=mini(2-int(s.carry),int(s.spring))
			if amount<=0:
				return "Bucket full or spring low."
			s.carry+=amount
			s.spring-=amount
			return "Bucket: %d/2. Carry it to the orchard tank." % s.carry
		"tank":
			var amount:=mini(int(s.carry),CAP_CISTERN-int(s.tank))
			if amount<=0:
				return "No bucket water to deposit, or tank full."
			s.carry-=amount
			s.tank+=amount
			return "Water delivered by hand."
		"harvest":
			if s.spent<TARGET:
				return "Roots need more fresh water. Check the tank."
			if s.harvest:
				return "Harvest packed. Follow the white stones to the overlook."
			s.harvest=true
			return "Packed orchard fruit. Take it to the overlook beyond the inlet."
		"overlook":
			if not s.harvest:
				return "The overlook is reachable. Come back once you have orchard fruit."
			s.scouted=true
			return "You reached the overlook with provisions made in your own basin."
	return ""
