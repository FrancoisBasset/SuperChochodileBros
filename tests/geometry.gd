extends SceneTree

## Verify winding before using the camera cull during asset production.
const Visibility:=preload("res://scripts/models/visibility.gd")
var checks:=0
var problems:=0

func _init()->void:
	var seed_view:=Vector3(0,sin(Diorama.ANGLE),cos(Diorama.ANGLE))
	check(Visibility.VIEW.distance_to(seed_view)<.0001,"camera angle")
	for tol in [0.0,.38,.55,.80]:
		Clay.tolerance=tol
		for radius in [0.,1.5,4.0,13.]:
			var box:=Clay.new()
			box.box(Vector3.ZERO,Vector3(26.0,51.0,34.0),radius,Color.WHITE)
			inspect(box,"box %.2f %.2f"%[tol,radius])
		var sphere:=Clay.new()
		sphere.ball(Vector3.ZERO,Vector3(14,32,28),Color.WHITE)
		inspect(sphere,"sphere %.2f"%tol)
		var bank:=Sculpture.new()
		bank.meshes.mill=sphere.bake()
		bank.meshes.coin=bank.meshes.mill
		Visibility.trim(bank,"mill")
		Visibility.trim(bank,"coin")
		check(bank.meshes.coin.surface_get_array_index_len(0)==sphere._i.size(),"rotating mesh")
		var data:Array=bank.meshes.mill.surface_get_arrays(0)
		var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
		var tris:PackedInt32Array=data[Mesh.ARRAY_INDEX]
		check(tris.size()<sphere._i.size() and points.size()<sphere._p.size(),"compact")
		for attrib in [Mesh.ARRAY_NORMAL,Mesh.ARRAY_COLOR,Mesh.ARRAY_TEX_UV]:
			check(data[attrib].size()==points.size(),"attribute alignment")
		check(visible(points,tris,seed_view)==visible(sphere._p,sphere._i,seed_view),"preserve all front faces")
	Clay.tolerance=0
	print("GEOMETRY %d checks, %d problems"%[checks,problems])
	quit(1 if problems else 0)

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		printerr("FAIL "+label)
		problems+=1

func inspect(mesh:Clay,label:String)->void:
	for i in range(0,mesh._i.size(),3):
		var a:=mesh._p[mesh._i[i]]
		var b:=mesh._p[mesh._i[i+1]]
		var c:=mesh._p[mesh._i[i+2]]
		check((c-a).cross(b-a).dot(a)>0,label+" winding")

func visible(vertices:PackedVector3Array,indices:PackedInt32Array,lens:Vector3)->int:
	var count:=0
	for i in range(0,indices.size(),3):
		var a:=vertices[indices[i]]
		var b:=vertices[indices[i+1]]
		var c:=vertices[indices[i+2]]
		if (c-a).cross(b-a).dot(lens)>0:count+=1
	return count
