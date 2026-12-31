extends "res://scripts/models/masters/carver.gd"
const STEEL:=Color("2e2131")
const IRON:=Color("643132")
const RUST:=Color("9e411c")
const COPPER:=Color("de6a20")
const GLOW:=Color("0cffee")
const SMOG:=Color("b19aa7")

func plate(p:Vector3,r:float,h:float,marks:=8)->void:
	c.gloss=0.46
	c.cylinder(p,r,r,h,COPPER,Vector3.ZERO,2.4,18)
	for i in marks:
		var rot:=Basis(Vector3.UP,i*TAU/marks)
		var pin:=p+rot*Vector3(0,0,r)
		c.box(pin,Vector3.ONE*h*0.36,0.44,SUN,rot.get_euler(),1)
	for s:int in [-1,1]:
		c.cylinder(p+Vector3(0,h*0.43*s,0),r+1.6,r+1.6,3.8,SUN,Vector3.ZERO,1.3,18)

func cog(p:Vector3,r:float,count:int)->void:
	c.gloss=0.57
	sleeve(p-Vector3(0,0,9),p,r,r,SUN,1.5,20)
	sleeve(p,p+Vector3(0,0,1.9),r*0.73,r*0.68,IRON,0.41,20)
	for i in count:
		var rot:=Basis(Vector3.BACK,TAU*i/count)
		c.box(p+rot*Vector3(0,r,-4.7),Vector3(r*0.45,r*0.42,8.5),1.2,SUN,rot.get_euler(),1)
		if i%2==0:c.box(p+rot*Vector3(0,r*0.37,1),Vector3(r*0.19,r*0.65,4.2),0.63,COPPER,rot.get_euler(),1)
	sleeve(p,p+Vector3(0,0,4.2),r*0.28,r*0.28,SUN,0.46,12)

func sculpt()->void:
	joint("body",Vector3(0,114,0))
	c.gloss=0.53
	oval(Vector3.ZERO,Vector3(73,81,63),RUST,Vector3.ZERO,22,0.82)
	oval(Vector3(0,-6,37),Vector3(71,73,36),COPPER,Vector3.ZERO,20,0.89)
	badge(Vector3(0,-35,68),36,IRON)
	c.emit=0.67
	dot(0,-35,84,29,25,11,TEAL)
	c.emit=0.99
	dot(0,-35,87,21,21,11,GLOW)
	c.emit=0.0
	for j in range(-2,3):
		var shaft:=Vector3(j*10,-35,98-0.8*j*j)
		c.box(shaft,Vector3(4.6,55-4.1*j*j,6),2.1,BRASS,Vector3(0,j*0.27,0),1)
	badge(Vector3(0,-60,86),10,STEEL)
	for s:int in [-1,1]:
		for i in 5:bead(Vector3(53*s,32-i*15,62-i*0.64),3.29,SUN,9)
		curve([Vector3(s*41,-49,19),Vector3(s*67,-44,28),Vector3(s*66,-36,47),Vector3(s*52,-27,62)],[7,7,7,7],BRASS,1.0,Vector3.UP)
	# Dial.
	frame(Vector3(0,21,65),Vector3(-0.15,0,0))
	sleeve(Vector3(0,0,-12),Vector3(0,0,9),43,43,IRON,2.16,30)
	sleeve(Vector3(0,0,7),Vector3(0,0,14),40,40,SUN,2.3,30)
	sleeve(Vector3(0,0,12),Vector3(0,0,15),35,35,MILK,1.31,26)
	for i in 12:
		var rot:=Basis(Vector3.BACK,i*PI/6)
		var pin:=rot*Vector3(0,28,16)
		c.box(pin,Vector3(4,11 if i%3==0 else 6,4),0.51,IRON,rot.get_euler(),1)
	frame()
	badge(Vector3(0,22,86),6.1,RUST)
	# Boiler and chimney.
	frame(Vector3(30,80,-13))
	c.cylinder(Vector3(0,15,0),18,19,45,IRON)
	plate(Vector3(0,5,0),21,13)
	plate(Vector3(0,35,0),24,14)
	c.cylinder(Vector3(0,42,0),16,16,6,STEEL)
	frame()
	c.cylinder(Vector3(-29,72,-23),18,23,26,STEEL)
	c.cylinder(Vector3(-29,88,-23),25,25,8,SUN)
	for s:int in [-1,1]:
		joint("needle%d"%s,Vector3(0,22,84))
		c.box(Vector3(0,11,0),Vector3(4.81,30-5*s,4),1.4,STEEL)
		joint("gear%d"%s,Vector3(51*s,-13,70))
		cog(Vector3.ZERO,15,10)
		joint("shoe%d"%s,Vector3(44*s,-61,0))
		c.gloss=0.52
		c.cylinder(Vector3(0,-18,0),16,21,34,STEEL,Vector3.ZERO,2,12)
		plate(Vector3(0,-8,0),26,14)
		frame(Vector3(2*s,-37,6),Vector3(0,s*0.21,0))
		oval(Vector3.ZERO,Vector3(30,21,42),COPPER,Vector3.ZERO,15,0.69)
		c.box(Vector3(0,-12,4),Vector3(59,10,81),4,IRON)
		c.box(Vector3(0,-9,4),Vector3(57,6,83),2,SUN)
		for j in range(-2,3):
			dot(j*8,0,40,2.6,2.6,3.4,RUST,0,8)
		joint("joint%d"%s,Vector3(79*s,25,-2))
		c.gloss=0.51
		oval(Vector3.ZERO,Vector3(34,37,35),STEEL)
		frame(Vector3(7*s,4,0),Vector3(0,0,-s*0.65))
		c.cylinder(Vector3.ZERO,25,39,39,COPPER,Vector3.ZERO,5,15)
		plate(Vector3(0,-13,0),38,15)
		frame()
		badge(Vector3(0,-2,32),18,TEAL)
		sleeve(Vector3(7*s,-4,9),Vector3(22*s,-46,15),17,22,STEEL,3)
		joint("fist%d"%s,Vector3(s*21,-47,19),"joint%d"%s)
		c.gloss=0.57
		c.cylinder(Vector3(0,-5,0),29,36,41,COPPER,Vector3.ZERO,4,17)
		plate(Vector3(0,-18,0),38,21)
		c.cylinder(Vector3(0,-31,0),33,29,19,STEEL,Vector3.ZERO,3)
		c.box(Vector3(0,-45,0),Vector3(50,35,54),10.5,IRON,Vector3.ZERO,1)
		for j in range(-1,2):
			c.box(Vector3(j*18,-55,11),Vector3(17,35,46),5,BRASS,Vector3.ZERO,1)
			c.box(Vector3(j*18,-58,30),Vector3(14,4,10),1.8,RUST,Vector3.ZERO,1)
		c.box(Vector3(-s*23,-44,21),Vector3(19,31,44),7,COPPER,Vector3(0,s*0.32,s*0.36),1)
	joint("head",Vector3(-12,73,28))
	c.gloss=0.34
	oval(Vector3.ZERO,Vector3(33,31,28),BRASS)
	oval(Vector3(0,3,7),Vector3(33,23,25),STEEL,Vector3.ZERO,15,0.79)
	for s:int in [-1,1]:
		c.emit=0.87
		dot(s*13,1,29,6,12,4,GLOW)
		dot(s*13,3,33,3,8.8,2,MILK)
		c.emit=0.04
		dot(s*15,14,32,14,3,3,IRON,0.42*s)
	c.cylinder(Vector3(0,23,0),24,36,17,COPPER,Vector3.ZERO,5)
	plate(Vector3(0,19,0),35,9)
	bead(Vector3(0,33,0),7,SUN)
	for j in 6:
		joint("steam%d"%j,Vector3(30,120,-13))
		bead(Vector3.ZERO,14+2.86*sin(j*4.4),SMOG.lightened(j%2*0.18),12)

