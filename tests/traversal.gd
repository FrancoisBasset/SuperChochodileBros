extends SceneTree

## Play the whole campaign via Adventure._input. A separate simulation tells
## the pilot when to press each control. Menus always receive touch events.
## Use --keyboard, --joypad or --stick to change the in-level input device.
## The test accelerates physics by advancing several fixed steps per redraw.
const INPUTS := ["left","right","up","down","jump","fire","use"]
const KEYS := [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SPACE,KEY_F,KEY_E]
const BUTTONS := [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_A,JOY_BUTTON_X,JOY_BUTTON_Y]
var device:="touch"
var events_sent:=0
var stick_events:=0
var app:Adventure
var menu:Presentation
var plans:Dictionary
var profile:String
var contacts:={}
var steps:=0
var contacts_sent:=0
var peak_contacts:=0
var flags:=0
var results:=0
var failed:=""
var captures:=""

func _init() -> void:
	_start.call_deferred()

func _start() -> void:
	var args:=Array(OS.get_cmdline_user_args())
	for name in ["keyboard","joypad","stick"]:
		if args.has("--"+name):
			device=name
			args.erase("--"+name)
	if args.size()>1 or (args and str(args[0]).begins_with("--")):
		printerr("Usage: tests/traversal.gd -- [--keyboard|--joypad|--stick] [capture_directory]")
		quit(2)
		return
	if args:
		captures=args[0].trim_suffix("/")+"/"
		DirAccess.make_dir_recursive_absolute(captures)
	profile="user://scb-journey-%d-%d.save"%[OS.get_process_id(),Time.get_ticks_usec()]
	plans=Route.load_file("res://tests/routes.json")
	app=load("res://game/main.tscn").instantiate()
	app.profile_path=profile
	root.add_child(app)
	app.set_physics_process(false)
	menu=app.ui
	while not app.bank.poll():await process_frame
	await frame()
	await press("begin")
	await press("settings")
	await press("toggle/touch")
	await press("toggle/rumble")
	await press("back")
	await press("play")
	for id in 100:
		if failed:break
		if id%10==0:
			check(menu.screen=="intro" and menu.world==id/10,"chapter "+str(id))
			await press("depart")
			if id>0:
				await press("pause")
				await press("settings")
				await press("toggle/lefty")
				await press("back")
				await press("resume")
			check(app.journal.prefs.lefty==bool((id/10)%2),"layout")
		if failed:break
		await traverse(id)
		if failed:break
		await press("next")
	if not failed:
		check(menu.screen=="epilogue","epilogue")
		await capture("constellation")
		await press("home")
		await press("credits")
		check(menu.screen=="credits","credits")
		await press("back")
		await press("stats")
		await capture("carnet")
		await press("back")
		await press("collection")
		await press("page/0")
		await press("suit/6")
		await capture("couronne")
		await press("back")
		check(menu.screen=="menu" and app.journal.costume==6,"crown")
		var disk:=Journal.new(profile)
		check(not disk.recovered and disk.levels.size()==100 and disk.wins==100 and disk.stats.stars==300,"saved progress")
		check(disk.stats.seals==10 and disk.stats.secrets==100 and disk.stats.shards==686,"saved treasures")
		check(disk.checkpoint.is_empty() and disk.costume==6 and disk.played==steps,"saved settings")
		check(app.bank.problems.is_empty(),"textures")
		check(flags==325,"checkpoint count")
		print("JOURNAL ",disk.stats," • ",disk.wins," wins, ",disk.played," ticks")
	app.mixer.silence()
	while not app.bank.poll():await process_frame
	await create_timer(0.18).timeout
	for i in 100:
		var tape:=Encore.location(profile,i,false)
		if FileAccess.file_exists(tape):
			check(DirAccess.remove_absolute(ProjectSettings.globalize_path(tape))==OK,"remove run")
	for suffix in ["",".new",".bak"]:
		var file:String=profile+suffix
		if FileAccess.file_exists(file):
			check(DirAccess.remove_absolute(ProjectSettings.globalize_path(file))==OK,"remove test profile")
	if failed:printerr("FAIL TRAVERSAL ",failed)
	print("TRAVERSAL ",results,"/100, ",steps," ticks, ",flags," saves, ",contacts_sent," touch events, ",
		peak_contacts," simultaneous, ",int(not failed.is_empty())," problems")
	if device!="touch":print("DEVICE ",device," • ",events_sent," gameplay events including ",stick_events," axis changes")
	quit(1 if failed else 0)

func check(ok:bool,what:String) -> void:
	if not ok and not failed:
		failed="%s screen=%s after %d wins at step %d"%[what,menu.screen,results,steps]

func traverse(id:int) -> void:
	check(menu.screen=="play" and app.adventure and app.adventure.id==id,"play "+str(id))
	if failed:return
	var real:=app.adventure
	var guide:=Tour.new(Route.read(id))
	var pilot:=CampaignPilot.new(guide,plans[str(id)])
	contacts.clear()
	while guide.state==Tour.State.PLAY and pilot.idx<pilot.plan.size() and not pilot.error and guide.time<30000:
		pilot.update()
		menu.tick(Runner.STEP)
		for index in INPUTS.size():
			var key:String=INPUTS[index]
			var held:=bool(pilot.buttons & int(Controls.ACTIONS[key]))
			if key=="left":held=pilot.horizontal<0.0
			if key=="right":held=pilot.horizontal>0.0
			if held==contacts.has(index):continue
			if held:
				contacts[index]=key
				check(key!="use" or app.pad.accessible,"context button hidden")
			else:contacts.erase(index)
			send_input(index,held)
		peak_contacts=maxi(peak_contacts,contacts.size())
		app._physics_process(Runner.STEP)
		steps+=1
		check(real.hero.pos==guide.hero.pos and real.time==guide.time and real.state==guide.state,
			"diverged in %02d at %d, buttons %d/%d"%[id,guide.time,real.control.held,pilot.buttons])
		if failed:return
		for e in real.events:
			if e[0]!="checkpoint":continue
			var disk:=Journal.new(profile)
			check(not disk.recovered and Tour.accepts(real.data,disk.checkpoint),"unreadable flag "+str(id))
			check(disk.checkpoint.get("flag",-1)==real.flag,"stored flag")
			flags+=1
		if steps%480==0:await frame()
	check(guide.state==Tour.State.WON and menu.screen=="victory","level %02d %s"%[id,pilot.error])
	if failed:return
	check(real.result()==guide.result(),"score")
	for index in contacts.keys():
		contacts.erase(index)
		send_input(index,false)
	check(app.pad.pointers.is_empty(),"finger release")
	check(app.pad.pressed.is_empty() and app.pad.stick==Vector2.ZERO,"controller release")
	var saved:=Journal.new(profile)
	check(not saved.recovered and saved.wins==id+1 and saved.record(id).score==real.result().score,"score on disk")
	check(saved.record(id).get("ghost")==real.time and FileAccess.file_exists(app.playfield.race.file_name),"saved ghost")
	check(saved.stats.stars==3*(id+1) and saved.stats.secrets==id+1 and saved.open(mini(id+1,99)),"unlocks")
	check(saved.checkpoint.is_empty() and saved.played==steps,"completed run saved")
	results+=1
	menu.tick(1.2)
	await frame()
	if id%10==9:
		print("World ",id/10+1," • ",results," wins, ",flags," saves")
		await capture("victoire-%02d"%(id/10+1))

func frame() -> void:
	await process_frame
	await RenderingServer.frame_post_draw

func capture(label:String) -> void:
	if captures and not failed:
		var frame_image:=root.get_texture().get_image()
		check(frame_image.save_png(captures+label+".png")==OK,"capture "+label)

func press(command:String) -> void:
	if failed:return
	check(menu.hits.has(command),"button "+command)
	if failed:return
	var at:Vector2=menu.hits[command].get_center()
	touch(8,at,true)
	touch(8,at,false)
	await frame()
	var until:=Time.get_ticks_msec()+15000
	while app.fading and Time.get_ticks_msec()<until:await frame()
	check(not app.fading,"transition "+command)

func send_input(index:int,down:bool) -> void:
	events_sent+=1
	if device=="touch":
		touch(index,app.pad.coords[INPUTS[index]],down)
	elif device=="keyboard":
		var key:=InputEventKey.new()
		key.keycode=KEYS[index]
		key.pressed=down
		app._input(key)
	elif device=="stick" and index<4:
		var stick:=InputEventJoypadMotion.new()
		stick.axis=JOY_AXIS_LEFT_X if index<2 else JOY_AXIS_LEFT_Y
		var base:=0 if index<2 else 2
		stick.axis_value=float(int(contacts.has(base+1))-int(contacts.has(base)))
		stick.device=1
		app._input(stick)
		stick_events+=1
	else:
		var button:=InputEventJoypadButton.new()
		button.button_index=BUTTONS[index]
		button.device=1
		button.pressed=down
		app._input(button)

func touch(finger:int,pos:Vector2,down:bool) -> void:
	var event:=InputEventScreenTouch.new()
	event.index=finger
	event.position=pos
	event.pressed=down
	app._input(event)
	contacts_sent+=1
