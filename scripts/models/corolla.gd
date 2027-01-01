extends RefCounted

## In a plane facing the camera. Two rings of overlapping petals turn
## against one another, and a separate yellow stamen aims the launch.
func petals(variant:int)->ArrayMesh:
	var c:=Clay.new()
	var outside:=[Color("f63c67"),Color("8254ee"),Color("1899dd")][variant] as Color
	var inside:=[Color("ff9454"),Color("e954ca"),Color("30efdf")][variant] as Color
	c.gloss=.25
	c.ball(Vector3(0,0,-13),Vector3(56,56,24),Color("197877"),Vector3.ZERO,24)
	for i in 12:
		var a:=i*TAU/12
		c.frame=Transform3D(Basis(Vector3.BACK,a),Vector3.ZERO)
		c.emit=0
		var petal:Color=inside if i%2 else outside
		c.ball(Vector3(0,60,-2),Vector3(18,30,12),petal,Vector3(0.33,0,.063),11,9)
		c.emit=.22
		c.ball(Vector3(0,63,10),Vector3(3.2,17,2.4),inside.lightened(.47),Vector3(.32,0,.063),7,5)
		c.ball(Vector3(0,82,12),Vector3.ONE*4.4,Color("fffde3"),Vector3.ZERO,7,5)
	c.frame=Transform3D.IDENTITY
	c.emit=0
	var face:=Vector3(PI/2,0,0)
	c.cylinder(Vector3(0,0,8),53,49,22,Color("6c285e"),face,6,36)
	c.cylinder(Vector3(0,0,17),51,52,16,Color("ffb516"),face,6,36)
	c.cylinder(Vector3(0,0,21),43,44,12,Color("432852"),face,4,36)
	c.ball(Vector3(0,0,16),Vector3(41,42,12),Color("662763"),Vector3.ZERO,24,10)
	for i in 12:
		var a:=TAU*i/12
		c.ball(Vector3(cos(a)*47,sin(a)*47,26),Vector3.ONE*3.1,Color("fffcd0"),Vector3.ZERO,8,6)
	return c.bake()

func calyx()->ArrayMesh:
	var c:=Clay.new()
	for i in 8:
		c.frame=Transform3D(Basis(Vector3.BACK,i*PI/4),Vector3.ZERO)
		c.ball(Vector3(-5,58,-16),Vector3(21,46,9),Color("16796e"),Vector3(0,-.24,.26),12,7)
		c.ball(Vector3(-9,69,-11),Vector3(14,32,8),Color("74e354"),Vector3(0,-.24,.26),11,7)
		c.ball(Vector3(-10,72,-3),Vector3(2.6,23,2),Color("dbffa9"),Vector3(0,-.24,.32),9,5)
	return c.bake()

func pointer()->ArrayMesh:
	var c:=Clay.new()
	c.ball(Vector3(66,0,24),Vector3(30,18,14),Color("8a3743"))
	c.emit=.34
	c.ball(Vector3(70,0,29),Vector3(28,15,12),Color("ffbd28"))
	c.cylinder(Vector3(97,0,24),5,27,42,Color("8c3438"),Vector3(0,0,-PI/2),3.7,8)
	c.cylinder(Vector3(100,0,29),4,24,44,Color("ffbb22"),Vector3(0,0,-PI/2),3,8)
	for s in [-1,1]:
		c.box(Vector3(93,8*s,49),Vector3(24,7,5),2,Color("ffffe0"),Vector3(0,0,-0.79*s))
	return c.bake()

