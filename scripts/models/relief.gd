extends RefCounted

## Authoring units are pixels at the gameplay plane. All turf cross-sections
## include a top at y=0, z=0. Adjacent runs tile at the ends of each section.
const GROUND := 240.0
const LEDGE := 176.0
const H := [
	["b9f646","6bc929","27953c","f5aa55","a85c35","6b3540","f9d782","ed843c"],
	["b7f35c","26bf62","06806d","ae6d41","784735","402943","ca9756","7a4d48"],
	["fff2a1","ffc45e","ed803e","ffab51","be4e2f","893043","ffd674","e39255"],
	["b4faff","7ee4fc","5197f5","9267ea","5445a9","342570","cda9ff","5436bf"],
	["ccff8e","38e7b6","149ea8","5dabc6","2f7894","223873","fff09f","fe856b"],
	["f6ffff","e5faff","8ce7fc","94c5ff","5e7cc7","424577","e0f4ff","88a2e3"],
	["ffefcd","ffe7fc","e294eb","d584ec","9354c3","513588","f8efff","eacafa"],
	["ffe38b","ffa747","e88233","879cb4","464f78","232345","fcd486","48ffff"],
	["ffde76","fb8344","dc3946","805274","573455","301c3f","ff9e44","ed4266"],
	["faffbf","e6aaff","9157fe","926efa","543bc5","2b2160","70e1ff","fec8fc"]
]
const STRIP := [
	Vector3(0,0,-103),Vector3(0,0,-48),Vector3(0,0,9),Vector3(0,-1,36),
	Vector3(0,-4,52),Vector3(0,-10,59),Vector3(0,-17,60),Vector3(0,-24,57),
	Vector3(0,-29,49),Vector3(0,-31,39),Vector3(0,-34,18)
]
var colors: Array[Color]=[]
var w: int
var rng:=RandomNumberGenerator.new()

func _init(world:int)->void:
	w=world
	for name in H[world]:colors.append(Color(name))

func ground(id:int)->ArrayMesh:
	rng.seed=(w+1)*17241+id+140
	var c:=Clay.new()
	var rock:=colors[5]
	c.gloss=0.04
	c.box(Vector3(GROUND/2,-238,-49),Vector3(GROUND+0.12,406,129),0,rock)
	for row in 5:
		var y:=-65.0-row*77
		var amount:=3 if row%2==0 else 4
		var x:=0.0
		for i in amount:
			var width:=minf(rng.randf_range(0.82,1.33)*GROUND/amount,GROUND-x-35.0) if i<amount-1 else GROUND-x
			var h:=rng.randf_range(75,107)
			var r:=rng.randf_range(12,21)
			var loc:=Vector3(x+width/2,y+rng.randf_range(-6,6),rng.randf_range(-16,-9))
			var hue:=colors[3].lerp(colors[4],rng.randf_range(0,0.65))
			hue=hue.lerp(colors[5],clampf(0.04+row*0.19,0.0,0.82))
			c.shade=0.07 if row else 0.11
			var rot:=Vector3(rng.randf_range(-0.2,0),0,rng.randf_range(-0.13,0.13))
			if w==7 or w==2:rot=Vector3.ZERO
			c.box(loc,Vector3(width+1,h,84),minf(width*0.36,r if w!=7 else 5.0),hue,rot,1)
			if row<3:
				_etch(c,loc,width,hue)
			x+=width
	c.shade=0.22
	c.box(Vector3(GROUND/2,-32,-20),Vector3(GROUND,31,135),0,colors[4])
	c.shade=0
	c.gloss=0.11
	_trim(c,GROUND,false,false,id)
	if w in [0,1,4,5]:
		for i in 7:
			var p:=Vector3(15+i*33+rng.randi_range(-4,4),-22-rng.randf_range(3,14),48)
			var l:=rng.randf_range(10,22)
			c.ball(p,Vector3(l+4,l,7),colors[2].lerp(colors[1],0.45),Vector3.ZERO,10,6)
		var x:=rng.randf_range(32,208)
		if w<2 or w==4:
			for i in 5:
				var p:=Vector3(x+sin(i*2.7)*12,-40-rng.randf_range(0,29),45)
				c.ball(p,Vector3(7,14,4),colors[1].lerp(colors[2],rng.randf()),Vector3(rng.randf()*0.22,0,sin(i*2.7)*0.81),8,6)
	elif w in [3,9]:
		for i in 5:
			var pt:=Vector3(22+i*45,-39,40)
			c.box(pt,Vector3(23,23,11),3,colors[0].lerp(colors[2],0.27),Vector3(0,0,0.78),1)
	if w==7:
		for i in 4:
			c.box(Vector3(29+i*60,-17,56),Vector3(27,24,7),2.1,colors[5],Vector3(0,0,0.51),1)
	return c.bake()

func _etch(c: Clay,loc:Vector3,width:float,hue:Color)->void:
	var spot:=loc+Vector3(0,0,43)
	if w in [1,2,7,9]:
		var radius:=14 if w!=7 else 17
		var r:=Vector3.ZERO if w==7 else Vector3(0,0,PI*0.25)
		c.box(spot,Vector3(radius*2,radius*2,4.4),2.1,hue.darkened(0.21),r,1)
		c.box(spot+Vector3(0,0,1),Vector3(radius*1.41,radius*1.41,6),2.7,hue.lightened(0.16),r,1)
		if w==7:c.ball(spot+Vector3(0,0,3.8),Vector3(7,7,4),colors[5],Vector3.ZERO,9,7)
		if w==9:c.ball(spot+Vector3(0,0,3.8),Vector3(5,5,4),colors[6],Vector3.ZERO,9,7)
	elif w in [8,3,5]:
		for j in 3:
			var p:=spot+Vector3(rng.randf_range(-0.24,0.24)*width,rng.randf_range(-25,22),-2)
			c.box(p,Vector3(9,15,8),2.3,hue.lerp(colors[6],rng.randf_range(0.24,0.94)),Vector3(-0.25,0,0.66),1)
	else:
		for j in 3:
			var p:=spot+Vector3(rng.randf_range(-0.25,0.25)*width,rng.randf_range(-25,17),-2.2)
			var r:=rng.randf_range(3.2,9.3)
			c.ball(p,Vector3(r*1.36,r,r*0.76),hue.lerp(colors[6],rng.randf_range(0.05,0.48)),Vector3(0,0,rng.randf_range(-0.4,0.4)),8,5)

func _trim(c:Clay,width:float,left:bool,right:bool,id:int)->void:
	var curve:=[colors[1],colors[1],colors[0].lerp(colors[1],0.45),colors[0],colors[0].lerp(colors[1],0.43),
		colors[1],colors[1],colors[2].lerp(colors[1],0.36),colors[2],colors[2].darkened(0.27),colors[2].darkened(0.43)]
	var start:=c.count()
	var steps:=ceili(width/5)
	var phases:=rng.randf()*TAU
	for i in range(steps+1):
		var x:=i*width/steps
		var end:=maxf(maxf(0,(22-x)/22) if left else 0,maxf(0,(x-width+22)/22) if right else 0)
		var shift:=sin(PI*float(i)/steps)
		var wave:=shift*(sin(x*0.054+phases)*4+sin(x*0.167+1.6*id)*3.1)
		if w==7:wave=0
		for j in STRIP.size():
			var p:Vector3=STRIP[j]
			var upper:Vector3=STRIP[maxi(0,j-1)]
			var lower:Vector3=STRIP[mini(STRIP.size()-1,j+1)]
			var n:=Vector3(0,lower.z-upper.z,upper.y-lower.y).normalized()
			n.x=(end if x>width/2 else -end)*0.84
			p.x=x
			p.z-=end*end*24.0*signf(p.z)
			p.y+=wave*smoothstep(3,8,j)-end*end*7
			var tone:Color=curve[j]
			color_variation(c,p,n,tone,shift*(sin(x*0.051+id)+sin(x*0.1)*0.39))
	c.grid(start,STRIP.size(),steps+1)
	for i in int(width/12):
		var x:=rng.randf_range(9,width-9)
		var z:=rng.randf_range(-80,35)
		var t:=colors[0].lerp(colors[1],rng.randf_range(0.0,1.0))
		if i%2==0:t=t.lerp(colors[2],0.46)
		c.ball(Vector3(x,0.11,z),Vector3(7.7,0.84,5.1),t,Vector3.ZERO,7,4)
	if left or right:
		var n:=Vector3.RIGHT
		for side in [-1,1]:
			if side==1 and not right or side==-1 and not left:continue
			var a:=c.count()
			for ii in STRIP.size():
				var j:=ii if side<0 else STRIP.size()-1-ii
				var p:Vector3=STRIP[j]
				p.z-=24.0*signf(p.z)
				p.x=0 if side<0 else width
				p.y-=7.0
				c.vertex(p,n*side,c.paint(colors[2]))
				c.vertex(Vector3(p.x,-42,0),n*side,c.paint(colors[2]))
			c.grid(a,2,STRIP.size())

func color_variation(c:Clay,p:Vector3,n:Vector3,tone:Color,f:float)->void:
	c.vertex(p,n,c.paint(tone.lerp(Color.WHITE if f>0 else Color.BLACK,absf(f)*0.047)))

func ledge(id:int)->ArrayMesh:
	rng.seed=12131+w*5+id
	var c:=Clay.new()
	c.gloss=0.12
	var mid:=LEDGE/2
	if w in [5,6]:
		for j in 6:
			c.ball(Vector3(17+27*j,-26,0),Vector3(19,23+rng.randf_range(0,17),53),colors[1].lerp(colors[2],rng.randf()),Vector3.ZERO,11,7)
	else:
		c.box(Vector3(mid,-28,-12),Vector3(LEDGE-9,44,114),20,colors[4],Vector3.ZERO)
		for j in 4:
			c.box(Vector3(28+40*j,-38,-14),Vector3(43,27+rng.randf_range(-2,8),97),12,colors[3].lerp(colors[4],rng.randf()),Vector3(0,0,rng.randf_range(-0.16,0.16)),1)
		c.box(Vector3(mid,-43,0),Vector3(90,14,42),6,colors[5])
	_trim(c,LEDGE,true,true,id)
	for j in 4:
		var p:=Vector3(32+j*38,-35,32)
		if w==7 or w==9 or w==3:
			c.box(p,Vector3(11,11,8),2.87,colors[6],Vector3(0,0,PI/4))
		else:
			c.ball(p,Vector3(9,5.36,5.63),colors[6].darkened(0.13),Vector3.ZERO,8,6)
	return c.bake()


func grass(id:int)->ArrayMesh:
	rng.seed=41742+w*51+id*1731
	var c:=Clay.new()
	var stems:=[Color("4cbb28"),Color("35c348"),Color("91ba24"),Color("5af9ff"),Color("ff4e83"),Color("6087e0"),
		Color("ffd1ff"),Color("7e88b1"),Color("ff5948"),Color("f181de")]
	var bright:=[Color("ffe734"),Color("ff646d"),Color("ffb342"),Color("8affff"),Color("ffd19e"),Color("e7fdff"),
		Color("fefcab"),Color("42f1ff"),Color("ffcb42"),Color("6de8ff")]
	var stem:Color=stems[w]
	c.gloss=0.16
	if w in [0,1,2,4,6]:
		for i in 12:
			var a:=i*TAU/12
			var h:=rng.randf_range(7,15)
			var p:=Vector3(sin(a)*14,h*0.49,cos(a)*15)
			c.ball(p,Vector3(4.2,h,4.7),stem.lerp(colors[0],rng.randf_range(0.06,0.41)),Vector3(sin(1.7+a)*0.82,0,-sin(a)*0.88),8,5)
		if id:
			for i in range(2 if id==2 else 1):
				var top:=Vector3(i*29,39-9*i,0)
				var petal:Color=bright[w] if i else (Color("fff9e6") if id==1 else Color("ff6072"))
				c.cylinder(top/2,1.87,2.1,top.y,stem.darkened(0.13),Vector3(0,0,-i*0.83),0,7)
				c.ball(top+Vector3(0,0,2),Vector3(6,6,5.5),Color("ffab0d"),Vector3.ZERO,10,7)
				for j in 6:
					var a:=j*TAU/6
					c.ball(top+Vector3(sin(a)*8,cos(a)*8,0),Vector3(4.8,6,4.63),petal,Vector3(0,0,-a),8,5)
	elif w==7:
		c.box(Vector3(0,5,-11),Vector3(49,12,34),4.6,colors[4])
		for i in 3:
			var y:=rng.randf_range(22,41)
			c.cylinder(Vector3(14*i-14,y/2,-11),5.41,6.42,y,stem)
			c.ball(Vector3(14*i-14,y,-11),Vector3(6,5,6),bright[w],Vector3.ZERO,9,6)
	else:
		for i in 5:
			var a:=sin(i*2.7+id)
			var rot:=Vector3(0,0,a*0.6)
			var p:=Vector3(-a*16,rng.randf_range(3,27),9*cos(i+id))
			c.cylinder(p,1.0,10.69,39.13,stem.lerp(bright[w],rng.randf()),rot,0.1,5)
	return c.bake()

func grove(id:int)->ArrayMesh:
	rng.seed=w*231+id*8212+393
	var c:=Clay.new()
	var base:=Vector3(0,-11,0)
	match w:
		0,1:
			var a:=Color("8dc416") if w==0 else Color("38bd69")
			if id==1:a=Color("31b745") if w==0 else Color("118a64")
			var brown:=Color("b26a38")
			c.gloss=0.048
			c.stroke([base,Vector3(0,12,0),Vector3(9,53,0),Vector3(-9,92,0),Vector3(0,155,0)],
				[Vector2(29,19),Vector2(19,15),Vector2(13,15),Vector2(14,11),Vector2(11,10)],brown)
			for s in [-1,1]:
				c.cylinder(Vector3(35*s,93+14*s,0),7,12,92,brown,Vector3(0,0,-s*0.95),1.2,12)
			c.gloss=0.09
			c.ball(Vector3(0,176,-10),Vector3(91,74,63),a,Vector3.ZERO,20,14)
			c.contacts=[Vector4(0,151,35,90)]
			for j in 13:
				var x:=cos(j*2.41)*74
				var y:=169+53*sin(2.41*j)
				var p:=Vector3(x,y,rng.randf_range(-6,35))
				var r:=rng.randf_range(32,54)
				var tint:=a.lerp(Color("d4f44b") if w==0 else Color("94e34b"),clampf((y-112)/173.0+rng.randf_range(-0.2,0.1),0,1))
				c.ball(p,Vector3(r*1.11,r*1.13,r),tint,Vector3.ZERO,13,9)
			c.contacts=[]
			for i in 8:
				var p:=Vector3(94.0*sin(i*2.46),142.0+89*cos(i*3.59)*cos(i*2.46),61.3+11*cos(i*2.46))
				var color:=Color("ff562f") if id==0 else Color("ffb715")
				c.gloss=0.31
				c.ball(p,Vector3(12,13,13),color,Vector3.ZERO,10,7)
				c.ball(p+Vector3(-5,12,0),Vector3(9,3.8,7.8),Color("3a9938"),Vector3(0,0,-0.45),9,5)
		2:
			var mint:=Color("31b6a0")
			c.ball(Vector3(0,65,0),Vector3(24,92,24),mint,Vector3.ZERO,16,12,0.66)
			for i in [-1,1]:
				var stalk:=Vector3(39*i,69+i*18,0)
				c.cylinder(stalk*0.49+Vector3.UP*18,11,12,47,mint,Vector3(0,0,-i*1.15))
				c.ball(stalk,Vector3(15,35,15),mint,Vector3.ZERO,14,9,0.79)
				c.ball(stalk+Vector3(0,30,0),Vector3(13,11,14),Color("ff5f71"))
			for j in 6:
				c.ball(Vector3(5+10*sin(j),j*21,22),Vector3(2,7,3),Color("afe076"),Vector3.ZERO,8,6)
		4:
			for j in 17:
				var p:=Vector3(rng.randf_range(-64,64),rng.randf_range(8,81),rng.randf_range(-12,12))
				var r:=rng.randf_range(6,16)
				c.ball(p,Vector3(r,p.y*1.12,r),Color("ff587b") if j%2 else Color("ffab5d"),Vector3(0,0,-p.x/169),10,6)
		5,6:
			c.cylinder(Vector3(0,34,0),13,18,89,Color("795048"))
			for i in 3:
				var y:=61+55*i
				var r:=86-15*i
				c.cylinder(Vector3(0,y+22,0),17,r,103,Color("318290") if w==5 else colors[4],Vector3.ZERO,9.7)
				c.cylinder(Vector3(0,y+36,0),7,r*0.93,103,Color("cbe9ff") if w==5 else colors[1],Vector3.ZERO,9.7)
			c.ball(Vector3(0,256,0),Vector3(9,11,9),colors[0])
		7:
			for j in 4:
				var x:=(j-1.5)*37
				var h:=rng.randf_range(74,194)
				c.cylinder(Vector3(x,h/2,0),16,16,h,colors[3])
				c.cylinder(Vector3(x,h,0),21,21,15,colors[1],Vector3.ZERO,1.44)
				c.cylinder(Vector3(x,h+7,0),14,14,3,colors[5])
		_:
			for i in 9:
				var tilt:=rng.randf_range(-0.65,0.65)
				var p:=Vector3(-tilt*97,rng.randf_range(15,70),rng.randf_range(-23,23))
				var a:=Vector3(0,0,tilt)
				var base_r:=rng.randf_range(12,27)
				var color:=colors[1].lerp(colors[4],rng.randf())
				if w==8:color=colors[4].lerp(colors[5],rng.randf())
				c.cylinder(p,base_r,base_r*1.19,p.y*2.7,color,a,1.0,6)
				c.cylinder(p+Basis.from_euler(a)*Vector3.UP*(p.y*1.35+15),1,base_r,33,colors[6],a,0.2,6)
	return c.bake()

func bush(id:int)->ArrayMesh:
	rng.seed=w+id*916
	var c:=Clay.new()
	c.gloss=0.065
	for j in 9:
		var x:=-81.0+j*20.0
		var r:=rng.randf_range(24,40)*(1.12-absf(x)/318)
		var y:=r*(1.07-absf(x)/92.0)+sin(j*3.8)*6
		var hue:=colors[1].lerp(colors[2],rng.randf_range(0.03,0.76))
		if w==7:hue=colors[4]
		c.ball(Vector3(x,y,cos(j*3.8)*19),Vector3(r,r*1.21,r*1.04),hue,Vector3.ZERO,12,7)
		if j%2 and w not in [5,7,8]:
			c.ball(Vector3(x,y+7,37),Vector3(6,6,6),colors[6],Vector3.ZERO,8,5)
	return c.bake()


## Undercuts stop at the entrance to a lower passage. This second tile is
## untrimmed so a large drop won't appear to have a second grass lip.
func cliff()->ArrayMesh:
	rng.seed=(w+1)*19343
	var c:=Clay.new()
	var dark:=colors[5].darkened(0.18)
	c.gloss=.016
	c.box(Vector3(GROUND/2,-206,-55),Vector3(GROUND+0.12,429,122),0,dark)
	for row in 5:
		var y:=-34.0-row*83
		var amount:=3 if row%2==0 else 4
		var x:=0.0
		for i in amount:
			var width:=minf(rng.randf_range(.8,1.21)*GROUND/amount,GROUND-x-35.0) if i<amount-1 else GROUND-x
			var loc:=Vector3(x+width/2,y+rng.randf_range(-6,6),rng.randf_range(-21,-15))
			var hue:=colors[4].lerp(colors[5],rng.randf_range(.41,.89)).darkened(.14)
			c.shade=.11
			var rot:=Vector3(rng.randf_range(-.12,.03),0,rng.randf_range(-.11,.11))
			if w==7 or w==2:rot=Vector3.ZERO
			c.box(loc,Vector3(width+1,rng.randf_range(83,101),85),minf(width*.35,17 if w!=7 else 5),hue,rot,1)
			if not (row+i)%3:_etch(c,loc,width,hue)
			x+=width
	return c.bake()

## Distant ridges silhouette the bases of trees and machinery in parallax.
func ridge()->ArrayMesh:
	var c:=Clay.new()
	c.gloss=.045
	var main:=colors[2] if w in [0,1] else colors[4]
	if w==6:main=colors[1]
	if w==2:main=colors[3]
	if w==4:main=Color("205886")
	if w==5:main=Color("4689b4")
	if w==8:main=Color("74253d")
	c.ball(Vector3(0,-314,0),Vector3(492,330,132),main,Vector3.ZERO,28,17,0.83)
	for k in 6:
		var s:=1 if k%2 else -1
		var p:=Vector3((233.0+62.0*k)*s,-358-22*k,-22*k)
		c.ball(p,Vector3(267,332+sin(k*3.5)*22,129),main.darkened(k*.038),Vector3(0,0,s*.13),18,14)
	return c.bake()
