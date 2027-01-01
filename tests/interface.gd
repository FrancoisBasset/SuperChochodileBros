extends SceneTree

## Exercise the same hit regions and event path as a mobile device, with a temporary profile.
## Pass an optional directory after -- to keep captures for visual inspection.
var app:Adventure
var menu:Presentation
var out:=""
var problems:=0
var checks:=0
var visited:={}

func _init() -> void:
	_start.call_deferred()

func _start() -> void:
	var args:=OS.get_cmdline_user_args()
	if args:out=args[0].trim_suffix("/")+"/"
	if out:DirAccess.make_dir_recursive_absolute(out)
	app=load("res://game/main.tscn").instantiate()
	app.profile_path=""
	root.add_child(app)
	menu=app.ui
	while not app.bank.poll():await process_frame
	await frame()
	print("UI viewport ",app.get_viewport_rect().size," render ",root.size)
	check(app.bank.problems.is_empty(),"assets")
	await capture("title")
	app.set_process(false)
	menu.quiet=0.0
	menu.tick(299.0/30)
	await frame()
	check(menu.scene.lead.state!="look" and menu.quiet<Runner.LOOK_SECONDS,"quiet title before ten seconds")
	menu.tick(1.0/30)
	await capture("title-look")
	check(menu.scene.lead.state=="look" and menu.scene.lead.frame==20,"front-facing title pose")
	app.set_process(true)
	await click("begin","menu")
	check(menu.quiet<Runner.LOOK_SECONDS,"fresh timer on menu change")
	await capture("menu")
	for screen in ["stats","credits","guide","settings","collection","worlds"]:
		await click(screen,screen)
		await capture(screen)
		match screen:
			"stats":
				await click("ledger/10",screen)
				check(menu.page==10 and menu.world==9,"ledger switches chapters")
				await click("inspect/99",screen)
				check(menu.notice_for>0,"locked from diary")
				await click("ledger/0",screen)
				check(not menu.page,"return to diary totals")
			"guide":
				await click("prev_page",screen)
				check(menu.page==Cabinet.MANUAL.size()-1,"pager wrap")
				await click("next_page",screen)
				check(menu.page==0,"pager next")
				await click("training","training")
				await capture("slow")
				await click("lesson_left","training")
				check(menu.practice.lesson+1==Practice.CARDS.size(),"wrap lessons")
				await click("lesson_right","training")
				await click("lessons","lessons")
				await capture("grid")
				await click("lesson/18","training")
				check(menu.practice.lesson==18,"jump straight to Lotus")
				await click("lessons","lessons")
				await click("back","training")
				check(menu.practice.lesson==18,"resume at Lotus")
				await click("back","guide")
			"settings":
				var value:int=app.journal.prefs.music
				await click("more/music",screen)
				check(app.journal.prefs.music==value+10,"music")
				await click("less/music",screen)
				swipe_volume()
				for preset in [Cadence.Preset.QUALITY,Cadence.Preset.SPEED,Cadence.Preset.BATTERY,Cadence.Preset.AUTO]:
					await click("toggle/graphics",screen)
					check(app.journal.prefs.graphics==preset and app.cadence.preset==preset,"quality "+str(preset))
					check(Engine.max_fps==(30 if preset==Cadence.Preset.BATTERY else 60),"frame cap")
				for key in ["outline","guide","shake","hints","rumble","lefty","mirror","splits"]:
					var old:bool=app.journal.prefs[key]
					await click("toggle/"+key,screen)
					check(app.journal.prefs[key]!=old,key+" toggle")
					await click("toggle/"+key,screen)
				await click("toggle/touch",screen)
				check(app.pad.visible,"touch enabled")
			"collection":
				await click("page/4",screen)
				await capture("ribbons")
				await click("ribbon/1",screen)
				check(app.journal.ribbon==0,"locked ribbon")
				await click("page/0",screen)
				await click("suit/2",screen)
				check(app.journal.costume==0 and menu.fitting==2,"preview of unearned suit")
				var here:=menu.fitting_at
				check(menu.finger(12,here,true),"touch to turn")
				check(menu.finger(12,here+Vector2.LEFT*60,true,true),"drag for a front view")
				await frame()
				check(menu.scene.lead.state=="look" and menu.scene.lead.frame==20,"front view in the collection")
				check(menu.finger(12,here+Vector2.RIGHT*143,true,true),"drag to turn")
				menu.finger(12,here,false)
				check(menu.grabbing.is_empty() and menu.fitting_angle>2.31,"turning sprite")
				await capture("showroom")
				check(menu.scene.lead.frame==1,"native left profile in the collection")
				await click("pose",screen)
				check(menu.fitting_pose==1 and menu.fitting_angle==0,"running fitting preview")
				await check_fitting_gaze()
				await click("page/1",screen)
				await capture("relics")
				await click("page/2",screen)
				await capture("seals")
				await click("page/3",screen)
				await capture("fauna")
				await click("prev_fauna",screen)
				check(menu.world==9,"wrap from first world")
				await capture("masked")
				await click("next_fauna",screen)
				check(menu.world==0,"wrap from last world")
				await click("page/0",screen)
			"worlds":
				for n in range(1,9):
					await click("world/%d"%n,"levels")
					navigation()
					await click("back","worlds")
				await click("world/9","levels")
				await click("select/99","levels")
				check(not menu.hits.has("level"),"locked route")
				await capture("locked")
				await click("back","worlds")
				break
		if menu.screen!="worlds":await click("back","menu")
	await click("world/0","levels")
	await capture("levels")
	await click("level","intro")
	menu.screen_time=1.0
	await capture("intro")
	await opening()
	await capture("play")
	await check_gaze()
	var pos:=app.adventure.hero.pos
	for key in ["right","jump","fire"]:
		touch(["right","jump","fire"].find(key),app.pad.coords[key],true)
	check(app.pad.pointers.size()==3,"multitouch owns three fingers")
	await physics_frame
	await physics_frame
	check(app.adventure.hero.pos.x>pos.x and app.adventure.hero.pos.y<pos.y,"movement+jump")
	check(app.adventure.shots.size()>0,"simultaneous attack")
	touch(1,app.pad.coords.jump,false)
	check(app.pad.has("right") and not app.pad.has("jump"),"independent release")
	await click("pause","pause")
	check(app.pad.pointers.is_empty(),"cleared pointers")
	await capture("pause")
	var tick:=app.adventure.t
	var chart:=menu.survey
	check(chart and chart.sections==2 and chart.here==0,"chart opens at player")
	await click("region_left","pause")
	check(menu.survey.section==1 and not menu.survey.local,"backwards wrap")
	await capture("pause-east")
	await click("region_right","pause")
	check(menu.survey.section==0,"forwards wrap")
	menu.focus="resume"
	menu.navigate("left")
	check(menu.focus=="region_right","chart from gamepad")
	menu.navigate("enter")
	await frame()
	check(menu.survey.section==1,"browse with controller")
	menu.navigate("right")
	check(menu.focus=="resume","return to controls")
	await click("guide","guide")
	await training()
	await click("back","pause")
	await click("settings","settings")
	await click("back","pause")
	check(tick==app.adventure.t,"pause freezes sim")
	await click("resume","play")
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	check(menu.screen=="pause" and app.mixer.suspended,"focus out")
	app._notification(Node.NOTIFICATION_APPLICATION_FOCUS_IN)
	await frame()
	check(not app.mixer.suspended,"focus in")
	await click("retry","play")
	app.set_physics_process(false)
	var g:=app.adventure
	var p:=CampaignPilot.new(g,Route.load_file("res://tests/routes.json")["0"])
	while g.state==Tour.State.PLAY and not p.error and p.idx<p.plan.size() and g.time<13000:
		p.update()
	check(g.state==Tour.State.WON,"completed opening level")
	app.playfield.camera.snap=true
	app._win()
	menu.screen_time=1
	await capture("victory")
	check(app.journal.unlocked()==1 and app.journal.stats.stars==3,"first record")
	await click("next","play")
	check(app.adventure.id==1,"next level")
	g=app.adventure
	g.hero.lives=1
	g.hero.hp=0
	for i in 55:app._physics_process(1.0/60)
	check(menu.screen=="lost","last life")
	await capture("lost")
	await click("map","levels")
	await click("home","menu")
	await click("stats","stats")
	await click("ledger/1","stats")
	await capture("ledger")
	await click("inspect/0","levels")
	check(menu.index==0 and app.journal.checkpoint.is_empty(),"diary opens the matching map")
	await click("home","menu")
	await click("play","play")
	check(app.adventure.id==1,"continue")
	await click("pause","pause")
	await click("map","levels")
	await click("select/0","levels")
	await click("level","play")
	check(app.adventure.id==0 and not app.playfield.interaction.known.is_empty(),"replay and known pickups")
	await capture("replay")
	g=app.adventure
	p=CampaignPilot.new(g,Route.load_file("res://tests/routes.json")["0"])
	while g.flag<0 and g.time<4000 and not p.error:p.update()
	check(g.flag>=0,"reach a flag before quitting")
	app.journal.checkpoint=JSON.parse_string(JSON.stringify(g.last_save))
	var last:=g.flag
	await click("pause","pause")
	await click("map","levels")
	await capture("continue")
	await check_trial(last)
	await click("level","play")
	check(app.adventure.flag==last and app.adventure.hero.pos==g.start,"continue from selected level")
	await click("pause","pause")
	await click("map","levels")
	await click("select/0","play")
	check(app.adventure.flag==last,"continue from numbered button")
	await click("pause","pause")
	await click("retry","play")
	check(app.adventure.flag<0 and app.journal.checkpoint.is_empty(),"explicit restart")
	app.pad.last_finger=false
	app.journal.prefs.touch=2
	await capture("desktop")
	app._show("epilogue")
	await capture("epilogue")
	await click("home","menu")
	await check_azure()
	# All illustrations in the unlocked book are fetched through normal navigation.
	for i in 100:
		app.journal.finish(i,{"time":900,"score":700,"stars":7,"secret":true,"coins":33,"shards":4})
	await click("collection","collection")
	await click("page/3","collection")
	for i in 10:
		await click("next_fauna","collection")
		while not app.bank.poll():await process_frame
		check(menu.world==i and app.bank.region==i and app.bank.with_guardian,"fauna "+str(i))
		if i in [0,4,9]:await capture("bestiary-%d"%i)
	await click("page/0","collection")
	await click("page/4","collection")
	await click("ribbon/4","collection")
	check(app.journal.ribbon==4,"electric ribbon")
	await capture("ribbons-2")
	await click("page/0","collection")
	await click("suit/6","collection")
	check(app.journal.costume==6,"equip earned crown")
	await capture("crown")
	await click("back","menu")
	await click("worlds","worlds")
	await click("world/0","levels")
	await click("level","play")
	check(app.playfield.suit==6 and app.bank.slices.portraits.size()==2*Atlas.COSTUMES.size(),"all outfit portraits")
	await capture("crown-run")
	check(app.playfield.ribbon.style==4,"ribbon in play")
	app.pad.pressed["test"]="right"
	for i in 23:app._physics_process(Runner.STEP)
	await capture("ribbon-run")
	await check_music()
	check(app.bank.problems.is_empty(),"all requested data loaded")
	app.mixer.silence()
	await create_timer(0.12).timeout
	print("INTERFACE ",checks," checks, ",problems," problems")
	quit(1 if problems else 0)

func navigation() -> void:
	# Check the actual focus graph, excluding redundant +/- buttons next to the
	# arrow-adjustable volume bars. Back is always bound on both devices.
	if menu.screen in ["play","title"] or not menu.hits:return
	if menu.screen=="training" and not menu.practice.demo and not menu.practice.passed:return
	var tag:="%s/%d/%d/%d"%[menu.screen,menu.page,menu.hits.size(),menu.world if menu.screen=="levels" else 0]
	if visited.has(tag):return
	visited[tag]=true
	var old_focus:=menu.focus
	var old_fitting:=menu.fitting
	var old_device:=menu.keyboard
	var origin:=menu.default_focus if menu.hits.has(menu.default_focus) else str(menu.hits.keys()[0])
	var seen:={}
	var search:=[origin]
	while search:
		var current:String=search.pop_front()
		if seen.has(current):continue
		seen[current]=true
		for arrow in Controls.DIR:
			if current.begins_with("volume_") and arrow in ["left","right"]:continue
			menu.focus=current
			menu.navigate(arrow)
			if current.begins_with("select/") or current.begins_with("world/"):
				var cell:=int(current.get_slice("/",1))
				var col:=cell%10 if cell%10<5 else (9-cell%10)
				if arrow==("down" if cell%10<5 else "up"):
					check(menu.focus==current.get_slice("/",0)+"/"+str(cell-cell%10+9-cell%10),"vertical map focus "+current)
				elif (arrow=="left" and col>0) or (arrow=="right" and col<4):
					check(absi(int(menu.focus.get_slice("/",1))-cell)==1,"horizontal map focus "+current)
			if not seen.has(menu.focus):search.append(menu.focus)
	for id in menu.hits:
		if id=="back" or id.get_slice("/",0) in ["less","more"]:continue
		check(seen.has(id),"directional focus "+id+" from "+origin)
		var rect:Rect2=menu.hits[id]
		check(menu.box.encloses(rect),"safe area "+id)
	menu.focus=old_focus
	menu.preview_outfit(old_fitting)
	menu.keyboard=old_device

func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		printerr("FAIL ",label," @ ",menu.screen)
		problems+=1

func frame() -> void:
	await process_frame
	await RenderingServer.frame_post_draw
	navigation()

func capture(key:String) -> void:
	await frame()
	if not out:return
	var path:=out+key+".png"
	check(root.get_texture().get_image().save_png(path)==OK,key+" capture")
	print(key)

func touch(finger:int,pos:Vector2,down:bool) -> void:
	var event:=InputEventScreenTouch.new()
	event.index=finger
	event.position=pos
	event.pressed=down
	app._input(event)

func swipe_volume() -> void:
	var bar:Rect2=menu.hits.volume_sound
	touch(0,bar.get_center(),true)
	var drag:=InputEventScreenDrag.new()
	drag.index=0
	drag.position=bar.end
	app._input(drag)
	check(app.journal.prefs.sound==100,"slider drag")
	touch(0,bar.get_center(),false)
	check(app.journal.prefs.sound==50 and menu.sliding.is_empty(),"slider release")

func click(key:String,to:String) -> void:
	if not menu.hits.has(key):
		check(false,"missing button "+key)
		quit(1)
		await process_frame
		return
	var point:Vector2=menu.hits[key].get_center()
	touch(7,point,true)
	touch(7,point,false)
	await frame()
	var timeout:=Time.get_ticks_msec()+12000
	while app.fading and Time.get_ticks_msec()<timeout:await frame()
	check(menu.screen==to,"button "+key+" -> "+to)

func check_trial(last:int)->void:
	var checkpoint:=app.journal.checkpoint.duplicate(true)
	var previous:=app.journal.record(0).duplicate()
	var path:="user://race-%d.save"%Time.get_ticks_usec()
	app.journal.path=path
	await click("mode","levels")
	check(menu.expert,"switch to trial")
	await click("level","briefing")
	await click("back","levels")
	await click("mode","levels")
	await click("home","menu")
	await click("blaze","levels")
	await capture("blaze-map")
	await click("level","briefing")
	menu.screen_time=1
	await capture("briefing")
	await click("depart","play")
	var g:=app.adventure
	check(g.blaze!=null and g.hero.lives==1 and g.flag==-1 and g.time==0,"trial start")
	await capture("blaze")
	await click("pause","pause")
	await capture("blaze-pause")
	await click("resume","play")
	g.time=g.blaze.limit-1
	app._physics_process(Runner.STEP)
	await capture("time-up")
	check(menu.screen=="lost" and app.journal.checkpoint==checkpoint,"trial timeout keeps flag")
	await click("retry","play")
	g=app.adventure
	check(g.blaze and not g.time,"restart challenge")
	var p:=CampaignPilot.new(g,Route.load_file("res://tests/routes.json")["0"])
	while g.state==Tour.State.PLAY and not p.error and p.idx<p.plan.size() and g.time<13000:
		p.update()
		app.playfield.motion()
	check(g.state==Tour.State.WON and g.blaze.done() and g.flag>=last,"successful challenge")
	app.playfield.camera.snap=true
	app._win()
	menu.screen_time=1
	await capture("blaze-win")
	check(app.journal.record(0)==previous and app.journal.checkpoint==checkpoint,"campaign safe")
	check(app.journal.stats.trials==1 and app.journal.record(0,true).time==g.time,"challenge saved")
	await click("next","briefing")
	check(menu.index==1,"next challenge")
	await click("depart","play")
	g=app.adventure
	check(g.blaze.goal=="perfect","next challenge loaded")
	g.hero.hits=1
	app._physics_process(Runner.STEP)
	await capture("hit")
	check(menu.screen=="lost" and g.blaze.failure=="hit","first hit")
	await click("map","levels")
	await click("select/0","levels")
	await click("level","briefing")
	await click("depart","play")
	var race:=app.playfield.race
	check(race.leader!=null and race.best==app.journal.record(0,true).time,"challenge playback")
	for i in 55:app._physics_process(Runner.STEP)
	await capture("echo")
	var rival:=app.playfield.double
	var ghost_pose:=app.bank.pose(rival.state,g.time-rival.since,race.leader.hero.face)
	check(app.playfield.opacity>0 and rival.frame==ghost_pose,"render the rival's current sprite")
	await click("pause","pause")
	await click("settings","settings")
	await click("toggle/mirror","settings")
	await click("back","pause")
	await click("resume","play")
	check(app.playfield.opacity==0,"hide ghost")
	await click("pause","pause")
	await click("settings","settings")
	await click("toggle/mirror","settings")
	await click("back","pause")
	await click("map","levels")
	app.journal.path=""
	for name in [path,path+".bak",path+".new",race.file_name]:
		if FileAccess.file_exists(name):DirAccess.remove_absolute(name)
	await click("mode","levels")
	check(not menu.expert and menu.index==0,"switch to adventure")

func check_music()->void:
	var desk:=app.mixer
	app.pad.clear()
	for id in [5,7,24]:
		await click("pause","pause")
		await click("map","levels")
		if menu.world!=id/10:
			await click("back","worlds")
			await click("world/"+str(id/10),"levels")
		if menu.index!=id:await click("select/"+str(id),"levels")
		await click("level","play")
		var g:=app.adventure
		var hall:=g.sanctuary
		var channel:int={5:13,7:12,24:14}[id]
		var portal:Dictionary=g.data.items.filter(func(f):return f.type=="warp" and f.to_y< -5000)[0]
		var song:=desk.songs[desk.current_song]
		var bed:=desk.current_bed
		await create_timer(.14).timeout
		var position:=song.get_playback_position()
		check(desk.cue==g.world and song.playing,"region music "+str(id))
		g.hero.spawn(Route.point(portal)+Vector2(0,48),g.stage)
		app.pad.pressed["test"]="use"
		app._physics_process(Runner.STEP)
		app.pad.clear()
		check(g.camera_cut and g.in_room() and app.playfield.camera.snap,"camera follows room entry")
		check(desk.cue==channel and desk.songs[desk.current_song].playing and desk.current_bed==bed,"room music "+str(id))
		desk._process(1.0)
		check(not song.stream and desk.bookmark>=position and desk.bookmark>0,"crossfade bookmark "+str(id))
		var saved:=desk.bookmark
		await capture("hall-"+str(id))
		await click("pause","pause")
		check(menu.survey.local and menu.survey.sections==g.stage.flags.size()+2,"chart private room")
		await capture("hall-map-"+str(id))
		await click("region_right","pause")
		check(menu.survey.section==0 and not menu.survey.local,"room wraps to entry")
		await click("resume","play")
		check(app.playfield.camera.offset.distance_to(g.hero.pos)<app.get_viewport_rect().size.x,"arrival visible")
		for tick in 27:app._physics_process(Runner.STEP)
		app.pad.pressed["test"]="use"
		app._physics_process(Runner.STEP)
		app.pad.clear()
		check(g.camera_cut and not g.in_room(),"action returns to level")
		await create_timer(.12).timeout
		check(desk.cue==g.world and song.playing and song.get_playback_position()>=saved-.04,"resume music "+str(id))

func training()->void:
	var exploring:=app.adventure
	var time:=exploring.time
	var journal:=app.journal
	var trail:=journal.checkpoint.duplicate(true)
	var played:=journal.played
	var frame_id:=app.playfield.race.length
	var physics:=app.is_physics_processing()
	app.set_physics_process(false)
	await click("training","training")
	var p:=menu.practice
	check(p and p.demo and app.training and not app.playfield.visible,"private demonstration")
	for i in 85:app._physics_process(Runner.STEP)
	check(p.frame==26 and p.highlighted("jump"),"slow demonstration")
	await capture("lesson")
	await click("try","training")
	check(not p.demo and p.waiting,"manual practice")
	for i in 599:app._physics_process(Runner.STEP)
	await capture("lesson-profile")
	check(not p.frame and p.attempt.hero.idle==599 and app.training.animator.state=="idle","wait for first input")
	app._physics_process(Runner.STEP)
	await capture("lesson-look")
	check(p.waiting and not p.frame and not p.attempt.time,"looking leaves the exercise at its starting point")
	check(app.training.animator.state=="look" and app.training.animator.frame==20,"manual lesson ten seconds")
	touch(1,app.pad.coords.jump,true)
	app._physics_process(Runner.STEP)
	check(p.frame==1 and not p.attempt.hero.idle and p.attempt.hero.vel.y<0,"jump directly out of the wait")
	for i in 18:app._physics_process(Runner.STEP)
	touch(1,app.pad.coords.jump,false)
	for i in 5:app._physics_process(Runner.STEP)
	touch(1,app.pad.coords.jump,true)
	for i in 40:app._physics_process(Runner.STEP)
	touch(1,app.pad.coords.jump,false)
	await capture("lesson-win")
	check(p.passed and journal.practice==1 and not app.training.race.recording,"human drill")
	await click("lesson_next","training")
	check(p.demo and p.lesson==1,"tutorial chain")
	await click("try","training")
	await click("again","training")
	check(not p.demo and not p.frame,"restart training")
	await click("watch","training")
	await click("back","guide")
	check(menu.page==0 and menu.paused_from and not menu.practice and not app.training,"resume guide")
	check(menu.game==exploring and app.adventure==exploring and exploring.time==time,"resume run")
	check(app.playfield.visible and menu.field==app.playfield and menu.field.race.length==frame_id,"resume replay")
	check(journal.played==played and journal.checkpoint==trail and not journal.wins and not journal.deaths,"practice does not count as campaign")
	app.set_physics_process(physics)

func check_azure()->void:
	# Continue the profile with a single ordinary win to reach the branch.
	app.journal.finish(1,{"stars":0,"secret":false,"time":4143,"score":960,"coins":13,"shards":1})
	await click("worlds","worlds")
	await click("world/0","levels")
	check(menu.index==2 and not app.journal.open(6),"selected first branch")
	await capture("blue-before")
	await click("level","play")
	var g:=app.adventure
	var plan:Array=Route.load_file("res://tests/routes.json")["2"].slice(0,-1)
	plan.append_array(Route.load_file("res://tests/azure.json")["2"])
	var p:=CampaignPilot.new(g,plan)
	var map:=false
	while g.state==Tour.State.PLAY and not p.error and p.idx<p.plan.size() and g.time<13000:
		p.update()
		if g.in_room() and g.sanctuary.done==2 and not map:
			map=true
			app.playfield.camera.snap=true
			await frame()
			await click("pause","pause")
			check(menu.survey.local and menu.survey.sections==g.stage.flags.size()+2,"chart shortcut")
			await capture("blue-chart")
			await click("resume","play")
	check(g.state==Tour.State.WON and g.shortcut==6 and map,"finish through blue gate")
	app.playfield.camera.snap=true
	app._win()
	menu.screen_time=1
	await capture("blue-win")
	check(app.journal.stats.shortcuts==1 and app.journal.unlocked()==6,"shortcut saved")
	await click("next","play")
	check(app.adventure.id==6,"skip to destination")
	await click("pause","pause")
	await click("map","levels")
	await capture("blue-road")
	await click("select/2","levels")
	await capture("blue-route")
	await click("select/3","levels")
	await click("level","play")
	check(app.adventure.id==3,"ordinary road remains open")
	await click("pause","pause")
	await click("map","levels")
	await click("home","menu")

func check_fitting_gaze()->void:
	# Interrupted fingers have no up event. Keep other fingers and the chosen
	# preview, but release the lost contact before the system reuses that ID.
	app.set_process(false)
	var here:=menu.fitting_at
	var rotate:Vector2=menu.hits.pose.get_center()
	touch(2,here,true)
	touch(3,rotate,true)
	menu.tick(11.0)
	check(menu.grabbing.has(2) and menu.holding.has(3) and not menu.quiet,"held preview")
	var cancel:=InputEventScreenTouch.new()
	cancel.index=2
	cancel.canceled=true
	app._input(cancel)
	check(not menu.grabbing and menu.holding.has(3),"cancel just one finger")
	menu.tick(11.0)
	check(not menu.quiet,"remaining finger blocks preview gaze")
	cancel.index=3
	app._input(cancel)
	check(not menu.holding and menu.fitting_pose==1,"cancelled button never fires")
	menu.tick(599*Runner.STEP)
	await frame()
	check(menu.scene.lead.state=="run","keep chosen preview before timeout")
	menu.tick(Runner.STEP)
	await capture("showroom-look")
	check(menu.scene.lead.frame==20 and menu.fitting_pose==1,"temporary gaze over running preview")
	touch(2,rotate,true)
	touch(2,rotate,false)
	menu.tick(Runner.STEP)
	check(menu.fitting_pose==2 and menu.scene.lead.state=="win","reuse cancelled finger immediately")
	for suspended in [false,true]:
		touch(8,here,true)
		touch(9,rotate,true)
		app._notification(Node.NOTIFICATION_APPLICATION_PAUSED if suspended else Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
		check(not menu.grabbing and not menu.holding and not menu.sliding,"interrupted gestures released")
		app._notification(Node.NOTIFICATION_APPLICATION_RESUMED if suspended else Node.NOTIFICATION_APPLICATION_FOCUS_IN)
		menu.tick(10.0)
		check(menu.scene.lead.state=="look","gaze after resume")
	var mouse:=InputEventMouseButton.new()
	mouse.button_index=MOUSE_BUTTON_LEFT
	mouse.position=here
	mouse.pressed=true
	app._input(mouse)
	check(menu.grabbing.has(-1),"mouse grab")
	mouse.pressed=false
	mouse.canceled=true
	app._input(mouse)
	check(not menu.grabbing,"cancel mouse grab")
	# Return to the preview the surrounding test selected.
	menu.fitting_pose=1
	menu.quiet=0.0
	app.set_process(true)
	await frame()

func check_gaze()->void:
	# Draw real frames either side of the threshold. Only the fixed simulation
	# advances the runner, even when the frame rate or pause duration changes.
	app.set_process(false)
	app.set_physics_process(false)
	var g:=app.adventure
	var h:=g.hero
	var actor:=app.playfield.animator
	var start:=h.pos
	for i in range(h.idle,598):
		app._physics_process(Runner.STEP)
		app.playfield.trails.step(Runner.STEP)
	app._process(Runner.STEP)
	await frame()
	check(h.pos==start and h.idle==598 and actor.frame==0,"profile before pause")
	app._pause()
	app._process(11.0)
	app._physics_process(Runner.STEP)
	check(h.idle==598,"pause excluded from idle time")
	app._show("play")
	app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await capture("profile")
	check(h.idle==599 and actor.state=="idle" and actor.frame==0,"last tick in profile")
	app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await capture("look")
	check(h.idle==600 and actor.state=="look" and actor.frame==20,"ten seconds and looking")
	for i in 300:app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await frame()
	check(actor.frame==20 and start==h.pos,"keeps looking during a longer wait")
	touch(31,app.pad.coords.up,true)
	touch(31,app.pad.coords.up,false)
	app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await capture("awake")
	check(actor.frame==0 and not h.idle and h.pos==start,"short touch releases gaze without moving")
	# A held modifier must suppress the gaze even though there is no movement.
	var key:=InputEventKey.new()
	key.keycode=KEY_SHIFT
	key.pressed=true
	app._input(key)
	for i in 612:app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await frame()
	check(not h.idle and h.pos==start and actor.frame==0,"neutral held modifier")
	key.pressed=false
	app._input(key)
	for i in 600:app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await frame()
	check(h.idle==600 and actor.frame==20,"look after modifier release")
	var stick:=InputEventJoypadMotion.new()
	stick.axis=JOY_AXIS_LEFT_X
	stick.axis_value=.09
	app._input(stick)
	app._physics_process(Runner.STEP)
	check(h.idle==600,"ignore analog drift when still")
	stick.axis_value=-.83
	app._input(stick)
	app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await frame()
	check(not h.idle and actor.state=="walk" and h.face==-1,"joystick wakes to the left")
	stick.axis_value=0
	app._input(stick)
	app._physics_process(Runner.STEP)
	app._process(Runner.STEP)
	await frame()
	check(actor.frame==1,"left resting pose")
	app.set_process(true)
	app.set_physics_process(true)

func opening()->void:
	# Step the transition in real time slices under controlled timing. An early
	# press on the old screen cannot start a second level, while a brief tap
	# during the reveal must still reach the next simulation tick.
	app.set_process(false)
	app.set_physics_process(false)
	var point:Vector2=menu.hits.depart.get_center()
	touch(7,point,true)
	touch(7,point,false)
	for i in 8:app._process(1./60)
	check(app.fading==1 and menu.iris.visible and menu.iris.focus.x<menu.center.x,"depart from prologue")
	await capture("closing")
	touch(1,app.pad.coords.jump,true)
	touch(1,app.pad.coords.jump,false)
	check(not app.pad.latched,"block input before installation")
	while app.fading==1:
		app._process(1./60)
		await process_frame
	check(menu.screen=="play" and is_equal_approx(menu.switch_alpha,1.) and menu.iris.visible,"opaque cut")
	var game:=app.adventure
	var origin:=game.hero.pos
	for i in 6:app._process(1./60)
	check(menu.iris.focus.distance_to(game.hero.center()-menu.field.camera.offset)<.2,"reveal at feet")
	await capture("opening")
	touch(4,app.pad.coords.right,true)
	touch(1,app.pad.coords.jump,true)
	touch(1,app.pad.coords.jump,false)
	app._physics_process(Runner.STEP)
	check(game.t==0 and game.hero.pos==origin,"game frozen during reveal")
	while app.fading:app._process(1./60)
	check(not menu.iris.visible,"remove curtain after transition")
	app._physics_process(Runner.STEP)
	touch(4,app.pad.coords.right,false)
	check(game.hero.pos.x>origin.x and game.hero.pos.y<origin.y,"buffered press")
	app.set_process(true)
	app.set_physics_process(true)
	await frame()
	await click("pause","pause")
	await click("retry","play")
