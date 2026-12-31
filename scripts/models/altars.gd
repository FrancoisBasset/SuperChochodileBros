extends RefCounted

## Each seal is readable as an object, even before its animated instruction.
const GOLD:=Color("ffb01c")
const LIGHT:=Color("fff1a7")
const BROWN:=Color("ab4526")
const INDIGO:=Color("432451")
const WHITE:=Color("fffdf0")
const AQUA:=Color("62fffd")
const TEAL:=Color("00868d")
const COBALT:=Color("234599")
const FRONT:=Vector3(PI*0.5,0,0)

func cap()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.25
	c.ball(Vector3(0,-29,-6),Vector3(30,21,28),BROWN)
	c.cylinder(Vector3(0,-37,0),16,21,39,LIGHT,Vector3.ZERO,3.8,14)
	c.ball(Vector3(0,-19,0),Vector3(55,16,53),Color("eb641c"),Vector3.ZERO,24,12)
	c.ball(Vector3(0,-18,0),Vector3(53,21,52),GOLD,Vector3.ZERO,24,12,0.61)
	for j in 17:
		var t:=TAU*j/17
		var p:=Vector3(sin(t),0,cos(t))
		c.ball(p*26+Vector3(0,-25,0),Vector3(4,4,27),LIGHT,Vector3(0,t,0),9,7)
		if j%2==0:
			c.ball(p*39+Vector3(0,-4,0),Vector3(6,2,8),Color("ffed65"),Vector3(-0.49,t,0),9,7)
	for s in [-1,1]:
		c.ball(Vector3(8*s,-38,18),Vector3(3,5,3),INDIGO)
	for j in 4:
		c.ball(Vector3((j-1.5)*15,-50,0),Vector3(9,17,7),Color("3cc384"),Vector3(0,0,-0.87*(j-1.5)),9,6)
	return c.bake()

func bud()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.32
	for i in 9:
		var r:=float(i%2)
		c.frame=Transform3D(Basis(Vector3.BACK,TAU*i/9),Vector3.ZERO)
		c.ball(Vector3(0,26,0),Vector3(10,21,7),Color("e24277"),Vector3(0.18,0,0),10,7)
		c.ball(Vector3(0,26,5),Vector3(8.7,18,6),Color("ff8357") if r else Color("ff9c6e"),Vector3(0.14,0,0),10,7)
		c.ball(Vector3(12,21,-4),Vector3(13,25,4),TEAL,Vector3(0.18,0,-0.24),9,6)
	c.frame=Transform3D.IDENTITY
	c.ball(Vector3(0,0,11),Vector3(24,24,12),BROWN,Vector3.ZERO,20,11)
	c.ball(Vector3(0,0,17),Vector3(22,22,12),GOLD,Vector3.ZERO,20,11)
	c.emit=.48
	for i in 12:
		var a:=TAU*i/12
		c.ball(Vector3(16*cos(a),16*sin(a),25),Vector3.ONE*3.1,LIGHT,Vector3.ZERO,9,6)
	c.ball(Vector3(0,0,26),Vector3(11,11,6),Color("f24450"))
	return c.bake()

func slab(hot:bool)->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.24
	var red:=Color("fd441f") if hot else Color("119ab7")
	var dark:=INDIGO if hot else BROWN
	var base:=Color("582d61") if hot else Color("ef962d")
	c.cylinder(Vector3(0,-7,0),66,75,27,dark,Vector3.ZERO,4,10)
	c.cylinder(Vector3(0,4,0),63,67,13,base,Vector3.ZERO,3,10)
	c.cylinder(Vector3(0,11,0),58,54,10,GOLD,Vector3.ZERO,2,10)
	c.cylinder(Vector3(0,16,0),49,53,8,dark,Vector3.ZERO,3,10)
	c.emit=.51
	c.cylinder(Vector3(0,21,0),47,48,8,red,Vector3.ZERO,2,10)
	for i in 10:
		var a:=i*TAU/10
		c.ball(Vector3(60*sin(a),4,60*cos(a)),Vector3(9,7,9),GOLD,Vector3.ZERO,10,6)
		c.ball(Vector3(60*sin(a),8,60*cos(a)),Vector3(6,6,6),LIGHT,Vector3.ZERO,10,6)
	for s in [-1,1]:
		c.box(Vector3(s*14,28,2),Vector3(39,7,11),2,WHITE,Vector3(0,s*0.47,0))
		c.box(Vector3(s*14,6,69),Vector3(39,10,13),3,LIGHT,Vector3(0,0,s*.42))
	return c.bake()

func lens()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.58
	c.box(Vector3(0,-27,0),Vector3(99,26,62),8,INDIGO)
	c.box(Vector3(0,-19,0),Vector3(89,15,62),6,GOLD)
	c.cylinder(Vector3.ZERO,37,42,30,INDIGO,FRONT,4,16)
	c.cylinder(Vector3(0,0,11),33,39,22,GOLD,FRONT,4,16)
	c.emit=.41
	c.cylinder(Vector3(0,0,18),27,32,14,COBALT,FRONT,2.1,16)
	c.cylinder(Vector3(0,0,21),24,24,15,Color("3dbbff"),FRONT,3,16)
	c.box(Vector3(0,2,30),Vector3(52,9,7),3,WHITE,Vector3(0,0,0.86))
	c.box(Vector3(10,-6,32),Vector3(29,3.6,4),1.2,AQUA,Vector3(0,0,0.86))
	return c.bake()

func pearl()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.19
	for j in 11:
		var a:=(j-5)*.24
		c.frame=Transform3D(Basis(Vector3.BACK,a),Vector3(0,-29,-11))
		c.ball(Vector3(0,45,0),Vector3(10,37,11),Color("b32989"),Vector3(0.14,0,0),10,8)
		c.ball(Vector3(0,46,6),Vector3(7,40,9),Color("ff9cbd"),Vector3(0.11,0,0),10,8)
	c.frame=Transform3D.IDENTITY
	c.ball(Vector3(0,-28,3),Vector3(51,19,45),Color("762c80"))
	c.ball(Vector3(0,-21,3),Vector3(50,9,45),Color("ffd6c4"))
	c.gloss=.65
	c.ball(Vector3(0,1,18),Vector3(35,34,32),TEAL,Vector3.ZERO,21,13)
	c.emit=.33
	c.ball(Vector3(0,5,21),Vector3.ONE*32,Color("93feff"),Vector3.ZERO,23,14)
	c.ball(Vector3(-12,15,44),Vector3(11,13,9),WHITE)
	c.ball(Vector3(5,24,44),Vector3.ONE*5,WHITE)
	return c.bake()

func cage()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.48
	var blue:=Color("328be1")
	c.box(Vector3.ZERO,Vector3(77,81,69),14,COBALT,Vector3(0,.27,0),3)
	c.box(Vector3(-2,4,2),Vector3(75,77,69),14,blue,Vector3(0,.27,0),3)
	c.box(Vector3(8,3,30),Vector3(58,62,18),6,Color("85f8ff"),Vector3(0,.27,0),2)
	for i in 5:
		var x:float=(i-2)*18
		c.cylinder(Vector3(x,37,0),1,12,46 if i%2 else 35,AQUA,Vector3(0,0,-x*.009),2,7)
	c.emit=.33
	for i in 6:
		c.frame=Transform3D(Basis(Vector3.BACK,i*PI/3.0),Vector3(8,4,42))
		c.box(Vector3(0,14,0),Vector3(5,28,8),2.3,WHITE)
		for s in [-1,1]:c.box(Vector3(4*s,17,0),Vector3(5,13,7),1.9,WHITE,Vector3(0,0,-s*.81))
	return c.bake()

func gear()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.46
	c.cylinder(Vector3.ZERO,40,41,21,INDIGO,FRONT,4,18)
	for i in 10:
		c.frame=Transform3D(Basis(Vector3.BACK,TAU*i/10),Vector3.ZERO)
		c.box(Vector3(0,39,0),Vector3(17,19,24),4,BROWN)
		c.box(Vector3(0,39,6),Vector3(14,18,19),3,GOLD)
		c.ball(Vector3(0,29,18),Vector3.ONE*4.6,LIGHT,Vector3.ZERO,8,6)
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3(0,0,11),35,38,12,GOLD,FRONT,3,20)
	c.cylinder(Vector3(0,0,17),26,28,7,INDIGO,FRONT,2,18)
	c.emit=.45
	c.cylinder(Vector3(0,0,22),19,21,5,Color("1ae9b7"),FRONT,1,18)
	c.cylinder(Vector3(0,0,25),11,11,4,WHITE,FRONT,1,10)
	return c.bake()
