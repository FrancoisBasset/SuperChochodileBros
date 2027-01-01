class_name Foam
extends RefCounted

## One spring per landing. The badge can expire in flight without taking
## the spring away. A new charge moves an unused one to the new aim point.
const DURATION:=209
const RADIUS:=65.0
const LEAP:=1136.0
const PLUNGE:=1320.0
const AHEAD:=243.0

var ttl:=0
var spot:=Vector2.ZERO
var spent:=false
var takeoff:=Vector2.ZERO
var airborne:=1000

func ready(h:Runner)->bool:
	return h.suds>0 and not spent and not h.swimming and h.planet<0 and h.manta<0 and h.bud<0 and h.swing<0 and h.rail<0

func aim(h:Runner,floor_set:Terrain)->Vector2:
	# Keep the preview in place when jump and release land on neighboring
	# samples. Controller, keyboard and multitouch share this grace period.
	var base:=h.pos if h.ground or airborne>8 else takeoff
	var y:=base.y-47 if h.ground or airborne<=8 else h.pos.y+clampf(51.0+h.vel.y*.28,-20.0,210.0)
	var x:=clampf(base.x+h.face*AHEAD,floor_set.left+RADIUS,floor_set.right-RADIUS)
	for wall:Platform in floor_set.surfaces((h.pos.x+x)*.5):
		if not wall.solid or not wall.enabled or wall.rect.end.y<=y-49 or wall.rect.position.y>y:continue
		if h.face>0 and wall.rect.position.x>=h.pos.x:
			x=minf(x,wall.rect.position.x-RADIUS)
		if h.face<0 and wall.rect.end.x<=h.pos.x:
			x=maxf(x,wall.rect.end.x+RADIUS)
	return Vector2(x,y)

func tick(h:Runner,prior:Vector2,events:Array)->void:
	if ttl:ttl-=1
	if h.ground:
		airborne=0
		takeoff=h.pos
		spent=false
		return
	airborne=mini(airborne+1,60)
	if not ttl or h.vel.y<0 or h.hit_stun or h.swimming or h.climbing or h.dash or h.planet>=0 or h.bud>=0 or h.swing>=0 or h.manta>=0 or h.rail>=0:
		return
	if prior.y>spot.y+.1 or h.pos.y<spot.y or absf(h.pos.x-spot.x)>RADIUS+Runner.HALF*.67:
		return
	h.pos.y=spot.y
	var heavy:=h.diving
	h.bounce(PLUNGE if heavy else LEAP)
	h.spin=22
	h.buffer=0
	events.append(["foam",spot,heavy])
	ttl=0
	spent=true

func blow(h:Runner,floor_set:Terrain,events:Array)->void:
	if not ready(h):return
	var to:=aim(h,floor_set)
	if (to.x-h.pos.x)*h.face<41 or floor_set.head_blocked(to,Runner.HEIGHT):return
	spot=to
	ttl=DURATION
	events.append(["blow",spot])
