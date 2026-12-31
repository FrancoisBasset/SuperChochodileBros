extends "res://scripts/models/masters/carver.gd"
const SKY:=Color("2b8bed")
const SNOUT:=Color("58bdff")
const OCEAN:=Color("2a479b")
const SHADE:=Color("cac9ff")
const BLUE:=Color("0577cc")
const MOUTH:=Color("650e42")
const ROSE:=Color("ff385b")

func clouds(p:Vector3,r:float,hue:Color)->void:
	c.gloss=0.16
	for j in 3:
		var t:=float(j-1)
		var pin:=p+Vector3(t*r,r*(-0.19*absf(t)+0.4),0)
		dot(pin.x,pin.y,pin.z,r,r*(1.34-0.44*absf(t)),r,hue,t*0.68,13)

func sculpt()->void:
	joint("body",Vector3(0,98,1))
	c.gloss=0.36
	curve([Vector3(-19,-54,-40),Vector3(1,-49,-8),Vector3(21,-40,26),Vector3(31,-19,41),Vector3(25,11,34),Vector3(4,26,13),Vector3(-9,55,14),Vector3(-11,79,10)],[17,28,34,41,43,41,38,33],SKY,1,Vector3.RIGHT,18)
	oval(Vector3(12,-5,39),Vector3(37,54,31),SKY,Vector3(0.25,0,0.12),18)
	for j in 7:
		var a:=(j-3)*0.41
		var thick:=cos(a)
		var p:=Vector3(14+14*thick,-4+50*sin(a),40+28*thick)
		oval(p,Vector3(33-7*absf(a),14,11),Color("ffc579"),Vector3(-a,0,0),15)
		oval(p+Vector3(0,2,2),Vector3(32-7*absf(a),12.8,11),MILK,Vector3(-a,0,0),15)
	for j in 12:
		var a:=j*TAU/12
		dot(56*sin(a),-48+3*cos(a*3),31+45*cos(a),20,17,17,SNOW if j%3 else SHADE,0.4,12)
	for s:int in [-1,1]:
		joint("wing%d"%s,Vector3(32*s,5,-12))
		for i in 6:
			var p:=Vector3(s*(41+12*i),10+i*17,-28-8*i)
			curve([Vector3.ZERO,Vector3(s*(21+i*6),24+i*6,-15),p*0.91,p+Vector3(s*22,13,-13)],[11,22-i,9,0],SKY.lerp(SNOW,0.57+i*0.074),0.42,Vector3.BACK,10)
		clouds(Vector3(s*22,10,3),17,SKY)
		joint("hand%d"%s,Vector3(s*26,11,23))
		curve([Vector3.ZERO,Vector3(s*33,-1,22),Vector3(s*57,-13,34),Vector3(s*63,-23,54)],[17,16,14,16],BLUE,1.0,Vector3.UP)
		clouds(Vector3(s*39,-5,27),11,SNOW)
		var arm:=Vector3(s*65,-24,49)
		bead(arm,17,SKY)
		for j in range(-1,2):
			var base:=arm+Vector3(j*11,-2,7)
			bead(base,8.5,SKY)
			curve([base,base+Vector3(j*4,-3,9),base+Vector3(j*5,-16,11)],[7,6,0],SUN,1,Vector3.RIGHT)
	joint("tail",Vector3(0,-53,-28))
	curve([Vector3.ZERO,Vector3(36,-8,-24),Vector3(76,6,-41),Vector3(110,-7,-43),Vector3(122,-28,-33)],[28,26,24,21,19],SKY,1.0,Vector3.BACK,15)
	clouds(Vector3(77,18,-39),14,SKY)
	joint("tip",Vector3(122,-28,-33),"tail")
	curve([Vector3.ZERO,Vector3(7,2,29),Vector3(23,23,58),Vector3(22,39,66),Vector3(12,65,58),Vector3(8,83,56)],[19,19,17,15,12,8],SKY,1.0,Vector3.RIGHT,14)
	clouds(Vector3(14,86,52),13,SNOW)
	for j in 3:
		curve([Vector3(12,89,51),Vector3(4+j*9,108,52),Vector3(14+j*11,113,49),Vector3(17+j*15,134+j*7,46)],[11,11,7,0],SNOW,0.6)
	joint("head",Vector3(-8,66,34))
	oval(Vector3(0,4,-2),Vector3(52,44,49),SKY,Vector3.ZERO,19,0.91)
	oval(Vector3(0,13,-25),Vector3(57,52,48),SNOW,Vector3.ZERO,19,0.89)
	dot(0,-19,48,29,18,37,MOUTH)
	oval(Vector3(0,-3,51),Vector3(35,21,48),SKY,Vector3.ZERO,16,0.79)
	for s:int in [-1,1]:
		dot(21*s,-2,54,22,17,34,SNOUT,0.27*s,15)
		for k in 4:
			plumes(Vector3(17*s,32,-3),Vector3((39+10*k)*s,70-3*k,-98+k*9),14,0.6,SNOW,Vector3.RIGHT)
			var p:=Vector3(37*s,21-13*k,0)
			curve([p,p+Vector3(25*s,6,-7),p+Vector3((34+k*6)*s,14,-38),p+Vector3((62-k*4)*s,25,-57)],[10,14,10,0],SHADE.lerp(SNOW,0.21*(k+1)),0.9,Vector3.RIGHT)
		c.gloss=0.49
		curve([Vector3(s*24,25,11),Vector3(s*34,58,8),Vector3(s*46,76,-14),Vector3(s*69,88,-35),Vector3(s*70,111,-39)],[12,10,8,7,0],SUN,1.0,Vector3.BACK,11)
		curve([Vector3(35*s,55,9),Vector3(53*s,62,11),Vector3(61*s,70,7)],[7,5,0],SUN)
		for j in 3:
			sleeve(Vector3((24-j*2)*s,-14,78-11*j),Vector3((24-j*2)*s,-32+3*j,82-11*j),5-j,0.4,SNOW,0.2,9)
		dot(15*s,2,91,16,12,12,SNOUT)
		dot(14*s,4,101,5,4,3,OCEAN,s*0.49)
	eyes(25,19,44,1.31,Color("53dafa"),SNOW,0.51)
	badge(Vector3(0,36,47),11,TEAL)
	joint("jaw",Vector3(0,-31,47),"head")
	dot(0,0,13,28,11,35,SNOW)
	dot(0,7,13,25,7,32,MOUTH)
	dot(0,10,25,17,6,18,ROSE)
	for s:int in [-1,1]:
		sleeve(Vector3(s*19,3,33),Vector3(19*s,17,36),4,0.34,SNOW,0.2,9)
	for s:int in [-1,1]:
		joint("wisp%d"%s,Vector3(21*s,-3,84),"head")
		c.gloss=0.59
		var p:=Vector3(45*s,23,9)
		curve([Vector3.ZERO,Vector3(14*s,2,12),p,p+Vector3(28*s,-7,-18),p+Vector3(48*s,10,-22),p+Vector3(37*s,21,-40),p+Vector3(20*s,6,-47)],[3.3,3.8,3.56,3.1,2.4,1.8,0],SUN,1.0,Vector3.BACK,9)

