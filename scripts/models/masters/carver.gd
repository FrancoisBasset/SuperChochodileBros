extends RefCounted

## Authoring helpers. These scripts run once, at bake time. The game loads
## a mesh per pivot and a parent-ordered list of joints for each form.
const INK:=Color("281432")
const SUN:=Color("ffa716")
const BRASS:=Color("c25b13")
const LIGHT:=Color("fff45c")
const MILK:=Color("fff2d5")
const SNOW:=Color("fffbfa")
const CHERRY:=Color("ff153d")
const COAL:=Color("110b22")
const MINT:=Color("23ffd5")
const TEAL:=Color("08abb2")
const SPACE:=Color("412163")
const PEACH:=Color("ffba7d")
var c:Clay
var library:=Sculpture.new()
var joints:Array=[]
var world:int
var form:int
var key:=""
var parent:=""
var pivot:=Vector3.ZERO
var index:={}
var faces:=0

func create(w:int)->Sculpture:
	world=w
	for i in (3 if w==9 else 1):
		form=i
		joints=[]
		index={}
		faces=0
		sculpt()
		close()
		library.forms.append(joints)
		print("   %d/%d   %d joints    %d triangles"%[w,i,joints.size(),faces])
	return library

func sculpt()->void:
	pass

func joint(name:String,at:Vector3,owner:="body")->void:
	close()
	assert(not index.has(name))
	assert(name=="body" or index.has(owner))
	c=Clay.new()
	key=name
	parent=owner
	pivot=at

func close()->void:
	if key=="" or not c:return
	var mesh:=c.bake()
	assert(mesh)
	faces+=mesh.surface_get_array_index_len(0)/3
	library.meshes[str(form)+key]=mesh
	var prev:int=-1 if key=="body" else index[parent]
	index[key]=joints.size()
	joints.append([key,prev,pivot])
	key=""
	c=null

func frame(at:=Vector3.ZERO,rot:=Vector3.ZERO)->void:
	c.frame=Transform3D(Basis.from_euler(rot),at)

func bead(p:Vector3,r:float,hue:Color,sides:=11)->void:
	c.ball(p,Vector3.ONE*r,hue,Vector3.ZERO,sides,maxi(5,sides*2/3))

func oval(p:Vector3,r:Vector3,hue:Color,rot:=Vector3.ZERO,faces_count:=16,cut:=1.0)->void:
	c.ball(p,r,hue,rot,faces_count,maxi(6,faces_count*2/3),cut)

func dot(x:float,y:float,z:float,a:float,b:float,d:float,hue:Color,tilt:=0.0,facets:=13)->void:
	oval(Vector3(x,y,z),Vector3(a,b,d),hue,Vector3(0,0,tilt),facets)

func sleeve(a:Vector3,b:Vector3,r1:float,r2:float,hue:Color,bevel:=0.0,sides:=14)->void:
	var v:=b-a
	c.cylinder((a+b)*0.5,r2,r1,v.length(),hue,Quaternion(Vector3.UP,v.normalized()).get_euler(),bevel,sides)

func knot(points:PackedVector3Array,radii:PackedFloat32Array,hue:Color,depth:=1.0,axis:=Vector3.BACK,sides:=10)->void:
	var rr:=PackedVector2Array()
	for radius in radii:rr.append(Vector2(radius*depth,radius))
	c.stroke(points,rr,hue,axis,sides)

## Interpolate curved spines before sending them to the surface builder.
func curve(points:PackedVector3Array,radii:PackedFloat32Array,hue:Color,depth:=1.0,axis:=Vector3.BACK,sides:=11)->void:
	var path:=PackedVector3Array()
	var rr:=PackedFloat32Array()
	for i in points.size()-1:
		var j:=maxi(0,i-1)
		var k:=mini(i+2,points.size()-1)
		path.append(points[i])
		path.append(points[i].cubic_interpolate(points[i+1],points[j],points[k],0.5))
		rr.append(radii[i])
		rr.append(lerpf(radii[i],radii[i+1],0.5))
	path.append(points[-1])
	rr.append(radii[-1])
	knot(path,rr,hue,depth,axis,sides)

func gem(p:Vector3,r:Vector3,hue:Color,sides:=7,rot:=Vector3.ZERO)->void:
	var prev:=c.frame
	var shine:=c.gloss
	var light:=c.emit
	c.frame=prev*Transform3D(Basis.from_euler(rot),p)
	c.gloss=0.65
	c.emit=0.23
	var o:=Vector3(0,r.y*0.21,0)
	sleeve(Vector3(0,-r.y,0),o,0.3,r.x,hue.darkened(0.23),0,sides)
	sleeve(o,Vector3(0,r.y,0),r.x,0.25,hue,0,sides)
	c.emit=0.78
	sleeve(o+Vector3(-r.x*0.31,0,r.x*0.88),Vector3(-r.x*0.1,r.y*0.87,0.22*r.x),r.z,0.17,hue.lightened(0.6),0,4)
	c.frame=prev
	c.emit=light
	c.gloss=shine

func badge(p:Vector3,r:float,hue:Color)->void:
	var prev:=c.frame
	c.frame=prev*Transform3D(Basis.IDENTITY,p)
	c.gloss=0.46
	sleeve(Vector3(0,0,-0.41*r),Vector3(0,0,0.25*r),1.08*r,r,BRASS,0.13*r,20)
	sleeve(Vector3.ZERO,Vector3(0,0,0.39*r),r,0.87*r,SUN,0.12*r,20)
	oval(Vector3(0,0,0.33*r),Vector3(0.72,0.72,0.46)*r,hue)
	c.emit=0.89
	oval(Vector3(-0.2,0.32,0.68)*r,Vector3(0.25,0.16,0.07)*r,SNOW)
	c.frame=prev
	c.gloss=0.15
	c.emit=0

func crown(p:Vector3,r:float,h:float,tilt:float,hue:=CHERRY)->void:
	var prev:=c.frame
	c.frame=prev*Transform3D(Basis.from_euler(Vector3(0,0.43,tilt)),p)
	c.gloss=0.47
	c.cylinder(Vector3(0,h*0.25,0),r*1.1,r,h*0.64,SUN,Vector3.ZERO,2,24)
	c.cylinder(Vector3.ZERO,r*1.1,r*1.13,h*0.23,BRASS,Vector3.ZERO,2,24)
	c.cylinder(Vector3(0,h*0.09,0),r*1.13,r*1.12,h*0.13,LIGHT,Vector3.ZERO,1.3,24)
	for i in 6:
		var rot:=Basis(Vector3.UP,i*TAU/6.0)
		var pin:=rot*Vector3(0,h*0.32,r*0.85)
		var end:=rot*Vector3(0,h*(1.17 if i%2 else 1.0),r*1.24)
		sleeve(pin,end,r*0.54,1.33,SUN,1.26,6)
		bead(end,r*0.16,SUN)
		var frame0:=c.frame
		c.frame=frame0*Transform3D(rot,Vector3.ZERO)
		gem(Vector3(0,h*0.435,1.105*r),Vector3(0.226*r,h*0.27,0.041*r),hue)
		c.frame=frame0
	c.frame=prev
	c.gloss=0.15
	c.emit=0

func eyes(separation:float,y:float,z:float,size:float,iris:Color,brow:Color,angle:=0.4,wild:=false)->void:
	var start:=c.frame
	for side in [-1,1]:
		var s:=float(side)
		var basis:=Basis(Vector3.UP,0.29*s)*Basis(Vector3.BACK,angle*s)
		c.frame=start*Transform3D(basis.scaled_local(Vector3.ONE*size),Vector3(s*separation,y,z))
		c.gloss=0.03
		c.emit=0.08
		dot(0,0,0,16.9,13,7.44,INK)
		c.emit=0.72 if wild else 0.41
		dot(0,-0.42,1.41,15.46,11.55,7.09,iris if wild else SNOW)
		c.emit=0.24
		dot(-s*4,0.5,7.58,7.9,10,3.8,INK)
		if not wild:
			c.emit=0.44
			dot(-s*4,-0.27,8.64,6.6,8.25,3.81,iris)
		c.emit=0.16
		dot(-s*4,1.37,10.5,4.89,6.7,2.4,COAL)
		c.emit=1
		dot(-s*4-2.67,1.27,12.65,2.27,2.1,1.1,SNOW,0,10)
		c.emit=0.0
		c.gloss=0.14
		dot(1.05*s,9.34,6.12,21,5.92,6.27,brow,0,16)
		c.frame=start

func paw(hue:Color,s:int,scale:=1.0,claws:=false)->void:
	var prev:=c.frame
	var pivot0:=c.frame
	pivot0.basis=pivot0.basis.scaled_local(Vector3.ONE*scale)
	c.frame=pivot0
	oval(Vector3.ZERO,Vector3(22,20,20),hue,Vector3.ZERO,14,0.81)
	for i in range(-1,2):
		dot(7*s,-4+i*10.4,12,16,7.76,9,hue,0,11)
		if claws:sleeve(Vector3(s*2,i*10.4-5,16),Vector3(-s*4,i*10.4-11,28),6.23,0.31,MILK,1.4,9)
	oval(Vector3(-10*s,4,19),Vector3(8.76,12.5,9),hue,Vector3(0.15,0,-s*0.42),12)
	c.frame=prev

func plumes(p:Vector3,tip:Vector3,spread:float,thick:float,hue:Color,axis:=Vector3.BACK)->void:
	var diff:=tip-p
	var k:=diff.cross(axis).normalized()
	var slope:=minf(10.0,spread*0.53)
	knot([p,p+diff*0.3+k*slope,p+diff*0.55+k*slope,p+diff*0.85+k*slope*0.58,tip],[spread*0.42,spread,spread*0.87,spread*0.4,0.0],hue,thick,axis,9)

