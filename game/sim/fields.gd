class_name Fields
extends RefCounted

## Rendering and collision use the same shapes and timeline, including the warning phase.
const TIMED := ["jet","laser","storm","geyser","steam","meteor"]
const HARM := ["spikes","lava","jet","saw","laser","storm","geyser","thorn","steam","meteor","chain","spark","tide","press"]

static func phase(f: Dictionary, t: int) -> float:
	var p := int(f.get("period",180))
	return float((t+int(f.get("phase",0)))%p)/p

static func active(f: Dictionary, t: int) -> bool:
	return f.type not in TIMED or phase(f,t) >= 0.62

static func warning(f: Dictionary, t: int) -> bool:
	return f.type in TIMED and phase(f,t) >= 0.44 and phase(f,t)<0.62

## One clock and one point of attachment for vines, impacts and drawing.
static func pivot(f:Dictionary)->Vector2:
	return Vector2(f.x+f.w*0.5,f.y)

static func swing_end(f:Dictionary,t:int)->Vector2:
	var angle:float=deg_to_rad(clampf(f.get("travel",46.0),2.0,82.0))*sin(phase(f,t)*TAU)
	return pivot(f)+Vector2(sin(angle),cos(angle))*f.h

static func bounds(f: Dictionary, t: int) -> Rect2:
	var r := Route.box(f)
	if f.type=="press":
		var cycle:=phase(f,t)
		r.size.y*=0.21+0.79*(smoothstep(0.52,0.59,cycle)-smoothstep(0.76,1.0,cycle))
		return r
	if f.type=="lagoon":
		var h:float=minf(absf(f.get("dy",69)),r.size.y*0.68)*sin(phase(f,t)*TAU)
		r.position.y+=h
		r.size.y-=h
		return r
	if f.type=="swing":
		return Rect2(pivot(f),Vector2.ZERO).expand(swing_end(f,t)).grow(50)
	if f.type=="chain":
		return r.grow(f.get("travel",114))
	if f.has("dx") or f.has("dy"):
		r.position += Vector2(f.get("dx",0),f.get("dy",0))*sin(phase(f,t)*TAU)
	if f.type == "meteor":
		r.position.y += clampf((phase(f,t)-0.62)/0.38,0,1)*f.get("travel",400)
	return r

static func arm(f:Dictionary,t:int)->Vector2:
	var angle:=phase(f,t)*TAU
	if f.get("speed",1)<0:angle=-angle
	return Vector2.from_angle(angle)*f.get("travel",114)

## The trajectory guides, opening angle and simulation use the same
## ballistic impulse. Positive angles point downward in canvas space.
static func petals(f:Dictionary,t:int)->Vector2:
	var turn:=sin(TAU*phase(f,t))*clampf(f.get("travel",46.0),0,130)
	var heading:=deg_to_rad(f.get("a",-27.0)+turn)
	return Vector2.from_angle(heading)*clampf(f.get("speed",972.0),480,1200)

static func arc(origin:Vector2,v:Vector2,n:int)->Vector2:
	return origin+v*(n*Runner.STEP)+Vector2(0,0.5*Runner.PETAL_GRAVITY*Runner.STEP*Runner.STEP*n*(n+1))

static func environment(stage: Terrain, data: Dictionary, player: Runner, t: int, switches: Dictionary) -> Dictionary:
	var env := {}
	for index in stage.fields(player.pos.x):
		var f: Dictionary = data.fields[index]
		if f.type=="hunt":continue
		if f.type=="airway":
			var enter:bool=player.pos.x>=f.x and player.pos.x<=f.x+f.w
			if player.manta==index or (player.manta<0 and enter and player.pos.y>=f.y-150 and player.pos.y<=f.y+f.h+58):
				env.airway=f
				env.flight=index
			continue
		if f.type=="lotus":
			var bloom:=bounds(f,t)
			if player.bud==index or (player.bud<0 and player.center().distance_to(bloom.get_center())<bloom.size.x*0.52):
				env.flower=bloom.get_center()
				env.bud=index
				env.petal=petals(f,t)
			continue
		if switches.has(f.get("link","")):
			continue
		if f.type=="planet":
			var planet:=Route.box(f)
			var radius:=planet.size.x*0.5
			if player.planet==index or (player.planet<0 and planet.get_center().distance_to(player.center())<=radius+47):
				env.planet=index
				env.orbit_center=planet.get_center()
				env.radius=radius
				env.tempo=clampf(f.get("speed",354.0),210,555)
			continue
		if f.type=="rail":
			if player.rail==index or (player.rail<0 and absf(player.pos.x-f.x)<43 and absf(player.pos.y-f.y-f.h)<96):
				env.rail=index
				env.track=f
			continue
		if f.type=="swing":
			var tip:=swing_end(f,t)
			if player.swing==index or (player.swing<0 and tip.distance_to(player.pos-Vector2(0,48))<69.0):
				env.grip=index
				env.end=tip+Vector2(0,48)
				env.speed=(tip-swing_end(f,t-1))*60.0
				env.angle=(tip-pivot(f)).angle()-PI/2
			continue
		var b := bounds(f,t)
		if not b.intersects(player.body()):
			continue
		match f.type:
			"vine":
				env.vine = b.get_center().x
			"water","current","lagoon":
				if b.has_point(player.center()):
					env.water = true
					if not env.has("cross"):
						env.flow=f.get("force",0)
			"bubbles":
				if b.has_point(player.center()):
					env.bubbles=-absf(float(f.get("force",550)))
			"cross":
				if b.has_point(player.center()):
					env.cross=true
					env.flow=f.get("force",-362)
			"vent":
				var wave:=cos(phase(f,t)*TAU)
				if wave>=0:
					env.wind=-float(f.get("force",482))*(0.6+0.4*wave)
				else:
					env.flow=float(f.get("speed",56))*(-wave)
			"nebula":
				env.space=true
				env.gravity=0.17
			"gravity":
				env.gravity = f.get("force",0.48)
			"wind","well":
				if f.get("a",0) == 1:
					env.flow = f.get("force",120)
				else:
					env.wind = f.get("force",-400)
			"frost":
				env.frost = true
			"mist","veil":
				env.veil = true
	return env

static func hurt(stage: Terrain, data: Dictionary, player: Runner, t: int, switches: Dictionary, events: Array) -> void:
	var body := player.body().grow(-2.0)
	for index in stage.fields(player.pos.x):
		var f: Dictionary = data.fields[index]
		if f.type not in HARM or switches.has(f.get("link","")) or not active(f,t):
			continue
		var b := bounds(f,t).grow(-2.0)
		if not b.intersects(body):
			continue
		if f.type=="spark" and player.dash:continue
		if f.type=="chain":
			var origin:=b.get_center()
			var end:=origin+arm(f,t)
			var radius:float=f.w*0.5
			var contact:=Geometry2D.get_closest_points_between_segments(origin,end,Vector2(body.get_center().x,body.position.y+9),Vector2(body.get_center().x,body.end.y-9))
			if contact[0].distance_to(contact[1])<radius+10:
				player.hurt(contact[0],events,stage,f.type)
			continue
		if f.type in ["saw","meteor"]:
			if b.get_center().distance_to(body.get_center()) > b.size.x*0.46+17:
				continue
		player.hurt(b.get_center(), events, stage,f.type)

## The boulder centre follows the ramp before dropping into a final pit.
static func stone(f:Dictionary,age:int)->Vector2:
	var windup:float=maxf(f.get("travel",29),18)
	var vx:float=clampf(f.get("speed",414),120,723)
	var distance:=maxf(0.0,age-windup)*vx*Runner.STEP
	var rise:float=f.get("dy",0.0)*clampf(distance/maxf(1,f.w),0,1)
	var fall:=clampf(age/windup,0,1)
	if distance>f.w:rise+=0.012*(distance-f.w)*(distance-f.w)
	return Route.point(f)+Vector2(distance-f.h*0.5,rise+f.h*0.5-280*(1-fall*fall))


static func frost_tip(f:Dictionary,age:int)->Rect2:
	var rect:=Route.box(f)
	if age<0:return rect
	var warning:=maxi(12,int(f.get("period",24)))
	var descent:=maxi(0,age-warning)
	if age<=warning:
		rect.position.x+=2.6*sin(age*1.63)
	else:rect.position.y+=minf(0.417*descent*descent,f.get("dy",248))
	return rect
