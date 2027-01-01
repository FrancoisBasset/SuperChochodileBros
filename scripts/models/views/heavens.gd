extends "res://scripts/models/views/studio.gd"

const IVORY:=Color("ffedc5")
const PEARL:=Color("fff1ed")
const MAUVE:=Color("a588ed")
const IRIS:=Color("765ac4")
const ROSE:=Color("e957a8")
const SAKURA:=Color("ffc7d9")
const HONEY:=Color("ffbf43")
const ROBIN:=Color("2287ad")

func sculpt()->void:
	sanctum()
	balloon()
	hull()
	kites()
	tree()
	harp()

func cloud(x:float,y:float,z:float,r:float,hue:Color)->void:
	dot(x,y-38,z,r,64,126,hue,0,14)
	for j in 9:
		var b:=float(j-4)*0.244
		var h:=59+28*sin(j*6.86)
		var dy:=b*b*-47
		var p:=hue.lerp(PEARL,0.31+0.192*sin(j*7.7))
		dot(x+r*b,y+dy,z+43*sin(j*1.8),r*0.302,h,96,p,0,10)
		dot(x+0.83*r*b,y-63+dy,z+66,r*0.238,h*0.84,59,hue,0,10)
	for j in 3:
		dot(x+r*(j*0.63-0.64),y-159+46*cos(j*13),z-14,57,38,64,hue,0,10)

func sanctum()->void:
	begin("spire")
	cloud(0,0,-94,233,MAUVE)
	pile(0,35,0,48,181,141,IRIS,7,14)
	pile(0,61,0,18,187,189,LINEN,4,14)
	for j in 10:
		var a:=j*TAU/10
		var x:=126*cos(a)
		var z:=126*sin(a)
		pile(x,167,z,209,14,18,PEARL,3,9)
		pile(x,88,z,27,19,24,HONEY,4,9)
		pile(x,254,z,21,24,17,MAUVE,3,9)
	pile(0,272,0,21,164,154,IRIS,3,17)
	pile(0,287,0,23,169,179,HONEY,3,17)
	pile(0,322,0,76,108,193,ROBIN,6,14)
	pile(0,382,0,89,29,133,TEAL,7,14)
	pile(0,433,0,71,2,63,SUN,3,12)
	bead(Vector3(0,466,0),17,HONEY,9)
	for s:int in [-1,1]:
		var x:=s*198
		pile(x,39,0,89,9,13,LINEN,2,9)
		bead(Vector3(x,79,0),23,HONEY,9)
		for j in 4:dot(x+s*(52+30*j),103+46*j,0,139-14*j,17,21,PEARL,-0.61*s,9)
	begin("gateway")
	cloud(0,6,-36,316,SAKURA)
	for s:int in [-1,1]:
		pile(131*s,134,0,302,18,31,RUBY,2,10)
		pile(131*s,27,0,104,39,47,IRIS,3,9)
		pile(131*s,259,0,33,23,26,HONEY,4,9)
	block(0,212,0,364,31,44,4,RUBY)
	block(0,279,0,398,41,61,6,RUBY)
	knot([Vector3(-291,343,0),Vector3(-206,306,0),Vector3.ZERO+Vector3.UP*289,Vector3(206,306,0),Vector3(291,343,0)],[5,26,32,26,5],IRIS,1.42)
	plate(0,234,44,24,41,39,HONEY)
	plate(0,234,57,17,31,32,ROSE)
	for s:int in [-1,1]:
		pile(151*s,181,31,89,2,2,ROOT)
		dot(151*s,143,32,23,34,21,SUN,0,9)

func balloon()->void:
	begin("dirigible")
	dot(0,0,0,301,126,126,PEARL,0,20)
	for j in 9:
		var a:=j*TAU/9.0
		frame(Vector3.ZERO,Vector3(a,0,0))
		dot(0,0,84,301,47,49,ROSE if j%2 else IVORY,0,13)
		dot(-114,0,107,18,46,19,IRIS,0,9)
		dot(109,0,107,18,46,19,IRIS,0,9)
	frame()
	c.cylinder(Vector3(-279,0,0),71,53,43,ROOT,Vector3(0,0,PI*0.5),4)
	for s:int in [-1,1]:
		block(234,84*s,0,146,69,32,16,ROBIN,0.77*s)
		dot(312,94*s,0,74,16,22,LINEN,0.34*s,11)
		sleeve(Vector3(s*144,-89,0),Vector3(s*84,-193,1),6,7,BEAM)
	block(0,-195,0,232,69,137,19,ROOT)
	block(-9,-166,0,256,26,139,11,STONE)
	for j in 5:plate(-80+j*41,-197,67,13,13,13,HONEY,9)
	plate(-278,0,63,38,41,56,SUN)
	begin("propeller")
	for j in 3:
		frame(Vector3.ZERO,Vector3(0,0,j*TAU/3))
		dot(0,52,0,12,51,5,ROBIN,0.13,9)
		dot(-5,83,0,13,9,7,HONEY,0.09,8)
	frame()
	plate(0,0,7,26,18,23,SUN)

func hull()->void:
	begin("ark")
	dot(0,-41,0,244,79,92,IRIS,0,16)
	block(0,-31,0,469,69,156,27,ROOT)
	block(0,-1,0,511,36,184,9,HONEY)
	for i in 9:plate((i-4.0)*41,-48,86,19,13,17,SAKURA,9)
	for s:int in [-1,1]:
		pile(s*96,131,0,272,6,14,BEAM,2,9)
		for j in 3:
			dot((62+j*23)*s,134-12*j,11*j,39,166-15*j,34,TEAL if s==1 else ROSE,-0.23*s,10)
		for j in 4:
			dot((229+j*16)*s,47+43*j,-61,126-j*11,21,41,PEARL,0.56*s,11)
			dot((171+j*14)*s,-39-17*j,89,88-j*9,13,19,MAUVE,0.39*s,9)
	block(0,0,31,132,137,144,31,RUBY)
	plate(0,29,106,38,53,64,SUN)
	plate(0,29,123,24,42,45,ROSE)
	trail(Vector3(-96,294,0),Vector3(96,294,0),46,6,[MILK,RUBY,TEAL])

func kites()->void:
	begin("kite")
	knot([Vector3(0,-239,0),Vector3(-29,-204,0),Vector3(-32,-173,0),Vector3(0,-133,0),Vector3(9,-111,0),Vector3(0,-85,0)],[3,4,4,4,4,5],ROOT)
	for i in 4:
		var x:=[0,5,-11,-31]
		pile(x[i],-103-27*i,0,32,13,2,[ROSE,MILK,TEAL,LIME][i],0,4)
	for j in 2:
		var s:=1-j*2
		sleeve(Vector3.ZERO,Vector3(0,s*97,0),77,0.2,ROSE if j else SUN,0,4)
		block(0,0,52,8,212,8,2,LINEN,0.72*s)
		block(0,0,56,237,7,8,2,BEAM,0.13*s)
	plate(0,0,71,16,22,24,TEAL)

func tree()->void:
	begin("sakura")
	cloud(-37,-31,0,266,MAUVE)
	knot([Vector3(0,-99,0),Vector3(0,73,0),Vector3(-89,154,0),Vector3(-33,236,0),Vector3(43,311,0)],[72,53,41,31,27],ROOT)
	for j in 5:
		var x:=(j-2.0)*119
		var h:=325-0.0026*x*x
		knot([Vector3(-29,121,0),Vector3(0.61*x,165,0),Vector3(x,h,0)],[41,19,13],ROOT)
		dot(x,h,-23,109,91,92,ROSE,0,10)
		dot(x-51,h+33,0,88,82,83,SAKURA,0,10)
		for i in 4:
			dot(x+(i-1.5)*42,h+61*sin(i*1.43+j*14),39,67,59,61,SAKURA.lerp(ROSE,0.13*i),0,9)
	begin("billow")
	cloud(0,-51,0,369,Color("d9b2f6"))
	cloud(-26,0,79,243,PEARL)

func harp()->void:
	begin("lyre")
	cloud(6,-33,0,284,MAUVE)
	pile(0,19,0,63,102,122,IRIS,7)
	for s:int in [-1,1]:
		knot([Vector3(0,34,0),Vector3(129*s,81,0),Vector3(186*s,166,0),Vector3(142*s,279,0),Vector3(159*s,351,0),Vector3(201*s,381,0)],[33,36,44,21,15,4],HONEY,0.87)
		plate(167*s,182,54,24,38,39,IRIS)
		plate(167*s,182,69,16,27,31,TEAL)
	block(0,275,0,317,21,31,7,BEAM)
	for i in 9:
		var x:=(i-4.0)*31
		pile(x,162,0,217,5,5,PEARL)
		bead(Vector3(x,262,0),9,ROSE,8)
