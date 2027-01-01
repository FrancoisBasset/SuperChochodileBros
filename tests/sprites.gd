extends SceneTree

## The front pose must be reachable during actual play on every island.
## Run a complete ten-second idle at every spawn with the live simulation.
var checks:=0
var problems:=0
var bank:ArtBank

func _init()->void:
	_start.call_deferred()

func _start()->void:
	bank=ArtBank.new()
	while not bank.poll():await process_frame
	check(bank.problems.is_empty(),"load textures")
	atlas()
	mapping()
	lotus()
	var count:=0
	for id in 100:
		var before:=problems
		spawn(id)
		if before==problems:count+=1
	print("SPRITES %d/100 starts, %d checks, %d problems"%[count,checks,problems])
	quit(1 if problems else 0)

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		problems+=1
		printerr("FAIL ",label)

func atlas()->void:
	var spec:=bank.sheet
	var tiles:Array=bank.slices[spec.atlas]
	var texture:Texture2D=bank.textures[spec.atlas]
	var img:=texture.get_image()
	check(tiles.size()==22 and spec.anchors.size()==22,"21 poses, flame and pins")
	if img.is_compressed():check(img.decompress()==OK,"read compressed sprite")
	var used:={}
	for clip in spec.clips.values():
		for idx in clip.get("intro",[])+clip.frames:used[int(idx)]=true
	for i in tiles.size():
		var r:=Rect2i(tiles[i])
		var inner:=img.get_region(r).get_used_rect()
		check(Rect2i(Vector2i.ZERO,r.size).grow(-1).encloses(inner) and inner.has_area(),"transparent margin %d"%i)
		check(used.has(i),"mapped pose %d"%i)
		for j in i:
			check(not tiles[j].grow(3).intersects(tiles[i].grow(3)),"mipmap margin %d/%d"%[i,j])
	for t in [0,1,6,30,90,600,9999]:
		check(bank.pose("idle",t)==0 and bank.pose("idle",t,-1)==1,"native profiles")
		check(bank.pose("look",t,1)==20 and bank.pose("look",t,-1)==20,"direct eye contact")
	check(spec.adjust["1"].facing==-1 and spec.adjust["20"].facing==0,"left and front orientation")
	check(bank.pose("run")==4 and bank.pose("run",7)==4 and bank.pose("run",8)==3,"bound when starting a run")
	for tick in range(8,24):
		check(bank.pose("run",tick)==bank.pose("run",tick+16) and bank.pose("run",tick)!=4,"smooth stride %d"%tick)
	check(bank.pose("fire")==16 and bank.pose("flame")==21,"detached fireball")
	check(bank.pose("jump",30)==8 and bank.pose("jump",600)==8,"hold the second jumping pose")
	check(bank.pose("slide",30)==12 and bank.pose("defeat",60)==18,"resting endpoints")
	var old:Dictionary=spec.clips
	spec.clips={"idle":{"frames":[0]},"walk":{"frames":[]}}
	check(bank.pose("walk",11)==0 and bank.pose("look")==0 and bank.pose("idle",8,-1)==0,"single image fallback")
	spec.clips=old

func mapping()->void:
	var g:=Tour.new(Route.read(0))
	var h:=g.hero
	var animator:=Animator.new()
	var base:=h.ground
	for pair in [["swing",0,"swing"],["climbing",true,"climb"],["swimming",true,"swim"],
		["tumble",1,"roll"],["sliding",4,"slide"],["diving",true,"dive"],["dash",1,"dash"],
		["hit_stun",3,"hurt"],["charge",31,"charge"],["attack",20,"fire"],
		["gliding",true,"glide"],["carrying","X","carry"]]:
		var old:Variant=h.get(pair[0])
		h.set(pair[0],pair[1])
		animator.update(h,7)
		check(animator.state==pair[2],"choose "+pair[2])
		h.set(pair[0],old)
	h.idle=Runner.LOOK_TICKS
	for key in ["swing","climbing","swimming","manta","carrying","planet","bud"]:
		var old:Variant=h.get(key)
		h.set(key,{"climbing":true,"swimming":true,"carrying":"X"}.get(key,0))
		animator.update(h,610)
		check(animator.state=="look","idle when "+key)
		h.set(key,old)
	h.ground=null
	h.vel.y=150
	animator.update(h,610)
	check(animator.state=="fall","falling still reads as falling")
	h.ground=base
	h.vel=Vector2.ZERO
	animator.update(h,611,true)
	check(animator.state=="win","victory priority")
	animator.update(h,611,false,true)
	check(animator.state=="hurt","knockout priority")

func lotus()->void:
	var g:=Tour.new(Route.read(12))
	var h:=g.hero
	var pilot:=CampaignPilot.new(g,Route.load_file("res://tests/routes.json")["12"])
	# Reach the first lotus of the real 2-3 route using only the controls.
	for t in 3600:
		pilot.update()
		if pilot.error or (h.bud>=0 and h.bloom_time>3):break
	check(not pilot.error and h.bud>=0,"reach the lotus in 2-3")
	if h.bud<0:return
	var origin:=h.pos
	var view:=Animator.new()
	for t in range(h.idle,599):g.step(0,0)
	view.update(h,g.time)
	check(h.idle==599 and view.state=="jump","2-3 lotus waits 599 ticks")
	g.step(0,0)
	view.update(h,g.time)
	check(view.state=="look" and bank.pose(view.state,0,h.face)==20 and origin==h.pos,"2-3 lotus front pose")
	g.step(0,Drive.JUMP)
	view.update(h,g.time)
	check(view.state=="dash" and h.bud<0 and not h.idle,"2-3 lotus launch")

func spawn(id:int)->void:
	var g:=Tour.new(Route.read(id))
	var h:=g.hero
	var view:=Animator.new()
	var origin:=h.pos
	var aim:=h.face
	var early:=false
	var late:=false
	for i in 612:
		g.step(0,0)
		view.update(h,g.time)
		if g.time<600 and view.state=="look":early=true
		if g.time>=600 and view.state!="look":late=true
	check(g.time==612 and g.state==Tour.State.PLAY,"active game %d"%id)
	check(not early and not late and view.since==600,"exact 600th tick %d"%id)
	check(bank.pose(view.state,g.time-view.since,h.face)==20,"sees the player %d"%id)
	check(h.pos==origin and h.face==aim,"same position and aim %d"%id)
	g.step(1,Drive.JUMP)
	view.update(h,g.time)
	check(h.idle==0 and view.state=="jump" and h.vel.y<0,"responsive next jump %d"%id)
