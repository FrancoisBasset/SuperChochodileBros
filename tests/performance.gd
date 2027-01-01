extends "res://tests/visual.gd"

## Repeat a fixed input segment with real drawing. Use the same hardware,
## resolution and driver when comparing samples. No frame rate assertions.
## The CPU renderer on a CI worker is not representative of a mobile GPU.
const CASES:={
	0:0,7:3524,16:760,26:1610,31:1180,45:2100,57:2800,63:1340,
	75:3200,84:1795,90:2107,9:-1,19:-1,29:-1,39:-1,49:-1,59:-1,69:-1,79:-1,89:-1,99:-1
}

func _start()->void:
	Engine.max_fps=0
	var args:=OS.get_cmdline_user_args()
	var sample:=[]
	for key in args:
		if key.is_valid_int():sample.append(int(key))
	if sample.is_empty():sample=CASES.keys()
	plans=Route.load_file("res://tests/routes.json")
	bank=ArtBank.new()
	scene=Playfield.new()
	menu=Presentation.new()
	root.add_child(scene)
	root.add_child(menu)
	book.prefs.touch=1
	menu.setup(bank,book,pad,JSON.parse_string(FileAccess.get_file_as_string(Route.CATALOG)))
	menu.field=scene
	await process_frame
	scene_size=root.get_visible_rect().size
	print("DEVICE ",RenderingServer.get_video_adapter_name()," / ",OS.get_name()," / ",root.size)
	for id in sample:
		for eco in [false,true]:
			book.prefs.graphics=Cadence.Preset.SPEED if eco else Cadence.Preset.QUALITY
			var p:=await open_stage(id)
			var g:=p.game
			var seek:int=CASES.get(id,180)
			while g.time<28000 and g.state==Tour.State.PLAY and not p.error:
				if seek>=0 and g.time>=seek:break
				if seek<0 and g.boss and g.boss.phase==2 and g.boss.transition<2 and g.boss.timer>18:break
				step(p)
			await _sample(p,30 if args.has("short") else 120)
			if not p.error and not problems:continue
			printerr("FAIL performance ",id," ",p.error)
			quit(1)
			return
	quit(1 if bank.problems else 0)

func _sample(p:CampaignPilot,limit:int)->void:
	var g:=p.game
	var series:={"logic_us":[],"setup_us":[],"frame_us":[],"draw_calls":[],"primitives":[]}
	var warmup:=8
	var case_time:=g.time
	for i in limit+warmup:
		if g.state!=Tour.State.PLAY or p.error:break
		var begin:=Time.get_ticks_usec()
		p.update()
		var simulated:=Time.get_ticks_usec()
		scene.motion()
		scene.advance(Runner.STEP,scene_size)
		menu.tick(Runner.STEP)
		var drawn:=Time.get_ticks_usec()
		await process_frame
		await RenderingServer.frame_post_draw
		var end:=Time.get_ticks_usec()
		if i<warmup:continue
		series.logic_us.append(simulated-begin)
		series.setup_us.append(drawn-simulated)
		series.frame_us.append(end-begin)
		series.draw_calls.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)))
		series.primitives.append(int(Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME)))
	var n:int=series.frame_us.size()
	if n<12:
		problems+=1
		return
	var stats:={"id":g.id,"eco":book.prefs.graphics==Cadence.Preset.SPEED,"start":case_time,"frames":n}
	for key in series:
		var list:Array=series[key]
		list.sort()
		stats[key]=[list[n/2],list[floori(n*.95)]]
	print("SAMPLE ",JSON.stringify(stats))
