extends "res://scripts/models/masters/carver.gd"
const CRUST:=Color("46233a")
const COAL_D:=Color("281225")
const BLOOD:=Color("a12928")
const RED:=Color("ec2a04")
const ORANGE:=Color("ff6809")
const HONEY:=Color("ffd20a")

func basalt(p:Vector3,r:Vector3,hue:Color,rot:=Vector3.ZERO)->void:
	var prev:=c.frame
	c.frame=prev*Transform3D(Basis.from_euler(rot),p)
	c.gloss=0.11
	oval(Vector3.ZERO,r,hue,Vector3.ZERO,8,0.64)
	c.frame=prev

func scar(pts:PackedVector3Array,r:=2.46)->void:
	var extent:=PackedFloat32Array()
	c.emit=0.97
	for j in pts.size():extent.append(r*(0.6+(j%3)*0.4))
	knot(pts,extent,ORANGE,1,Vector3.BACK,7)
	c.emit=0

func blaze(p:Vector3,r:float,h:float,dir:=1)->void:
	c.emit=0.97
	c.gloss=0.5
	for i in 3:
		var tall:=h*(1.0-i*0.27)
		var fat:=r*(1.0-i*0.29)
		var point:=p+Vector3(-i*dir*fat/4,0,i*r*0.59)
		curve([point,point+Vector3(fat*0.17,tall*0.24,2),point+Vector3(-dir*fat*0.42,tall*0.49,0),point+Vector3(dir*fat*0.31,tall*0.78,-1),point+Vector3(fat*0.43*dir,tall,1)],[fat*0.68,fat,fat*0.65,fat*0.37,0],[RED,ORANGE,HONEY][i],0.88,Vector3.BACK,8)
	c.emit=0
	c.gloss=0.13

func sculpt()->void:
	joint("body",Vector3(0,98,1))
	c.emit=0.92
	oval(Vector3(0,11,-3),Vector3(66,65,87),ORANGE)
	c.emit=0
	for j in 8:
		var a:=TAU*j/8
		for i in 3:
			c.frame=Transform3D(Basis(Vector3.BACK,a+i*0.18),Vector3(0,6,-54+i*47))
			basalt(Vector3(3,53+7*sin(j*4.3),3),Vector3(30,26,32),CRUST.lightened((i+j)%3*0.03),Vector3(0.23,i*0.31,0.41))
			frame()
	c.cylinder(Vector3(0,70,-13),31,71,78,CRUST,Vector3.ZERO,4,11)
	c.emit=0.98
	c.cylinder(Vector3(0,104,-13),33,39,12,ORANGE,Vector3.ZERO,4,11)
	c.emit=0
	for i in 11:
		var rot:=Basis(Vector3.UP,i*TAU/11)
		c.frame=Transform3D(rot,Vector3(0,0,-13))
		basalt(Vector3(0,77,43),Vector3(17,29+i%2*4,12),COAL_D,Vector3(-0.45,0,0.21))
		scar([Vector3(-5,104,34),Vector3(-11,87,51),Vector3(-2,69,62),Vector3(-8,57,65)])
	frame()
	joint("flame",Vector3(0,106,-13))
	for s:int in [-1,1]:
		blaze(Vector3(s*15,0,-5),15,52+8*s,s)
	blaze(Vector3(0,-6,7),23,61,-1)
	for s:int in [-1,1]:
		for side:int in [-1,1]:
			joint("leg%d_%d"%[side,s],Vector3(52*s,-8,side*46))
			c.emit=0.93
			c.cylinder(Vector3(s*14,-50,0),17,22,57,ORANGE,Vector3.ZERO,1.3,9)
			c.emit=0.1
			basalt(Vector3(s*9,-16,0),Vector3(29,39,34),CRUST,Vector3(0.05,0,0.31*s))
			basalt(Vector3(s*13,-47,4),Vector3(23,25,24),COAL_D,Vector3(0.27,0.15,0.45*s))
			c.gloss=0.31
			var base:=Vector3(s*18,-75,6)
			c.cylinder(base,18,33,29,CRUST,Vector3.ZERO,1.6,9)
			c.emit=0.94
			c.cylinder(base-Vector3.UP*11,32,34,8,ORANGE,Vector3.ZERO,1.32,11)
			c.cylinder(base-Vector3.UP*14,33,35,3.8,HONEY,Vector3.ZERO,0.9,11)
			c.emit=0
			scar([Vector3(s*12,-21,34),Vector3(23*s,-34,29),Vector3(9*s,-51,27),Vector3(15*s,-67,29),Vector3(9*s,-85,38)])
			sleeve(Vector3(s*9,-15,21),Vector3(s*36,13,35),12,0.3,BLOOD,0.21,6)
	joint("head",Vector3(0,18,67))
	c.gloss=0.09
	basalt(Vector3(0,0,-9),Vector3(56,48,53),CRUST,Vector3(0.03,0,0))
	basalt(Vector3(0,2,18),Vector3(38,42,38),COAL_D)
	basalt(Vector3(0,-13,49),Vector3(39,23,27),CRUST)
	for s:int in [-1,1]:
		c.emit=0.89
		dot(s*14,-11,72,8,6,6,ORANGE,s*0.41)
		dot(s*14,-12,75,5,4,7,COAL_D,s*0.41)
		dot(s*26,11,39,22,12,10,RED,s*0.51)
		dot(s*25,12,45,19,8,9,HONEY,s*0.55)
		dot(s*26,11,52,10,5,4,MILK,s*0.55)
		c.emit=0
		basalt(Vector3(23*s,26,47),Vector3(29,9,17),CRUST,Vector3(0,0,0.51*s))
		scar([Vector3(s*8,20,58),Vector3(s*21,25,61),Vector3(s*29,35,65),Vector3(s*47,43,54)])
		var path:PackedVector3Array=[Vector3(35*s,9,0),Vector3(57*s,19,4),Vector3(71*s,32,12),Vector3(82*s,53,21),Vector3(77*s,73,34),Vector3(59*s,92,42)]
		knot(path,[22,20,17,13,8,0],BLOOD,1,Vector3.BACK,9)
		for j in 4:
			var r:float=[22,18,16,12][j]
			c.emit=0.83
			sleeve(path[j],path[j].lerp(path[j+1],0.31),r+1,r,ORANGE,0.57,9)
			c.emit=0
			sleeve(path[j].lerp(path[j+1],0.26),path[j+1],r*1.04,r*0.73,CRUST,0.4,8)
		basalt(Vector3(46*s,-2,9),Vector3(17,12,23),BLOOD,Vector3(0.23,-0.45*s,0.6*s))
		sleeve(Vector3(22*s,-24,67),Vector3(19*s,-44,72),8,0.4,HONEY,1.1,7)
		blaze(Vector3(s*12,-18,72),3.3,11)
	dot(0,-32,41,28,15,20,RED)
	joint("jaw",Vector3(0,-33,34),"head")
	basalt(Vector3(0,-3,9),Vector3(32,12,22),CRUST)
	dot(0,6,10,24,7,19,HONEY)
	for s:int in [-1,1]:
		sleeve(Vector3(25*s,3,14),Vector3(26*s,21,23),6,1,HONEY,1,8)
	joint("tail",Vector3(0,7,-54))
	curve([Vector3.ZERO,Vector3(0,24,-47),Vector3(5,14,-88),Vector3(16,-19,-116),Vector3(32,-12,-138),Vector3(51,26,-129)],[8,7.23,6,4.2,4.4,3.91],BLOOD,1,Vector3.RIGHT)
	blaze(Vector3(51,26,-129),13,42,-1)

