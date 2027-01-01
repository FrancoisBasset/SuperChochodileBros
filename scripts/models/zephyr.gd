extends RefCounted

## A sky ray with a curved beak and a long pennant-like tail. Local X
## points forward. The near and far fins bend about separate joints.
const INDIGO:=Color("293881")
const IRIS:=Color("6455e7")
const BLUE:=Color("117cd5")
const SEA:=Color("23d6e8")
const FOAM:=Color("a7ffec")
const CREAM:=Color("fff3dc")
const AMBER:=Color("ffb226")
const RED:=Color("cd2d57")
const CHERRY:=Color("fa4374")
const SADDLE:=Color("8d2846")
const STEEL:=Color("36528a")
const WHITE:=Color("fffdf1")
const INK:=Color("201737")
const FACE:=Vector3(PI*.5,0,0)

func forge(lib:Sculpture)->void:
	lib.meshes.skate=mantle()
	lib.meshes.tassel=tassel()
	lib.meshes.pinions=pinions()
	lib.meshes.cornice=cornice()
	lib.meshes.plume_tip=plume_tip()
	lib.meshes.beacon=beacon()
	lib.meshes.shuttle=shuttle()

func mantle()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.25
	c.contacts=[Vector4(-11,21,0,29),Vector4(-11,8,35,17),Vector4(-11,8,-35,17)]
	c.ball(Vector3(-7,-3,0),Vector3(63,24,44),IRIS,Vector3(0,0,-.013),24,13)
	c.ball(Vector3(0,-8,0),Vector3(61,23,41),CREAM,Vector3(0,0,.035),24,14)
	c.ball(Vector3(12,1,0),Vector3(57,21,42),SEA,Vector3.ZERO,28,12)
	c.ball(Vector3(38,1,0),Vector3(33,22.2,38.2),SEA,Vector3(.0,0,.23),24,14)
	c.ball(Vector3(28,-9,0),Vector3(39,18,40),CREAM,Vector3(0,0,.27),22,14)
	c.ball(Vector3(54,0,0),Vector3(18,9,36),INDIGO,Vector3(0,0,.01))
	c.ball(Vector3(53,-4,0),Vector3(19,5,34),Color("ff7887"))
	c.ball(Vector3(57,5,0),Vector3(17,9,33),FOAM,Vector3(0,0,.02))
	c.ball(Vector3(56,-7,0),Vector3(15,4,36),CREAM)
	c.contacts=[]
	for i:int in [-1,1]:
		var d:=float(i)
		c.stroke([Vector3(39,6,17*d),Vector3(50,14,24*d),Vector3(66,19,30*d),Vector3(78,20,37*d),Vector3(88,26,39*d)],
			[Vector2(7,7),Vector2(7,9),Vector2(5,6),Vector2(3.1,4.4),Vector2.ZERO],SEA,Vector3.UP)
		c.ball(Vector3(82,23,38*d),Vector3(9,4,4),AMBER,Vector3(0,0,.47),10,7)
		var eye:=Vector3(42,4,35*d)
		c.ball(eye,Vector3(13.1,14.4,6.6),BLUE)
		c.ball(eye+Vector3(.5,0,d),Vector3(11.9,13,6.9),WHITE)
		c.ball(eye+Vector3(2,0,4.1*d),Vector3(8.7,10.9,6.4),INK)
		c.ball(eye+Vector3(2.6,-4,5.9*d),Vector3(6,5.7,4.9),INDIGO)
		c.ball(eye+Vector3(4,4,10*d),Vector3.ONE*3.35,WHITE)
		c.ball(eye+Vector3(.3,-3,10*d),Vector3.ONE*1.52,SEA)
		c.ball(Vector3(29,-7,39*d),Vector3(6,3,2.1),Color("ff9093"))
		for j in 3:
			c.ball(Vector3(27-j*11,14+j%2*4,(30-j*1.6)*d),Vector3.ONE*(3.6-j*.45),FOAM)
	c.frame=Transform3D.IDENTITY
	c.box(Vector3(-4,20,0),Vector3(57,9,51),4.3,SADDLE,Vector3.ZERO,4)
	c.box(Vector3(-3,24,0),Vector3(55,7,48),3.42,AMBER,Vector3.ZERO,3)
	c.box(Vector3(-3,26,0),Vector3(53,5,46),2.45,RED,Vector3.ZERO,3)
	c.ball(Vector3(-33,24,0),Vector3(6.7,10,28),AMBER)
	c.ball(Vector3(24,22,0),Vector3(6.3,9,25),AMBER)
	return c.bake()

func pinions()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.26
	c.stroke([Vector3(0,0,-9),Vector3(0,2,1),Vector3(-6,4,25),Vector3(-21,6,56),Vector3(-38,16,85),Vector3(-57,27,110),Vector3(-62,38,116)],
		[Vector2(28,6),Vector2(48,9),Vector2(45,8),Vector2(31,6),Vector2(20,5),Vector2(7,3),Vector2.ZERO],INDIGO)
	for j in 4:
		var t:=float(j)/3.0
		var loc:=Vector3(21-j*12,6-t*5,36-j*5)
		c.frame=Transform3D(Basis(Vector3.UP,-.51-.21*j).rotated(Vector3.RIGHT,-.21),loc)
		c.ball(Vector3(0,0,3),Vector3(16,6.4,51-6.1*j),[SEA,BLUE,IRIS,INDIGO][j])
		c.ball(Vector3(0,5,15),Vector3(6,2.7,30-4*j),[FOAM,SEA,Color("d8b6ff"),IRIS][j],Vector3(-.052,0,.08))
	c.frame=Transform3D.IDENTITY
	for j in 3:
		c.ball(Vector3(-13-j*15,11+j*5.7,63+j*16),Vector3.ONE*(5-j*.6),FOAM)
	c.ball(Vector3(-53,30,108),Vector3(7,5,15),AMBER,Vector3(-.59,-.41,0))
	return c.bake()

func tassel()->ArrayMesh:
	var c:=Clay.new()
	c.stroke([Vector3.ZERO,Vector3(-23,2,0),Vector3(-47,7,0),Vector3(-74,7,0),Vector3(-103,1,0),Vector3(-125,0,0)],
		[Vector2(21,11),Vector2(13,7),Vector2(9,5),Vector2(3,3),Vector2(2,2),Vector2.ZERO],BLUE,Vector3.BACK)
	for i in 2:
		c.ball(Vector3(-28-16*i,5.2+i*4,0),Vector3(3.2,8.5-i*2.7,14-i*4),AMBER,Vector3(0,0,-.15))
	c.emit=.21
	c.ball(Vector3(-103,1,0),Vector3(17,6.1,8),AMBER)
	c.ball(Vector3(-103,1,0),Vector3(6.1,16,6.1),AMBER)
	c.ball(Vector3(-103,1,0),Vector3(4.5,4.2,8.8),WHITE)
	return c.bake()

## A cap marks the last dangerous unit of a storm column. The two
## halves share a joint at the moving opening of the arch.
func cornice()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.19
	c.cylinder(Vector3(0,121,0),23,23,244,INDIGO,Vector3.ZERO,1.8)
	for i in 4:
		c.frame=Transform3D(Basis(Vector3.UP,i*TAU/4),Vector3.ZERO)
		c.box(Vector3(0,121,22),Vector3(16,244,8),3.7,STEEL)
		c.box(Vector3(0,121,24),Vector3(5,244,5),2,Color("bb6be8"))
	c.frame=Transform3D.IDENTITY
	for y in [13,111,225]:
		c.cylinder(Vector3(0,y,0),28,27,14,RED,Vector3.ZERO,3.8)
		c.cylinder(Vector3(0,y+2,0),28,30,8,AMBER,Vector3.ZERO,2.7)
	return c.bake()

func plume_tip()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.27
	c.cylinder(Vector3(0,48,0),32,35,37,RED,Vector3.ZERO,6,20)
	c.cylinder(Vector3(0,65,0),28,35,11,AMBER,Vector3.ZERO,3.4,20)
	c.cylinder(Vector3(0,33,0),39,33,14,CHERRY,Vector3.ZERO,3.1,20)
	for i in 7:
		c.frame=Transform3D(Basis(Vector3.UP,i*TAU/7),Vector3.ZERO)
		c.cylinder(Vector3(0,17,21),9,.8,31,AMBER,Vector3(-.27,0,0),1.2,8)
		c.cylinder(Vector3(0,11,23),6,.57,19,CREAM,Vector3(-.27,0,0),1,8)
	c.frame=Transform3D.IDENTITY
	c.box(Vector3(0,47,32),Vector3(23,23,4),1.8,INDIGO,Vector3(0,0,.79))
	c.emit=.52
	c.box(Vector3(0,47,35),Vector3(17,17,6),1.7,CHERRY,Vector3(0,0,.79))
	return c.bake()

func beacon()->ArrayMesh:
	var c:=Clay.new()
	c.cylinder(Vector3(0,-62,0),9,7,129,STEEL,Vector3.ZERO,2)
	c.cylinder(Vector3(0,1,0),9,13,15,AMBER,Vector3.ZERO,2)
	c.ball(Vector3(0,18,0),Vector3(13,21,13),SEA)
	c.ball(Vector3(0,21,0),Vector3(9,16,15),FOAM)
	for i in 3:
		c.ball(Vector3(-17-i*4.4,-5-12*i,0),Vector3(25,6.3,6.2),WHITE,Vector3(0,0,-.51+.21*i))
	return c.bake()

func shuttle()->ArrayMesh:
	var c:=Clay.new()
	c.cylinder(Vector3.ZERO,21,21,8,INDIGO,FACE,2.2,20)
	c.cylinder(Vector3(0,0,4),19,19,7,SEA,FACE,2.1,20)
	c.cylinder(Vector3(0,0,7),14,14,6,BLUE,FACE,1.7,20)
	c.emit=.4
	for j in [-1,1]:
		c.box(Vector3(0,5*j,12),Vector3(16,6.4,4),1.6,CREAM,Vector3(0,0,-.67*j))
	return c.bake()
