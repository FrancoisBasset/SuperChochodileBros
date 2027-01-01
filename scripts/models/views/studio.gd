extends "res://scripts/models/masters/carver.gd"

## Sketches are built on a common zero (the skyline of the foothill).
## All fixed parts of one building share a draw call, including the trim.
const ROOT:=Color("763843")
const BEAM:=Color("be623c")
const LINEN:=Color("ffe5ad")
const STONE:=Color("e89352")
const RUBY:=Color("e84436")
const LEAF:=Color("459633")
const LIME:=Color("b1dc2f")
const PINE:=Color("15534d")
const SEA:=Color("2988b4")
const FRESH:=Color("65efee")
const FRONT:=Vector3(PI*0.5,0,0)

func paint(works:Sculpture,w:int)->void:
	library=works
	world=w
	sculpt()
	finish()

func finish()->void:
	if not c:return
	assert(key and not library.meshes.has(key))
	var m:=c.bake()
	assert(m)
	library.meshes[key]=m
	c=null

func begin(label:String)->void:
	finish()
	key=label
	c=Clay.new()
	c.gloss=0.075

func block(x:float,y:float,z:float,width:float,height:float,depth:float,r:float,hue:Color,roll:=0.0)->void:
	c.box(Vector3(x,y,z),Vector3(width,height,depth),r,hue,Vector3(0,0,roll),1)

func pile(x:float,y:float,z:float,h:float,top:float,base:float,tone:Color,bevel:=0.0,sides:=11)->void:
	c.cylinder(Vector3(x,y,z),top,base,h,tone,Vector3.ZERO,bevel,sides)

func plate(x:float,y:float,z:float,d:float,a:float,b:float,tone:Color,sides:=14)->void:
	c.cylinder(Vector3(x,y,z),a,b,d,tone,FRONT,minf(d*.22,3),sides)

func trail(left:Vector3,right:Vector3,sag:float,n:int,palette:Array,rope:=ROOT,extent:=1.0)->void:
	var path:=PackedVector3Array()
	var rr:=PackedFloat32Array()
	for i in n+1:
		var t:=float(i)/n
		path.append(left.lerp(right,t)+Vector3.DOWN*sag*(1-pow(t*2-1,2)))
		rr.append(3*extent)
		if i>0:
			var a:=path[i-1]
			var b:=path[i]
			var p:=a.lerp(b,0.5)
			sleeve(p,p+Vector3((i%3-1)*8,-36,6)*extent,extent*16,0.3,palette[(i-1)%palette.size()],0.0,4)
	knot(path,rr,rope,1,Vector3.BACK,6)

func stones(r:float,w:float,p:int,tone:Color,depth:float,trim:Color)->void:
	for j in p:
		var a:float=lerpf(PI/2,-PI/2,(j+0.5)/p)
		var primary:=j==p/2
		block(-sin(a)*r,r*cos(a),0,TAU*r/(2*p)+4,w*(1.17 if primary else 1.0),depth+(16 if primary else 0),6,trim if primary else tone.darkened(0.046*(j%3)),a)
	for s:int in [-1,1]:
		block(r*s,-16,0,w*1.41,38,depth*1.12,8,trim)
		block(r*s,-323,0,w*1.07,590,depth*0.94,9,tone)
		block(r*s,-101,0,w*1.17,16,depth+6,3,trim)

func knoll(x:float,y:float,z:float,width:float,height:float,palette:Array,tufts:=9)->void:
	var base:=c.frame
	c.frame=base*Transform3D(Basis.IDENTITY,Vector3(x,y,z))
	dot(0,-height,0,width,height+34,108,palette[0],0,22)
	for j in tufts:
		var t:=float(j)/(tufts-1)-0.5
		var b:=0.8+0.38*cos(j*57.4)
		var w:=1.61*width*t
		dot(w,-height+(height+31)*sqrt(1.0-pow(t*1.61,2)),53,width*1.36/tufts,39*b,54,palette[1+j%2],t*-0.21,9)
	c.frame=base

func alpine(x:float,y:float,z:float,h:float,tone:Color,cap:Color)->void:
	pile(x,y+h*0.32,z,0.75*h,h*0.036,h*0.07,ROOT)
	for i in 3:
		var r:=h*(0.24-0.041*i)
		pile(x,y+h*(0.36+i*0.19),z,h*0.43,r*0.16,r,tone,h*0.05)
		pile(x,y+h*(0.38+i*0.19),z,h*0.421,0.0,r*1.12,cap,h*0.052)

func cascade(hue:Color,crest:Color)->void:
	begin("rivulet")
	for i in 4:
		var x:=i*63.0-96
		dot(x,28*cos(i*2.4),0,11+4*sin(i*2.4),31+17*cos(i*3.5),4,crest,0,7)
	begin("cascade")
	c.emit=0.26
	for i in 11:
		var x:=(i-5)*22
		var d:=sin(i*70.0)
		var z:=11*d
		var width:=13.0+4*cos(i*51.0)
		knot([Vector3(x,3,-92),Vector3(x,4,-40),Vector3(x,0,-13),Vector3(x,-18,11+z),Vector3(x,-136,20+z),Vector3(x,-678,23+z)],[14,15,16,15,17,19],hue.lerp(crest,0.18+0.13*d),1,Vector3.RIGHT,7)
		dot(x,-7+6*d,-19,width,21-5*d,27,crest,d,8)
		if i%2:dot(x+6,-23+7*d,2,width,17,18,crest,0,8)

