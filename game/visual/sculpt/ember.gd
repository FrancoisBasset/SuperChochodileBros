class_name Ember
extends SubViewport

## Chochodile, sculpted to the proportions, colours and silhouette of the
## supplied sheet. Each animated joint has its own mesh in the same rig.
## Orthographic camera keeps contact points stable, including in turns.
const MODEL:="res://assets/models/chochodile.res"
var figure:Sculpture=load(MODEL)
const WASH := [Vector3(1.0,1.0,1.0),Vector3(0.95,1.0,0.93),Vector3(1.07,0.96,0.83),Vector3(0.98,0.88,1.14),
	Vector3(0.89,0.99,1.14),Vector3(0.92,1.01,1.12),Vector3(1.04,1.03,1.0),Vector3(1.06,0.98,0.83),Vector3(1.13,0.84,0.78),Vector3(1.04,0.87,1.12)]
const UNIT := 154.0
const CENTER := 47.0
const FOCUS := 0.125
const ENAMEL := preload("res://game/visual/sculpt/enamel.gdshader")
var varnish := ShaderMaterial.new()
var turn := Node3D.new()
var hips := Node3D.new()
var back := Node3D.new()
var head := Node3D.new()
var lower := Node3D.new()
var eyes := Node3D.new()
var blink := Node3D.new()
var ears := Node3D.new()
var tail := Node3D.new()
var arms: Array[Node3D] = []
var feet: Array[Node3D] = []
var accessory: Node3D
var regalia:=Regalia.new()
var suit := -1
var orientation := 0.0
var previous := -1
var last_land := -100
var grounded := true
var stride := 0.0
var lit := -1

func _init(res := 224,stage:Node3D=null) -> void:
	name = "Chochodile"
	size = Vector2i.ONE*res
	own_world_3d = true
	transparent_bg = true
	disable_3d = false
	msaa_3d = Viewport.MSAA_2X
	render_target_update_mode = UPDATE_DISABLED
	var lens := Camera3D.new()
	lens.projection = Camera3D.PROJECTION_ORTHOGONAL
	lens.size = UNIT
	lens.position = Vector3(0, CENTER+sin(FOCUS)*220,cos(FOCUS)*220)
	lens.rotation.x = -FOCUS
	lens.near = 10
	lens.far = 410
	add_child(lens)
	varnish.shader = ENAMEL
	if stage:stage.add_child(turn)
	else:add_child(turn)
	turn.add_child(hips)
	hips.add_child(back)
	back.add_child(head)
	head.add_child(lower)
	head.add_child(eyes)
	head.add_child(blink)
	head.add_child(ears)
	hips.add_child(tail)
	_build()

func part(joint:Node3D,key:String)->MeshInstance3D:
	var piece:=MeshInstance3D.new()
	piece.mesh=figure.meshes[key]
	piece.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	piece.material_override=varnish
	joint.add_child(piece)
	return piece

func _build() -> void:
	part(back,"back")
	part(tail,"tail")
	tail.position=Vector3(0,8,0)
	part(head,"head")
	part(lower,"lower")
	lower.position=Vector3(0,-6.55,10.7)
	part(eyes,"eyes")
	eyes.position.y=11.06
	part(blink,"blink")
	blink.position.y=10.74
	part(ears,"ears")
	ears.position=Vector3(0,22.64,8.14)
	for side in [-1,1]:
		var f:=Node3D.new()
		hips.add_child(f)
		part(f,"foot")
		feet.append(f)
		var a:=Node3D.new()
		back.add_child(a)
		part(a,"arm%d"%side)
		arms.append(a)
		a.position=Vector3(side*20.17,21,5.6)

func dress(index: int) -> void:
	if index==suit:return
	suit=index
	if accessory:
		accessory.free()
		accessory=null
	ears.visible=index<3 or index==5
	if not index:return
	accessory=part(back if index==1 else head,"suit%d"%index)

func reset() -> void:
	previous=-1
	last_land=-100
	stride=0

func pose(h: Runner,state: String,t: int,outfit: int,world: int,age: int,flash:=0.0,light:Skylight=null) -> void:
	dress(outfit)
	regalia.dress(self,h)
	var id:=world+10*light.revision if light else world
	if lit!=id:
		lit=id
		varnish.set_shader_parameter("sun",light.sun if light else Vector3(-0.49,0.77,0.42))
		varnish.set_shader_parameter("gleam",light.rim if light else Vector3(1,0.93,0.72))
		varnish.set_shader_parameter("fill",WASH[world].lerp(light.wash,0.31) if light else WASH[world])
		varnish.set_shader_parameter("edge",0.72 if world==8 else 0.61)
	varnish.set_shader_parameter("flash",flash)
	var delta_t:=t-previous
	var cut:=previous<0 or delta_t<0 or delta_t>8
	var elapsed:=1.0 if cut else float(delta_t)
	var accel:=clampf(absf(h.vel.x)/Runner.RUN_SPEED,0,1.55)
	var d:=h.face
	var z:=sin(t*0.105)
	var w:=sin(t*0.228)
	if h.planet>=0:accel=clampf(absf(h.orbit_speed)/Runner.RUN_SPEED,0,1.24)
	var walk:bool=(h.ground or h.planet>=0) and accel>0.08
	if not cut and h.ground and not grounded:last_land=t
	grounded=h.ground!=null or h.planet>=0
	previous=t
	var squash:=maxf(0,1-absf(t-last_land-2.0)/5.0)
	var bounce:=maxf(0,1-absf(t-last_land-7.5)/4.5)
	var press:=1-0.18*squash+0.07*bounce
	var yaw:=1.14
	var lean:=0.055+z*0.024
	var neck:=-0.018+z*0.04
	var jaw:=0.261+z*0.063
	var nod:=w*0.058
	var lift:=19.32+z*0.68
	var offset:=0.0
	var arm:=[-0.51,-0.51]
	var spread:=0.17+0.04*w
	var leg:=[0.0,0.0]
	var kick:=[0.0,0.0]
	var step:=[2.5,-2.5]
	var spin:=0.0
	var bend:=0.0
	var tilt:=0.13*sin(t*0.09)
	var closed:bool=(t+69)%174<6 or (t+47)%437<5
	if walk:
		var cycle:=0.095+0.249*accel
		if cut:stride=t*cycle
		else:stride=fmod(stride+cycle*elapsed,TAU)
		var walk_k:=minf(1,accel*1.65)
		lean=0.12+0.35*accel
		neck=-lean*0.92+0.062*sin(stride*2)
		nod=0.14*sin(stride-1)
		lift=18.4+absf(sin(stride))*4.1*accel
		jaw=0.327+0.12*sin(stride*2)
		yaw=1.206+0.082*sin(stride-0.37)
		tilt=cos(2*stride)*0.119
		offset=-6*accel
		for i in 2:
			var a:=stride+PI*i
			arm[i]=-0.2+sin(a-0.21)*1.33*walk_k
			leg[i]=-0.99*sin(a)*walk_k
			kick[i]=maxf(cos(a),0)*4-absf(sin(a))*5.71
			step[i]=sin(a)*10.07*walk_k
	if not grounded:
		var rise:=clampf(h.vel.y/650,-1,1)
		lean=0.17+rise*0.26+accel*0.07
		jaw=0.39
		nod=-0.14
		neck=-0.28+0.14*rise
		leg=[0.58-0.43*rise,-0.79+0.1*rise]
		step=[-3.98,5.33]
		arm=[2.19-0.23*rise,-2.17+1.52*rise]
		spread=0.75
		bend=-0.075+rise*0.084
		if rise>0.27:
			arm=[2.21,-2.19]
			leg=[-0.44,-0.79]
		tilt=rise*0.42
		press=1.05
		if h.spin:
			spin=TAU*smoothstep(0,17,17-h.spin)
			leg=[1.23,1.46]
			arm=[-0.57,-0.73]
			spread=0.16
			lean=0.41
			neck=0.23
			tilt=0.55
			press=0.94
	if h.carrying:
		arm=[-1.42,-1.42]
		spread=-0.33
		lean-=0.09
	if h.fx.has("space") and not grounded:
		lean=0.43+0.32*h.vel.y/414.0
		neck=-lean*0.61
		arm=[-1.6+w*0.41,1.57]
		leg=[-0.64+z*0.35,0.82-z*0.18]
		jaw=0.3
		tilt=0.41*w
		bend=-0.16
	elif h.manta>=0:
		lean=0.16+h.vel.y*.00029+.033*w
		neck=-.21-lean*.53
		leg=[-.48,-.62]
		arm=[-1.11+w*.09,-1.23]
		yaw=1.145
		lift=11.0
		jaw=.42+.05*z
		spread=.41
		bend=-.11
		if h.twirl:
			arm=[-.3,-.48]
			lean=.8
			neck=-.18
			press=.88
	elif h.rail>=0:
		lean=0.41+0.13*w
		neck=-0.42
		leg=[-0.65,0.84]
		arm=[0.6+w*0.19,1.19]
		yaw=1.38
		bend=-0.18
		lift=7
		jaw=0.38
		spread=0.46
	elif h.swing>=0:
		var angle:float=h.fx.get("angle",0.0)
		yaw=1.47
		lean=angle*h.face*0.62-0.11
		neck=-lean*0.91
		arm=[-2.89+0.07*w,-2.61-0.07*w]
		leg=[-0.31-angle*h.face,0.46-angle*h.face*0.58]
		bend=-0.16
		tilt=angle*0.71
		jaw=0.38
		spread=0.24
	elif h.climbing:
		var a:=h.pos.y*0.037
		bend=cos(a)*0.092
		yaw=2.84
		arm=[-1.96+sin(a)*0.85,-1.96-sin(a)*0.85]
		leg=[-0.36-sin(a)*0.86,-0.36+sin(a)*0.86]
		jaw=0.12
		spread=-0.28
		tilt=-0.29
	elif h.swimming:
		lean=1.12+w*0.09
		neck=-0.92
		leg=[0.18+z*0.32,0.21-z*0.32]
		lift=27+w*3
		offset=-16.0
		jaw=0.01
		arm=[t*0.22,t*0.22+PI]
		spread=0.96
		tilt=0.43+w*0.18
		if h.surge:
			lean=1.48+Vector2(h.jet.x*h.face,h.jet.y).angle()
			neck=-1.24
			tilt=0.0
			arm=[-0.8,-0.75]
			leg=[-0.33,-0.4]
			jaw=0.0
			press=1.09
	elif h.sliding:
		lift=14.75
		lean=1.32
		neck=-1.14
		leg=[0.98,1.32]
		arm=[-1.11,-1.11]
		tilt=0.36
		offset=-18
		press=0.68
		jaw=0.08
	elif h.diving:
		lean=0.08
		spin=PI*smoothstep(0,8,h.dive_age)
		jaw=0.1
		leg=[0.32,-0.35]
		arm=[-2.8,-2.8]
		tilt=-0.21
		closed=true
	if h.attack>9 and not h.climbing and not h.sliding and h.swing<0:
		var a:=maxf(0,(h.attack-10)/10.0)
		neck=-lean+0.082-a*0.22
		yaw=1.34
		arm=[0.34,0.27]
		jaw=0.26+0.42*a
		offset-=a*6
		lean-=a*0.14
	if h.ground and h.ground.rise:
		lean+=atan(h.ground.grade()*d)*0.46
		neck-=atan(h.ground.grade()*d)*0.35
		for i in 2:
			kick[i]-=step[i]*h.ground.grade()*d
	if h.charge>12 and not h.dash:
		var burn:=float(h.charge)/Runner.CHARGE_TICKS
		neck-=0.11*burn
		jaw=-0.06
		nod+=sin(t*0.91)*0.064*burn
	if h.wall and not h.ground:
		yaw=-1.24
		leg=[-0.65,-0.83]
		arm=[-0.87,1.19]
		tilt=-0.82
		lean=-0.2
		neck=0.16
	if h.gliding:
		lean=0.15
		neck=-0.14
		yaw=1.15
		arm=[-2.67,-2.61]
		spread=0.27
		tilt=-0.081+w*0.17
		step=[-9.0,12.0]
		leg=[-0.44,-0.83-w*0.36]
		nod=-0.14
	if h.bud>=0:
		yaw=0.36*d+sin(0.13*t)*0.18
		lean=0.05
		neck=-0.06
		tilt=0.37
		step=[11,11]
		leg=[-1.08,-1.19]
		arm=[-0.77,-0.79]
		spread=1.36
		jaw=0.35
		lift=20.0+2.18*w
		press=0.86
	elif h.pollen:
		lean=1.28
		neck=-1.24
		arm=[-2.95,1.58]
		step=[-8.0,-11.0]
		leg=[1.11,1.05]
		tilt=0.14
		yaw=1.38
		jaw=0.47
		press=0.99
		offset=-27
	if h.tumble:
		spin=h.rotation
		press=0.89
		yaw=1.52
		lean=0.39
		neck=0.43
		tilt=1.04
		offset=-4
		jaw=-0.08
		arm=[-0.8,-0.83]
		leg=[-0.96,-1.19]
		step=[11,13]
		spread=0.04
		lift=20.1
		closed=true
	if h.dash:
		lean=1.19
		neck=-1.01
		yaw=1.33
		arm=[0.78,0.78]
		leg=[1.49,1.16]
		tilt=0.12
		offset=-27.0
		lift=26.42
		jaw=0.18
		press=0.81
		closed=false
	match state:
		"greet":
			var wave:=smoothstep(.0,.24,z)*smoothstep(1.0,.38,z)
			yaw=1.09+.138*cos(t*.023)
			lean=.039+z*.051
			neck=-.147+.076*w
			arm=[-.34+.23*z,-1.23-.94*(.5+.5*cos(.063*t))-.26*w]
			spread=.61+.22*sin(.159*t)
			tilt=.12*sin(.22*t)
			leg=[-.09,.06]
			jaw=.28+.105*cos(t*.11)
			nod=.14*sin(t*.097)
			bend=.038-.092*wave
		"win":
			yaw=0.125+0.33*sin(t*0.091)
			arm=[-2.86,-2.86]
			spread=0.99
			lean=0.0
			neck=-0.087
			jaw=0.42
			closed=w>0.27
			bend=0.19*sin(age*PI/30)
			lift=18.7+14*absf(sin(age*PI/30))
			leg=[-0.4+sin(t*0.22)*0.39,-0.4-sin(t*0.22)*0.39]
		"sleep":
			closed=true
			lean=1.39+z*0.03
			neck=-1.08
			leg=[0.76,1.36]
			arm=[-1.49,-1.49]
			jaw=-0.12
			tilt=0.35
			offset=-17
			lift=13.86
			press=0.79
		"tired":
			# Catch a breath, look up and brace for the next run.
			var rise:=smoothstep(.0,.52,1.0-cos(t*.031))
			yaw=.63+.08*sin(t*.022)
			closed=rise<.7
			lean=.48-.39*rise+.026*w
			neck=-.21-.051*w
			nod=-.08+.029*z
			arm=[-1.42+.75*rise,-1.34+.56*rise]
			spread=.41
			bend=.16-.21*rise
			leg=[-.23,-.27]
			tilt=.57-.53*rise
			press=.91+.094*rise
			jaw=.13+.082*cos(t*.118)
		"hurt":
			yaw=0.7
			lean=-0.24
			neck=-0.041
			arm=[2.59,-2.59]
			leg=[-1.13,-1.16]
			closed=true
			jaw=0.48
	if state=="greet":tilt*=1.6
	if cut:orientation=yaw*d
	else:orientation=lerp_angle(orientation,yaw*d,1-exp(-0.39*elapsed))
	turn.rotation.y=orientation
	turn.scale=Vector3(1.0/sqrt(press),press,1.0/sqrt(press))
	hips.rotation.x=spin
	hips.position=Vector3(0,lift+26,offset)-Basis(Vector3.RIGHT,spin)*Vector3(0,26,0)
	back.rotation=Vector3(lean,0,bend)
	head.position=Vector3(0,37.64+z*0.76,3.1)
	head.rotation=Vector3(neck,-d*(0.223+nod*0.46),nod*0.54)
	lower.rotation.x=jaw
	ears.rotation.x=tilt*0.83+0.04*w
	eyes.visible=not closed
	blink.visible=closed
	tail.rotation=Vector3(tilt-0.24*lean,sin(t*0.11)*0.093,0)
	for i in 2:
		var s:=2*i-1
		feet[i].position=Vector3(s*14.19,kick[i],step[i])
		feet[i].rotation=Vector3(leg[i],s*0.16,s*0.045)
		arms[i].rotation=Vector3(arm[i],s*0.21,s*spread)
	if turn.get_parent()==self:render_target_update_mode = UPDATE_ONCE
