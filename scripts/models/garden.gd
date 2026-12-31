extends RefCounted

## True silhouettes for every biome. Leaves and soft tips share a root at
## y=0, so they sway without the stems detaching under the wind shader.
var w:int
var ink:Array[Color]
var rng:RandomNumberGenerator
const FRONT:=Vector3(PI*0.5,0,0)

func _init(world:int,paints:Array[Color],random:RandomNumberGenerator)->void:
	w=world
	ink=paints
	rng=random

func roots(c:Clay,id:int)->bool:
	match w:
		1:
			_rosette(c,Vector3.ZERO,0.44+id*0.08,id)
		2:
			if id==1:
				_rosette(c,Vector3.ZERO,0.4,-1)
			else:
				c.gloss=0.11
				for i in 4:
					var height:=rng.randf_range(12,30)
					c.ball(Vector3(i*12-18,height*0.34,6*cos(i)),Vector3(9,height,9),Color("44be95").lerp(ink[0],rng.randf_range(0,0.31)),Vector3(0,0,(1.5-i)*0.39),10,6)
				if id==2:_bloom(c,Vector3(-8,37,8),8,Color("ff5486"))
		4:
			_anemone(c,id)
		5:_fir(c,id)
		6:_plumes(c,id)
		8:_cinder(c,id)
		9:_lantern(c,id)
		_:
			return false
	return true

func tree(c:Clay,id:int)->bool:
	match w:
		1:_palm(c,id)
		2:
			if id==0:return false
			_obelisk(c)
		4:
			if id==0:return false
			_fan(c,Vector3.ZERO,1.0)
		5:
			if id==0:return false
			_lodge(c)
		6:_crown(c,id)
		7:
			if id==0:return false
			_station(c)
		8:_crater(c,id)
		9:_orrery(c,id)
		_:
			return false
	return true

func understory(c:Clay,id:int)->bool:
	match w:
		1:
			for i in 3:
				_rosette(c,Vector3((i-1)*53,6,sin(i*3.1)*9),0.84+id*0.17 if i==1 else 0.64,-1 if i!=1 else id+1)
		2:
			for i in 5:
				var p:=Vector3((i-2)*28,1,16*cos(1.94*i))
				var r:=rng.randf_range(23,32)
				c.ball(p,Vector3(r*1.63,r,r),Color("e4814d").lerp(ink[6],rng.randf_range(0,0.51)),Vector3(0,0,rng.randf()*0.22),11,7,0.71)
			_rosette(c,Vector3(31,28,5),0.64,-1)
		4:
			for i in [-1,0,1]:_fan(c,Vector3(49*i,0,4*i),0.43 if i==0 else 0.31)
		_:
			return false
	return true

func _bloom(c:Clay,p:Vector3,r:float,hue:Color)->void:
	c.gloss=0.24
	for j in 5:
		var a:=TAU*j/5
		c.ball(p+Vector3(sin(a)*r*0.78,cos(a)*r*0.78,0),Vector3(r*0.61,r,r*0.38),hue,Vector3(0,0,-a),8,5)
	c.ball(p+Vector3(0,0,0.27*r),Vector3.ONE*r*0.61,Color("ffe451"),Vector3.ZERO,10,7)

func _rosette(c:Clay,p:Vector3,scale:float,id:int)->void:
	c.gloss=0.13
	for j in 9:
		var a:=j*2.39
		var m:=Vector3(sin(a),0,cos(a))
		var h:=scale*rng.randf_range(45,76)
		var d:=scale*rng.randf_range(30,58)
		var at:=Vector3.UP*h
		var tip:=p+at*0.81+m*d
		var rib:=PackedVector3Array([p,p+m*d*0.24+at*0.63,p+m*d*0.68+at*0.94,tip])
		var rr:=PackedVector2Array([Vector2(3,3),Vector2(16,6),Vector2(12,5),Vector2(0,0)])
		for i in rr.size():rr[i]*=scale
		var hue:=Color("057f57").lerp(Color("acfa37"),rng.randf_range(0.08,0.64)) if w==1 else Color("158381").lerp(Color("f3ffd5"),rng.randf_range(0.21,0.64))
		c.stroke(rib,rr,hue,m.cross(Vector3.UP),6)
	if id>0:
		_bloom(c,p+Vector3(1,63,26)*scale,15*scale,Color("ff3574") if id==2 else Color("ff8931"))

func _palm(c:Clay,id:int)->void:
	c.gloss=0.055
	var side:=1 if id==0 else -1
	var height:=205-37*id
	var top:=Vector3(49*side,height,0)
	var bark:=Color("945039")
	for j in 8:
		var ratio:=(j+0.5)/8
		var p:=Vector3(49*side*ratio*ratio,height*ratio-5,0)
		var a:=Vector3(0,0,-side*ratio*0.52)
		var r:=23-ratio*11
		c.cylinder(p,r+1,r-0.8,height/8.0+15,bark.lerp(Color("f7ad5c"),0.22+ratio*0.39),a,4,10)
		c.cylinder(p+Vector3.UP*7,r+1.6,r,6,Color("8f5239"),a,1.2,10)
	c.gloss=0.1
	for j in 11:
		var a:=j*2.4+id*0.3
		var m:=Vector3(sin(a),0,cos(a))
		var h:=Vector3.UP*(56 if j%2 else 92)
		var span:=m*rng.randf_range(88,139)
		var end:=top+span+Vector3.UP*(-56 if j%2 else 13)
		var rib:=PackedVector3Array([top,top+span*0.24+h*0.60,top+span*0.52+h*0.72,top+span*0.82+h*0.47,end])
		var rr:=PackedVector2Array([Vector2(3,4),Vector2(22,9),Vector2(31,10),Vector2(24,7),Vector2(0,0)])
		var tone:=Color("087d57").lerp(Color("acfa37"),rng.randf_range(0.13,0.74) if j%2 else rng.randf_range(0.36,0.83))
		c.stroke(rib,rr,tone,m.cross(Vector3.UP),8,[0.44,0.12,0,0,0.11])
		for k in range(1,4):
			rib[k].y+=rr[k].y*0.93
			rr[k]=Vector2(1.8,1.5)
		c.stroke(rib,rr,tone.lightened(0.16),m.cross(Vector3.UP),5)
	for j in 4:
		var p:=top+Vector3((j-1.6)*19,-4+23*sin(2.9*j),22)
		c.ball(p,Vector3(14,19,14),Color("ffb01c") if j%2 else Color("ff6549"),Vector3(0,0,j-1.7),10,8)
	_rosette(c,Vector3(4,7,35),0.95,id+1)

func _obelisk(c:Clay)->void:
	c.gloss=0.09
	var sand:=Color("ffb569")
	var rust:=Color("c8533d")
	var glaze:=Color("14898f")
	var lift:=Vector3(0,PI*0.25,0)
	c.cylinder(Vector3(0,113,0),44,59,221,sand,lift,3.8,4)
	c.cylinder(Vector3(0,239,0),0.1,49,42,Color("ffda66"),lift,0,4)
	for j in 3:
		var r:=63-j*6
		c.cylinder(Vector3(0,13+j*23,0),r,r,25,ink[3].lerp(rust,j*0.33),lift,3,4)
	for j in 3:
		c.cylinder(Vector3(0,203+j*9,0),51-j*2,53-j*2,9,glaze if j==1 else rust,lift,1.6,4)
	c.cylinder(Vector3(0,155,33),22,22,9,rust,FRONT,2.4,16)
	c.cylinder(Vector3(0,155,37),14,14,9,Color("ffdd70"),FRONT,2.0,12)
	c.box(Vector3(0,155,41),Vector3(13,13,5),1.32,glaze,Vector3(0,0,PI/4))
	for s in [-1,1]:
		c.box(Vector3(12*s,115,38),Vector3(32,7,6),1.74,rust,Vector3(0,0,s*0.59))
	c.box(Vector3(0,95,38),Vector3(32,8,7),1.26,glaze)

func _anemone(c:Clay,id:int)->void:
	c.gloss=0.25
	var base:=Color("8d46cd") if id!=0 else Color("2ab2a7")
	var tint:=Color("ff82b4") if id==2 else Color("ffd2ab")
	for i in 7:
		var a:=2.49*i
		var v:=Vector3(sin(a),0,cos(a))
		var center:=v*13.0
		var h:=rng.randf_range(21,51)
		var tip:=v*22+Vector3.UP*h
		c.stroke([center,center+v*5+Vector3.UP*h*0.62,tip],[Vector2.ONE*6,Vector2.ONE*3,Vector2.ONE*3.7],base.lerp(tint,i*0.093),v.cross(Vector3.UP),7)
		c.ball(tip,Vector3(4,5,4),tint,Vector3.ZERO,8,5)

func _fan(c:Clay,p:Vector3,scale:float)->void:
	c.gloss=.17
	for j in 5:
		var v:=Vector3((j-2.0)*44,152.0-absf(j-2)*23,sin(2.4*j)*23)*scale
		var m:=Vector3(v.x*0.36,v.y*0.65,v.z*0.44)
		var hue:=Color("d73d79").lerp(Color("ff9e7e"),rng.randf_range(0,0.63))
		c.stroke([p,p+m,p+v],[Vector2.ONE*17*scale,Vector2.ONE*9*scale,Vector2.ONE*6*scale],hue,Vector3.RIGHT,8)
		for s in [-1,1]:
			var q:=(p+v).lerp(p+m,.72)
			var tip:=p+v+Vector3(s*23,17,s*15)*scale
			c.stroke([q,q+Vector3(s*23,13,9)*scale,tip],[Vector2.ONE*8*scale,Vector2.ONE*6*scale,Vector2.ONE*5*scale],hue,Vector3.RIGHT,7)
			c.ball(tip,Vector3.ONE*6.8*scale,hue.lightened(.42),Vector3.ZERO,7,5)
		c.ball(p+v,Vector3.ONE*7.2*scale,hue.lightened(.31),Vector3.ZERO,7,5)

func _fir(c:Clay,id:int)->void:
	c.gloss=.06
	for j in 4:
		var x:=(j-1.5)*12
		var y:=rng.randf_range(11,24)+id*2.7
		var point:=Vector3(x,y*.5,0)
		var a:=Vector3(0,0,-0.037*x)
		c.cylinder(point,2,13,y*1.67,Color("3a89a1"),a,1.9,9)
		c.ball(point+Vector3(x*.22,y*.62,0),Vector3(8,5,7),ink[0],a,8,6)
		if id==1 and j>0:c.ball(point+Vector3(1,1,7),Vector3.ONE*5,Color("ff425c"),a,9,6)

func _lodge(c:Clay)->void:
	c.gloss=.075
	var maple:=Color("966064")
	var dark:=Color("6b4050")
	var red:=Color("e15147")
	var shine:=Color("ffdb67")
	c.box(Vector3(0,56,0),Vector3(142,131,105),11,maple)
	for i in 7:
		c.cylinder(Vector3(0,12+i*16,51),9,9,159,Color("cb6f46").lerp(maple,i/12.0),Vector3(0,0,PI/2),1.6,10)
	for side in [-1,1]:
		var p:=Vector3(51*side,136,0)
		var a:=Vector3(0,0,-side*0.61)
		c.box(p,Vector3(146,24,144),8.7,red,a)
		c.box(p+Vector3.UP*15,Vector3(150,19,151),9,ink[1],a)
		var at:=Vector3(side*49,65,58)
		c.box(at,Vector3(29,38,7),2,dark)
		c.emit=0.73
		c.box(at+Vector3.BACK*3,Vector3(24,33,7),2.1,shine)
		c.emit=0
		c.box(at+Vector3.BACK*7,Vector3(23,3,7),1,dark)
		c.box(at+Vector3.BACK*7,Vector3(3,33,7),1,dark)
	c.box(Vector3(36,161,-26),Vector3(19,81,18),2.1,dark)
	c.box(Vector3(36,202,-26),Vector3(25,11,25),4.6,ink[1])
	c.box(Vector3(0,34,58),Vector3(47,76,15),6.8,dark)
	c.box(Vector3(0,32,63),Vector3(34,68,11),5,red)
	c.ball(Vector3(10,33,71),Vector3.ONE*4,shine)
	c.cylinder(Vector3(0,128,56),17,17,5,dark,FRONT,2.1,14)
	c.cylinder(Vector3(0,128,59),12,12,6,shine,FRONT,1,13)

func _plumes(c:Clay,id:int)->void:
	c.gloss=.18
	for j in 4:
		var rise:=rng.randf_range(28,47)
		var tip:=Vector3((j-1.5)*17,rise,0)
		var hue:Color=[Color("fff0b7"),Color("ffa7cd"),Color("abb3ff")][id]
		var bridge:=Vector3(tip.x*0.33,tip.y*.52,-3)
		c.stroke([Vector3.ZERO,bridge,tip],[Vector2(3,5),Vector2(10,4),Vector2.ZERO],hue,Vector3.RIGHT,7)
		c.ball(tip,Vector3(4.5,7,4.5),Color("fff8ce"),Vector3(0,0,-tip.x*.023),8,5)

func _crown(c:Clay,id:int)->void:
	c.gloss=.18
	var hue:=Color("ff86aa") if id==0 else Color("8c6bff")
	var bark:=Color("ad697a")
	c.stroke([Vector3(0,-12,0),Vector3(0,66,0),Vector3(13,112,0),Vector3(0,179,0)],[Vector2(24,19),Vector2(14,11),Vector2(12,9),Vector2(8,6)],bark,Vector3.RIGHT,12)
	for i in 3:
		var tip:=Vector3((i-1)*73,175+(42 if i==1 else 0),sin(i*3.1)*12)
		var bend:=Vector3(tip.x*.49,118,0)
		c.stroke([Vector3(4,67,0),bend,tip],[Vector2(14,12),Vector2(10,9),Vector2(7,6)],bark,Vector3.RIGHT,9)
		for j in 6:
			var offset:=Vector3(31*sin(j*2.54),32*cos(j*2.54),18*sin(j*1.3))
			c.ball(tip+offset,Vector3(38,39,39),hue.lerp(ink[1],rng.randf_range(.15,.83)),Vector3.ZERO,12,7)
		for j in 5:
			var p:=tip+Vector3(j*18-36,-33,17)
			var length:=rng.randf_range(19,62)
			c.ball(p-Vector3.UP*(length*0.37),Vector3(9,length,10),hue,Vector3.ZERO,10,7)
			if j%2:c.ball(p+Vector3(-1,-length*1.39,4),Vector3.ONE*6,Color("ffcf4b"),Vector3.ZERO,8,5)
		if i!=1:_bloom(c,tip+Vector3(12,1,48),15,ink[0])

func _station(c:Clay)->void:
	var night:=Color("2e365a")
	var brass:=ink[6]
	var wall:=Color("6d849e")
	c.gloss=.25
	c.box(Vector3(0,77,0),Vector3(88,190,79),9.2,wall)
	c.cylinder(Vector3(0,172,0),43,58,51,night,Vector3.ZERO,3.8,12)
	c.cylinder(Vector3(0,227,0),6,44,55,brass,Vector3.ZERO,3.8,12)
	c.ball(Vector3(0,257,0),Vector3.ONE*11,ink[7])
	for s in [-1,1]:
		var p:=Vector3(s*39,78,23)
		c.cylinder(p,10,10,171,night,Vector3.ZERO,2.1,10)
		c.cylinder(p+Vector3.UP*4,11,11,19,brass,Vector3.ZERO,1.3,10)
	c.cylinder(Vector3(0,142,30),59,59,39,night,FRONT,5,21)
	c.cylinder(Vector3(0,142,49),53,53,15,brass,FRONT,5,24)
	c.cylinder(Vector3(0,142,56),46,46,8,Color("fff1cc"),FRONT,2.7,24)
	for j in 12:
		var a:=TAU*j/12
		c.box(Vector3(sin(a)*37,142+cos(a)*37,61),Vector3(4,8,3),1.2,night,Vector3(0,0,-a),1)
	c.box(Vector3(-7,151,64),Vector3(6,23,4),1.2,night,Vector3(0,0,0.65))
	c.box(Vector3(15,148,65),Vector3(32,6,5),1.2,night,Vector3(0,0,0.34))
	c.ball(Vector3(0,143,69),Vector3.ONE*6,ink[2])
	for i in 3:
		c.box(Vector3((i-1)*15,54,41),Vector3(9,43,6),2.3,ink[7])

func _cinder(c:Clay,id:int)->void:
	c.gloss=.12
	for j in 4:
		var x:=(j-1.5)*12
		var h:=rng.randf_range(14,32)
		var rot:=Vector3(0,j*0.49,-0.011*x)
		c.cylinder(Vector3(x,h*.32,-3),9,12,h,ink[5],rot,1.1,6)
		if j%2==id%2:
			c.emit=0.66
			c.cylinder(Vector3(x+1,h*.83,0),3,8,4,ink[7],rot,.87,6)
			c.emit=0

func _crater(c:Clay,id:int)->void:
	c.gloss=.09
	for j in 5:
		var x:=(j-2.0)*27.0
		var height:=(201 if id==0 else 156)-absf(x)*2.1+rng.randf_range(-24,17)
		var p:=Vector3(x,height*0.5,-11*cos(j))
		var turn:=Vector3(0,j*.63,-x*.004)
		var top:=p+Basis.from_euler(turn)*Vector3.UP*height*.5
		var shade:=ink[5].lerp(ink[3],rng.randf_range(.13,.74))
		c.cylinder(p,21,35,height,shade,turn,2.1,7)
		c.cylinder(top,21,24,16,ink[4],turn,1.6,7)
		c.cylinder(top+Vector3.UP*8,17,17,5,ink[7],turn,1,7)
		if j%2==1:
			c.emit=.43
			c.ball(top+Vector3.UP*12,Vector3(16,6,17),ink[6],turn,10,6)
			c.emit=0
			for i in 2:
				c.ball(top+Vector3(i*15-9,46+i*34,3),Vector3.ONE*(6+5*i),shade,Vector3.ZERO,7,5,.65)

func _lantern(c:Clay,id:int)->void:
	c.gloss=.24
	var color:Color=[ink[6],ink[7],Color("ffc86d")][id]
	for j in (2 if id else 1):
		var h:=rng.randf_range(34,57)-j*20
		c.cylinder(Vector3(21*j,h/2,1),2.1,4.2,h,ink[4],Vector3.ZERO,.72,8)
		c.cylinder(Vector3(21*j,h,1),12,6,10,ink[2],Vector3.ZERO,1,12)
		c.emit=.74
		c.ball(Vector3(21*j,h+8,1),Vector3.ONE*9,color,Vector3.ZERO,9,7)
		c.emit=0
		c.cylinder(Vector3(21*j,h+17,1),1.2,8,7,ink[1],Vector3.ZERO,1,12)

func _orrery(c:Clay,id:int)->void:
	c.gloss=.25
	var dark:=Color("473b9c")
	var gold:=Color("edbf62")
	var silver:=Color("d4bdff")
	var top:=Vector3(0,154+19*id,0)
	c.cylinder(Vector3(0,31,0),31,56,89,dark,Vector3.ZERO,4,10)
	c.cylinder(Vector3(0,59,0),33,39,13,gold,Vector3.ZERO,3,10)
	c.cylinder(Vector3(0,95,0),16,29,69,silver,Vector3.ZERO,3,10)
	c.ball(top,Vector3.ONE*36,Color("8b4bbb") if id else Color("1cb7ce"),Vector3.ZERO,18,11)
	for j in 3:
		var path:=PackedVector3Array()
		var rr:=PackedVector2Array()
		var turn:=Basis.from_euler(Vector3(1+j*.29,0.31*j,.71-j*1.1))
		for k in 27:
			var a:=TAU*k/26
			var p:=top+turn*Vector3(cos(a),0,sin(a))*(51+j*17)
			path.append(p)
			rr.append(Vector2.ONE*(3.53+j*.78))
			if k==2+j*9:c.ball(p,Vector3.ONE*13,ink[7] if j%2 else ink[6],Vector3.ZERO,10,7)
		c.stroke(path,rr,gold if j%2 else silver,turn*Vector3.UP,7)
