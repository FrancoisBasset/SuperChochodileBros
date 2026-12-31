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
