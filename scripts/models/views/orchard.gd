extends "res://scripts/models/views/studio.gd"

const GREEN:=[Color("52bb56"),Color("89cc35"),Color("95db5d")]
const PALE:=Color("e5c071")
const WARM:=Color("a2422d")

func sculpt()->void:
	village()
	canal()
	bees()
	grove()
	fair()
	cascade(Color("27c6d9"),Color("e8fffe"))

func door(x:float,y:float,z:float,height:float,hue:Color)->void:
	var r:=height*0.27
	var b:=height-r
	block(x,y+b*0.5,z,r*2,b,9,3,ROOT)
	plate(x,y+b,z,9,r,r,ROOT)
	block(x,y+b*0.5,z+5,r*1.52,b*0.96,9,3,hue)
	plate(x,y+b,z+5,9,r*0.78,r*0.78,hue)
	block(x,y+3,z+6,r*2.35,8,15,2,BEAM)
	if height<86:
		block(x,y+b*0.49,z+10,4,b*1.06,5,1,MILK)
		block(x,y+b*0.7,z+10,1.48*r,4,5,1,MILK)
	else:bead(Vector3(x-0.44*r,y+b*0.43,z+11),6,SUN,7)

func cottage(pos:Vector3,yaw:float,k:float,hue:Color)->void:
	c.frame=Transform3D(Basis(Vector3.UP,yaw).scaled_local(Vector3.ONE*k),pos)
	block(0,74,0,268,187,172,26,LINEN)
	block(0,31,0,276,24,181,6,PALE)
	block(0,146,0,288,26,187,8,ROOT)
	block(0,172,0,119,119,173,9,LINEN,PI*0.25)
	block(119,242,-6,37,140,43,6,BEAM)
	block(119,313,-6,49,22,55,4,ROOT)
	for s:int in [-1,1]:
		var a:=-0.65*s
		block(84*s,203,0,216,25,232,9,ROOT,a)
		for j in 4:
			block((28+44*j)*s,261-34*j,0,78,36,232,13,hue.lightened(0.06*(3-j)),a+0.12*s)
		for f:int in [-1,1]:
			block(117*s,97,82*f,17,142,21,5,BEAM)
		door(77*s,62,87,63,SEA)
		block(75*s,61,103,63,13,39,4,BEAM)
		for k2 in 4:
			dot((60+11*k2)*s,69,106,12,10,9,LEAF,0,8)
		for j in 3:
			bead(Vector3((63+15*j)*s,80+4*sin(j),111),8,[RUBY,MILK,SUN][j],7)
	block(0,277,0,51,32,237,14,RUBY)
	door(0,19,88,103,hue)
	plate(0,192,93,13,21,21,BEAM)
	plate(0,192,101,12,15,15,SEA)
	block(0,192,109,4,29,5,1,LINEN)
	block(0,192,109,29,4,5,1,LINEN)
	frame()

func village()->void:
	begin("hamlet")
	knoll(-100,0,-13,585,370,GREEN)
	knoll(221,-68,12,399,341,GREEN)
	alpine(-287,2,-99,339,PINE,LEAF)
	cottage(Vector3(-81,23,-24),0.38,1.21,RUBY)
	cottage(Vector3(188,-95,-9),-0.4,0.82,TEAL)
	trail(Vector3(-260,117,131),Vector3(339,83,98),87,13,[SUN,MILK,TEAL,RUBY])
	knoll(-121,-89,132,408,357,[LEAF,LIME,Color("98ce45")])

func canal()->void:
	begin("sluice")
	for s:int in [-1,1]:
		knoll(329*s,75,-111,296,394,GREEN)
		alpine(251*s,95,-101,233-45*s,PINE,LEAF)
		block(152*s,-149,1,91,493,177,22,STONE)
		for k in 6:
			block(s*152,56-k*78,2,105,73,184,9,PALE.darkened(k*0.039))
		block(s*152,96,0,130,38,207,8,LEAF)
	block(0,-95,87,476,57,38,9,ROOT)
	for j in 9:block(-214+j*53,-92,109,34,41,10,4,BEAM)
	knoll(347,-135,143,238,317,GREEN)
	begin("paddles")
	for j in 14:
		frame(Vector3.ZERO,Vector3(0,0,TAU*j/14))
		var full:=j%2==0
		block(0,89,-1,22 if full else 12,172,30,3,BEAM)
		block(0,162,8,52,24,88,5,PALE)
		block(0,136,42,76,23,21,3,ROOT)
		block(0,141,52,69,12,10,2,BEAM)
		if full:plate(0,136,60,8,6,6,SUN,7)
	frame()
	plate(0,0,12,88,36,38,ROOT)
	plate(0,0,61,16,29,35,SUN)
	plate(0,0,73,19,17,21,WARM,8)


func bloom(at:Vector3,k:float,tilt:float)->void:
	c.frame=Transform3D(Basis.from_euler(Vector3(-0.15,tilt*0.71,tilt)).scaled_local(Vector3.ONE*k),at)
	pile(0,81,0,202,9,13,LEAF)
	for s:int in [-1,1]:
		dot(s*36,73+24*s,0,54,23,13,LIME,s*0.46,9)
		dot(s*30,71+24*s,11,45,6,6,LEAF,s*0.46,8)
	for i in 12:
		var rot:=TAU*i/12.0
		dot(-sin(rot)*51,189+cos(rot)*51,4,18,35,11,SUN if i%2 else LIGHT,rot,9)
	dot(0,189,12,41,41,19,WARM,0,14)
	dot(0,189,21,32,32,16,Color("713734"),0,12)
	for i in 9:bead(Vector3(21*cos(i*0.698),189+21*sin(i*0.698),32),4.6,STONE,7)
	frame()

func bees()->void:
	begin("orchids")
	knoll(-140,-65,-150,422,348,GREEN)
	bloom(Vector3(55,-19,-69),1.53,-0.43)
	bloom(Vector3(-81,-38,0),1.11,0.12)
	bloom(Vector3(-201,-70,0),0.87,0.32)
	knoll(73,-144,67,429,343,[Color("7dba32"),LIME,LEAF])
	begin("apiary")
	knoll(16,-43,-65,462,376,GREEN)
	for s:int in [-1,1]:
		pile(118*s,91,0,270,9,16,BEAM)
		block(103*s,135,0,25,130,38,5,ROOT,0.21*s)
	block(0,45,0,286,35,131,8,BEAM)
	for j in 6:
		var r:=135.0-(j-1)*(j-1)*6.21
		dot(0,87+j*39,0,r,38,r*0.71,SUN.lerp(LIGHT,0.06*j),0,15)
	plate(0,116,95,17,31,34,BEAM)
	plate(0,116,106,9,23,24,INK)
	block(0,91,106,84,11,39,4,STONE)
	for j in 3:bead(Vector3(26*j-26,176+13*(j%2),87),10,PALE,8)
	for s:int in [-1,1]:
		dot(26*s,322,0,51,21,22,LIME,0.44*s)
		bloom(Vector3(s*166,-39,52),0.7+0.12*s,-0.27*s)

func grove()->void:
	begin("orchard")
	knoll(-71,10,-27,431,344,GREEN)
	for j in 4:
		var s:=1.01+sin(j*3.86)*0.22
		frame(Vector3(-307+j*168,-16-33*abs(j-1),23),Vector3(0,j*1.6,sin(j*2.7)*0.14))
		pile(0,67,0,245,15,23,ROOT)
		for i in 5:
			var a:=TAU*i/5
			dot(46*sin(a),160*s+18*sin(a*2),49*cos(a),68,92*s,67,Color("53ac32").lerp(LIME,i*0.112),0.1*sin(a),12)
		dot(0,227*s,0,81,87*s,84,LIME,0,13)
		for i in 11:
			var a:=i*1.75+0.2
			var x:=cos(a)*99
			var y:=164*s+sin(i*18.57)*55
			var z:=sin(a)*101
			dot(x,y,z,16,17,15,RUBY if j%2 else SUN,0,8)
			dot(x+5,y+16,z,12,6,4,LEAF,0.74,7)
	frame()
	knoll(-182,-127,113,479,329,[LEAF,LIME,Color("86ce43")])

func fair()->void:
	begin("passage")
	stones(217,107,13,PALE,132,BEAM)
	for s:int in [-1,1]:
		knoll(395*s,163,-142,241,453,GREEN)
		pile(285*s,247,-59,409,6,11,ROOT)
		bead(Vector3(285*s,456,-59),15,SUN)
		alpine(438*s,183,-51,196,PINE,LEAF)
	trail(Vector3(-285,444,-59),Vector3(285,444,-59),119,14,[SUN,RUBY,MILK,TEAL],ROOT,1.15)
	plate(0,213,101,17,50,53,ROOT)
	plate(0,213,113,14,43,46,SUN)
	for s:int in [-1,1]:dot(14*s,218,122,22,10,7,LEAF,s*0.79)
	for j in 13:
		var u:float=(j-6)/6.0
		dot(u*219,279-118*u*u,26,38,26+12*sin(j*6.67),49,LIME if j%2 else LEAF,0,8)
	begin("rivulet")
	for i in 4:
		var x:=i*63.0-96
		dot(x,28*cos(i*2.4),0,11+4*sin(i*2.4),31+17*cos(i*3.5),4,MILK,0,7)
