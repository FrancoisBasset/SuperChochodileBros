extends RefCounted

## Shared articulated scenery. Axes sit on the origin of the movable part,
## which lets the renderer reuse the same mechanism on a gameplay pivot.
func mill()->ArrayMesh:
	var c:=Clay.new()
	var dark:=Color("794549")
	var milk:=Color("fff0c6")
	var red:=Color("e95035")
	var stone:=Color("e1a462")
	c.gloss=0.1
	c.cylinder(Vector3(0,120,0),58,87,262,milk,Vector3.ZERO,2,24)
	c.cylinder(Vector3(0,235,0),73,69,32,stone,Vector3.ZERO,3,24)
	c.cylinder(Vector3(0,219,0),77,75,11,dark,Vector3.ZERO,3,24)
	c.cylinder(Vector3(0,262,0),83,82,16,dark,Vector3.ZERO,4,24)
	c.cylinder(Vector3(0,297,0),25,84,66,red,Vector3.ZERO,4,24)
	c.cylinder(Vector3(0,333,0),6,34,32,Color("d03c2e"),Vector3.ZERO,4,24)
	c.ball(Vector3(0,353,0),Vector3.ONE*11,Color("ffb821"))
	for j in 9:
		var a:=j*TAU/9
		c.frame=Transform3D(Basis(Vector3.UP,a),Vector3.ZERO)
		var lower:=91 if j%2 else 148
		var forward:=74 if j%2 else 69
		c.box(Vector3(0,lower,forward),Vector3(26,39,7),3.12,dark,Vector3(-0.109,0,0))
		c.ball(Vector3(0,lower+18,forward-2),Vector3(13.13,13.13,3.8),dark)
		c.box(Vector3(0,lower,forward+3),Vector3(18,30,4),1.6,Color("5ebed4"),Vector3(-0.109,0,0))
		c.box(Vector3(0,lower,forward+6.84),Vector3(3.21,29,2.4),1.17,milk,Vector3(-0.109,0,0))
		c.box(Vector3(0,lower-17,forward+9),Vector3(33,6,11),2.7,red,Vector3(-0.08,0,0))
		c.box(Vector3(-12,196,63),Vector3(16,7,5),2,stone)
		c.box(Vector3(13,42,81),Vector3(16,7,5),2,stone)
	c.frame=Transform3D.IDENTITY
	c.box(Vector3(0,28,84),Vector3(47,65,11),5,dark)
	c.ball(Vector3(0,59,80),Vector3(24,22,10),dark)
	c.box(Vector3(0,26,91),Vector3(37,60,8),3.8,red)
	c.ball(Vector3(-12,31,96),Vector3.ONE*4,Color("ffe76c"))
	c.cylinder(Vector3(0,232,69),22,22,66,dark,Vector3(PI/2,0,0))
	return c.bake()

func sails()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.098
	for i in 4:
		c.frame=Transform3D(Basis(Vector3.BACK,PI/2*i),Vector3.ZERO)
		c.box(Vector3(0,85,0),Vector3(12,178,11),4,Color("854849"))
		for j in 5:
			var width:=20+j*4
			var y:=58+j*25
			var tone:=Color("fff0c2") if j!=3 else Color("fc6036")
			c.box(Vector3(-width/2,y,0),Vector3(width,26,6),2.5,tone,Vector3(0.18,-0.05,0.125))
			c.box(Vector3(-width/2,y+12,4),Vector3(width+6,4,4.2),1.3,Color("c67839"))
		c.box(Vector3(-29,109,0),Vector3(5,127,7),2.24,Color("b56e32"),Vector3(0,0,0.16))
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3.ZERO,25,26,14,Color("793733"),Vector3(PI/2,0,0),4,18)
	c.cylinder(Vector3(0,0,8),21,21,6,Color("ffc429"),Vector3(PI/2,0,0),2.2,18)
	c.ball(Vector3(0,0,11),Vector3(13,13,9),Color("eb4333"))
	return c.bake()

func fences()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.07
	for i in 5:
		c.box(Vector3(i*31,19,0),Vector3(19,54,10),4,Color("ffefd0"),Vector3(0,0,sin(i)*0.17),1)
		c.ball(Vector3(i*31,45,0),Vector3(9.25,8,5.01),Color("ffefd0"),Vector3.ZERO,10,7)
	for y in [13,34]:
		c.box(Vector3(62,y,6),Vector3(158,10,7),3,Color("f4d0a4"),Vector3.ZERO,1)
		for j in 5:c.ball(Vector3(j*31,y,9.3),Vector3(2.2,2.1,1.3),Color("9b6141"),Vector3.ZERO,7,4)
	return c.bake()

func balloon()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.135
	c.ball(Vector3(0,124,0),Vector3(68,79,68),Color("fff5d5"),Vector3.ZERO,28,19)
	for j in 6:
		c.frame=Transform3D(Basis(Vector3.UP,j*TAU/6),Vector3.ZERO)
		c.ball(Vector3(0,126,37),Vector3(26,77,34),Color("ff5436"),Vector3.ZERO,16,13)
		c.cylinder(Vector3(0,37,19),1.75,1.46,59,Color("914053"),Vector3(0.16,0,0),0,7)
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3(0,15,0),19,15,26,Color("c1763b"),Vector3.ZERO,1.7)
	c.cylinder(Vector3(0,26,0),21,21,7,Color("ffbf30"),Vector3.ZERO,1.8)
	c.cylinder(Vector3(0,59,0),31,24,13,Color("ffac19"),Vector3.ZERO,2.4)
	c.ball(Vector3(0,205,0),Vector3(13,7,12),Color("ffbd2c"))
	return c.bake()

func cog()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.274
	var brass:=Color("fcd563")
	var metal:=Color("5a546f")
	for j in 12:
		c.frame=Transform3D(Basis(Vector3.BACK,j*TAU/12),Vector3.ZERO)
		c.box(Vector3(0,72,0),Vector3(21,27,21),3.96,metal,Vector3.ZERO,1)
		c.box(Vector3(0,72,9),Vector3(16,21,7),2.61,brass,Vector3.ZERO,1)
		c.box(Vector3(0,57,0),Vector3(40,13,19),3.2,brass,Vector3.ZERO,1)
		if j%2==0:c.box(Vector3(0,33,0),Vector3(12,58,14),4.36,metal)
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3.ZERO,23,23,24,metal,Vector3(PI/2,0,0),2)
	c.cylinder(Vector3(0,0,13),17,17,6,brass,Vector3(PI/2,0,0),2,8)
	c.ball(Vector3(0,0,17),Vector3(8,8,5),Color("8affff"))
	return c.bake()


func hill()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.035
	c.ball(Vector3(0,-153,0),Vector3(397,283,117),Color("8bcc3a"),Vector3.ZERO,28,18)
	for s in [-1,1]:
		c.ball(Vector3(234*s,-123,0),Vector3(271,186,128),Color("55be4b"),Vector3.ZERO,24,16)
		c.ball(Vector3(162*s,17,0),Vector3(51,145,54),Color("409450"),Vector3(0,0,-0.05*s),13,10)
	for j in 17:
		var x:=(j-8)*18
		c.ball(Vector3(x,92-(x*x)/500,52),Vector3(18,34+12*cos(j*2.6),16),Color("a0dc3b") if j%2 else Color("8bdd47"),Vector3.ZERO,9,7)
	return c.bake()

func coin()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.43
	var front:=Vector3(PI*0.5,0,0)
	c.cylinder(Vector3.ZERO,17.4,17.4,7.9,Color("d87010"),front,1.34,26)
	c.gloss=0.5
	c.emit=0.21
	for s in [-1,1]:
		c.frame=Transform3D(Basis(Vector3.UP,PI if s==-1 else 0),Vector3.ZERO)
		c.cylinder(Vector3(0,0,2.4),16.7,16.7,4.1,Color("ffd33a"),front,1.6,26)
		c.cylinder(Vector3(0,0,4.3),13.3,13.3,1.1,Color("b6510d"),front,0.42,24)
		c.cylinder(Vector3(0,0,4.8),12.1,12.1,1.2,Color("ffb519"),front,0.53,24)
		c.box(Vector3(0,0,5.5),Vector3(10,13,1.81),0.86,Color("fff28f"),Vector3(0,0,0.65),1)
		c.box(Vector3(0,0,6.1),Vector3(6,7,1.83),0.89,Color("eb9117"),Vector3(0,0,0.65),1)
	return c.bake()

func shard()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.72
	c.emit=0.25
	c.cylinder(Vector3.ZERO,14,12,16,Color("29deff"),Vector3.ZERO,0.64,6)
	c.cylinder(Vector3(0,14.4,0),1.2,14,13.6,Color("a0ffff"),Vector3.ZERO,0.53,6)
	c.cylinder(Vector3(0,-14,0),12.1,0.8,13.83,Color("0094f9"),Vector3.ZERO,0.13,6)
	for i in 6:
		c.frame=Transform3D(Basis(Vector3.UP,TAU*i/6),Vector3.ZERO)
		c.box(Vector3(0,0,12.41),Vector3(2.14,15,2.21),1.04,Color("c9ffff"),Vector3(0.081,0,0.041),1)
	return c.bake()

func deck(index:int)->ArrayMesh:
	# Cyan for travel, lilac for phase switching, brass for conveyor,
	# vermilion for a spring, green for a timed connection.
	var bright:Color=[Color("39f6e5"),Color("e99aff"),Color("fec849"),Color("ff6755"),Color("bfff4a"),Color("ffe07a")][index]
	var dark:Color=[Color("1485ad"),Color("8b55e3"),Color("ac5628"),Color("bc2441"),Color("1a9c7d"),Color("eb8831")][index]
	var metal:=Color("38355c")
	var c:=Clay.new()
	c.gloss=0.22
	c.box(Vector3(0,-23,0),Vector3(170,36,101),13,metal)
	c.box(Vector3(0,-13,0),Vector3(175,26,103),11,dark)
	c.box(Vector3(0,-8,0),Vector3(176,16,105),7.6,bright)
	c.box(Vector3(0,-38,0),Vector3(135,12,72),5.6,dark)
	c.box(Vector3(0,-3,0),Vector3(143,7,81),3,Color("fff0b4") if index in [2,3,5] else Color("def9ff"))
	if index==3:
		for i in 3:
			c.box(Vector3(0,-48-i*14,0),Vector3(101,9,47),4,Color("ffca2a"),Vector3(0,0,0.104 if i%2 else -0.104))
		c.box(Vector3(0,-87,0),Vector3(134,22,82),10,metal)
		c.box(Vector3(0,-87,42),Vector3(88,11,5),2,bright)
	for s in [-1,1]:
		c.box(Vector3(s*69,-20,47),Vector3(27,30,19),8.6,metal)
		c.cylinder(Vector3(s*69,-20,57),10,10,6,Color("f6f7f8"),Vector3(PI/2,0,0),2,8)
		c.ball(Vector3(s*69,-20,60),Vector3(5,5,3.8),dark,Vector3.ZERO,10,6)
	for i in 9:
		c.box(Vector3((i-4)*15,0,-2),Vector3(6,2,68),0.91,bright if index!=2 else metal,Vector3.ZERO,1)
	if index==5:
		c.box(Vector3(0,-24,52),Vector3(75,21,6),2.85,Color("ad6031"))
		c.box(Vector3(0,-24,54),Vector3(12,12,7),2.1,bright,Vector3(0,0,PI*0.25))
	return c.bake()

func plank()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.08
	for i in 7:
		var x:=(i-3)*24.0
		c.cylinder(Vector3(x,-13,0),12.6,12.6,109,Color("cb6d2d"),Vector3(PI/2,0,0),2,11)
		c.cylinder(Vector3(x,-13,53),9.2,9.2,5,Color("ffc352"),Vector3(PI/2,0,0),1.71,10)
		c.cylinder(Vector3(x,-13,56),4.1,4.1,2,Color("d88133"),Vector3(PI/2,0,0),0.8,8)
	c.box(Vector3(0,-23,0),Vector3(177,26,94),9.23,Color("874245"))
	for s in [-1,1]:
		c.box(Vector3(53*s,-13,0),Vector3(26,35,102),12,Color("ffdc6b"))
		c.box(Vector3(53*s,-13,0),Vector3(10,36,105),4.51,Color("c05528"))
	return c.bake()

func block(id:int)->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.056 if id in [0,3] else 0.39
	var dark:Color=[Color("884133"),Color("1670b4"),Color("2372c5"),Color("4e3e5b"),Color("ba5932")][id]
	var tone:Color=[Color("e57931"),Color("4bcafb"),Color("86e6fc"),Color("9389aa"),Color("ffb822")][id]
	var pale:Color=[Color("ffbf55"),Color("c0f6ff"),Color("d6faff"),Color("d7c5d3"),Color("fff2a1")][id]
	c.box(Vector3(0,-32,0),Vector3(63.9,64,69),6.4,dark)
	c.box(Vector3(0,-32,30),Vector3(60,60,11),5.33,tone)
	if id==0:
		for i in 4:
			c.box(Vector3((i-1.5)*12,-32,34),Vector3(11,48,3),1.45,tone.lightened(i*0.055),Vector3.ZERO,1)
		for j in [-1,1]:
			c.box(Vector3(25.1*j,-32,35),Vector3(8,59,9),2.74,pale)
			c.box(Vector3(0,-32+25.1*j,35),Vector3(56,8,9),2.74,pale)
			c.box(Vector3(0,-32,35.6),Vector3(7,61,8),2.43,pale,Vector3(0,0,j*0.78))
			for k in [-1,1]:c.ball(Vector3(25*j,-32+k*25,40),Vector3(3.2,3.2,2.08),dark,Vector3.ZERO,8,5)
	elif id==3:
		for i in 4:c.box(Vector3((i%2-0.5)*27,(i/2-0.5)*27-32,34),Vector3(26.6,26.6,12),4.49,tone.lerp(pale,0.21))
	elif id==4:
		c.box(Vector3(0,-32,39),Vector3(36,36,12),5,dark,Vector3(0,0,PI/4))
		c.box(Vector3(0,-32,42),Vector3(25,25,11),5,pale,Vector3(0,0,PI/4))
		c.ball(Vector3(0,-32,47),Vector3(6,6,3),tone)
	else:
		c.box(Vector3(0,-32,31),Vector3(46,45,11),5.39,pale)
		c.box(Vector3(0,-32,35),Vector3(43,42,10),4.8,tone)
		if id==2:
			for i in 3:c.box(Vector3(0,-32,39.6),Vector3(4,38,5),1.8,pale,Vector3(0,0,PI*i/3))
		else:
			c.box(Vector3(-6,-32,40),Vector3(5,34,4),1.64,pale,Vector3(0,0,-0.52))
			c.box(Vector3(6,-32,40),Vector3(3,27,4),1.41,pale,Vector3(0,0,-0.52))
	return c.bake()


func spoke()->ArrayMesh:
	var c:=Clay.new()
	var z:=Vector3(PI*0.5,0,0)
	var timber:=Color("8e4642")
	var copper:=Color("f79f39")
	c.box(Vector3(61,0,0),Vector3(125,17,14),6,timber)
	c.box(Vector3(61,0,7),Vector3(123,9,7),3,copper)
	for j in 4:
		c.box(Vector3(35+j*22,-19,-2),Vector3(23,35+j*2,8),3,Color("ffdb88") if j!=2 else Color("fe6441"),Vector3.ZERO,1)
		c.box(Vector3(26+j*22,-21,2),Vector3(5,32+j*2,5),2,Color("c86937"),Vector3.ZERO,1)
	c.cylinder(Vector3(120,0,1),17,17,26,timber,z,3)
	c.cylinder(Vector3(120,0,14),11,11,7,copper,z,2)
	c.cylinder(Vector3(120,0,18),6,6,6,Color("ffe974"),z,2)
	return c.bake()

func axle()->ArrayMesh:
	var c:=Clay.new()
	var front:=Vector3(PI*0.5,0,0)
	c.gloss=0.28
	c.cylinder(Vector3(0,0,0),37,38,33,Color("622c42"),front,4,22)
	c.cylinder(Vector3(0,0,18),33,33,16,Color("ffb735"),front,5,22)
	c.cylinder(Vector3(0,0,23),26,26,17,Color("e04024"),front,3,18)
	c.cylinder(Vector3(0,0,31),18,18,14,Color("ffdd43"),front,5,8)
	c.box(Vector3(0,0,38),Vector3(12,12,5),2,Color("fff9bd"),Vector3(0,0,PI*0.25))
	return c.bake()

func amber()->ArrayMesh:
	var c:=Clay.new()
	c.emit=0.19
	c.gloss=0.4
	c.box(Vector3(0,-32,0),Vector3(64,64,76),7,Color("bb4829"))
	c.box(Vector3(0,-32,1),Vector3(61,62,81),6.34,Color("ff6d13"))
	c.box(Vector3(0,-32,37),Vector3(56,57,15),6.7,Color("ffba17"),Vector3(0,0,0.07))
	for i in 4:
		var s:=2*(i%2)-1
		var point:=Vector3(s*20,-32+(i/2-0.5)*39,43)
		c.box(point,Vector3(3.21,17,6),1.31,Color("fff5bf"),Vector3(0,0,0.41+s*0.94))
	for i in 2:
		c.box(Vector3(0,-32,45+i),Vector3(29-i*9,29-i*9,5+i),2.44,Color("fa560d") if not i else Color("ffed6a"),Vector3(0,0,0.785))
	c.ball(Vector3(0,-32,48),Vector3(5,5,3),Color("fffed4"))
	return c.bake()

func wall()->ArrayMesh:
	var c:=Clay.new()
	c.box(Vector3(0,-64,0),Vector3(72,128,121),6.22,Color("3c385f"))
	c.box(Vector3(0,-64,12),Vector3(75,123,104),6.42,Color("1680ab"))
	for s in [-1,1]:
		c.box(Vector3(s*32,-64,20),Vector3(11,128,110),5.41,Color("67e7d6"))
		for i in 6:
			c.box(Vector3(s*34,-12-21*i,45),Vector3(13.3,9,68),3,Color("e9ffe8"),Vector3.ZERO,1)
		for y in [-49,-73]:
			c.box(Vector3(s*8.4,y,65),Vector3(6,25,7),2.55,Color("fff9df"),Vector3(0,0,s*0.94))
	return c.bake()

func ring()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.47
	c.emit=0.53
	for i in 24:
		var a:=i*TAU/24
		var p:=Vector3(sin(a),cos(a),0)
		var rot:=Vector3(0,0,-a)
		c.box(p*42,Vector3(15,9,8),3,Color("0ab6ec"),rot,1)
		c.box(p*42+Vector3.BACK*5,Vector3(14,4.4,4.92),1.47,Color("bcfdea"),rot,1)
		if i%6==0:
			c.box(p*43+Vector3.BACK*8,Vector3(14,14,9),3.7,Color("43429d"),Vector3(0,0,0.79),1)
			c.box(p*43+Vector3.BACK*11,Vector3(10,10,9),3.7,Color("fff944"),Vector3(0,0,0.79),1)
	return c.bake()


func roller()->ArrayMesh:
	var c:=Clay.new()
	var dark:=Color("512c46")
	var ochre:=Color("af5b3c")
	var gold:=Color("ffb735")
	c.gloss=0.055
	c.ball(Vector3.ZERO,Vector3(84,84,66),dark,Vector3.ZERO,32,14)
	for i in 12:
		var a:=TAU*i/12.0
		c.frame=Transform3D(Basis(Vector3.BACK,a),Vector3.ZERO)
		c.box(Vector3(0,70,0),Vector3(36,31,86),8,ochre if i%2 else Color("cc734d"))
		c.box(Vector3(0,51,43),Vector3(22,25,18),4,Color("753d3b"))
		c.box(Vector3(0,67,46),Vector3(15,9,10),4,gold)
		if i%2==1:c.cylinder(Vector3(0,86,0),1.8,14,23,Color("fce8b3"),Vector3.ZERO,0.2,8)
	c.frame=Transform3D.IDENTITY
	c.gloss=0.38
	var front:=Vector3(PI*0.5,0,0)
	c.cylinder(Vector3(0,0,54),56,55,18,dark,front,3,32)
	c.cylinder(Vector3(0,0,62),51,52,10,gold,front,3,32)
	c.cylinder(Vector3(0,0,68),44,44,9,dark,front,3,32)
	c.cylinder(Vector3(0,0,71),37,37,8,Color("af3930"),front,3,32)
	c.ball(Vector3(0,0,75),Vector3(28,28,12),Color("ff5f20"))
	c.emit=0.7
	c.box(Vector3(0,0,87),Vector3(23,23,6),3.0,Color("fff794"),Vector3(0,0,PI*0.25))
	return c.bake()

func icicle()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.58
	c.emit=0.13
	c.cylinder(Vector3(0,-51,0),22,0.74,97,Color("53cbfa"),Vector3.ZERO,0.57,6)
	c.cylinder(Vector3(0,-9,0),16,21,19,Color("e4ffff"),Vector3.ZERO,1.26,6)
	c.ball(Vector3(0,-5,0),Vector3(24,7,23),Color("fffcef"))
	c.cylinder(Vector3(-6,-46,7),11,1,86,Color("bbf9ff"),Vector3(0.074,0,-0.05),0.61,5)
	for i in [-1,1]:
		c.ball(Vector3(i*16,-12,6),Vector3(6,14,9),Color("daefff"),Vector3(0,0,i*0.22))
		c.box(Vector3(i*7,-22,14),Vector3(12,5,7),2.1,Color("295790"),Vector3(0,0,i*0.41))
	return c.bake()

func floe()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.39
	c.box(Vector3(0,-28,0),Vector3(157,43,94),16,Color("537bd5"))
	c.box(Vector3(0,-19,0),Vector3(175,38,103),11,Color("61dbf5"))
	c.box(Vector3(0,-5,0),Vector3(177,14,106),6.8,Color("e9ffff"))
	for i in 7:
		var x:=(i-3.0)*23
		c.cylinder(Vector3(x,-37,37),9.2,0.44,23+(i%3)*15,Color("7eefff"),Vector3(0.02,0,0.1*sin(i)),0.3,6)
		c.box(Vector3(x,-20,52),Vector3(10,21,3.8),1.81,Color("9aeffc"),Vector3(0,0,-0.3))
		c.box(Vector3(x,2,0),Vector3(5,1.4,86),0.61,Color("def6ff"),Vector3(0,0.27,0))
	for j in [-1,1]:
		for i in 3:
			c.box(Vector3(j*46+2*i,-7-12*i,53),Vector3(5,15,4),1.91,Color("2362b2"),Vector3(0,0,-0.55 if i%2 else 0.62))
	return c.bake()


func glider()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.26
	c.cylinder(Vector3(0,27,0),3,3,68,Color("895548"),Vector3.ZERO,0,9)
	c.box(Vector3(0,4,0),Vector3(72,7.8,9),3.7,Color("ffb430"))
	c.box(Vector3(0,37,0),Vector3(17,21,16),6,Color("e85927"))
	for j in 10:
		var theta:=TAU*j/10+0.12
		c.frame=Transform3D(Basis(Vector3.UP,theta),Vector3.ZERO)
		var hue:=Color("13b2c9") if j%2==0 else Color("fff3cf")
		c.ball(Vector3(0,43,44),Vector3(32,13,51),hue,Vector3(0.30,0,0),12,8)
		c.ball(Vector3(0,34,81),Vector3(19,5.4,18),Color("fd8624"),Vector3(0.23,0,0),12,6)
		c.box(Vector3(0,34,45),Vector3(4,4,93),1.6,Color("174464"),Vector3(0.29,0,0),1)
		c.ball(Vector3(0,29,91),Vector3(5,6,5),Color("fff794"),Vector3.ZERO,9,5)
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3(0,57,0),14,24,17,Color("ff892a"),Vector3.ZERO,3)
	c.ball(Vector3(0,68,0),Vector3.ONE*11,Color("ffba29"))
	return c.bake()

func feather()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.46
	c.emit=0.26
	c.box(Vector3.ZERO,Vector3(4,65,6),1.92,Color("f6981a"))
	for j in 5:
		for i in [-1,1]:
			var h:=(-19+10*j)
			c.ball(Vector3((9-0.81*j)*i,h,0),Vector3(6,14-j*0.63,3.7),Color("e0ffff") if j%2==0 else Color("13f6e2"),Vector3(0,0,-0.81*i),11,7)
	c.ball(Vector3(0,28,0),Vector3(7,12,4),Color("fff799"))
	return c.bake()


func rail()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.63
	c.box(Vector3(0,-11,0),Vector3(240,15,38),3,Color("224268"),Vector3.ZERO,1)
	c.box(Vector3(0,-7,16),Vector3(240,10,14),3,Color("23bcca"),Vector3.ZERO,1)
	c.box(Vector3(0,0,9),Vector3(240,10,29),3,Color("ffe381"),Vector3.ZERO,1)
	for i in [-1,1]:
		var x:int=i*60
		c.box(Vector3(x,-15,2),Vector3(24,18,57),5,Color("d97119"),Vector3.ZERO,1)
		c.cylinder(Vector3(x,-14,31),7.2,7.2,7.0,Color("264677"),Vector3(PI*0.5,0,0),1.2,8)
	c.emit=0.75
	c.box(Vector3(0,-6,26),Vector3(240,3,3),1,Color("68ffff"),Vector3.ZERO,1)
	return c.bake()

func piston()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.53
	c.box(Vector3(0,39,0),Vector3(123,63,74),12,Color("253960"))
	c.box(Vector3(0,39,0),Vector3(132,31,86),6,Color("f69818"))
	for i in 5:
		c.box(Vector3(-49+24*i,39,44),Vector3(14,32,4),2,Color("382d45"),Vector3(0,0,-0.36),1)
	c.box(Vector3(0,68,0),Vector3(115,17,89),5,Color("5d86ad"))
	c.box(Vector3(0,12,0),Vector3(134,22,93),6,Color("d8343d"))
	for i in [-1,1]:
		c.ball(Vector3(i*53,12,45),Vector3(6,6,3),Color("fffaae"),Vector3.ZERO,8,4)
	c.emit=0.73
	c.box(Vector3(0,11,45),Vector3(79,7,5),2,Color("ffb64f"))
	return c.bake()

func rod()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.64
	c.cylinder(Vector3(0,-52,0),33,33,105,Color("71849f"),Vector3.ZERO,2)
	c.cylinder(Vector3(0,-23,0),44,44,43,Color("3b4060"),Vector3.ZERO,3)
	c.cylinder(Vector3(0,-46,0),40,40,9,Color("fb9528"),Vector3.ZERO,2)
	return c.bake()


func basalt()->ArrayMesh:
	var c:=Clay.new()
	var stone:=Color("443361")
	c.box(Vector3(0,-29,0),Vector3(172,66,92),16,stone)
	c.gloss=0.16
	for j in 7:
		var x:=-72+24*j
		c.cylinder(Vector3(x,-38,0),14,11,44+abs(sin(j*11.4))*78,stone.lightened(0.06*(j%3)),Vector3.ZERO,3,7)
	c.emit=0.81
	c.box(Vector3(0,-29,0),Vector3(176,17,93),6,Color("f34024"))
	c.box(Vector3(0,-26,0),Vector3(174,6,95),2,Color("ffb107"))
	for i in 12:
		var a:=TAU*i/12.0
		c.ball(Vector3(68*sin(a),-2,33*cos(a)),Vector3(9,4,8),Color("ff9228"),Vector3.ZERO,9,5)
	c.emit=0.0
	c.box(Vector3(0,-12,0),Vector3(166,22,93),8,Color("763963"))
	c.emit=0.72
	c.cylinder(Vector3(0,0,0),19,21,5,Color("ff8624"),Vector3.ZERO,2)
	c.cylinder(Vector3(0,3,0),10,10,5,Color("ffe908"),Vector3.ZERO,2)
	return c.bake()


func planet(id:int)->ArrayMesh:
	var c:=Clay.new()
	var deep:Color=[Color("43318d"),Color("133f7d"),Color("75265d")][id]
	var light:Color=[Color("bb79ed"),Color("19c7e9"),Color("ff9763")][id]
	var fringe:Color=[Color("65faea"),Color("ffbf64"),Color("f7cdef")][id]
	c.gloss=0.36
	c.ball(Vector3.ZERO,Vector3.ONE*124.6,deep,Vector3.ZERO,32,22)
	c.emit=0.42
	for j in 17:
		var theta:=TAU*j/17
		c.frame=Transform3D(Basis(Vector3.BACK,theta),Vector3.ZERO)
		var hue:=light.lerp(deep,(j%4)*0.103)
		c.box(Vector3(0,106,0),Vector3(45,42,49),11,hue,Vector3.ZERO,2)
		c.ball(Vector3(0,118,0),Vector3(20,8.5,26),light,Vector3.ZERO,10,5)
		c.ball(Vector3(0,101,47),Vector3(5,5,5),fringe,Vector3.ZERO,8,5)
	c.gloss=0.55
	c.emit=0.06
	for i in 33:
		var axis:=i*2.39996
		var spin:=asin(1.0-(i+0.5)/33.0)
		var radial:=Basis(Vector3.BACK,axis)*Basis(Vector3.RIGHT,spin)
		c.frame=Transform3D(radial,Vector3.ZERO)
		var r:=12.5+7.61*sin(i*11)
		var hue:=deep.lerp(light,0.28+0.17*cos(i*9.73))
		c.ball(Vector3(0,118,0),Vector3(1.93*r,17.1,1.66*r),hue,Vector3(0,i,0),10,6)
		if i%2==0:
			c.cylinder(Vector3(0,132,0),r*0.9,r*0.96,9,hue.lightened(0.13),Vector3.ZERO,3,11)
			c.ball(Vector3(0,136,0),Vector3(r*0.74,2,r*0.74),deep,Vector3.ZERO,10,6)
		if i%5==1:
			c.emit=0.7
			c.cylinder(Vector3(0,142,0),0,11,30,fringe,Vector3.ZERO,1,6)
			c.emit=0.06
	c.frame=Transform3D.IDENTITY
	return c.bake()


## The four segments leave the creature's crown and eyes clear.
func aegis()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=0.46
	for i in 4:
		c.frame=Transform3D(Basis(Vector3.BACK,PI/2*i),Vector3.ZERO)
		var pts:PackedVector3Array=[]
		var radii:PackedVector2Array=[]
		for j in 17:
			var a:=(j-8)*0.071
			pts.append(Vector3(sin(a)*40,cos(a)*40,0))
			radii.append(Vector2.ONE*lerpf(4.3,1.08,pow(absf(j-8)/8.0,2.1)))
		c.emit=0.08
		c.stroke(pts,radii,Color("552849"),Vector3.BACK,8)
		for j in 17:
			pts[j].z+=2.4
			radii[j]*=0.73
		c.emit=0.51
		c.stroke(pts,radii,Color("ffb01d"),Vector3.BACK,8)
		c.box(Vector3(0,40,4),Vector3(10,10,7),1.9,Color("f6971c"),Vector3(0,0,PI*0.25),1)
		c.box(Vector3(0,40,7),Vector3(7,7,5),1.5,Color("fffbe5"),Vector3(0,0,PI*0.25),1)
	return c.bake()

## Airborne tambourine, with a brass lip and a pair of articulated fins.
func beat()->ArrayMesh:
	var c:=Clay.new()
	var navy:=Color("21446a")
	var foam:=Color("e9ffe8")
	var gold:=Color("ffb516")
	c.gloss=0.28
	c.ball(Vector3(0,-20,0),Vector3(37,23,29),Color("0a888d"))
	c.ball(Vector3(0,-23,10),Vector3(31,18,24),Color("35edba"))
	c.cylinder(Vector3(0,-10,0),45,43,12,navy,Vector3.ZERO,3.8,24)
	c.cylinder(Vector3(0,-6,0),46,47,10,gold,Vector3.ZERO,4,24)
	c.cylinder(Vector3(0,-2,0),39,41,9,Color("23ffd1"),Vector3.ZERO,3.3,24)
	for s in [-1,1]:
		c.ball(Vector3(12*s,-24,31),Vector3(5,9,3),navy)
		c.ball(Vector3(12*s-1,-21,34),Vector3.ONE*2.08,foam)
		c.ball(Vector3(23*s,-28,25),Vector3(5,3,2.4),Color("ff8b7b"))
		c.box(Vector3(s*8,3.4,1),Vector3(25,2.3,8.0),1.01,foam,Vector3(0,-s*0.66,0))
		c.ball(Vector3(s*23,-40,2),Vector3(10,6,9),gold)
	c.ball(Vector3(0,-31,33),Vector3(3.9,3.8,2),Color("5c2542"))
	for i in 10:
		var a:=i*TAU/10
		c.ball(Vector3(sin(a)*45,-7,cos(a)*45),Vector3.ONE*3.5,foam,Vector3.ZERO,9,6)
	return c.bake()

func fin()->ArrayMesh:
	var c:=Clay.new()
	for i in 3:
		c.ball(Vector3(13-2*i,14-12*i,0),Vector3(21-i*2.3,7,5.3),Color("fffed4").darkened(i*0.069),Vector3(0,0,(1-i)*0.328),12,8)
	c.ball(Vector3(-2,1,1),Vector3(8,9,8),Color("72fbef"))
	return c.bake()

func roulon()->ArrayMesh:
	var c:=Clay.new()
	var ink:=Color("391e63")
	var honey:=Color("ffb821")
	var cream:=Color("fff1ba")
	c.gloss=0.25
	c.ball(Vector3.ZERO,Vector3(32,29,30),ink,Vector3.ZERO,20,16)
	for i in 9:
		var r:=float(i)*TAU/9
		c.frame=Transform3D(Basis(Vector3.BACK,r),Vector3.ZERO)
		c.ball(Vector3(0,23,1),Vector3(8.7,8,22),Color("b260ff") if i%3 else Color("eb85f5"))
		c.ball(Vector3(0,26,12),Vector3(4,4,3.8),cream)
	c.frame=Transform3D.IDENTITY
	c.cylinder(Vector3(0,0,20),26,28,8,honey,Vector3(PI*0.5,0,0),3.7,20)
	c.ball(Vector3(0,0,24),Vector3(23,21,13),cream)
	c.ball(Vector3(0,-5,37),Vector3(4,2.4,2),ink)
	for s in [-1,1]:
		c.ball(Vector3(s*10,3,36),Vector3(3.9,8,2.3),ink)
		c.ball(Vector3(s*10-1,6,38),Vector3.ONE*1.52,Color.WHITE)
		c.ball(Vector3(s*15,-5,34),Vector3(4.3,2.5,1.9),Color("ff8555"))
		c.ball(Vector3(s*19,24,16),Vector3(7,11,6),ink,Vector3(0,0,-0.41*s))
		c.ball(Vector3(s*19,24,20),Vector3(5,8,5),honey,Vector3(0,0,-0.41*s))
	return c.bake()

func target()->ArrayMesh:
	var c:=Clay.new()
	var rot:=Vector3(PI/2,0,0)
	c.gloss=0.31
	for j in 6:
		var col:Color=[Color("65355a"),Color("ffb926"),Color("fff8e4"),Color("f63441"),Color("fff5d5"),Color("f22649")][j]
		var r:float=[41,38,33,27,19,10][j]
		c.cylinder(Vector3(0,0,j*3),r,r+1.5,14 if not j else 9,col,rot,2.3,24)
	for i in 6:
		var a:=i*TAU/6
		c.ball(Vector3(sin(a)*37,cos(a)*37,7),Vector3.ONE*3,Color("fff6c4"))
	return c.bake()
