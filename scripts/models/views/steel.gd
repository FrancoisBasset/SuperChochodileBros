extends "res://scripts/models/views/studio.gd"

const IVORY:=Color("ffebad")
const RIME:=Color("dbedfa")
const BRONZE:=Color("b36640")
const GOLD:=Color("ffb73a")
const IRON:=Color("454265")
const INDIGO:=Color("29365b")
const STEAM:=Color("abc6cc")
const BRICK:=Color("93554f")
const GLASS:=Color("5bcadb")
const BLUE:=Color("166383")

func sculpt()->void:
	timepiece()
	shuttle()
	sawtooth()
	workshop()
	cylinders()
	viaduct()

func masonry(x:float,y:float,z:float,r:float,h:float,wall:Color,tiles:Color)->void:
	block(x,y,z,r,h,126,17,wall)
	for i in 3:
		block(x,y+h/2-i*31,z,r+17,21,145,5,tiles)
	var groups:=floori(r/58)
	for i in groups:
		var b:=x+57*(i-(groups-1)*0.5)
		block(b,y+h*.5-187,z+61,41,131,19,4,INDIGO)
		for j in 4:
			c.emit=0.46
			block(b,y+h*0.5-147-j*28,z+73,26,17,8,2,GLASS if (j+i)%3 else IVORY)
			c.emit=0

func timepiece()->void:
	begin("belfry")
	masonry(0,-29,-32,427,542,BRICK,BRONZE)
	for s:int in [-1,1]:
		var x:=s*164
		block(x,90,7,43,370,139,8,IRON)
		pile(x,319,17,139,6,54,BLUE,5,8)
		bead(Vector3(x,391,18),13,GOLD)
	pile(0,412,0,132,21,173,IRON,3,7)
	bead(Vector3(0,492,0),25,GOLD)
	plate(0,225,0,251,184,179,INDIGO,28)
	plate(0,225,113,66,177,177,GOLD,27)
	plate(0,225,151,35,147,153,IVORY,24)
	for j in 24:
		var a:=j*TAU/24
		var major:=j%2==0
		block(-126*sin(a),225+126*cos(a),174,12 if major else 6,27 if major else 11,11,2,IRON,a)
	begin("minute")
	block(0,51,0,17,173,13,5,IRON)
	plate(0,0,12,24,24,26,BRONZE)
	block(0,115,3,24,24,14,4,INDIGO,PI/4)
	begin("hour")
	block(0,29,0,22,126,15,4,BRICK)
	plate(0,0,12,21,17,19,GOLD,9)
	block(0,72,3,24,24,14,4,BRICK,PI/4)

func shuttle()->void:
	begin("locomotive")
	block(-43,7,0,467,39,156,9,INDIGO)
	block(107,117,-9,151,197,155,13,BRICK)
	block(107,209,-9,178,34,182,7,IRON)
	for s:int in [-1,1]:
		block(107+31*s,142,72,56,85,11,6,INDIGO)
		block(107+31*s,142,79,43,67,13,6,GLASS)
	c.cylinder(Vector3(-112,86,0),83,79,304,BLUE,Vector3(0,0,PI*0.5),12,16)
	for j in 4:
		c.cylinder(Vector3(-232+83*j,86,0),92,91,24,GOLD,Vector3(0,0,PI*0.5),4,16)
	pile(-168,193,0,108,28,21,IRON,4)
	pile(-168,243,0,51,47,37,BRICK,7)
	pile(-168,264,0,17,51,51,GOLD,4)
	pile(-71,169,0,61,24,24,BRONZE,4)
	bead(Vector3(-71,194,0),27,SUN)
	bead(Vector3(-265,106,0),35,LIGHT)
	block(-264,17,0,99,19,171,4,BRONZE,0.82)
	for j in 5:
		var x:=-191+j*79
		plate(x,-4,69,34,44,43,IRON)
		plate(x,-4,89,29,32,31,BRICK)
		plate(x,-4,111,19,17,16,GOLD)
	block(-33,-7,109,325,15,21,4,STEAM)
	begin("coal")
	block(0,53,0,263,112,159,9,BRICK)
	for i in 4:
		var x:=-96+64*i
		plate(x,-4,74,35,43,43,IRON)
		plate(x,-4,92,25,26,21,BRONZE)
		block(x,53,84,38,95,11,4,BRONZE)
		dot(x,117,6,48,38,64,INDIGO,0,9)
	block(0,102,0,277,19,168,3,IRON)
	begin("smoke")
	for j in 5:
		var a:=j*1.257
		dot(38*sin(a),29*cos(a),18*sin(a*2),49,53,49,STEAM.lerp(RIME,j/5.0),0,9)

func sawtooth()->void:
	begin("sawtooth")
	masonry(-37,-124,-61,561,424,BRICK,BRONZE)
	for i in 4:
		var x:=-251+i*144
		block(x,112,-53,137,123,128,9,IRON)
		block(x,209,-53,199,26,156,6,BLUE,0.61)
		plate(x,141,16,27,29,23,GOLD)
		plate(x,141,36,19,19,23,GLASS)
		pile(x+54,225,-127,116+i*61,34,49,IRON,6,13)
		pile(x+54,286+30*i,-127,28,46,46,GOLD,5,13)
		pile(x+54,255+30*i,-127,17,38,42,BRICK,6,13)

func workshop()->void:
	begin("pump")
	masonry(43,-81,-101,431,382,BLUE,BRONZE)
	for i in 3:
		var x:=-193+178*i
		var y:=244+56*sin(i*8.74)
		pile(x,16,0,2*y,91,103,IRON,5,14)
		dot(x,y-11,0,93,76,88,BRONZE,0,13)
		pile(x,y+64,0,69,33,53,IRON,5,12)
		pile(x,y+97,0,18,51,54,BRONZE,2,12)
		for j in 4:
			pile(x,y-69*j,0,31,99,99,GOLD if j==2 else BRONZE,6,12)
		plate(x,y-61,101,41,39,39,INDIGO)
		plate(x,y-61,126,31,31,32,GLASS)
		knot([Vector3(x-42,y-119,74),Vector3(x-52,y-118,166),Vector3(x+47,y-118,161),Vector3(x+55,y-211,161),Vector3(x+55,y-211,41)],[11,11,11,11,11],BRONZE,1,Vector3(0.7,0.7,0),7)

func cylinders()->void:
	begin("blockhead")
	masonry(-104,-155,-181,261,356,IRON,BEAM)
	masonry(142,-114,-33,149,394,BLUE,BRONZE)
	for s:int in [-1,1]:
		block(s*191,176,3,45,641,58,8,IRON,0.087*s)
		for i in 4:
			block(178*s,417-157*i,7,63,38,72,5,BRONZE)
	block(0,461,2,529,77,105,6,IRON)
	for i in 9:
		block((i-4.0)*57,463,69,17,77,11,3,BRONZE,-0.41)
	begin("piston_pair")
	for s:int in [-1,1]:
		pile(s*96,29,0,461,53,53,STEAM,6,11)
		pile(s*96,-123,0,206,81,93,BRONZE,6,14)
		pile(s*96,-232,0,34,91,97,INDIGO,4,14)
		plate(s*96,-124,71,55,26,23,GOLD)
	block(0,-247,0,392,95,186,19,IRON)
	block(0,-278,0,426,35,202,9,BRONZE)

func viaduct()->void:
	begin("tracks")
	for j in 4:
		frame(Vector3((j-1.5)*413,11,0),Vector3.ZERO)
		stones(204,45,11,BRICK,101,BRONZE)
		block(0,214,21,429,22,184,2,IRON)
		block(0,233,38,424,18,185,4,BRONZE)
		for i in 9:
			block((i-4)*46,223,136,18,51,23,3,GOLD)
		for s:int in [-1,1]:
			block(s*127,167,42,24,113,61,3,IRON,0.22*s)
	frame()
	var path:=PackedVector3Array()
	var rr:=PackedFloat32Array()
	for i in 41:
		var theta:=i*TAU/40
		path.append(Vector3(-511*sin(theta),243,329*cos(theta)))
		rr.append(77)
	knot(path,rr,IRON,0.12,Vector3.UP,7)
	for r in [1.12,0.88]:
		for i in path.size():
			var theta:=i*TAU/40
			path[i]=Vector3(-511*sin(theta)*r,254,329*cos(theta)*r)
			rr[i]=9
		knot(path,rr,BRONZE,1,Vector3.UP,6)
