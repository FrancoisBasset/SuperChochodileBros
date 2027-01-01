extends "res://scripts/models/views/studio.gd"

## Architecture anchored at the lintel. Repeated bays span 648 units.
## The pendants pivot from the ceiling. Each exterior also has a travelling
## silhouette on a separate scroll plane behind the gameplay.
const VIOLET:=Color("7940b8")
const NIGHT:=Color("271842")
const LAGOON:=Color("34c3e3")
const BLUE:=Color("334893")
const ICE:=Color("bbf6ff")
const NICKEL:=Color("485083")
const FIRE:=Color("ff5011")
const DUST:=Color("81515b")

func sculpt()->void:
	match world:
		0:apiary()
		1:crown_forest()
		2:souk()
		3:vein()
		4:shipyard()
		5:glacier()
		6:hangar()
		7:foundry()
		8:caldera()
		9:nexus()

func tether(h:float,r:=3.0,tone:=ROOT)->void:
	pile(0,-h*.5,0,h,r,r,tone,0,7)

func band(y:float,h:float,col:Color,z:=0.0)->void:
	block(0,y,z,658,h,84,5,col)

func apiary()->void:
	begin("lining")
	# The comb is set well back from the posts. The den is enclosed.
	for i in 7:
		var col:=ROOT.darkened(.4+.074*sin(i*7.61))
		block(i*98-294,-461,-46,101,1032,52,5,col)
	for i in 7:
		for j in 6:
			var x:=(i-3)*92.64
			var y:=-34-j*107+53*(i%2)
			var m:=cos(i*33.8+j*4.76)
			plate(x,y,-14,18,55,55,BEAM.darkened(.46+.17*m),6)
			plate(x,y,1,16,44,44,ROOT.darkened(.49+.12*m),6)
			if m>.92:
				c.emit=.29
				plate(x,y,12,8,39,39,BRASS,6)
				dot(x-15,y+16,16,8,5,4,LINEN,.52,7)
				c.emit=0
	begin("bays")
	band(131,320,ROOT)
	band(23,61,BEAM,23)
	block(-295,-452,0,74,991,61,8,ROOT,.017)
	block(-295,-404,28,44,846,22,6,BEAM,.017)
	for i in 2:
		var s:=2*i-1
		block(s*212,-89,-22,278,38,51,7,BEAM,s*-.87)
	for j in 3:
		plate(-295,-j*154-80,41,9,10,10,BRASS,8)
	for i in 11:
		var x:=(i-5)*59.13
		var h:=21*(-1 if i%2 else 1)-12
		if i<1:h=41
		plate(x,h,76,44,36,36,SUN,6)
		plate(x,h,98,7,27,26,BRASS.darkened(i*.016),6)
		if i%3==2:
			c.emit=.32
			dot(x,h-42,89,17,51,19,SUN)
			dot(x+5,h-71,105,6,11,3,LIGHT)
			c.emit=0
	begin("pendant")
	tether(88)
	for i in 6:
		dot(0,-76-i*22,0,41+21*sin(.68*i),24,43,Color("f49e26").lerp(LIGHT,i*.12),0,11)
	plate(0,-139,41,11,17,21,ROOT)
	plate(0,-138,46,5,14,14,INK)
	begin("voyager")
	# A balloon held aloft by a giant apple.
	dot(0,0,0,99,114,81,RUBY)
	for s:int in [-1,1]:
		dot(41*s,47,5,67,86,80,CHERRY,s*-.16)
		sleeve(Vector3(81*s,-26,0),Vector3(26*s,-167,1),3,3,LINEN)
		dot(s*14,-149,0,15,20,19,LEAF)
	knot([Vector3(0,88,0),Vector3(1,133,2),Vector3(24,159,9)],[11,7,5],ROOT)
	dot(36,146,7,46,18,14,LIME,.35)
	dot(-46,74,84,17,28,5,PEACH,-.43)
	pile(0,-182,2,47,39,26,STONE,4)
	pile(0,-161,2,18,41,41,BRASS,3)

func crown_forest()->void:
	begin("bays")
	band(110,292,PINE)
	curve([Vector3(-264,-880,0),Vector3(-310,-382,0),Vector3(-257,-149,0),Vector3(-167,-42,0),Vector3(335,95,0)],[66,51,49,72,48],ROOT)
	for i in 7:
		var x:=102*i-305
		var h:=35*cos(i*27.5)
		dot(x,h-24,21,122,91,51,PINE,-.4,8)
		dot(x,h-7,50,98,74,55,LEAF.darkened(i*.046),.3,9)
		for j in 3:
			dot(x+22*j-29,h-29,99,18,58,12,LIME.lerp(PINE,j*.32+.22),.59-j*.39,7)
	curve([Vector3(-290,0,31),Vector3(-170,-117,25),Vector3(41,-163,29),Vector3(276,14,12)],[7,5,4,8],PINE)
	begin("pendant")
	for i in 3:
		var x:=(i-1)*25
		var p:=Vector3(x,-185-27*cos(i*23.4),0)
		sleeve(Vector3.ZERO,p,3,3,PINE)
		for s:int in [-1,1]:
			dot(x+s*9,p.y+23,4,13,28,8,LEAF,s*-.41,7)
			dot(x+s*6,p.y,8,11,23,9,CHERRY,s*.21,8)
		c.emit=.68
		bead(p+Vector3.DOWN*18,9,SUN)
		c.emit=0
	begin("voyager")
	dot(0,0,0,82,47,42,INK,.33)
	dot(44,34,2,35,43,39,TEAL)
	dot(53,38,32,14,14,10,MILK)
	dot(57,34,43,7,7,4,INK)
	oval(Vector3(98,22,0),Vector3(57,28,33),SUN,Vector3(0,0,-.24))
	dot(126,14,8,24,24,28,FIRE)
	for i in 4:
		dot(-36+i*11,39,30+i*3,87,21,13,[INK,BLUE,SEA,TEAL][i],-.41-.15*i,9)
		dot(-92,-26-i*9,8*i,57,9,8,TEAL.darkened(.13*i),.24)
	for i in 3:
		dot(-129+i*36,-98+i*25,1,16,6,12,PEACH,i*.25)

func souk()->void:
	begin("bays")
	band(84,205,DUST)
	band(-18,55,STONE,7)
	band(-36,13,LINEN,13)
	block(-282,-519,0,84,1047,74,5,DUST)
	block(-282,-510,37,44,972,9,3,STONE)
	for j in 6:
		var i:=j*108-270
		var hue:=RUBY if j%2==0 else PEACH
		dot(i,-25,54,60,78,42,hue,0,9)
		pile(i,-88,59,61,47,3,hue,0,7)
		bead(Vector3(i,-121,61),9,SUN,8)
	for j in 4:
		block(-282,-j*141-157,41,42,42,12,4,BRASS,.785)
		block(-282,-j*141-157,51,21,21,12,3,TEAL,.785)
	begin("pendant")
	tether(130)
	pile(0,-134,0,50,7,51,BRASS,3,6)
	c.emit=.65
	pile(0,-185,0,69,38,28,LIGHT,3,6)
	c.emit=0
	for i in 6:
		var a:=TAU*i/6.0
		var d:=Vector3(cos(a),0,sin(a))
		sleeve(d*40+Vector3.DOWN*148,d*31+Vector3.DOWN*218,4,3.5,ROOT,0,6)
	pile(0,-224,0,26,43,5,BRASS,0,6)
	gem(Vector3(0,-247,0),Vector3(10,21,10),TEAL)
	begin("voyager")
	# A solar sail floating across the dunes.
	knot([Vector3(-175,38,0),Vector3(-88,-28,0),Vector3(21,-47,0),Vector3(135,-22,0),Vector3(197,26,0)],[5,26,34,22,4],BRASS,1.31)
	knot([Vector3(-161,37,33),Vector3(-88,-9,33),Vector3(21,-18,33),Vector3(135,0,33),Vector3(195,31,33)],[2,4,5,3,1],LINEN)
	sleeve(Vector3(32,-21,0),Vector3(-16,198,0),6,4,ROOT)
	for j in 6:
		var y:=28+j*28
		var r:=.5+.5*cos(j*.46)
		dot(52*r-7,y,3,68*r,23,25,[LINEN,TEAL,RUBY][j%3],.1,10)
	pile(-69,50,0,96,13,39,TEAL,3)
	plate(-68,102,0,9,22,22,SUN)

func vein()->void:
	begin("bays")
	band(90,209,NIGHT)
	for i in 12:
		var x:=(i-5.5)*55
		var m:=cos(i*841.11)
		var h:=86+53*m
		gem(Vector3(x,43,5),Vector3(98,132,90),BLUE.lerp(VIOLET,.38+m*.31),5)
		gem(Vector3(x,-18,75),Vector3(41,h,46),VIOLET.lerp(LAGOON,.47+m*.4),5,Vector3(.0,.13,m*.36))
		if i%2:gem(Vector3(x+17,18,124),Vector3(32,h*.65,32),ICE.lerp(LAGOON,.36),5,Vector3(.0,.3,.36))
	for i in 8:
		gem(Vector3(-263+29*sin(i*2),-i*139,-36),Vector3(94-i*6,186,58),VIOLET.darkened(.31+i*.041),6,Vector3(.0,0,.37*cos(i*.83)))
	begin("pendant")
	tether(113,2,BLUE)
	for i in 3:
		gem(Vector3((i-1)*23,-152,9),Vector3(16,87-i*6,17),[LAGOON,ICE,VIOLET][i],7,Vector3(0,0,.3*(i-1)))
	pile(0,-95,0,23,19,33,BRASS,3,7)
	begin("voyager")
	# A flock of prismatic bats.
	for j in 3:
		frame(Vector3(j*85-85,41*sin(j*4),j*27),Vector3(0,0,.34*cos(j*2.7)))
		dot(0,0,0,17,29,18,SPACE)
		for s:int in [-1,1]:
			for i in 3:
				gem(Vector3(s*(28+13*i),10+i*7,0),Vector3(11,28+i*8,6),[BLUE,LAGOON,VIOLET][i],4,Vector3(0,0,s*-.7))
			gem(Vector3(s*11,25,0),Vector3(9,19,7),VIOLET,6)
			bead(Vector3(6*s,6,16),4,MINT,6)

func shipyard()->void:
	begin("bays")
	for i in 7:
		block(0,-31+i*31,0,657,29,62,5,ROOT,0)
		block(i*97-291,38,19,95,238,51,6,ROOT.lerp(BEAM,.36+.24*cos(i*24)),.03*sin(i))
	band(-69,44,DUST,7)
	band(-77,12,LINEN,15)
	sleeve(Vector3(-296,-907,0),Vector3(-296,151,0),42,53,ROOT)
	for i in 9:
		pile(-296,-205-16*i,0,15,51,51,STONE,4)
	knot([Vector3(-312,-183,33),Vector3(-131,-92,33),Vector3(0,90,33)],[15,26,27],DUST)
	# A torn trawl net across the keel.
	for i in 8:
		var x:=i*67.0-231
		sleeve(Vector3(x,-61,18),Vector3(x-86,-168-63*sin(i*.41),18),3,3,TEAL,0,5)
		sleeve(Vector3(x-131,-61,18),Vector3(x+2,-168-63*sin(i*.41),18),3,3,TEAL,0,5)
	for i in 6:
		plate(i*101-255,2,71,7,18,18,BRASS)
		plate(i*101-255,2,75,7,13,13,LAGOON)
	begin("pendant")
	tether(137,4,NICKEL)
	plate(0,-118,0,19,22,22,TEAL)
	block(0,-171,0,16,92,16,5,NICKEL)
	block(0,-152,0,91,16,16,3,TEAL)
	curve([Vector3(-64,-179,0),Vector3(0,-222,0),Vector3(64,-179,0)],[5,11,5],TEAL)
	for s:int in [-1,1]:
		gem(Vector3(63*s,-181,0),Vector3(14,22,14),LAGOON,4,Vector3(0,0,-.4*s))
	begin("voyager")
	# A giant lantern fish and its hatchlings.
	for j in 4:
		var r:=1.0 if j==0 else .19
		frame(Vector3(128-j*93,98 if j else 5,0),Vector3(0,0,.14*j))
		dot(0,0,0,112*r,78*r,72*r,LAGOON,.19,11)
		dot(5,-16*r,21*r,102*r,58*r,61*r,ICE,.24,10)
		for s:int in [-1,1]:
			dot(-114*r,25*s*r,0,59*r,19*r,17*r,TEAL,-.71*s,9)
			dot(21*r,53*s*r,0,42*r,19*r,17*r,BLUE,.54*s,9)
		if j==0:
			dot(-18,-31,63,52,22,17,BLUE,.39)
			dot(62,23,52,21,24,17,INK)
			dot(70,32,63,7,8,6,MILK)
			knot([Vector3(44,56,0),Vector3(77,119,0),Vector3(116,119,0),Vector3(149,84,0)],[7,4,2,5],TEAL)
			c.emit=.94
			bead(Vector3(151,74,0),19,LIGHT)
			c.emit=0

func glacier()->void:
	begin("bays")
	band(98,244,BLUE)
	for i in 9:
		var x:=81*i-324
		var d:=cos(i*47.7)
		var y:=d*29-29
		block(x,y+47,14,92,141,78,11,SEA.lerp(ICE,d*.18+.39),.18*d)
		pile(x,y-48,43,99+d*69,33,2,LAGOON,2,6)
		pile(x+28,y-41,68,122-d*61,18,1,ICE,0,5)
		dot(x,y+11,59,61,37,29,SNOW,-.18*d,8)
	for i in 5:
		pile(277,-i*235,0,267,125-i*19,113-i*17,BLUE.lightened(.11*i),3,7)
		pile(277,-i*235-73,0,72,131-i*19,106-i*17,ICE.lerp(LAGOON,.33),7,8)
	begin("pendant")
	tether(93,2.7,ICE)
	for i in 6:
		frame(Vector3(0,-167,0),Vector3(0,0,i*TAU/6.0))
		pile(0,31,0,65,6,9,ICE,1,6)
		for s:int in [-1,1]:
			sleeve(Vector3(0,32,0),Vector3(s*19,56,0),5,4,ICE,0,6)
		gem(Vector3(0,67,0),Vector3(7,11,9),LAGOON)
	plate(0,0,0,17,19,21,LAGOON,6)
	begin("voyager")
	# A small mail plane.
	dot(0,0,0,129,42,37,RUBY,.08)
	dot(24,22,0,57,38,31,LAGOON)
	dot(21,29,9,42,34,27,ICE)
	block(-26,-13,0,176,13,142,4,PEACH,-.04)
	block(-56,-12,71,116,12,44,4,RUBY)
	dot(-104,31,0,21,48,13,RUBY,.33)
	plate(-88,26,12,9,12,13,LIGHT,10)
	dot(113,7,0,19,26,27,DUST)
	dot(129,9,0,5,75,9,BRASS,.11)
	for j in 4:
		dot(-147-j*48,12+6*j,7,28,21-j*3,21,ICE,.13,7)

func hangar()->void:
	begin("bays")
	band(119,260,BLUE)
	band(17,36,BRASS,8)
	band(-11,44,MILK,1)
	band(-32,14,SUN,3)
	pile(-284,-473,0,955,36,66,MILK,7)
	for s:int in [-1,1]:
		var x:=-284+51*s
		dot(x,-59,4,36,39,41,SUN)
		plate(x,-63,49,9,23,24,LINEN)
		plate(x,-67,55,9,14,16,BRASS)
		for j in 4:
			dot(x+(37+j*39)*s,-69,0,73-j*9,21-j*3,26,ICE,s*(.63-j*.11),9)
	pile(-284,-111,0,48,61,51,BRASS,5,11)
	trail(Vector3(-242,-76,39),Vector3(320,-16,11),95,19,[LAGOON,RUBY,SUN,VIOLET],MILK,.91)
	begin("pendant")
	tether(121,3,LINEN)
	for i in 4:
		frame(Vector3(0,-169,0),Vector3(0,0,i*PI*.5))
		block(18,36,0,41,81,18,4,TEAL.lerp(MILK,i*.27),-.31)
		block(10,52,10,9,47,9,2,LINEN,-.31)
	badge(Vector3(0,0,11),16,RUBY)
	begin("voyager")
	# Winged whale.
	dot(15,0,0,142,69,67,BLUE)
	dot(46,-26,21,119,57,51,ICE)
	knot([Vector3(-31,0,0),Vector3(-133,0,0),Vector3(-205,58,0)],[55,31,9],BLUE)
	for s:int in [-1,1]:
		dot(-206+33*s,78,0,57,22,17,LAGOON,.53*s)
	dot(104,0,57,12,17,14,INK)
	dot(105,6,69,4,6,4,MILK)
	for j in 5:
		dot(52-j*11,16,68,4,16,6,MILK,-.18,7)
		dot(-64-j*11,63-j*19,61,103-j*5,31-j*3,24,ICE.lerp(LAGOON,.17*j),-.87+j*.14,9)
	curve([Vector3(35,63,0),Vector3(29,121,0),Vector3(2,151,0),Vector3(-42,151,0)],[14,9,14,5],LAGOON)
	for j in 3:bead(Vector3(7-j*23,174-j*6,7),7+j*3,ICE,7)

func foundry()->void:
	begin("bays")
	band(123,265,NIGHT)
	band(71,119,NICKEL,2)
	band(27,12,BRASS,11)
	band(-23,13,BRASS,12)
	sleeve(Vector3(-327,-9,74),Vector3(327,-9,74),25,25,BEAM,2,9)
	block(284,-461,0,47,971,60,8,NICKEL)
	block(284,-471,29,25,981,18,5,BRASS)
	block(214,-61,-20,211,37,42,4,BRASS,-.74)
	for i in 6:
		plate(282,-i*126-126,37,22,15,19,NICKEL,6)
		plate(282,-i*126-126,53,11,8,11,LAGOON,6)
	for i in 5:
		var x:=i*129-248
		block(x,42,63,38,151,37,6,NICKEL)
		block(x,-9,88,41,82,39,7,BRASS if i%2 else DUST)
		plate(x,-6,111,12,10,12,LIGHT,6)
	begin("pendant")
	tether(124,9,NICKEL)
	sleeve(Vector3(0,-53,0),Vector3(0,-123,0),21,21,BRASS)
	block(0,-154,0,99,36,48,6,NICKEL)
	block(0,-142,0,81,18,53,4,SUN)
	for s:int in [-1,1]:
		knot([Vector3(31*s,-146,0),Vector3(68*s,-213,0),Vector3(34*s,-259,0)],[19,14,1],BRASS,.71,Vector3.BACK,5)
		plate(34*s,-156,23,19,11,13,BLUE,7)
	begin("voyager")
	# Commuter cable car.
	for s:int in [-1,1]:
		sleeve(Vector3(s*89,47,0),Vector3(0,154,2),8,8,BRASS)
		plate(s*31,153,0,22,29,29,NICKEL)
		plate(s*31,153,14,11,14,14,SUN)
	block(0,0,0,239,142,112,22,RUBY)
	block(0,64,0,261,23,138,9,BRASS)
	block(0,-28,3,243,21,118,6,SUN)
	for j in 4:
		var x:=-81+j*54
		block(x,14,49,45,57,43,9,INK)
		block(x,14,67,37,48,19,6,SEA)
		block(x-9,28,75,11,16,7,3,ICE,-.27)
		plate(x,-49,55,9,8,8,LINEN,7)

func caldera()->void:
	begin("bays")
	band(123,282,COAL)
	for i in 9:
		var x:=(i-4)*79
		var m:=cos(i*13.28)
		var h:=-13+46*m
		pile(x,25+h,0,181,54,46,NIGHT,5,6)
		pile(x,-32+h,11,57,48,39,DUST,2,6)
		c.emit=.71
		dot(x,-53+h,0,38,21,41,FIRE,0,8)
		if i%2:
			dot(x,-85+h,0,22,71,29,FIRE,0,8)
			dot(x+3,-128+h,15,12,28,12,SUN,0,8)
		c.emit=0
	for i in 3:
		pile(-312+i*48,-511,0,1117-269*i,56,41,COAL.lightened(i*.06),7,8)
		pile(-312+i*48,-491-i*182,0,16,57,61,FIRE,7,8)
	begin("pendant")
	for j in 8:
		oval(Vector3(0,-j*21,0),Vector3(13 if j%2 else 7,22,12),DUST,Vector3.ZERO,8)
	pile(0,-169,0,71,39,61,NIGHT,5,7)
	pile(0,-206,0,29,69,44,BRASS,4,7)
	c.emit=.73
	dot(0,-213,0,49,39,51,FIRE)
	dot(0,-221,17,35,26,40,SUN)
	begin("voyager")
	# The firebird crosses the sun.
	oval(Vector3.ZERO,Vector3(61,31,21),CHERRY)
	dot(53,26,0,28,26,27,SUN)
	dot(73,24,0,27,11,11,LIGHT,-.21)
	dot(55,36,28,7,7,6,INK)
	for j in 5:
		var hue:Color=[RUBY,FIRE,SUN,PEACH,LIGHT][j]
		dot(-26-j*21,82-j*21,19+j,114,19,15,hue,-1.03+j*.16,9)
		dot(-138+j*17,-61+j*9,7*j,99-j*12,19,18,hue,.45,10)
		c.emit=.39

func nexus()->void:
	begin("bays")
	band(127,266,NIGHT)
	band(12,21,VIOLET,6)
	band(-7,24,DUST,3)
	for i in 12:
		var x:=(i-5.5)*54
		block(x,28,56,51,128+48*cos(i),42,11,NICKEL.lerp(BLUE,.5+.42*cos(i)))
		plate(x,9,77,8,11,12,MINT,8)
		if i%4==0:
			plate(x,-28,86,26,39,39,BRASS)
			plate(x,-28,103,19,31,31,VIOLET)
			gem(Vector3(x,-28,116),Vector3(15,26,11),ICE)
	for i in 14:
		var t:=i*.58
		var y:=-21-67*i
		for s:int in [-1,1]:
			var p:=Vector3(262+53*s*cos(t),y,49*s*sin(t))
			var q:=Vector3(262+53*s*cos(t+.58),y-67,49*s*sin(t+.58))
			sleeve(p,q,13,16,BLUE if s<0 else VIOLET,0,8)
			bead(p,18,MINT if s<0 else Color("f5a1ff"),7)
	begin("pendant")
	tether(127,3,TEAL)
	gem(Vector3(0,-171,0),Vector3(36,47,36),VIOLET)
	for s:int in [-1,1]:
		gem(Vector3(s*26,-159,15),Vector3(15,41,14),LAGOON,5,Vector3(0,0,-.46*s))
	sleeve(Vector3(-29,-129,0),Vector3(29,-214,0),11,9,BRASS)
	dot(0,-174,0,77,6,39,LAGOON,.34,14)
	begin("voyager")
	# Garden in orbit.
	dot(0,0,0,116,76,108,BLUE)
	dot(0,24,0,117,43,111,TEAL)
	pile(0,32,0,29,118,117,LIME,4)
	for j in 4:
		var x:=(j-1.5)*49
		var h:=59+47*sin(j+1)
		pile(x,h*.5+19,0,h,6,9,ROOT)
		dot(x,h+16,4,36,58,27,[VIOLET,RUBY,LEAF,LIME][j],.05,9)
	dot(0,0,0,211,6,158,BRASS,.03,24)
	for j in 6:
		var a:=TAU*j/6.0
		bead(Vector3(197*cos(a),0,153*sin(a)),17,ICE,8)
