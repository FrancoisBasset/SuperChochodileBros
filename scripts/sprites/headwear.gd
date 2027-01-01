extends SceneTree

## Render the three power-ups independently of the character.

static func helmet()->Clay:
	var c:=Clay.new()
	c.gloss=.25
	c.contacts=[Vector4(0,22,22,9)]
	c.ball(Vector3(0,13,-4),Vector3(26.77,17.41,23.71),Regalia.COAL,Vector3(.34,0,0),24,14)
	c.ball(Vector3(0,15,-5),Vector3(26.66,17.71,24.84),Regalia.TEAL,Vector3(.32,0,0),24,16)
	c.ball(Vector3(0,16.3,-4.3),Vector3(27.27,5.47,26.8),Regalia.METAL,Vector3(-.16,0,0),26,9)
	c.ball(Vector3(0,18.43,-4),Vector3(27.09,4.7,25.8),Regalia.SEA,Vector3(-.16,0,0),26,9)
	c.ball(Vector3(0,18,14.4),Vector3(23.62,3.54,16.82),Regalia.TEAL,Vector3(-.16,0,0),24,9)
	c.contacts=[]
	for i in 3:
		var a:=.66+.53*i
		var point:=Vector3(0,13+17.75*sin(a),-3+23.4*cos(a))
		c.ball(point,Vector3(7.5,4.6,8),Regalia.SEA,Vector3(-a+1.57,0,0))
		c.ball(point+Vector3(0,.8,0),Vector3(6,4.47,7.77),Regalia.METAL,Vector3(-a+1.57,0,0))
	for side:int in [-1,1]:
		var rot:=Vector3(0,.27*side,-.41*side)
		c.ball(Vector3(side*23,8,-3),Vector3(4.99,10.75,8.2),Regalia.SEA,rot)
		c.ball(Vector3(side*26.7,8,-2),Vector3(4.37,7.7,6.53),Regalia.METAL,rot)
		c.ball(Vector3(side*29.6,8,-1),Vector3(2.84,4.4,4.72),Regalia.COAL,rot)
		c.stroke([Vector3(side*14,22,-11),Vector3(side*15.3,25,-13),Vector3(side*21.35,30,-15),Vector3(side*26,36,-19),Vector3(side*28,41.7,-23)],
			[Vector2(3.1,3.2),Vector2(6.7,6.2),Vector2(5.1,4.7),Vector2(2.5,2.4),Vector2.ZERO],Regalia.METAL,Vector3.BACK,12)
	c.cylinder(Vector3(0,25.1,20.44),9.2,9.3,7.5,Regalia.COAL,Regalia.FACE,1.53)
	c.cylinder(Vector3(0,25.1,23.73),8.23,9.1,5.9,Regalia.METAL,Regalia.FACE,1.18)
	c.emit=.71
	c.ball(Vector3(0,25.1,26),Vector3(6.44,6.41,3.63),Regalia.LEMON)
	c.ball(Vector3(-1,26,27),Vector3(4.86,4.86,3.3),Color.WHITE)
	return c

static func diadem()->Clay:
	var c:=Clay.new()
	c.gloss=.36
	c.ball(Vector3(0,13,-6),Vector3(26.55,17.57,24.83),Regalia.ABYSS,Vector3(.32,0,0),25,13)
	c.ball(Vector3(0,16,-7),Vector3(26.14,16.75,24.82),Regalia.POOL,Vector3(.26,0,0),26,14)
	c.ball(Vector3(0,15,-5),Vector3(27.27,5.23,26.6),Regalia.BERRY,Vector3(-.25,0,0),26,8)
	c.ball(Vector3(0,18,-6),Vector3(27.31,4.84,26.7),Regalia.PEARL,Vector3(-.25,0,0),26,8)
	for s:int in [-1,1]:
		var rot:=Vector3(0,.27*s,-.41*s)
		c.ball(Vector3(s*24,9,-4),Vector3(5,11,9),Regalia.ABYSS,rot)
		c.ball(Vector3(s*26.7,9,-4),Vector3(4.4,9,7),Regalia.BERRY,rot)
		c.ball(Vector3(s*29.8,9,-4),Vector3(2.84,5.4,5.4),Regalia.LEMON,rot)
		c.stroke([Vector3(s*24,8,-9),Vector3(s*29,10,-16),Vector3(s*32,15,-22),Vector3(s*33,21,-24)],
			[Vector2(3.4,3.8),Vector2(5.3,7.1),Vector2(2.7,4.1),Vector2.ZERO],Regalia.POOL,Vector3.UP,11)
		c.stroke([Vector3(7*s,22,-4),Vector3(9*s,29,-5),Vector3(16*s,37,-12),Vector3(23*s,38,-18),Vector3(27*s,42,-25)],
			[Vector2(5,4),Vector2(7.5,6.6),Vector2(7.7,7),Vector2(3.9,4),Vector2.ZERO],Regalia.BERRY,Vector3.RIGHT,13)
	Clay.pearl(c,Vector3(0,30,9),11.7)
	Clay.pearl(c,Vector3(-12,33,1),6.6)
	Clay.pearl(c,Vector3(11,28,5),6)
	return c

static func tiara()->Clay:
	var c:=Clay.new()
	c.gloss=.37
	c.ball(Vector3(0,14,-4),Vector3(26.55,14.57,24.83),Regalia.ABYSS,Vector3(.32,0,0),25,13)
	c.ball(Vector3(0,19,-6),Vector3(26.14,13.75,24.82),Regalia.POOL,Vector3(.21,0,0),23,12)
	c.ball(Vector3(0,17,-4),Vector3(28,5.23,26.6),Regalia.PEARL,Vector3(-.25,0,0),26,8)
	c.emit=.21
	for i in 5:
		var theta:=(i-2)*.69
		var p:=Vector3(21*sin(theta),22,18*cos(theta)-5)
		var axis:=Vector3(.59*sin(theta),1,.21*cos(theta))
		var col:=Regalia.PEARL if i%2 else Regalia.POOL
		c.stroke([p,p+axis*11,p+axis*(25-absf(i-2)*4)],[Vector2(7,7),Vector2(10,9),Vector2.ZERO],col,Vector3.FORWARD,6)
		c.ball(p+Vector3(2*sin(theta),-2,7*cos(theta)),Vector3.ONE*5.3,Regalia.METAL)
		c.ball(p+Vector3(5*sin(theta),-2,10*cos(theta)),Vector3.ONE*4.2,Regalia.PEARL)
	return c


func _init()->void:
	_start.call_deferred()

func _start()->void:
	if DisplayServer.get_name()=="headless":
		printerr("Un écran ou un écran virtuel est nécessaire.")
		quit(1)
		return
	var field:=SubViewport.new()
	field.size=Vector2i(512,512)
	field.transparent_bg=true
	field.own_world_3d=true
	field.msaa_3d=Viewport.MSAA_4X
	field.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	root.add_child(field)
	var camera:=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=84.0
	camera.position=Vector3(0,22+sin(.14)*220,cos(.14)*220)
	camera.rotation.x=-.14
	field.add_child(camera)
	var mat:=ShaderMaterial.new()
	mat.shader=Diorama.ENAMEL
	mat.set_shader_parameter("edge",.38)
	var item:=MeshInstance3D.new()
	item.material_override=mat
	field.add_child(item)
	var sheet:=Image.create(768,512,false,Image.FORMAT_RGBA8)
	for i in 3:
		var caps:=[helmet,diadem,tiara]
		item.mesh=caps[i].call().bake()
		for dir in 2:
			item.rotation.y=.843 if dir==0 else .0
			await process_frame
			await RenderingServer.frame_post_draw
			var sprite:=field.get_texture().get_image()
			sprite.convert(Image.FORMAT_RGBA8)
			sprite.resize(256,256,Image.INTERPOLATE_LANCZOS)
			sheet.blit_rect(sprite,Rect2i(0,0,256,256),Vector2i(i,dir)*256)
	var err:=sheet.save_png("res://assets/hero/powers.png")
	print("Coiffes ",error_string(err))
	quit(0 if err==OK else 1)
