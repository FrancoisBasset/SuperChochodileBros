class_name Shot
extends RefCounted

## Hazards, telegraphs and bolts share a lifetime. A delayed rectangle never hits while charging.
var pos: Vector2
var prev: Vector2
var vel: Vector2
var kind: String
var radius: float
var time: int
var wait: int
var age := 0
var gravity := 0.0
var area := Vector2.ZERO
var ally := false
var power:=1
var cold:=false
var fruit:=-1
var dead := false
var spin := 0.0
var floor_y := INF
var rebounds := 0
var homing := 0.0
var accel := Vector2.ZERO
var tint := 0
var mirror := -1
var ritual_mirror:=false

func _init(type: String, p: Vector2, v: Vector2, r := 13.0, life := 210, delay := 0) -> void:
	pos = p
	prev = p
	vel = v
	radius = r
	kind = type
	time = life
	wait = delay
	ally = kind == "fire"

func update(target: Vector2) -> void:
	prev = pos
	if wait > 0:
		wait -= 1
		return
	age += 1
	if age > time:
		dead = true
		return
	if homing > 0 and age < 75:
		vel = vel.normalized().lerp(pos.direction_to(target),homing).normalized()*vel.length()
	if spin:
		vel = vel.rotated(spin)
	vel += (Vector2(0, gravity)+accel)*Runner.STEP
	pos += vel * Runner.STEP
	if pos.y+radius >= floor_y and vel.y > 0:
		if rebounds > 0:
			rebounds -= 1
			pos.y = floor_y-radius
			vel.y = -absf(vel.y)*0.81
		else:
			dead = true

func hits(rect: Rect2) -> bool:
	if dead or wait > 0:
		return false
	if area != Vector2.ZERO:
		return Rect2(pos-area*0.5,area).intersects(rect)
	return Geometry2D.get_closest_point_to_segment(rect.get_center(),prev,pos).distance_to(rect.get_center()) <= radius + minf(rect.size.x,rect.size.y)*0.45 or rect.grow(radius*0.86).has_point(pos)
