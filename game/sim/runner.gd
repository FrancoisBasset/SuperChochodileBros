class_name Runner
extends RefCounted

const HALF := 17.0
const HEIGHT := 57.0
const GRAVITY := 1860.0
const STEP := 1.0/60
const LOOK_SECONDS := 10
const LOOK_TICKS := int(LOOK_SECONDS/STEP)
const RUN_SPEED := 375.0
const WALK_SPEED := 195.0
const JUMP_SPEED := 730.0
const AIR_SPEED := 695.0
const MAX_HP := 4
const FLASH_TICKS := 13
const FLASH_SPEED := 906.0
const CHARGE_TICKS := 32
const RECOIL_TICKS := 8
const ROLL_SPEED:=656.0
const ROLL_FRAMES:=42
const PETAL_GRAVITY:=778.0
const FLIGHT:=32

var pos := Vector2.ZERO
var vel := Vector2.ZERO
var face := 1.0
var ground: Platform
var ignore: Platform
var jumping := 0
var jumping_age := 0
var buffer := 0
var grace := 0
var idle := 0
var run_ticks := 0
var dive_age := 0
var diving := false
var sliding := 0
var tumble:=0
var rotation:=0.0
var climbing := false
var planet:=-1
var bud:=-1
var bloom_time:=0
var pollination:=0
var old_bud:=-1
var pollen:=0
var angle:=0.0
var orbit_speed:=0.0
var repel:=0
var trail:=0
var rail:=-1
var manta:=-1
var twirl:=0
var glide_cool:=0
var high_line:=false
var track_y:=0.0
var latch:=0
var swing:=-1
var grip_age:=0
var released:=0
var swimming := false
var feather:=false
var gliding:=false
var surge:=0
var surge_time:=0
var jet:=Vector2.ZERO
var attack := 0
var shell:=0
var suds:=0
var rime:=0
var charge := 0
var queued:=0
var dash := 0
var dashes := 1
var wall := 0.0
var wall_coyote := 0
var recoil := 0
var spring := 0
var boost := 0
var momentum:=0.0
var hits := 0
var last_contact:=""
var invul := 0
var hit_stun := 0
var hp := MAX_HP
var lives := 3
var carrying := ""
var shield := 0
var magnet := 0
var haste := 0
var warp := 0
var pulse := 0
var spin := 0
var fx := {}
var clock := 0

func drilling()->bool:
	return shell>0 and (tumble>0 or diving or dash>0)

func height() -> float:
	return 29.0 if sliding > 0 else HEIGHT

func body() -> Rect2:
	return Rect2(pos-Vector2(HALF,height()),Vector2(HALF*2,height()))

func center() -> Vector2:
	return pos-Vector2(0,height()*0.5)

## Crossing a portal releases every hold but preserves damage, power-ups
## and the carried orb. A destination cannot inherit a slide or a dive.
func arrive(where:Vector2,terrain:Terrain)->void:
	idle=0
	pos=where
	vel=Vector2.ZERO
	ground=terrain.on_surface(where)
	_reset_motion()
	ignore=null
	climbing=false
	swing=-1
	bud=-1
	pollen=0
	pollination=0
	rail=-1
	manta=-1
	glide_cool=0
	twirl=0
	latch=0
	planet=-1
	repel=0
	angle=0
	surge=0
	gliding=false
	swimming=false
	jumping=0
	grace=6 if ground else 0
	dashes=1
	spring=0
	momentum=0
	buffer=0
	hit_stun=0
	warp=26
	invul=maxi(36,invul)

func spawn(where: Vector2, terrain: Terrain) -> void:
	last_contact=""
	pos = where
	vel = Vector2.ZERO
	ground = terrain.on_surface(where)
	ignore = null
	jumping = 0
	grace = 6
	sliding = 0
	diving = false
	climbing = false
	planet=-1
	bud=-1
	bloom_time=0
	pollination=0
	old_bud=-1
	pollen=0
	angle=0
	orbit_speed=0
	repel=0
	trail=0
	rail=-1
	manta=-1
	glide_cool=0
	twirl=0
	latch=0
	high_line=false
	swing=-1
	grip_age=0
	released=0
	swimming = false
	feather=false
	gliding=false
	surge=0
	surge_time=0
	jet=Vector2.ZERO
	fx = {}
	carrying = ""
	idle = 0
	jumping_age = 0
	dive_age = 0
	attack = 0
	shell = 0
	suds = 0
	rime = 0
	charge = 0
	queued=0
	dash = 0
	dashes = 1
	wall = 0
	wall_coyote = 0
	recoil = 0
	spring = 0
	boost = 0
	tumble=0
	rotation=0
	momentum=0.0
	buffer = 0
	hit_stun = 0
	hp = MAX_HP
	shield = 0
	haste = 0
	magnet = 0
	spin = 0
	pulse = 0
	run_ticks = 0
	warp = 0
	invul = 0
	face = 1

## Practice can wait for its first command without advancing the course.
func count_idle(active: bool) -> void:
	idle = 0 if active else mini(idle+1,LOOK_TICKS)

func tick(t: int, pad: Drive, floor_set: Terrain, env: Dictionary, events: Array) -> void:
	clock = t
	# Count quiet simulation ticks, including the first after the last input.
	# Sample before any early return (vine, mount, charge or special movement).
	count_idle(pad.held!=0 or pad.axis!=0.0)
	gliding=false
	fx = env
	var on_floor := ground != null and ground.enabled
	if on_floor:
		pos += ground.delta
		grace = 6
	elif ground:
		ground = null
	grace = maxi(grace-1,0) if not on_floor else grace
	if ignore and (pos.y > ignore.rect.position.y+6 or vel.y <= 0):
		ignore = null
	forward_time()
	if ground and ground.rise and ground.grade()*face>0.04 and (absf(pad.axis)>0.42 or sliding):
		momentum=move_toward(momentum,1.0,0.062 if sliding else 0.028)
	elif absf(pad.axis)<0.1 and not sliding:momentum=move_toward(momentum,0,0.093)
	else:momentum=move_toward(momentum,0,0.025 if ground else 0.008)
	# Check the actual position after the last slide step, including both
	# shoulders. It is still possible to enter the tunnel on that last step.
	if sliding > 0:
		if sliding <= 2 and floor_set.head_blocked(pos,HEIGHT):
			sliding = 2
		else:
			sliding -= 1
	if tumble:
		if shell and sliding and pad.axis*face>=0 and pad.held & (Drive.USE|Drive.DOWN):
			sliding=maxi(sliding,4)
			tumble=maxi(tumble,4)
		rotation=wrapf(rotation+absf(vel.x)*STEP/33.0,0,TAU)
		tumble-=1
		var reverse:=pad.axis*face< -0.32
		if reverse or (shell and sliding and not pad.held & (Drive.USE|Drive.DOWN) and sliding<=4) or hit_stun or env.has("water") or (ground and not sliding):
			tumble=0
			if not floor_set.head_blocked(pos,HEIGHT):
				sliding=0
			elif reverse:
				# A narrow passage still needs a way back if the next
				# block requires a power that expired in the tunnel.
				sliding=2
				face=-face
		elif ground and ground.grade()*face>0.04:
			sliding=maxi(sliding,9)
			tumble=ROLL_FRAMES
	if sliding and not tumble and pad.axis*face< -.32 and floor_set.head_blocked(pos,HEIGHT):
		face=-face
		sliding=2
	var ax := pad.axis if hit_stun <= 0 and not recoil and not dash else 0.0
	if absf(ax) > 0.13 and not sliding:
		if face != signf(ax):
			run_ticks = 0
			momentum=0.0
		face = signf(ax)
		run_ticks += 1
	else:
		run_ticks = 0
	if pad.pressed & Drive.JUMP:
		buffer = 8
	var down := bool(pad.held & Drive.DOWN)
	var up := bool(pad.held & Drive.UP)
	var wet:=env.has("water")
	if wet!=swimming:
		events.append(["wake",center()])
	swimming=wet
	surge_time=maxi(surge_time-1,0)
	repel=maxi(0,repel-1)
	trail=maxi(0,trail-1)
	if Zephyr.tick(self,pad,floor_set,env,events):
		_breath(pad,events)
		return
	if _flower(pad,env,floor_set,events):return
	if _orbit(pad,env,floor_set,events):return
	if _ride(pad,env,floor_set,events):return
	if _space(pad,env,floor_set,events):return
	if _swim_burst(pad,env,floor_set,events):return
	if _swing(pad,env,floor_set,events):return
	if not env.has("vine") or hit_stun > 0 or (on_floor and down):
		climbing = false
	elif (up or down) and not diving and not sliding and not (pad.held & Drive.JUMP):
		climbing = true
	if climbing:
		dashes = 1
		dash = 0
		ground = null
		diving = false
		jumping = 0
		grace = 5
		pos.x = move_toward(pos.x,env.vine,6.0)
		vel = Vector2(0, (int(down)-int(up))*226.0)
		if absf(ax) > 0.2 and not up and not down:
			climbing = false
		if buffer > 0:
			climbing = false
			vel.x = ax*RUN_SPEED
	if not climbing:
		if not on_floor and not diving and not swimming and not sliding and not hit_stun and not dash and dashes>0 and pad.pressed & Drive.USE and not env.has("use"):
			tumble=0
			dash = FLASH_TICKS
			jet = Vector2(face*FLASH_SPEED,0)
			dashes -= 1
			wall = 0
			wall_coyote = 0
			recoil = 0
			spin = 0
			buffer = 0
			grace = 0
			events.append(["dash",center(),face])
		if dash:
			vel = Vector2(face*FLASH_SPEED,0)
			floor_set.move(self,STEP,0.0,events)
			if not vel.x or ground:dash=0
			if dash<=1:vel.x=face*RUN_SPEED if vel.x else 0.0
			return
		var roll:=on_floor and pad.pressed & Drive.USE and not env.has("use") and not buffer
		if (pad.pressed & Drive.DOWN or roll) and hit_stun <= 0 and not swimming:
			if on_floor and sliding <= 0:
				if absf(ax) < 0.1 and ground.kind == "ledge" and pad.held & Drive.JUMP and pad.held & Drive.DOWN:
					ignore = ground
					ground = null
					grace = 0
					buffer = 0
					vel.y = 120
				else:
					sliding = 14 if shell else 26
					vel.x = face*480.0
					events.append(["slide",pos])
			elif not on_floor and not diving:
				tumble=0
				diving = true
				dive_age = 0
				vel.y = 760
				vel.x *= 0.36
				events.append(["dive",pos])
		# The armadillo shell allows a roll from a standing start. On any
		# other run you need to pick up speed on a downhill slope first.
		if on_floor and sliding and pad.axis*face>=0 and (shell or (ground.grade()*face>0.04 and momentum>=0.55)) and not tumble:
			tumble=ROLL_FRAMES
			rotation=0
			sliding=maxi(sliding,12 if shell else 24)
			events.append(["tumble",pos])
		if buffer > 0 and not diving and hit_stun <= 0 and not floor_set.head_blocked(pos,HEIGHT):
			if swimming:
				_launch(518.0,1,events)
			elif on_floor or grace > 0:
				if tumble:
					_launch(812.0,1,events)
					tumble=48
					momentum=1.03
					events.append(["launch",pos])
				elif spring:
					_launch(1104.0,1,events)
					events.append(["vault",pos])
					spring=0
					boost=18
				else:
					_launch(JUMP_SPEED,1,events)
			elif wall_coyote and wall:
				_launch(811.0,1,events)
				recoil = RECOIL_TICKS
				face = -wall
				vel.x = face*441
				wall = 0
				wall_coyote = 0
				dashes = 1
				events.append(["kick",pos,face])
			elif jumping < 2:
				tumble=0
				_launch(AIR_SPEED,2,events)
		if diving:
			dive_age += 1
			vel.x = move_toward(vel.x,ax*105,20)
			vel.y = 980
		else:
			if tumble:
				vel.x=face*ROLL_SPEED
			elif not sliding and hit_stun <= 0 and not recoil:
				var speed := RUN_SPEED if run_ticks > 9 else WALK_SPEED
				speed+=momentum*151.0
				if haste > 0:
					speed *= 1.24
				if swimming:
					speed = 278.0
				if env.has("frost"):
					speed *= 0.76
				var accel := 2550.0 if ground else 1940.0
				if ground and ground.kind in ["ice","floe"]:
					accel = 710.0 if ax else 300.0
				vel.x = move_toward(vel.x, ax*speed, accel*STEP)
			elif sliding > 0 and not hit_stun:
				vel.x = face * (445.0+momentum*142.0)
			if pad.released & Drive.JUMP and vel.y < -280 and jumping_age < 19:
				vel.y *= 0.56
			var gravity := 0.31 if swimming else float(env.get("gravity",1.0))
			vel.y = minf(vel.y + GRAVITY*gravity*STEP, 182.0 if swimming else 970.0)
			if swimming and down:
				vel.y = 265
			if swimming and up and vel.y > -300:
				vel.y = move_toward(vel.y,-300,65)
			if swimming and env.has("bubbles") and not down:
				vel.y=move_toward(vel.y,env.bubbles,73)
				jumping=1
			if feather and not swimming and not sliding and not hit_stun and not on_floor and pad.held & Drive.JUMP and vel.y>=0:
				gliding=true
				vel.y=minf(vel.y,108.0)
				if absf(ax)>0.3:vel.x=move_toward(vel.x,447*ax,44.0)
			if env.has("wind"):
				vel.y = move_toward(vel.y,env.wind, 78)
				jumping = 1
	var belt := ground.conveyor() if ground else 0.0
	belt += float(env.get("flow",0))
	floor_set.move(self, STEP, belt, events)
	_breath(pad,events)

## A lotus turns while holding the runner. Release on a fresh press,
## even if the jump used to reach it is still held on the way inside.
func _flower(pad:Drive,env:Dictionary,terrain:Terrain,events:Array)->bool:
	pollination=maxi(0,pollination-1)
	if hit_stun or swimming or ground or climbing or rail>=0 or swing>=0 or planet>=0:
		bud=-1
		pollen=0
		return false
	if env.has("bud") and (bud>=0 or ((not pollination or old_bud!=env.bud) and not sliding)):
		var p:Vector2=env.flower+Vector2(0,HEIGHT*0.5)
		if p.x<terrain.left or p.x>terrain.right or terrain.head_blocked(p,HEIGHT):
			bud=-1
			return false
		if bud<0:
			_reset_motion()
			charge=0
			queued=0
			attack=0
			bloom_time=0
			bud=env.bud
			old_bud=bud
			events.append(["catch",env.flower,bud])
		bloom_time+=1
		pos=p
		ground=null
		grace=0
		vel=Vector2.ZERO
		buffer=0
		jumping=1
		dashes=1
		face=-1.0 if env.petal.x<0 else 1.0
		pollen=0
		if bloom_time<=3:return true
		if pad.pressed & Drive.DOWN:
			bud=-1
			pollination=20
			vel=Vector2.DOWN*221.0
			return true
		if not (pad.pressed & Drive.JUMP):return true
		bud=-1
		pollen=FLIGHT
		pollination=12
		jumping_age=26
		vel=env.petal
		jet=vel
		events.append(["sling",env.flower])
	else:
		bud=-1
		if not pollen:return false
		if pad.pressed & (Drive.USE|Drive.JUMP|Drive.DOWN):
			pollen=0
			return false
	vel.y+=PETAL_GRAVITY*STEP
	var expected:=vel
	terrain.move(self,STEP,0.0,events)
	pollen-=1
	if ground or not vel.is_equal_approx(expected):pollen=0
	return true

## The normal points from the planetoid to the player's centre. The
## projection in Playfield follows this angle, so the body remains centred
## on the same position for hazards and pickups, even upside down.
func _orbit(pad:Drive,env:Dictionary,terrain:Terrain,events:Array)->bool:
	if not env.has("planet") or swimming or hit_stun or rail>=0 or swing>=0 or repel:
		planet=-1
		return false
	var origin:Vector2=env.orbit_center
	var distance:float=env.radius+HEIGHT*0.5
	if planet<0:
		if ground or climbing:return false
		angle=origin.direction_to(center()).angle()+PI*0.5
		orbit_speed=pad.axis*env.tempo
		planet=env.planet
		_reset_motion()
		buffer=0
		latch=6
		events.append(["attach",center()])
	latch=maxi(0,latch-1)
	orbit_speed=move_toward(orbit_speed,pad.axis*env.tempo,44.0)
	angle=wrapf(angle+orbit_speed*STEP/distance,-PI,PI)
	var radial:=Vector2.UP.rotated(angle)
	var tangent:=Vector2.RIGHT.rotated(angle)
	var target:=origin+distance*radial+Vector2(0,HEIGHT*0.5)
	if target.x<terrain.left or target.x>terrain.right or terrain.head_blocked(target,HEIGHT):
		planet=-1
		repel=24
		return false
	pos=target
	ground=null
	vel=tangent*orbit_speed
	grace=0
	jumping=0
	dashes=1
	if buffer and not latch:
		planet=-1
		repel=26
		buffer=0
		jumping=1
		jumping_age=23
		vel=radial*831.0+tangent*orbit_speed*0.57
		momentum=clampf(absf(vel.x)/680,0.0,1.04)
		trail=29
		events.append(["sling",center()])
		terrain.move(self,STEP,0.0,events)
	_breath(pad,events)
	return true

## In a nebula the hero is weightless and conserves momentum. Jump and
## Down are opposing thrusters. Action boosts in the direction of travel.
func _space(pad:Drive,env:Dictionary,terrain:Terrain,events:Array)->bool:
	if not env.has("space") or swimming or hit_stun or climbing or swing>=0 or ground or diving or sliding:return false
	var y:=int(bool(pad.held & Drive.DOWN))-int(bool(pad.held & (Drive.JUMP|Drive.UP)))
	var thrust:=Vector2(pad.axis,y).limit_length()
	if not dash and dashes>0 and (pad.pressed & Drive.USE) and not env.has("use"):
		dashes=0
		dash=FLASH_TICKS
		jet=(thrust.normalized() if thrust else Vector2(face,0))*FLASH_SPEED
		events.append(["dash",center(),face])
	if dash:
		vel=jet
	else:
		vel=(vel+thrust*24.0).limit_length(414.0)
		if not y:vel.y=move_toward(vel.y,0,9.0)
		if not pad.axis:vel.x=move_toward(vel.x,0,8.0)
	buffer=0
	grace=0
	jumping=1
	terrain.move(self,STEP,0.0,events)
	_breath(pad,events)
	return true

## Twin rails catch the rider at the lower end. A tap changes lines.
## Recoverable hits on a long track preserve the attachment, not the heart.
func _ride(pad:Drive,env:Dictionary,terrain:Terrain,events:Array)->bool:
	if not env.has("rail") or swimming:
		rail=-1
		return false
	var track:Dictionary=env.track
	if rail<0:
		if climbing or swing>=0 or hit_stun:return false
		rail=env.rail
		_reset_motion()
		high_line=false
		track_y=track.y+track.h
		latch=4
		events.append(["attach",pos])
	if latch>0:latch-=1
	if latch==0 and not hit_stun and (pad.pressed & Drive.JUMP or pad.pressed & Drive.DOWN and high_line or pad.pressed & Drive.UP and not high_line):
		high_line=not high_line
		latch=12
		events.append(["switch_line",pos])
	track_y=move_toward(track_y,track.y if high_line else track.y+track.h,track.h/12.0)
	var speed:=clampf(track.get("speed",557.0),357.0,816.0)
	var dest:=Vector2(pos.x+speed*STEP,track_y)
	if terrain.head_blocked(dest,HEIGHT):
		rail=-1
		vel=Vector2.ZERO
		return false
	vel=Vector2(speed,0)
	face=1
	pos=dest
	ground=null
	buffer=0
	grace=0
	jumping=1
	dashes=1
	if pos.x>=track.x+track.w:
		rail=-1
		bounce(605.0)
		momentum=1.0
		events.append(["sling",pos])
	_breath(pad,events)
	return true

func _reset_motion()->void:
	tumble=0
	wall=0
	wall_coyote=0
	dash=0
	spin=0
	diving=false
	sliding=0
	recoil=0

func _swim_burst(pad:Drive,env:Dictionary,terrain:Terrain,events:Array)->bool:
	if not swimming:
		surge=0
		return false
	if not hit_stun and not env.has("use") and not surge_time and pad.pressed & Drive.USE:
		var y:=int(bool(pad.held & Drive.DOWN))-int(bool(pad.held & Drive.UP))
		var x:=pad.axis
		if not y and absf(x)<0.11:x=face
		jet=Vector2(x,y).normalized()*713.0
		surge=17
		surge_time=57
		charge=0
		dash=0
		_cancel_aerial()
		events.append(["surge",center()])
	if not surge:return false
	surge-=1
	vel=jet
	terrain.move(self,STEP,env.get("flow",0.0)*0.20,events)
	if not surge:vel*=0.57
	return true

func _cancel_aerial()->void:
	tumble=0
	diving=false
	climbing=false
	sliding=0
	spin=0
	buffer=0
	wall=0.0
	wall_coyote=0

func _swing(pad:Drive,env:Dictionary,terrain:Terrain,events:Array)->bool:
	released=maxi(released-1,0)
	if not env.has("grip") or swimming or hit_stun:
		swing=-1
		return false
	var drop:=bool(pad.held & Drive.DOWN)
	if swing<0:
		if drop or ground or diving or sliding or dash or released or climbing:return false
		if terrain.head_blocked(env.end,HEIGHT):return false
		swing=env.grip
		tumble=0
		grip_age=0
		wall=0
		wall_coyote=0
		charge=0
		spin=0
		queued=0
		dashes=1
		jumping=0
		buffer=0
		events.append(["grip",env.end-Vector2(0,48)])
	grip_age+=1
	var moving:Vector2=env.speed
	var safe:=not terrain.head_blocked(env.end,HEIGHT)
	if safe:pos=env.end
	vel=moving
	if grip_age>3 and buffer>0 and not drop:
		released=23
		swing=-1
		var d:=signf(pad.axis) if absf(pad.axis)>0.1 else face
		vel.x=d*clampf(d*moving.x*0.56+375,231,592)
		momentum=clampf(d*moving.x/365.0,0.0,1.24)
		_launch(760+minf(112,maxf(-moving.y*0.38,0)),1,events)
		events.append(["sling",pos])
		return false
	if drop or not safe:
		released=20
		swing=-1
		vel.y=maxf(0,vel.y)
		terrain.move(self,STEP,0.0,events)
		return true
	grace=0
	return true

func _breath(pad:Drive,events:Array)->void:
	if hit_stun or diving or climbing or tumble:
		charge=0
		queued=0
		return
	var release:=charge>=CHARGE_TICKS and not (pad.held & Drive.FIRE)
	queued=maxi(0,queued-1)
	if pad.pressed & Drive.FIRE:queued=9
	if pad.held & Drive.FIRE:
		if charge==CHARGE_TICKS-1:events.append(["ready",center()])
		charge=mini(CHARGE_TICKS,charge+1)
	else:
		charge=0
	if release or (attack==0 and (queued or ((haste or rime) and pad.held & Drive.FIRE))):
		queued=0
		attack=24 if release else (13 if haste else 20)
		idle=0
		var point:=center()+Vector2(face*24,-6 if not sliding else 0).rotated(angle if planet>=0 else 0.0)
		events.append(["nova" if release else "fire",point,face])

func cling(side:float)->void:
	if diving or swimming or climbing or hit_stun or ground or recoil:return
	wall=side
	wall_coyote=5
	vel.y=minf(vel.y,129.0)

func forward_time() -> void:
	dash = maxi(0,dash-1)
	wall_coyote = maxi(0,wall_coyote-1)
	if not wall_coyote:wall=0.0
	recoil = maxi(0,recoil-1)
	boost = maxi(0,boost-1)
	spring = maxi(0,spring-1)
	invul = maxi(0,invul-1)
	hit_stun = maxi(0,hit_stun-1)
	attack = maxi(0,attack-1)
	buffer = maxi(0,buffer-1)
	shell=maxi(0,shell-1)
	suds=maxi(0,suds-1)
	rime=maxi(0,rime-1)
	shield = maxi(0,shield-1)
	magnet = maxi(0,magnet-1)
	haste = maxi(0,haste-1)
	warp = maxi(0,warp-1)
	pulse = maxi(0,pulse-1)
	spin = maxi(0,spin-1)
	jumping_age += 1

func _launch(force: float, count: int, events: Array) -> void:
	vel.y = -force
	ground = null
	grace = 0
	buffer = 0
	jumping = count
	jumping_age = 0
	sliding = 0
	if count == 2:
		spin = 17
	events.append(["double" if count == 2 else "jump",pos])

func bounce(force: float) -> void:
	pollen=0
	tumble=0
	if planet>=0:
		planet=-1
		repel=23
	dashes=1
	dash=0
	wall_coyote=0
	wall=0
	spin=0
	ground = null
	grace = 0
	diving = false
	jumping = 1
	jumping_age = 25
	vel.y = -force

func land(s: Platform, events: Array) -> void:
	if tumble and not sliding:
		tumble=0
	if feather and not ground:
		feather=false
		gliding=false
		events.append(["fold",pos])
	dashes=1
	wall_coyote=0
	wall=0
	if diving:
		spring=10
		pulse = 13
		events.append(["impact",pos])
	elif vel.y > 580:
		events.append(["land",pos])
	diving = false
	climbing = false
	vel.y = 0
	ground = s
	jumping = 0
	spin = 0
	s.touch(clock)
	if s.kind == "spring":
		bounce(1075.0)
		events.append(["spring",pos])

func hurt(from: Vector2, events: Array, terrain: Terrain, source:="foe") -> void:
	if invul > 0 or twirl:
		return
	idle = 0
	if shield > 0:
		shield = 0
		invul = 65
		events.append(["shield",center()])
		return
	last_contact=source
	hp -= 1
	planet=-1
	repel=19
	hits += 1
	pollen=0
	bud=-1
	pollination=14
	tumble=0
	gliding=false
	surge=0
	swing=-1
	released=23
	momentum=0.0
	charge=0
	queued=0
	dash=0
	spring=0
	boost=0
	recoil=0
	wall_coyote=0
	wall=0
	invul = 82
	hit_stun = 15
	climbing = false
	diving = false
	sliding = 1 if sliding and terrain.head_blocked(pos,HEIGHT) else 0
	ground = null
	if manta<0:vel = Vector2(170 if pos.x>from.x else -170, -344)
	events.append(["hurt",center()])
