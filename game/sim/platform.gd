class_name Platform
extends RefCounted

var id: int
var kind: String
var original: Rect2
var rect: Rect2
var delta := Vector2.ZERO
var motion := Vector2.ZERO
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

func _init(data: Dictionary, index: int) -> void:
	id = index
	kind = data.type
	original = Route.box(data)
	rect = original
	solid = kind in ["gate","stone","ceiling","crate","glass","crust","melt"]
	motion = Vector2(data.get("dx",0),data.get("dy",0))
	period = int(data.get("period",210))
	phase = int(data.get("phase",0))
	link = data.get("link","")
	speed = float(data.get("speed",135))
	dynamic = kind in ["move","raft","gate","bridge","sand","crumble","pulse","cloud"]

func tick(t: int, switches: Dictionary) -> void:
	elapsed = (t + phase) % period
	var prev := rect.position
	if broken:
		enabled = false
		return
	match kind:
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
			enabled = (kind == "bridge") == on
		"sand","crumble","cloud":
			if trigger >= 0:
				var age := t - trigger
				var limit := 75 if kind == "sand" else (51 if kind == "cloud" else 38)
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

func touch(t: int) -> void:
	if trigger < 0 and kind in ["sand","crumble","cloud"]:
		trigger = t

func smash() -> void:
	broken = true
	enabled = false

func conveyor() -> float:
	return speed if kind == "belt" else 0.0
