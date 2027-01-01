class_name CameraRig
extends RefCounted

var position := Vector2.ZERO
var offset := Vector2.ZERO
var base := 0.0
var ahead := 0.0
var snap := true
var size := Vector2.ZERO
var lock_height := false
var chase:=0.0

func follow(g: Tour,screen: Vector2,dt: float,shake: float) -> void:
	var p:=g.hero.pos
	var h:=g.hero
	var cut:=snap or g.camera_cut or screen!=size
	var arena:=g.boss and g.boss.active and not g.boss.dead
	var center := screen.y*0.67
	if h.swing>=0 or h.climbing or h.swimming or h.fx.has("wind"):
		center = screen.y*0.56
	if cut or h.ground or h.swing>=0 or h.climbing or h.swimming or h.fx.has("wind"):
		base=p.y
	else:
		var under:=g.stage.floor_y(p)
		if under!=INF and under<base+300 and under>base-240 and not h.diving:
			base = lerpf(base,under,0.044)
		base=clampf(base,p.y-167,p.y+screen.y*0.31)
	if h.manta>=0:
		var air:Dictionary=h.fx.airway
		var mid:float=air.y+air.h*.5
		base=lerpf(mid,p.y,clampf(1.0-screen.y/(air.h+326),.21,.56))
		center=screen.y*.56
	elif h.bud>=0:
		base=p.y
		center=screen.y*0.53
	elif h.planet>=0:
		base=h.fx.orbit_center.y
		center=screen.y*0.49
	elif h.fx.has("space"):
		base=p.y
		center=screen.y*0.55
	elif h.rail>=0:
		var track:Dictionary=h.fx.track
		base=track.y+track.h*0.5
		center=screen.y*0.58
	elif h.vel.y>470 and not h.ground:
		base=maxf(base,p.y-36)
	ahead = lerpf(ahead,clampf(h.vel.x*0.15,-61,89),1-exp(-4.3*dt))
	var lead:=0.61 if h.manta>=0 and h.face<0 else 0.39
	var pursuit:=0.0
	for hunt:Pursuit in g.hunts:
		if hunt.t and hunt.off<34:pursuit=1.0-smoothstep(0,34,hunt.off)
	chase=lerpf(chase,pursuit,1.0-exp(-5.3*dt)) if not cut else pursuit
	lead=lerpf(lead,.513,chase)
	var desired := Vector2(p.x-screen.x*lead+ahead*(1-chase),base-center)
	# Leave the launch bank in view and keep the hero clear of both thumb
	# clusters. The landscape behind the starting edge has no collision.
	desired.x=maxf(-screen.x*0.25,desired.x)
	if arena:
		desired.x=g.boss.anchor.x-319-screen.x*0.5
		desired.y=g.boss.floor_y-screen.y*0.739
	if cut:
		position=desired
	else:
		position.x=lerpf(position.x,desired.x,1-exp(-dt*(6.6 if arena else 8.7)))
		position.y=lerpf(position.y,desired.y,1-exp(-dt*(7.6 if arena else 6.3)))
		position.y=clampf(position.y,p.y-screen.y*0.84,p.y-screen.y*0.19)
	offset=position
	if shake > 0.1:
		offset += Vector2(sin(g.t*4.34),cos(g.t*1.72))*shake
	size=screen
	snap=false
