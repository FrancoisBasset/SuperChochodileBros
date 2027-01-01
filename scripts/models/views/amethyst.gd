extends "res://scripts/models/views/studio.gd"

const LILAC:=Color("d497ff")
const BLUE:=Color("4776ff")
const JADE:=Color("38edd8")
const LIMESTONE:=Color("6241a2")
const COBALT:=Color("204e94")
const GRANITE:=Color("372465")
const SHORE:=[GRANITE,COBALT,LIMESTONE]

func sculpt()->void:
	tower()
	gantry()
	grotto()
	flowers()
	gondola()
	beacon()

func spire(at:Vector3,h:float,tilt:float,hue:Color,swivel:=0.34)->void:
	var r:=h*0.19
	frame(at,Vector3(0,swivel,tilt))
	c.gloss=0.64
	c.emit=0.14
	pile(0,h*0.22,0,h*0.94,r,r*1.12,hue.darkened(0.23),2,6)
	pile(0,h*0.84,0,h*0.34,0.2,r*1.01,hue,0,6)
	c.emit=0.77
	var tint:=hue.lerp(MILK,0.47)
	sleeve(Vector3(0,h,1),Vector3(-r*0.11,h*0.69,0.989*r),0.4,r*0.13,tint,0,4)
	sleeve(Vector3(-r*0.11,h*0.69,0.989*r),Vector3(0,h*0.33,r*1.02),r*0.13,0.4,tint,0,4)
	c.emit=0.27
	c.gloss=0.17
	frame()

func tower()->void:
	begin("prisms")
	knoll(0,-24,-138,499,435,SHORE)
	for j in 9:
		var b:=float(j-4)
		var high:=420+101*cos(3.21*j)-55*absf(b)
		var p:=Vector3(67*b,0,32*cos(j*2.7))
		spire(p,high,-b*0.14,[LILAC,BLUE,JADE,TEAL][j%4],(j-2.0)*0.43)
	knoll(-26,-71,137,374,297,SHORE)
	begin("stalactites")
	for i in 12:
		var x:=(i-5.0)*71
		var b:=80+112*sin(i*3.86)
		var w:=58.0+30*cos(i*3.11)
		var h:=476-b
		pile(x,453-h/2,0,h,w,0.3,LIMESTONE.lerp(GRANITE,i*0.067),0,6)
		pile(x,427-h/2,44,h,w*0.41,1.3,COBALT.lerp(BLUE,i*0.05),0,5)
		pile(x,b+34,8,194,41,0.33,LILAC.lerp(FRESH,i/11.0),0,6)
	block(-45,571,-72,871,491,177,49,GRANITE)

func gantry()->void:
	begin("lift_bridge")
	for s:int in [-1,1]:
		var x:=s*236
		for i in 5:
			var j:=315-i*167
			block(x,j,-37,189,19,162,4,BEAM)
			block(x,j,22,22,243,21,3,ROOT,0.71)
			block(x,j,22,22,243,21,3,ROOT,-0.71)
			plate(x,j,38,19,13,16,BRASS,8)
		for f:int in [-1,1]:
			block(x+86*f,-86,51,26,919,31,6,BEAM)
		plate(x,363,43,26,64,69,ROOT)
		plate(x,363,59,23,48,57,BRASS)
		plate(x,363,74,18,24,24,GRANITE)
		block(x-s*55,30,53,8,668,6,1,INK)
	block(0,414,51,803,16,19,3,INK)
	block(0,269,84,906,42,41,4,ROOT)
	block(0,287,92,945,21,46,3,BEAM)
	for i in 14:
		block(-421+i*67,269,114,42,61,13,3,COBALT)
		plate(-421+i*67,266,126,9,10,8,SUN,7)
	knoll(-301,-89,157,251,322,SHORE)
	knoll(301,-44,157,264,298,SHORE)
	begin("cabin")
	block(0,0,0,333,161,121,7,COBALT)
	for j in 8:block((j-3.5)*41,1,61,29,116,16,3,JADE if j==5 else GRANITE)
	for s:int in [-1,1]:
		block(0,72*s,0,386,26,161,7,BEAM)
		plate(127*s,-89,67,37,29,34,ROOT)
		plate(127*s,-89,88,18,21,25,SUN)
	for j in 7:spire(Vector3((j-3)*34,81,0),101+43*sin(j*3.74),-0.18*(j-3),FRESH if j%2 else LILAC)
	begin("cable")
	block(0,0,0,1761,11,16,3,INK)

func grotto()->void:
	begin("gallery")
	for j in 4:
		var x:=float(j-2)*219+113
		frame(Vector3(x,94+38*sin(j*2.17),31*j),Vector3(0,0,-0.11*sin(j*2.17)))
		stones(106,39,9,COBALT,102,GRANITE)
		plate(0,112,64,27,19,23,BLUE)
		block(0,131,0,248,39,126,6,LIMESTONE)
		block(0,158,0,249,24,137,6,GRANITE)
		for f in 7:
			pile(-93+28*f,178,53,59,5,7,COBALT,1,7)
		block(0,201,57,253,16,19,4,LILAC)
	frame()

func flowers()->void:
	begin("mushrooms")
	knoll(-36,-21,-21,391,455,SHORE)
	for i in 7:
		var b:=i-3
		var s:=1.04+sin(i*7.9)*0.57
		var h:=s*171
		var x:=87*b
		var z:=51*sin(i*7.3)
		frame(Vector3(x,-51+34*sin(i),z),Vector3(0,0,0.31*cos(i*62)))
		knot([Vector3(0,-74,0),Vector3(33,0,0),Vector3(34,h*0.45,0),Vector3(-3,h,0)],[49*s,34*s,16*s,21*s],BLUE)
		c.emit=0.68
		dot(0,h,0,94*s,21*s,88*s,FRESH,0,12)
		c.emit=0.36
		dot(0,h+11,0,98*s,57*s,93*s,LILAC if i%2 else BLUE,0,12)
		c.emit=0.86
		for j in 4:dot((j-1.5)*32*s,h+(31+11*sin(j*6.86))*s,68*s,14*s,12*s,11*s,FRESH,0,8)
		c.emit=0.04
	frame()

func gondola()->void:
	begin("ore")
	knoll(0,-37,-109,332,416,SHORE)
	for j in 4:
		var x:=144*(j-1.5)
		var h:=211+71*cos(j*7.44)
		pile(x,31,49,h*1.76,57,108,COBALT,2,7)
		pile(x,0.85*h,44,33,78,71,LILAC,2,9)
		for i in 3:
			spire(Vector3(x+29*(i-1),h*0.9,42),99+47*cos(6.32+j+i*2.07),0.31*(1-i),BLUE.lerp(JADE,float(i)/2))
	knoll(127,-62,117,344,374,SHORE)

func beacon()->void:
	begin("beacon")
	knoll(35,-21,-123,439,396,SHORE)
	for j in 3:
		pile(0,35*j-16,0,39,193-j*19,209-j*19,COBALT if j!=1 else LIMESTONE,7,11)
	for s:int in [-1,1]:
		sleeve(Vector3(76*s,47,0),Vector3(151*s,166,0),76,32,GRANITE,6,7)
		sleeve(Vector3(151*s,166,0),Vector3(133*s,282,0),32,0,LILAC,0,7)
		plate(132*s,149,41,22,31,31,BRASS)
		plate(132*s,149,53,11,24,23,FRESH)
	begin("bead")
	gem(Vector3.ZERO,Vector3(91,161,11),JADE)
