class_name CampaignPilot
extends RefCounted

## Controller-only integration test. Route markers deliberately live outside runtime data.
## No teleportation, time skipping, direct damage, unlocks or bonus hearts.
var plan: Array
var idx := 0
var age := 0
var launch := -1
var twice := false
var second_tick := 26
var finishing := false
var last := {}
var horizontal := 0.0
var buttons := 0
var verbose := false
var error := ""
var h: Runner
var game: Tour
var variant := 0
var boss_timer := 0
var prev_life: int

func _init(g: Tour, list: Array, trace := false, option := 0) -> void:
	game = g
	h = game.hero
	plan = list
	verbose = trace
	variant = option
	prev_life = h.lives

func next() -> void:
	if verbose:
		print("%d ✓ %d  %s  %s  HP%d  %d*t %d*r" % [game.time,idx,plan[idx],h.pos,h.hp,game.stars,int(game.secret)])
	last = plan[idx]
	idx += 1
	age = 0
	launch = -1
	twice = false

func _aim(dx: float, brake := true) -> float:
	var drift := h.vel.x
	var decel := 1930.0
	if h.ground:
		decel = 710 if h.ground.kind=="ice" else 2550
		drift += h.ground.conveyor()
	var stop := drift*absf(drift)/(2*decel)
	if brake and absf(dx)<absf(stop)+2 and dx*drift>0:
		return -signf(drift)
	if absf(dx)>3:
		return signf(dx)
	return 0.0

func update() -> void:
	if game.state != Tour.State.PLAY or idx>=plan.size():
		return
	age += 1
	var target: Dictionary = plan[idx]
	var action: String = target.get("do","walk")
	var at := Route.point(target)
	var s: Platform
	if target.has("deck"):
		s = game.stage.all[int(target.deck)]
		at += s.rect.position-s.original.position
	var dx := at.x - h.pos.x
	var dy := at.y - h.pos.y
	var floor_ok: bool = h.ground and absf(dy) < 3.5
	if s and h.ground == s:
		floor_ok = true
	var close := absf(dx) < 24
	var ready := close and floor_ok
	if age > (6000 if action=="boss" else 430):
		error = "délai %s" % action
		return
	if verbose and (age%35 == 0 or h.hit_stun>10):
		print("  ",game.time," mark=",idx, " »", action, " ",h.pos, " v",h.vel," ∆",Vector2(dx,dy)," on ", h.ground.kind if h.ground else "-", " ",game.prompt," ",launch)
	horizontal = _aim(dx)
	buttons = Drive.FIRE if h.attack<=1 and not (game.control.held & Drive.FIRE) else 0
	match action:
		"end":
			horizontal = 1
		"boss":
			battle()
		"spring":
			horizontal = 1
			if not h.ground and h.vel.y < -800:
				next()
		"use":
			if launch >= 0 and game.t > launch:
				buttons &= ~Drive.USE
				next()
			elif (ready or (close and absf(dy)<38 and game.near >= 0)) and game.near >= 0:
				buttons |= Drive.USE
				launch = game.t
		"fire":
			if ready and launch == -1:
				launch = game.t
			if launch != -1:
				horizontal = 1.0 if h.face<0 else 0
				if game.t-launch>=38:
					next()
		"flag":
			if ready:
				next()
		"walk","drop","dive","drift":
			if action == "dive" and h.swimming:
				buttons |= Drive.DOWN
			if ready:
				next()
			elif action=="drift" and age>30 and dy < -8 and h.vel.y >= 0:
				buttons |= Drive.JUMP
			elif age > 70 and h.ground and dy < -65 and absf(dx)<120 and action!="drop":
				buttons |= Drive.JUMP
		"slide":
			horizontal = 1
			if launch < 0 and h.pos.x >= float(target.edge)-8:
				buttons |= Drive.DOWN
				launch = game.t
			if h.pos.x>=at.x-8:
				next()
		"pound":
			if ready and launch == -1 and not h.hit_stun:
				launch = game.t
			if launch >= 0:
				if game.t-launch < 13:
					buttons |= Drive.JUMP
				elif game.t-launch == 14:
					buttons |= Drive.DOWN
				if game.t-launch > 14 and h.ground:
					if h.pulse:
						next()
					else:
						launch = -1
		"climb":
			buttons |= Drive.UP
			if h.pos.y<=at.y:
				next()
		"updraft":
			if dy>=0:
				next()
		"swim":
			buttons |= Drive.UP
			if h.pos.y < at.y+48:
				buttons |= Drive.JUMP
			if h.pos.y<at.y and h.vel.y < 0:
				next()
		"leap":
			if ready and age > 2:
				next()
			else:
				leap(target,at,s)
	if idx < plan.size() and game.state == Tour.State.PLAY:
		game.step(horizontal,buttons)

func leap(mark: Dictionary, at: Vector2, deck: Platform) -> void:
	var dir := 1.0 if at.x > mark.edge else -1.0
	var edge := float(mark.edge)
	var dx := at.x - h.pos.x
	if launch < 0:
		var from := h.ground
		if from and from.kind in ["move","raft","sand","crumble","cloud","pulse"]:
			edge = from.rect.end.x-34
		var distance := (edge-h.pos.x)*dir
		horizontal = dir
		if distance <= 8 and (from or h.grace > 0) and h.hit_stun<=0:
			if deck and deck.kind=="pulse":
				var arrival := (deck.elapsed+80)%deck.period
				if (arrival<50 or arrival>deck.period*0.44) and from and from.kind != "pulse":
					horizontal = _aim(edge-22-h.pos.x)
					return
			launch = game.t
			var height: float = mark.sy-at.y
			twice = absf(dx)>252 or height>90 or absf(height)<3 or (deck!=null)
		elif not from and h.vel.y>0 and (distance<99 or age>100):
			launch = game.t
			twice = false
		elif age>300 and from and (absf(dx)<215 or absf(h.vel.x)<10):
			launch = game.t
			twice = true
	if launch >= 0:
		var elapsed := game.t - launch
		if elapsed==0:
			second_tick = 24 if mark.sy-at.y>102 else (34 if absf(at.x-mark.edge)>352 else 26)
			if h.fx.has("gravity"):
				second_tick = 38
		if elapsed < second_tick-2 or (twice and elapsed>=second_tick):
			buttons |= Drive.JUMP
		horizontal = _aim(dx)
		if elapsed > 38 and h.ground and not (absf(dx)<25 and absf(at.y-h.pos.y)<5):
			if h.ground.rect.has_point(at+Vector2(0,2)) or absf(at.y-h.pos.y)<3:
				return
			if h.ground.kind not in ["move","raft","sand"]:
				launch = -1

func battle() -> void:
	var b := game.boss
	if not b or b.dead:
		next()
		return
	if not b.active:
		horizontal = 1
		return
	if verbose and (b.stagger==19 or h.hit_stun==15 or b.transition==67 or b.timer==1):
		print("BOSS ", game.t," ", b.action," ", b.hp, " hp=",h.hp, " angle=",h.face, " pos ",h.pos)
	var distance := 588 if b.world in [8,9] else 372
	if b.world==6:
		distance=348
	if b.world==9:
		distance=468
	if b.world==7:distance=420
	if b.world==8:distance=462
	var target := b.anchor.x - (distance+variant*24)
	# Judge the lead from a visible position and the wind-up. Keep the
	# charge until a flash can actually reach the exposed seal.
	var steps:=h.center().distance_to(b.weak())/14.34
	var entry:=b.opening_tick()
	var winding:=b.action in ["stomp","pounce","cyclone","crater","vortex","dash","roller"]
	var release_at:float=entry+(6 if winding else 11-steps)
	var charged:=h.charge>=Runner.CHARGE_TICKS
	var attack_window:bool=not b.transition and b.timer>=release_at and b.timer<=b.duration()-steps+4 and b.stagger<=steps+1
	if charged:
		buttons=0 if attack_window else Drive.FIRE
	else:
		buttons=Drive.FIRE
	if verbose and buttons!=Drive.FIRE and charged:
		print("RELEASE ",game.t," ",b.timer," ",b.stagger," open=",b.open," ",b.action," face=",h.face," ",h.pos," -> ",b.weak())
	var danger := false
	for shot in game.shots:
		if shot.ally or shot.wait>14:
			continue
		var future := shot.pos+shot.vel*0.23
		if shot.area.y>220 and absf(shot.pos.x-h.pos.x)<shot.area.x*0.5+59:
			target=shot.pos.x+(98 if shot.pos.x<b.anchor.x-412 else -98)
		elif shot.area.x>500 or (future.distance_to(h.center()) < shot.radius+62 and future.y>h.pos.y-87):
			danger = true
	if absf(b.pos.x-h.pos.x)<169 and b.pos.y>h.pos.y-82:
		danger = true
	horizontal = _aim(target-h.pos.x)
	if absf(target-h.pos.x)<26 or h.attack==1 or (charged and attack_window):
		horizontal = 0.0 if h.face*(b.weak().x-h.pos.x) > 0 else signf(b.weak().x-h.pos.x)
	if danger and h.ground and not h.invul:
		boss_timer = 23
	if boss_timer > 0:
		buttons |= Drive.JUMP
		boss_timer -= 1
