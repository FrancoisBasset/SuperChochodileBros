class_name TouchCheck
extends RefCounted

## Native integration check for the simulator and desktop. It is activated only
## by a local launch environment variable and never opens the player's profile.
var host:Adventure
var menu:Presentation
var scene:SceneTree
var issues:=PackedStringArray()

func run(app:Adventure) -> void:
	host=app
	menu=app.ui
	scene=app.get_tree()
	host.journal.prefs.rumble=false
	host.journal.prefs.touch=1
	while not app.bank.poll():await scene.process_frame
	await frame()
	await screenshot("title")
	for command in ["begin","play","depart"]:
		if not menu.hits.has(command):
			issues.append("missing button "+command+" @ "+menu.screen)
			finish()
			return
		var point:Vector2=menu.hits[command].get_center()
		touch(4,point,true)
		touch(4,point,false)
		await frame()
	while app.fading:await frame()
	if menu.screen!="play" or not app.adventure:
		issues.append("lost scene after intro")
		finish()
		return
	var game:=app.adventure
	var origin:=game.hero.pos
	# Validate the actual sprite ID in the packaged app, including on iOS.
	# Advance the simulation exactly 600 ticks without depending on the GPU.
	app.set_physics_process(false)
	for i in range(game.hero.idle,599):
		app._physics_process(Runner.STEP)
		app.playfield.trails.step(Runner.STEP)
	await screenshot("profile")
	var actor:=app.playfield.animator
	if actor.state!="idle" or actor.frame!=app.bank.pose("idle"):
		issues.append("pose before ten seconds")
	app._physics_process(Runner.STEP)
	await screenshot("look")
	if game.hero.idle!=600 or actor.state!="look" or actor.frame!=app.bank.pose("look"):
		issues.append("front pose after ten seconds")
	app.set_physics_process(true)
	for key in app.pad.coords:
		var pos:Vector2=app.pad.coords[key]
		var radius:float=app.pad.zones[key]
		if not menu.safe.encloses(Rect2(pos-Vector2.ONE*radius,Vector2.ONE*radius*2)):
			issues.append("unsafe control "+key)
	var buttons:=["right","jump","fire"]
	for i in buttons.size():touch(i,app.pad.coords[buttons[i]],true)
	if app.pad.pointers.size()!=3:issues.append("multitouch")
	var limit:=game.t+17
	while game.t<limit:
		await scene.physics_frame
		if host.ui.screen!="play":
			issues.append("focus lost")
			break
	for i in buttons.size():touch(i,app.pad.coords[buttons[i]],false)
	if game.hero.pos.x<=origin.x or game.hero.pos.y>=origin.y:issues.append("jump and move")
	if game.shots.is_empty():issues.append("fire")
	if actor.state=="look" or game.hero.idle:issues.append("leave idle on touch")
	if not app.pad.pointers.is_empty():issues.append("finger release")
	if app.bank.problems:issues.append("missing assets")
	await screenshot("play")
	finish()

func finish() -> void:
	var result:=FileAccess.open("user://scb-touch-result.txt",FileAccess.WRITE)
	var summary:="TOUCH OK" if not issues else "TOUCH FAILED "+" • ".join(issues)
	var detail:="%s • écran %s • zone sûre %s"%[summary,menu.box,menu.safe]
	print(detail)
	if result:
		result.store_line(detail)
		result.close()
	if OS.has_feature("pc"):host._request_exit(0 if not issues else 1)

func frame() -> void:
	await scene.process_frame
	await RenderingServer.frame_post_draw

func screenshot(label:String) -> void:
	await frame()
	var screen:=scene.root.get_texture().get_image()
	if not screen or screen.save_png("user://scb-touch-"+label+".png")!=OK:
		issues.append("capture "+label)

func touch(finger:int,pos:Vector2,down:bool) -> void:
	var event:=InputEventScreenTouch.new()
	event.index=finger
	event.position=pos
	event.pressed=down
	host._input(event)
