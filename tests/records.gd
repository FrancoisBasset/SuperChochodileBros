extends SceneTree

## Compare the independent playback to the original trajectory at every tick,
## including activation state, bosses and teleports. Run without a display.
var problems:=0
var count:=0
var frames:=0
var markers:=0
var size:=0
var profiles:=""

func _init()->void:
	var args:=OS.get_cmdline_user_args()
	var plans:=Route.load_file("res://tests/routes.json")
	profiles="user://runs-%d-%d/"%[OS.get_process_id(),Time.get_ticks_usec()]
	if DirAccess.make_dir_recursive_absolute(profiles)!=OK:
		quit(1)
		return
	var ids:=Array(args)
	if ids.is_empty():ids=range(100)
	for number in ids:
		var id:=int(number)
		var d:=Route.read(id)
		for trial in [false,true]:
			run(d,plans[str(id)],trial)
			if problems:break
		if problems:break
		if id%10==9:print("MONDE ",1+id/10," • ",count," records")
	var folder:=DirAccess.open(profiles)
	for name in folder.get_files():
		folder.remove(name)
	DirAccess.remove_absolute(profiles)
	print("RECORDS %d/%d, %d ticks, %d splits, %d bytes, %d problems"%[count,ids.size()*2,frames,markers,size,problems])
	quit(1 if problems else 0)

func check(ok:bool,what:String)->bool:
	if not ok:
		problems+=1
		printerr("FAIL ",what)
	return ok

func run(d:Dictionary,plan:Array,expert:bool)->void:
	var path:=profiles+"profile%d"%d.id
	var journal:=Journal.new(path)
	var live:=Tour.new(d,{},expert)
	var race:=Encore.new(live,journal)
	var p:=CampaignPilot.new(live,plan)
	var origin:=PackedVector2Array()
	while p.idx<plan.size() and live.state==Tour.State.PLAY and live.time<30000 and not p.error:
		p.update()
		race.frame(live)
		origin.append(live.hero.pos)
	if not check(live.state==Tour.State.WON and not live.deaths,"pilot "+str(d.id)):return
	var result:=live.result()
	result.ghost=race.save_best(live)
	journal.finish(live.id,result)
	if not check(result.ghost==live.time and race.faster and not race.failed,"write "+str(d.id)):return
	journal=Journal.new(path)
	var replay:=Tour.new(d,{},expert)
	var other:=Encore.new(replay,journal)
	if not check(other.best==live.time and other.leader!=null,"read "+str(d.id)):return
	size+=FileAccess.get_file_as_bytes(race.file_name).size()
	for i in live.time:
		# Player waits at the start. Only the ghost follows the saved run.
		replay.step(0,0)
		other.frame(replay)
		if not check(other.leader!=null and other.leader.hero.pos==origin[i],"playback %d/%d"%[d.id,i+1]):return
		if other.leader.flag>=0 and other.leader.events.any(func(e):return e[0]=="checkpoint"):
			markers+=1
			if not check(other.splits.get(str(other.leader.flag))==other.leader.time,"checkpoint time"):return
	frames+=live.time
	if not check(other.leader.result()==result_without_ghost(result),"same win"):return
	if not check(replay.hero.pos==replay.stage.start and not replay.switches and not replay.defeated and replay.flag<0,"isolated player %d %s %s %d %s f%d"%[d.id,replay.hero.pos,replay.stage.start,replay.defeated,replay.switches,replay.flag]):return
	count+=1

func result_without_ghost(result:Dictionary)->Dictionary:
	var copy:=result.duplicate()
	copy.erase("ghost")
	return copy
