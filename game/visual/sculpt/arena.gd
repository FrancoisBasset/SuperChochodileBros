class_name Arena
extends RefCounted

## Each guardian owns a backdrop, a moving centrepiece, two boundaries
## and the matching lights. Use the combat clock so the scenery freezes
## with the rest of the action and all warnings survive reduced effects.
const GLOW:=[
	Color("ffbb30"),Color("94ff58"),Color("ffdd82"),Color("e398ff"),Color("9effdf"),
	Color("47e7ff"),Color("fff1a4"),Color("ff9344"),Color("ff5f29"),Color("fa89ff")]
const HEIGHT:=246
const POST:=49

static func edge(b:Guardian,side:int)->float:
	return b.anchor.x+((Guardian.WEST-POST) if side<0 else (Guardian.EAST+POST))

static func position(b:Guardian,x:float)->Vector2:
	return Vector2(x,b.floor_y-(HEIGHT+b.warning()*19+12*sin(b.age*.094))*b.boundary())

static func _model(d:Diorama,key:String,p:Vector2,z:float,mag:Vector3,mat:int,yaw:=0.,roll:=0.)->void:
	var obj:=d.spawn(d.sovereign.meshes[key],mat)
	var rotation:=Basis(Vector3.RIGHT,-Diorama.ANGLE)*Basis(Vector3.BACK,roll)*Basis(Vector3.UP,yaw)
	obj.transform=Transform3D(rotation.scaled_local(mag),d.project(p.x,p.y,z))

static func visible(b:Guardian,o:Vector2,size:Vector2)->bool:
	return b!=null and b.anchor.x-o.x<size.x+1986 and b.anchor.x-o.x> -737

static func build(d:Diorama,b:Guardian)->void:
	var locking:=b.boundary()
	var warn:=b.warning()
	var t:=float(b.age+b.tail)*.017
	var shake:=sin(b.transition/67.*PI)
	var mid:=b.anchor-d.o-Vector2(321,0)
	# Bounded acceleration even when a player spends several minutes in a phase.
	var spin:=t*.24+.42*(t+6.0*exp(-t/6.0)-6.0)
	var drift:=(d.view.x*.5-mid.x)*.34
	var phase:float=lerpf(b.phase-1,b.phase,1-smoothstep(0,67,b.transition)) if b.phase else 0
	var backdrop:=mid+Vector2(drift,-48*locking-15*shake+61)
	var dial:=mid+Vector2(drift*1.23,-298-52*locking-10*phase-14*shake)
	var mag:=.61+.075*phase+.12*shake+.076*warn
	var yaw:=sin(t*.72)*.081
	if b.world==9:
		spin*=1.33
		mag+=.21
		yaw+=.34*sin(t)
		dial.x+=49*sin(t*.31)
	elif b.world in [1,4]:
		dial+=Vector2(46*sin(t*.62),32*cos(t))
		yaw+=.46*cos(t*.62)
	elif b.world==7:
		dial+=Vector2(0,39)
		# The two smaller gears turn in the opposite direction.
		if not d.sparse:
			for s:int in [-1,1]:
				_model(d,"arena_dial",backdrop+Vector2(s*518,-378),-1282,Vector3.ONE*.41,Diorama.MIDDLE,.06*s,-spin*1.74)
	if b.world==8:spin*=1.9
	var sink:=1.0-smoothstep(0,79,b.tail)
	var tone:Color=GLOW[b.world]
	if b.world==9:tone=[Ink.HONEY,Ink.SKY,Ink.RED][b.phase]
	var tint:=Vector3(tone.r,tone.g,tone.b)
	var dark:=b.world in [3,4,5,7,8,9]
	var shade:=Vector3(.06,.099,.23) if dark else Vector3(.32,.33,.41)
	var mist:=Skylight.rgb(["cfa67a","817f53","d59454","392d70","155071","45548a","70629c","843446","641528","421659"][b.world])
	var wash:=mist.lerp(shade,.27*sink+.061*phase)
	var court:=d.paint[Diorama.COURT]
	court.set_shader_parameter("fog_color",wash)
	court.set_shader_parameter("haze",.59+.075*phase if dark else .51+.066*phase)
	court.set_shader_parameter("edge",.018)
	var paint:=d.paint[Diorama.DIAL]
	paint.set_shader_parameter("fog_color",wash)
	paint.set_shader_parameter("fill",Vector3.ONE.lerp(tint,.21*phase)*(.84+.23*warn+.31*shake))
	paint.set_shader_parameter("haze",.54-.19*warn+.09*(1.0-sink))
	if not d.sparse or b.world in [3,5,7,9]:
		_model(d,"arena_dial",dial,-1768,Vector3.ONE*mag,Diorama.DIAL,yaw,spin)
	_model(d,"arena_vista",backdrop,-1480,Vector3.ONE,Diorama.COURT)
	if locking<.004:return
	for side:int in [-1,1]:
		var x:=edge(b,side)
		var pin:=Vector2(x,b.floor_y)-d.o
		var point:=position(b,x)-d.o
		var grow:=locking*(1+sin(PI*locking)*.12)
		var expand:=Vector3(1,grow,1)
		_model(d,"arena_wall",pin,-73,expand,Diorama.METAL,-.17*side)
		var factor:=locking*(1+warn*.23+shake*.19)
		_model(d,"arena_signal",point,51,Vector3.ONE*factor,Diorama.HURT if warn>.91 else Diorama.LOOT,.44*sin(t*2.7),sin(t*3)*.14*side)

static func beacons(c:Ink,b:Guardian,o:Vector2,eco:bool)->void:
	var u:=b.boundary()
	if u<=.01:return
	var attack:=b.warning()
	var hue:Color=GLOW[b.world].lerp(Ink.RED,attack*.87)
	for side:int in [-1,1]:
		var x:=edge(b,side)
		var p:=position(b,x)-o
		var ribbon:=p+Vector2(-30*side,-75*u)
		var head:=Vector2(ribbon.x,-12)
		var beam:=Color(hue,(.2+attack*.29)*u)
		c.glow(p,64+attack*93,Color(hue,(.32+attack*.62)*u))
		c.draw_line(head,ribbon,beam,4,true)
		c.draw_line(ribbon,p,beam,4,true)
		for j in (3 if eco else 7):
			var q:float=fposmod((b.age+b.tail)*.0037+j*.14,1)
			var a:=ribbon.lerp(head,q)
			c.starlet(a,4+4*attack,Color(hue,u*(1-q)),q*4.29)
		if attack>.02:
			c.draw_arc(p,40+22*(1-attack),-.5*PI,TAU*attack-.5*PI,41,Ink.NAVY,7,true)
			c.draw_arc(p,40+22*(1-attack),-.5*PI,TAU*attack-.5*PI,41,Color("ff8555"),4,true)
			for j in 3:
				var a:=-PI/2+j*TAU/3+b.age*.052
				c.starlet(p+Vector2.from_angle(a)*46,11*attack,Ink.MILK,a)
