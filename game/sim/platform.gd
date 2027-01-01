class_name Platform
extends RefCounted

var id: int
var kind: String
var original: Rect2
var rect: Rect2
var delta := Vector2.ZERO
var motion := Vector2.ZERO
var rise:=0.0
var period: int
var phase: int
var link: String
var speed: float
var solid := false
var enabled := true
var broken := false
var trigger := -1
var warning := 0.0
var dynamic := false
var elapsed := 0
var used:=false
var bump:=0
var direction:=1.0
var unlocked:=-100
var heat:=0
var unfurl:=0.0

func _init(data: Dictionary, index: int) -> void:
	id = index
	kind = data.type
	original = Route.box(data)
	rect = original
	solid = kind in ["gate","stone","ceiling","crate","glass","crust","melt","wall","amber","cache","shale"]
	motion = Vector2(data.get("dx",0),data.get("dy",0))
	direction = -1.0 if data.get("speed",1)<0 else 1.0
	if kind=="slope":
		rise=float(data.get("dy",0))
		motion=Vector2.ZERO
	period = int(data.get("period",210))
	phase = int(data.get("phase",0))
	link = data.get("link","")
	speed = float(data.get("speed",135))
	dynamic = kind in ["move","raft","gate","bridge","sand","crumble","pulse","cloud","wheel","lift","recoil","cart","prism","floe","basalt","sunbud"]
	if kind=="sunbud":enabled=false

func top(x:float)->float:
	if not rise:return rect.position.y
	return rect.position.y+rise*clampf((x-rect.position.x)/rect.size.x,0.0,1.0)

func grade()->float:
	return rise/rect.size.x

func tick(t: int, switches: Dictionary) -> void:
	elapsed = (t + phase) % period
	var prev := rect.position
	if broken:
		enabled = false
		return
	match kind:
		"sunbud":
			heat=maxi(0,heat-1)
			unfurl=move_toward(unfurl,1.0 if heat>0 else 0.0,.13)
			enabled=heat>0 and unfurl>.64
			warning=1.0-smoothstep(0,clampf(period*.33,21,48),heat) if enabled else 0.0
		"prism":
			enabled=switches.has(link)==bool(phase%2)
		"wheel":
			var angle:=TAU*elapsed/period*direction
			rect.position=original.position+Vector2(cos(angle)*motion.x,sin(angle)*motion.y)
		"recoil":
			if trigger>=0:
				var age:=t-trigger
				var distance:=clampf(age/52.0,0,1.0)
				rect.position=original.position+motion*distance
				warning=clampf(age/83.0,0,1)
				enabled=age<83
				if age>=161:
					rect=original
					enabled=true
					trigger=-1
					warning=0
		"cart":
			if trigger>=0:
				var age:=t-trigger
				if age>=period+134:
					rect=original
					trigger=-1
					warning=0
					enabled=true
				else:
					var f:=clampf((age-22.0)/period,0.0,1.0)
					rect.position=original.position+motion*f
					warning=maxf(0,(age-22-period)/55.0)
					enabled=age<period+77
		"lift":
			var f:=float(elapsed)/period
			var u:=smoothstep(0.13,0.39,f)-smoothstep(0.62,0.94,f)
			rect.position=original.position+motion*u
		"move","raft":
			rect.position = original.position + motion * sin(TAU * elapsed / period)
		"pulse":
			var f := float(elapsed) / period
			enabled = f < 0.72
			warning = clampf((f - 0.5) * 5,0,1)
		"gate","bridge":
			var on := true
			for channel in link.split("+"):
				on = on and switches.has(channel)
			if kind=="gate" and enabled and on:unlocked=t
			enabled = (kind == "bridge") == on
		"basalt":
			if trigger>=0:
				var age:=t-trigger
				var limit:=clampi(period,14,100)
				warning=clampf(float(age)/limit,0,1.0)
				if age>=limit+84:
					trigger=-1
					warning=0
					enabled=true
				else:enabled=age<limit
		"sand","crumble","cloud","floe":
			if trigger >= 0:
				var age := t - trigger
				var limit := 75 if kind == "sand" else (51 if kind == "cloud" else 38)
				if kind=="floe":limit=clampi(period,14,100)
				if kind == "sand":
					rect.position.y = original.position.y + minf(age * 0.78, 60)
				warning = clampf(float(age)/limit,0,1)
				enabled = age < limit
				if age >= limit + 112:
					trigger = -1
					enabled = true
					warning = 0
					rect = original
	delta = rect.position - prev

func bud()->Vector2:
	return rect.position+Vector2(rect.size.x*.5,19)

## Opening does not reset while the player stands on the petals. Feed
## the plant again during its orange warning, or double the time with
## a charged shot. Lavender buds only open when the flame is charged.
func kindle(flame:Shot,t:int,events:Array)->void:
	if heat>0 and warning<=0:return
	if phase==1 and flame.power<=1:
		if trigger<0 or t-trigger>60:
			events.append(["resist",bud()])
			trigger=t
		flame.dead=true
		return
	if not used:events.append(["bloom",bud()])
	else:events.append(["feed",bud()])
	used=true
	heat=period*(2 if flame.power>1 else 1)
	trigger=t
	warning=0.0
	flame.dead=true

func touch(t: int) -> void:
	if trigger < 0 and kind in ["sand","crumble","cloud","recoil","cart","floe","basalt"]:
		trigger = t

func smash() -> void:
	broken = true
	enabled = false

func conveyor() -> float:
	return speed if kind == "belt" else 0.0
