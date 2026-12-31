extends SceneTree

## Bake the current costume and lighting into tiny portraits once at
## authoring time. No second 3D pass is needed for the heads-up display.
## godot --audio-driver Dummy -s scripts/models/portraits.gd
func _init()->void:
	call_deferred("_start")

func _start()->void:
	if DisplayServer.get_name()=="headless":
		printerr("Lance cet outil avec un écran ou un écran virtuel.")
		quit(1)
		return
	var model:=Ember.new(384)
	root.add_child(model)
	model.msaa_3d=Viewport.MSAA_4X
	var runner:=Runner.new()
	runner.ground=Platform.new({"type":"land","x":0,"y":0,"w":300,"h":118},0)
	var sheet:=Image.create(Atlas.COSTUMES.size()*192,192,false,Image.FORMAT_RGBA8)
	for i in Atlas.COSTUMES.size():
		model.reset()
		model.pose(runner,"idle",21,i,0,21)
		model.turn.rotation.y=0.922
		var lens:Camera3D=model.get_child(0)
		lens.size=91.0
		lens.position.y=65.0+sin(Ember.FOCUS)*220
		lens.position.x=5.0
		await process_frame
		await RenderingServer.frame_post_draw
		var portrait:=model.get_texture().get_image()
		portrait.convert(Image.FORMAT_RGBA8)
		portrait.resize(192,192,Image.INTERPOLATE_LANCZOS)
		for y in 192:
			for x in 192:
				var p:=Vector2(x-95.5,y-95.5)
				var pixel:=portrait.get_pixel(x,y)
				pixel.a*=1-smoothstep(91,94,p.length())
				portrait.set_pixel(x,y,pixel)
		sheet.blit_rect(portrait,Rect2i(0,0,192,192),Vector2i(i*192,0))
	print("Portraits ",error_string(sheet.save_png("res://assets/art/portraits.png")))
	quit()
