class_name Adventure
extends Node2D

## Application coordinator. Gameplay, art, input and persistence have independent lifetimes.
## Levels change only behind an opaque curtain, after the requested textures are ready.
var adventure:Tour
var bank:ArtBank
var ui:Presentation
var playfield:Playfield
var cadence:=Cadence.new()
var training:Playfield
var training_book:Journal
var journal:Journal
var pad:=Controls.new()
var mixer:Soundscape
var profile_path:="user://voyage.save"
var playtest:={}
var pending:={}
var snapshot:={}
var fading:=0
var active:=true
var return_from_intro:="menu"
var catalog:Array
var awaiting_focus:=false
var exiting:=false

func _ready() -> void:
	get_tree().auto_accept_quit=false
	var args:=OS.get_cmdline_user_args()
	var diagnostic:=OS.has_feature("pc") and args.has("--verify-installation")
	var mobile_check:=OS.get_environment("SCB_VERIFY_TOUCH")=="1"
	if diagnostic or mobile_check:profile_path=""
	if OS.has_feature("editor") and args.has("--playtest"):
		var position:=args.find("--playtest")+1
		if position<args.size():
			playtest=Route.load_file(args[position])
		var problems:=Route.validate(playtest,false)
		if problems:
			push_error("\n".join(problems))
			get_tree().quit(2)
			return
		profile_path=""
	catalog=JSON.parse_string(FileAccess.get_file_as_string(Route.CATALOG))
	journal=Journal.new(profile_path)
	var saved:=int(journal.checkpoint.get("id",-1))
	if not journal.open(saved) or not Tour.accepts(Route.read(saved),journal.checkpoint):
		journal.checkpoint.clear()
	bank=ArtBank.new()
	playfield=Playfield.new()
	playfield.cadence=cadence
	add_child(playfield)
	mixer=Soundscape.new()
	add_child(mixer)
	mixer.setup(journal.prefs)
	ui=Presentation.new()
	add_child(ui)
	ui.setup(bank,journal,pad,catalog)
	ui.field=playfield
	ui.preview_only=not playtest.is_empty()
	ui.command.connect(_command)
	get_viewport().size_changed.connect(_resize)
	Input.joy_connection_changed.connect(_controller)
	_apply_settings()
	_show("title")
	if journal.recovered:
		ui.toast("La copie de secours de ta partie a été restaurée.",3.5)
	if diagnostic:
		_diagnose.call_deferred()
	elif mobile_check:
		_touch_check.call_deferred()
	elif playtest:
		_start(int(playtest.id),false,false)

func _diagnose() -> void:
	var audit:=InstallCheck.new()
	var valid:=await audit.run(bank,catalog,get_tree())
	print("INSTALLATION OK" if valid else "INSTALLATION FAILED")
	_request_exit(0 if valid else 1)

func _touch_check() -> void:
	var audit:=TouchCheck.new()
	await audit.run(self)

func _resize() -> void:
	ui.resize()
	if playfield.visible:playfield.advance(0,get_viewport_rect().size)
	if training and training.visible:training.advance(0,get_viewport_rect().size)

func _controller(device:int,connected:bool) -> void:
	if not connected and pad.joystick==device:
		pad.joystick=-1
		pad.clear()
		if ui.screen=="play":_pause()
	elif connected:
		pad.joystick=device

func _notification(what:int) -> void:
	if not ui or not is_node_ready() or exiting:return
	match what:
		NOTIFICATION_APPLICATION_PAUSED,NOTIFICATION_APPLICATION_FOCUS_OUT:
			active=false
			cadence.reset()
			mixer.suspend(true)
			pad.clear()
			ui.clear_gestures()
			if ui.screen=="play":_pause()
			else:journal.save()
			if fading>0:awaiting_focus=true
		NOTIFICATION_APPLICATION_RESUMED,NOTIFICATION_APPLICATION_FOCUS_IN:
			active=true
			mixer.suspend(false)
			ui.resize()
		NOTIFICATION_WM_GO_BACK_REQUEST:
			_command("back")
		NOTIFICATION_WM_CLOSE_REQUEST:
			_request_exit()

func _request_exit(code:=0) -> void:
	if exiting:return
	exiting=true
	active=false
	journal.save()
	mixer.suspend(false)
	mixer.silence()
	while not bank.poll():
		await get_tree().process_frame
	# Don't charge the last (possibly long) loading frame to the audio server.
	# Godot queues stops for the next mix buffer, even with the Dummy driver.
	var until:=Time.get_ticks_msec()+180
	while Time.get_ticks_msec()<until:
		await get_tree().process_frame
	get_tree().quit(code)

func _input(event:InputEvent) -> void:
	if not ui or not active:return
	# Accept the first gesture during the reveal, after the new controls
	# are bound. The fixed simulation stays frozen up to the first full frame.
	if fading>0 or (fading<0 and (ui.screen!="play" or ui.switch_alpha>.65)):return
	if event is InputEventScreenTouch:
		pad.last_finger=true
		if event.canceled:
			_cancel_pointer(event.index)
			return
		_point(event.index,event.position,event.pressed)
	elif event is InputEventScreenDrag:
		_point(event.index,event.position,true,true)
	elif event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT:
		if event.canceled:
			_cancel_pointer(-1)
			return
		_point(-1,event.position,event.pressed)
	elif event is InputEventMouseMotion:
		_point(-1,event.position,bool(event.button_mask&MOUSE_BUTTON_MASK_LEFT),true)
	else:
		var action:=pad.handle(event)
		if action and not fading:ui.navigate(action)

func _cancel_pointer(id:int) -> void:
	pad.pointers.erase(id)
	ui.cancel_gesture(id)

func _point(id:int,pos:Vector2,down:bool,drag:=false) -> void:
	if pad.pointers.has(id):
		pad.finger(id,pos,down,drag)
		return
	if ui.finger(id,pos,down,drag):return
	if ui.screen=="play" or (ui.screen=="training" and not ui.practice.demo and not ui.practice.passed):
		if id>=0 and down and not pad.visible:pad.layout(ui.safe,journal.prefs,true)
		pad.finger(id,pos,down,drag)

func _process(dt:float) -> void:
	if not ui:return
	var ready:=bank.poll()
	if not active:return
	if ready and not fading and (ui.screen in ["play","training"] or ui.screen in Frontispiece.SCREENS):
		cadence.update(Time.get_ticks_usec())
	elif cadence.last:cadence.reset()
	ui.tick(dt)
	if fading>0:
		ui.switch_alpha=minf(1,ui.switch_alpha+dt*4.62)
		if ready and ui.switch_alpha==1.0:
			_install()
	elif fading<0:
		ui.switch_alpha=maxf(0,ui.switch_alpha-dt*4.18)
		if ui.switch_alpha==0.0:fading=0
	if playfield.visible and ui.screen in ["play","victory"]:
		playfield.advance(dt,get_viewport_rect().size)
	if fading or ui.iris.visible:ui.iris.advance(ui)
	if training and ready and ui.screen=="training":
		if not training.visible:_bind_lesson()
		else:training.advance(dt*(.5 if ui.practice.demo else 1.0),get_viewport_rect().size)

func _physics_process(_dt:float) -> void:
	if not active or not ui or fading!=0:return
	if ui.screen=="training":
		_train()
		return
	if ui.screen!="play":return
	var g:=adventure
	var input:=pad.sample()
	if g.state==Tour.State.PLAY:journal.played+=1
	var water:=g.hero.swimming
	g.step(input.x,int(input.y))
	if pad.active_sample:g.hero.idle=0
	playfield.motion()
	if water!=g.hero.swimming:mixer.effect("splash",1.14 if water else 1.0)
	mixer.react(g,pad)
	if g.boss or g.sanctuary:
		var fighting:bool=g.boss!=null and g.boss.active and not g.boss.dead
		mixer.set_scene(g.world,fighting,g.sanctuary)
	for event in g.events:
		match event[0]:
			"checkpoint":
				if g.blaze:continue
				journal.checkpoint=g.last_save.duplicate(true)
				journal.save()
			"fall":
				journal.deaths+=1
				if g.flag>=0 and not g.blaze:
					journal.checkpoint=g.last_save.duplicate(true) if g.hero.lives>0 else {}
				journal.save()
	if g.state==Tour.State.WON:
		_win()
	elif g.state==Tour.State.LOST:
		if not g.blaze and int(journal.checkpoint.get("id",-1))==g.id:
			journal.checkpoint={}
		journal.save()
		mixer.set_scene(g.world)
		_show("lost")

func _show(target:String) -> void:
	pad.clear()
	ui.show_screen(target)
	if target in ["title","menu","levels","worlds","collection","stats","intro","briefing","credits","epilogue"]:
		playfield.visible=false
		ui.paused_from=false
		if target in ["menu","title","worlds","epilogue"]:
			mixer.set_scene(0)
	if target in ["title","menu"]:
		ui.expert=false
		bank.prepare(Frontispiece.target(ui))
	if target=="worlds":
		ui.world=journal.unlocked(ui.expert)/10
	if target=="stats":
		ui.world=journal.unlocked()/10
		bank.prepare(ui.world)
	if target=="collection":
		ui.costume_view.state="idle"
		ui.fitting=journal.costume
		ui.fitting_angle=0
		ui.fitting_start=ui.clock
		ui.fitting_pose=0
		ui.world=journal.unlocked()/10
		bank.prepare(ui.world)
	mixer.ducked=target in ["pause","lost"] or ui.paused_from

func _world(number:int) -> void:
	ui.world=posmod(number,10)
	ui.index=clampi(journal.unlocked(ui.expert),ui.world*10,ui.world*10+9)
	var flag:=int(journal.checkpoint.get("id",-1))
	if not ui.expert and flag>=0 and flag/10==ui.world:ui.index=flag
	bank.prepare(ui.world,true)
	mixer.set_scene(ui.world)
	_show("levels")

func _selected(id:int) -> void:
	_start(id,not ui.expert and int(journal.checkpoint.get("id",-1))==id)

func _start(id:int,resuming:=false,intro:=true) -> void:
	if not playtest and not journal.open(id):
		ui.toast("Termine d’abord le niveau "+Atlas.label(id-1))
		return
	var route:Dictionary=playtest if playtest else Route.read(id)
	if Route.validate(route,not ui.preview_only):
		ui.toast("Impossible de lire ce niveau.")
		return
	ui.world=id/10
	ui.index=id
	bank.prepare(ui.world,route.has("boss") or (intro and not ui.expert and id%10==0))
	if ui.expert:
		resuming=false
		if intro:
			mixer.set_scene(ui.world)
			_show("briefing")
			return
	if intro and id%10==0 and not resuming and not journal.levels.has(str(id)):
		return_from_intro="levels" if ui.screen!="menu" else "menu"
		mixer.set_scene(ui.world)
		_show("intro")
		return
	pending=route
	snapshot=journal.checkpoint.duplicate(true) if resuming else {}
	ui.loading_name=Atlas.label(id)+"   •   "+route.name
	ui.switch_alpha=0.01
	awaiting_focus=false
	fading=1
	pad.clear()

func _install() -> void:
	fading=-1
	var id:=int(pending.id)
	if not ui.expert and not snapshot and int(journal.checkpoint.get("id",-1))==id:
		journal.checkpoint={}
		journal.save()
	adventure=Tour.new(pending,snapshot,ui.expert)
	pending={}
	snapshot={}
	ui.game=adventure
	ui.loading_name=""
	ui.paused_from=false
	mixer.set_scene(adventure.world)
	cadence.begin_level()
	playfield.bind(adventure,bank,journal,get_viewport_rect().size)
	_show("play")
	if awaiting_focus:_pause()

func _pause() -> void:
	if adventure:
		_show("pause")
		journal.save()

func _win() -> void:
	ui.result=adventure.result()
	ui.new_costume=-1
	ui.new_ribbon=-1
	if playfield.race.recording:
		ui.result.ghost=playfield.race.save_best(adventure)
	var before:=journal.stats.duplicate()
	ui.previous=journal.finish(adventure.id,ui.result)
	for i in Atlas.COSTUMES.size():
		var entry:Dictionary=Atlas.COSTUMES[i]
		if before[entry.what]<entry.need and journal.owns(i):ui.new_costume=i
	for i in Atlas.RIBBONS.size():
		var entry:Dictionary=Atlas.RIBBONS[i]
		if before[entry.what]<entry.need and journal.owns_ribbon(i):ui.new_ribbon=i
	_show("victory")
	if playfield.race.failed:ui.toast("Impossible d’enregistrer le fantôme.")

func _back() -> void:
	match ui.screen:
		"play":_pause()
		"training":_close_lesson()
		"lessons":
			_show("training")
			ui.focus="lessons"
		"pause":_show("play")
		"levels":_show("worlds")
		"victory","lost":_to_map()
		"briefing":
			bank.prepare(ui.world,true)
			_show("levels")
		"intro":
			if return_from_intro=="levels":_world(ui.world)
			else:_show("menu")
		"menu":_show("title")
		"title":
			if not OS.has_feature("ios"):_request_exit()
		_:
			if ui.paused_from:
				ui.paused_from=false
				_show("pause")
			else:_show("menu")

func _to_map() -> void:
	if ui.preview_only:
		_request_exit()
		return
	journal.save()
	var id:=adventure.id
	_world(id/10)
	ui.index=id

func _command(action:String) -> void:
	if not action or fading!=0:return
	var split:=action.split("/")
	var what:=split[0]
	var arg:=split[1] if split.size()>1 else ""
	var n:=arg.to_int()
	if not what in ["volume","save_prefs"]:
		mixer.effect("tap",0.9 if what=="back" else 1.0)
	match what:
		"back":_back()
		"begin","home":_show("menu")
		"worlds","stats","credits","collection":_show(what)
		"blaze":
			ui.expert=true
			_world(journal.unlocked(true)/10)
		"mode":
			ui.expert=not ui.expert
			ui.focus="level" if journal.open(ui.index) else "mode"
		"play":
			ui.expert=false
			var save:=journal.checkpoint
			_start(int(save.get("id",journal.unlocked())),not save.is_empty())
		"ledger":
			ui.page=n
			ui.focus=action
			ui.world=n-1 if n else journal.unlocked()/10
			bank.prepare(ui.world)
		"inspect":
			if not journal.open(n):
				ui.toast("Termine le niveau "+Atlas.label(n-1)+" pour continuer.")
			else:
				ui.expert=false
				_world(n/10)
				ui.index=n
		"level":_selected(ui.index)
		"depart":_start(ui.index,false,false)
		"world":_world(n)
		"prev_world":_world(ui.world-1)
		"next_world":_world(ui.world+1)
		"select":
			if ui.index==n and journal.open(n):_selected(n)
			else:
				ui.index=n
				ui.focus=action
		"settings","guide":
			ui.paused_from=ui.screen in ["play","pause"]
			if ui.paused_from:journal.save()
			_show(what)
		"page":
			ui.page=n
			ui.notice_for=0
			if ui.screen=="collection":
				ui.focus=action
				ui.grabbing.clear()
				if n==3:bank.prepare(ui.world,true)
				elif not n:ui.preview_outfit(journal.costume)
		"training":_open_lesson()
		"lessons":
			_show("lessons")
			ui.focus="lesson/%d"%ui.practice.lesson
		"lesson":_switch_lesson(n,true)
		"try","watch","again","lesson_left","lesson_right","lesson_next":
			if ui.practice:
				var next:=int(what in ["lesson_right","lesson_next"])-int(what=="lesson_left")
				if what=="lesson_next" and ui.practice.lesson+1==Practice.CARDS.size():
					_close_lesson()
				else:
					_switch_lesson(ui.practice.lesson+next,what not in ["try","again"])
		"prev_fauna","next_fauna":
			ui.world=posmod(ui.world+(1 if what=="next_fauna" else -1),10)
			bank.prepare(ui.world,true)
		"prev_page":ui.page=posmod(ui.page-1,Cabinet.MANUAL.size())
		"next_page":ui.page=posmod(ui.page+1,Cabinet.MANUAL.size())
		"ribbon":
			var entry:Dictionary=Atlas.RIBBONS[n]
			if journal.owns_ribbon(n):
				journal.ribbon=n
				journal.save()
				ui.toast("Traînée retirée" if not n else entry.name+" équipée")
			else:
				var left:int=entry.need-journal.stats[entry.what]
				ui.toast("Encore %d %s pour débloquer cette traînée"%[left,Atlas.MEASURES[entry.what]])
		"pose":
			ui.fitting_pose=(ui.fitting_pose+1)%Animator.FITTING.size()
			ui.fitting_angle=0
			ui.fitting_start=ui.clock
		"suit":
			ui.focus=action
			ui.preview_outfit(n)
			var suit:Dictionary=Atlas.COSTUMES[n]
			if journal.owns(n):
				journal.costume=n
				journal.save()
				ui.toast(suit.name+" équipé")
			else:
				ui.toast("Encore %d %s pour débloquer ce costume"%[suit.need-journal.stats[suit.what],Atlas.MEASURES[suit.what]])
		"pause":_pause()
		"region_left","region_right":
			if ui.survey:ui.survey.survey(ui.survey.section+(1 if what=="region_right" else -1))
		"resume":_show("play")
		"retry":_start(adventure.id,false,false)
		"next":
			if ui.preview_only:_to_map()
			elif adventure.shortcut>=0:_start(adventure.shortcut)
			elif adventure.id==99:
				if ui.expert:_to_map()
				else:_show("epilogue")
			else:_start(adventure.id+1)
		"map":_to_map()
		"less","more","volume":
			var value:=int(journal.prefs[arg])+(10 if what=="more" else -10)
			if what=="volume":value=int(split[2])
			journal.prefs[arg]=clampi(value,0,100)
			if what!="volume":journal.save()
		"save_prefs":journal.save()
		"toggle":
			if arg=="graphics":
				journal.prefs.graphics=(int(journal.prefs.graphics)+1)%Cadence.LABELS.size()
			elif arg=="touch":
				journal.prefs.touch=(int(journal.prefs.touch)+1)%3
			else:
				journal.prefs[arg]=not journal.prefs[arg]
			if arg=="rumble":pad.rumble("switch",journal.prefs.rumble)
			_apply_settings()
			journal.save()

func _apply_settings() -> void:
	cadence.configure(journal.prefs.graphics)
	Engine.max_fps=cadence.target()
	ui.resize()

## Practice freezes the active scene, including the replay and its
## interpolation. A temporary journal disables the rival and all file I/O.
func _open_lesson()->void:
	if training or ui.screen!="guide":return
	ui.manual_page=ui.page
	ui.practice=Practice.new(Practice.for_page(ui.page),bank.region)
	training_book=Journal.new("")
	training_book.prefs=journal.prefs
	training_book.costume=journal.costume
	training_book.ribbon=journal.ribbon
	training=Playfield.new()
	training.cadence=cadence
	add_child(training)
	move_child(training,ui.get_index())
	playfield.visible=false
	ui.field=training
	ui.game=ui.practice.attempt
	_show("training")
	if bank.poll():_bind_lesson()

func _bind_lesson()->void:
	training.bind(ui.game,bank,training_book,get_viewport_rect().size)

func _switch_lesson(index:int,watch:bool)->void:
	var focus:=ui.focus if ui.focus in ["lesson_left","lesson_right"] else ""
	ui.practice.restart(index,watch)
	ui.game=ui.practice.attempt
	_show("training")
	if watch:ui.focus=focus
	if bank.poll():_bind_lesson()

func _train()->void:
	if not training or not training.visible:return
	var p:=ui.practice
	if not p.hold and (p.missed or (p.passed and p.demo)):
		p.restart(p.lesson,p.demo)
		ui.game=p.attempt
		_bind_lesson()
		if not p.demo:pad.clear()
		return
	var advanced:=p.tick(pad.sample())
	if not p.demo and pad.active_sample:p.attempt.hero.idle=0
	if advanced:
		training.motion()
		if not p.demo:
			mixer.react(p.attempt,pad)
			if p.passed:
				journal.practice|=1<<p.lesson
				journal.save()
				ui.focus="lesson_next"
				pad.clear()
				mixer.effect("star",1.14)

func _close_lesson()->void:
	training.queue_free()
	training=null
	training_book=null
	ui.practice=null
	ui.game=adventure
	ui.field=playfield
	playfield.visible=ui.paused_from
	_show("guide")
	ui.page=ui.manual_page
	ui.focus="training"
