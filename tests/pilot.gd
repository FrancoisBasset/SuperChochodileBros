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
		decel = 710 if h.ground.kind in ["ice","floe"] else 2550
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
		"foam":
			buttons=0
			if ready:
				next()
			elif launch<0:
				var offset:float=target.edge-h.pos.x
				horizontal=_aim(offset)
				if absf(offset)<32 and absf(h.vel.x)<80 and h.ground:
					if h.face!=target.dir:horizontal=target.dir
					else:horizontal=0.0
					if h.charge==Runner.CHARGE_TICKS and h.face==target.dir and not h.sliding:
						launch=game.t
					else:buttons=Drive.FIRE
				else:buttons=Drive.FIRE
			elif not twice:
				var elapsed:=game.t-launch
				if game.foam.spent:
					twice=true
					second_tick=game.t+int(target.get("second",31))
				elif not game.foam.ttl and elapsed>6:
					error="rebond manqué"
				else:
					horizontal=_aim(game.foam.spot.x-h.pos.x)
					if elapsed<28:buttons=Drive.JUMP
					elif target.get("dive",false) and elapsed==37:buttons=Drive.DOWN
			elif target.get("boost",false) and game.t>=second_tick:buttons=Drive.JUMP
		"excavate":
			buttons=0
			if ready and not h.sliding:
				next()
			elif launch<0:
				if absf(dx)<15 and h.ground and not h.sliding:
					launch=game.t
			elif game.t-launch<9:buttons=Drive.JUMP
			elif game.t-launch==10:buttons=Drive.DOWN
			elif not h.diving and h.ground and dy>35:launch=-1
		"ignite":
			buttons=0
			var flame:Dictionary=game.data.fields[int(target.field)]
			var phase:=Fields.phase(flame,game.t+int((target.dist+dx)/10.8))
			if ready and phase>.12 and phase<.44 and h.face>0:
				next()
			elif close and h.face<0:horizontal=1
		"bore":
			buttons=0
			if ready and not h.sliding:
				next()
			elif launch<0:
				horizontal=1
				if h.pos.x>=target.edge and h.ground and not h.hit_stun and h.face>0:
					launch=game.t
					buttons=Drive.USE
			elif dx>47 and h.pos.x<target.get("brake",at.x-47):
				horizontal=1
				buttons=Drive.USE
			elif h.sliding:horizontal=-1
		"cruise":
			buttons=0
			horizontal=1
			if dx< -21:
				next()
			elif h.manta>=0:
				horizontal=0
				var arch:Dictionary=game.data.fields[int(target.aperture)]
				var horizon:=clampi(int(dx/maxf(1,h.vel.x)*60),0,59)
				var goal:=Fields.bounds(arch,game.t+horizon).get_center()
				var inertia:=h.vel.y*absf(h.vel.y)/(60.0*Zephyr.ACCEL*2)
				var error_y:=goal.y-h.center().y-inertia
				if error_y<0:buttons|=Drive.JUMP
				elif error_y>74:buttons|=Drive.DOWN
				if target.get("roll",false) and dx>36 and dx<95 and not h.glide_cool:buttons|=Drive.USE
				if target.get("fire",false) and h.attack<=1 and not (game.control.held & Drive.FIRE):buttons|=Drive.FIRE
		"garden":
			var bloom:=game.stage.all[int(target.bud)]
			buttons=0
			if bloom.enabled and bloom.heat>target.get("need",77):
				next()
			else:
				if h.face<0:horizontal=1
				elif dx<7:horizontal=0
				if bloom.phase or target.get("charged",false):
					if h.charge<Runner.CHARGE_TICKS or h.face<0:buttons=Drive.FIRE
				elif not (game.control.held & Drive.FIRE):buttons=Drive.FIRE
		"light":
			buttons=0
			if game.switches.has(target.channel):next()
			elif h.face<0:horizontal=1
			elif not (game.control.held & Drive.FIRE):buttons=Drive.FIRE
		"pearl":
			buttons=0
			if game.switches.has(target.get("channel","")) or (target.get("limit",false) and close and absf(dy)<27):
				next()
			else:
				if dy< -19:buttons=Drive.UP
				if dy>21:buttons=Drive.DOWN
				if absf(dy)>116 and absf(dx)<197:horizontal=_aim(dx*0.04)
		"challenge":
			var foe:=game.enemies[int(target.actor)]
			buttons=0
			if foe.dead:next()
			elif absf(dx)<58 and h.ground:
				var side:=signf(foe.pos.x-h.pos.x)
				if h.face!=side:horizontal=side
				elif absf(dx)<40:horizontal=0.0
				if h.face!=side or (foe.braced and h.charge<Runner.CHARGE_TICKS):
					buttons=Drive.FIRE
				elif not foe.braced and h.attack<=1 and not (game.control.held & Drive.FIRE):
					buttons=Drive.FIRE
			elif foe.braced:buttons=Drive.FIRE
		"duel":
			buttons=0
			var guards:=game.sanctuary.wardens
			var foe:Critter
			for i in int(target.count):
				if not guards[i].dead:
					foe=guards[i]
					break
			if not foe:
				next()
			else:
				var side:=signf(foe.pos.x-h.pos.x)
				if h.face!=side:horizontal=side
				elif absf(dx)<35:horizontal=0
				if h.face!=side or h.charge<Runner.CHARGE_TICKS:buttons=Drive.FIRE
				elif foe.kind in ["hop","orbit","hound"]:
					var dy_enemy:=h.pos.y-foe.pos.y
					if dy_enemy>54 and age%73<59:buttons=Drive.FIRE
		"petals":
			buttons=0
			var index:=int(target.get("lotus",-1))
			if h.bud==index and index>=0 or (index==-1 and ready):
				next()
			elif h.bud>=0:
				var f:Dictionary=game.data.fields[h.bud]
				var v:=Fields.petals(f,game.t+1)
				if h.bloom_time>=4 and v.x>90:
					var fire:=false
					if index>=0:
						var outlet:Dictionary=game.data.fields[index]
						for j in range(13,Runner.FLIGHT+1):
							var dest:=Fields.bounds(outlet,game.t+j+2).get_center()
							var src:=Fields.bounds(f,game.t+1).get_center()
							if Fields.arc(src,v,j).distance_to(dest)<outlet.w*0.27:
								fire=true
								break
					elif absf(rad_to_deg(v.angle())-target.angle)<1.9:fire=true
					if fire:buttons=Drive.JUMP
			elif h.pollen:horizontal=signf(dx)
			elif target.get("second",-1)>0 and h.jumping==1 and h.jumping_age>25 and dx>=target.second and h.vel.y>0:
				buttons=Drive.JUMP
		"bowl":
			var roller:Critter=game.enemies[int(target.ball)]
			var lob:bool=target.lob
			buttons=0
			if (target.link and game.switches.has(target.link)) or (not target.link and roller.rolling):
				next()
			elif roller.rolling or roller.returning:
				horizontal=_aim(dx)
			elif launch<0:
				if absf(dx)<14 and h.ground:
					horizontal=0
					if absf(h.vel.x)<54:launch=game.t
			elif launch>=0:
				if h.face<0:horizontal=1
				elif absf(dx)<15:horizontal=0
				if lob and h.charge<Runner.CHARGE_TICKS:
					buttons=Drive.FIRE
				else:
					var window:=true
					if target.link:
						var obj:Dictionary=game.data.items[int(target.ring)]
						var delay:=int((roller.pos.x-h.pos.x-48)/(14.3 if lob else 7.42)+(obj.x-roller.pos.x)/13.12)
						var future:=Route.bullseye(obj,game.t+delay)
						var cross:=h.pos.y-25-(111 if lob else 0)
						window=absf(cross-future.y)<23
					if window:
						launch=-1
						if not lob:buttons=Drive.DOWN
					elif lob:buttons=Drive.FIRE
		"carom":
			buttons=Drive.FIRE if target.has("pad") else 0
			var delta:=game.t-launch
			if launch<0:
				if not h.ground or h.pos.x>=target.get("edge",0)-7:
					launch=game.t
					delta=0
				else:horizontal=1
			if launch>=0:
				if not target.get("short",false) and (not target.has("again") or delta<22 or delta>=target.again):
					buttons|=Drive.JUMP
				if target.has("pad"):
					var bud:Critter=game.enemies[int(target.pad)]
					var drift:=bud.pos.x-h.pos.x
					if bud.hit>=19:next()
					elif drift>29:horizontal=1.0
					else:
						horizontal=_aim(drift+11)
						if target.get("dive",false) and bud.chill and not h.ground:buttons|=Drive.DOWN
				elif ready:next()
		"drumbeat":
			buttons=0
			if target.has("pad"):
				var pad:Critter=game.enemies[int(target.pad)]
				if pad.hit>=16:
					next()
					buttons=Drive.JUMP
				elif not h.ground or h.pos.x>=target.edge-7:
					buttons=Drive.JUMP
					var drift:=pad.pos.x-h.pos.x
					if drift>29:
						horizontal=1
					else:
						horizontal=_aim(drift+12)
				else:horizontal=1
			elif ready:next()
			else:buttons=Drive.JUMP
		"planet":
			buttons=0
			var start=int(target.get("from",-1))
			var aim=int(target.get("to",-1))
			if ready or (h.planet>=0 and h.planet==aim):
				next()
			elif h.planet>=0 and h.planet==start:
				if launch<0:launch=game.t
				horizontal=1
				if h.angle>2.65:twice=true
				if (twice or target.get("short",false)) and h.angle>=target.get("turn",0.48) and h.angle<1.09:
					buttons=Drive.JUMP
					launch=game.t
			elif launch<0:
				if h.ground and h.pos.x>=target.get("edge",0)-9:launch=game.t
			if launch>=0 and h.planet<0:
				var ticks:=game.t-launch
				if ticks<23 or ticks>=target.get("again",26):buttons=Drive.JUMP
				if ticks==target.get("dash",-1):buttons|=Drive.USE
		"fly":
			buttons=0
			horizontal=1
			if h.ground:
				if h.pos.x>target.edge-9:buttons=Drive.JUMP
			else:
				var diff:=dy-h.vel.y*absf(h.vel.y)/2280.0
				if diff<-7:buttons=Drive.JUMP
				if diff>7 and h.fx.has("space"):buttons=Drive.DOWN
			if dx<4:next()
		"launch":
			buttons=0
			if ready:
				next()
			elif h.ground and h.ground.kind=="basalt":
				horizontal=_aim(h.ground.rect.get_center().x-h.pos.x)
				launch=-1
			elif launch<0:
				if h.vel.y< -820:launch=game.t
			elif game.t-launch>=target.get("again",44):
				buttons=Drive.JUMP
				if game.t-launch==target.get("dash",-1):buttons|=Drive.USE
		"rail":
			buttons=0
			if ready:
				next()
			elif h.rail>=0:
				launch=game.t
				var high:=false
				for point in target.changes:
					if h.pos.x-target.edge>=point:high=not high
				if h.high_line!=high:buttons=Drive.JUMP
			elif launch>=0:
				if game.t-launch>=38 and dx>117:buttons=Drive.JUMP
		"press":
			buttons=0
			if ready:next()
			elif launch<0:
				var wait:=float(target.edge)
				horizontal=_aim(wait-h.pos.x)
				var piston:Dictionary=game.data.fields[int(target.field)]
				var phase:=Fields.phase(piston,game.t)
				if absf(wait-h.pos.x)<15 and (phase>0.853 or phase<0.064):
					launch=game.t
			elif game.t-launch==6 and target.get("slide",false):
				buttons=Drive.DOWN
		"clutch":
			buttons=0
			if launch<0:
				if ready:
					horizontal=0.0
					if not h.hit_stun and absf(h.vel.x)<30:launch=game.t
			else:
				var ticks:=game.t-launch
				if ticks<10:buttons=Drive.JUMP
				elif ticks==11:buttons=Drive.DOWN
				elif h.spring:next()
				elif ticks>42:launch=-1
		"clear":
			buttons=0
			if launch<0:
				if ready and not h.hit_stun:
					if h.face<0:horizontal=1
					else:launch=game.t
			else:
				horizontal=0.0 if h.face>0 else 1.0
				if game.t-launch<=36:buttons=Drive.FIRE
				elif game.t-launch>=57:next()
		"box":
			buttons=0
			if launch<0 and close and absf(h.vel.x)<40 and h.ground:launch=game.t
			if launch>=0:
				if game.t-launch<16:buttons=Drive.JUMP
				elif h.ground:next()
		"transfer":
			buttons=0
			if h.ground and h.ground.kind=="wheel" and absf(h.ground.original.position.x-s.original.position.x)<2.0:
				next()
			elif launch<0:
				if h.ground:
					var v:=h.ground.rect.get_center()
					horizontal=_aim(v.x-h.pos.x)
					if v.x>h.ground.original.get_center().x+44 and v.y<h.ground.original.position.y-23:
						launch=game.t
			if launch>=0:
				var elapsed:=game.t-launch
				var nx:=s.original.get_center().x
				horizontal=_aim(nx-109-h.pos.x)
				if elapsed<24 or elapsed>=26:buttons=Drive.JUMP
		"wheel":
			buttons=0
			if h.ground and h.ground.kind=="wheel" and absf(h.ground.original.position.x-s.original.position.x)<2.0:
				next()
			elif launch<0:
				var edge:float=target.edge
				var sample:=TAU*posmod(s.elapsed+64,s.period)/s.period*s.direction
				if absf(edge-h.pos.x)<26 and cos(sample)<-0.8 and absf(sin(sample))<0.44:
					launch=game.t
				elif h.pos.x<edge-32:horizontal=1
				else:horizontal=_aim(edge-h.pos.x)
			if launch>=0:
				var elapsed:=game.t-launch
				var aimed:=TAU*posmod(s.elapsed+maxi(0,68-elapsed),s.period)/s.period*s.direction
				var tx:=s.original.get_center().x+s.motion.x*cos(aimed)
				horizontal=_aim(tx-h.pos.x)
				if elapsed<23 or elapsed>=26:buttons=Drive.JUMP
		"soar":
			buttons=0
			if ready:
				next()
			elif launch<0:
				if h.pos.x>=target.edge-14:launch=game.t
				horizontal=1
			if launch>=0:
				var count:=game.t-launch
				var next_press:int=target.get("again",43)
				if count<next_press-2 or count>=next_press:buttons=Drive.JUMP
				if count==target.get("dash",-1):buttons|=Drive.USE
				if count>=target.get("fold",214):buttons=0
		"jet":
			buttons=Drive.DOWN
			horizontal=1
			if dx<195 and not h.surge_time:
				buttons=Drive.USE
			if dx<21:
				next()
		"bubble":
			buttons=0
			if h.pos.y<at.y and h.vel.y<0:
				next()
			elif absf(dx)<42:horizontal=0.0
		"drill":
			buttons=0
			if ready:
				next()
			elif launch<0:
				if h.ground and absf(dx)<15 and absf(h.vel.x)<22:launch=game.t
			else:
				var ticks:=game.t-launch
				if ticks<10:buttons=Drive.JUMP
				elif ticks==11:buttons=Drive.DOWN
				elif ticks>23 and h.ground and h.pos.y<at.y:launch=-1
		"grip":
			buttons=0
			var vine:Dictionary=game.data.fields[int(target.vine)]
			if h.swing>=0:
				next()
			elif launch<0:
				var when:=Fields.phase(vine,game.t+68)
				if absf(target.edge-h.pos.x)<26 and when>=0.709 and when<0.809:
					launch=game.t
				else:horizontal=_aim(target.edge-h.pos.x)
			if launch>=0:
				var elapsed:=game.t-launch
				var grip:=Fields.swing_end(vine,game.t+maxi(68-elapsed,0))
				horizontal=_aim(grip.x-h.pos.x)
				if elapsed<23 or elapsed>=26:buttons=Drive.JUMP
		"sling":
			buttons=0
			if ready:
				next()
			elif launch<0:
				if h.swing>=0:
					horizontal=1
					var vine:Dictionary=game.data.fields[h.swing]
					var phase:=Fields.phase(vine,game.t)
					if phase>=0.10 and phase<0.18:launch=game.t
			if launch>=0:
				var t:=game.t-launch
				if t<23 or t>=31:buttons=Drive.JUMP
				if t==target.get("dash",-1):buttons|=Drive.USE
		"kick":
			buttons=0
			if ready:
				next()
			elif h.ground:
				horizontal=_aim(dx) if absf(dy)<5 else 1.0
				if dy < -20 and not (game.control.held & Drive.JUMP):buttons=Drive.JUMP
			else:
				if h.pos.y<at.y-6 and h.vel.x>=0 and not h.wall:
					horizontal=_aim(dx)
				elif h.wall_coyote>0 and h.wall and h.vel.y>-253:
					if not (game.control.held & Drive.JUMP):
						horizontal=-h.wall
						buttons=Drive.JUMP
				elif h.wall_coyote>0:
					horizontal=h.wall
					if h.vel.y < -285:buttons=Drive.JUMP
				else:
					horizontal=signf(h.vel.x) if absf(h.vel.x)>70 else h.face
					if h.vel.y<-280:buttons=Drive.JUMP
		"ride":
			if h.ground and h.ground==s:
				horizontal=_aim(dx)
				if s.kind=="cart" and s.trigger>=0 and game.t-s.trigger>=s.period-7:next()
				if s.kind=="lift" and s.elapsed>=s.period*0.39 and s.elapsed<=s.period*0.57:next()
			else:horizontal=_aim(dx)
		"azure":
			buttons=0
			if game.in_room():
				horizontal=0.0
				next()
			elif absf(dx)<40 and absf(dy)<50 and not h.warp:
				buttons=Drive.USE
		"trench":
			buttons=0
			if s==h.ground:
				next()
			elif dy< -6:
				if not h.swimming:horizontal=1
				elif h.vel.y> -91:buttons=Drive.UP|Drive.JUMP
				elif dy< -110:buttons=Drive.UP
			elif absf(dx)<97:buttons=Drive.DOWN
			elif dy>75 and absf(dx)>150:buttons=Drive.DOWN
		"emerge":
			buttons=0
			if ready:next()
			elif h.swimming:
				horizontal=1
				buttons=Drive.UP
				if h.vel.y> -94:buttons|=Drive.JUMP
			elif not h.ground and h.vel.y> -94 and dy<0:buttons=Drive.JUMP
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
			elif action=="drift" and age>14 and dy < -8 and (h.vel.y >= 0 or launch>=0):
				launch=game.t
				buttons |= Drive.JUMP
			elif age > 70 and h.ground and dy < -65 and absf(dx)<120 and action!="drop":
				buttons |= Drive.JUMP
		"counterweight":
			buttons=0
			if s==h.ground and game.switches.has(s.link):next()
		"tumble":
			horizontal=1
			buttons=0
			if launch<0 and h.ground and h.ground.rise and h.pos.x>=target.edge:
				buttons=Drive.DOWN
				launch=game.t
			if h.pos.x>=at.x:next()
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
		"sprint":
			buttons=0
			horizontal=1
			if (s and h.ground==s) or (not s and floor_ok and absf(dx)<49):
				next()
			elif launch<0:
				if h.pos.x>=target.edge-5 and (h.ground or h.grace):
					launch=game.t
					second_tick=int(target.second)
					var airtime:float=23.05+sqrt(maxf(0,531.3+3.87*dy))
					twice=second_tick>=0 or dx>airtime*Runner.RUN_SPEED/60.0+25 or dy< -127
					if second_tick<0 and twice:second_tick=27
					buttons=Drive.JUMP
			else:
				var ticks:=game.t-launch
				if ticks<23 or (twice and ticks>=second_tick):buttons=Drive.JUMP
				if ticks==target.get("dash",-100) and dx>174:buttons|=Drive.USE
				var distance:=410 if twice else 272
				var deficit:float=at.x-target.edge-distance
				if dx<93 and (dx<h.vel.x*h.vel.x/3800+26 or (deficit<0 and h.vel.y<200)):
					horizontal=_aim(dx)
				if h.ground and ticks>8:
					if h.pos.x<target.edge:launch=-1
					if h.pos.x>at.x+131:error="arrivée au-delà du pont"
		"leap":
			if ready and age > 2:
				next()
			else:
				leap(target,at,s)
				if target.has("dash") and launch>=0:
					if game.t-launch==target.dash:buttons|=Drive.USE
					if target.has("again") and game.t-launch==target.again:buttons|=Drive.USE
				if target.has("tempo") and launch>=0:
					buttons=0
					var tick:=game.t-launch
					for j in target.tempo:
						if tick>=j[0] and tick<j[1]:
							buttons|=int(j[2])
				if target.get("na",false):buttons&=~Drive.FIRE
	if idx < plan.size() and game.state == Tour.State.PLAY:
		game.step(horizontal,buttons)

func leap(mark: Dictionary, at: Vector2, deck: Platform) -> void:
	var dir := 1.0 if at.x > mark.edge else -1.0
	var edge := float(mark.edge)
	var dx := at.x - h.pos.x
	if launch < 0:
		var from := h.ground
		if from and from.kind=="wheel" and not mark.get("turn",false):
			var center:=from.rect.get_center().x
			var pivot:=from.original.get_center().x
			var height:=from.rect.position.y-at.y
			if center<pivot+float(mark.get("approach",0.33))*from.motion.x or height>47 or absf(h.pos.x-center)>from.rect.size.x*0.48:
				horizontal=_aim(center-h.pos.x)
				return
			edge=from.rect.end.x-51
		if from and from.kind in ["move","raft","sand","crumble","cloud","pulse","cart","lift","recoil","floe"]:
			edge = from.rect.end.x-34
		var distance := (edge-h.pos.x)*dir
		horizontal = dir
		if distance <= 8 and (from or h.grace > 0) and h.hit_stun<=0:
			if deck and deck.kind=="lift" and not from==deck:
				var arrival:=posmod(deck.elapsed+79,deck.period)
				if arrival>0.145*deck.period and arrival<0.91*deck.period:
					horizontal=_aim(edge-4-h.pos.x)
					return
			if deck and deck.kind=="pulse":
				var arrival := (deck.elapsed+80)%deck.period
				if (arrival<50 or arrival>deck.period*0.44) and from and from.kind != "pulse":
					horizontal = _aim(edge-22-h.pos.x)
					return
			launch = game.t
			var height: float = mark.sy-at.y
			twice = absf(dx)>252 or height>90 or absf(height)<3 or (deck!=null)
		elif not from and h.invul>53 and not h.jumping and h.vel.y>0 and game.stage.floor_y(h.pos)<h.pos.y+48:
			horizontal=0.0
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
			if mark.has("second"):
				second_tick=int(mark.second)
				twice=second_tick>=0
		if elapsed < (second_tick-2 if second_tick>=0 else 23) or (twice and elapsed>=second_tick):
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
	if b.aligning():
		align_stars(b.sky)
		return
	if b.locked():
		boss_timer=0
		ritual(b,b.ward)
		return
	if verbose and (b.stagger==19 or h.hit_stun==15 or b.transition==67 or b.timer==1):
		print("BOSS ", game.t," ", b.action," ", b.hp, " hp=",h.hp, " angle=",h.face, " pos ",h.pos)
	var distance:int=[372,372,372,372,372,372,444,420,558,501][b.world]
	if b.world==9 and not game.fresh:distance=717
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

func align_stars(sky:Constellation)->void:
	buttons=0
	if sky.finale:
		horizontal=_aim(sky.origin.x-311-h.pos.x)
		return
	var pin:=sky.point()
	var dx:=pin.x-h.pos.x
	var rise:=h.pos.y-pin.y
	var dist:=absf(dx)
	var held:=bool(game.control.held&Drive.JUMP)
	horizontal=_aim(dx)
	if verbose and (sky.beat%24==0 or sky.chime==29):
		print("SKY ",sky.count," ",sky.beat," ",h.pos-sky.origin," -> ",pin-sky.origin," v",h.vel," hold ",held," hp",h.hp," jump ",h.jumping)
	if sky.beat<Constellation.DELAY-10:
		if sky.part>0:
			var spot:=sky.position(Constellation.ORDER[sky.count])
			horizontal=_aim(spot.x+58-h.pos.x)
		return
	if h.hit_stun:return
	if h.ground:
		if not held and dist<366:
			buttons=Drive.JUMP
	elif held and h.vel.y< -131:buttons=Drive.JUMP
	elif h.jumping<2 and not held and h.vel.y> -137 and (rise> -39 or dist>155):buttons=Drive.JUMP
	elif h.vel.y>0 and h.pos.y<pin.y-10 and dist<32 and sky.beat>Constellation.DELAY+9:
		buttons=Drive.DOWN

func ritual(b:Guardian,w:Ritual)->void:
	var dx:=w.at.x-h.pos.x
	var range_x:=absf(dx)
	var rise:=b.floor_y-h.pos.y
	var dist_y:=h.center().y-w.at.y
	var aim:=signf(dx) if dx else 1.0
	var high:=h.ground and rise>77
	var jump_held:=bool(game.control.held&Drive.JUMP)
	var fire_held:=bool(game.control.held&Drive.FIRE)
	var can_use:=not (game.control.held&Drive.USE)
	horizontal=_aim(dx)
	buttons=0
	if verbose and (w.beat==1 or w.beat%24==0):
		print("WARD ",w.kind," #",w.index," ",w.beat," hp",h.hp," ",h.pos-b.anchor," ->",w.at-b.anchor," dist ",Vector2(dx,dist_y)," v",h.vel," rest ",h.ground!=null," slide ",h.sliding," surge ",h.surge)
	match w.kind:
		"cap":
			if h.ground and range_x<131 and not jump_held and not h.sliding:
				buttons=Drive.JUMP
			elif h.vel.y< -122 and jump_held and not h.sliding:buttons=Drive.JUMP
			elif h.pos.y>w.at.y-22 and not h.ground and h.jumping<2 and h.vel.y> -138 and h.vel.y<170 and not jump_held:buttons=Drive.JUMP
		"slab","fuse":
			if high:
				horizontal=1 if h.pos.x<b.anchor.x-438 else -1
				if h.ground.kind=="ledge":buttons=Drive.DOWN|Drive.JUMP
			elif h.ground and range_x<64 and not jump_held and not h.sliding:
				buttons=Drive.JUMP
			elif not h.ground and range_x<44 and not (game.control.held&Drive.DOWN) and rise>=36:
				buttons=Drive.DOWN
			elif jump_held and h.vel.y < -250:buttons=Drive.JUMP
		"gear":
			if high:horizontal=1 if h.pos.x<b.anchor.x-438 else -1
			elif h.ground and not h.sliding and can_use and range_x<=195:
				horizontal=aim
				buttons=Drive.USE
		"bud","lens","cage":
			var from_left:=w.at.x>b.anchor.x-420
			var back:=w.at.x+(-208 if from_left else 212)
			horizontal=_aim(back-h.pos.x)
			if high and w.kind!="bud":
				horizontal=-1 if h.pos.x>b.anchor.x-443 else 1
			if w.kind=="bud":
				if h.ground and range_x<360 and dist_y>55 and not jump_held:buttons|=Drive.JUMP
				elif h.vel.y< -20 and jump_held:buttons|=Drive.JUMP
				elif not h.ground and h.jumping<2 and dist_y>51 and not jump_held and h.vel.y>0:buttons|=Drive.JUMP
			var aligned:=absf(dist_y)<(46 if w.kind=="bud" else 61)
			if aligned and range_x<464:
				horizontal=aim if h.face!=aim else 0
				if w.kind=="cage":
					if h.charge<Runner.CHARGE_TICKS:buttons|=Drive.FIRE
				elif not fire_held:buttons|=Drive.FIRE
			elif w.kind=="cage":buttons|=Drive.FIRE
			if w.kind=="cage" and range_x<65:horizontal=_aim(back-h.pos.x)
		"wind":
			var back:=w.at.x+(-153 if w.at.x>b.anchor.x-465 else 153)
			if h.ground and range_x>220:
				horizontal=_aim(back-h.pos.x)
			elif range_x<233:
				if absf(dist_y)<44 and h.dashes and not h.ground and can_use:
					horizontal=aim
					buttons=Drive.USE
				elif not h.dash:
					horizontal=_aim(back-h.pos.x)
					if dist_y>65:
						if h.ground and not jump_held:buttons=Drive.JUMP
						elif h.vel.y< -10 and jump_held:buttons=Drive.JUMP
						elif h.jumping<2 and not jump_held and h.vel.y>=0:buttons=Drive.JUMP
					elif high:horizontal=-1 if h.pos.x>b.anchor.x-409 else 1
			else:horizontal=aim
		"pearl":
			horizontal=aim
			if h.swimming:
				if dist_y< -31:buttons|=Drive.DOWN
				if can_use and not h.surge_time and range_x<=213:buttons|=Drive.USE
		"return":
			var dest:=b.anchor.x-502
			horizontal=_aim(dest-h.pos.x)
			if range_x<161:horizontal=-1
			for s in game.shots:
				if s.kind=="meteorite" and not s.ally and s.pos.x>h.pos.x:
					var pixels:=s.pos.x-h.pos.x
					if h.ground and pixels<194 and pixels>132 and not jump_held:
						buttons=Drive.JUMP
					elif not h.ground and pixels<194 and pixels>34 and can_use and h.dashes:
						horizontal=1
						buttons=Drive.USE
