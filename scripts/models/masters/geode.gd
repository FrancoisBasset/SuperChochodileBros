extends "res://scripts/models/masters/carver.gd"
const PURPLE:=Color("8037b8")
const MARINE:=Color("331943")
const PLATE:=Color("542581")
const VIOLET:=Color("b56bee")
const PINK:=Color("ff91fa")
const GEM:=Color("c438fe")
const BRIM:=Color("f7a359")

func sculpt()->void:
	joint("body",Vector3(0,87,-4))
	c.gloss=0.51
	oval(Vector3.ZERO,Vector3(81,69,87),MARINE,Vector3.ZERO,23)
	oval(Vector3(0,34,-27),Vector3(79,75,78),PLATE,Vector3.ZERO,18)
	oval(Vector3(0,36,-32),Vector3(83,78,79),PURPLE,Vector3.ZERO,12)
	for i in 3:
		frame(Vector3(0,17-19*i,65),Vector3(-0.2+0.29*i,0,0))
		for s:int in [-1,1]:
			c.box(Vector3(s*20,-8,0),Vector3(60,25,29),8,PLATE,Vector3(0,0,s*0.44),1)
			c.box(Vector3(s*21,-10,5),Vector3(57,21,28),7,VIOLET.darkened(0.13*i),Vector3(0,0,s*0.44),1)
		frame()
	for s:int in [-1,1]:
		for i in 3:
			dot(s*(22+14*i),95-8*i,-18,24,22,47,PLATE,s*0.19)
			gem(Vector3((19+14*i)*s,109-9*i,-24-7*i),Vector3(15+i,35-i*4,2.1),GEM,6,Vector3(-0.28,0,-0.13*s*(i+1)))
	for s:int in [-1,1]:
		joint("shell%d"%s,Vector3(37*s,56,-47))
		c.gloss=0.42
		oval(Vector3(20*s,6,20),Vector3(38,49,78),PLATE,Vector3(0.24,s*0.08,-s*0.34),16,0.82)
		knot([Vector3(0,37,4),Vector3(28*s,36,32),Vector3(55*s,12,53),Vector3(61*s,-20,61),Vector3(56*s,-62,61)],[13,13,16,15,0],PURPLE)
		for j in 2:
			var p:=Vector3((44+j*15)*s,39-j*22,29-j*34)
			gem(p,Vector3(16,43,3.8),GEM,6,Vector3(-0.33,0,-0.48*s))
		joint("claw%d"%s,Vector3(s*57,12,30))
		oval(Vector3(11*s,-2,7),Vector3(37,34,32),MARINE)
		badge(Vector3(29*s,3,33),17,PURPLE)
		dot(20*s,-11,28,37,28,27,PLATE)
		dot(29*s,-20,41,38,25,31,BRIM,s*0.36)
		dot(32*s,-23,41,38,24,32,PURPLE,s*0.41)
		for i in 3:
			gem(Vector3((29+i*10)*s,15+i*8,44-i*12),Vector3(12+i*1.6,32+i*4,2.91),GEM if i!=1 else PINK,6,Vector3(0.26*i,0,-s*0.35))
		knot([Vector3(28*s,-25,59),Vector3(34*s,-43,67),Vector3(29*s,-65,80),Vector3(13*s,-86,92)],[16,18,11,0],PLATE,1,Vector3.RIGHT,8)
		knot([Vector3(8*s,-33,54),Vector3(-2*s,-48,66),Vector3(0,-71,83)],[12,11,0],PURPLE,1,Vector3.RIGHT,8)
		for j in 2:
			joint("leg%d_%d"%[j,s],Vector3(44*s,-34,-48+68*j))
			var ofs:=22*s if j==0 else 0
			knot([Vector3.ZERO,Vector3(27*s,4,-21),Vector3(36*s+ofs,-18,-34),Vector3(37*s+ofs,-54,-21)],[22,21,16,11],PLATE,1.04,Vector3.BACK,8)
			dot(22*s,0,-14,21,21,29,PURPLE)
			for k in range(-1,2):
				sleeve(Vector3((39+10*k)*s+ofs,-46,-22),Vector3((39+17*k)*s+ofs,-59,3),11,0.65,VIOLET,1,6)
	joint("head",Vector3(0,50,59))
	c.gloss=0.55
	oval(Vector3(0,0,-2),Vector3(55,43,44),MARINE,Vector3.ZERO,18)
	oval(Vector3(0,14,2),Vector3(53,39,47),PURPLE,Vector3.ZERO,15)
	sleeve(Vector3(0,7,32),Vector3(0,23,36),39,44,BRIM,4,10)
	for s:int in [-1,1]:
		dot(22*s,-7,34,25,13,12,MARINE,s*0.47)
		c.emit=0.81
		dot(22*s,-8,42,19.3,7.6,6.1,MINT,s*0.55)
		dot(21*s,-8,47,9.3,5,3.4,SNOW,0.4*s)
		c.emit=0.0
		dot(21*s,6,43,32,8,11,PLATE,s*0.55)
		knot([Vector3(34*s,-14,29),Vector3(31*s,-29,46),Vector3(17*s,-36,58),Vector3(6*s,-31,65)],[13,12,8,0],PLATE,0.91,Vector3.RIGHT,8)
		dot(8*s,-23,44,9,10,9,VIOLET)
	# Curved chitin horn with a row of crystal teeth.
	knot([Vector3(0,9,40),Vector3(0,19,70),Vector3(0,44,95),Vector3(0,87,104),Vector3(0,119,83),Vector3(0,127,62)],[19,20,19,14,7,0],GEM,0.9,Vector3.RIGHT,7)
	for i in 3:
		sleeve(Vector3(0,34+i*22,84+i*5),Vector3(0,47+i*21,60+5*i),9,0.3,PINK,1,6)
	badge(Vector3(0,20,88),11,Color("d865e3"))

