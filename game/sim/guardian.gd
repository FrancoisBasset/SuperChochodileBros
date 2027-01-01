class_name Guardian
extends RefCounted

## Three-phase guardians. Attacks use a local arena coordinate frame. The bright seal
## is a physical weak spot shared between fire and a well-timed downward strike.
const WEST:=-830
const EAST:=165
const PATTERNS := [
	["spores","stomp","caps"],
	["roots","seeds","pounce"],
	["roller","dunes","quicksand"],
	["prism","needles","mirror"],
	["ink","arms","tide"],
	["frost","dash","hail"],
	["storm","breath","cyclone"],
	["gear","piston","beam"],
	["magma","crater","eruption"],
	["vortex","eclipse","nova","collapse"]
]
const WEAK := [
	[44,75,60],[64,117,43],[46,89,134],[85,44,114],[54,126,78],
	[114,55,96],[84,137,48],[58,110,43],[72,134,60],[80,118,65]
]
const MOTION := [
	"Cherche le sceau doré sous son chapeau.",
	"Les racines tremblent avant de jaillir.",
	"Sa cuirasse s’ouvre après la roulade.",
	"Observe la hauteur du prisme doré.",
	"Surveille les remous sous tes pieds.",
	"Saute au-dessus de sa charge.",
	"Laisse passer les éclairs entre les colonnes.",
	"Glisse sous le rayon. Charge Feu sur le dernier sceau.",
	"Charge Feu sur le deuxième sceau ou renvoie les braises.",
	"Renvoie ses météores en ruée ou vise avec Feu chargé."
]
var anchor: Vector2
var pos: Vector2
var world: int
var hp: int
var max_hp: int
var phase := 0
var active := false
var dead := false
var cycle := 0
var timer := 0
var age := 0
var stagger := 0
var transition := 0
var open := false
var action := ""
var tilt := 0.0
var pulse := 0.0
var facing := -1.0
var dash_dir := -1
var aimed := Vector2.ZERO
var fx := Vector2.ZERO
var tail := 0
var seal_time:=0
var floor_y: float
var ward:Ritual
var sky:Constellation

func _init(world_index: int, origin: Vector2,arena:=false) -> void:
	world = world_index
	pos = origin
	anchor = origin
	floor_y = origin.y
	if arena:ward=Ritual.new(world,origin)
	max_hp = [7,9,10,12,13,14,15,16,17,20][world]
	hp = max_hp
	action = PATTERNS[world][0]

func aligning()->bool:
	return sky!=null and sky.active

func locked()->bool:
	return ward and not ward.kind.is_empty()

func weak() -> Vector2:
	return pos + Vector2(facing*(73+7*cos(age*0.05)), -WEAK[world][phase]+6*sin(age*0.09))

func weak_radius() -> float:
	return 35.0 if world < 3 else 30.0

func body() -> Rect2:
	return Rect2(pos-Vector2(77,154),Vector2(154,154))

func duration() -> int:
	return 188 - 4*world - phase*11 if world < 9 else 154-phase*17

## A light on each boundary and the guardian's animation telegraph
## the actual salvo schedule, including extra bursts in the last phase.
func casts(at:int)->bool:
	return at==36 or (phase>=1 and at==78) or (phase==2 and world>=7 and at==100)

func warning()->float:
	if not active or dead or locked() or aligning() or transition:return 0
	for release_at:int in [36,78,100]:
		if timer<=release_at and casts(release_at):
			return smoothstep(release_at-(33 if release_at==36 else 20),release_at,timer)
	return 0.0

func boundary()->float:
	if not active:return 0
	if dead:return 1.0-smoothstep(0,26,tail)
	return smoothstep(0,33,age)

func step(hero: Runner, shots: Array[Shot], events: Array) -> void:
	if dead:
		tail += 1
		return
	if not active:
		if hero.pos.x < anchor.x-794:
			return
		active = true
		events.append(["guardian",pos])
		transition = 64
		aimed = hero.center()
	age += 1
	stagger = maxi(0, stagger-1)
	fx = Vector2.ZERO
	if aligning():
		sky.advance(hero,shots,events)
		var rising:=smoothstep(0,52,sky.time)
		var fall:=smoothstep(0,Constellation.FINISH,sky.finale)
		pos=anchor+Vector2(29,(-113+sin(age*.049)*21)*rising-65*fall)
		tilt=.063*sin(age*.041)+fall*TAU
		pulse=.017*sin(.086*age)+.17*fall
		if sky.finale>=Constellation.FINISH:
			sky.release()
			hp=0
			dead=true
			shots.clear()
			events.append(["seal",pos-Vector2(0,80)])
		return
	if ward:ward.tick(hero,shots,events)
	if transition > 0:
		transition -= 1
		open = false
		if not transition and ward:
			ward.begin(phase)
			if ward.kind:events.append(["guard",ward.at])
		return
	if locked():
		# The guardian remains in its den. Attacks follow the seal's rhythm
		# until the arena manoeuvre is completed, then the regular cycle resumes.
		pos=anchor
		facing=signf(hero.pos.x-pos.x) if absf(hero.pos.x-pos.x)>41 else facing
		seal_time=0
		pulse=sin(0.096*age)*0.043
		tilt=cos(0.069*age)*0.041
		open=false
		return
	var diff := hero.pos.x - pos.x
	if absf(diff)>42:
		facing = signf(diff)
	if timer == 0:
		action = PATTERNS[world][(cycle+phase)%3]
		if world == 9 and phase >= 1 and cycle%2 == 1:
			action = "collapse" if phase == 2 else "nova"
		aimed = hero.center()
		events.append(["warn",pos])
	timer += 1
	var d := duration()
	var moving := action in ["pounce","stomp","dash","roller","cyclone","crater","vortex"]
	var leap := clampf((timer-36.0)/(d*0.48),0,1)
	var peak := sin(leap*PI)
	var target_x := clampf(aimed.x,anchor.x-680,anchor.x+115)
	pos = anchor
	tilt = sin(age*0.052)*0.024
	pulse = sin(age*0.084)*0.025
	if moving:
		var high := 18 if action in ["dash","roller"] else 198
		if action == "cyclone":
			high = 248
		pos.x = lerpf(anchor.x, target_x,peak)
		pos.y = anchor.y - peak*high
		tilt += peak*TAU*(2 if action=="roller" else 0)+peak*0.14
	elif world in [3,4,6,9]:
		pos += Vector2(sin(age*0.041)*28,-12-12*sin(age*0.065))
	if timer <= 36:
		pulse -= 0.12*(timer/36.0)
	if timer == 31:
		aimed = hero.center()
	if casts(timer):
		_volley(hero,shots,events,timer==36)
	if action in ["stomp","pounce","crater"] and timer == 36 + ceili(d*0.48):
		events.append(["impact",pos])
		_wave(shots,285+world*16,17)
	if action == "quicksand" or action == "tide" or action == "cyclone":
		if timer > 30 and timer < 100:
			fx.x = -98 if action=="tide" else 88
			if action == "cyclone":
				fx.y = -320
	if world == 9 and phase == 2 and timer % 22 == 0 and timer > 42:
		var k := floori(timer/22.0)
		var rot := age*0.045
		_spawn(shots,"nova",pos-Vector2(0,90),Vector2.from_angle(rot+k)*286,10)
		_spawn(shots,"nova",pos-Vector2(0,90),-Vector2.from_angle(rot+k)*286,10)
	# Stationary attack patterns open during their recovery, charges
	# expose the target only after their trajectory returns to the den.
	seal_time=opening_tick()-timer
	open = seal_time<=0 and stagger == 0
	if timer >= d:
		timer = 0
		cycle += 1

func _volley(hero: Runner, shots: Array[Shot], events: Array, first: bool) -> void:
	var src := pos+Vector2(facing*52,-94)
	var speed := 227+world*10+phase*23
	var dir := src.direction_to(aimed)
	events.append(["roar",src])
	var sign_x := -1 if dir.x < 0 else 1
	match action:
		"spores","seeds","prism","breath","nova":
			var n := 1+phase if action=="spores" else 3+phase
			if action=="nova":
				n = 6+phase
			for i in n:
				var spread := (i-(n-1)*0.5)*(0.29 if action != "breath" else 0.16)
				var s := _spawn(shots,action,src,dir.rotated(spread)*speed,12)
				if action=="prism":
					s.rebounds = 1
					s.floor_y = floor_y
					s.gravity = 180
				if action=="seeds":
					s.spin = 0.003*sign_x
		"stomp","pounce","crater":
			if phase or action!="stomp":
				_pillar(shots, aimed.x, 70, 72+phase*40, 35, 18)
			if action=="crater":
				_rain(shots,4,96,23)
		"caps","magma","gear":
			for i in 2+phase:
				var s := _spawn(shots,action,src,Vector2(sign_x*(155+i*65),-240-i*35),16)
				s.gravity = 690
				s.floor_y = floor_y
				s.rebounds = 1 if action=="caps" else 3
				if action == "gear":
					s.accel.x = -sign_x * 165
		"roots","arms","dunes","piston","eruption","storm","collapse":
			var width := 63 if action!="arms" else 92
			var height := 152 if action in ["roots","dunes"] else 260
			if action in ["piston","storm","collapse"]:
				height = 476
			var n := (2 if world < 5 else 3)+phase
			var x := hero.pos.x
			for i in n:
				var column := (i+1)>>1
				var offset := 1 if i%2 else -1
				_pillar(shots,x+offset*column*(197 if action!="dunes" else 145),width,height,38+i*5,18+world)
			if action=="collapse" and first:
				_wave(shots,302,15)
		"roller","dash":
			if phase >= 1:
				_wave(shots,273,14)
		"quicksand","tide","mirror","beam":
			if action=="beam" or action=="mirror":
				var y := 52 if first else 147
				var s := _spawn(shots,action,Vector2(anchor.x-278,floor_y-y),Vector2.ZERO,1)
				s.wait = 35
				s.time = 22
				s.area = Vector2(1060,19)
			else:
				_wave(shots,speed+60,22)
		"needles","hail","eclipse","frost":
			_rain(shots, 3+phase, 139, 43)
			if action=="eclipse" or (action=="frost" and phase>0):
				_wave(shots,258,14)
		"ink","vortex":
			for i in (3 if action=="vortex" else 2):
				var s := _spawn(shots,action,src,dir.rotated((i-1)*0.83)*speed*0.81,14)
				s.homing = 0.024
				s.time = 152
		"cyclone":
			for i in 7:
				var s := _spawn(shots,action,src,Vector2.from_angle(i*TAU/7)*speed,14)
				s.spin = -0.013

func _wave(shots: Array[Shot], speed: float, radius: float) -> void:
	for d in [-1,1]:
		_spawn(shots,"wave",pos-Vector2(0,radius),Vector2(d*speed,0),radius)

func _rain(shots: Array[Shot], count: int, interval: float, offset: int) -> void:
	for k in count:
		var x := aimed.x + (k-(count-1)*0.5)*interval
		var s := _spawn(shots,action,Vector2(x,floor_y-420),Vector2(0,370),16)
		s.wait = offset+k*4
		s.gravity = 260
		s.floor_y = floor_y

func _pillar(shots: Array[Shot], x: float, w: int, h: int, delay: int, life: int) -> void:
	var s := _spawn(shots,action,Vector2(x,floor_y-h*0.5),Vector2.ZERO,1)
	s.area = Vector2(w,h)
	s.time = life
	s.wait = delay

func _spawn(shots: Array[Shot], type: String, p: Vector2, v: Vector2, r: float) -> Shot:
	var s := Shot.new(type,p,v,r)
	s.tint = world
	shots.append(s)
	return s

func opening_tick()->int:
	if action in ["pounce","stomp","dash","roller","cyclone","crater","vortex"]:
		return 36+roundi(duration()*0.448)
	return 52+world*2+phase*6

func tough()->bool:
	# Two late guardians harden their exposed seals. A diving attack,
	# returned shot or a charged breath breaks the armour in any phase.
	return (world==7 and phase==2) or (world==8 and phase==1) or (world==9 and phase>0)

func hit(point: Vector2, strength: int, shots: Array[Shot], events: Array) -> bool:
	if not active or dead or locked() or aligning() or not open or stagger>0 or point.distance_to(weak()) > weak_radius()+15:
		return false
	if tough() and strength<2:
		events.append(["clang",point])
		return false
	hp = maxi(0,hp-strength)
	stagger = 19
	open = false
	events.append(["strike",weak()])
	if hp == 0:
		if sky:
			hp=1
			timer=0
			seal_time=0
			shots.clear()
			sky.begin(weak(),events)
			return true
		dead = true
		shots.clear()
		events.append(["seal",pos-Vector2(0,80)])
		return true
	var next := mini(2,floori(3.0*(max_hp-hp)/max_hp))
	if next != phase:
		phase = next
		seal_time=0
		tilt=0
		transition = 67
		timer = 0
		cycle = 0
		shots.clear()
		pos = anchor
		events.append(["phase",pos])
	return true
