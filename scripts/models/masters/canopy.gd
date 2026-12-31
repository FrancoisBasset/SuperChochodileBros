extends "res://scripts/models/masters/carver.gd"

const BRUN:=Color("512134")
const GORILLA:=Color("663135")
const SKIN:=Color("a55638")
const SKIN2:=Color("d88657")
const LEAF:=[Color("39811c"),Color("7cbd25"),Color("61a90e"),Color("afcc13")]
const VINE:=Color("6d9d13")

func sculpt()->void:
	joint("body",Vector3(0,104,0))
	c.gloss=0.16
	oval(Vector3.ZERO,Vector3(79,78,56),GORILLA,Vector3.ZERO,21,0.84)
	oval(Vector3(0,-2,32),Vector3(59,63,38),SKIN,Vector3.ZERO,18)
	for s:int in [-1,1]:
		dot(s*29,3,51,33,27,19,SKIN2,s*0.26)
		dot(s*18,-23,54,23,14,12,SKIN,s*0.13)
		dot(s*15,-40,50,21,12,11,SKIN,s*0.07)
		# Scalloped grass skirt and mane.
		for i in 6:
			var a:float=s*PI*(i+0.38)/6
			var rot:=Basis(Vector3.UP,a)
			var col:Color=LEAF[i%4]
			var dir:=rot*Vector3(0,0,1.0)
			c.frame=Transform3D(rot,Vector3(0,-36,0)+dir*50.0)
			plumes(Vector3.ZERO,Vector3(s*(8+i%3*5),-37-i%2*13,14),16,0.38,col)
			c.frame=Transform3D(rot,Vector3(0,44,-4)+dir*53.0)
			plumes(Vector3.ZERO,Vector3(-s*19,-28-i%3*7,23),20,0.49,col)
			frame()
	badge(Vector3(0,-19,71),15,BRASS)
	badge(Vector3(0,-19,75),8.7,SUN)
	for s:int in [-1,1]:
		knot([Vector3(s*5,-17,69),Vector3(33*s,-9,73),Vector3(64*s,28,42),Vector3(61*s,41,20)],[4.4,4.2,5.1,4.4],SUN,1,Vector3.UP)
	for s:int in [-1,1]:
		joint("hind%d"%s,Vector3(s*46,-42,0))
		dot(5*s,-17,0,30,36,31,BRUN,s*0.21)
		dot(9*s,-42,8,31,21,42,GORILLA,0,15)
		for j in 4:
			dot(s*(-8+j*12),-53,33,9.45,9.8,16,SKIN2)
			dot(s*(-8+j*12),-53,46,6.12,5.35,5.47,MILK)
		joint("arm%d"%s,Vector3(s*60,27,-1))
		c.gloss=0.12
		dot(13*s,1,0,39,41,43,GORILLA)
		dot(24*s,-26,13,35,55,33,GORILLA,0.24*s,17)
		for j in 7:
			var a:=TAU*j/7
			var rot:=Basis(Vector3.UP,a)
			c.frame=Transform3D(rot,Vector3(s*16,31,0)+rot*Vector3(0,0,26))
			plumes(Vector3.ZERO,Vector3(s*8,-37-j%3*8,38),20,0.65,LEAF[j%4])
			plumes(Vector3(6,1,0),Vector3(26*s,-18,36),15,0.57,LEAF[(j+1)%4])
		frame()
		joint("knuckle%d"%s,Vector3(32*s,-52,32),"arm%d"%s)
		dot(0,-9,13,38,38,44,BRUN)
		frame(Vector3(-1*s,-22,35),Vector3(0.13,-s*0.42,-s*0.32))
		paw(SKIN2,s,1.56)
		frame()
		var stem:=PackedVector3Array()
		var rad:=PackedFloat32Array()
		for q in 35:
			var a:=TAU*q/16.0
			stem.append(Vector3(43*s*sin(a),14-1.25*q,46*cos(a)+9+q*0.36))
			rad.append(5.8)
		knot(stem,rad,VINE,1.0,Vector3.UP)
		bead(stem[-1],5.6,VINE)
		for i in 3:
			var p:=stem[5+i*8]
			plumes(p,p+Vector3(s*23,22,17),9,0.43,LEAF[1])
	joint("head",Vector3(0,46,46))
	oval(Vector3(0,16,-12),Vector3(53,53,49),BRUN,Vector3.ZERO,19,0.88)
	oval(Vector3(0,8,15),Vector3(43,39,30),SKIN,Vector3.ZERO,19)
	for s:int in [-1,1]:
		dot(50*s,13,-1,12,18,12,SKIN2)
		dot(52*s,14,7,9,11,7,BRUN)
		sleeve(Vector3(s*52,0,6),Vector3(s*52,0,12),11,11,SUN,2.4)
		dot(52*s,0,13,6.7,6.7,2.1,BRUN)
		for i in 3:
			plumes(Vector3(39*s,27-13*i,1),Vector3((56+8*i)*s,21-22*i,9),16,0.64,LEAF[i])
	eyes(17.7,14,43,1.08,SUN,BRUN,0.49,true)
	dot(0,-3,44,28,16,19,SKIN2)
	dot(0,-1,57,15,9,9,SKIN)
	for s:int in [-1,1]:
		dot(6*s,-1,64,3.8,3.56,2,COAL,s*0.45)
	c.gloss=0.09
	dot(0,-17,45,24,17,13,COAL)
	for s:int in [-1,1]:
		sleeve(Vector3(16*s,-10,57),Vector3(14*s,-27,59),6,0.6,MILK,1.7)
		dot(5*s,-11,57,5,4,4,SNOW,0,9)
	for i in 13:
		var rot:=Basis(Vector3.UP,i*TAU/13)
		c.frame=Transform3D(rot,Vector3(0,43,-17)+rot*Vector3(0,0,21))
		var tail:float=-7.0 if i in [0,12] else [-29.0,-22.0,3.0][i%3]
		knot([Vector3.ZERO,Vector3(4,21,16),Vector3(11,26,32),Vector3(22,17,49),Vector3(23,tail,61)],[9,16,16,11,0],LEAF[(i+2)%4],0.47,Vector3.UP)
		plumes(Vector3.ZERO,Vector3(9,53,42),15,0.49,LEAF[i%4],Vector3.UP)
	frame()
	c.cylinder(Vector3(0,40,-2),55,54,15,SUN,Vector3.ZERO,3.51,30)
	c.box(Vector3(0,42,49),Vector3(34,34,11),3,BRASS,Vector3(0,0,PI*0.25))
	c.box(Vector3(0,42,56),Vector3(29,29,6),2,SUN,Vector3(0,0,PI*0.25))
	badge(Vector3(0,42,60),10,Color("d6560c"))
	joint("jaw",Vector3(0,-21,39),"head")
	dot(0,0,0,27,12,21,SKIN2)
	dot(0,7,6,23,5,16,Color("46162f"))
	dot(0,9,10,14,5,9,Color("f94362"))
	for s:int in [-1,1]:
		sleeve(Vector3(19*s,5,14),Vector3(16*s,18,17),4.3,0.43,MILK,1.13)

