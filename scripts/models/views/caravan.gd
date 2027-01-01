extends "res://scripts/models/views/studio.gd"

const CLAY:=Color("ca673c")
const DUST:=Color("f9a35a")
const IVORY:=Color("ffe07b")
const TURQUOISE:=Color("1c9898")
const MARINE:=Color("195776")
const CERISE:=Color("b2314a")
const IRISES:=Color("5947a1")
const FIG:=Color("328059")
const SAND:=[Color("fea965"),Color("e58745"),Color("ffe07d")]
const CORNER:=Vector3(0,PI*0.25,0)

func sculpt()->void:
	minarets()
	sphinx()
	dunes()
	acacia()
	souk()
	mechanism()

func turret(at:Vector3,s:float,roof:Color)->void:
	c.frame=Transform3D(Basis.IDENTITY.scaled_local(Vector3.ONE*s),at)
	pile(0,92,0,436,61,97,DUST,2,12)
	pile(0,247,0,55,72,78,CLAY,6,12)
	pile(0,288,0,28,82,76,LINEN,4,12)
	pile(0,318,0,58,66,69,IVORY,3,12)
	pile(0,355,0,28,84,86,CLAY,3,12)
	for i in 12:
		var rot:=Basis(Vector3.UP,TAU*i/12)
		var prev:=c.frame
		c.frame=prev*Transform3D(rot,Vector3.ZERO)
		block(0,318,63,18,37,8,2,MARINE)
		plate(0,335,63,9,10,10,MARINE,7)
		block(0,202,72,18,18,12,2,TURQUOISE,PI*.25)
		c.frame=prev
	dot(0,387,0,86,74,86,roof,0,16)
	pile(0,447,0,79,6,54,roof)
	pile(0,477,0,81,2,6,SUN,1,7)
	bead(Vector3(0,484,0),14,IVORY)
	frame()

func minarets()->void:
	begin("citadel")
	knoll(5,-16,-152,517,419,SAND)
	turret(Vector3(-202,-12,-148),0.76,TURQUOISE)
	turret(Vector3(208,-69,-104),1.02,SUN)
	turret(Vector3(-34,-43,-139),0.87,CERISE)
	block(0,8,0,479,329,146,21,DUST)
	block(0,161,0,477,23,163,6,CLAY)
	for j in 17:
		block((8-j)*28,173,0,19,44,154,5,IVORY)
	for j in 3:
		var x:=(j-1)*127
		plate(x,62,81,24,44,44,CLAY)
		block(x,18,77,88,103,23,3,CLAY)
		plate(x,62,93,15,32,31,MARINE)
		block(x,26,92,63,91,16,2,MARINE)
	knoll(-86,-88,143,471,391,SAND)

func sphinx()->void:
	begin("scarab")
	knoll(-47,24,-73,432,393,SAND)
	block(0,11,0,392,124,193,17,CLAY)
	for s:int in [-1,1]:
		block(s*191,144,0,84,321,121,13,STONE,s*0.14)
		pile(170*s,319,0,86,0,73,SUN,1,4)
		plate(121*s,224,69,43,122,128,TURQUOISE,13)
		for j in 5:
			var a:=-s*(0.39+j*0.38)
			var r:=116.0
			block(117*s-r*sin(a),207+r*cos(a),103,51,255-17*j,22,10,IVORY if j%2==0 else TURQUOISE,a)
		block(s*237,22,82,139,92,249,21,DUST)
		for j in 3:
			dot((195+j*41)*s,14,193,24,46,41,IVORY,-0.06*s,8)
	plate(0,222,132,81,112,113,CLAY)
	plate(0,222,161,63,98,93,SUN)
	for s:int in [-1,1]:
		dot(s*36,199,196,40,67,28,TURQUOISE,0.12*s)
		dot(s*15,260,184,39,26,28,MARINE,0,9)
		curve([Vector3(s*11,275,166),Vector3(s*43,326,168),Vector3(s*21,366,171)],[9,9,5],MARINE)
		bead(Vector3(s*23,366,171),13,IVORY)
	pile(0,230,224,113,2,9,SUN)
	plate(0,392,167,42,49,41,SUN)
	plate(0,392,191,22,37,41,CERISE)
	knoll(-73,-97,213,399,317,SAND)

func pyramid(x:float,y:float,z:float,h:float,angle:float)->void:
	frame(Vector3(x,y,z),Vector3(0,angle,0))
	for j in 9:
		var r:=(9-j)*h/6.7
		c.cylinder(Vector3(0,h*j/9,0),r-h/6.7,r,h/9+7,DUST.lerp(CLAY,0.31*(j%3)),CORNER,4,4)
	c.cylinder(Vector3(0,0.85*h,0),0,h*.296,h*0.22,IVORY,CORNER,0.5,4)
	frame()

func dunes()->void:
	begin("pyramids")
	knoll(-128,39,-122,472,391,SAND)
	pyramid(-189,18,-133,418,-0.33)
	pyramid(159,-21,94,241,0.48)
	knoll(9,-106,153,622,422,[DUST,CLAY,IVORY])
	begin("sandstone")
	knoll(0,-62,-6,391,321,SAND)
	for j in 4:
		var x:=(j-1.42)*122
		var h:=290.0+126*sin(1.7+j*3.84)
		var s:=0.85+cos(3*j)*0.29
		frame(Vector3(x,-94,32*sin(j)),Vector3(0,0,0.09*sin(3.47*j)))
		for i in 8:
			var r:=104*s*(1.0-i*0.081)
			pile(0,(i+0.5)*h/8,0,h/8+9,r*0.89,r,[CLAY,DUST,STONE][i%3],7,8)
		pile(-2,h,0,37,78*s,63*s,CLAY,6,8)
		pile(-7,h+19,0,26,71*s,74*s,IVORY,7,8)
	frame()
	knoll(-182,-71,143,338,337,SAND)

func acacia()->void:
	begin("oasis")
	knoll(92,-36,-52,438,335,SAND)
	for j in 4:
		var x:=(j-1.5)*159
		var h:=264.0+49*sin(1+j*1.1)
		frame(Vector3(x,-83,9*j),Vector3(0,0,0.26*(1.5-j)))
		for i in 8:pile(0,h*(i+0.5)/8,0,h/8+17,21-i*0.86,17-i*0.76,BEAM.lerp(CLAY,i*0.071),8,9)
		for i in 8:
			var a:=i*1.97
			var f:=Vector3(cos(a),0,sin(a))
			knot([Vector3(0,h,0),f*46+Vector3.UP*(h+46),f*112+Vector3.UP*(h+26),f*128+Vector3.UP*(h-45)],[6,22,29,1],FIG.lerp(LIME,i*0.082),0.36,Vector3.BACK,7)
		for k in 3:bead(Vector3(17*k-16,h-19+9*sin(k*2),19),17,ROOT,8)
	frame()
	knoll(-53,-104,85,389,328,[FIG,LEAF,LIME])

func souk()->void:
	begin("souk")
	knoll(-94,-12,-122,494,397,SAND)
	turret(Vector3(48,-6,-137),0.71,IRISES)
	for j in 3:
		var x:=(j-1)*218
		var y:=12+44*sin(j*2.7)
		var z:=19+j*47
		var tone:Color=[CERISE,TEAL,IRISES][j]
		frame(Vector3(x,y,z),Vector3(0,(1-j)*0.34,0))
		block(0,-49,0,209,221,117,6,CLAY)
		pile(0,138,0,243,3,6,ROOT,0,7)
		bead(Vector3(0,260,0),11,SUN)
		for s:int in [-1,1]:pile(s*93,89,56,186,5,8,ROOT)
		for i in 9:
			var color:Color=tone if i%2==0 else LINEN
			var a:=26*(i-4)
			var b:=float(226-abs(i-4)*12)
			block(a,b,0,28,23,241,7,color,0.42*signf(4-i))
			dot(a,b-14,113,14,27,9,color,0,8)
		for i in 13:
			var k:=(i%7)-3
			bead(Vector3(22*k,56+floorf(i/7.0)*23,43),14,LIME if j==1 else RUBY,8)
	frame()
	trail(Vector3(-368,273,0),Vector3(358,272,124),91,19,[CERISE,SUN,TEAL,MILK])
	knoll(-121,-119,187,479,327,SAND)

func mechanism()->void:
	begin("cadran")
	knoll(0,18,0,431,343,SAND)
	stones(217,85,11,CLAY,132,DUST)
	plate(0,27,0,76,167,179,IVORY,21)
	plate(0,27,43,42,146,159,MARINE,21)
	for i in 12:
		var a:=i*TAU/12
		block(127*sin(a),127*cos(a)+27,68,16,24,9,4,IVORY,a*-1)
	plate(0,26,88,59,38,38,CERISE)
	begin("dial")
	for j in 4:
		frame(Vector3.ZERO,Vector3(0,0,TAU*j/4))
		block(0,87,0,18,192,15,6,IVORY)
		pile(0,158,0,59,0,27,CLAY,0,4)
	frame()
	plate(0,0,7,33,26,31,SUN)
