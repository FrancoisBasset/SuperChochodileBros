extends RefCounted

## Core and scorched fragments all have a 64 by 64 face. The game tiles
## them to cover individual sections of the destructible strata.

func forge(lib:Sculpture)->void:
	lib.meshes.talisman=token()
	lib.meshes.diver=diver()
	lib.meshes.quay=quay()
	lib.meshes.oyster=oyster()
	lib.meshes.shale=shale()
	lib.meshes.doline=doline()
	lib.meshes.seam=seam()

func token()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.3
	c.cylinder(Vector3(0,0,-1),35,33,13,Regalia.COAL,Regalia.FACE,3.8,24)
	c.cylinder(Vector3(0,0,1),33,34,14,Regalia.METAL,Regalia.FACE,3.48,24)
	c.cylinder(Vector3(0,0,2),28.3,28.2,15,Regalia.SEA,Regalia.FACE,2.1,24)
	c.cylinder(Vector3(0,0,3),26.2,27,15,Regalia.COAL,Regalia.FACE,3,24)
	c.ball(Vector3(0,1,16),Vector3(19.2,17,12.7),Regalia.TEAL)
	c.ball(Vector3(0,-6,16),Vector3(17,12.5,13),Regalia.MILK)
	for side:int in [-1,1]:
		c.ball(Vector3(8*side,-6,28),Vector3(2.6,4.9,1.9),Regalia.COAL)
		c.cylinder(Vector3(15*side,16,15),.6,5.5,21,Regalia.METAL,Vector3(0,0,-.64*side))
		c.ball(Vector3(0,3,23),Vector3(22,4,8.5),Regalia.TEAL)
	c.ball(Vector3(0,10,26),Vector3.ONE*7.3,Regalia.METAL)
	c.emit=.86
	c.ball(Vector3(0,11,30),Vector3.ONE*5.13,Regalia.LEMON)
	for j in 4:
		var a:=PI*j*.5
		c.ball(Vector3(sin(a)*30.5,cos(a)*30.5,8),Vector3.ONE*2.88,Regalia.LEMON,Vector3.ZERO,10,6)
	return c.bake()

func shale()->ArrayMesh:
	var c:=Clay.new()
	var base:=Color("2e475e")
	c.box(Vector3.ZERO,Vector3(64,64,78),6,base)
	c.box(Vector3(0,1,2),Vector3(62,60,78),6.2,Color("3c6475"))
	c.box(Vector3(0,1,38),Vector3(45,45,11),4,Regalia.COAL,Vector3(0,0,PI/4))
	c.box(Vector3(0,1,38.2),Vector3(36,36,13),4,Regalia.SEA,Vector3(0,0,PI/4))
	c.emit=.55
	c.box(Vector3(0,2,39),Vector3(27,27,14),4.3,Regalia.TEAL,Vector3(0,0,PI/4))
	for dir:int in [-1,1]:
		c.box(Vector3(7.5*dir,5,45.55),Vector3(7.7,23.3,5.37),2.6,Regalia.MILK,Vector3(0,0,-dir*.62))
		c.box(Vector3(7.5*dir,-7,45.55),Vector3(7.7,23.3,5.37),2.6,Regalia.MILK,Vector3(0,0,-dir*.62))
	for i:int in [-1,1]:
		for j:int in [-1,1]:
			c.ball(Vector3(21*i,21*j,40.5),Vector3(4.1,4.1,4.1),Regalia.METAL,Vector3.ZERO,10,6)
	return c.bake()

func doline()->ArrayMesh:
	var c:=Clay.new()
	var face:=Color("56415b")
	c.box(Vector3.ZERO,Vector3(240,253,66),8,Color("342742"))
	for i in 4:
		for j in 3:
			var at:=Vector3(-80+j*80,-94+i*62,29+3*cos(i+j*3))
			c.box(at,Vector3(79,59,12),5,Color("41334e").lerp(face,.5+.28*sin(62*i+5*j)))
			c.ball(at+Vector3(5,16,6),Vector3(18,6.45,3),face,Vector3(0,0,.26*i-.47),10,6)
	c.emit=.14
	for i:int in [-1,1]:
		var origin:=Vector3(i*91,-123,59)
		for j in 3:
			var at:=origin+Vector3(-i*j*22,0,0)
			c.cylinder(at+Vector3(0,20,0),1,12,45+22*sin(j+1),Regalia.TEAL,Vector3(0,0,i*(.36*j-.18)),.47,6)
		c.emit=0
	return c.bake()

func seam()->ArrayMesh:
	var c:=Clay.new()
	var patina:=Color("854c46")
	c.box(Vector3(0,0,0),Vector3(37,254,45),5,patina)
	c.box(Vector3(0,0,31),Vector3(28,248,20),3,Color("ab5f41"))
	for i:int in [-1,1]:
		c.box(Vector3(0,105*i,0),Vector3(51,29,79),6,Color("592942"))
		c.box(Vector3(0,105*i,19),Vector3(48,22,47),3.7,Regalia.METAL)
		c.ball(Vector3(0,105*i,41),Vector3(7,7,5),patina)
		c.box(Vector3(36*i,89,0),Vector3(99,25,36),4.1,patina,Vector3(0,0,.66*i))
	c.ball(Vector3(0,31,34),Vector3(15,21,19),Regalia.COAL)
	c.emit=.69
	c.cylinder(Vector3(0,33,41),11,10,21,Regalia.METAL,Vector3.ZERO,2)
	c.cylinder(Vector3(0,34,44),10,10,14,Regalia.LEMON,Vector3.ZERO,3)
	return c.bake()

func diver()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.32
	c.cylinder(Vector3(0,0,-1),35,33,13,Regalia.ABYSS,Regalia.FACE,3.8,24)
	c.cylinder(Vector3(0,0,1),33,34,14,Regalia.BERRY,Regalia.FACE,3.48,24)
	c.cylinder(Vector3(0,0,2),29.7,30,15,Regalia.PEARL,Regalia.FACE,2,24)
	c.cylinder(Vector3(0,0,3),27,27.3,15,Regalia.ABYSS,Regalia.FACE,3,24)
	Regalia.pearl(c,Vector3(0,-2,14),19.7)
	for side:int in [-1,1]:
		c.ball(Vector3(7*side,-4,32.2),Vector3(2.6,4.9,1.9),Regalia.COAL)
		c.ball(Vector3(12*side,-9,29),Vector3(3.2,2.1,2.6),Regalia.BERRY)
		Regalia.pearl(c,Vector3(16*side,13,15),7.8)
	for i in 4:
		var a:=i*PI*.5
		c.ball(Vector3(sin(a)*31,cos(a)*31,8),Vector3.ONE*3.1,Regalia.METAL,Vector3.ZERO,10,6)
	return c.bake()

func quay()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.19
	c.box(Vector3(0,-20,0),Vector3(175,46,99),16.7,Regalia.ABYSS)
	c.box(Vector3(0,-13,1),Vector3(181,29,100),13.1,Color("2778de"))
	c.box(Vector3(0,-9,2),Vector3(180,18,101),8.65,Regalia.POOL)
	c.box(Vector3(0,-3,3),Vector3(171,13,102),5.66,Regalia.PEARL)
	for i in 7:
		var x:=(i-3)*22.5
		c.ball(Vector3(x,-18,45),Vector3(13,11.75,8),Regalia.POOL,Vector3.ZERO,12,8)
		c.ball(Vector3(x,-17,46),Vector3(12,9.3,8.5),Regalia.PEARL,Vector3.ZERO,12,8)
		c.ball(Vector3(x,-36,38),Vector3(4.6,4.6,5),Regalia.METAL,Vector3.ZERO,10,6)
	for s:int in [-1,1]:
		c.ball(Vector3(s*78,-34,3),Vector3(9,8,35),Regalia.BERRY)
		c.ball(Vector3(s*74,-21,46),Vector3(9,9,10),Regalia.BERRY)
	return c.bake()

func oyster()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.32
	for i in range(-2,3):
		var tilt:=-.5*i
		var at:=Vector3(sin(-tilt)*11,cos(tilt)*11,-abs(i)*.83)
		c.ball(at,Vector3(7,15,5),Color("8d247b"),Vector3(0,0,tilt))
		c.ball(at+Vector3(0,0,1.7),Vector3(6,14,4.6),Regalia.BERRY.lightened(.12*(2-abs(i))),Vector3(0,0,tilt),13,9)
	Regalia.pearl(c,Vector3(0,4,6),10.85)
	return c.bake()
