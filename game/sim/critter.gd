class_name Critter
extends RefCounted

## Per-world species choose a gait independently of their artwork.
var home: Vector2
var slope:Platform
var pos: Vector2
var kind: String
var channel: String
var strummed := false
var rolling:=0
var speed_ball:=Vector2.ZERO
var spin:=0.0
var returning:=0
var counter:=0
var lock:=Vector2.ZERO
var skin: int
var face := -1.0
var speed: float
var travel: float
var phase: int
var world: int
var dead := false
var hit := 0
var hp := 1
var telegraph := false
var timer := 0
var dive_target := Vector2.ZERO
var squash := 0.0
var ricochet:=0
var cooldown:=0
var focus:=Vector2.ZERO
var chill:=0
var cycle_length:=182
var lift:=0.0
var rush:=0
var rest:=0
var crack:=0
var braced:=false
var endpoint:=0.0

func _init(data: Dictionary, region: int, index: int) -> void:
	world = region
	home = Route.point(data)
	pos = home
	kind = data.type
	channel = data.get("link","")
	skin = int(data.get("skin",0))
	speed = float(data.get("speed",82+region*6))
	travel = maxf(1.0,data.get("travel",80))
	phase = int(data.get("phase",index*51+14))
	if kind=="chomper":
		skin=1
		lift=float(data.get("dy",19))
		cycle_length=maxi(1,int(data.get("period",182)))
	elif kind in ["roller","lancer"]:
		skin=0
		braced=kind=="lancer"
	elif kind=="beat":
		skin=1
	elif kind in ["guard","bastion"] or (world >= 7 and skin == 2):
		hp = 2

func armored()->bool:
	return kind in ["bastion","guard"] or (kind=="shield" and timer%163<118)

func rect() -> Rect2:
	if kind=="chomper":return Rect2(pos-Vector2(39,64),Vector2(78,61))
	return Rect2(pos-Vector2(22,42), Vector2(44,42))

func step(hero: Runner, shots: Array[Shot], events: Array) -> void:
	if dead:
		return
	if chill>0:
		chill-=1
		hit=maxi(0,hit-1)
		if not chill:events.append(["thaw",pos-Vector2(0,32)])
		return
	timer += 1
	ricochet=maxi(0,ricochet-1)
	cooldown=maxi(0,cooldown-1)
	hit = maxi(0,hit-1)
	if counter:
		counter-=1
		if not counter:
			var start:=pos-Vector2(0,49)
			var bolt:=Shot.new("return",start,lock*(356+world*16),12,95)
			shots.append(bolt)
			events.append(["seed",start])
	var old := pos.x
	var cycle := (timer+phase) % 156
	var theta := (timer+phase)*speed*Runner.STEP/travel
	var dist := hero.center() - (pos-Vector2(0,22))
	telegraph = false
	squash = 0.0
	match kind:
		"chomper":
			var wave:=(timer+phase)*TAU/cycle_length
			pos=home+Vector2(sin(wave)*travel,cos(wave)*lift)
			if absf(dist.x)>22:face=signf(dist.x)
			squash=.13+.09*sin(wave*3)
			telegraph=dist.length_squared()<183*183
			return
		"lancer":
			_lancer(dist,events)
			return
		"roller":
			if not rolling and not returning:
				pos.x=home.x+sin(theta)*travel
				pos.y=home.y
		"beat":
			pos.x=home.x+sin(theta)*travel
			pos.y=home.y+cos((timer+phase)*0.065)*4.0
			squash=sin((18-hit)*PI/18)*0.4 if hit>0 else 0.0
		"walk","guard","bastion":
			pos.x = home.x + sin(theta)*travel
		"shield":
			var power:=float(timer%163)
			telegraph=power>=96 and power<118
			squash=0.52 if telegraph else 0.0
			pos.x=home.x+cos(theta)*travel
			if power==118 and absf(dist.x)<570:_fire(dist,shots,events)
		"sniper":
			pos.y=home.y+cos(theta)*24
			if cooldown<=0 and absf(dist.x)<551:
				cooldown=146-3*world
				focus=hero.center()+hero.vel.limit_length(335)*0.24
			telegraph=cooldown>=102-3*world
			if cooldown==102-3*world:
				_fire(focus-pos+Vector2(0,25),shots,events)
		"hound":
			var u:=float(timer%128)
			if u<52.0:
				pos.x=move_toward(pos.x,clampf(hero.pos.x,home.x-travel,home.x+travel),speed*Runner.STEP)
				pos.y=home.y
				telegraph=u>=30
				if u==51:focus=Vector2(pos.x,clampf(hero.pos.x+hero.vel.x*0.25,home.x-travel,home.x+travel))
			else:
				var arc:=clampf((u-52)/56,0,1)
				pos=Vector2(lerpf(focus.x,focus.y,arc),home.y-139*sin(arc*PI))
				squash=1.0-smoothstep(108,124,u) if u>108 else 0.0
		"hop":
			var u := minf(1, (cycle%78)/48.0)
			pos = home + Vector2(sin(theta)*travel,-sin(u*PI)*(70+4*world))
			squash = maxf(0,(cycle%78-62)/16.0)
		"fly","orbit","float":
			if kind == "orbit":
				pos = home + Vector2(cos(theta)*travel,sin(theta)*minf(travel,94))
			else:
				pos = home + Vector2(sin(theta)*travel,sin(theta*2.35)*(26 if kind=="fly" else 60))
			if world in [4,6,9] and absf(dist.x)<490:
				telegraph = cycle >= 128
				if cycle == 0:
					_fire(dist,shots,events)
		"dash":
			var u := clampf((cycle-67)/36.0,0,1)
			telegraph = cycle > 39 and cycle <= 67
			pos.x = home.x + travel*(1-2*u) if cycle < 103 else home.x + travel*(-1+2*(cycle-103)/53.0)
		"shoot":
			telegraph = cycle > 115
			if cycle == 0 and absf(dist.x)<620:
				_fire(dist,shots,events)
		"dive":
			telegraph = cycle >= 23 and cycle < 50
			if cycle == 50:
				dive_target = (hero.center() - home).limit_length(245)
			var u := clampf((cycle-50)/92.0,0,1)
			pos = home + dive_target*sin(u*PI) + Vector2(0,sin(theta*2)*9)
	if absf(pos.x-old) > 0.01:
		face = signf(pos.x-old)
	elif dist.x:
		face = signf(dist.x)

## A Pavois locks its charge during wind-up. Passing over it lets
## the player reach its back. Braking and a broken shield are openings.
func _lancer(dist:Vector2,events:Array)->void:
	crack=maxi(0,crack-1)
	if rest:
		rest-=1
		squash=.74*smoothstep(0,29,rest)
		braced=false
	elif rush:
		rush-=1
		braced=crack==0
		if rush>60:
			telegraph=true
			squash=.27+.51*(1.0-cos((rush-60)*.34))*.5
		else:
			if rush==60:events.append(["charge",pos])
			pos.x=move_toward(pos.x,endpoint,(482.0+world*25.0)*Runner.STEP)
			if not rush or absf(pos.x-endpoint)<.2:
				rush=0
				rest=73-world*3
				braced=false
				events.append(["skid",pos])
	else:
		braced=crack==0
		if absf(dist.x)>22:face=signf(dist.x)
		if absf(dist.y)<209 and absf(dist.x)<467 and not crack and absf(home.x+face*travel-pos.x)>62:
			endpoint=home.x+face*travel
			rush=60+47-world
			telegraph=true
			events.append(["brace",pos-Vector2(0,34)])
		else:
			pos.x=move_toward(pos.x,home.x,speed*Runner.STEP*.86)

func deflects(dir:float)->bool:
	return kind=="lancer" and braced and dir*face<0

func split(events:Array)->void:
	rush=0
	rest=47
	braced=false
	crack=128
	telegraph=false
	events.append(["split",pos+Vector2(34*face,-26),not strummed])
	strummed=true

func _fire(dir: Vector2, shots: Array[Shot], events: Array) -> void:
	var p := pos-Vector2(0,25)
	var shot := Shot.new("seed",p,dir.normalized()*(192+10*world),11,150)
	shot.tint = world
	shots.append(shot)
	events.append(["seed",p])

func strike(force: int, events: Array) -> bool:
	if dead or hit > 0 or kind in ["beat","roller","chomper"]:
		return false
	hp -= force
	hit = 9
	if hp <= 0:
		dead = true
		events.append(["poof",pos-Vector2(0,18)])
	else:
		events.append(["clang",pos-Vector2(0,18)])
	return dead

## A Roulon ferries a hit to other creatures and distant switches. Missing
## a shot cannot consume it. It curls up, then hops back to the same perch.
func send(direction:float,lob:bool,events:Array)->void:
	face=direction if direction else 1.0
	speed_ball=Vector2(787*face,-658 if lob else 0)
	hit=0
	rolling=110
	squash=0.0
	spin=0.0
	events.append(["kick",pos,face])

func recall(events:Array)->void:
	rolling=0
	returning=42
	spin=0
	events.append(["petals",pos-Vector2(0,21)])

func roll(stage:Terrain,events:Array)->void:
	if returning:
		returning-=1
		if returning==19:
			pos=home
			events.append(["petals",pos-Vector2(0,21)])
		return
	rolling-=1
	if not rolling or absf(pos.x-home.x)>1286 or pos.y>home.y+335:
		recall(events)
		return
	speed_ball.y=minf(speed_ball.y+Runner.GRAVITY*Runner.STEP,889)
	var next:=pos+speed_ball*Runner.STEP
	var ball:=Rect2(next.x-23,next.y-47,46,46)
	for panel:Platform in stage.surfaces(next.x):
		if not panel.solid or not panel.enabled or not ball.intersects(panel.rect):continue
		if panel.kind in ["amber","glass","crate","melt","crust"]:
			events.append(["shatter",panel.rect.get_center()])
			panel.smash()
		elif pos.y>panel.rect.position.y+2:
			recall(events)
			return
	var floor_y:=stage.floor_y(Vector2(next.x,pos.y-7))
	if next.y>=floor_y and speed_ball.y>=0:
		next.y=floor_y
		speed_ball.y=0
	pos=next
	spin+=face*0.448
	if rolling%6==0:events.append(["rolling",pos])
