class_name Runner
extends RefCounted

const HALF := 17.0
const HEIGHT := 57.0
const GRAVITY := 1860.0
const STEP := 1.0/60
const RUN_SPEED := 375.0
const WALK_SPEED := 195.0
const JUMP_SPEED := 730.0
const AIR_SPEED := 695.0
const MAX_HP := 4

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
var climbing := false
var swimming := false
var attack := 0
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

func height() -> float:
	return 29.0 if sliding > 0 else HEIGHT

func body() -> Rect2:
	return Rect2(pos-Vector2(HALF,height()),Vector2(HALF*2,height()))

func center() -> Vector2:
	return pos-Vector2(0,height()*0.5)

func spawn(where: Vector2, terrain: Terrain) -> void:
	pos = where
	vel = Vector2.ZERO
	ground = terrain.on_surface(where)
	ignore = null
	jumping = 0
	grace = 6
	sliding = 0
	diving = false
	climbing = false
	swimming = false
	fx = {}
	carrying = ""
	idle = 0
	jumping_age = 0
	dive_age = 0
	attack = 0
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

func tick(t: int, pad: Drive, floor_set: Terrain, env: Dictionary, events: Array) -> void:
	clock = t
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
	# Check the actual position after the last slide step, including both
	# shoulders. It is still possible to enter the tunnel on that last step.
	if sliding > 0:
		if sliding <= 2 and floor_set.head_blocked(pos,HEIGHT):
			sliding = 2
		else:
			sliding -= 1
	var ax := pad.axis if hit_stun <= 0 else 0.0
	if absf(ax) > 0.13 and not sliding:
		if face != signf(ax):
			run_ticks = 0
		face = signf(ax)
		run_ticks += 1
		idle = 0
	else:
		run_ticks = 0
		idle += 1
	if pad.pressed & Drive.JUMP:
		buffer = 8
	var down := bool(pad.held & Drive.DOWN)
	var up := bool(pad.held & Drive.UP)
	swimming = env.has("water")
	if not env.has("vine") or hit_stun > 0 or (on_floor and down):
		climbing = false
	elif (up or down) and not diving and not sliding and not (pad.held & Drive.JUMP):
		climbing = true
	if climbing:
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
		if (pad.pressed & Drive.DOWN) and hit_stun <= 0 and not swimming:
			if on_floor and sliding <= 0:
				if absf(ax) < 0.1 and ground.kind == "ledge" and pad.held & Drive.JUMP:
					ignore = ground
					ground = null
					grace = 0
					buffer = 0
					vel.y = 120
				else:
					sliding = 26
					vel.x = face*480.0
					events.append(["slide",pos])
			elif not on_floor and not diving:
				diving = true
				dive_age = 0
				vel.y = 760
				vel.x *= 0.36
				events.append(["dive",pos])
		if buffer > 0 and not diving and hit_stun <= 0 and not floor_set.head_blocked(pos,HEIGHT):
			if swimming:
				_launch(518.0,1,events)
			elif on_floor or grace > 0:
				_launch(JUMP_SPEED,1,events)
			elif jumping < 2:
				_launch(AIR_SPEED,2,events)
		if diving:
			dive_age += 1
			vel.x = move_toward(vel.x,ax*105,20)
			vel.y = 980
		else:
			if not sliding and hit_stun <= 0:
				var speed := RUN_SPEED if run_ticks > 9 else WALK_SPEED
				if haste > 0:
					speed *= 1.24
				if swimming:
					speed = 278.0
				if env.has("frost"):
					speed *= 0.76
				var accel := 2550.0 if ground else 1940.0
				if ground and ground.kind == "ice":
					accel = 710.0 if ax else 300.0
				vel.x = move_toward(vel.x, ax*speed, accel*STEP)
			elif sliding > 0 and not hit_stun:
				vel.x = face * 445.0
			if pad.released & Drive.JUMP and vel.y < -280 and jumping_age < 19:
				vel.y *= 0.56
			var gravity := 0.31 if swimming else float(env.get("gravity",1.0))
			vel.y = minf(vel.y + GRAVITY*gravity*STEP, 182.0 if swimming else 970.0)
			if swimming and down:
				vel.y = 265
			if swimming and up and vel.y > -300:
				vel.y = move_toward(vel.y,-300,65)
			if env.has("wind"):
				vel.y = move_toward(vel.y,env.wind, 78)
				jumping = 1
	var belt := ground.conveyor() if ground else 0.0
	belt += float(env.get("flow",0))
	floor_set.move(self, STEP, belt, events)
	if pad.held & Drive.FIRE and attack == 0 and hit_stun == 0 and not diving:
		attack = 14 if haste > 0 else 20
		idle = 0
		events.append(["fire",center() + Vector2(face*19,-3), face])

func forward_time() -> void:
	invul = maxi(0,invul-1)
	hit_stun = maxi(0,hit_stun-1)
	attack = maxi(0,attack-1)
	buffer = maxi(0,buffer-1)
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
	ground = null
	grace = 0
	diving = false
	jumping = 1
	jumping_age = 25
	vel.y = -force

func land(s: Platform, events: Array) -> void:
	if diving:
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

func hurt(from: Vector2, events: Array, terrain: Terrain) -> void:
	if invul > 0:
		return
	if shield > 0:
		shield = 0
		invul = 65
		events.append(["shield",center()])
		return
	hp -= 1
	invul = 103
	hit_stun = 15
	climbing = false
	diving = false
	sliding = 1 if sliding and terrain.head_blocked(pos,HEIGHT) else 0
	ground = null
	vel = Vector2(170 if pos.x>from.x else -170, -344)
	events.append(["hurt",center()])
