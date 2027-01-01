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
const PEARL:=Color("d8fbff")
const POOL:=Color("27d9ff")
const BERRY:=Color("fc5fb2")
const ABYSS:=Color("323298")
const FACE:=Vector3(PI*.5,0,0)

var style:=0
var helms:={}
var packs:={}
var lamp:MeshInstance3D

func dress(body:Ember,h:Runner)->void:
	var choice:=1 if h.shell else (2 if h.suds else (3 if h.rime else 0))
	if choice and not helms.has(choice):
		var cap:=helmet() if choice==1 else (diadem() if choice==2 else tiara())
		helms[choice]=cap.attach(body.head,body.varnish)
		if choice==1:
			var light:=Clay.new()
			light.emit=.91
			light.ball(Vector3(0,25.4,29.4),Vector3.ONE*6.37,Color.WHITE)
			lamp=light.attach(body.head,body.varnish)
		var shield:=armor() if choice==1 else (flippers() if choice==2 else stole())
		packs[choice]=shield.attach(body.back,body.varnish)
	if choice!=style:
		if style:
			helms[style].visible=false
			packs[style].visible=false
		style=choice
		if style:
			helms[style].visible=true
			packs[style].visible=true
	if lamp:lamp.visible=style==1 and h.drilling()
	if body.accessory:body.accessory.visible=style==0
	body.ears.visible=not style and (body.suit<3 or body.suit==5)
	if style:
		var boost:=.08 if h.drilling() else (h.charge*.004 if style==2 else 0.0)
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

## Pearl divers carry a finned reservoir. The glass bubbles on the
## crown and tanks visibly inflate while the breath is held.
static func diadem()->Clay:
	var c:=Clay.new()
	c.gloss=.36
	c.ball(Vector3(0,13,-6),Vector3(26.55,17.57,24.83),ABYSS,Vector3(.32,0,0),25,13)
	c.ball(Vector3(0,16,-7),Vector3(26.14,16.75,24.82),POOL,Vector3(.26,0,0),26,14)
	c.ball(Vector3(0,15,-5),Vector3(27.27,5.23,26.6),BERRY,Vector3(-.25,0,0),26,8)
	c.ball(Vector3(0,18,-6),Vector3(27.31,4.84,26.7),PEARL,Vector3(-.25,0,0),26,8)
	for s:int in [-1,1]:
		var rot:=Vector3(0,.27*s,-.41*s)
		c.ball(Vector3(s*24,9,-4),Vector3(5,11,9),ABYSS,rot)
		c.ball(Vector3(s*26.7,9,-4),Vector3(4.4,9,7),BERRY,rot)
		c.ball(Vector3(s*29.8,9,-4),Vector3(2.84,5.4,5.4),LEMON,rot)
		c.stroke([Vector3(s*24,8,-9),Vector3(s*29,10,-16),Vector3(s*32,15,-22),Vector3(s*33,21,-24)],
			[Vector2(3.4,3.8),Vector2(5.3,7.1),Vector2(2.7,4.1),Vector2.ZERO],POOL,Vector3.UP,11)
		c.stroke([Vector3(7*s,22,-4),Vector3(9*s,29,-5),Vector3(16*s,37,-12),Vector3(23*s,38,-18),Vector3(27*s,42,-25)],
			[Vector2(5,4),Vector2(7.5,6.6),Vector2(7.7,7),Vector2(3.9,4),Vector2.ZERO],BERRY,Vector3.RIGHT,13)
	pearl(c,Vector3(0,30,9),11.7)
	pearl(c,Vector3(-12,33,1),6.6)
	pearl(c,Vector3(11,28,5),6)
	return c

static func pearl(c:Clay,at:Vector3,r:float)->void:
	var old:=c.emit
	c.emit=.13
	c.ball(at,Vector3.ONE*r,ABYSS)
	c.ball(at+Vector3.UP*r*.13,Vector3.ONE*r*.96,POOL)
	c.emit=.77
	c.ball(at+Vector3(-.42,.57,.53)*r,Vector3(.29,.29,.27)*r,Color.WHITE,Vector3.ZERO,10,7)
	c.ball(at+Vector3(.64,-.42,.39)*r,Vector3(.27,.2,.26)*r,Color("ffbaff"),Vector3.ZERO,10,6)
	c.emit=old

static func flippers()->Clay:
	var c:=Clay.new()
	c.gloss=.44
	c.ball(Vector3(0,13,-14),Vector3(21,21.5,12),ABYSS,Vector3(.35,0,0))
	for side:int in [-1,1]:
		var d:=Vector3(side*12.6,13,-21)
		var r:=Vector3(.34,0,.24*side)
		c.ball(d,Vector3(11.4,21.9,12.4),ABYSS,r,20,10)
		c.ball(d+Vector3(0,.5,-2.5),Vector3(11.6,20.8,12),POOL,r,20,12)
		c.ball(d+Vector3(0,-1,-1.6),Vector3(12.6,5.2,13.4),BERRY,r)
		c.ball(d+Vector3(.4,1,-1.8),Vector3(12.9,2.4,13.7),PEARL,r)
		pearl(c,d+Vector3(-side*4,20,5),6.8)
	return c

static func tiara()->Clay:
	var c:=Clay.new()
	c.gloss=.37
	c.ball(Vector3(0,14,-4),Vector3(26.55,14.57,24.83),ABYSS,Vector3(.32,0,0),25,13)
	c.ball(Vector3(0,19,-6),Vector3(26.14,13.75,24.82),POOL,Vector3(.21,0,0),23,12)
	c.ball(Vector3(0,17,-4),Vector3(28,5.23,26.6),PEARL,Vector3(-.25,0,0),26,8)
	c.emit=.21
	for i in 5:
		var theta:=(i-2)*.69
		var p:=Vector3(21*sin(theta),22,18*cos(theta)-5)
		var axis:=Vector3(.59*sin(theta),1,.21*cos(theta))
		var col:=PEARL if i%2 else POOL
		c.stroke([p,p+axis*11,p+axis*(25-absf(i-2)*4)],[Vector2(7,7),Vector2(10,9),Vector2.ZERO],col,Vector3.FORWARD,6)
		c.ball(p+Vector3(2*sin(theta),-2,7*cos(theta)),Vector3.ONE*5.3,METAL)
		c.ball(p+Vector3(5*sin(theta),-2,10*cos(theta)),Vector3.ONE*4.2,PEARL)
	return c

static func stole()->Clay:
	var c:=Clay.new()
	c.gloss=.26
	c.ball(Vector3(0,9,-14),Vector3(19,15,12),ABYSS)
	for s:int in [-1,1]:
		var root:=Vector3(s*5,12,-16)
		for j in 3:
			var offset:=Vector3(s*(18+j*6),13-16*j,-26+j*5)
			c.stroke([root,root+offset*.55,root+offset],[Vector2(5,3),Vector2(12,6),Vector2.ZERO],PEARL if j==1 else POOL,Vector3.UP,7)
	return c

static func flake(c:Ink,p:Vector2,r:float,hue:Color=Color.WHITE,rot:=0.0)->void:
	for j in 6:
		var a:=Vector2.from_angle(j*TAU/6+rot)*r
		c.draw_line(p,p+a,hue,r*.13,true)
		var b:=p+a*.53
		for k:int in [-1,1]:
			c.draw_line(b,b+a.rotated(.93*k)*.32,hue,r*.1,true)
		c.draw_circle(p+a,r*.11,hue,true,-1,true)
