class_name Zephyr
extends RefCounted

## Flight lanes are open in both directions. The pilot has an automatic
## cruising speed, a brake on the stick and a short defensive barrel roll.
const ROLL:=17
const RECOVERY:=114
const ASCENT:=349.0
const FALL:=252.0
const DIVE:=452.0
const ACCEL:=26.0
const PAD:=51.0
const WINDOW:=273.0
const SADDLE:=57.0

static func inlet(field:Dictionary,right:bool)->Vector2:
	return Vector2(field.x+(field.w if right else 0),field.y+field.get("b" if right else "a",field.h*.5))

static func tick(rider:Runner,pad:Drive,terrain:Terrain,env:Dictionary,events:Array)->bool:
	rider.glide_cool=maxi(rider.glide_cool-1,0)
	rider.twirl=maxi(rider.twirl-1,0)
	if not env.has("airway") or rider.swimming:
		rider.manta=-1
		rider.twirl=0
		return false
	var f:Dictionary=env.airway
	var x0:=float(f.x)
	var x1:float=x0+f.w
	var vmax:=float(f.get("speed",430))
	if rider.manta<0:
		if rider.climbing or rider.swing>=0 or rider.planet>=0:return false
		rider.manta=env.flight
		rider._reset_motion()
		rider.feather=false
		rider.gliding=false
		rider.grace=0
		rider.dashes=1
		rider.ground=null
		rider.hit_stun=0
		rider.glide_cool=0
		rider.momentum=0
		rider.vel=Vector2(vmax*0.68 if rider.pos.x<x0+f.w*.5 else -vmax*0.57,-148)
		events.append(["takeoff",rider.pos])
	rider.ground=null
	rider.jumping=1
	rider.buffer=0
	if not rider.glide_cool and not rider.hit_stun and pad.pressed & Drive.USE:
		rider.twirl=ROLL
		rider.glide_cool=RECOVERY
		events.append(["twirl",rider.center()])
	var climb:=bool(pad.held & (Drive.JUMP|Drive.UP))
	var target:float=-ASCENT if climb else (DIVE if pad.held & Drive.DOWN else FALL)
	var speed:=vmax
	if pad.axis<-.1:speed=vmax*(1.0+1.83*pad.axis)
	elif pad.axis>.1:speed=vmax*(1.0+.26*pad.axis)
	rider.vel.x=move_toward(rider.vel.x,speed,43.0)
	rider.vel.y=move_toward(rider.vel.y,target,ACCEL)
	if absf(rider.vel.x)>45:rider.face=signf(rider.vel.x)
	var next:=rider.pos+rider.vel*Runner.STEP
	var lo:float=f.y+PAD
	var hi:float=f.y+f.h-PAD
	if next.y<lo or next.y>hi:rider.vel.y=0
	# Skim the piers, including when diving at the edge or turning back
	# while the ends of the lane are still underfoot.
	var dock:=next.x>(x0+x1)*.5
	var shore:=maxf(0,x1-next.x if dock else next.x-x0)
	if shore<WINDOW:
		var bank:=inlet(f,dock).y-SADDLE
		hi=lerpf(bank,hi,smoothstep(141,WINDOW,shore))
		if next.y>hi:rider.vel.y=minf(0,rider.vel.y)
	next.y=clampf(next.y,lo,hi)
	# Automatically line up with the dock during the last wingbeat.
	var right:=rider.vel.x>0
	var distance:float=x1-next.x if right else next.x-x0
	if distance<WINDOW:
		var altitude:=inlet(f,right).y
		var goal:=altitude-95+22*pow(1-clampf(distance/WINDOW,0,1),2)
		next.y=lerpf(next.y,goal,.29*(1.0-smoothstep(0,WINDOW,distance)))
	if terrain.head_blocked(next,Runner.HEIGHT):
		rider.vel=Vector2(-rider.vel.x,0)
		return true
	rider.pos=next
	if distance<=0.0:
		rider.manta=-1
		rider.twirl=0
		rider.vel=Vector2(184 if right else -184,191)
		rider.jumping=1
		events.append(["perch",rider.pos])
	return true

static func check(index:int,at:Rect2,g:Tour)->void:
	var h:=g.hero
	if h.manta<0 or absf(h.pos.x-at.get_center().x)>at.size.x*.5+15:return
	# Collision follows the coloured tips. The fins are decorative.
	var d:=h.center().y-at.get_center().y
	var clear:=at.size.y*.5-29
	if absf(d)>clear:
		if not h.twirl:
			h.hurt(Vector2(at.get_center().x,at.position.y if d<0 else at.end.y),g.events,g.stage,"archway")
		return
	if absf(d)<minf(43,clear*.75) and not g.switches.has("flight#%d"%index) and not h.hit_stun and not h.twirl:
		g.switches["flight#%d"%index]=true
		g.events.append(["thread",at.get_center()])
