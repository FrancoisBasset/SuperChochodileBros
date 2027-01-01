class_name Aviary
extends RefCounted

## Flight lanes use the same local origin as the simulation. The ray
## rests at either edge and is attached to the rider during a crossing.
static func draw(d:Diorama,g:Tour,f:Dictionary,index:int)->void:
	var h:=g.hero
	if f.type=="airway":
		if not Rect2(d.o,d.view).grow(281).intersects(Route.box(f)):return
		for right:bool in [false,true]:
			var p:=Zephyr.inlet(f,right)-d.o
			if p.x< -216 or p.x>d.view.x+216:continue
			d._piece("beacon",p.x,p.y-119,-75,Vector3.ONE,Diorama.METAL,Vector3(0,PI if right else 0.0,0))
		if h.manta==index:
			skate(d,h.pos-d.o,h.face,h.vel.y,h.twirl)
		else:
			var end:bool=h.pos.x>f.x+f.w*.5
			var inlet:=Zephyr.inlet(f,end)
			var follow:=1.0-smoothstep(0,218,absf(inlet.x-h.pos.x))
			var dock:=inlet-d.o+Vector2(-126 if end else 126,-99+10*sin(d.time*3.1))
			if dock.x> -315 and dock.x<d.view.x+302:
				# The ray swoops under the rider as they approach the edge,
				# including when they jump onto its back from above.
				var target:=Vector2(inlet.x,clampf(h.pos.y,f.y+Zephyr.PAD,inlet.y-Zephyr.SADDLE))-d.o
				dock=dock.lerp(target,follow)
				skate(d,dock,-1 if end else 1,lerpf(sin(d.time*3)*94,h.vel.y,follow),0)
		return
	var box:=Fields.bounds(f,g.t)
	var p:=box.get_center()-d.o
	if p.x< -92 or p.x>d.view.x+92 or absf(p.y-d.view.y*.5)>1533:return
	for side:int in [-1,1]:
		var y:=p.y+side*box.size.y*.5
		var amount:=Vector3(.89*box.size.x/54,1,1)
		var rot:=Vector3(-Diorama.ANGLE,0,PI if side>0 else 0.0)
		var n:=ceili(((d.view.y-y if side>0 else y)+58.0)/235.0)
		for i in n:
			var mid:=y+side*(52+235*i)
			if mid< -320 or mid>d.view.y+284:continue
			d._piece("cornice",p.x,mid,51,amount,Diorama.METAL,rot)
		d._piece("plume_tip",p.x,y,103,amount,Diorama.METAL,rot)
	if g.switches.has("flight#%d"%index):return
	var angle:float=.15*sin(d.time*4)
	d._piece("shuttle",p.x,p.y,118,Vector3.ONE,Diorama.LOOT,Vector3(-Diorama.ANGLE,angle,0))

static func skate(d:Diorama,p:Vector2,face:float,vy:float,roll:int)->void:
	var angle:=-vy*.000576
	var phase:=d.time*10.5
	var yaw:=0.39 if face>0 else PI-.39
	var tilt:=0.11*cos(phase*.5)
	var twist:=TAU*(1-float(roll)/Zephyr.ROLL) if roll else 0.0
	var pose:=Basis(Vector3.UP,yaw)*Basis(Vector3.BACK,angle)*Basis(Vector3.RIGHT,tilt+twist)
	var pivot:=d.project(p.x,p.y+29,326)
	var base:=Transform3D(pose,pivot)
	var skin:=d.spawn(d.common.meshes.skate,Diorama.BEAST)
	skin.transform=base
	var tail:=d.spawn(d.common.meshes.tassel,Diorama.BEAST)
	tail.transform=base*Transform3D(Basis(Vector3.BACK,0.17*sin(phase*.66)+.14),Vector3(-49,-6,0))
	for side:int in [-1,1]:
		var f:=d.spawn(d.common.meshes.pinions,Diorama.BEAST)
		var flutter:=sin(phase)*.47+.062+clampf(-vy*.00061,-.3,.24)
		var wing:=Basis(Vector3.RIGHT,-side*flutter).scaled_local(Vector3(1,1,side))
		f.transform=base*Transform3D(wing,Vector3(-11,-1,side*27))
