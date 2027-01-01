extends "res://scripts/models/views/studio.gd"

const GOLD:=Color("f9a35a")
const BRONZE:=Color("ac502d")
const BASALT:=Color("341a36")
const ASH:=Color("673243")
const SMOKE:=Color("713545")
const FIRE:=Color("ff4822")
const METAL:=Color("6d3e61")
const STREAK:=Color("ffb025")
const ROCKS:=[BASALT,ASH,METAL]

func sculpt()->void:
	volcano()
	ox()
	foundry()
	tower()
	dam()
	cascade(Color("bc2b15"),Color("ffb858"))

func volcano()->void:
	begin("caldera")
	pile(0,0,0,546,119,732,BASALT,21,11)
	for j in 17:
		frame(Vector3.ZERO,Vector3(0,j*TAU/17,0))
		var r:=73+41*sin(j*0.49)
		sleeve(Vector3(0,-153,536),Vector3(4,233,128),r+34,r,ASH.lerp(BASALT,j%4*0.22),7,8)
		if j%2==0:
			c.emit=0.83
			knot([Vector3(-19,273,97),Vector3(11,254,143),Vector3(0,198,219),Vector3(38,121,298),Vector3(21,83,322),Vector3(56,-28,448)],[18,21,12,8,7,0.2],FIRE,0.68,Vector3.RIGHT,7)
			c.emit=0
	frame()
	c.emit=0.67
	pile(0,247,0,44,138,157,FIRE,6,9)
	pile(0,269,0,19,146,153,STREAK,6,11)
	begin("plume")
	for i in 7:
		var x:=cos(i*0.897)*55
		var y:=sin(i*0.897)*51
		dot(x,y,38*sin(i*1.81),83,79,75,BASALT.lerp(SMOKE,i*0.13),0,11)
	begin("slag")
	c.emit=0.83
	for j in 5:dot(48*cos(j*2.35),35*sin(j*4.68),24*cos(j*3),17,31,16,STREAK if j%2 else FIRE,-0.41*j,8)

func ox()->void:
	begin("totem")
	knoll(0,-21,-76,518,349,ROCKS)
	block(0,63,0,351,413,211,35,BASALT)
	block(0,151,73,314,213,147,51,ASH)
	for s:int in [-1,1]:
		knot([Vector3(115*s,181,0),Vector3(211*s,198,0),Vector3(281*s,256,0),Vector3(263*s,374,0),Vector3(182*s,450,0)],[84,79,51,38,0],METAL,0.83)
		knot([Vector3(246*s,314,33),Vector3(259*s,368,15),Vector3(182*s,450,0)],[46,38,0.23],FIRE,0.88)
		block(83*s,201,146,186,88,58,16,BASALT,s*0.34)
		c.emit=0.9
		dot(81*s,159,153,57,23,21,FIRE,0.36*s)
		dot(62*s,161,171,17,17,8,STREAK,0,8)
		c.emit=0.19
		dot(61*s,64,178,78,69,76,METAL,0,11)
		dot(44*s,65,251,31,19,11,INK,-0.31*s,9)
		pile(117*s,7,198,132,34,2,Color("d9a570"),0,6)
	plate(0,266,138,76,53,61,METAL)
	block(0,272,169,61,61,33,7,FIRE,PI/4)
	block(0,272,192,37,37,22,6,STREAK,PI/4)
	knoll(167,-121,132,331,384,ROCKS)

func foundry()->void:
	begin("hearth")
	for s:int in [-1,1]:
		var x:=s*209
		block(x,73,0,212,372,206,24,BASALT,-0.094*s)
		for j in 5:
			block(x,248-j*71,48,243,34,166,6,ASH)
		for j in 4:
			pile(x+(j-1.5)*43,277,0,116+36*cos(j),3,29,METAL,0,6)
	block(0,182,0,434,107,194,16,BASALT)
	c.emit=0.58
	block(0,214,99,213,56,31,8,FIRE)
	block(0,226,118,199,22,27,6,STREAK)
	c.emit=0
	knoll(276,18,104,219,419,ROCKS)
	knoll(-294,-58,121,231,369,ROCKS)
	begin("bellows")
	knoll(52,-65,-63,441,396,ROCKS)
	block(0,0,0,306,211,181,26,ASH)
	block(0,54,0,474,57,222,11,METAL)
	block(0,96,0,393,47,197,6,BASALT)
	c.emit=0.7
	block(0,117,0,365,31,186,9,FIRE)
	c.emit=0
	for s:int in [-1,1]:
		var x:=s*272
		pile(x,88,-69,476,61,81,METAL,11,9)
		pile(x,266,-69,89,87,76,ASH,9,10)
		pile(x,309,-69,16,92,91,BRASS,3,11)
		pile(x,394,-69,172,23,23,METAL,4,8)
	plate(0,69,119,31,41,43,BASALT)
	plate(0,69,143,32,28,36,GOLD,7)
	begin("hammer")
	block(0,0,0,304,137,198,26,BASALT)
	block(0,-66,0,344,43,222,8,METAL)
	plate(0,0,109,58,58,61,ASH,9)
	for s:int in [-1,1]:
		block(s*96,0,99,23,103,23,6,BRONZE)
	pile(0,289,0,499,52,81,ASH,4,9)
	pile(0,117,0,58,99,126,METAL,9,9)
	block(0,0,133,61,61,28,8,FIRE,PI/4)

func tower()->void:
	begin("fortress")
	knoll(0,28,-42,607,363,ROCKS)
	for j in 5:
		var y:=float(361-78*absi(j-2))
		var x:=(j-2.0)*132
		pile(x,y*0.41,-93,y*1.21,86,109,BASALT,6,8)
		pile(x,y-38,-93,44,101,83,METAL,4,8)
		pile(x,y+21,-93,73,8,116,ASH,5,7)
		pile(x,y+87,-93,96,0,36,BRASS,1,7)
		for i in 3:
			block(x+41*(1-i),y-84,-11,19,61,21,4,FIRE)
			plate(x+41*(1-i),y-53,0,12,11,11,STREAK,7)
	block(0,21,64,328,243,133,19,ASH)
	block(0,23,141,175,182,37,14,BASALT)
	for i in 5:
		pile((i-2)*39,114,169,89,19,2,METAL,0,6)
	knoll(-144,-101,196,455,367,ROCKS)

func dam()->void:
	begin("crags")
	for i in 8:
		var x:=(i-3.5)*97
		var h:=299+103*sin(i*7.47)
		frame(Vector3(x,-81,7*sin(i*3.1)),Vector3(0,i*1.3,-0.46*sin(2.12*i)))
		pile(0,12,0,h*2,69,97,ASH.lerp(BASALT,i*.098),6,7)
		pile(0,h-21,0,29,79,71,FIRE,2,6)
		pile(0,h+3,0,47,61,76,BASALT,5,7)
		pile(0,h+35,0,52,42,69,METAL,3,7)
	frame()
	knoll(-61,-76,96,516,329,ROCKS)
	begin("calm")
	knoll(-107,-104,-59,491,393,ROCKS)
	knoll(283,-97,51,336,361,ROCKS)
	for j in 4:
		var r:=186+79*cos(3.21*j)
		var x:=float(153*j-273)
		pile(x,-122,0,r*2,41,112,BASALT,1,6)
		pile(x,r-160,0,31,51,47,FIRE,2,6)
		pile(x,r-126,0,53,51,59,METAL,6,6)
