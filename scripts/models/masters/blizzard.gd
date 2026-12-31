extends "res://scripts/models/masters/carver.gd"
const SKY:=Color("e3eaff")
const SHADE:=Color("a2aff5")
const BLUE:=Color("2870c8")
const MARINE:=Color("102761")
const ICE:=Color("2ac6ff")
const AQUA:=Color("62e5ff")

func locks(p:Vector3,r:float,count:int,high:float,down:float,hue:Color)->void:
	for j in count:
		var rot:=Basis(Vector3.UP,j*TAU/count)
		c.frame=Transform3D(rot,p+rot*Vector3(0,0,r))
		# Triangular clumps keep the silhouette sharp on the snowy backdrop.
		var tail:=Vector3(-7+j%3*8,-down-j%2*13,high+3*(j%3))
		curve([Vector3.ZERO,Vector3(4,-3,high*0.52),tail*0.68,tail],[8,10,9,0],hue.lerp(SHADE,0.12*(j%3)),1.71,Vector3.RIGHT,8)
	frame()

func sculpt()->void:
	joint("body",Vector3(0,103,0))
	oval(Vector3.ZERO,Vector3(77,77,69),SHADE,Vector3.ZERO,23)
	oval(Vector3(0,12,9),Vector3(79,76,71),SKY,Vector3.ZERO,20)
	locks(Vector3(0,-29,-3),52,14,16,34,SHADE)
	locks(Vector3(0,-7,-3),64,16,20,39,SKY)
	locks(Vector3(0,32,1),66,17,25,48,SNOW)
	for s:int in [-1,1]:
		joint("foot%d"%s,Vector3(s*44,-47,0))
		dot(s*5,-13,0,33,39,35,SKY,s*0.41)
		dot(15*s,-38,11,30,18,42,BLUE)
		locks(Vector3(8*s,-16,0),24,9,17,31,SKY)
		for j in 4:
			dot((j*14-4)*s,-46,38,10,11,15,ICE)
			sleeve(Vector3((j*14-4)*s,-45,49),Vector3((j*15-5)*s,-54,61),7,1,MILK,1.4,8)
		joint("shoulder%d"%s,Vector3(64*s,30,0))
		dot(s*16,-12,0,40,55,43,SHADE,0.22*s)
		dot(9*s,11,0,45,38,42,SKY)
		locks(Vector3(16*s,-12,1),32,12,15,39,SHADE)
		locks(Vector3(11*s,15,1),35,12,23,37,SKY)
		locks(Vector3(9*s,32,-3),24,9,21,31,SNOW)
		joint("hand%d"%s,Vector3(s*31,-57,32),"shoulder%d"%s)
		c.gloss=0.54
		oval(Vector3(0,6,0),Vector3(36,43,32),BLUE,Vector3.ZERO,12,0.71)
		oval(Vector3(0,0,0),Vector3(38,39,37),ICE,Vector3.ZERO,10,0.82)
		for j in 4:
			var a:=(j-1.5)*0.41
			var p:=Vector3(5*s,52*sin(a)-6,30*cos(a))
			c.box(p,Vector3(54,22,27),8.65,BLUE,Vector3(-a,0,0.13*s),1)
			c.box(p+Vector3(s*3,2,2),Vector3(51,19,28),7.3,AQUA.lerp(ICE,j*0.28),Vector3(-a,0,0.13*s),1)
		c.box(Vector3(-25*s,4,36),Vector3(25,41,23),9.1,ICE,Vector3(-0.15,s*0.1,-s*0.43),1)
		for j in 4:
			gem(Vector3((31+3*sin(j))*s,17+j*1.6,22-14*j),Vector3(11,23+j*4,2.1),AQUA,6,Vector3(-0.39-j*0.12,0,-0.43*s))
	joint("head",Vector3(0,47,63))
	dot(0,2,-13,62,54,49,SNOW,0,20)
	for s:int in [-1,1]:
		for i in 4:
			plumes(Vector3(35*s,17-i*8,-4),Vector3(s*(77-i*4),25-21*i,15),17,0.64,SKY)
	oval(Vector3(0,4,15),Vector3(42,38,33),BLUE,Vector3.ZERO,17,0.81)
	eyes(17,9,46,1.06,Color("53cafa"),SNOW,0.47)
	dot(0,-4,52,10,7,9,MARINE)
	# Beard below the jaw.
	for i in range(-3,4):
		var mid:=Vector3(i*10,-24+1.24*i*i,32)
		plumes(mid,mid+Vector3(7*i,-39+2.01*i*i,3),13.3,0.8,SNOW if i%2 else SKY)
	dot(0,-20,42,23,19,11,BLUE)
	dot(0,-19,47,19,14,11,COAL)
	dot(0,-24,55,12,6,6,CHERRY)
	for s:int in [-1,1]:
		sleeve(Vector3(12*s,-9,54),Vector3(10*s,-23,61),5.2,0.22,SNOW,0.8,8)
		sleeve(Vector3(15*s,-27,52),Vector3(14*s,-20,58),3.7,0.34,SNOW,0.84,8)
		for j in 3:
			plumes(Vector3(s*13,31,3),Vector3(s*(13+j*16),76-j*7,-21),15,0.57,SNOW)
		c.gloss=0.65
		var horn:PackedVector3Array=[Vector3(39*s,23,17),Vector3(54*s,31,22),Vector3(61*s,44,23),Vector3(63*s,60,21),Vector3(53*s,80,25),Vector3(33*s,91,28)]
		knot(horn,[17,21,17,13,7,0],ICE,0.86,Vector3.BACK,8)
		for j in 4:
			var r:float=[21.3,18.1,14.2,8.0][j]
			sleeve(horn[j+1],horn[j+1].lerp(horn[j+2],0.13),r,r-0.42,AQUA,0.11,9)

