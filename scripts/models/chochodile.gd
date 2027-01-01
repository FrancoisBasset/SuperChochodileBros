extends SceneTree

## godot --headless -s scripts/models/chochodile.gd
## Bake one shared bank for the title, maps, costumes, live character and echo.
## Movement and joint transforms stay in Ember so they can be animated independently.
const RED := Color("fb4326")
const RED_D := Color("da291c")
const BELLY := Color("ffedc8")
const BEAK := Color("fff3dc")
const GOLD := Color("ffca26")
const MOUTH := Color("551328")
const TONGUE := Color("ff7178")
const DARK := Color("251423")

var bank:=Sculpture.new()

func _init()->void:
	_build()
	for i in range(1,Atlas.COSTUMES.size()):_costume(i)
	bank.meshes.cap1=helmet().bake()
	bank.meshes.cap2=diadem().bake()
	bank.meshes.cap3=tiara().bake()
	bank.meshes.pack1=armor().bake()
	bank.meshes.pack2=flippers().bake()
	bank.meshes.pack3=stole().bake()
	var light:=Clay.new()
	light.emit=.91
	light.ball(Vector3(0,25.4,29.4),Vector3.ONE*6.37,Color.WHITE)
	bank.meshes.lamp=light.bake()
	var err:=ResourceSaver.save(bank,"res://assets/models/chochodile.res",ResourceSaver.FLAG_COMPRESS)
	print("Chochodile ",bank.meshes.size()," meshes ",error_string(err))
	quit(0 if err==OK else 1)

func _build() -> void:
	var c := Clay.new()
	c.contacts=[Vector4(0,37,8,31),Vector4(-21,12,10,14),Vector4(21,12,10,14)]
	c.shade=0.02
	c.ball(Vector3(0,12,0),Vector3(23,24,22),RED,Vector3.ZERO,28,18)
	c.shade=0.0
	c.ball(Vector3(0,6,6),Vector3(19,17.1,17.68),BELLY,Vector3.ZERO,24,14)
	c.ball(Vector3(0,16,3),Vector3(22.8,17,21.62),RED,Vector3.ZERO,24,14)
	c.contacts=[]
	c.shade=0.1
	c.box(Vector3(0,7,22.69),Vector3(16.0,10.18,2.44),1.18,Color("d77a19"),Vector3(-0.24,0,0))
	c.shade=0
	c.box(Vector3(0,7.53,22.94),Vector3(15.8,9.9,2.51),1.23,GOLD,Vector3(-0.24,0,0))
	bank.meshes.back=c.bake()
	c = Clay.new()
	c.stroke([Vector3(0,3,-7),Vector3(0,0,-12),Vector3(0,-2,-23),Vector3(0,-2,-32),Vector3(0,0,-41),Vector3(0,4,-47),Vector3(0,8,-51),Vector3(0,9,-51.8)],
		[Vector2(12,13),Vector2(15,15),Vector2(12,11),Vector2(9,8.5),Vector2(6.6,6),Vector2(3.8,3.8),Vector2(1.6,1.6),Vector2.ZERO],RED)
	c.ball(Vector3(0,-7.2,-26),Vector3(6,5.9,17.3),BELLY,Vector3(0.19,0,0))
	for i in 2:
		c.box(Vector3(0,9.72-3.1*i,-21.5-9*i),Vector3(10,2.4,6),1.1,GOLD,Vector3(-0.45+0.18*i,0,0))
	bank.meshes.tail=c.bake()
	_skull()
	c = Clay.new()
	c.ball(Vector3(0,-5,0),Vector3(9.9,11.4,10.7),RED_D)
	c.ball(Vector3(0,-10,2),Vector3(9.7,7.9,12.2),RED,Vector3.ZERO,18,12,0.8)
	for j in [-1,1]:
		c.ball(Vector3(j*3.92,-13.6,11.84),Vector3(3.86,4.2,4.76),Color("44394a"),Vector3.ZERO,12,8,0.84)
	bank.meshes.foot=c.bake()
	for side in [-1,1]:
		c = Clay.new()
		c.stroke([Vector3.ZERO,Vector3(0,-2,0),Vector3(side*2,-9,0),Vector3(side*1.6,-14,2),Vector3(side*0.69,-16,3),Vector3(side*0.1,-19,4)],
			[Vector2.ZERO,Vector2(4,4),Vector2(7.1,7.5),Vector2(6.4,6.6),Vector2(5,5.3),Vector2.ZERO],RED)
		for j in [-1,0,1]:
			c.ball(Vector3(side*0.6,-16.3+abs(j)*0.46,j*3.15+3),Vector3(3.5,3.74,2.54),RED,Vector3(-0.42,0,0),10,6)
		bank.meshes["arm%d"%side]=c.bake()

func _skull() -> void:
	var c := Clay.new()
	c.gloss = 0.24
	c.contacts=[Vector4(0,-4,21,17)]
	c.ball(Vector3(0,1,1),Vector3(25.24,24.4,24.4),RED,Vector3.ZERO,32,20)
	c.ball(Vector3(0,-5,6),Vector3(24.8,15.3,18.64),RED,Vector3.ZERO,28,14)
	c.ball(Vector3(0,5.5,15.8),Vector3(17.02,16.36,10.43),BEAK,Vector3(-0.25,0,0),24,16)
	for s in [-1,1]:
		c.ball(Vector3(s*9.56,7.36,12.79),Vector3(13.82,16.18,11.4),BEAK,Vector3(-0.19,-s*0.035,-s*0.14),24,16)
	c.contacts=[]
	c.gloss = 0.04
	c.ball(Vector3(0,-6,22),Vector3(20.3,7.68,13),MOUTH,Vector3(0.12,0,0),24,14)
	c.ball(Vector3(0,-4.41,26.8),Vector3(20.3,3.1,14.2),Color("8e3744"),Vector3(0.08,0,0),24,14)
	c.gloss = 0.1
	c.ball(Vector3(0,-1.1,25.8),Vector3(22.88,7.21,17.25),BEAK,Vector3(-0.123,0,0),32,18,0.81)
	c.ball(Vector3(0,0.44,15.32),Vector3(24.05,9.25,12.1),BEAK,Vector3.ZERO,26,16)
	for s in [-1,1]:
		c.ball(Vector3(s*5.2,3.98,42.29),Vector3(1.54,2.43,1.17),DARK,Vector3(-0.42,0,s*-0.52),16,10)
		c.ball(Vector3(s*22.65,0.4,19.17),Vector3(1.16,1.43,4.49),Color("ffb391"),Vector3(0.2,-s*0.19,0),12,8)
	c.emit = 0.56
	c.stroke([Vector3(0,-13,40.5),Vector3(0,-12.3,40.7),Vector3(0,-8.4,40.4),Vector3(0,-6.8,39.8),Vector3(0,-5.7,39.7)],
		[Vector2.ZERO,Vector2(1.28,1.06),Vector2(4.05,2),Vector2(4.12,2.1),Vector2.ZERO],Color.WHITE)
	bank.meshes.head=c.bake()
	c = Clay.new()
	c.ball(Vector3(0,-7.1,11.0),Vector3(20.12,7.89,17.6),RED,Vector3.ZERO,24,14)
	c.gloss = 0.045
	c.ball(Vector3(0,-2.62,13.6),Vector3(18.17,4.85,15.66),MOUTH,Vector3.ZERO,24,14)
	c.gloss = 0.18
	c.ball(Vector3(0,-1.17,19.31),Vector3(13.58,4.46,9.71),TONGUE,Vector3.ZERO,22,12)
	c.emit = 0.38
	for s in [-1,1]:
		c.stroke([Vector3(s*14,-6,15),Vector3(s*14,-3,15),Vector3(s*14,0.27,15),Vector3(s*14,2,15)],
			[Vector2.ZERO,Vector2(2.84,3.14),Vector2(1.98,1.4),Vector2.ZERO],Color.WHITE)
	bank.meshes.lower=c.bake()
	c = Clay.new()
	c.gloss = 0.04
	for s in [-1,1]:
		c.ball(Vector3(s*9.38,0,23.52),Vector3(3.54,6.38,1.95),DARK,Vector3(-0.11,s*0.23,0),20,14)
		c.emit = 0.68
		c.ball(Vector3(s*9.42,-1.86,25.19),Vector3(2.48,3.66,0.79),Color("694644"),Vector3(-0.11,s*0.21,0),16,12)
		c.ball(Vector3(s*9.42,0.2,25.18),Vector3(2.35,4.1,0.9),Color("1d1424"),Vector3(-0.11,s*0.21,0),16,12)
		c.emit = 1.0
		c.ball(Vector3(s*9.28-0.8,1.99,25.9),Vector3(1.24,1.91,0.64),Color.WHITE,Vector3.ZERO,12,8)
		c.ball(Vector3(s*9.28+0.93,-2.7,25.9),Vector3(0.72,0.72,0.59),Color.WHITE,Vector3.ZERO,8,6)
		c.emit = 0
	bank.meshes.eyes=c.bake()
	c = Clay.new()
	for s in [-1,1]:
		c.ball(Vector3(s*8,0,24),Vector3(3.85,1.24,1.17),DARK,Vector3(0,s*0.28,s*0.33))
		c.ball(Vector3(s*12,0,23.59),Vector3(3.85,1.24,1.17),DARK,Vector3(0,s*0.26,-s*0.33))
	bank.meshes.blink=c.bake()
	c = Clay.new()
	c.gloss=0.16
	c.stroke([Vector3(0,-2,0),Vector3(0,2,0),Vector3(0,10,1.8),Vector3(1.48,16,5.7),Vector3(3.55,20,10),Vector3(3.68,20.53,10.32)],
		[Vector2.ZERO,Vector2(1.78,1.49),Vector2(5.2,2.97),Vector2(5.9,4.68),Vector2(5.07,5.45),Vector2.ZERO],GOLD)
	c.stroke([Vector3(0,-2,0),Vector3(0,2,0),Vector3(-2,7,-4),Vector3(-6,10.22,-9.6),Vector3(-6.42,10.65,-10.07)],
		[Vector2.ZERO,Vector2(2,1.88),Vector2(3.64,2.79),Vector2(4.8,4.29),Vector2.ZERO],Color("ffaa19"))
	bank.meshes.ears=c.bake()

func _costume(index:int)->void:
	var c:=Clay.new()
	var tone:=Color(Atlas.COSTUMES[index].color)
	match index:
		1: # A scarf loop and two separate folds behind the shoulder.
			c.ball(Vector3(0,20,1),Vector3(24.67,6.17,24.5),Color("079b72"),Vector3.ZERO,28,10)
			c.ball(Vector3(0,21,0),Vector3(25.46,5.17,24.76),tone,Vector3(0,0,0.12),28,10)
			c.box(Vector3(-7.3,20,-28),Vector3(16,3,33),1.46,Color("3bc375"),Vector3(-0.2,0.31,0.05))
			c.box(Vector3(6,23,-34),Vector3(16,3,35),1.46,tone,Vector3(0.13,-0.23,-0.14))
		2:
			c.ball(Vector3(0,16.75,2),Vector3(23.22,5.53,20.44),Color("f36523"),Vector3(0.19,0,0),26,14)
			c.ball(Vector3(0,18.6,17),Vector3(27,2.64,18.7),tone,Vector3(-0.15,0,0.04),26,12)
			c.box(Vector3(0,20,21),Vector3(11,7,5),2.44,Color.WHITE)
		3:
			c.ball(Vector3(0,14.4,0),Vector3(23.73,13,22.64),Color("2d419e"),Vector3(0.16,0,0),28,14)
			c.ball(Vector3(0,15,0),Vector3(24.29,6.1,23.12),tone,Vector3(0.2,0,0.012),28,12)
			c.ball(Vector3(-13,15,-18),Vector3(9,8,7.5),Color("2a61be"))
			c.box(Vector3(-16.5,9,-30),Vector3(9,6.9,22),2.86,tone,Vector3(-0.67,0.16,0.0))
			c.box(Vector3(-12.2,17,-28),Vector3(8,4.2,26),1.97,Color("295bb6"),Vector3(0.1,-0.14,0))
			c.box(Vector3(0,19.65,20.24),Vector3(7,7,3),1.28,Color.WHITE,Vector3(-0.3,0,PI/4))
		4:
			c.ball(Vector3(0,14.53,-1.69),Vector3(24.72,16.42,22.89),Color("16bdd9"),Vector3(0.16,0,0),28,14)
			for i in 18:
				var a:=i*TAU/18
				c.ball(Vector3(21.3*sin(a),14.12+5.25*cos(a),20.03*cos(a)),Vector3(6,5.37,5.9),Color("edf7ff"),Vector3.ZERO,12,8)
			c.ball(Vector3(0,33,-7),Vector3.ONE*7.9,tone)
		5:
			c.gloss=0.27
			c.emit=0.43
			for i in 18:
				var a:=i*TAU/18
				c.box(Vector3(23.63*sin(a),29+3.45*sin(a),23.63*cos(a)),Vector3(11,2.67,3.8),1.25,tone,Vector3(0,a,0.14*cos(a)))
			c.ball(Vector3(0,31,23),Vector3.ONE*5.25,Color("ffea92"))
		6:
			c.gloss=0.4
			c.cylinder(Vector3(0,23,3),16,13,9.5,tone,Vector3.ZERO,1.22,24)
			c.cylinder(Vector3(0,20,3),16,15,4,Color("f59024"),Vector3.ZERO,0.71,24)
			for i in 6:
				var a:=i*PI/3
				c.cylinder(Vector3(12.23*sin(a),30.42,3+12.23*cos(a)),1.28,6.83,10.76,tone,Vector3(0.34,a,0),1.15)
				c.ball(Vector3(14.52*sin(a),36,3+14.52*cos(a)),Vector3.ONE*2.36,Color("fff68c"))
			c.ball(Vector3(0,24,17.4),Vector3(4.5,5,3),Color("e23356"))
	bank.meshes["suit%d"%index]=c.bake()

static func helmet()->Clay:
	var c:=Clay.new()
	c.gloss=.25
	c.contacts=[Vector4(0,22,22,9)]
	c.ball(Vector3(0,13,-4),Vector3(26.77,17.41,23.71),Regalia.COAL,Vector3(.34,0,0),24,14)
	c.ball(Vector3(0,15,-5),Vector3(26.66,17.71,24.84),Regalia.TEAL,Vector3(.32,0,0),24,16)
	c.ball(Vector3(0,16.3,-4.3),Vector3(27.27,5.47,26.8),Regalia.METAL,Vector3(-.16,0,0),26,9)
	c.ball(Vector3(0,18.43,-4),Vector3(27.09,4.7,25.8),Regalia.SEA,Vector3(-.16,0,0),26,9)
	c.ball(Vector3(0,18,14.4),Vector3(23.62,3.54,16.82),Regalia.TEAL,Vector3(-.16,0,0),24,9)
	c.contacts=[]
	for i in 3:
		var a:=.66+.53*i
		var point:=Vector3(0,13+17.75*sin(a),-3+23.4*cos(a))
		c.ball(point,Vector3(7.5,4.6,8),Regalia.SEA,Vector3(-a+1.57,0,0))
		c.ball(point+Vector3(0,.8,0),Vector3(6,4.47,7.77),Regalia.METAL,Vector3(-a+1.57,0,0))
	for side:int in [-1,1]:
		var rot:=Vector3(0,.27*side,-.41*side)
		c.ball(Vector3(side*23,8,-3),Vector3(4.99,10.75,8.2),Regalia.SEA,rot)
		c.ball(Vector3(side*26.7,8,-2),Vector3(4.37,7.7,6.53),Regalia.METAL,rot)
		c.ball(Vector3(side*29.6,8,-1),Vector3(2.84,4.4,4.72),Regalia.COAL,rot)
		c.stroke([Vector3(side*14,22,-11),Vector3(side*15.3,25,-13),Vector3(side*21.35,30,-15),Vector3(side*26,36,-19),Vector3(side*28,41.7,-23)],
			[Vector2(3.1,3.2),Vector2(6.7,6.2),Vector2(5.1,4.7),Vector2(2.5,2.4),Vector2.ZERO],Regalia.METAL,Vector3.BACK,12)
	c.cylinder(Vector3(0,25.1,20.44),9.2,9.3,7.5,Regalia.COAL,Regalia.FACE,1.53)
	c.cylinder(Vector3(0,25.1,23.73),8.23,9.1,5.9,Regalia.METAL,Regalia.FACE,1.18)
	c.emit=.71
	c.ball(Vector3(0,25.1,26),Vector3(6.44,6.41,3.63),Regalia.LEMON)
	c.ball(Vector3(-1,26,27),Vector3(4.86,4.86,3.3),Color.WHITE)
	return c

static func armor()->Clay:
	var c:=Clay.new()
	c.gloss=.28
	c.ball(Vector3(0,11,-14),Vector3(24.4,24.75,15.1),Regalia.COAL,Vector3(.36,0,0),21,13)
	for i in 4:
		var y:=28-10.0*i
		var k:=1.0-absf(i-1.6)*.094
		var p:=Vector3(0,y,-17.8-4*sin(.94*i))
		var rot:=Vector3(-.07+i*.123,0,0)
		c.ball(p,Vector3(26,9.53,17.75)*k,Regalia.SEA,rot,19,10,.77)
		c.ball(p+Vector3(0,3,-.6),Vector3(25.4,7.75,17.5)*k,Regalia.TEAL,rot,19,10,.8)
		for s:int in [-1,1]:
			c.ball(p+Vector3(s*20*k,2,-10.4),Vector3(3.3,3.3,3.1),Regalia.METAL,Vector3.ZERO,10,6)
	return c

## Pearl divers carry a finned reservoir. The glass bubbles on the
## crown and tanks visibly inflate while the breath is held.
static func diadem()->Clay:
	var c:=Clay.new()
	c.gloss=.36
	c.ball(Vector3(0,13,-6),Vector3(26.55,17.57,24.83),Regalia.ABYSS,Vector3(.32,0,0),25,13)
	c.ball(Vector3(0,16,-7),Vector3(26.14,16.75,24.82),Regalia.POOL,Vector3(.26,0,0),26,14)
	c.ball(Vector3(0,15,-5),Vector3(27.27,5.23,26.6),Regalia.BERRY,Vector3(-.25,0,0),26,8)
	c.ball(Vector3(0,18,-6),Vector3(27.31,4.84,26.7),Regalia.PEARL,Vector3(-.25,0,0),26,8)
	for s:int in [-1,1]:
		var rot:=Vector3(0,.27*s,-.41*s)
		c.ball(Vector3(s*24,9,-4),Vector3(5,11,9),Regalia.ABYSS,rot)
		c.ball(Vector3(s*26.7,9,-4),Vector3(4.4,9,7),Regalia.BERRY,rot)
		c.ball(Vector3(s*29.8,9,-4),Vector3(2.84,5.4,5.4),Regalia.LEMON,rot)
		c.stroke([Vector3(s*24,8,-9),Vector3(s*29,10,-16),Vector3(s*32,15,-22),Vector3(s*33,21,-24)],
			[Vector2(3.4,3.8),Vector2(5.3,7.1),Vector2(2.7,4.1),Vector2.ZERO],Regalia.POOL,Vector3.UP,11)
		c.stroke([Vector3(7*s,22,-4),Vector3(9*s,29,-5),Vector3(16*s,37,-12),Vector3(23*s,38,-18),Vector3(27*s,42,-25)],
			[Vector2(5,4),Vector2(7.5,6.6),Vector2(7.7,7),Vector2(3.9,4),Vector2.ZERO],Regalia.BERRY,Vector3.RIGHT,13)
	pearl(c,Vector3(0,30,9),11.7)
	pearl(c,Vector3(-12,33,1),6.6)
	pearl(c,Vector3(11,28,5),6)
	return c

static func pearl(c:Clay,at:Vector3,r:float)->void:
	var old:=c.emit
	c.emit=.13
	c.ball(at,Vector3.ONE*r,Regalia.ABYSS)
	c.ball(at+Vector3.UP*r*.13,Vector3.ONE*r*.96,Regalia.POOL)
	c.emit=.77
	c.ball(at+Vector3(-.42,.57,.53)*r,Vector3(.29,.29,.27)*r,Color.WHITE,Vector3.ZERO,10,7)
	c.ball(at+Vector3(.64,-.42,.39)*r,Vector3(.27,.2,.26)*r,Color("ffbaff"),Vector3.ZERO,10,6)
	c.emit=old

static func flippers()->Clay:
	var c:=Clay.new()
	c.gloss=.44
	c.ball(Vector3(0,13,-14),Vector3(21,21.5,12),Regalia.ABYSS,Vector3(.35,0,0))
	for side:int in [-1,1]:
		var d:=Vector3(side*12.6,13,-21)
		var r:=Vector3(.34,0,.24*side)
		c.ball(d,Vector3(11.4,21.9,12.4),Regalia.ABYSS,r,20,10)
		c.ball(d+Vector3(0,.5,-2.5),Vector3(11.6,20.8,12),Regalia.POOL,r,20,12)
		c.ball(d+Vector3(0,-1,-1.6),Vector3(12.6,5.2,13.4),Regalia.BERRY,r)
		c.ball(d+Vector3(.4,1,-1.8),Vector3(12.9,2.4,13.7),Regalia.PEARL,r)
		pearl(c,d+Vector3(-side*4,20,5),6.8)
	return c

static func tiara()->Clay:
	var c:=Clay.new()
	c.gloss=.37
	c.ball(Vector3(0,14,-4),Vector3(26.55,14.57,24.83),Regalia.ABYSS,Vector3(.32,0,0),25,13)
	c.ball(Vector3(0,19,-6),Vector3(26.14,13.75,24.82),Regalia.POOL,Vector3(.21,0,0),23,12)
	c.ball(Vector3(0,17,-4),Vector3(28,5.23,26.6),Regalia.PEARL,Vector3(-.25,0,0),26,8)
	c.emit=.21
	for i in 5:
		var theta:=(i-2)*.69
		var p:=Vector3(21*sin(theta),22,18*cos(theta)-5)
		var axis:=Vector3(.59*sin(theta),1,.21*cos(theta))
		var col:=Regalia.PEARL if i%2 else Regalia.POOL
		c.stroke([p,p+axis*11,p+axis*(25-absf(i-2)*4)],[Vector2(7,7),Vector2(10,9),Vector2.ZERO],col,Vector3.FORWARD,6)
		c.ball(p+Vector3(2*sin(theta),-2,7*cos(theta)),Vector3.ONE*5.3,Regalia.METAL)
		c.ball(p+Vector3(5*sin(theta),-2,10*cos(theta)),Vector3.ONE*4.2,Regalia.PEARL)
	return c

static func stole()->Clay:
	var c:=Clay.new()
	c.gloss=.26
	c.ball(Vector3(0,9,-14),Vector3(19,15,12),Regalia.ABYSS)
	for s:int in [-1,1]:
		var root:=Vector3(s*5,12,-16)
		for j in 3:
			var offset:=Vector3(s*(18+j*6),13-16*j,-26+j*5)
			c.stroke([root,root+offset*.55,root+offset],[Vector2(5,3),Vector2(12,6),Vector2.ZERO],Regalia.PEARL if j==1 else Regalia.POOL,Vector3.UP,7)
	return c
