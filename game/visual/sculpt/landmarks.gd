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
const SUMMIT:=[
	"fhcstlkif", "ictklsgfhcslfk", "hlgftskcfil", "gkicfslhgtsk", "tfgisthclkft",
	"ikfigctlgsih", "sithgfklifh", "htlcgkfictsl", "csihtklfgcslift", "ftkc"
]
const HEAVENS:=[
	"sdifbgktmah", "ktgisakdbh", "btskdghma", "tdiskghdbmtik", "akdbsgihdt",
	"gshibmasgkth", "daigbhtksmadkbi", "ifdksaigtbmht", "hmaktdisbfkgsth", "dgms"
]
const STEEL:=[
	"gsptcfobsfg", "fpsoctgfbsp", "cfsbgtpofgsbc", "soptbcgfpstofg", "bfpogstfcbpg",
	"ocbgstpfbsfog", "otgpfsobcftg", "tsgpotcbsftgopt", "cfstobgpsctgbofspc", "ptgb"
]
const PYRE:=[
	"rvcthfoag", "vorhfatgcvr", "cghrtofvac", "fahgvrcthof", "tcgorahfcrvt",
	"hrgfcohtvaghr", "ogrctfahvcro", "ahvctfgrvcohat", "vrgchfoatcvhrfg", "fhct"
]
const ORBIT:=[
	"mksatlecfhm", "akltcsfmeohlam", "thklcmsfecha", "skmflacthsem", "fekhcaoftsmlak",
	"lthmofakshclet", "cfksmkhlaotcfm", "htsamkeoflchtmaske", "cmhfsltaeoktscflmhak", "oamlf"
]
const COURSES:=[VALLEY,CANOPY,CARAVAN,GALLERY,DEPTHS,SUMMIT,HEAVENS,STEEL,PYRE,ORBIT]
var course:=""
var span:=0.0
var world:=-1
var seed_id:=0
var arena_gate:=INF

func prepare(g:Tour)->void:
	world=g.world
	seed_id=g.id
	arena_gate=maxf(g.boss.anchor.x-2010,1950) if g.boss else INF
	course=COURSES[world][seed_id%10]
	var length:=minf(g.stage.goal.x,arena_gate)
	span=maxf(729,PARALLAX*(length-142.0)/(course.length()-1))

func draw(d:Diorama,top:float)->void:
	if course.is_empty():return
	var offset:float=(d.o.x+d.view.x*0.39-142)*PARALLAX-d.view.x*0.39
	var margin:=1350 if world in [5,7] else 924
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
		match world:
			0:_valley(d,code,x,y,z,scale,n)
			1:_canopy(d,code,x,y,z,scale,n)
			2:_desert(d,code,x,y,z,scale,n)
			3:_caves(d,code,x,y,z,scale,n)
			4:_reef(d,code,x,y,z,scale,n)
			5:_summit(d,code,x,y,z,scale,n)
			6:_sky(d,code,x,y,z,scale,n)
			7:_works(d,code,x,y,z,scale,n)
			8:_lava(d,code,x,y,z,scale,n)
			9:_orbit(d,code,x,y,z,scale,n)

func _fall(d:Diorama,x:float,y:float,z:float,s:float,low:=513.0)->void:
	var layer:=Diorama.DISTANCE if world==8 else Diorama.MIDDLE
	d._piece("cascade",x,y,z,Vector3.ONE*s,layer)
	if not d.sparse:
		for j in 3:
			var r:=fposmod(d.time*0.69+j/3.0,1.0)
			var k:=maxf(0.01,sin(r*PI))
			d._piece("rivulet",x,y+(59+low*r*r)*s,z+107*s,Vector3(0.94,k,k)*s,layer,Vector3(-Diorama.ANGLE,0,0))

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

func _summit(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	s*=0.86
	match code:
		"h":d._piece("hostel",x,y+21,z,Vector3.ONE*s,Diorama.MIDDLE)
		"i":d._piece("icefalls",x,y+133,z,Vector3.ONE*s,Diorama.DISTANCE)
		"c":d._piece("chateau",x,y+77,z,Vector3.ONE*s,Diorama.DISTANCE)
		"g":d._piece("ski",x,y+34,z,Vector3.ONE*s,Diorama.MIDDLE)
		"k":d._piece("snowcat",x,y+37,z,Vector3.ONE*s,Diorama.MIDDLE)
		"s","f","l":
			d._piece("group",x,y+45,z,Vector3.ONE*s*(0.78 if code!="f" else 1.21),Diorama.MIDDLE)
			if code!="f":d._piece("grove1",x+97,y+96,z+46,Vector3.ONE*s*1.41,Diorama.MIDDLE,Vector3(0,0.44,0))
		"t":
			y-=63
			d._piece("tower",x,y,z,Vector3.ONE*s,Diorama.DISTANCE)
			var pitch:=0.14
			d._piece("wire",x,y-309*s,z+89,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,0,pitch))
			var u:=sin(t*0.47+n)*702*s
			d._piece("gondola",x+u,y-309*s-u*tan(pitch),z+144,Vector3.ONE*s,Diorama.MIDDLE,Vector3(0,0.21,0.08*sin(t*2.7)))

func _sky(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	s*=0.787
	y-=129+111*cos(n*17.84)+29*sin(t*0.81+n)
	match code:
		"i","f":d._piece("billow",x,y+91,z,Vector3.ONE*s*1.12,Diorama.DISTANCE)
		"g":d._piece("gateway",x,y+84,z,Vector3.ONE*s,Diorama.MIDDLE)
		"s":d._piece("spire",x,y+76,z,Vector3.ONE*s,Diorama.DISTANCE)
		"t":d._piece("sakura",x,y+114,z,Vector3.ONE*s,Diorama.MIDDLE)
		"h":d._piece("lyre",x,y+77,z,Vector3.ONE*s,Diorama.DISTANCE)
		"d":
			x+=131*cos(n+t*0.41)
			d._piece("dirigible",x,y-135*s,z,Vector3.ONE*s,Diorama.MIDDLE)
			d._piece("propeller",x-269*s,y-120*s,z+129*s,Vector3.ONE*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,t*8.46))
		"a":d._piece("ark",x+123*sin(t*0.54+n),y,z,Vector3.ONE*s,Diorama.MIDDLE,Vector3(0,0.22,0.13*sin(t*0.97+n)))
		"m":
			d._piece("billow",x,y+91*s,z-122,Vector3.ONE*s,Diorama.DISTANCE)
			d._piece("mill",x,y+64*s,z,Vector3.ONE*s,Diorama.MIDDLE)
			d._piece("sails",x,y-138*s,z+119,Vector3.ONE*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,t*0.939+n))
		"b","k":
			for j in (1 if d.sparse else 3):
				var u:=float(n)+j*1.14
				var xx:=x+187*cos(t*0.78+u)+109*j-124
				var yy:=y+77*sin(u+t*1.36)-127-j*34
				if code=="b":
					d._piece("balloon",xx,yy+108,z-74*j,Vector3.ONE*s*(0.66+j*0.21),Diorama.MIDDLE,Vector3(0,t*0.66,0.15*sin(t*0.71+u)))
				else:d._piece("kite",xx,yy,z-61*j,Vector3.ONE*s*(0.89-j*0.1),Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0.37,0.4*sin(t*1.71+u)+0.029*j))

func _smoke(d:Diorama,x:float,y:float,z:float,s:float,seed_n:int)->void:
	if d.sparse:return
	for i in 4:
		var r:=fposmod(d.time*.46+seed_n*.7+i*.25,1)
		var k:=maxf(0.01,sin(r*PI))*0.71+0.12
		d._piece("smoke",x+(143*r+18*sin(r*7.9))*s,y-281*r*s,z,Vector3.ONE*k*s,Diorama.DISTANCE)

func _works(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	s*=0.86
	match code:
		"c":
			d._piece("belfry",x,y+43,z,Vector3.ONE*s,Diorama.DISTANCE)
			d._piece("hour",x,y+43-191*s,z+256*s,Vector3.ONE*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,-0.052*t-n*0.52))
			d._piece("minute",x,y+43-191*s,z+223*s,Vector3.ONE*s,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,-0.624*t))
		"b","s":
			d._piece("blockhead",x,y+71,z,Vector3.ONE*s,Diorama.DISTANCE)
			var yy:=y+71-(289+151*cos(2*t+n))*s
			if code=="b":d._piece("piston_pair",x,yy,z+67*s,Vector3.ONE*s,Diorama.MIDDLE)
			else:
				d._piece("cog",x,yy+97*s,z+99,Vector3.ONE*s*1.95,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,t*0.84))
		"t":
			y+=34
			d._piece("tracks",x,y,z,Vector3.ONE*s,Diorama.DISTANCE)
			# Locomotive and tender turn behind each end of the aqueduct.
			var slide:=t*0.34+n*7.56
			var turn:=-atan2(329*sin(slide),511*cos(slide))
			var spin:=Vector3(0,turn,0)
			var origin:=Vector2(x-511*s*sin(slide),y-(274-68*cos(slide))*s-2*cos(t*9.41))
			var zz:=z+329*cos(slide)*s
			d._piece("locomotive",origin.x,origin.y,zz,Vector3.ONE*s*0.68,Diorama.MIDDLE,spin)
			_smoke(d,origin.x-116*s*cos(turn),origin.y-174*s,zz,s*.63,n)
			var u:=slide-0.5
			var rear:=-atan2(329*sin(u),511*cos(u))
			d._piece("coal",x-511*s*sin(u),y-(270-68*cos(u))*s,z+329*cos(u)*s,Vector3.ONE*s*0.63,Diorama.MIDDLE,Vector3(0,rear,0))
		"f":
			d._piece("sawtooth",x,y+8,z,Vector3.ONE*s,Diorama.DISTANCE)
			_smoke(d,x+229*s,y-385*s,z-119,s,n)
			_smoke(d,x-179*s,y-281*s,z-119,s*0.74,n+1)
		"p":d._piece("pump",x,y+47,z,Vector3.ONE*s,Diorama.DISTANCE)
		"o","g":
			d._piece("cog",x,y-193,z,Vector3.ONE*s*2.83,Diorama.DISTANCE,Vector3(-Diorama.ANGLE,0,t*0.58))
			d._piece("cog",x+245*s,y-32,z+42,Vector3.ONE*s*1.7,Diorama.DISTANCE,Vector3(-Diorama.ANGLE,0,-t*0.97))
			if code=="o":d._piece("pump",x-86,y+198,z+169,Vector3.ONE*s,Diorama.MIDDLE)

func _lava(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	s*=0.87
	match code:
		"t":d._piece("totem",x,y+34,z,Vector3.ONE*s,Diorama.DISTANCE)
		"c":d._piece("crags",x,y-11,z,Vector3.ONE*s,Diorama.DISTANCE)
		"g":d._piece("calm",x,y+51,z,Vector3.ONE*s,Diorama.MIDDLE)
		"a":d._piece("fortress",x,y+39,z,Vector3.ONE*s,Diorama.MIDDLE)
		"h":
			d._piece("hearth",x,y-82,z,Vector3.ONE*s,Diorama.MIDDLE)
			_fall(d,x,y-188*s-82,z+132*s,s)
		"v","o":
			d._piece("caldera",x,y+49,z,Vector3.ONE*s,Diorama.DISTANCE)
			if not d.sparse:
				for i in 5:
					var f:=fposmod(t*0.43+n+i*0.2,1.0)
					var k:=maxf(0.01,sin(f*PI))
					d._piece("plume",x-67*f*s,y+42-(281+193*f)*s,z-71,Vector3.ONE*k*s,Diorama.DISTANCE)
					if code=="v":
						var u:=float(i-2)*61
						var fire:=y+16-(238+93*sin(PI*f))*s
						d._piece("slag",x+u*s-25*f,fire,z+45,Vector3.ONE*k*s*0.46,Diorama.MIDDLE)
		"f","r":
			d._piece("bellows",x,y+87,z,Vector3.ONE*s,Diorama.DISTANCE)
			var strike:=pow(0.5+0.5*sin(t*2.7+n),0.4)
			var ty:=y+87-(194+274*strike)*s
			d._piece("hammer",x,ty,z,Vector3.ONE*s,Diorama.DISTANCE)

func _orbit(d:Diorama,code:String,x:float,y:float,z:float,s:float,n:int)->void:
	var t:=d.time
	y-=241+87*sin(t*0.52+n)
	s*=0.69
	var r:=float(n)+t*0.41
	match code:
		"m","h":
			for j in (2 if d.sparse else 5):
				var u:=r+j*2.7
				var xx:=x+cos(u*0.51)*(271+j*39)*s
				var yy:=y+sin(u*0.51)*(423-j*26)*s
				d._piece("meteor",xx,yy,z+72*j,Vector3.ONE*s*(0.6+0.12*j),Diorama.DISTANCE,Vector3(-r,0.6*r,u))
		"a":d._piece("shards",x,y,z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,0.28*sin(t),-0.6))
		"c":d._piece("cruiser",x+153*cos(t*0.72),y,z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,0.15,0.26*sin(t*.71+n)))
		"t":d._piece("station",x,y,z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,0.34*sin(t*0.65),r*.41))
		"k":d._piece("comet",x+218*cos(t*0.65),y+134*cos(t*0.65),z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,0,0.41))
		"e","s":
			d._piece("eclipse",x,y,z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(-Diorama.ANGLE,0,r))
			d._piece("sheath",x,y,z,Vector3.ONE*s*1.52,Diorama.DISTANCE,Vector3(0.25,0,0.42*sin(r*0.87)))
		"f":d._piece("void_hall",x,y+121,z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,r*0.062,-0.23))
		"l","o":
			d._piece("astrolabe",x,y,z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(1.11,0.25*sin(r),r))
			d._piece("astrolabe",x,y,z,Vector3.ONE*s*0.71,Diorama.DISTANCE,Vector3(1.68,0.3,-1.23*r))
			if code=="o":d._piece("iris",x,y,z,Vector3.ONE*s,Diorama.DISTANCE,Vector3(0,sin(r)*0.43,0))
