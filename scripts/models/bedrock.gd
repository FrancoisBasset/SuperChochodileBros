extends RefCounted

## Each bank is 240 units across. The thinner floating units are 176.
## Ground colours darken quickly below the playable band.
const ACROSS:=Vector3(PI*0.5,0,0)
const SPARK:=Vector3(0,0,PI*0.25)
var w:int
var ink:Array[Color]
var rng:RandomNumberGenerator
func _init(world:int,paints:Array[Color],random:RandomNumberGenerator)->void:
	w=world
	ink=paints
	rng=random

func shelf(c:Clay,id:int)->bool:
	match w:
		1:_jungle(c,id)
		2:_desert(c,id)
		3:_crystals(c,id)
		4:_reef(c,id)
		5:_glacier(c,id)
		6:_tower(c,id)
		7:_machinery(c,id)
		8:_caldera(c,id)
		9:_vault(c,id)
		_:
			return false
	return true

func rim(c:Clay,id:int,short:=false)->void:
	var width:=176.0 if short else 240.0
	match w:
		1:_creepers(c,id,short)
		2:_gold_leaf(c,id,width)
		3:_prisms(c,id,width)
		4:_foam(c,id,width)
		5:_ice(c,id,width)
		6:_cushion(c,id,width)
		7:_hazard(c,id,width)
		8:_scoria(c,id,width)
		9:_orbit(c,id,width)
	if short:return
	if w==0:
		for i in 7:
			var p:=Vector3(15+i*33+rng.randi_range(-4,4),-22-rng.randf_range(3,14),48)
			var l:=rng.randf_range(10,22)
			c.ball(p,Vector3(l+4,l,7),ink[2].lerp(ink[1],0.45),Vector3.ZERO,10,6)
		var x:=rng.randf_range(32,208)
		if w<2 or w==4:
			for i in 5:
				var p:=Vector3(x+sin(i*2.7)*12,-40-rng.randf_range(0,29),45)
				c.ball(p,Vector3(7,14,4),ink[1].lerp(ink[2],rng.randf()),Vector3(rng.randf()*0.22,0,sin(i*2.7)*0.81),8,6)

func plinth(c:Clay,id:int)->bool:
	match w:
		1:
			c.box(Vector3(88,-27,-3),Vector3(166,49,121),18,Color("82453c"))
			for j in 6:
				c.cylinder(Vector3(18+28*j,-35,7),14.9,14.3,88,Color("c97142"),ACROSS,3,11)
				c.cylinder(Vector3(18+28*j,-35,50),9,9,6,Color("f8ae68"),ACROSS,1.3,10)
		2:
			c.box(Vector3(88,-32,-11),Vector3(159,47,114),9,ink[3])
			c.box(Vector3(88,-45,-6),Vector3(131,39,93),7.4,ink[4].lerp(ink[3],0.48))
			c.box(Vector3(88,-58,9),Vector3(104,17,51),6.2,ink[4])
			c.box(Vector3(88,-61,32),Vector3(72,7,9),2.5,ink[6])
		3:
			c.box(Vector3(88,-29,-6),Vector3(164,38,124),14,ink[5])
		4:
			c.ball(Vector3(88,-28,3),Vector3(84,26,54),ink[5],Vector3.ZERO,15,9,0.64)
			c.ball(Vector3(88,-30,18),Vector3(74,27,42),ink[3],Vector3.ZERO,15,9,0.72)
		5:
			c.box(Vector3(88,-27,-3),Vector3(163,39,111),13,ink[4])
			c.box(Vector3(88,-34,-10),Vector3(141,35,94),9.2,ink[3])
		6:
			c.gloss=.122
			for i in 4:
				var p:=Vector3(25+42*i,-34,3)
				var h:=21+rng.randf_range(2,9)
				c.ball(p,Vector3(30,h,44),ink[2].lerp(ink[1],rng.randf()),Vector3.ZERO,13,7)
		7:
			c.box(Vector3(88,-32,-5),Vector3(168,38,116),12,ink[5])
			c.box(Vector3(88,-49,-8),Vector3(111,16,96),7,ink[4])
			for j in 3:
				c.box(Vector3(88+(j-1)*25,-46,49),Vector3(11,7,11),3,ink[7])
		8:
			c.box(Vector3(88,-27,-12),Vector3(168,36,99),11,ink[5])
			for j in 5:
				var p:=Vector3(24+32*j,-43,12)
				c.cylinder(p,25,11,rng.randf_range(29,53),ink[5].lerp(ink[3],rng.randf()),Vector3(0,j*0.49,0.07*(j-2)),1.7,6)
		9:
			for j in 3:
				c.box(Vector3(88,-28-12*j,-6),Vector3(169-j*29,23,135-22*j),10,ink[5].lerp(ink[4],0.26*j))
			c.cylinder(Vector3(88,-64,0),25,19,10,Color("3acdff"),Vector3.ZERO,2,15)
		_:
			return false
	return true

func _jungle(c:Clay,id:int)->void:
	var bark:=ink[3].lerp(ink[4],0.46)
	for j in 5:
		var s:=1 if j%2==0 else -1
		var base:=Vector3(29+45*j,-421,4)
		var lean:=Vector3(s*11 if j in [1,2,3] else 0,0,0)
		var r:=float(rng.randi_range(27,39)) if j in [1,2,3] else 30.0
		c.gloss=.031
		var spine:=PackedVector3Array([base,base+Vector3.UP*205+lean,base+Vector3.UP*314-lean,base+Vector3.UP*401])
		c.stroke(spine,[Vector2(r,25),Vector2(r,26),Vector2(r-4,31),Vector2(r,33)],bark.lerp(ink[4],rng.randf()),Vector3.RIGHT,11,[0.95,0.68,0.33,0.04])
		if j%2==id%2:
			var line:=PackedVector3Array()
			for i in 4:line.append(spine[i]+Vector3(5*i-11,0,24))
			c.stroke(line,[Vector2(0,0),Vector2(7,6),Vector2(9,8),Vector2(16,12)],ink[6].darkened(0.18),Vector3.RIGHT,8,[0.97,0.66,0.31,0.10])
		if j==(id*2+1)%5:
			var knot:=Vector3(base.x+1,-115,36)
			for k in 3:
				c.ball(knot+Vector3(0,0,k*2),Vector3(24-k*7,33-k*10,8-k*1.1),ink[5] if k%2==0 else ink[6].darkened(0.38),Vector3(0,0,-0.23),11,7)

func _creepers(c:Clay,id:int,short:bool)->void:
	c.gloss=0.11
	for j in (2 if short else 3):
		var origin:=Vector3(19+rng.randf_range(0,25)+67*j,-23,54)
		var length:=rng.randf_range(28,66) if short else rng.randf_range(49,141)
		var path:=PackedVector3Array()
		for k in 7:
			var p:=origin+Vector3(sin(k*1.21+j+id)*11,-length*k/6,cos(k*0.9)*4)
			path.append(p)
			if k==6:continue
			var side:=1 if (k+j)%2 else -1
			var hue:=ink[1].lerp(ink[2],rng.randf())
			if (k+j+id)%4==2:hue=hue.lerp(ink[0],0.42)
			var r:=rng.randf_range(7.0,12.4)*(1.04-k*0.069)
			var base:=p+Vector3(side*r,-11,3)
			c.ball(base,Vector3(r,r*1.52,4.0),hue,Vector3(0,0,side*0.77),8,5)
		c.stroke(path,[Vector2.ONE*5,Vector2.ONE*4,Vector2.ONE*4,Vector2.ONE*3,Vector2.ONE*2.7,Vector2.ONE*2.5,Vector2.ZERO],Color("0a7650"),Vector3.RIGHT,6)
		if j==id and not short:
			var center:=path[3]+Vector3.BACK*14
			for i in 5:
				var a:=TAU*i/5
				c.ball(center+Vector3(sin(a)*9,cos(a)*9,0),Vector3(6,9,4),Color("ff6872"),Vector3(0,0,-a),7,5)
			c.ball(center+Vector3.BACK*5,Vector3.ONE*6,Color("ffdf56"),Vector3.ZERO,8,6)

func _desert(c:Clay,id:int)->void:
	var turquoise:=Color("208387")
	for j in 6:
		var y:=-55.0-68*j
		var count:=2 if j%2==id%2 else 3
		var width:=240.0/count
		for i in count:
			var p:=Vector3((i+0.5)*width,y,-12)
			var color:=ink[3].lerp(ink[4],rng.randf_range(0.11,0.42)+j*0.13)
			c.shade=j*0.119
			c.box(p,Vector3(width-1,67,109),7.3,color)
			c.box(p+Vector3(0,20,54),Vector3(width-14,4,3),1.42,color.lightened(0.17),Vector3.ZERO,1)
			if j==1:
				var face:=p+Vector3.BACK*56.1
				var hue:=turquoise if (i+j+id)%2 else ink[4]
				var glyph:=(i+id)%3
				if glyph==0:
					c.cylinder(face,20,20,4,hue,ACROSS,1.25,15)
					c.cylinder(face+Vector3.BACK*2,13,13,5,ink[6],ACROSS,1.26,13)
					c.box(face+Vector3.BACK*4,Vector3(11,11,6),2,ink[4],SPARK,1)
				if glyph==1:
					c.box(face,Vector3(29,29,6),2,hue,SPARK,1)
					c.box(face+Vector3.BACK*2,Vector3(13,13,7),2,ink[6],SPARK,1)
				if glyph==2:
					for side in [-1,1]:
						c.box(face+Vector3(12*side,4,0),Vector3(32,8,5),1.8,hue,Vector3(0,0,side*0.56),1)
					c.box(face-Vector3.UP*11,Vector3(11,11,7),2,ink[6],SPARK,1)
				for s in [-1,1]:
					c.box(face+Vector3(s*(width*0.5-14),-3,0),Vector3(5,28,5),1.3,ink[4],Vector3.ZERO,1)
			elif j==0 or j==2:
				for k in 2:
					c.box(p+Vector3(9-26*k,6-k*14,54),Vector3(width*0.42,6,5),1.64,color.darkened(0.16),Vector3(0,0,-0.016),1)
	c.shade=0.0

func _gold_leaf(c:Clay,id:int,width:float)->void:
	var mid:=width*0.5
	c.gloss=0.19
	var span:=width if width>200 else width-21
	c.box(Vector3(mid,-36,47),Vector3(span+0.2,17,17),3.7,ink[4])
	c.box(Vector3(mid,-37,55),Vector3(span+0.1,10,7),2.4,Color("168892"))
	for j in 6:
		c.box(Vector3(mid+span*(j-2.5)/6,-37,60),Vector3(9,9,6),2,Color("ffdf64") if (id+j)%3 else ink[3],SPARK,1)
	for i in 3:
		var p:=Vector3(rng.randf_range(26,width-26),0.7,-45.0+25*i)
		c.ball(p,Vector3(24,0.62,4),ink[1].lerp(ink[2],rng.randf_range(0.06,0.28)),Vector3.ZERO,9,5)

func _crystals(c:Clay,id:int)->void:
	for j in 7:
		var p:=Vector3(28+j*31,-208,rng.randf_range(-6,11))
		var r:=26.0 if j in [0,6] else rng.randf_range(28,41)
		var turn:=Vector3(0,id*0.9+j*2.19,0.006)
		c.gloss=0.23
		c.shade=j*0.02
		var color:=ink[4].lerp(ink[5],rng.randf_range(0.1,0.71))
		c.cylinder(p,r,r*1.11,391,color,turn,0,5)
		c.gloss=0.48
		var start:=Vector3(p.x,-36,27)
		var h:=rng.randf_range(103,257)
		var lean:=Vector3(0,j*0.5,(j-3)*-0.032)
		var basis:=Basis.from_euler(lean)
		c.cylinder(start+basis*Vector3.DOWN*h*0.5,r*0.72,r*0.47,h,color.lerp(ink[3],j*0.085),lean,0,5)
		c.cylinder(start+basis*Vector3.DOWN*(h+25),r*0.47,0.1,51,ink[3].darkened(0.24),lean,0.1,5)

func _prisms(c:Clay,id:int,width:float)->void:
	c.gloss=0.31
	var count:=9 if width>200 else 7
	for i in count:
		var length:=rng.randf_range(21,62)*(1.0 if width>200 else 0.61)
		var x:=(i+0.5)*width/count
		var p:=Vector3(x,-28,43)
		var r:=13.0 if (i==0 or i==count-1) else rng.randf_range(13,18)
		var color:=ink[1].lerp(ink[3],rng.randf_range(0.19,0.59))
		if i==(id+2)%count:color=Color("f5acff")
		var tilt:=Vector3(0,i*1.24,(i-count*0.5)*-0.034)
		var reach:=Basis.from_euler(tilt)*Vector3.DOWN
		c.cylinder(p+reach*length*0.5,r,r*0.79,length,color,tilt,0,5)
		c.cylinder(p+reach*(length+10),r*0.79,0.1,21,color.lerp(ink[0],0.41),tilt,0,5)
	c.gloss=0.18

func _reef(c:Clay,id:int)->void:
	c.gloss=.14
	for j in 4:
		for i in 3:
			var p:=Vector3(44+75*i,-99-j*101,-2)
			var hue:=ink[3].lerp(ink[5],rng.randf_range(0,0.41)+j*0.18)
			c.shade=0.11+j*0.13
			c.ball(p,Vector3(47,rng.randf_range(57,78),39),hue,Vector3(0,0,rng.randf_range(-.29,.29)),10,7,.68)
			if j>2:continue
			for k in 5:
				var spot:=p+Vector3(rng.randf_range(-28,28),rng.randf_range(-26,38),33)
				var r:=rng.randf_range(5.5,12)
				c.ball(spot,Vector3(r,r*0.79,r*0.47),hue.lightened(.11),Vector3.ZERO,8,5)
				c.ball(spot+Vector3(0,0,r*0.25),Vector3(r*.61,r*.51,r*.33),hue.darkened(.41),Vector3.ZERO,8,5)
	c.shade=0.10
	var center:=Vector3(61+58*id,-106,42)
	for i in 5:
		var a:=TAU*i/5-0.34
		var m:=Vector3(sin(a),cos(a),0)
		var r:=Vector2.ONE*9
		c.stroke([center,center+m*15,center+m*29],[r,r*.68,Vector2.ZERO],Color("f17563"),Vector3.BACK,7)
		c.ball(center+m*14+Vector3.BACK*6,Vector3.ONE*2.7,Color("ffcf89"),Vector3.ZERO,7,5)
	c.ball(center,Vector3(12,12,8),Color("ef7956"),Vector3.ZERO,10,7)
	c.ball(center+Vector3.BACK*7,Vector3.ONE*3.1,Color("ffedac"),Vector3.ZERO,8,5)

func _foam(c:Clay,id:int,width:float)->void:
	c.gloss=0.18
	var n:=10 if width>200 else 7
	for i in n:
		var x:=(i+0.5)*width/n
		var r:=rng.randf_range(11,21)
		var p:=Vector3(x,-24-rng.randf()*9,54)
		var hue:=ink[1].lerp(ink[2],rng.randf_range(0,0.51))
		c.ball(p,Vector3(16,r,10),hue,Vector3.ZERO,10,7)
		if i%2==id%2:c.ball(p+Vector3(-3,-8,8),Vector3(5,6,3),ink[0].lerp(hue,0.37),Vector3.ZERO,8,5)
	for j in 2:
		var p:=Vector3(38+j*(width-76),-31,45)
		var size:=rng.randi_range(38,76) if width>200 else rng.randi_range(15,35)
		for a in [-0.27,0.37]:
			var end:=p+Vector3(a*size,-size,0)
			c.stroke([p,(end+p)*.5+Vector3(4,4,0),end],[Vector2(7,4),Vector2(6,5),Vector2.ZERO],ink[2],Vector3.RIGHT,7)
			c.ball(end+Vector3.UP*7,Vector3(6,12,6),Color("20bda5"),Vector3(0,0,a),8,5)

func _glacier(c:Clay,id:int)->void:
	c.gloss=0.16
	for j in 4:
		for i in 4:
			var x:=30+i*60
			var h:=rng.randf_range(108,158)
			var p:=Vector3(x,-99-j*109,-13)
			var hue:=ink[3].lerp(ink[4],rng.randf_range(.01,.47)+.14*j)
			c.shade=0.04+j*.14
			c.ball(p,Vector3(42,h*0.52,49),hue,Vector3(0,0,sin(j+i)*0.13),9,7,.44)
			if j>1 or (i+j+id)%2:continue
			for k in 2:
				c.box(p+Vector3((k-0.5)*17,-9+k*10,48),Vector3(7,22,6),1.72,ink[0].lerp(hue,0.63),Vector3(0,0,-0.41),1)

func _ice(c:Clay,id:int,width:float)->void:
	c.gloss=0.23
	var n:=9 if width>200 else 6
	for i in n:
		var x:=(i+0.5)*width/n
		var p:=Vector3(x,-25,54)
		var h:=rng.randf_range(11,22)
		c.ball(p,Vector3(19,h,13),ink[1].lerp(ink[0],rng.randf()),Vector3.ZERO,10,7)
		if (i+id)%4==0:continue
		var length:=rng.randf_range(28,85) if width>200 else rng.randf_range(20,54)
		var r:=rng.randf_range(7,13)
		var color:=Color("65d7ff").lerp(ink[1],rng.randf_range(0,0.72))
		c.cylinder(p-Vector3.UP*length/2,r,1.7,length,color,Vector3(0,rng.randf(),sin(x)*0.044),1.25,8)
		c.cylinder(p+Vector3(-2,-length*0.32,r*0.68),2.1,0.25,length*0.43,Color("f0ffff"),Vector3.ZERO,0,6)

func _tower(c:Clay,id:int)->void:
	c.gloss=.09
	for j in 5:
		for i in (3 if j%2==1 else 2):
			var x:=((i+0.5)*240)/(3 if j%2 else 2)
			var r:=54 if j%2 else 71
			var p:=Vector3(x,-97-82*j,-11)
			var color:=ink[1].lerp(ink[2],rng.randf_range(0.13,0.57)+0.13*j)
			c.shade=.07+j*.145
			c.ball(p,Vector3(r,rng.randf_range(54,73),58),color,Vector3(0,0,rng.randf_range(-.26,.26)),13,8,0.84)
			if (j+id+i)%2==1 and j<=1:
				c.ball(p+Vector3(18,-22,35),Vector3(31,32,28),color.lightened(.21),Vector3.ZERO,11,7)
	c.shade=0.06
	var p:=Vector3(74+47*id,-108,49)
	for side in [-1,1]:
		c.box(p,Vector3(19,43,9),4,ink[0],Vector3(0,0,side*0.72),1)
		c.ball(p+Vector3(27*side,13,0),Vector3(6,6,6),ink[0],Vector3.ZERO,8,5)
	c.ball(p,Vector3(10,11,7),Color("ffc485"),Vector3.ZERO,9,6)

func _cushion(c:Clay,id:int,width:float)->void:
	c.gloss=.11
	var count:=6 if width>200 else 4
	for j in count:
		var x:=(j+0.5)*width/count
		var p:=Vector3(x,-19,43)
		var r:=rng.randf_range(15,21)
		c.ball(p,Vector3(28,r,22),ink[1].lerp(ink[0],rng.randf_range(0.01,0.51)),Vector3.ZERO,11,7)
		if (j+id)%2==0:
			c.ball(p+Vector3(12,-15,-4),Vector3.ONE*15,ink[1],Vector3.ZERO,9,7)
	if width<200:
		c.gloss=.24
		var p:=Vector3(88,-37,41)
		for side in [-1,1]:
			for i in 3:
				c.ball(p+Vector3(side*(18+i*5),i*9,8),Vector3(17+i*3,5,7),ink[0],Vector3(0,0,side*(0.1+0.12*i)),9,6)
		c.box(p+Vector3(0,0,14),Vector3(23,23,11),4.4,Color("ffb52e"),SPARK)
		c.box(p+Vector3(0,0,20),Vector3(12,12,7),3.1,Color("fff884"),SPARK,1)

func _machinery(c:Clay,id:int)->void:
	var brass:=ink[6]
	var dark:=ink[5]
	c.gloss=.25
	c.box(Vector3(120,-228,17),Vector3(239,406,33),8,ink[4].lerp(dark,.34))
	for j in 4:
		var y:=-80-j*94
		c.shade=0.11+j*0.17
		var steel:=ink[3].lerp(ink[4],.44+j*.16)
		c.box(Vector3(120,y,36),Vector3(225,87,18),7,steel)
		c.box(Vector3(120,y,43),Vector3(203,67,13),5,ink[4].darkened(.13))
		var p:=Vector3(39,y,51)
		for s in 2:
			var loc:=p+Vector3(s*162,0,0)
			for k in [-1,1]:
				c.cylinder(loc+Vector3(0,k*19,0),5,5,7,ink[3],ACROSS,1.3,6)
		if j>1 or id==2:
			for k in 6:
				c.box(p+Vector3(21+24*k,0,0),Vector3(12,46,16),5.3,dark,Vector3(0,0,-0.38))
		else:
			var side:=1 if id==0 else -1
			var x:=120+51*side
			c.box(Vector3(x,y,52),Vector3(64,39,7),7,ink[4])
			for k in 3:
				var h:=12+9*posmod(k+j+id,3)
				var tint:=brass if k==2 else ink[7]
				c.box(Vector3(x+(k-1)*18,y-14+h*0.5,56),Vector3(12,h,6),2.3,tint,Vector3.ZERO,1)
			c.cylinder(Vector3(120-39*side,y,46),42,42,13,dark,ACROSS,3.8,20)
	c.shade=.04
	for s in 2:
		var x:=9+222*s
		c.cylinder(Vector3(x,-233,42),7,7,394,ink[4].lerp(brass,0.61),Vector3.ZERO,0,9)
		for j in 4:
			c.cylinder(Vector3(x,-71-j*91,42),9,9,13,ink[4],Vector3.ZERO,1.45,8)

func _hazard(c:Clay,id:int,width:float)->void:
	c.gloss=.31
	var span:=width if width>200 else width-21
	c.box(Vector3(width*.5,-35,50),Vector3(span,14,19),4,ink[4].darkened(.12))
	c.box(Vector3(width*.5,-34,57),Vector3(span-2,7,10),2,ink[6])
	var n:=7 if width>200 else 5
	for i in n:
		var x:=(i+0.5)*width/n
		c.box(Vector3(x,-19,59),Vector3(14,22,6),1.83,ink[5],Vector3(0,0,.49),1)
	for i in 2:
		c.cylinder(Vector3(16+i*(width-32),-34,60),6,6,8,ink[4],ACROSS,1.4,6)
		c.ball(Vector3(16+i*(width-32),-34,64),Vector3(3,3,2),ink[3] if id==0 else ink[7],Vector3.ZERO,7,5)

func _caldera(c:Clay,id:int)->void:
	var dark:=ink[5]
	c.gloss=.12
	c.box(Vector3(120,-201,2),Vector3(239,345,42),7,dark)
	for j in 5:
		c.shade=.19+j*.12
		var y:=-74-j*74
		for i in 4:
			var p:=Vector3(29+i*60,y+sin(i*4.31+j)*9,6)
			var q:=Vector3(0,i*1.225+id,rng.randf_range(-.19,.17))
			var hue:=ink[4].lerp(ink[3],rng.randf())
			if i%2:hue=hue.lerp(dark,.27)
			c.cylinder(p,rng.randf_range(31,43),38,91,hue,q,3.32,6)
	c.gloss=.04
	c.shade=.1
	for j in 2:
		var path:=PackedVector3Array()
		var rr:=PackedVector2Array()
		var edge:=PackedVector2Array()
		var shift:=0.0
		for i in 8:
			shift=clampf(shift+rng.randf_range(-28,28),-35,40)
			var p:=Vector3(52+j*128+shift,-26-39*i,48)
			path.append(p)
			rr.append(Vector2(6.7-i*.78,3))
			edge.append(Vector2(10.3-i*1.12,3.9))
		c.stroke(path,edge,Color("4b213d"),Vector3.RIGHT,7)
		c.emit=0.63
		var profile:=PackedFloat32Array([0.03,.06,.12,.17,.27,.39,.59,.78])
		for i in path.size():path[i].z+=4.5
		c.stroke(path,rr,Color("ff5524"),Vector3.RIGHT,7,profile)
		for i in path.size():
			rr[i].x*=.42
			path[i].z+=2.2
		c.stroke(path,rr,Color("ffb52d"),Vector3.RIGHT,6,profile)
		c.emit=0

func _scoria(c:Clay,id:int,width:float)->void:
	var n:=9 if width>200 else 6
	for j in n:
		var p:=Vector3((j+.5)*width/n,-34,48)
		var rot:=Vector3(.1,j*1.51,sin(j+id)*.19)
		var h:=rng.randf_range(24,41)
		c.cylinder(p,17,13,h,ink[4].lerp(ink[3],rng.randf()),rot,2,6)
		if j%2:c.ball(p+Vector3(4,4,12),Vector3(4,6,4),ink[6],rot,8,5)
	for j in 7:
		var p:=Vector3(rng.randf_range(11,width-11),.7,rng.randf_range(-66,26))
		c.ball(p,Vector3(rng.randf_range(4,14),.74,4),ink[1].lerp(ink[3],.29),Vector3.ZERO,7,4)

func _vault(c:Clay,id:int)->void:
	var navy:=Color("281452")
	c.gloss=.22
	c.box(Vector3(120,-224,-12),Vector3(240,407,112),7,navy.lerp(ink[4],.43))
	for j in 4:
		var p:=Vector3(120,-93-97*j,27)
		var hue:=ink[4].lerp(navy,.24+j*.14)
		c.shade=.05+j*.11
		c.box(p,Vector3(232,102,71),19,hue)
		for k in 6:
			var x:=(k-2.5)*36
			var start:=p+Vector3(x,23*sin((k+j+id)*2.59),36)
			var end:=p+Vector3(x+36,23*sin((k+j+id+1)*2.59),36)
			if k<5:
				var delta:=end-start
				var turn:=Vector3(0,0,atan2(delta.y,delta.x))
				c.box((start+end)*.5,Vector3(delta.length(),2.9,4),1.2,hue.lightened(.21),turn,1)
			var node_color:=ink[7] if (k+j)%4==1 else ink[6].lerp(hue,0.44)
			c.ball(start+Vector3.BACK,Vector3(6,6,4),node_color,Vector3.ZERO,9,6)
			if k==(id+j)%5:
				for s in 2:
					c.ball(start+Vector3.BACK*2,Vector3(4,14,6),node_color.lightened(.13),Vector3(0,0,PI*s*.5),9,6)

func _orbit(c:Clay,id:int,width:float)->void:
	var span:=width if width>200 else width-19
	c.gloss=.24
	var p:=Vector3(width*.5,-35,53)
	c.box(p,Vector3(span,19,17),6.8,ink[5])
	c.box(p+Vector3(0,-4,6),Vector3(span-3,6,8),2.6,ink[6])
	for j in 5:
		var center:=p+Vector3(span*(j-2)*.21,1,7)
		var size:=20 if j%2==0 else 13
		var tint:=ink[7] if (id+j)%2==0 else ink[6]
		c.box(center,Vector3(size,size,9),3.7,ink[4],SPARK)
		c.box(center+Vector3.BACK*6,Vector3(size*.67,size*.67,6),2.2,tint,SPARK,1)
	for j in 4:
		var q:=Vector3(rng.randf_range(21,width-21),1.2,-54+j*22)
		c.box(q,Vector3(16,1.5,16),.68,ink[0].lerp(ink[1],.43),Vector3(0,.78,0),1)
