class_name Clay
extends RefCounted

## One batch of coloured surfaces sharing a joint. Y is up, Z points at
## the lens. The generated meshes are immutable and can be instanced.
var _p := PackedVector3Array()
var _n := PackedVector3Array()
var _c := PackedColorArray()
var _u := PackedVector2Array()
var _i := PackedInt32Array()
var frame := Transform3D.IDENTITY
var gloss := 0.13
var emit := 0.0
var shade := 0.0
var contacts: Array[Vector4] = []

func paint(ink: Color) -> Color:
	return Color(ink,emit)

func vertex(p: Vector3,n: Vector3,tone: Color,ao := 0.0) -> void:
	for cast in contacts:
		var ratio := (p-Vector3(cast.x,cast.y,cast.z)).length()/cast.w
		ao+=0.71*(1.0-smoothstep(0.24,1.0,ratio))
	_p.append(frame*p)
	_n.append((frame.basis*n).normalized())
	_c.append(tone)
	_u.append(Vector2(gloss,clampf(shade+ao,0,1)))

func face(a: int,b: int,c: int,d: int) -> void:
	_i.append(a)
	_i.append(c)
	_i.append(b)
	_i.append(b)
	_i.append(c)
	_i.append(d)

func count() -> int:
	return _p.size()

func grid(start: int,w: int,h: int) -> void:
	for y in h-1:
		var j := start+w*y
		for i in w-1:
			face(j+i,j+i+1,j+i+w,j+i+w+1)

func ball(center: Vector3,r: Vector3,color: Color,roll := Vector3.ZERO,sides := 16,rings := 10,cut := 1.0) -> void:
	var j := count()
	var t := paint(color)
	var basis := Basis.from_euler(roll)
	for k in range(rings+1):
		var angle := (float(k)/rings-0.5)*PI
		var m := cos(angle)
		var y := sin(angle)
		for a in range(sides+1):
			var u := a*TAU/sides
			var unit := Vector3(sin(u)*m,y,cos(u)*m)
			var n := unit/r
			if cut!=1.0:
				for j_axis in 3:
					n[j_axis] = signf(unit[j_axis])*pow(absf(unit[j_axis]),2.0-cut)/r[j_axis]
					unit[j_axis] = signf(unit[j_axis])*pow(absf(unit[j_axis]),cut)
			vertex(center+basis*(r*unit),basis*n,t,maxf(0.0,-0.75-y)*0.46)
	grid(j,sides+1,rings+1)

## A curved solid with elliptical cross sections. Each radius pair is in
## the local plane perpendicular to the spine, with its X along 'across'.
func stroke(spine: PackedVector3Array,radii: PackedVector2Array,color: Color,across := Vector3.RIGHT,sides := 16,profile := PackedFloat32Array()) -> void:
	var start := count()
	var t := paint(color)
	var contour := radii.size()
	for i in contour:
		var prev := maxi(0,i-1)
		var follow := mini(contour-1,i+1)
		var delta := spine[follow]-spine[prev]
		var up := delta.normalized()
		var z := across.cross(up).normalized()
		var x := up.cross(z).normalized()
		var tilt := (radii[prev]-radii[follow])/maxf(0.001,delta.length())
		for a in range(sides+1):
			var u := a*TAU/sides
			var dir := Vector2(sin(u),cos(u))
			var v := dir*radii[i]
			var n := x*dir.x*radii[i].y+z*dir.y*radii[i].x+up*(tilt.x*dir.x*dir.x*radii[i].y+tilt.y*dir.y*dir.y*radii[i].x)
			if radii[i].x==0 or radii[i].y==0:n = -up if i==0 else up
			vertex(spine[i]+x*v.x+z*v.y,n,t,profile[i] if profile else 0.0)
	grid(start,sides+1,contour)

func cylinder(center: Vector3,top: float,bottom: float,h: float,color: Color,rotation := Vector3.ZERO,bevel := 0.0,sides := 16) -> void:
	var prev := frame
	frame = frame*Transform3D(Basis.from_euler(rotation),center)
	var r := minf(bevel,minf(top,minf(bottom,h*0.49)))
	var y := h*0.5
	var pts := PackedVector3Array()
	var rr := PackedVector2Array()
	for p: Vector2 in [Vector2(0,-y),Vector2(bottom-r,-y),Vector2(bottom,-y+r),Vector2(top,y-r),Vector2(top-r,y),Vector2(0,y)]:
		pts.append(Vector3(0,p.y,0))
		rr.append(Vector2.ONE*p.x)
	stroke(pts,rr,color,Vector3.RIGHT,sides)
	frame = prev

func box(center: Vector3,size: Vector3,radius: float,color: Color,rotation := Vector3.ZERO,steps := 2) -> void:
	var prev := frame
	frame = frame*Transform3D(Basis.from_euler(rotation),center)
	var half := size*0.5
	var r := minf(half[half.min_axis_index()]-0.0001,radius)
	var t := paint(color)
	var core := half-Vector3.ONE*r
	for axis in 3:
		var x := (axis+1)%3
		var y := (axis+2)%3
		for side in [-1,1]:
			var start := count()
			var w := 2*steps+2 if r>0 else 2
			for b in w:
				for a in w:
					var v := Vector3.ZERO
					v[axis]=half[axis]*side
					v[x]=side*_edge(a,steps,half[x],r)
					v[y]=_edge(b,steps,half[y],r)
					var floor_p := v.clamp(-core,core)
					var n := (v-floor_p).normalized()
					if r<=0:n[axis]=side
					vertex(floor_p+n*r,n,t,maxf(-n.y,0.0)*0.19)
			grid(start,w,w)
	frame = prev

func _edge(i:int,steps:int,h:float,r:float) -> float:
	if r<=0:return h if i else -h
	return h-r+(i-steps-1)*r/steps if i>steps else -h+i*r/steps

func bake() -> ArrayMesh:
	if not count():return null
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = _p
	arrays[Mesh.ARRAY_NORMAL] = _n
	arrays[Mesh.ARRAY_COLOR] = _c
	arrays[Mesh.ARRAY_TEX_UV] = _u
	arrays[Mesh.ARRAY_INDEX] = _i
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,arrays)
	return mesh

func attach(parent: Node3D,mat: Material,at := Vector3.ZERO) -> MeshInstance3D:
	var part := MeshInstance3D.new()
	part.mesh = bake()
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	part.material_override = mat
	parent.add_child(part)
	part.position = at
	return part
