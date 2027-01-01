extends SceneTree

## Offscreen test runner. Real campaign replays are drawn via the same game and HUD.
## Example: godot --audio-driver Dummy -s tests/visual.gd -- --out /tmp/frames 0:3:8 9:boss:1
## Each selector denotes level:route-index:ticks or level:boss:phase (zero-based).
var bank:ArtBank
var scene:Playfield
var menu:Presentation
var pad:=Controls.new()
var book:=Journal.new("")
var plans:Dictionary
var saved:=0
var problems:=0
var frames:=0
var out:=""
var scene_size:Vector2
var visited:={}
var start:int
var passages:={}

func _init() -> void:
	call_deferred("_start")

func _start() -> void:
	Engine.max_fps=0
	start=Time.get_ticks_msec()
	var args:=Array(OS.get_cmdline_user_args())
	if args.has("--out"):
		var loc:=args.find("--out")
		out=args[loc+1].trim_suffix("/")+"/"
		DirAccess.make_dir_recursive_absolute(out)
		args.remove_at(loc+1)
		args.remove_at(loc)
	if args.has("--azure"):
		args.erase("--azure")
		passages=Route.load_file("res://tests/azure.json")
	var sweep:=args.has("--sweep")
	args.erase("--sweep")
	if args.has("--touch"):
		book.prefs.touch=1
		args.erase("--touch")
	if args.has("--eco"):
		book.prefs.graphics=Cadence.Preset.BATTERY
		args.erase("--eco")
	if not args:
		for w in 10:
			args.append("%d:3:6"%(10*w))
			for phase in 3:args.append("%d:boss:%d"%[w*10+9,phase])
	plans=Route.load_file("res://tests/routes.json")
	bank=ArtBank.new()
	scene=Playfield.new()
	menu=Presentation.new()
	root.add_child(scene)
	root.add_child(menu)
	menu.setup(bank,book,pad,JSON.parse_string(FileAccess.get_file_as_string(Route.CATALOG)))
	menu.field=scene
	await process_frame
	scene_size=root.get_visible_rect().size
	if sweep:
		for id in 100:
			await exercise(id)
		# Alternate asset families immediately after drawing a frame. The old
		# texture must stay live until the renderer has consumed its draw list.
		for i in [3,83,12,42,90,54,23,61,73,36]:
			await take(i,"1",7,"switch-%02d"%i)
	else:
		for spec in args:
			var parts:PackedStringArray=spec.split(":")
			var id:=parts[0].to_int()
			var mark:=parts[1] if parts.size()>1 else "0"
			var duration:=parts[2].to_int() if parts.size()>2 else 0
			await take(id,mark,duration,spec.replace(":","-"))
	if bank.problems:
		problems+=1
		printerr("FAIL ",bank.problems)
	print("VISUAL ",frames," frames, ",saved," captures, ",visited.size()," levels, ",problems," problems, ",Time.get_ticks_msec()-start," ms")
	quit(1 if problems else 0)

func open_stage(id:int) -> CampaignPilot:
	visited[id]=true
	bank.prepare(id/10,id%10==9)
	while not bank.poll():await process_frame
	var g:=Tour.new(Route.read(id))
	scene.bind(g,bank,book,scene_size)
	menu.game=g
	menu.show_screen("play")
	menu.world=g.world
	menu.index=id
	var markers:Array=plans[str(id)]
	if passages.has(str(id)):markers=markers.slice(0,-1)+passages[str(id)]
	return CampaignPilot.new(g,markers)

func step(pilot:CampaignPilot) -> void:
	pilot.update()
	if pilot.game.events or pilot.game.camera_cut:scene.motion()
	scene.trails.step(Runner.STEP)
	scene.clock=pilot.game.time/60.0
	menu.clock=scene.clock
	scene.camera.follow(pilot.game,scene_size,Runner.STEP,0)
	scene.animator.update(pilot.h,pilot.game.time,pilot.game.state==Tour.State.WON)

func take(id:int,mark:String,delay:int,label:String) -> void:
	var pilot:=await open_stage(id)
	var g:=pilot.game
	var ready:=false
	while g.state==Tour.State.PLAY and not pilot.error and pilot.idx<pilot.plan.size() and g.time<30000:
		if mark=="azu":
			if g.in_room() and g.sanctuary.age>=delay:
				ready=true
				break
		elif mark=="at":
			if g.hero.pos.x>=delay and not g.in_room():
				ready=true
				break
		elif mark=="hunt":
			if g.hunts and g.hunts[0].t+g.hunts[0].off>=delay:
				ready=true
				break
		elif mark in ["lotus","jet"]:
			if (mark=="lotus" and g.hero.bud>=0 and g.hero.bloom_time>=delay) or (mark=="jet" and g.hero.pollen>0 and Runner.FLIGHT-g.hero.pollen>=delay):
				ready=true
				break
		elif mark in Ritual.CLUE:
			if g.boss.locked() and g.boss.ward.kind==mark and g.boss.ward.beat>=delay:
				ready=true
				break
		elif mark in ["align","finish"]:
			if g.boss.aligning():
				var sky:=g.boss.sky
				if (mark=="align" and sky.count==delay and sky.beat>=54 and sky.chime<=13) or (mark=="finish" and sky.finale>0 and sky.finale==delay):
					ready=true
					break
		elif mark=="reflected":
			if g.boss.ward.reflected and g.boss.ward.burst==35-delay:
				ready=true
				break
		elif mark in ["form","defeat","telegraph"]:
			var b:=g.boss
			if b and b.active:
				if mark=="form" and b.phase==delay and b.transition==34:ready=true
				if mark=="defeat" and b.dead and b.tail==delay:ready=true
				if mark=="telegraph" and b.phase==delay and b.timer==33 and not b.transition:ready=true
				if ready:break
		elif mark=="boss":
			var b:=g.boss
			if b and b.phase==delay and b.active and not b.dead and not b.transition and b.timer>=54 and b.open and g.shots.size()>1:
				ready=true
				break
		elif pilot.idx>=mark.to_int():
			if delay==0:
				ready=true
				break
			delay-=1
		step(pilot)
	if not ready or pilot.error:
		printerr("FAIL frame ",label," tick ",g.time," ",pilot.error)
		problems+=1
	await render(label)

func exercise(id:int) -> void:
	var pilot:=await open_stage(id)
	var g:=pilot.game
	var phase:=-1
	var ticks:=0
	while g.state==Tour.State.PLAY and not pilot.error and pilot.idx<pilot.plan.size() and g.time<30000:
		step(pilot)
		ticks+=1
		var seal:=g.boss and g.boss.active and g.boss.phase!=phase and g.boss.open
		if ticks%380==1 or seal or g.camera_cut or g.state==Tour.State.WON:
			if seal:phase=g.boss.phase
			await render("%02d-%05d"%[id,ticks])
	if g.state!=Tour.State.WON or pilot.error or (g.boss and phase!=2):
		printerr("FAIL replay ",id," tick ",ticks," phase ",phase," ",pilot.error)
		problems+=1
	if id%10==9:print("World ",g.world+1," rendered")

func render(label:String) -> void:
	scene.advance(0.0,scene_size)
	menu.tick(0.0)
	await process_frame
	await RenderingServer.frame_post_draw
	frames+=1
	if out:
		var picture:=root.get_texture().get_image()
		if not picture or picture.save_png(out+label+".png")!=OK:
			problems+=1
		else:saved+=1
