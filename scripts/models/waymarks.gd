extends RefCounted

## Each marker has its own outline. The tall double arch always means the
## end of a route. A small horseshoe is a shortcut, a crescent a secret.
const FACE:=Vector3(PI*0.5,0,0)
const GOLD:=Color("ffb211")
const HONEY:=Color("ffde54")
const COPPER:=Color("c25b31")
const WOOD:=Color("a44e2f")
const TWINE:=Color("ffe982")
const INK:=Color("28204c")
const LIGHT:=Color("fffbd6")
const GEM:=Color("7dffec")
const TEAL:=Color("09998d")
const INDIGO:=Color("49368d")
const SKY:=Color("39b5ff")

func pennant(active:bool)->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.25
	c.cylinder(Vector3(0,6,0),25,29,12,INK,Vector3.ZERO,3.8,14)
	c.cylinder(Vector3(0,13,0),19,24,7,GOLD,Vector3.ZERO,1.9,14)
	c.cylinder(Vector3(0,69,0),4,5.4,116,INK,Vector3.ZERO,1.9,11)
	c.cylinder(Vector3(-.6,69,2),3.2,3.9,114,TWINE,Vector3.ZERO,1.4,11)
	var tint:=TEAL if active else INDIGO
	c.cylinder(Vector3(0,23,0),9,15,18,tint,Vector3.ZERO,1.65,14)
	c.ball(Vector3(0,128,0),Vector3.ONE*11,GOLD,Vector3.ZERO,12,8)
	c.ball(Vector3(0,128,6),Vector3(6,7,5),GEM if active else LIGHT,Vector3.ZERO,11,7)
	for y in [32,119,74]:
		c.cylinder(Vector3(0,y,0),7,8,7,GOLD,Vector3.ZERO,1.6,10)
	for side:int in [-1,1]:
		var radius:=14 if active else 9
		c.ball(Vector3(side*12,19,3),Vector3(6,radius,6),tint,Vector3(0,0,-.8*side),9,6)
	return c.bake()

func flag(active:bool)->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.068
	var cloth:=Color("16c98a") if active else Color("6264ba")
	var seam:=Color("eaff84") if active else Color("b8e3ff")
	var shade:=TEAL if active else INK
	# The flag has a separate pivot for the wind animation.
	for side:int in [-1,1]:
		var spine:=PackedVector3Array()
		var rr:=PackedVector2Array()
		var rail:=PackedVector3Array()
		var hem:=PackedVector2Array()
		for j in 17:
			var u:=float(j)/16
			var x:=4+u*71
			var height:=19+u*4
			var trim:=smoothstep(.59,1,u)*18
			var base:=Vector3(x,7*sin(4*u)+2*u,7*sin(7*u))
			spine.append(base+Vector3.UP*side*(height+trim)/2)
			rr.append(Vector2(2.4,.51+(height-trim)/2))
			rail.append(base+Vector3.UP*side*(height-1.6))
			hem.append(Vector2.ONE*1.95)
		c.stroke(spine,rr,cloth if side==1 else cloth.lerp(shade,.21),Vector3.BACK,8)
		c.stroke(rail,hem,seam,Vector3.BACK,6)
	c.gloss=.22
	if active:
		c.box(Vector3(23,5,11),Vector3(14,6,5),2.1,LIGHT,Vector3(0,0,-.76))
		c.box(Vector3(34,9,10),Vector3(22,6,4),1.81,LIGHT,Vector3(0,0,.98))
	else:
		c.box(Vector3(28,6,10),Vector3(17,17,5),2.11,LIGHT,Vector3(0,0,PI*.25))
		c.box(Vector3(28,6,13),Vector3(8,8,4),1.76,SKY,Vector3(0,0,PI*.25))
	return c.bake()

func board()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.13
	c.box(Vector3(0,28,-7),Vector3(13,59,15),3.6,WOOD,Vector3(0,0,-.09))
	c.box(Vector3(0,39,-3),Vector3(66,39,12),5,INK,Vector3(0,0,.05))
	for k in 2:
		c.box(Vector3(1,29+k*19,0),Vector3(63,18,11),3.63,Color("d37532") if k else WOOD,Vector3(0,0,.05))
	c.box(Vector3(-2,39,7),Vector3(33,8,4),1.75,LIGHT,Vector3(0,0,.05))
	for k in [-1,1]:
		c.box(Vector3(11,39+7*k,7),Vector3(21,8,5),2,LIGHT,Vector3(0,0,-k*.68))
		for y in [30,49]:
			c.ball(Vector3(k*27,y,6),Vector3.ONE*2.7,TWINE,Vector3.ZERO,7,5)
	return c.bake()

func arch(id:int)->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.19
	var base:Color=[Color("2460b7"),INDIGO,TEAL][id]
	var color:Color=[SKY,Color("bf67ff"),GOLD][id]
	var peak:Color=[GEM,Color("ff95e3"),TWINE][id]
	var path:=PackedVector3Array()
	var rr:=PackedVector2Array()
	for i in 23:
		var a:=PI*i/22
		path.append(Vector3(-41*cos(a),61+46*sin(a),0))
		rr.append(Vector2(9,12))
	path.insert(0,Vector3(-41,9,0))
	rr.insert(0,Vector2(12,13))
	path.append(Vector3(41,9,0))
	rr.append(Vector2(12,13))
	c.stroke(path,rr,base,Vector3.BACK,12)
	for i in path.size():
		path[i].z+=8
		rr[i]=Vector2(2.7,5)
	c.stroke(path,rr,color,Vector3.BACK,8)
	c.cylinder(Vector3(0,2,0),53,59,9,INK,Vector3.ZERO,4,22)
	c.cylinder(Vector3(0,6,0),48,53,8,base,Vector3.ZERO,3,22)
	c.cylinder(Vector3(0,10,0),37,41,4,peak,Vector3.ZERO,1.65,22)
	for side:int in [-1,1]:
		var x:=side*41
		c.cylinder(Vector3(x,20,0),10,16,24,base,Vector3.ZERO,2,9)
		for y in [31,63]:
			c.cylinder(Vector3(x,y,0),12,14,7,peak,Vector3.ZERO,2,10)
		c.box(Vector3(x,47,10),Vector3(9,9,5),1.8,peak,Vector3(0,0,PI*.25))
		for j in 4:
			var a:=PI*(.51+side*.079*(j+1))
			var p:=Vector3(cos(a)*41,61+46*sin(a),9.2)
			c.ball(p,Vector3.ONE*3.8,peak,Vector3.ZERO,7,5)
		if id==2:
			for j in 3:
				var p:=Vector3(side*(34+2*j),86+8*j,-3)
				var turn:=Vector3(0,0,side*(.29+j*.31))
				c.ball(p,Vector3(10,22,6),Color("fffbe6").lerp(GOLD,j*.26),turn,11,7)
	if id==1:
		for i in 2:
			var radius:=14-i*4
			c.cylinder(Vector3(i*5,110+i*4,11+i*3),radius,radius,5,peak if i==0 else INDIGO,FACE,1.7,17)
	else:
		c.box(Vector3(0,108,9),Vector3(24,24,17),5.5,base,Vector3(0,0,.785))
		c.box(Vector3(0,108,16),Vector3(18,18,11),5,peak,Vector3(0,0,.785))
	c.emit=.36
	c.cylinder(Vector3(0,54,-7),40,40,9,base.darkened(.42),FACE,2,27)
	for k in 4:
		var r:=38-3*k
		c.cylinder(Vector3(0,60+k*.27,-5+k*1.2),r,r,8,color.lerp(base,.21*k),FACE,2,26)
	c.gloss=.32
	c.cylinder(Vector3(0,59,0),26,26,8,INK,FACE,2,26)
	return c.bake()

func star()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.42
	var shape:=PackedVector3Array()
	var rr:=PackedVector2Array()
	for i in 5:
		c.frame=Transform3D(Basis(Vector3.BACK,TAU*i/5),Vector3.ZERO)
		c.stroke([Vector3(0,4,0),Vector3(0,12,0),Vector3(0,25,0),Vector3(0,29,0),Vector3(0,30,0)],
			[Vector2(15,9),Vector2(13,8),Vector2(5,5),Vector2(3.2,3.0),Vector2.ZERO],GOLD,Vector3.RIGHT,12)
		c.stroke([Vector3(0,3,2),Vector3(0,12,2),Vector3(0,24,3),Vector3(0,27,3)],
			[Vector2(12,9),Vector2(10,8),Vector2(3,5),Vector2.ZERO],HONEY,Vector3.RIGHT,11)
		var side:=Vector3(-8,21,0)
		shape.append(c.frame*Vector3(0,27,0))
		shape.append(c.frame*side)
		shape.append(c.frame*Vector3(-10,14,0))
		shape.append(c.frame*Vector3(-18,14,0))
		for k in 4:rr.append(Vector2.ONE*2.7)
	c.frame=Transform3D.IDENTITY
	shape.append(shape[0])
	rr.append(rr[0])
	c.stroke(shape,rr,COPPER,Vector3.BACK,7)
	c.ball(Vector3(0,0,6),Vector3(14,14,7),HONEY,Vector3.ZERO,15,9)
	c.emit=.39
	c.box(Vector3(0,0,12),Vector3(12,12,5),2.43,LIGHT,Vector3(0,0,PI*0.25))
	return c.bake()
