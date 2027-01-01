class_name Regalia
extends RefCounted

## Accessories for temporary powers use the same head, spine and joint
## matrices as the costume. Build them lazily on the first transformation.
const COAL:=Color("152449")
const SEA:=Color("068489")
const TEAL:=Color("17d3bf")
const MINT:=Color("a7ffcf")
const LEMON:=Color("fff5a2")
const METAL:=Color("ffb01c")
const BELT:=Color("ad4631")
const MILK:=Color("fff0d4")
const FACE:=Vector3(PI*.5,0,0)

var style:=0
var helms:={}
var packs:={}
var lamp:MeshInstance3D

func dress(body:Ember,h:Runner)->void:
	var choice:=1 if h.shell else 0
	if choice and not helms.has(choice):
		var cap:=helmet()
		helms[choice]=cap.attach(body.head,body.varnish)
		var light:=Clay.new()
		light.emit=.91
		light.ball(Vector3(0,25.4,29.4),Vector3.ONE*6.37,Color.WHITE)
		lamp=light.attach(body.head,body.varnish)
		var shield:=armor()
		packs[choice]=shield.attach(body.back,body.varnish)
	if choice!=style:
		if style:
			helms[style].visible=false
			packs[style].visible=false
		style=choice
		if style:
			helms[style].visible=true
			packs[style].visible=true
	if lamp:lamp.visible=style and h.drilling()
	if body.accessory:body.accessory.visible=style==0
	body.ears.visible=not style and (body.suit<3 or body.suit==5)
	if style:
		var boost:=0.08 if h.drilling() else 0.0
		packs[style].scale=Vector3.ONE*(1.0+boost)
		helms[style].scale=Vector3.ONE*(1.0+boost*.5)

static func helmet()->Clay:
	var c:=Clay.new()
	c.gloss=.25
	c.contacts=[Vector4(0,22,22,9)]
	c.ball(Vector3(0,13,-4),Vector3(26.77,17.41,23.71),COAL,Vector3(.34,0,0),24,14)
	c.ball(Vector3(0,15,-5),Vector3(26.66,17.71,24.84),TEAL,Vector3(.32,0,0),24,16)
	c.ball(Vector3(0,16.3,-4.3),Vector3(27.27,5.47,26.8),METAL,Vector3(-.16,0,0),26,9)
	c.ball(Vector3(0,18.43,-4),Vector3(27.09,4.7,25.8),SEA,Vector3(-.16,0,0),26,9)
	c.ball(Vector3(0,18,14.4),Vector3(23.62,3.54,16.82),TEAL,Vector3(-.16,0,0),24,9)
	c.contacts=[]
	for i in 3:
		var a:=.66+.53*i
		var point:=Vector3(0,13+17.75*sin(a),-3+23.4*cos(a))
		c.ball(point,Vector3(7.5,4.6,8),SEA,Vector3(-a+1.57,0,0))
		c.ball(point+Vector3(0,.8,0),Vector3(6,4.47,7.77),METAL,Vector3(-a+1.57,0,0))
	for side:int in [-1,1]:
		var rot:=Vector3(0,.27*side,-.41*side)
		c.ball(Vector3(side*23,8,-3),Vector3(4.99,10.75,8.2),SEA,rot)
		c.ball(Vector3(side*26.7,8,-2),Vector3(4.37,7.7,6.53),METAL,rot)
		c.ball(Vector3(side*29.6,8,-1),Vector3(2.84,4.4,4.72),COAL,rot)
		c.stroke([Vector3(side*14,22,-11),Vector3(side*15.3,25,-13),Vector3(side*21.35,30,-15),Vector3(side*26,36,-19),Vector3(side*28,41.7,-23)],
			[Vector2(3.1,3.2),Vector2(6.7,6.2),Vector2(5.1,4.7),Vector2(2.5,2.4),Vector2.ZERO],METAL,Vector3.BACK,12)
	c.cylinder(Vector3(0,25.1,20.44),9.2,9.3,7.5,COAL,FACE,1.53)
	c.cylinder(Vector3(0,25.1,23.73),8.23,9.1,5.9,METAL,FACE,1.18)
	c.emit=.71
	c.ball(Vector3(0,25.1,26),Vector3(6.44,6.41,3.63),LEMON)
	c.ball(Vector3(-1,26,27),Vector3(4.86,4.86,3.3),Color.WHITE)
	return c

static func armor()->Clay:
	var c:=Clay.new()
	c.gloss=.28
	c.ball(Vector3(0,11,-14),Vector3(24.4,24.75,15.1),COAL,Vector3(.36,0,0),21,13)
	for i in 4:
		var y:=28-10.0*i
		var k:=1.0-absf(i-1.6)*.094
		var p:=Vector3(0,y,-17.8-4*sin(.94*i))
		var rot:=Vector3(-.07+i*.123,0,0)
		c.ball(p,Vector3(26,9.53,17.75)*k,SEA,rot,19,10,.77)
		c.ball(p+Vector3(0,3,-.6),Vector3(25.4,7.75,17.5)*k,TEAL,rot,19,10,.8)
		for s:int in [-1,1]:
			c.ball(p+Vector3(s*20*k,2,-10.4),Vector3(3.3,3.3,3.1),METAL,Vector3.ZERO,10,6)
	return c
