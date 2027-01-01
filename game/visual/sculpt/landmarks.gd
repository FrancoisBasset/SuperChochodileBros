class_name Landmarks
extends RefCounted

## Each itinerary is read from left to right. The director places its
## landmarks once for the length of the route, in a plane between the
## horizon and the walkable path. They never track a change of heading.
const PARALLAX:=0.498
const VALLEY:=[
	"mofvwp", "fwmfpov", "ovomwpfvo", "bfbwmvpfb", "pvmowppfb", "mpofwpbmv", "wfmbowpfwo", "vpopwfmbvp", "owvbmpfowmp", "mpbf"
]
const CANOPY:=[
	"twabfvmbt", "vmfbaftwvb", "wtwmvfbatw", "fmbawfvabt", "baftbwmvbaft",
	"bwtmfavwbt", "mwtbvaftbwma", "afbbftmwavbf", "fvwtmbafvmwtf", "mvat"
]
const CARAVAN:=[
	"doamrcspv", "amrcspoavds", "socmvapdro", "mvadosmpcvsm", "scoavprmdrsp",
	"pdoravscpom", "rsocdamrpcvo", "ocapsvmdoacr", "rcspvadsrpvcm", "pacvs"
]
const GALLERY:=[
	"gbftvlpmgf", "ftmglpbgvft", "tmvfbpgtmgvp", "lpmgfvtlbmpg", "bgpfvmgbtvft",
	"tvglmpbvgptf", "mtlpgfbvtgm", "pgvptmflbpgft", "bmpgfvtgpblpmftg", "vmfb"
]
const DEPTHS:=[
	"tjafpnrwm", "frjnfwktjraf", "wtrkfjpawmkn", "tnjpmrawwtm", "rkwfratjpnmr",
	"jfmtnawpjrkw", "pfrmwjktpnnr", "nfmwjktnafpm", "mfatrfwkpjnrmtf", "jtmr"
]
var course:=""
var span:=0.0
var world:=-1
var seed_id:=0
var arena_gate:=INF

func prepare(g:Tour)->void:
	world=g.world
	seed_id=g.id
	arena_gate=maxf(g.boss.anchor.x-2010,1950) if g.boss else INF
	var choices:Array=[VALLEY,CANOPY,CARAVAN,GALLERY,DEPTHS]
	if world>=choices.size():
		course=""
		return
	course=choices[world][seed_id%10]
	var length:=minf(g.stage.goal.x,arena_gate)
	span=maxf(729,PARALLAX*(length-142.0)/(course.length()-1))

func draw(d:Diorama,top:float)->void:
	if course.is_empty():return
	var offset:float=(d.o.x+d.view.x*0.39-142)*PARALLAX-d.view.x*0.39
	var margin:=913
	var start:=maxi(0,floori((offset-margin)/span))
	var end:=mini(course.length(),ceili((offset+d.view.x+margin)/span)+1)
	for i in range(start,end):
		var n:=i+seed_id*13
		var code:=course[i]
		var x:=i*span-offset+114*sin(n*14.77)
		var y:=top+16+42*sin(n*56.1)
		var scale:=0.879+0.19*sin(n*37.81+n%13*3.643)
		var z:=float(-1251+(i%2)*237)
		if x<-margin or x>d.view.x+margin:continue
		if world==1:_canopy(d,code,x,y,z,scale,n)
		if world==2:_desert(d,code,x,y,z,scale,n)
		if world==3:_caves(d,code,x,y,z,scale,n)
		if world==4:_reef(d,code,x,y,z,scale,n)
		if world==0:_valley(d,code,x,y,z,scale,n)

func _fall(d:Diorama,x:float,y:float,z:float,s:float,low:=513.0)->void:
	d._piece("cascade",x,y,z,Vector3.ONE*s,Diorama.MIDDLE)
	if not d.sparse:
		for j in 3:
			var r:=fposmod(d.time*0.69+j/3.0,1.0)
			var k:=sin(r*PI)
			d._piece("rivulet",x,y+(59+low*r*r)*s,z+107*s,Vector3(0.94,k,k)*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,0))

func _valley(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	if n==0:
		x-=209
		y-=32
	match code:
		"m":
			d._piece("hill",x,y+97*s,z-104,Vector3(1,0.85,1)*s,Diorama.MIDDLE)
			d._piece("mill",x,y,z,Vector3.ONE*s,Diorama.MIDDLE)
			d._piece("sails",x,y-202*s,z+113*s,Vector3.ONE*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,t*0.54+n*0.95+0.69))
		"w":
			y-=87
			d._piece("sluice",x,y,z,Vector3.ONE*s,Diorama.MIDDLE)
			_fall(d,x,y-74*s,z+66*s,s)
			d._piece("paddles",x+86*s,y+53*s,z+268*s,Vector3.ONE*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,-t*0.86))
		"p":
			d._piece("passage",x,y+12,z,Vector3.ONE*s,Diorama.MIDDLE)
		"f":
			d._piece("orchids",x,y+11,z,Vector3.ONE*s,Diorama.MIDDLE,Vector3(0,0,0.031*sin(t*1.7)))
		"o":
			d._piece("orchard",x,y+36,z,Vector3.ONE*s,Diorama.DISTANCE)
		"v":
			d._piece("hamlet",x,y+38,z,Vector3.ONE*minf(s,0.83),Diorama.MIDDLE)
		"b":
			d._piece("apiary",x,y-49,z,Vector3.ONE*s,Diorama.MIDDLE)
	if not d.sparse and code in ["o","m","f"] and n%3!=1:
		d._piece("balloon",x+446+73*sin(t*0.31+n),y-368+18*sin(t*0.71+n),-1731,Vector3.ONE*0.44,Diorama.MIDDLE,Vector3(0,t*0.24,0.14*sin(t*1.28)))

func _canopy(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	s*=0.86
	match code:
		"t":
			d._piece("banyan",x,y,z,Vector3.ONE*s,Diorama.DISTANCE)
		"w":
			d._piece("canyon",x,y+55*s,z,Vector3.ONE*s,Diorama.MIDDLE)
			_fall(d,x,y-177*s,z+58*s,s*1.18)
		"m":d._piece("temple",x,y+43,z,Vector3.ONE*s,Diorama.MIDDLE)
		"v":d._piece("outpost",x,y+35,z,Vector3.ONE*s,Diorama.MIDDLE)
		"a":d._piece("mask",x,y+43,z,Vector3.ONE*s,Diorama.MIDDLE)
		"f":d._piece("fruit",x,y+42,z,Vector3.ONE*s,Diorama.MIDDLE,Vector3(0,0,0.07*sin(t*1.4+n)))
		"b":
			d._piece("banyan",x-67,y-187,z,Vector3.ONE*s*1.62,Diorama.DISTANCE)
			d._piece("grove0",x+88,y+67,z+231,Vector3.ONE*s*1.36,Diorama.MIDDLE)
			d._piece("ridge",x+89,y+55,z+86,Vector3.ONE*s*1.6,Diorama.MIDDLE)

func _desert(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	s*=0.977
	y-=84
	match code:
		"v":d._piece("citadel",x,y+34,z,Vector3.ONE*s,Diorama.DISTANCE)
		"a":d._piece("scarab",x,y+43,z,Vector3.ONE*s,Diorama.MIDDLE)
		"s":d._piece("sandstone",x,y+86,z,Vector3.ONE*s,Diorama.MIDDLE)
		"m":d._piece("souk",x,y+39,z,Vector3.ONE*s,Diorama.MIDDLE)
		"o":d._piece("oasis",x,y+75,z,Vector3.ONE*s,Diorama.MIDDLE,Vector3(0,0,0.023*sin(n+t*2)))
		"p":d._piece("pyramids",x,y+63,z,Vector3.ONE*s,Diorama.MIDDLE)
		"c":
			d._piece("cadran",x,y-102*s,z,Vector3.ONE*s,Diorama.MIDDLE)
			d._piece("dial",x,y-102*s,z+140*s,Vector3.ONE*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,-0.41*t+n))
		"r","d":
			d._piece("sandstone",x+217,y+47,z-309,Vector3(1.58,0.99,1)*s,Diorama.DISTANCE)
			if code=="r":
				d._piece("ridge",x,y-19,z,Vector3.ONE*s*1.41,Diorama.MIDDLE)
				d._piece("grove1",x,y-11,z+127,Vector3.ONE*s*1.6,Diorama.MIDDLE)

func _caves(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	s*=0.86
	match code:
		"g":d._piece("gallery",x,y-41,z,Vector3.ONE*s,Diorama.DISTANCE)
		"f":d._piece("mushrooms",x,y-63,z,Vector3.ONE*s,Diorama.MIDDLE)
		"m":d._piece("ore",x,y+21,z,Vector3.ONE*s,Diorama.DISTANCE)
		"t":
			d._piece("stalactites",x,y-294,z,Vector3.ONE*s,Diorama.MIDDLE)
			d._piece("ridge",x,y+60,z,Vector3.ONE*s,Diorama.DISTANCE)
		"p":d._piece("prisms",x,y+24,z,Vector3.ONE*s,Diorama.DISTANCE)
		"v":d._piece("ore",x,y+117,z,Vector3.ONE*s*1.35,Diorama.DISTANCE)
		"b":
			d._piece("beacon",x,y-62,z,Vector3.ONE*s,Diorama.MIDDLE)
			d._piece("bead",x,y-62-(251+17*sin(t*2))*s,z+66,Vector3.ONE*s,Diorama.MIDDLE,Vector3(0,t*1.11,0))
		"l":
			d._piece("lift_bridge",x,y+18,z,Vector3.ONE*s,Diorama.MIDDLE)
			d._piece("cabin",x,y+(73+179*sin(t*1.24+n))*s,z+92,Vector3.ONE*s,Diorama.MIDDLE)

func _reef(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	match code:
		"p":d._piece("pharos",x,y+75,z,Vector3.ONE*s*0.93,Diorama.DISTANCE)
		"n":d._piece("nautilus",x,y+51,z,Vector3.ONE*s,Diorama.MIDDLE)
		"w":d._piece("wreck",x,y+8,z,Vector3.ONE*s*0.8,Diorama.MIDDLE)
		"f","k":
			d._piece("forest",x,y+81,z,Vector3.ONE*s*(1.16 if code=="f" else 0.81),Diorama.MIDDLE,Vector3(0,0,sin(t+n)*0.084))
		"a","t":d._piece("sunken",x,y+(57 if code=="a" else 0),z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,0,-0.36 if code=="a" else 0.0))
		"j":
			for i in (1 if d.sparse else 3):
				var u:=t*2.39+n+i
				var xx:=x-i*146*s+36*sin(u*0.48)
				var yy:=y-(229-82*i+19*sin(u)+51*sin(t*0.653+n))*s
				var k:=s*(0.78-i*0.18)
				d._piece("jelly",xx,yy,z+54*i,Vector3(1+0.12*cos(u),1-0.1*cos(u),1)*k,Diorama.DISTANCE)
				d._piece("tendrils",xx,yy,z+54*i,Vector3(1.0,1.0-0.14*cos(u-0.6),1)*k,Diorama.DISTANCE,Vector3(0,0,0.3*sin(u*0.87)))
		"m","r":
			var q:=t*1.72+n
			var yy:=y-(284+59*sin(q*0.44)+22*sin(q))*s
			var xx:=x+183*sin(t*0.36)
			var yaw:=0.12+0.29*sin(q*0.33)
			var spin:=Vector3(-0.31,yaw,0.17*cos(q*0.41))
			d._piece("manta",xx,yy,z,Vector3.ONE*s,Diorama.DISTANCE,spin)
			for side:int in [-1,1]:
				var wave:=Basis(Vector3.RIGHT,side*(0.14-0.55*sin(q)))
				var orientation:=Basis.from_euler(spin)*wave
				d._piece("flipper",xx,yy,z,Vector3(1,1,side)*s,Diorama.DISTANCE,orientation.get_euler())
