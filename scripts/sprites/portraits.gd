extends SceneTree

## Capture HUD portraits, the launcher and the boot splash with the same
## sampler and costume pins as the game. No second rig or separate designs.
## godot --audio-driver Dummy -s scripts/sprites/portraits.gd
## Append -- /tmp/poses to also save a contact sheet for QA.
var view:=SubViewport.new()
var ink:=Ink.new()
var mode:=""
var failures:=0
var actor:=Animator.new()

func _init()->void:
	_start.call_deferred()

func _start()->void:
	if DisplayServer.get_name()=="headless":
		printerr("Un écran ou un écran virtuel est nécessaire.")
		quit(1)
		return
	ink.art=ArtBank.new()
	while not ink.art.poll():await process_frame
	if ink.art.problems:
		printerr(ink.art.problems)
		quit(1)
		return
	view.disable_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_ALWAYS
	view.transparent_bg=true
	root.add_child(view)
	view.add_child(ink)
	ink.draw.connect(_render)
	var portraits:=Image.create(192*Atlas.COSTUMES.size(),384,false,Image.FORMAT_RGBA8)
	for row in 2:
		var prefix:="face" if row==0 else "look"
		for i in Atlas.COSTUMES.size():
			var portrait:=await capture(prefix+str(i),Vector2i(384,384))
			portrait.resize(192,192,Image.INTERPOLATE_LANCZOS)
			portraits.blit_rect(portrait,Rect2i(0,0,192,192),Vector2i(192*i,192*row))
	for y in portraits.get_height():
		for x in portraits.get_width():
			var p:=Vector2(x%192-95.5,y%192-95.5)
			var pixel:=portraits.get_pixel(x,y)
			pixel.a*=1-smoothstep(91,94,p.length())
			portraits.set_pixel(x,y,pixel)
	save(portraits,"res://assets/art/portraits.png")
	var icon:=await capture("launcher",Vector2i(1024,1024))
	icon.convert(Image.FORMAT_RGB8)
	save(icon,"res://assets/hero/icon.png")
	var splash:=await capture("splash",Vector2i(1672,941))
	splash.convert(Image.FORMAT_RGB8)
	save(splash,"res://assets/art/title.png")
	var args:=OS.get_cmdline_user_args()
	if args:
		DirAccess.make_dir_recursive_absolute(args[0])
		var looks:=await capture("looks",Vector2i(228*10,301*6))
		save(looks,args[0].path_join("looks.png"))
	quit(0 if not failures else 1)

func capture(scene:String,dims:Vector2i)->Image:
	mode=scene
	view.size=dims
	ink.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var img:=view.get_texture().get_image()
	img.convert(Image.FORMAT_RGBA8)
	return img

func save(img:Image,path:String)->void:
	var err:=img.save_png(path)
	print(path," ",img.get_size()," ",error_string(err))
	if err!=OK:failures+=1

func _render()->void:
	actor.state="idle"
	actor.power=0
	if mode.begins_with("face") or (mode.begins_with("look") and mode!="looks"):
		var i:=int(mode.substr(4))
		if mode.begins_with("look"):actor.state="look"
		# In the small circular HUD the full eyes, cheeks and hat must fit.
		var zoom:float=[5.87,5.63,5.48,5.54,5.21,5.3,5.48][i]
		var hero_height:=float(ink.art.sheet.height)*zoom
		if actor.state=="look":
			actor.paint(ink,Vector2(192,226+hero_height*.53),0,i,1.0,zoom)
		else:actor.paint(ink,Vector2(167,213+hero_height*.53),0,i,1.0,zoom)
		return
	match mode:
		"looks":
			ink.draw_rect(Rect2(Vector2.ZERO,view.size),Color("294e68"))
			for row in 6:
				actor.state=["idle","idle","look","run","win","fire"][row]
				for i in 10:
					var at:=Vector2(114+228*i,266+301*row)
					ink.shadow(at,101)
					actor.power=maxi(0,i-6)
					actor.paint(ink,at,4,i if i<7 else 0,-1.0 if row==1 else 1.0,2.52)
		"launcher":
			var mid:=Vector2(505,494)
			var box:=Rect2(Vector2.ZERO,Vector2(view.size))
			ink.draw_rect(box,Color("1555bd"))
			ink.glow(mid,684,Color("28fdff"))
			ink.glow(mid-Vector2(0,116),506,Color("ffffbc"))
			for i in 16:
				var a:=TAU*i/16
				ink.draw_polygon(PackedVector2Array([mid,mid+Vector2.from_angle(a)*820,mid+Vector2.from_angle(a+.21)*820]),
					PackedColorArray([Color("fffed4d6"),Color("53dafa20"),Color("71f3ff0b")]))
			ink.icon("star",Vector2(167,299),196,Ink.WHITE,-.32)
			ink.starlet(Vector2(801,199),87,Ink.HONEY,.14)
			ink.starlet(Vector2(801,199),63,Ink.MILK,.14)
			ink.starlet(Vector2(905,279),36,Ink.MILK)
			actor.state="look"
			actor.paint(ink,Vector2(494,1250),0,0,1.0,14.61)
		"splash":
			var dims:=Vector2(view.size)
			ink.cover(ink.art.image_for(0),Rect2(Vector2.ZERO,dims))
			var at:=Vector2(1201,731)
			ink.shadow(at+Vector2(0,54),273,.4)
			ink.glow(at-Vector2(0,317),524,Color("fff2abb0"))
			for i in 9:
				var pos:=at+Vector2.from_angle(-2.87+.34*i)*350-Vector2(0,210)
				ink.starlet(pos,19+i%3*8,Ink.MILK,i*.44)
			ink.icon("star",at-Vector2(316,326),148,Ink.WHITE,-.24)
			ink.icon("shard",at+Vector2(323,-176),98,Ink.WHITE,.38)
			ink.icon("coin",at+Vector2(246,-461),112)
			actor.state="jump"
			actor.paint(ink,at,3,0,-1.0,6.22)
