extends "res://scripts/models/masters/carver.gd"

const PLUM:=Color("692783")
const GRAPE:=Color("442356")
const HAT:=Color("ec3227")
const CREME:=Color("ffdda3")
const BARK:=Color("93411c")

func sculpt()->void:
	joint("body",Vector3(0,77,0))
	c.gloss=0.11
	# Cape and ermine, with a bright line of golden stitching.
	for i in 2:
		var step:float=[0,0.095][i]
		var next:float=[0.095,1.0][i]
		var start:=c.count()
		for j in 3:
			var t:=lerpf(step,next,float(j)/2)
			var r:=lerpf(105,65,t)
			for k in 37:
				var a:float=TAU*k/36
				var d:=Vector3(sin(a),0,cos(a))
				var v:=Vector3(0,-54+76*t+sin(7*a)*2.1,-13)+d*Vector3(r,1,lerpf(53,42,t))
				c.vertex(v,(d+Vector3(0,0.42,0)).normalized(),c.paint(SUN if i==0 else PLUM))
		c.grid(start,37,3)
	oval(Vector3(0,-11,0),Vector3(70,56,60),PLUM,Vector3.ZERO,24)
	oval(Vector3(0,-13,15),Vector3(53,53,51),CREME,Vector3.ZERO,20)
	oval(Vector3(0,-15,21),Vector3(49.5,50,48),Color("fff0cb"),Vector3.ZERO,19)
	for i in 3:bead(Vector3(0,-38+13*i,63+i*2.7),5,SUN)
	for i in 26:
		var a:=i*TAU/26
		var point:=Vector3(66*sin(a),14-6*cos(a),57*cos(a))
		bead(point,13.2-(i%2),MILK,12)
		bead(point+Vector3(0,-12,0),4.21,SUN,9)
	badge(Vector3(0,5,69),14,CHERRY)
	for s in [-1,1]:
		knot([Vector3(s*10,3,69),Vector3(s*26,-14,64),Vector3(37*s,-45,54),Vector3(s*57,-52,39)],[3.6,3.8,4,2.7],SUN)
		frame(Vector3(80*s,-19,20),Vector3(0,s*0.53,0.12*s))
		for y in [-7,6,19]:
			oval(Vector3(0,y,-1-y*0.25),Vector3(3,8,2),SUN,Vector3(0,0,0.39*s),9)
		frame()
	joint("head",Vector3(0,54,4))
	oval(Vector3(0,1,0),Vector3(59,50,54),CREME,Vector3.ZERO,28,0.78)
	dot(0,-20,52,18,15,7,INK)
	dot(0,-25,57,9,7,3,Color("f24450"))
	for s in [-1,1]:
		dot(s*36,-13,38,12,8,9,Color("ff8c63"))
		sleeve(Vector3(s*49,-2,10),Vector3(s*69,12,4),9,0.3,MILK)
	eyes(19,5,53,1.13,Color("bf5016"),MILK,0.41)
	bead(Vector3(0,-6,63),12.8,Color("ffb278"),17)
	for s in [-1,1]:
		joint("whisker%d"%s,Vector3(0,-12,57),"head")
		knot([Vector3(0,-2,6),Vector3(13*s,-4,9),Vector3(29*s,-14,8),Vector3(46*s,-16,3),Vector3(59*s,-8,-2),Vector3(61*s,2,-4),Vector3(54*s,8,-5)],[7,13,16,12,8,3.9,0],SNOW,0.79,Vector3.BACK,15)
		knot([Vector3(6*s,-4,9),Vector3(20*s,-14,5),Vector3(36*s,-22,0),Vector3(54*s,-24,-4)],[5,11,8,0],MILK,0.4)
	joint("cap",Vector3(0,33,0),"head")
	c.gloss=0.34
	var red:=Color("e92a2a")
	var path:=[Vector3(0,-6,0),Vector3(0,-11,0),Vector3(0,-5,0)]
	var radii:=[Vector2(16,14),Vector2(77,69),Vector2(98,89)]
	for i in 14:
		var a:=PI*0.5*i/13.0
		path.append(Vector3(0,3.0+62.0*sin(a),0))
		radii.append(Vector2(102,96)*cos(a))
	c.stroke(path,radii,red,Vector3.RIGHT,44)
	oval(Vector3(0,-6,0),Vector3(96,11,87),Color("ffb292"),Vector3.ZERO,29)
	for i in 30:
		var a:=TAU*i/30
		oval(Vector3(0,-9,0)+Basis(Vector3.UP,a)*Vector3(0,0,61),Vector3(4,6,32),Color("ffd8b1"),Vector3(0,a,0),9)
	for i in 9:
		var a:=TAU*i/9.0
		_patch(a,0.45,12+(i%3)*1.6,Color("ffeabe"))
		_patch(a+0.32,0.23,6,CREME)
	for i in 5:_patch(TAU*(i+0.24)/5.0,1.0,12.4,MILK)
	crown(Vector3(31,60,-2),25,35,-0.22)
	for s in [-1,1]:
		joint("boot%d"%s,Vector3(39*s,-46,1))
		c.cylinder(Vector3(0,-10,0),18,15,30,BARK,Vector3.ZERO,3)
		oval(Vector3(0,-21,5),Vector3(21,11,28),BARK,Vector3.ZERO,16,0.68)
		c.box(Vector3(0,-14,19),Vector3(17,11,7),2,SUN)
		c.box(Vector3(0,-14,22),Vector3(11,5,4),1,GRAPE)
		joint("arm%d"%s,Vector3(52*s,14,9))
		sleeve(Vector3.ZERO,Vector3(s*19,-18,28),22,27,PLUM,3,19)
		sleeve(Vector3(s*18,-17,25),Vector3(s*21,-20,31),27,27,SUN,2.1,19)
		frame(Vector3(s*22,-24,42),Vector3(0,0.1,-s*1.14))
		paw(CREME,s,0.78)
	joint("staff",Vector3(-27,-27,55),"arm-1")
	sleeve(Vector3(0,-49,0),Vector3(0,56,0),4.4,5.5,BRASS,1.4)
	bead(Vector3(0,-49,0),6,SUN)
	sleeve(Vector3(0,23,0),Vector3(0,33,0),8,12,SUN,2)
	c.gloss=0.44
	dot(0,51,0,20,24,20,SUN)
	sleeve(Vector3(0,59,0),Vector3(0,70,0),22,19,BRASS,4)
	for k in 13:
		var a:=TAU*k/13
		bead(Vector3(sin(a)*19,62,cos(a)*19),4.41,Color("ad591c"))
	dot(0,69,0,19,8,19,BARK)
	dot(4,76,0,4,9,4,BRASS,-0.62)
	dot(16,78,0,12,5,6,Color("b1cc28"),0.26)


func _patch(angle:float,elevation:float,radius:float,hue:Color)->void:
	var start:=c.count()
	for j in 4:
		var r:=j/3.0
		for i in 17:
			var a:=-TAU*i/16
			var x:=cos(a)*r*radius
			var y:=sin(a)*r*radius
			var el:=elevation+y/80.0
			var az:=angle+x/(100.0*cos(elevation))
			var p:=Vector3(0,3.0+62.0*sin(el),0)+Vector3(102*sin(az),0,96*cos(az))*cos(el)
			var normal:=Vector3(sin(az)*cos(el),1.46*sin(el),cos(az)*cos(el)).normalized()
			c.vertex(p+normal*(0.56+1.14*(1-r*r)),normal,c.paint(hue))
	c.grid(start,17,4)
