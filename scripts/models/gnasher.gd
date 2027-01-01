extends "res://scripts/models/views/studio.gd"

## A sky boar that feeds on gingerbread planks. Mouth and propeller-like
## fins are separate joints. The bite reference is at the base of its snout.
const RIND:=Color("ab2145")
const ROSE:=Color("f54057")
const NOSE:=Color("f85f74")
const WHITE:=Color("fffde6")
const THROAT:=Color("570f33")
const LIP:=Color("fa9d64")
const JADE:=Color("167688")
const SLATE:=Color("194767")
const SLATE_DARK:=Color("142f51")
const BLUE:=Color("21c5be")
const OCHRE:=Color("a54726")
const SWIRL:=Color("f9792f")

func sculpt()->void:
	begin("muncher")
	c.gloss=.182
	dot(-91,19,0,85,87,96,THROAT,0,23)
	dot(-128,22,0,94,105,104,SLATE_DARK,0,27)
	dot(-144,26,0,98,105,106,JADE,0,26)
	c.gloss=.3
	for i:int in [-1,1]:
		for j in 3:
			var a:=.82*(j-1)
			dot(-173-34*sin(a),28+71*sin(a),i*(69-16*absf(a)),49,39,47,SLATE,.39*sin(a),18)
			dot(-174-34*sin(a),35+70*sin(a),i*(80-16*absf(a)),42,36,39,BLUE,.39*sin(a),18)
		for j in 2:
			var x:=-191-j*7
			var y:=87-j*91
			knot([Vector3(x,y,52*i),Vector3(x-28,y+13,61*i),Vector3(x-55,y+43,61*i)],[21,12,.0],SUN)
	c.gloss=.199
	c.contacts=[Vector4(-130,0,83,34),Vector4(-33,90,72,37),Vector4(59,76,45,38)]
	dot(-57,39,0,96,87,93,RIND,0,26)
	dot(-22,62,0,95,85,91,ROSE,.19,26)
	dot(25,49,0,91,58,87,NOSE,.12,26)
	dot(1,11,0,97,30,82,THROAT,.126,22)
	dot(0,22,0,105,31,92,LIP,.108,23)
	dot(0,28,0,106,33.5,91,ROSE,.112,23)
	c.contacts=[]
	# Short, lifted snout with a gleaming ring through its nose.
	oval(Vector3(81,58,0),Vector3(32,42,66),RIND,Vector3(0,0,-.17),24,.76)
	oval(Vector3(90,60,0),Vector3(31,35,62),NOSE,Vector3(0,0,-.17),24,.8)
	for s:int in [-1,1]:
		dot(111,62,s*33,12,16,13,THROAT,-.22)
		dot(104,82,s*33,7,3.4,8,LIP,-.23)
		var eye:=Vector3(-6,86,s*67)
		dot(eye.x-1,eye.y,s*65,36,46,22,RIND,.21,20)
		dot(eye.x,eye.y,s*71,33,41,20,WHITE,.21,20)
		dot(6,84,s*86,19,28,12,INK,-.29,18)
		dot(8,76,s*92,12,18,8,OCHRE,-.3,15)
		dot(9,86,s*94,12,21,7,COAL,-.25,15)
		dot(14,95,s*99,6.6,7.8,3.2,SNOW,0,13)
		dot(3,78,s*101,3,3,2,MILK)
		dot(-6,116,s*77,41,12,12,INK,-.44,17)
		dot(-23,124,s*83,17,5.5,6,SPACE,-.46)
		dot(-62,109,s*67,27,64,32,RIND,.88,16)
		dot(-58,113,s*76,22,52,29,ROSE,.85,16)
		dot(-60,116,s*92,15,37,17,OCHRE,.84,14)
		dot(-66,119,s*96,14,31,17,LIP,.8,14)
		for j in 3:
			dot(-69+j*12,56-j%2*13,91*s,6,6,4,LIP)
		for j in 5:
			var x:=-36+j*29.0
			var z:=s*sqrt(1.0-pow((x-2)/106,2))*73
			var height:=28.0+10*(j%2)
			knot([Vector3(x,11+x*.1,z),Vector3(x+3,4+x*.1,z),Vector3(x+1,-height*.64+x*.1,z-6*s),Vector3(x-5,-height+x*.1,z-9*s)],[14,15,7,0],WHITE,.82,Vector3.BACK,10)
	for i in 3:
		var x:=-72.0-i*43
		knot([Vector3(x,113,0),Vector3(x-15,143,0),Vector3(x-41,164-i*9,0)],[31,17,0],SUN,.71)
		knot([Vector3(x,114,0),Vector3(x-15,144,0),Vector3(x-45,169-i*9,0)],[24,12,0],LIGHT,.85)
	begin("muzzle")
	c.gloss=.174
	dot(74,-33,0,93,35,83,RIND,-.019,24)
	dot(98,-31,0,89,35,78,ROSE,.032,25)
	dot(108,-46,0,69,25,61,LINEN,.038,23)
	dot(99,-13,0,93,22,87,LIP,.012,25)
	dot(99,-9,0,86,20,79,THROAT,.01,24)
	dot(102,1,0,55,18,48,NOSE,-.042,20)
	for s:int in [-1,1]:
		for j in 4:
			var x:=49+j*26
			var z:=s*(67-2*pow(j-1.6,2))
			knot([Vector3(x,-10,z),Vector3(x+2,1,z),Vector3(x+5,22+(j%2)*6,z-4*s)],[12,11,0],WHITE)
		dot(157,-7,57*s,22,22,20,RIND)
		knot([Vector3(153,-9,59*s),Vector3(165,7,66*s),Vector3(176,31,69*s),Vector3(175,56,68*s)],[21,18,11,0],MILK,.85)
	begin("paddle")
	c.gloss=.233
	for j in 3:
		dot(-43,24-j*18,-1-j*4,63,18,15,SLATE_DARK,-.46+j*.33,13)
		dot(-43,26-j*18,4-j*4,61,15,16,BLUE if j!=1 else FRESH,-.46+j*.33,14)
	plate(0,0,4,24,28,28,BRASS,20)
	plate(0,0,13,15,26,26,SUN,20)
	plate(0,0,21,10,14,14,RUBY,20)
	dot(3,5,26,6,5,3,MILK)
	for i in 2:bread(i)

func bread(bell:int)->void:
	begin("biscuit%d"%bell)
	c.gloss=.104
	block(0,-29,-3,159,35,104,12,ROOT)
	block(0,-25,-2,165,33,110,11,BEAM)
	block(0,-23,0,168,26,111,12,OCHRE)
	var frosting:=Color("ffba25") if bell else Color("57eece")
	var base:=SUN if bell else JADE
	for s:int in [-1,1]:
		block(s*56,-24,0,24,48,114,7,base)
		block(s*56,-24,51,14,45,9,3,frosting)
		plate(s*56,-31,58,6,6,6,INK,12)
		plate(s*56,-30,59,7,5,5,LIGHT,12)
	block(0,-9,0,176,19,122,8,base)
	block(0,-6,0,176,12,122,5,frosting)
	block(0,-2,55,169,4,9,2,LINEN if bell else SNOW)
	for j in 5:
		block(32*(j-2),-6,5,3,13,95,1,base)
	if bell:
		plate(0,-27,62,10,22,22,BRASS,24)
		plate(0,-26,68,9,19,19,THROAT,24)
		dot(0,-36,74,4,4,4,LIP)
		dot(0,-25,74,9,12,8,SUN)
		block(0,-31,75,25,6,9,2,LIGHT)
		dot(0,-21,81,4,5,3,LIGHT)
	else:
		for j in 3:plate(17*(j-1),-33,56,4,4,4,LINEN,8)
