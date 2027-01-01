class_name Ritual
extends RefCounted

## Each entry is [action, horizontal offset, height] relative to the doorway
## of the guardian. Negative x points towards the start. Only the current
## target is live, so it remains possible to repeat a missed manoeuvre.
const SERIES := [
	[[],[["cap",-473,57]],[["cap",-264,242],["cap",-649,193]]],
	[[],[["bud",-582,168]],[["bud",-236,152],["bud",-666,208]]],
	[[],[["slab",-433,0]],[["slab",-641,0],["slab",-215,0]]],
	[[["lens",-448,36]],[["lens",-263,36]],[["lens",-622,36],["lens",-315,36]]],
	[[],[["pearl",-578,56]],[["pearl",-246,60],["pearl",-692,66]]],
	[[["cage",-513,45]],[["cage",-233,52]],[["cage",-619,46],["cage",-293,52]]],
	[[["wind",-540,144]],[["wind",-273,188]],[["wind",-657,189],["wind",-288,164]]],
	[[["gear",-496,29]],[["gear",-188,29]],[["gear",-684,29],["gear",-247,29]]],
	[[["fuse",-441,0]],[["fuse",-648,0],["fuse",-257,0]],[["fuse",-201,0],["fuse",-418,0],["fuse",-711,0]]],
	[[["gear",-524,29],["wind",-282,173]],[["slab",-627,0],["lens",-361,36]],[["cap",-482,53],["wind",-245,161],["return",-109,91]]]
]
const CLUE := {
	"cap":"Saute sur le chapeau doré pour rebondir.",
	"bud":"Brûle la fleur de la liane. Saute pour tirer à sa hauteur.",
	"slab":"Appuie sur Bas en l’air pour plonger sur la dalle.",
	"lens":"Vise le miroir au sol. Ta flamme allumera le cristal au-dessus.",
	"pearl":"Dans l’eau, fonce sur la perle avec Action.",
	"cage":"Maintiens Feu puis relâche pour faire fondre la glace.",
	"wind":"Traverse le cercle en ruée. Appuie sur Action en plein saut.",
	"gear":"Glisse contre le rouage avec Bas au sol.",
	"fuse":"Plonge sur les soupapes avant la prochaine coulée.",
	"return":"Saute et appuie sur Action face au météore blanc."
}
const LABEL := {
	"cap":"Rebond","bud":"Fleur","slab":"Plongeon","lens":"Reflet",
	"pearl":"Propulsion","cage":"Dégel","wind":"Ruée","gear":"Glissade",
	"fuse":"Soupape","return":"Parade"
}
var center:Vector2
var world:int
var route:Array=[]
var index:=0
var beat:=0
var age:=0
var at:=Vector2.ZERO
var last:=Vector2.ZERO
var reflected:=false
var kind:=""
var burst:=0
var phase:=-1
var lava:=Rect2()
var water:=Rect2()

func _init(w:int,origin:Vector2)->void:
	world=w
	center=origin

func begin(part:int)->void:
	phase=part
	index=0
	age=0
	route=SERIES[world][phase]
	_next()

func _next()->void:
	beat=0
	kind=""
	water=Rect2()
	lava=Rect2()
	if index>=route.size():return
	kind=route[index][0]
	at=center+Vector2(route[index][1],-route[index][2])
	if kind=="pearl":
		water=Rect2(center.x-862,center.y-137,1112,166)

func tick(h:Runner,shots:Array[Shot],events:Array)->void:
	burst=maxi(0,burst-1)
	if not kind:return
	age+=1
	beat+=1
	match kind:
		"return":
			if beat%108==29:
				var p:=center+Vector2(-94,-93)
				var s:=Shot.new("meteorite",p,p.direction_to(h.center())*354,24,201)
				s.tint=9
				shots.append(s)
				events.append(["roar",p])
		"bud":
			at.y=center.y-route[index][2]+29*sin(beat*0.058)
			at.x=center.x+route[index][1]+41*sin(beat*0.051)
		"pearl":
			water.position.y=center.y-154-39*sin(age*0.035)
			water.size.y=center.y+44-water.position.y
		"fuse":
			var t:=posmod(age,243)
			var height:=99*(smoothstep(157,181,t)-smoothstep(203,237,t))
			lava=Rect2(center.x-847,center.y-height,1031,height)
	# Drifting spores, storm bolts and flares punish waiting, with enough
	# time to step clear of the warning. No shot survives a new opening.
	if kind!="return" and age>85 and (age-86)%(152-world*6)==0:
		var s:=Shot.new("hail",Vector2(h.center().x,center.y-421),Vector2(0,406),14,193,51-world*2)
		s.floor_y=center.y
		s.gravity=382
		s.tint=world
		shots.append(s)
		events.append(["warn",s.pos])

func terrain(env:Dictionary,h:Runner)->void:
	if water.has_area() and water.has_point(h.center()):
		env.water=true
		env.flow=-52*sin(age*0.031)

func contact(h:Runner,previous:Vector2,stage:Terrain,events:Array)->void:
	if not kind or h.hp<=0:return
	if lava.has_area() and h.pos.y>lava.position.y+2:h.hurt(Vector2(h.pos.x-50,center.y),events,stage,"lava")
	var distance:=absf(h.center().x-at.x)
	if distance>64:return
	match kind:
		"cap":
			if previous.y<=at.y+4 and h.pos.y>=at.y-6 and h.vel.y>0:
				h.pos.y=at.y
				h.bounce(890)
				events.append(["bounce",at])
				activate(events)
		"slab","fuse":
			if h.pulse and h.ground and absf(h.pos.y-at.y)<8:
				h.spring=14
				activate(events)
		"gear":
			if h.sliding and h.ground and h.center().distance_to(at)<=64:activate(events)
		"wind":
			if h.dash and h.center().distance_to(at)<=60:
				h.dashes=1
				h.jumping=1
				activate(events)
		"pearl":
			if h.surge and h.center().distance_to(at)<=66:
				h.surge_time=10
				activate(events)

func absorb(s:Shot,events:Array)->bool:
	if not kind or not s.ally:return false
	if kind=="lens":
		if s.ritual_mirror:
			if s.pos.distance_to(focus())<29+s.radius:
				activate(events)
				s.dead=true
				return true
		elif absf(s.vel.x)>absf(s.vel.y) and s.pos.distance_to(at)<28+s.radius:
			s.vel=Vector2(0,-744)
			s.pos=at
			s.prev=at
			s.ritual_mirror=true
			s.time=s.age+33
			events.append(["reflect",at])
			return true
	if kind in ["bud","cage"] and s.pos.distance_to(at)<s.radius+39:
		if kind=="bud" or s.power>=2:activate(events)
		else:events.append(["clang",at])
		s.dead=true
		return true
	return false

func focus()->Vector2:
	return at-Vector2(0,205) if kind=="lens" else at

func activate(events:Array,intercept:=Vector2.ZERO)->void:
	reflected=kind=="return"
	last=intercept if reflected else focus()
	burst=35
	events.append(["liberate",last])
	index+=1
	_next()
