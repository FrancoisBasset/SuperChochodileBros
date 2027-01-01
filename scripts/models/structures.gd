extends RefCounted

## Model dimensions always follow the collision plane. Hazard markings
## appear on the leading edge, never behind the walkable surface.
const FRONT:=Vector3(PI*0.5,0,0)
const GOLD:=Color("ffb81d")
const COBALT:=Color("403459")
const FROST:=Color("e9ffff")
const ICE:=Color("67e8fc")
const SKY:=Color("56a4ff")
const SAND:=Color("ffbc50")
const STONE:=Color("765063")

func sliding_ice()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.33
	c.box(Vector3(0,-32,0),Vector3(172,46,99),13,SKY)
	c.box(Vector3(0,-24,0),Vector3(176,39,112),10,ICE)
	c.box(Vector3(0,-7,0),Vector3(176,14,113),6,FROST)
	c.box(Vector3(0,-3,19),Vector3(171,7,67),3.1,ICE.lightened(.46))
	for j in 3:
		var x:=(j-1)*52
		for k in 2:
			var p:=Vector3(x+12*k-6,-23,54)
			c.box(p,Vector3(6+k*2,27,6),2,FROST,Vector3(0,0,-0.64))
			c.box(Vector3(p.x,-.4,-5),Vector3(7+k*2,3,61),1.2,FROST,Vector3(0,.27,0))
	for j in 9:
		var p:=Vector3((j-4)*18,-48,19)
		var h:=12+9*posmod(j*23+1,4)
		c.cylinder(p-Vector3.UP*.43*h,10,1,h,SKY.lerp(ICE,j*.11),Vector3(0,j*1.9,0),1.0,6)
	return c.bake()

func silt()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.06
	c.box(Vector3(0,-19,-7),Vector3(173,32,115),13,Color("d57636"))
	c.box(Vector3(0,-11,0),Vector3(176,21,111),9.2,SAND)
	for j in 9:
		var p:=Vector3(18*(j-4),-27,19)
		var radius:=14+posmod(j*31,7)
		c.ball(p,Vector3(16,radius,32),SAND.lerp(Color("bd5242"),fposmod(j*0.377,.63)),Vector3.ZERO,10,7)
		for k in 3:
			var x:=(j-4)*18+cos(31*j+k)*7
			var y:=0.3+cos(k+j)*.5
			c.ball(Vector3(x,y,-36+27*k),Vector3(6,1.3,4),SAND.lerp(Color("fff29e"),.42+sin(j+k)*.34),Vector3.ZERO,7,4)
	for j in 3:
		for s in [-1,1]:
			c.box(Vector3((j-1)*44+7*s,-16,55),Vector3(21,5,5),1.7,Color("ac4b2a"),Vector3(0,0,.62*s),1)
	return c.bake()

func stratus()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.08
	c.ball(Vector3(0,-17,-3),Vector3(87,17,58),FROST,Vector3.ZERO,16,10,.48)
	for j in 6:
		var x:=(j-2.5)*27.0
		var m:=24.0-absf(x)*.06+sin(j*3.8)*4
		c.ball(Vector3(x,-32,0),Vector3(21,m,43),Color("b1b8ff").lerp(FROST,j/6.0),Vector3.ZERO,12,8)
		c.ball(Vector3(x,-21,37),Vector3(23,16,19),FROST.lerp(Color("ffebf8"),j/7.0),Vector3.ZERO,11,7)
		if j%2:c.ball(Vector3(x-8,-43,27),Vector3(20,14,18),Color("ebdeff"),Vector3.ZERO,10,7)
	return c.bake()

func fracture()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.077
	c.box(Vector3(0,-24,-4),Vector3(164,39,108),12,COBALT)
	for j in 5:
		var x:=(j-2.0)*35
		var color:=Color("d27b43").lerp(Color("ac5061"),sin(j*3.9)*.3+.38)
		c.box(Vector3(x,-24+sin(2.4*j)*5,-3),Vector3(33,43,113),6.1,color,Vector3(.07,.031*sin(j*2.7),.09*cos(j*2.3)),1)
		c.box(Vector3(x,-5,0),Vector3(34,12,108),4,Color("ffce66"))
		c.box(Vector3(x,-21,54),Vector3(15,5,5),2,COBALT,Vector3(0,0,-.61),1)
	return c.bake()

func vault()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.12
	c.box(Vector3.ZERO,Vector3(183,109,91),11,COBALT)
	for i in 3:
		for j in 2:
			var p:=Vector3((i-1)*62,(j-.5)*53,24)
			var color:=Color("937589").lerp(STONE,float(posmod(i+3*j,4))*.21)
			c.box(p,Vector3(62,53,68),8.5,color)
			c.box(p+Vector3(-3,6,32),Vector3(41,9,7),2.3,color.lightened(.11),Vector3(0,0,-.04),1)
	return c.bake()

func lintel()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.21
	c.box(Vector3(0,16,0),Vector3(185,31,104),7,COBALT)
	c.box(Vector3(0,11,0),Vector3(174,22,109),5.2,GOLD)
	for i in 8:
		c.box(Vector3((i-3.5)*21,11,54),Vector3(11,21,4),1.6,COBALT,Vector3(0,0,-.47),1)
	c.box(Vector3(0,26,56),Vector3(67,54,23),10,COBALT)
	for j in 2:
		for s in [-1,1]:
			c.box(Vector3(10*s,15+j*16,67),Vector3(29,8,7),3.1,Color("fff382"),Vector3(0,0,.51*s))
	return c.bake()

func portcullis()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.25
	c.box(Vector3.ZERO,Vector3(46,114,64),6,Color("782855"))
	for s in [-1,1]:
		var p:=Vector3(20*s,0,9)
		c.box(p,Vector3(10,113,58),3,Color("ec4058"))
		c.box(p+Vector3.BACK*29,Vector3(4,110,5),1.85,Color("ff9880"))
	for j in 3:
		for s in [-1,1]:
			c.box(Vector3(8*s,(j-1)*32,34),Vector3(23,10,7),2.6,Color("d64260"),Vector3(0,0,-0.41*s))
	c.box(Vector3(0,-52,0),Vector3(56,15,82),4,COBALT)
	c.box(Vector3(0,-52,39),Vector3(48,5,8),1.82,GOLD)
	return c.bake()

func latch()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.23
	var gold:=Color("ffba26")
	c.cylinder(Vector3(0,0,0),47,47,19,Color("892746"),FRONT,5,24)
	c.cylinder(Vector3(0,0,11),44,44,12,gold,FRONT,4.2,24)
	c.cylinder(Vector3(0,0,17),37,37,8,COBALT,FRONT,3.8,24)
	var rail:=PackedVector3Array([Vector3(-13,5,27)])
	var rr:=PackedVector2Array([Vector2.ONE*5])
	for i in 12:
		var a:=PI*i/11
		rail.append(Vector3(-13*cos(a),16+sin(a)*13,27))
		rr.append(Vector2.ONE*5)
	rail.append(Vector3(13,5,27))
	rr.append(Vector2.ONE*5)
	c.stroke(rail,rr,Color("fff3b7"),Vector3.BACK,10)
	c.box(Vector3(0,-9,26),Vector3(43,34,19),6,gold)
	c.box(Vector3(0,-5,34),Vector3(39,20,7),3.1,Color("ffda37"))
	c.cylinder(Vector3(0,-4,39),7,7,5,COBALT,FRONT,1,16)
	c.box(Vector3(0,-12,39),Vector3(8,15,5),2,COBALT)
	return c.bake()

func bar()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.23
	c.box(Vector3(0,-1,0),Vector3(114,11,101),4,COBALT)
	c.box(Vector3(0,4,0),Vector3(102,14,97),5,Color("aa808e"))
	c.box(Vector3(0,9,0),Vector3(67,9,72),3.2,COBALT)
	for s in [-1,1]:
		c.box(Vector3(s*44,6,0),Vector3(9,8,97),3,GOLD)
		c.cylinder(Vector3(s*45,0,52),6,6,6,GOLD,FRONT,1.8,8)
	return c.bake()

func blade()->ArrayMesh:
	var c:=Clay.new()
	var steel:=Color("d4e4ff")
	var dark:=Color("61254d")
	var red:=Color("fd1951")
	c.gloss=.42
	for i in 12:
		c.frame=Transform3D(Basis(Vector3.BACK,i*TAU/12),Vector3.ZERO)
		c.stroke([Vector3(-1,28,0),Vector3(-1,39,0),Vector3(10,48,0)],[Vector2(12,7),Vector2(9,5),Vector2(.6,.9)],steel,Vector3.RIGHT,7)
		c.box(Vector3(-3,34,4),Vector3(8,7,5),2,red,Vector3.ZERO,1)
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3.ZERO,35,35,17,dark,FRONT,2.4,22)
	c.cylinder(Vector3.BACK*7,33,33,11,red,FRONT,2,21)
	c.cylinder(Vector3.BACK*12,24,24,9,dark,FRONT,2.7,21)
	c.cylinder(Vector3.BACK*16,15,15,9,steel,FRONT,2.7,9)
	c.ball(Vector3.BACK*21,Vector3(8,8,7),red,Vector3.ZERO,12,8)
	for i in 6:
		var p:=Vector3(sin(TAU*i/6),cos(TAU*i/6),0)*28
		c.ball(p+Vector3.BACK*11,Vector3.ONE*3,Color("ffe26c"),Vector3.ZERO,7,5)
	return c.bake()

func thorn()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.12
	c.box(Vector3(0,-29,-3),Vector3(96,11,33),5.2,Color("5c1f46"))
	for j in 3:
		var p:=Vector3((j-1)*32,-28,3)
		c.ball(p,Vector3(16,12,15),Color("8d2648"),Vector3.ZERO,9,6)
		c.stroke([p,p+Vector3(-4,11,0),p+Vector3(.1,22,0),p+Vector3(10,29,0)],[Vector2(15,13),Vector2(12,11),Vector2(6,7),Vector2(.36,.1)],Color("fe4472"),Vector3.RIGHT,10)
		c.stroke([p+Vector3(-6,12,9),p+Vector3(-3,21,6),p+Vector3(10,29,0)],[Vector2(4,4),Vector2(3,3),Vector2.ZERO],Color("ffb64b"),Vector3.RIGHT,7)
		c.ball(p+Vector3(8,1,7),Vector3(7,11,7),Color("b1dd37"),Vector3(0,0,-0.71),9,7)
	return c.bake()

func thicket()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.18
	var hue:=Color("672952")
	c.cylinder(Vector3(0,0,-5),20,20,114,hue,Vector3.ZERO,1,11)
	for j in 7:
		var a:=PI*j*.71
		var d:=Vector3(sin(a),0,cos(a))
		var p:=Vector3(0,48-j*16,0)
		var rot:=Vector3(0,a,-1.34)
		c.ball(p+d*15,Vector3(19,15,19),Color("b63161"),Vector3.ZERO,10,7)
		c.cylinder(p+d*33,0.3,11,19,Color("ff974a"),rot,.31,8)
		if j%2:c.ball(p+d*29,Vector3(7,8,7),Color("f94681"),Vector3.ZERO,8,6)
	return c.bake()

func needles()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.33
	c.box(Vector3(0,-31,-2),Vector3(94,8,33),3.7,COBALT)
	c.box(Vector3(0,-28,12),Vector3(93,4,5),1.81,Color("fe3754"))
	for j in 3:
		var p:=Vector3((j-1)*31,-14,0)
		c.cylinder(p,1.3,14,32,Color("cfdefc"),Vector3.ZERO,1.43,8)
		c.cylinder(p+Vector3.UP*10,1.36,6.41,12,FROST,Vector3.ZERO,.21,8)
		c.cylinder(p-Vector3.UP*11,11.31,13,6,Color("80537a"),Vector3.ZERO,1,8)
	return c.bake()

func axle_ball()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.17
	c.cylinder(Vector3.ZERO,23,23,22,Color("511b43"),FRONT,3.8,16)
	c.cylinder(Vector3.BACK*11,18,18,11,Color("ff8142"),FRONT,3,14)
	c.cylinder(Vector3.BACK*15,12,12,8,COBALT,FRONT,1,6)
	c.ball(Vector3.BACK*19,Vector3(6,6,4),FROST,Vector3.ZERO,8,6)
	return c.bake()

func chain()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.19
	c.cylinder(Vector3(60,0,0),9,9,120,Color("781537"),Vector3(0,0,PI/2),1.6,10)
	for j in 5:
		var p:=Vector3(24*(j+1),0,0)
		c.ball(p,Vector3.ONE*14,Color("b91840"),Vector3.ZERO,11,7)
		c.emit=.31
		c.ball(p+Vector3.BACK*4,Vector3.ONE*11.7,Color("ff8b1e"),Vector3.ZERO,10,7)
		c.emit=.62
		c.ball(p+Vector3(-1,3,13),Vector3.ONE*6.2,Color("ffeb74"),Vector3.ZERO,9,6)
		c.emit=0
	return c.bake()

func scale_pan()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.25
	c.box(Vector3(0,-29,-7),Vector3(155,35,111),13,COBALT)
	c.box(Vector3(0,-11,0),Vector3(175,27,118),8,GOLD)
	c.box(Vector3(0,-4,-1),Vector3(165,13,116),6,FROST)
	for i in 9:
		c.box(Vector3((i-4)*16,1,1),Vector3(11,6,104),3,Color("6ee5dc"))
	for s:int in [-1,1]:
		var rot:=Vector3(0,0,-0.872*s)
		c.box(Vector3(s*34,29,-43),Vector3(9,96,11),3,Color("815438"),rot)
		c.box(Vector3(s*34,29,-37),Vector3(5,96,5),2,Color("ffc073"),rot)
		c.box(Vector3(s*72,-22,2),Vector3(25,41,131),8,Color("97442d"))
		c.box(Vector3(s*72,-19,8),Vector3(14,32,132),5,GOLD)
		c.cylinder(Vector3(s*72,-22,71),7.4,8,11,COBALT,FRONT,2,7)
	c.box(Vector3(0,-25,54),Vector3(113,28,12),6,Color("127b8d"))
	c.cylinder(Vector3(0,64,-39),14,18,16,Color("9d4c32"),FRONT,3)
	c.cylinder(Vector3(0,64,-24),9,11,18,GOLD,FRONT,2)
	return c.bake()

func sheave()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.36
	c.cylinder(Vector3.ZERO,33,34,21,COBALT,FRONT,5,21)
	c.cylinder(Vector3(0,0,9),28,32,18,GOLD,FRONT,4,19)
	c.cylinder(Vector3(0,0,17),22,23,11,Color("944332"),FRONT,4,19)
	for j in 6:
		c.frame=Transform3D(Basis(Vector3.BACK,TAU*j/6),Vector3.ZERO)
		c.box(Vector3(0,16,23),Vector3(6,23,7),2,GOLD)
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3(0,0,24),13,14,11,COBALT,FRONT,3,13)
	c.cylinder(Vector3(0,0,32),8,11,8,ICE,FRONT,3,8)
	return c.bake()

func cord()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.12
	c.cylinder(Vector3.ZERO,5,5,100,Color("602546"),Vector3.ZERO,0,8)
	c.box(Vector3(0,0,4),Vector3(5,100,2),0,Color("eca351"))
	return c.bake()
