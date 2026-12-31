extends "res://scripts/models/masters/carver.gd"
const SKIN:=Color("098f86")
const CROWN:=Color("119f99")
const DARK:=Color("133952")
const MARKS:=Color("7ee065")
const SHELL:=Color("fe6978")
const UNDER:=Color("f9788f")
const SUCKER:=Color("a1265c")

func stars(pos:Vector3,r:float,hue:Color,roll:float)->void:
	frame(pos,Vector3(-0.49,0.22,roll))
	c.gloss=0.25
	oval(Vector3.ZERO,Vector3(10,12,8),hue)
	for i in 5:
		var rot:=Basis(Vector3.BACK,i*TAU/5.0)
		var pin:=rot*Vector3(0,0.92*r,-2)
		knot([Vector3.ZERO,rot*Vector3(0,r*0.52,0),pin],[r*0.41,r*0.24,r*0.04],hue,0.58,Vector3.BACK,10)
		bead(rot*Vector3(0,r*0.46,4),2.3,hue.lightened(0.39))
	frame()

func suck(p:Vector3,r:float)->void:
	c.gloss=0.29
	oval(p,Vector3(1,1,0.52)*r,Color("ffaa98"),Vector3.ZERO,9)
	oval(p+Vector3.BACK*(r*0.33),Vector3(0.63,0.63,0.28)*r,SUCKER,Vector3.ZERO,9)

func stream(points:PackedVector3Array,radii:PackedFloat32Array)->void:
	c.gloss=0.33
	curve(points,radii,SKIN,0.91,Vector3.BACK,11)
	var thin:=points.duplicate()
	var sizes:=radii.duplicate()
	for i in points.size():
		var r:=radii[i]
		var side:=points[mini(i+1,points.size()-1)]-points[maxi(i-1,0)]
		var edge:=side.normalized().cross(Vector3.BACK)
		thin[i]+=Vector3.BACK*(r*0.69)+edge*r*0.29
		sizes[i]*=0.69
		if i>0 and i<points.size()-1:
			suck(thin[i]+Vector3.BACK*(r*0.28),maxf(2.44,r*0.48))
			if i%2==1:bead(points[i]+(Vector3.BACK*0.54-edge*0.76)*r,r*0.19,MARKS,8)
	curve(thin,sizes,UNDER,0.52,Vector3.BACK,9)

func sculpt()->void:
	joint("body",Vector3(0,102,-9))
	c.gloss=0.28
	oval(Vector3(0,-29,-3),Vector3(76,51,61),DARK,Vector3.ZERO,19)
	for s:int in [-1,1]:
		joint("crown%d"%s,Vector3(46*s,17,-26))
		stream([Vector3.ZERO,Vector3(24*s,1,1),Vector3(42*s,18,8),Vector3(45*s,38,10),Vector3(59*s,62,11),Vector3(88*s,63,12),Vector3(103*s,48,14),Vector3(95*s,29,18),Vector3(83*s,35,22),Vector3(85*s,46,22)],[25,24,21,19,15,12,10,7,5,0])
		joint("fin%d"%s,Vector3(39*s,-17,-43))
		stream([Vector3.ZERO,Vector3(26*s,5,4),Vector3(55*s,-3,3),Vector3(78*s,7,2),Vector3(102*s,21,5),Vector3(106*s,38,5),Vector3(96*s,52,2),Vector3(79*s,46,4),Vector3(82*s,31,9),Vector3(92*s,36,13)],[25,24,21,17,15,12,10,7,4.7,0])
		joint("side%d"%s,Vector3(31*s,-16,9))
		stream([Vector3.ZERO,Vector3(37*s,5,2),Vector3(71*s,-6,9),Vector3(94*s,-24,14),Vector3(98*s,-49,17),Vector3(88*s,-69,20),Vector3(73*s,-74,20),Vector3(49*s,-65,20),Vector3(49*s,-48,20),Vector3(61*s,-43,20),Vector3(68*s,-52,21)],[23,28,26,22,18,15,14,9,7,5,0])
		joint("fore%d"%s,Vector3(5*s,-12,44))
		stream([Vector3.ZERO,Vector3(13*s,-22,5),Vector3(40*s,-33,14),Vector3(66*s,-43,15),Vector3(82*s,-61,18),Vector3(73*s,-80,23),Vector3(50*s,-89,24),Vector3(26*s,-84,26),Vector3(18*s,-67,27),Vector3(30*s,-57,29),Vector3(40*s,-66,31),Vector3(33*s,-75,34)],[24,27.5,26,23,21,17,13,11,8.2,6,3.8,0])
	joint("head",Vector3(0,29,13))
	c.gloss=0.34
	oval(Vector3(9,24,-29),Vector3(83,78,79),SKIN,Vector3(-0.38,0,0.13),25)
	oval(Vector3(0,0,2),Vector3(71,61,60),CROWN,Vector3.ZERO,20,0.83)
	for s:int in [-1,1]:
		dot(s*54,-6,5,20,37,42,DARK,s*0.28,17)
		dot(s*44,18,27,24,41,20,SKIN,-s*0.35,15)
		for j in 3:
			dot((62+j*5)*s,16+j*11,34-j*9,4.2,5.6,4.27,MARKS,s*0.41)
			dot(41*s+j*8,43+j*7,22+j,4+j*1.52,4.12+j*0.82,5,Color("a3dc52"))
	eyes(28,-6,53,1.61,Color("ffba0a"),DARK,0.58,true)
	for s:int in [-1,1]:
		knot([Vector3(0,-1,65),Vector3(17*s,11,65),Vector3(39*s,27,50),Vector3(54*s,31,40),Vector3(65*s,22,33)],[4.4,8.5,11,8.55,0],SKIN)
		dot(15*s,-37,45,19,25,26,SKIN,-s*0.24)
		dot(49*s,-30,29,21,7,14,SKIN,-s*0.06)
	dot(0,-36,53,16,16,21,DARK)
	dot(0,-36,60,11,11,17,Color("bd4b2a"))
	dot(0,-36,63,7,7,16,COAL)
	stars(Vector3(36,67,35),30,SHELL,-0.43)
	for j in 3:
		frame(Vector3(54+j*12,60-j*9,29-5*j),Vector3(0,1.16,0.13))
		for q in 7:
			var a:=(q-3)*0.27
			dot(sin(a)*9,cos(a)*9,0,2.4,8,4,Color("ffdfaa"),-a)
		frame()
	for j in 4:
		curve([Vector3(-22,64,-25),Vector3(-14-j*11,84,-20),Vector3(-22-j*10,100+7*j,-29),Vector3(-15-9*j,112+j*2,-24)],[7,7,5.1,0],Color("8ab72c"),0.54,Vector3.BACK,7)

