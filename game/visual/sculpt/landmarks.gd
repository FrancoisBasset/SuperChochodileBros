class_name Landmarks
extends RefCounted

## Each itinerary is read from left to right. The director places its
## landmarks once for the length of the route, in a plane between the
## horizon and the walkable path. They never track a change of heading.
const PARALLAX:=0.498
const VALLEY:=[
	"mofvwp", "fwmfpov", "ovomwpfvo", "bfbwmvpfb", "pvmowppfb", "mpofwpbmv", "wfmbowpfwo", "vpopwfmbvp", "owvbmpfowmp", "mpbf"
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
	var choices:Array=[VALLEY]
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
		var scale:=0.879+0.19*sin(n*37.81)
		var z:=float(-1251+(i%2)*237)
		if x<-margin or x>d.view.x+margin:continue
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
