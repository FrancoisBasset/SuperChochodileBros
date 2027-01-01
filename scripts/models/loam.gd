extends RefCounted

## Chunks tile in X but the strata, roots and the rippled fringe use different
## wavelengths. Dense colour stays at the walkable edge, fossils sit below it.
const TOP:=Color("d47832")
const RED:=Color("924338")
const BOTTOM:=Color("53284a")
const FRONT:=Vector3(PI*.5,0,0)
const GOLD:=Color("f7ad52")
const STEM:=Color("5bb91a")
const LEAF:=Color("18863d")
const LIGHT:=Color("a7ed2e")
var rng:RandomNumberGenerator
func _init(random:RandomNumberGenerator)->void:
	rng=random

func hue(y:float)->Color:
	return TOP.lerp(RED,smoothstep(0,170,y)).lerp(BOTTOM,smoothstep(120,390,y))

func soil(c:Clay,id:int)->void:
	# Gradually expose bands of ochre and clay as the grass recedes.
	var first:=c.count()
	for j in 17:
		for i in 17:
			var u:=1.0-float(i)/16
			var wave:=sin(TAU*u)
			var v:=float(j)/16
			var x:=240.0*u
			var y:=18+406.0*v+(sin(u*PI)*sin(u*9+j*.03+id)*12+37*wave)*smoothstep(0,3,j)
			var z:=21+cos(j*1.17)*3+wave*4
			var n:=Vector3(sin(u*TAU),cos(j*1.17),11).normalized()
			c.vertex(Vector3(x,-y,z),n,c.paint(hue(y).darkened(.14-.05*cos(j*.68))))
	c.grid(first,17,17)
	for j in 6:
		var x:=0.0
		var amount:=4 if (j+id)%3 else 3
		for i in amount:
			var w:=minf(rng.randf_range(.73,1.26)*240.0/amount,240-x-38*(amount-i-1)) if i<amount-1 else 240-x
			var local:=x+w*.49
			var y:=74+65*j+(24 if j else 10)*sin(local/240*TAU)+rng.randf_range(-7,7)
			var z:=rng.randf_range(-18,-5)
			var r:=rng.randf_range(.04,.18)
			var tone:=hue(y).lightened(rng.randf_range(.00,.09))
			if i:
				var p:=Vector3(x,-y+18,z+39)
				c.ball(p,Vector3(22,21,5),tone.darkened(.13),FRONT*.11,10,6)
			var radius:=Vector3(w*.54,35+rng.randf_range(-7,9),44.0)
			var tilt:=Vector3(rng.randf_range(-.23,-.09),.017,rng.randf_range(-.43,.49))
			c.shade=0.07 if j else .28
			c.ball(Vector3(local,-y,z),radius,tone,tilt,10,8,.56+r)
			if j<4:
				c.shade=.09
				var n:=rng.randi_range(0,5)
				var q:=Vector3(local,-y,z+44)
				if j==1 and i==id%amount and id!=1:
					fossil(c,q)
				else:
					for k in n:
						var p:=q+Vector3(rng.randf_range(-w*.36,w*.3),rng.randf_range(-18,20),0)
						var size:=rng.randf_range(1.81,5.12)
						var pebble:=tone.lerp(GOLD,.23) if k%2 else tone.darkened(.13)
						c.ball(p,Vector3(1.37,1,.95)*size,pebble,Vector3(0,0,sin(k+i)),7,4)
			x+=w
	c.shade=0.0
	# Pale branching roots.
	for j in 2:
		var x:=rng.randf_range(36,185)
		var root:=PackedVector3Array()
		var rr:=PackedVector2Array()
		var h:=rng.randf_range(14,32)
		var dirt:=Color("984633")
		for i in 7:
			var p:=Vector3(x+12*sin(i*.88+j)+3.6*i,-32-i*h,45-i*.46)
			root.append(p)
			rr.append(Vector2.ONE*(6-i))
			if i==2 or i==4:
				var side:=1 if i==4 else -1
				c.stroke([p,p+Vector3(13*side,-11,0),p+Vector3(38*side,-17,-3),p+Vector3(42*side,-26,-4)],
					[Vector2.ONE*3,Vector2.ONE*2.7,Vector2.ONE*1.6,Vector2.ZERO],dirt,Vector3.BACK,5)
		c.stroke(root,rr,dirt,Vector3.BACK,6)

func fossil(c:Clay,q:Vector3)->void:
	var path:=PackedVector3Array()
	var rr:=PackedVector2Array()
	for i in 29:
		var a:=i*.37
		var d:=3.6+i*.582
		path.append(q+Vector3(cos(a)*d,sin(a)*d,3))
		rr.append(Vector2.ONE*(.36+i*.125))
	c.stroke(path,rr,Color("d47b42"),Vector3.BACK,6)
	for i in range(14,29,3):
		c.ball(path[i],Vector3(4,4,4.6)*(i*.036),Color("e59958"),Vector3.ZERO,7,5)

func rim(c:Clay,id:int,short:bool)->void:
	var width:=176.0 if short else 240.0
	c.gloss=.079
	var n:=7 if short else 11
	for i in n:
		var s:=width/n
		var x:=(i+.5)*s
		var phase:=x*.044+id*.41
		var h:=12+sin(phase)*5+rng.randf_range(0,7)
		var y:=-23.0+4*sin(phase)
		var shade:=LEAF.lerp(STEM,rng.randf_range(.14,.46))
		var p:=Vector3(x,y-7,41)
		c.ball(p,Vector3(.88*s,h,12),shade,Vector3(.18,0,.32*sin(phase)),10,7,.8)
		if i<1 or i==n-1 or short and i%2:continue
		var a:=sin(i)*.45
		var q:=p+Vector3(0,-5,9)
		var size:=rng.randf_range(.58,1.24)
		for j in 3:
			var f:=(j-1)*.92+a
			var dir:=Vector3(sin(f),-cos(f),.05)
			var m:=size*12
			c.stroke([q,q+dir*m*.62,q+dir*m*1.39,q+dir*m*2],[Vector2.ONE,Vector2(7,4)*size,Vector2(5,2.4)*size,Vector2.ZERO],shade.lerp(LIGHT,rng.randf_range(.16,.56)),Vector3(dir.y,-dir.x,0),7,[.53,.1,0.,0.])
	# Soft grass tufts break the straight, bright front silhouette.
	for i in 14:
		var x:=rng.randf_range(15,width-15)
		var p:=Vector3(x,-.3,25+rng.randf_range(0,5))
		for j in 3:
			var d:=Vector3((j-1)*4,rng.randf_range(3,8),1)
			c.stroke([p,p+d*.54,p+d],[Vector2(2.1,1.78),Vector2(1.7,1.29),Vector2.ZERO],LIGHT.lerp(STEM,rng.randf()),Vector3.RIGHT,5)
	if short:return
	# Small daisies dripping over the bank.
	var origin:=rng.randf_range(54,187)
	for i in 2:
		var p:=Vector3(origin+17*i,-34+cos(id*1.73+i)*5,57)
		var color:=Color("fff6db") if id!=1 else Color("ffc639")
		for j in 5:
			var a:=j*TAU/5.0
			c.ball(p+Vector3(sin(a)*4.3,cos(a)*4.3,0),Vector3(2.49,4.2,2.1),color,Vector3(0,0,-a),6,4)
		c.ball(p+Vector3(0,0,2.4),Vector3.ONE*3.35,Color("ff9934"),Vector3.ZERO,7,5)
