extends RefCounted

## Native models for the three species of each region. Shared topology for
## eyes, beaks, quills and sockets keeps the eyes legible at around 45 px.
## The two appendages have their own pivots and are animated independently.
const INK:=Color("2a163a")
const IVORY:=Color("fff2d6")
const WHITE:=Color("fffafa")
const GOLD:=Color("ffb01a")
const LIME:=Color("a7df27")
const CERISE:=Color("fa3f79")
const IRIS:=Color("5932a3")
const CORAL:=Color("fc5d23")
const COLD:=Color("5af4ff")
const SCALES:=[
	["f6c575","ffb405","83394d"],["aa4322","372455","752463"],
	["ec8930","f9b532","7fb627"],["6d5aa9","bb5ef5","702296"],
	["f46021","154ad8","882b84"],["c5defa","d4c7ff","44aeff"],
	["8891cb","fca81a","ffa807"],["e1a56d","c96421","58607a"],
	["64384d","ff6804","50293f"],["853adc","1946cd","40135e"]
]
var w:int
var kind:int
var c:Clay
var skin:Color
var gaze:ArrayMesh

func _init(world:int,slot:int)->void:
	w=world
	kind=slot
	skin=Color(SCALES[world][slot])

func _ball(x:float,y:float,z:float,a:float,b:float,d:float,hue:Color,turn:=0.0,facets:=12)->void:
	c.ball(Vector3(x,y,z),Vector3(a,b,d),hue,Vector3(0,0,turn),facets,8)

func _quill(base:Vector3,tip:Vector3,width:float,hue:Color,facets:=9)->void:
	var v:=tip-base
	var mid:=(tip+base)*0.5
	var rot:=Quaternion(Vector3.UP,v.normalized()).get_euler()
	c.cylinder(mid,0.42,width,v.length(),hue,rot,0.4,facets)

func _spark(p:Vector3,r:float,hue:Color)->void:
	for i in 5:
		var theta:=i*TAU/5.0
		_quill(p,p+Vector3(sin(theta),cos(theta),0)*r,r*0.39,hue,6)

func _bud(p:Vector3,scale:float,leaves:=true)->void:
	var prev:=c.frame
	c.frame=prev*Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale),p)
	for i in 6:
		var angle:=TAU*i/6.0
		var b:=Basis(Vector3.UP,angle)
		if leaves:c.ball(b*Vector3(0,-1,12),Vector3(8,3,14),LIME if i%2==0 else Color("69bb23"),(b*Basis(Vector3.RIGHT,0.22)).get_euler(),10,6)
		c.ball(b*Vector3(0,6,9),Vector3(7,4.7,12),CERISE if i%2==0 else Color("ff81a2"),(b*Basis(Vector3.RIGHT,-0.43)).get_euler(),11,7)
	c.emit=0.35
	for i in 4:
		var u:=i*TAU/4
		_ball(sin(u)*3.2,12,cos(u)*3.2,2.4,5.1,2.4,GOLD)
	c.emit=0
	c.frame=prev

func _face(z:=18.0,scale:=1.0,eye_ink:=INK,visor:=false)->void:
	var parent:=c
	c=Clay.new()
	var wild:=kind==2 or w==8
	var round_eyes:=not wild and w in [0,3,4,5,9]
	var width:=0.88 if round_eyes else 1.0
	var glance:=Color("763345") if w in [1,2,6] else Color("27386b")
	c.frame=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale),Vector3(0,0,z))
	for i in [-1,1]:
		var rot:=Vector3(-0.06,i*0.38,0.20*i)
		var s:=float(i)
		c.gloss=0.08
		c.emit=0.11
		if visor:
			c.ball(Vector3(s*8.6,2.7,-0.6),Vector3(10,9,5.2),INK,rot,14,9)
			c.emit=0.89
			c.ball(Vector3(s*8.6,2.3,1.3),Vector3(7.5,6.7,4.5),eye_ink,rot,14,9)
			_ball(s*8.0,2.9,5.9,3.8,4.7,1.2,Color("ffffd2"))
		else:
			c.ball(Vector3(s*8.6,3,-0.54),Vector3(9.2,9.8,5.3),eye_ink,rot,16,10)
			c.emit=0.32
			c.ball(Vector3(s*8.6,3,0.44),Vector3(8.7,8.9,5.4),WHITE,rot,16,10)
			c.gloss=0.3
			c.emit=0.04
			c.ball(Vector3(s*6.28,3.27,5.22),Vector3(4.91*width,6.65,2.17),eye_ink,rot,14,9)
			c.emit=0.48
			c.ball(Vector3(s*6.28,1.7,6.58),Vector3(3.13,4.11,1.17),glance.lightened(0.14),rot,12,8)
			c.ball(Vector3(s*6.28,3.8,6.66),Vector3(3.05,4.76,1.15),INK,rot,12,8)
			c.emit=0.98
			_ball(s*6.28-1.42,5.1,7.88,1.6,1.7,0.79,WHITE,0,9)
			_ball(s*6.28+0.98,1.51,7.68,0.62,0.61,0.33,WHITE,0,8)
		c.emit=0.0
		c.gloss=0.04
		var slant:float=0.47 if wild else (0.32 if kind==1 else 0.21)
		var height:=10.44
		if not wild and w==1 and s>0:
			slant=-0.08
			height=14.9
		if not round_eyes or kind==1:
			c.ball(Vector3(9.28*s,height,4.04),Vector3(10.98,2.43 if wild else 1.98,2.71),INK,Vector3(0,s*0.41,s*slant),14,7)
		elif w!=9:
			_ball(s*8.15,14,0.9,5,1.41,2.3,eye_ink,-s*0.27)
	gaze=c.bake()
	c=parent
	var start:=c.frame
	c.frame=Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*scale),Vector3(0,0,z))
	if not visor and (kind!=1 or w not in [1,5,6]):
		c.emit=0.14
		if w in [1,2,4,9] and kind==0 or w==4 and kind==1:
			for i in [-1,1]:
				_ball(2.82*i,-8.55,0.85,3.8,1.6,2.4,INK,0.41*i)
				if w in [1,2,9] and kind==0:
					_ball(i*17,-4,-5.4,4.7,2.26,4.3,Color("ff8493"))
		elif w==0 and kind==0 or w==3 and kind==1:
			_ball(0,-8.32,1.16,4.82,5.63,2.51,INK)
			_ball(0,-10.84,2.77,3.5,2.32,1.08,CERISE)
		else:
			_ball(0,-8.7,0.91,7,4.98,2.66,Color("451030"))
			_ball(0,-10.65,2.87,4.02,2.32,1.08,Color("ff5070"))
			for i in [-1,1]:
				_quill(Vector3(i*4,-5.46,2.4),Vector3(i*3.71,-10,3.85),2.52,IVORY)
	c.emit=0.0
	c.gloss=0.23
	c.frame=start

func _stone(hue:Color,light:Color,molten:=false)->void:
	c.gloss=0.34
	for j in 17:
		var theta:=j*2.39996
		var elev:=asin(1.0-2.0*(j+0.5)/17.0)
		var dir:=Vector3(cos(theta)*cos(elev),sin(elev),sin(theta)*cos(elev))
		if dir.z>0.38 and absf(dir.x)<0.73:continue
		var radius:=9.6+fmod(j*6.79,6.1)
		var b:=Basis(Quaternion(Vector3.UP,dir))
		var color:=light if (not molten and dir.y>0.35) else hue.lerp(light,0.19*(j%3))
		c.ball(dir*20.8,Vector3(radius,8.22,radius),color,b.get_euler(),7,5,0.88)
		if molten:
			c.emit=0.72
			c.ball(dir*27,Vector3(2.1,2.45,3.5),CORAL,b.get_euler(),7,4)
			c.emit=0

func _fuzz(hue:Color,radius:float)->void:
	for j in 15:
		var a:=j*TAU/15.0
		var p:=Vector3(sin(a)*19,cos(a)*17,-1)
		c.ball(p,Vector3.ONE*(radius+1.4*sin(j*8)),hue.lightened((j%3)*0.04),Vector3.ZERO,10,6)

func _tongue(x:float,y:float,z:float,s:float,hue:Color)->void:
	var p:=Vector3(x,y,z)
	var pts:PackedVector3Array=[]
	for a in [Vector3.ZERO,Vector3(0,3,-3),Vector3(3,10,-7),Vector3(-1,15,-9),Vector3(5,24,-11)]:
		pts.append(p+a*s)
	c.stroke(pts,[Vector2(7,5)*s,Vector2(10,8)*s,Vector2(6.7,5)*s,Vector2(4,4)*s,Vector2.ZERO],hue,Vector3.RIGHT,11)

func body()->ArrayMesh:
	c=Clay.new()
	c.contacts=[Vector4(0,0,24,17)]
	if kind==0:_runner()
	elif kind==1:_airborne()
	else:_guard()
	c.contacts=[]
	return c.bake()

func _runner()->void:
	var hue:=skin
	if w==8:c.emit=0.8
	if w==6 or w==5:_fuzz(skin,10.3)
	if w==9 or w==2 or w==1 or w==4:
		c.ball(Vector3(0,-4,-12),Vector3(21,17,25),skin,Vector3.ZERO,14,9)
	c.ball(Vector3.ZERO,Vector3(24.4,21.4,23.1),CORAL if w==8 else hue,Vector3.ZERO,18,12,0.92)
	c.contacts=[]
	c.emit=0
	match w:
		0:
			_bud(Vector3(0,20,0),1.22)
			for s in [-1,1]:_ball(s*16,-4,14,5,2.8,3.1,Color("fe8571"))
		1:
			_ball(0,-3,13,23,17,11,Color("ffce88"))
			for j in [-1,1]:
				_ball(23*j,1,-1,9,11,5,hue)
				_ball(23*j,1,1,7,8.3,4,Color("ffb876"))
				_ball(5*j,19,6,5,10,8,hue,-0.61*j)
			c.stroke([Vector3(0,0,-24),Vector3(0,1,-38),Vector3(0,8,-49),Vector3(0,22,-54),Vector3(0,29,-45),Vector3(0,26,-38),Vector3(0,19,-39)],[Vector2.ONE*5,Vector2.ONE*4,Vector2.ONE*4.4,Vector2.ONE*4.35,Vector2.ONE*4.25,Vector2.ONE*3.86,Vector2.ONE],hue,Vector3.RIGHT,10)
		2:
			_ball(0,-7,7,24,15,19,IVORY)
			_ball(0,3,2,23,17,21,skin)
			for s in [-1,1]:
				var base:=Vector3(s*14,12,1)
				var tip:=Vector3(s*35,50,-7)
				_quill(base,tip,13,hue,13)
				_quill(base+Vector3(0,4,8),tip+Vector3(-2*s,-5,2),7.4,Color("ff9f91"),12)
			_ball(0,-4,26,3.5,2.6,2.1,INK)
			_ball(0,3,-26,13,13,23,hue)
			_ball(0,6,-42,10,10,15,IVORY)
		3:
			_stone(skin,Color("49bcff"))
		4:
			c.ball(Vector3(0,7,-13),Vector3(28,26,27),Color("ff8c43"),Vector3.ZERO,17,12)
			for s in [-1,1]:
				for i in 5:
					var alpha:=i*1.72
					var r:=float(16-i*3)
					_ball((24+i*0.42)*s,8+r*sin(alpha),-16+r*cos(alpha),5,7-i,7-i,Color("ffd78e"),0,10)
				_ball(19*s,-7,11,10,10,10,Color("ff8133"))
			_ball(0,24,-17,17,14,16,Color("fee1aa"))
		5:
			for s in [-1,1]:
				_ball(s*16,19,0,5,17,5,Color("8a522e"),-0.42*s)
				_ball(s*13,26,0,8,4,4,Color("a65f37"),-0.23*s)
				_ball(s*8,31,0,3,6,4,Color("c47240"),0.26*s)
				_ball(s*17,4,11,6,4,5,Color("ffc1d3"))
			_ball(0,15,12,18,8,12,WHITE)
		6:
			for s in [-1,1]:
				_ball(s*21,2,0,13,13,12,skin)
				for k in 5:
					var u:=k*PI*0.52
					_ball(s*(24+5*cos(u)),1+6*sin(u),11,4,4,2,Color("c7cef7"))
			_quill(Vector3(-21,14,11),Vector3(-13,31,7),5,GOLD)
		7:
			c.gloss=0.61
			c.box(Vector3.ZERO,Vector3(50,41,46),13,Color("f7c37a"))
			for s in [-1,1]:
				_ball(26*s,0,0,6,12,11,Color("d94226"))
				_ball(16*s,32,-1,12,12,5,GOLD)
				_ball(16*s,32,1,6,6,6,Color("573137"))
			c.box(Vector3(0,29,-1),Vector3(24,7,7),2,GOLD)
			_ball(0,23,0,5,9,5,Color("e78514"))
			c.box(Vector3(0,1,20),Vector3(43,26,13),6,Color("292237"))
		8:
			_stone(Color("4a2736"),Color("aa3b33"),true)
			c.emit=0.46
			_tongue(0,21,-4,1.23,CORAL)
			_tongue(4,23,0,0.71,GOLD)
			for s in [-1,1]:_ball(s*22,-4,5,10,10,12,Color("89484a"))
		9:
			for s in [-1,1]:
				_ball(s*13,24,-10,8,23,8,skin,-0.41*s)
				_ball(s*13,24,-3,4.3,18.1,4,Color("ff94ce"),-0.41*s)
				_spark(Vector3(s*20,1,-18),7,IVORY)
			_ball(0,-3,-35,12,12,13,IVORY)
			_ball(0,-7,9,21,14,15,IVORY)
	_face(25.0 if w in [1,2,7] else (22.52 if w==9 else 20.5),0.91,GOLD if w in [8,7] else INK,w in [7,8])


func _airborne()->void:
	c.gloss=0.25
	var size:=Vector3(21,19,23)
	var mouth:=0
	var face:=INK
	if w in [4,9]:
		size=Vector3(31,13,22)
	if w in [0,2]:
		c.ball(Vector3(0,0,-13),Vector3(21,19,27),GOLD,Vector3.ZERO,16,10)
		c.cylinder(Vector3(0,0,-21),20.1,18.64,8,Color("552538"),Vector3(PI*0.5,0,0),2)
		c.cylinder(Vector3(0,0,-10),21.32,21.13,7,Color("552538"),Vector3(PI*0.5,0,0),2)
		_quill(Vector3(0,0,-37),Vector3(0,-1,-49),6,INK)
		for s in [-1,1]:
			var p:=Vector3(12*s,26,10)
			_quill(Vector3(6*s,13,8),p,2.81,Color("522436"))
			_ball(p.x,p.y,p.z,3.8,4,4,GOLD)
	if w==8:c.emit=0.58
	c.ball(Vector3.ZERO,size,skin,Vector3.ZERO,17,11)
	c.contacts=[]
	match w:
		1,5,6:
			_ball(0,-5,9,20,16,16,IVORY)
			var color:Color=[Color("356ad4"),Color("e2d2ff"),Color("4599f2")][0 if w==1 else w-4]
			for i in 3:
				c.ball(Vector3(i*7-7,-3,-23),Vector3(5,5,21),color,Vector3(0,0.34-i*0.34,0),11,7)
			for s in [-1,1]:
				c.ball(Vector3(8*s,17,-4),Vector3(6,15,7),skin,Vector3(-0.49,0,-0.41*s),11,7)
				c.ball(Vector3(9*s,-18,2),Vector3(5.1,5.8,6.1),GOLD)
			mouth=19 if w==1 else 12
			if w==5:face=Color("2d376b")
		2:
			c.gloss=0.61
			_ball(0,11,-1,22.9,14,25,GOLD)
			_ball(0,13,19,8,8,6,Color("1864dd"))
			for s in [-1,1]:
				_quill(Vector3(15*s,12,10),Vector3(23*s,32,1),6,GOLD,12)
				_quill(Vector3(17*s,-6,9),Vector3(22*s,-20,17),4.3,GOLD,11)
				_ball(s*8,-18,4,4,6,5,INK)
		3:
			for s in [-1,1]:
				_ball(10*s,21,0,5,15,5,Color("ff85ee"),-0.51*s)
				_ball(8*s,-15,-1,6,11,7,Color("43286c"))
			for i in 8:
				var a:=i*PI/4
				_ball(18*sin(a),-12,16*cos(a),6,8,7,Color("ffcbfc"))
		4:
			c.ball(Vector3(0,-4,4),Vector3(31,12,23),Color("fff3ea"))
			c.ball(Vector3(0,4,2),Vector3(31,11,24),skin)
			for i in 5:
				_ball(9.4*i-19,13-abs(i-2)*1.6,-2,3,2,6,Color("7cdef3"))
			c.stroke([Vector3(0,-3,-16),Vector3(0,1,-29),Vector3(1,11,-42),Vector3(2,15,-52),Vector3(3,10,-61)],[Vector2(7,4),Vector2.ONE*3,Vector2.ONE*2.7,Vector2.ONE*2,Vector2.ONE],skin,Vector3.RIGHT,9)
			face=Color("24154a")
		7:
			c.gloss=0.64
			c.cylinder(Vector3(0,14,0),21,25,11,skin,Vector3.ZERO,3)
			c.cylinder(Vector3(0,22,0),7,8,12,Color("703032"),Vector3.ZERO,2)
			_ball(0,1,18,16,16,9,Color("432033"))
			_ball(0,1,23,12,12,8,GOLD)
			_ball(0,1,28,8,8,6,Color("5c2838"))
			c.emit=0.78
			_ball(-3,4,33,3,3,2,IVORY)
			_quill(Vector3(0,-17,0),Vector3(0,-33,0),10,GOLD)
			for s in [-1,1]:
				c.cylinder(Vector3(s*20,0,-3),9,9,9,GOLD,Vector3(0,0,PI*0.5),2,9)
			return
		8:
			_ball(0,0,1,21,20,24,Color("ff950c"))
			_tongue(0,5,-11,1.58,Color("fc4d09"))
			_tongue(1,9,3,1.1,Color("ffcb16"))
			_ball(0,-3,-19,16,14,16,CORAL)
		9:
			c.emit=0.38
			c.ball(Vector3.ZERO,Vector3(32,23,23),Color("2671e0"))
			for i in 12:
				var a:=i*TAU/12
				_ball(28*sin(a),-10,19*cos(a),7.2,5.2,7.2,Color("aa8bfb"))
			_spark(Vector3(-19,12,13),10,Color("fff680"))
			_spark(Vector3(25,5,13),6,Color("fff680"))
	_face(23.7 if w in [1,4,5,6,8] else (21.9 if w==0 else 20.25),0.841,face)
	if mouth:
		_quill(Vector3(0,-3,20),Vector3(0,-8,24+mouth),8.56,GOLD,14)
		_quill(Vector3(0,-7,22),Vector3(0,-15,21+mouth*0.82),5.24,CORAL,12)

func _guard()->void:
	c.gloss=0.37
	var spike:Color=[Color("e9ab4c"),Color("ce9539"),Color("ffe590"),Color("cb46ee"),Color("db4cdd"),Color("92d8ff"),GOLD,Color("9495b3"),Color("651f31"),Color("a526cc")][w]
	if w==8 or w==6:c.emit=0.61
	c.ball(Vector3.ZERO,Vector3(24,22,23),CORAL if w==8 else skin,Vector3.ZERO,18,11,0.92)
	c.contacts=[]
	c.emit=0
	if w==1:
		for i in 13:
			var a:=i*2.4
			_ball(20*sin(a),20*cos(a),-6,9.34,9.67,10,skin.lightened(0.06*(i%4)))
		for i in 5:
			var a:=i*TAU/5.0
			c.ball(Vector3(11*sin(a),19,11*cos(a)),Vector3(7,5,16),Color("80bd1d"),Vector3(0.55,a,0),11,6)
	if w==2:_bud(Vector3(1,20,0),0.595,false)
	if w==3:_stone(Color("77239b"),Color("eb60ff"))
	if w==5:_stone(Color("2f65d3"),Color("63def8"))
	if w==7:
		c.box(Vector3.ZERO,Vector3(51,46,46),15,Color("64617a"))
		for i in [-1,1]:
			c.box(Vector3(i*23,-6,4),Vector3(11,14,18),4,Color("422a3c"))
			for j in 3:
				c.emit=0.65
				c.box(Vector3(i*28,-11+j*5.2,4),Vector3(2.4,2.6,13),1,GOLD)
		c.emit=0
		c.cylinder(Vector3(0,24,-15),7,7,20,Color("733934"),Vector3.ZERO,2,10)
		c.cylinder(Vector3(0,34,-15),10,10,8,Color("d57524"),Vector3.ZERO,2,10)
		for j in 3:_ball(0,43+j*7,-18-j*5,7-j,8-j,6,Color("bbc6d9"))
	if w==8:_stone(Color("4a243b"),Color("89304a"),true)
	if w==9:
		c.emit=0.49
		for i in 9:
			var a:=i*TAU/9.0
			_ball(22*sin(a),22*cos(a),3,5,6,7,Color("6d2fb1"))
	var count:int=[11,9,8,12,21,11,9,8,10,14][w]
	for k in count:
		var a:=TAU*(k+0.12)/count
		var b:=Vector3(sin(a),cos(a),0)
		var rot:=Basis(Vector3.BACK,-a)
		var length:=34.0+(k%4)*1.7
		if w<4 and b.y< -0.5:continue
		if w==0:
			c.ball(b*20.8,Vector3(8,7,12),Color("b26b33"),rot.get_euler(),10,6)
		if w in [3,5]:
			var u:=b*length
			_quill(b*19.0,u,8.4,spike.darkened(0.24),6)
			_quill(u,u+b*7,7.8,spike,6)
			_quill(u,u-b*12,7.8,spike,6)
		elif w==6:
			c.emit=0.69
			var prev:=c.frame
			c.frame=Transform3D(rot,Vector3.ZERO)
			for q in 2:
				c.box(Vector3(-1+q*3,26+8*q,0),Vector3(5.4,17,6),2.1,Color("ffdb1c"),Vector3(0,0,-0.57+q*1.14),1)
			c.frame=prev
		else:
			if w==4:length+=4.75
			_quill(b*19.0,b*length,4.7 if w==4 else 6.37,spike)
	if w in [4,9]:
		for i in 8:
			var a:=i*PI/4
			var dir:=Vector3(sin(a),cos(a),0.77)
			_quill(dir*18,dir*29,5.0,spike.darkened(0.28))
	c.emit=0.0
	_face(22.7 if w==7 else 20.77,0.95,GOLD if w in [7,8] else (Color("f280ff") if w==9 else INK),w in [7,8,9])


func limb(side:int)->ArrayMesh:
	c=Clay.new()
	if kind==1:_wing(side)
	else:_foot(side)
	return c.bake()

func _wing(s:int)->void:
	match w:
		0,2,3:
			var hue:Color=[Color("fff0b0"),Color.WHITE,GOLD,Color("fbaaef")][w]
			var inner:Color=[Color("eaefff"),Color.WHITE,Color("39aef6"),Color("bbbdff")][w]
			for i in 2:
				var p:=Vector3(s*(18-4*i),3-5*i,1-15*i)
				var form:=Vector3(24-5*i,3,11)
				var turn:=Vector3(0,0.07*s,s*(0.39-0.31*i))
				c.ball(p,form,hue,turn,16,8)
				c.emit=0.25
				c.ball(p+Vector3(0.9*s,0,0),form-Vector3(2,-0.75,2),inner,turn,16,8)
				c.emit=0.46
				c.ball(p+Vector3(7*s,3.8,1),Vector3(8,1.3,1.7),IVORY,turn,10,5)
				c.emit=0
		1,5,6:
			var tip:Color=Color("4aa9eb") if w==1 else (WHITE if w==5 else Color("ffe72a"))
			for i in range(5,-1,-1):
				var turn:=Vector3(0,i*0.062*s,(0.68-i*0.225)*s)
				var r:=float(25-i*2.7)
				c.ball(Vector3(s*(r-1),10-i*4,2-i*2.4),Vector3(r,4.59,6.51),tip.lerp(skin,i*0.175),turn,11,7)
			c.ball(Vector3(11*s,-2,4),Vector3(16,12,8),skin,Vector3(0,0,0.55*s),12,8)
		4:
			c.ball(Vector3(9*s,0,0),Vector3(20,6,16),IVORY,Vector3(0,0,0.26*s))
			c.ball(Vector3(9*s,3,0),Vector3(20,6,16),skin,Vector3(0,0,0.26*s))
			_quill(Vector3(s*20,5,0),Vector3(38*s,15,-11),8,skin)
			for i in 3:_ball((6+i*7)*s,8+i*1.32,2,2,2,3,COLD)
		7:
			c.box(Vector3(s*24,1,0),Vector3(41,4,9),1.9,Color("aa591d"))
			c.ball(Vector3(s*31,2,0),Vector3(24,2.7,10),GOLD)
			_ball(0,0,0,8,7,8,Color("a63d22"))
		8:
			c.gloss=0.14
			c.ball(Vector3(s*15,1,-2),Vector3(16,12,3),Color("ae2c1d"),Vector3(0,0,0.27*s))
			_quill(Vector3(9*s,2,-1),Vector3(32*s,12,-4),8,Color("b5271b"))
			for i in 3:
				_quill(Vector3(18*s,10,0),Vector3((10+i*13)*s,-13+i*5,0),3.12,Color("5a2430"))
			_quill(Vector3(0,1,0),Vector3(25*s,15,0),4,Color("672332"))
		9:
			for i in 3:
				var x:=s*(5.0+8*i)
				var length:=31-i*4
				c.emit=0.39
				c.stroke([Vector3(x,0,0),Vector3(1.1*x,-9,4),Vector3(x-6*s,-18,0),Vector3(x,-length,-6),Vector3(x+7*s,-length+2,-8)],[Vector2.ONE*5,Vector2.ONE*5.2,Vector2.ONE*4.8,Vector2.ONE*3.1,Vector2.ONE],Color("42caff").lerp(Color("ac5ae6"),i*0.5),Vector3.RIGHT,9)

func _foot(s:int)->void:
	var hue:=skin.darkened(0.26)
	if kind==0 and w>=5:hue=[Color("ba6836"),Color("eb3f28"),Color("b74326"),Color("843029"),Color("9041bf")][w-5]
	if kind==0 and w==4:
		for i in 3:_quill(Vector3(3*s,5,-12*i),Vector3((12+i)*s,-15,6-10*i),5,Color("c43716"))
		_ball(4*s,0,15,11,13,12,CORAL,-0.34*s)
		for y in [-1,1]:
			_quill(Vector3(5*s,4*y,22),Vector3(3*s,6*y,36),6.1,Color("ff9936"))
		return
	if kind==2 and w>=4:
		c.emit=0.61
		_ball(0,0,-1,5.2,6.3,6.7,skin.lightened(0.31))
		_quill(Vector3.ZERO,Vector3(s*10,-6,9),4.4,skin)
		return
	c.ball(Vector3(s*2,-2,-1),Vector3(6,7,6),skin)
	c.ball(Vector3(s*3,-7,4.5),Vector3(9.8,6.4,12.9),hue,Vector3.ZERO,13,8,0.82)
	if w in [1,2,9]:
		for i in 3:
			_ball(s*3+5*(i-1),-8,14,3.7,4.3,5.51,IVORY)
	if w in [5,6,7]:
		c.ball(Vector3(s*3,-11,4),Vector3(10,3.42,13.1),GOLD if w!=6 else WHITE)
		c.cylinder(Vector3(2*s,-2,0),8,7.4,5,Color("723c3c") if w!=6 else GOLD,Vector3.ZERO,1.5,10)

