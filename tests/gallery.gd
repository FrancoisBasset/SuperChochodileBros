extends SceneTree

var bank: ArtBank
var stage: Playfield
var out := "user://captures/"
var sizes := Vector2(1280,720)

func _init() -> void:
	call_deferred("_start")

func _start() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size()>=2:
		out=args[0].trim_suffix("/")+"/"
		sizes=Vector2(args[1].get_slice("x",0).to_int(),args[1].get_slice("x",1).to_int())
	root.size = Vector2i(sizes)
	DirAccess.make_dir_recursive_absolute(out)
	bank=ArtBank.new()
	stage=Playfield.new()
	root.add_child(stage)
	await process_frame
	for i in range(2,args.size()):
		var params:=args[i].split(":")
		var id:=params[0].to_int()
		var marker:=params[1].to_int() if params.size()>1 else 0
		var cycles:=params[2].to_int() if params.size()>2 else 0
		bank.prepare(floori(id/10.0),id%10==9)
		while not bank.poll():await process_frame
		var game:=Tour.new(Route.read(id))
		var pilot:=CampaignPilot.new(game,Route.load_file("res://tests/routes.json")[str(id)])
		stage.bind(game,bank,Journal.new(""),root.get_visible_rect().size)
		while pilot.idx<marker and game.state==Tour.State.PLAY and not pilot.error:
			pilot.update()
		for j in cycles:
			pilot.update()
			stage.motion()
		stage.camera.snap=true
		stage.advance(0.02,root.get_visible_rect().size)
		await process_frame
		await RenderingServer.frame_post_draw
		var image:=root.get_texture().get_image()
		image.save_png(out+args[i].replace(":","-")+".png")
		print("Captured ",args[i]," size ",image.get_size())
	quit()
