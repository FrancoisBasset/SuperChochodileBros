extends SceneTree

## Exercise complete combinations through the application's device layer.
## These paths intentionally do not call the lesson's own success handler.
const ACTIONS := ["left","right","up","down","jump","fire","use"]
const KEYS := [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN,KEY_SPACE,KEY_F,KEY_E]
const BUTTONS := [JOY_BUTTON_DPAD_LEFT,JOY_BUTTON_DPAD_RIGHT,JOY_BUTTON_DPAD_UP,JOY_BUTTON_DPAD_DOWN,JOY_BUTTON_A,JOY_BUTTON_X,JOY_BUTTON_Y]
var app:Adventure
var menu:Presentation
var out:=""
var problems:=0
var checks:=0
var device:=0
var active:={}
var presses:=0
var path:=""

func _init()->void:
	start.call_deferred()

func start()->void:
	var args:=OS.get_cmdline_user_args()
	if args:
		out=args[0].trim_suffix("/")+"/"
		DirAccess.make_dir_recursive_absolute(out)
	app=load("res://game/main.tscn").instantiate()
	path="user://lessons-%d-%d.save"%[OS.get_process_id(),Time.get_ticks_usec()]
	app.profile_path=path
	root.add_child(app)
	app.set_physics_process(false)
	menu=app.ui
	while not app.bank.poll():await process_frame
	app._show("guide")
	app._command("training")
	await frame()
	for method in 3:
		device=method
		app.journal.prefs.touch=1 if not method else 2
		for i in Practice.CARDS.size():
			var p:=menu.practice
			app._command("lesson/%d"%i)
			check(menu.screen=="training" and p.demo and p.lesson==i,"select %d"%i)
			menu.tick(0)
			if not method and out:
				for tick in 610:
					app._physics_process(Runner.STEP)
					if p.earned:break
				await frame()
				await frame()
				check(root.get_texture().get_image().save_png(out+"geste-%02d.png"%i)==OK,"save "+str(i))
			app._command("try")
			menu.tick(0)
			for t in 599:app._physics_process(Runner.STEP)
			var before:=1 if i in [13,14,15] else 0
			var h:=p.attempt.hero
			var view:=app.training.animator
			view.update(h,p.attempt.time)
			check(h.idle==599 and view.state!="look","waiting in %d before the turn"%i)
			app._physics_process(Runner.STEP)
			view.update(h,p.attempt.time)
			check(p.waiting and p.frame==before and p.attempt.time==before and view.state=="look","watch without starting %d"%i)
			for t in 321:
				var sample:=p.score(t)
				inputs(sample)
				app._physics_process(Runner.STEP)
				if not t and sample!=Vector2.ZERO:check(not h.idle,"first action %d"%i)
				if p.passed or p.missed:break
			inputs(Vector2.ZERO)
			check(p.passed and not p.demo and not p.missed,"method %d %d %s after %d"%[method,i,p.label,p.frame])
			check(not app.training.race.recording and app.training.g==p.attempt,"private replay")
			if i%6==0:await frame()
		var saved:=Journal.new(path)
		check(saved.practice==Practice.all and not saved.wins and not saved.checkpoint and not saved.levels and saved.played==0,"only training changed")
		print("LESSONS ",method," 24 gestures, ",presses," inputs")
	app._command("back")
	await frame()
	check(not app.training and not app.adventure and menu.screen=="guide","close practice")
	app.journal.path=""
	for name in [path,path+".new",path+".bak"]:
		if FileAccess.file_exists(name):DirAccess.remove_absolute(ProjectSettings.globalize_path(name))
	print("PRACTICE %d checks, %d problems"%[checks,problems])
	app._request_exit(1 if problems else 0)

func inputs(sample:Vector2)->void:
	for i in ACTIONS.size():
		var key:String=ACTIONS[i]
		var down:bool=bool(int(sample.y)&int(Controls.ACTIONS[key]))
		if i<2:down=sample.x<0 if not i else sample.x>0
		if active.has(i)==down:continue
		if down:active[i]=true
		else:active.erase(i)
		presses+=1
		match device:
			0:
				var touch:=InputEventScreenTouch.new()
				touch.position=app.pad.coords[key]
				touch.index=i
				touch.pressed=down
				app._input(touch)
			1:
				var k:=InputEventKey.new()
				k.keycode=KEYS[i]
				k.pressed=down
				app._input(k)
			2:
				var button:=InputEventJoypadButton.new()
				button.button_index=BUTTONS[i]
				button.device=2
				button.pressed=down
				app._input(button)

func frame()->void:
	await process_frame
	await RenderingServer.frame_post_draw

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		problems+=1
