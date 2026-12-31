extends "res://scripts/models/masters/carver.gd"

const CLAY:=Color("d5935b")
const SHALE:=Color("9e5431")
const SAND:=Color("ffc987")
const EBONY:=Color("433044")
const BLUE:=Color("008787")
const JEWEL:=Color("06dfed")

func rock(p:Vector3,r:Vector3,hue:Color,rot:=Vector3.ZERO)->void:
	var prev:=c.frame
	c.frame=prev*Transform3D(Basis.from_euler(rot),p)
	c.gloss=0.16
	c.box(Vector3.ZERO,r*2,r[r.min_axis_index()]*0.64,hue,Vector3.ZERO,1)
	if r.x>13:
		var s:=1 if p.x<0 else -1
		dot(s*r.x*0.49,-0.23*r.y,r.z*0.986,r.x*0.09,r.y*0.13,0.42,SHALE)
		dot(s*r.x*0.22,-0.42*r.y,r.z,0.74,0.97,0.29,SHALE)
	c.frame=prev

func band(p:Vector3,r:float,h:float,marks:=false)->void:
	c.gloss=0.58
	c.cylinder(p,r,r,h,SUN,Vector3.ZERO,2.1,18)
	c.cylinder(p,r*1.022,r*1.022,h*0.6,BLUE,Vector3.ZERO,0.62,18)
	if marks:
		for i in 12:
			var a:=TAU*i/12
			var d:=Vector3(sin(a),0,cos(a))
			c.box(p+d*r*1.02,Vector3(h*0.46,h*0.46,3),0.45,SUN,Vector3(0,a,PI/4),1)
	c.gloss=0.12

func sculpt()->void:
	joint("body",Vector3(0,115,0))
	rock(Vector3(0,16,-4),Vector3(61,35,46),CLAY)
	for s:int in [-1,1]:
		rock(Vector3(29*s,10,19),Vector3(31,23,31),SAND,Vector3(0,s*0.17,s*0.19))
		for i in 3:
			dot((26+i*7)*s,13+i*5,50-i*2.7,30,4.7,6,SUN,0.37*s)
	badge(Vector3(0,5,55),19,BLUE)
	oval(Vector3(0,1.9,68),Vector3(11,17,9),TEAL)
	dot(0,17,69,9,7,6,JEWEL)
	dot(1,1,77,1.72,13,1.96,SUN)
	for s:int in [-1,1]:
		joint("step%d"%s,Vector3(40*s,-92,2))
		rock(Vector3(0,-7,11),Vector3(29,15,37),CLAY)
		c.cylinder(Vector3(0,10,2),18,29,25,SAND,Vector3.ZERO,4,8)
		band(Vector3(0,5,2),27,18,true)
		joint("knee%d"%s,Vector3(31*s,-54,-2))
		rock(Vector3.ZERO,Vector3(16,12,16),CLAY,Vector3(0.21,0.24,s*0.27))
		joint("shoulder%d"%s,Vector3(92*s,33,-2))
		rock(Vector3.ZERO,Vector3(28,27,34),SAND,Vector3(-0.02,s*0.03,-s*0.37))
		badge(Vector3(0,-6,32),12,JEWEL)
		joint("fist%d"%s,Vector3(94*s,-24,18))
		frame(Vector3.ZERO,Vector3(-0.65,-0.35*s,-s*0.33))
		c.cylinder(Vector3(0,-3,0),25,34,41,CLAY,Vector3.ZERO,6,10)
		band(Vector3(0,1,0),33,21,true)
		c.cylinder(Vector3(0,-21,0),34,36,13,BRASS,Vector3.ZERO,3.8,12)
		rock(Vector3(0,-41,0),Vector3(29,26,30),CLAY)
		for j in 3:
			rock(Vector3(s*5,-52,(j-1)*19),Vector3(26,18,10),SAND,Vector3(0,0,-0.16*s))
		rock(Vector3(-25*s,-35,12),Vector3(10,20,19),CLAY,Vector3(0,0,s*0.43))
		for i in 2:
			joint("orbit%d_%d"%[i,s],Vector3((62+16*i)*s,75-i*124,0))
			c.cylinder(Vector3.ZERO,7+i*2,14,13,CLAY,Vector3.ZERO,0,5)
			c.cylinder(Vector3(0,-11,0),14,4,9,SHALE,Vector3.ZERO,0,5)
	joint("belt",Vector3(0,-25,0))
	rock(Vector3.ZERO,Vector3(34,12,29),CLAY)
	band(Vector3(0,1,0),28,16)
	joint("head",Vector3(0,65,2))
	c.box(Vector3(0,1,0),Vector3(71,81,69),14,CLAY,Vector3.ZERO,2)
	c.box(Vector3(0,-18,18),Vector3(54,48,42),9,SAND,Vector3.ZERO,1)
	c.box(Vector3(0,-23,41),Vector3(26,4,3),0.86,EBONY)
	for s:int in [-1,1]:
		dot(14*s,-25,40,6.8,2.2,2.8,EBONY,-s*0.39)
		# Lappets of the striped headdress.
		frame(Vector3(0,27,-16),Vector3(0,0,0))
		for j in 9:
			var x:=float(s)*(20+20*sin(j*0.29)+j*2)
			var roll:float=s*(0.62-0.09*j)
			c.box(Vector3(x,9-9*j,17-j*0.43),Vector3(37,13,65-j*0.64),4.6,SUN if j%2==0 else BLUE,Vector3(0,0,roll),1)
		frame()
		dot(s*14,8,35,15,9,7,EBONY,s*0.43)
		c.emit=0.86
		dot(s*14,8,38,12,5,6.2,JEWEL,s*0.43)
		dot(s*13,8,43,5,3.7,2.1,Color("dffffe"),s*0.44)
		c.emit=0.0
		dot(s*17,18,39,23,6,9,CLAY,0.49*s)
	c.box(Vector3(0,-3,39),Vector3(11,20,14),4,CLAY,Vector3.ZERO,1)
	rock(Vector3(0,33,0),Vector3(35,12,32),SUN)
	c.box(Vector3(0,40,40),Vector3(36,36,19),3,SUN,Vector3(0,0,PI*0.25),1)
	c.box(Vector3(0,40,50),Vector3(27,27,7),2,BRASS,Vector3(0,0,PI*0.25),1)
	gem(Vector3(0,40,53),Vector3(13.1,17,3.2),JEWEL)

