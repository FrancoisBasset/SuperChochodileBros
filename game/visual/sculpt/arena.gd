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

static func dais_scale(sky:Constellation)->float:
	var grow:=smoothstep(4,Constellation.DELAY,sky.beat)
	var slide:=sin(PI*grow)
	return (grow if sky.part==0 else (1.0-.65*slide))*(1-smoothstep(0,39,sky.finale))

static func daises(d:Diorama,sky:Constellation)->void:
	var focus:=sky.goal()
	var u:=dais_scale(sky)
	if u<.01:return
	for tile:Platform in sky.tiles:
		var at:=Vector2(tile.rect.get_center().x,tile.rect.position.y)-d.o
		var active:=tile==focus
		var key:="cosmic1" if active else "cosmic0"
		var phase:=1.0 if tile.enabled and active else .0
		_model(d,key,at,102,Vector3(tile.rect.size.x/162,1,1)*u,Diorama.LOOT,0,0)
		if active:
			_model(d,"cosmic_pin",at-Vector2(0,74+sin(sky.time*.091)*7),138,Vector3.ONE*(.53+.32*phase)*u,Diorama.LOOT,.44*sin(sky.time*.09),sky.time*.027)

static func tint(b:Guardian)->Color:
	return [Ink.HONEY,Ink.MINT,Color("ff73b7")][b.sky.part]

static func point(sky:Constellation,j:int)->Vector2:
	return sky.origin-Vector2(414,313)+Vector2(88*(j-4),-67*sin(PI*j/8.0))

## The nine relics fly in one by one. The guide moves with the solid
## top of the current platform, including when a new set spins in.
static func asterism(c:Ink,b:Guardian,o:Vector2,eco:bool)->void:
	var sky:=b.sky
	var pin:=sky.point()-o
	var p:=b.pos-o-Vector2(0,146)
	var t:=sky.time/60.0
	var a:=tint(b)
	var rise:=smoothstep(0,64,sky.time)
	var end:=smoothstep(8,Constellation.FINISH,sky.finale)
	var destination:=Vector2.ZERO
	for j in 9:
		var star:=point(sky,j)-o
		star.y+=5*sin(t*3.4+j)+32*(1-rise)
		var prev:=j<sky.count
		if j>0:
			var hue:=Color(a,.68*rise) if prev else Color(Ink.MILK,.19*rise)
			c.draw_line(destination,star,Color(Ink.DARK,.61*rise),7,true)
			c.draw_line(destination,star,hue,3,true)
		var k:=1.0
		if sky.chime and j==sky.count-1:
			k=1-smoothstep(0,29,sky.chime)
			var flying:Vector2=(sky.last-o).lerp(star,k)-Vector2(0,sin(k*PI)*64)
			c.glow(flying,66,Color("ffdd5ab7"))
			c.starlet(flying,28-sin(k*PI)*10,Ink.WHITE,k*PI)
		var size:=8+6*rise+7*k*int(prev)
		var col:=Ink.MINT if prev else a
		if prev:
			var radius:float=size*(1+.18*sin(9*t+j*2))
			c.glow(star,44,Color(col,.66*rise))
			c.draw_circle(star,radius+4,Ink.NAVY,true,-1,true)
			c.draw_arc(star,radius+2,0,TAU,32,col,3,true)
			c.sprite("treasures",10+j,star,1.71*radius,Ink.WHITE,false,.11*sin(t*3+j))
		else:
			c.draw_circle(star,size+4,Color(Ink.NAVY,rise*.89),true,-1,true)
			c.draw_circle(star,size,Color(col,.43*rise),false,2,true)
			c.starlet(star,size*.85,Color(Ink.MILK,.62*rise),t*.53)
		destination=star
	if sky.finale:
		_beams(c,b,p,o,end,eco)
		return
	if sky.beat>=Constellation.DELAY-12:
		var width:=sky.goal().rect.size.x
		var blink:=.76+.24*sin(t*9.3)
		c.glow(pin-Vector2(0,45),112,Color(Ink.HONEY,.64*blink))
		c.pill(pin,Vector2(width,8),Color(Ink.MILK,.96*blink),4)
		for s:int in [-1,1]:
			var x:=pin+Vector2(s*(.55*width+sin(t*5)*4),-36)
			var v:=PackedVector2Array([x+Vector2(8*s,-11),x-Vector2(8*s,0),x+Vector2(8*s,11)])
			c.draw_polyline(v,Ink.NAVY,9,true)
			c.draw_polyline(v,Ink.HONEY,4,true)
		var source:=point(sky,sky.count)-o
		for j in (5 if eco else 13):
			var u:=fposmod(t*.67+float(j)/13,1.0)
			var q:Vector2=source.lerp(pin-Vector2(0,77),u)
			q.x+=sin(u*PI)*34
			c.draw_circle(q,1+2.9*u,Color(Ink.HONEY,.79*u+.17),true,-1,true)
	var force:=clampf(1-sky.beat/62.0,0,1)
	if force>0:c.draw_arc(p,(1-force)*581,0,TAU,93,Color(a,force*.67),4+force*5,true)

static func _beams(c:Ink,b:Guardian,p:Vector2,o:Vector2,end:float,eco:bool)->void:
	var sky:=b.sky
	var flash:=sin(PI*end)
	for j in 9:
		var u:=smoothstep(.043*j,.043*j+.36,end)
		var star:=point(sky,j)-o
		var dest:=star.lerp(p,u)
		var hue:Color=GLOW[j]
		if u<.01:continue
		c.draw_line(star,dest,Color(hue,.78),6+4*flash,true)
		c.draw_line(star,dest,Ink.MILK,1.5+3*flash,true)
		c.glow(dest,109,Color(hue,.7))
		c.starlet(dest,24*flash,hue,sky.time*.16+j)
	for j in (8 if eco else 27):
		var dir:=Vector2.from_angle(2.399*j+.021*sky.time)
		var side:=dir.orthogonal()
		var q:=p+dir*(81+83*end)
		var ray:=p+dir*(340+124*cos(j*22))
		c.triangle(q-side*9,ray,q+side*9,Color(GLOW[j%9],.56*flash))
	c.glow(p,384*end,Color(1,1,.91,.75*end))
	c.draw_arc(p,235*(1-end)+11,0,TAU,66,Color(1,.91,.36,.91),7+9*flash,true)
