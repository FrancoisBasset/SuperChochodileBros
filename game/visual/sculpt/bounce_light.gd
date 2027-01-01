class_name BounceLight
extends RefCounted

## In an orthographic scene each walkable strip has an exact ground plane.
## Project shadows onto that strip (also while it moves) and reject any
## samples at another altitude. This avoids a second render of the whole set.
const CASTERS:=8
const FIRES:=4
const EMBER:=Vector3(1.0,0.44,0.09)
const FROST:=Vector3(0.13,0.78,1.0)
var shadows:=PackedVector4Array()
var lamps:=PackedVector4Array()
var n:=0
var count:=0
var origin:=Vector2.ZERO
var volume:=Rect2()
var stage:Terrain
var coming_from:=0.0
var light:=Vector3.ZERO
var side:=0.0
var strength:=0.0
var center:=Vector2.ZERO

func _init()->void:
	shadows.resize(CASTERS)
	lamps.resize(FIRES)

func cast(p:Vector2,radius:float,weight:float=1.0,base:=INF)->void:
	if n>=CASTERS or not volume.has_point(p):return
	var support:=stage.floor_y(p-Vector2(0,5)) if is_inf(base) else base
	var h:=support-p.y
	if h>282 or h< -18:return
	var x:=p.x-origin.x-coming_from*(0.5*radius+h*0.35)
	var opacity:=weight*(1.0-smoothstep(0,305,h)*0.84)
	shadows[n]=Vector4(x,support-origin.y,1.0/(radius+h*.052),opacity)
	n+=1

func point(p:Vector2,radius:float,power:float)->void:
	if not volume.has_point(p) or count>=FIRES:return
	var b:=p-origin
	lamps[count]=Vector4(b.x,b.y,1.0/radius,power)
	count+=1
	var delta:=p-center
	var amount:=absf(power)*(1.0-smoothstep(4,radius,delta.length()))
	if amount>strength:
		strength=amount
		side=clampf(delta.x/36.0,-1.0,1.0)
		light=(FROST if power<0 else EMBER)*amount

func exposure(g:Tour,d:Diorama,sky:Skylight,source:Vector2,power:float,hero:Ember)->void:
	var h:=g.hero
	var t:=d.time
	n=0
	count=0
	origin=d.o
	volume=Rect2(d.o,d.view).grow(196.0)
	stage=g.stage
	coming_from=sky.sun.x
	strength=0.0
	side=0.0
	light=Vector3.ZERO
	center=h.center()
	if not d.sparse:
		if h.planet<0 and h.manta<0:
			cast(h.pos,51.0 if h.tumble else 60.0,1.14)
		if d.arena and g.boss.active and not g.boss.dead:
			cast(g.boss.pos,164.0,1.0,g.boss.floor_y)
		for foe:Critter in g.enemies:
			if n==CASTERS:break
			if not foe.dead:cast(foe.pos,48.0)
		if not d.interior:
			# Only tall plantings project far enough to shade the playing plane.
			for deco in d.adornments:
				if n==CASTERS:break
				if deco[5]!=Diorama.FOLIAGE or not str(deco[2]).begins_with("grove"):continue
				cast(Vector2(deco[0],deco[1]),202*deco[3],0.51,deco[1])
		if h.charge>3:
			var charged:=minf(1.0,h.charge/float(Runner.CHARGE_TICKS))
			point(center+Vector2(h.face*32,-13),196,charged*(.79+.1*sin(t*27))*(-1.0 if h.rime else 1.0))
		for s:Shot in g.shots:
			if count==FIRES:break
			if s.wait or s.dead or not s.ally:continue
			point(s.pos,201.0 if s.power>1 else 135.0,(-1.0 if s.cold else 1.0)*(.74+.09*cos(s.age*0.78)))
		if count<FIRES:point(source+origin,184.0,power*(-1.0 if h.rime and power>.6 else 1.0))
		for s:Shot in g.shots:
			if count==FIRES:break
			if s.wait or s.dead or s.ally or s.area!=Vector2.ZERO:continue
			point(s.pos,146.0,-.36 if g.world in [3,5] else .36)
	if hero:
		hero.varnish.set_shader_parameter("bounce",Vector4(light.x,light.y,light.z,side))
	# Lower detail devices keep the sky colours and the footprint in Ink.
	for type:int in [Diorama.SOIL,Diorama.METAL,Diorama.HERBS,Diorama.FOLIAGE,Diorama.BEAST]:
		var mat:=d.paint[type]
		mat.set_shader_parameter("outdoors",not d.sparse)
		if d.sparse:continue
		mat.set_shader_parameter("phase",t)
		mat.set_shader_parameter("half_view",d.view*.5)
		mat.set_shader_parameter("corner",d.o)
		mat.set_shader_parameter("lamp_count",count)
		if count:mat.set_shader_parameter("beacons",lamps)
		if type==Diorama.SOIL or type==Diorama.METAL:
			mat.set_shader_parameter("shadow_count",n)
			if n:mat.set_shader_parameter("occluders",shadows)
		elif type==Diorama.HERBS:
			var sway:=h.vel.x*0.00155 if h.ground else 0.0
			mat.set_shader_parameter("visitor",Vector3(h.pos.x,h.pos.y,sway))
