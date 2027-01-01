extends RefCounted

## Each bay is anchored to the level, so the first post enters from the
## edge before the light changes. A passing creature uses a slower plane.
const SCALE:=.78
const PITCH:=648.0
const SIZE:=[.58,.53,.42,.64,.56,.52,.71,.63,.54,.42]
const SPEED:=[32.,146.,68.,112.,79.,161.,39.,119.,174.,34.]

static func draw(d:Diorama,sky:Skylight,top:float)->void:
	var width:=d.view.x
	var center:=width*.41
	var scroll:=d.o.x+center
	for zone:Dictionary in sky.zones:
		var left:float=zone.x-scroll
		if left>width*1.61+320:break
		if left+zone.w< -width*1.35-311:continue
		if zone.style=="vault":
			_bays(d,center+left*SCALE,zone.w,top)
		elif sky.passage==zone and sky.weight>0:
			_open(d,sky,top)

static func _bays(d:Diorama,left:float,w:float,top:float)->void:
	var n:=maxi(1,roundi(w*SCALE/PITCH))
	var pitch:=w*SCALE/n
	var height:=d.view.y*.127+(top-d.view.y*.71)*1.01
	var first:=maxi(0,floori((0-left-175)/pitch))
	var last:=mini(n,ceili((d.view.x-left+175)/pitch))
	var angle:=Vector3(-Diorama.ANGLE,0,0)
	var mat:=Diorama.ARCHITECTURE
	for i in range(first,last):
		var x:=left+pitch*(i+.5)
		var z:=-618-6*(i%2)
		if d.world==0:d._piece("lining",x,height,z-131,Vector3(pitch/PITCH,1,1),Diorama.MIDDLE,angle)
		d._piece("bays",x,height,z,Vector3(pitch/PITCH,1,1),mat,angle)
		if d.sparse and i%2==0:continue
		var m:=d.seed_id*1.41+73.19*i
		var s:=.74+.23*sin(m)
		var lean:=.16*sin(d.time*1.95+m)
		var p:=x+cos(m*.905)*pitch*.214
		var spin:=.46*sin(d.time*1.3+m) if d.world in [1,3,5,9] else 0.
		var part:=d.spawn(d.zone.meshes.pendant,mat)
		var basis:=Basis(Vector3.RIGHT,-Diorama.ANGLE)*Basis(Vector3.BACK,lean)*Basis(Vector3.UP,spin)
		part.transform=Transform3D(basis.scaled_local(Vector3.ONE*s),d.project(p,height-11,z+158))

static func _open(d:Diorama,sky:Skylight,top:float)->void:
	var w:=d.world
	var m:=d.seed_id*38.71+float(sky.passage.x)*.76
	var speed:float=SPEED[w]
	var t:=d.time
	var span:=d.view.x+443
	var left:=fposmod(speed*t-d.o.x*.337+m,span)-223
	var y:=d.view.y*.286+(top-d.view.y*.71)*.73
	y+=sin(m+1.3)*58
	var bob:=.63+.29*sin(m)
	var turn:=sin(t*bob+m)
	var tilt:=.048*cos(t*bob+m)
	var yaw:=sin(t*.72)*.23
	var scale:Vector3=Vector3.ONE*SIZE[w]*sqrt(sky.weight)
	match w:
		1,3,8:
			turn=sin(t*3.1+m)
			tilt=.12*cos(t*3.1+m)
			scale.y*=.921+.16*sin(t*9.3)
		4,6:
			turn*=1.62
			yaw=.22*cos(t*.81)
			tilt*=2.6
		7:
			turn=0
			yaw=0
			tilt*=.29
			var h:float=y-151*SIZE[w]
			y=h+151*scale.y
			d._piece("cord",d.view.x*.5,h,-948,Vector3(.58*sky.weight,d.view.x/100,.58*sky.weight),Diorama.MIDDLE,Vector3(0,0,PI/2))
		9:
			yaw=t*.67
			tilt=.19
	y+=turn*34
	var basis:=Basis(Vector3.RIGHT,-Diorama.ANGLE)*Basis(Vector3.BACK,tilt)*Basis(Vector3.UP,yaw)
	var part:=d.spawn(d.zone.meshes.voyager,Diorama.MIDDLE)
	part.transform=Transform3D(basis.scaled_local(scale),d.project(left,y,-893))
