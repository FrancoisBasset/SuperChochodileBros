extends SceneTree

## Fast independent tests. None of the file operations touches the player's profile.
var checks:=0
var problems:=0
var temp:=""

func _init() -> void:
	temp="user://test-%d-%d/"%[OS.get_process_id(),Time.get_ticks_usec()]
	check(DirAccess.make_dir_recursive_absolute(temp)==OK,"test folder")
	test_movement()
	test_look()
	test_advanced()
	test_roll()
	test_pursuit()
	test_lotus()
	test_sunbuds()
	test_zephyr()
	test_armadillo()
	test_foam()
	test_counterweight()
	test_terrain()
	test_tunnel_clearance()
	test_damage()
	test_lancers()
	test_ice()
	test_mechanisms()
	test_sanctuaries()
	test_azure()
	test_water()
	test_guardians()
	test_constellation()
	test_wards()
	test_controls()
	test_camera()
	test_cadence()
	test_save()
	test_album()
	test_trials()
	test_replay()
	test_ribbons()
	test_editor()
	test_campaign()
	test_survey()
	test_passages()
	test_practice()
	var folder:=DirAccess.open(temp)
	if folder:
		for file in folder.get_files():
			folder.remove(file)
		DirAccess.remove_absolute(temp)
	print("CORE %d checks, %d problems"%[checks,problems])
	quit(1 if problems else 0)

func check(ok:bool,label:String) -> void:
	checks+=1
	if not ok:
		printerr("FAIL ",label)
		problems+=1

func base() -> Dictionary:
	return {
		"id":0,"rev":1,"name":"Mesure","par":15,"hint":"Traverser",
		"start":{"x":120,"y":500},"goal":{"x":2400,"y":500},
		"surfaces":[{"type":"land","x":0,"y":500,"w":2550,"h":300}],
		"fields":[],"enemies":[],"items":[]
	}

func play(g:Tour,count:int,dx:=0.0,buttons:=0) -> void:
	for i in count:
		g.step(dx,buttons)

func has_event(g:Tour,event:String) -> bool:
	return g.events.any(func(e):return e[0]==event)

func test_movement() -> void:
	var g:=Tour.new(base())
	var hero:=g.hero
	check(hero.ground!=null,"feet spawn on floor")
	play(g,7,1)
	check(hero.vel.x==Runner.WALK_SPEED,"walk")
	play(g,10,1)
	check(hero.vel.x==Runner.RUN_SPEED,"run")
	play(g,14)
	check(hero.pos.y==500 and hero.vel.is_zero_approx(),"stop")
	g.step(0,Drive.JUMP)
	check(not hero.ground and hero.jumping==1 and hero.vel.y<0 and has_event(g,"jump"),"jump")
	play(g,20,0,Drive.JUMP)
	check(hero.pos.y<370,"long press")
	g.step(0,0)
	g.step(0,Drive.JUMP)
	check(hero.jumping==2 and has_event(g,"double"),"double jump")
	play(g,20,0,Drive.JUMP)
	check(hero.pos.y<250,"double ascent")
	g.step(0,0)
	g.step(0,Drive.JUMP)
	check(not has_event(g,"double") and hero.vel.y>-200,"no third jump")
	g.step(0,Drive.DOWN)
	check(hero.diving and hero.vel.y==980,"dive")
	play(g,17)
	check(hero.ground!=null and hero.pulse>0 and not hero.diving,"ground pound")
	g.step(1,Drive.DOWN)
	check(hero.height()==29 and hero.sliding and hero.vel.x>Runner.RUN_SPEED,"slide")
	play(g,30)
	check(hero.height()==Runner.HEIGHT,"stand")
	var fast:=Tour.new(base())
	fast.step(0,Drive.JUMP)
	play(fast,15)
	check(fast.hero.pos.y>450,"tap controls jump height")
	var hole:=base()
	hole.surfaces[0].w=145
	var gap:=Tour.new(hole)
	while gap.hero.ground and gap.time<40:gap.step(1,0)
	play(gap,2,1)
	gap.step(1,Drive.JUMP)
	check(gap.hero.jumping==1 and gap.hero.vel.y<0,"coyote grace")
	var buffered:=Tour.new(base())
	buffered.hero.pos.y=480
	buffered.hero.ground=null
	buffered.hero.grace=0
	buffered.hero.jumping=2
	buffered.hero.vel.y=460
	play(buffered,5,0,Drive.JUMP)
	check(buffered.hero.jumping==1 and buffered.hero.vel.y<0,"buffered landing jump")
	g.step(0,Drive.FIRE)
	check(g.shots.size()==1 and g.shots[0].ally and has_event(g,"fire"),"breath")
	play(g,19,0,Drive.FIRE)
	check(g.shots.size()==1,"cooldown")
	g.step(0,Drive.FIRE)
	check(g.shots.size()==1,"hold without continuous fire")
	play(g,13,0,Drive.FIRE)
	check(g.hero.charge==Runner.CHARGE_TICKS,"hold to charge")
	g.step(0,0)
	check(g.shots.size()==2 and g.shots[1].power==3 and has_event(g,"nova"),"charged release")
	play(g,80)
	check(g.shots.is_empty(),"expired fire removed")

func test_look()->void:
	var g:=Tour.new(base())
	var ani:=Animator.new()
	var h:=g.hero
	h.face=-1
	var at:=h.pos
	play(g,599)
	ani.update(h,g.time)
	check(ani.state=="idle" and h.idle==599,"quiet through tick 599")
	g.step(0,0)
	ani.update(h,g.time)
	check(ani.state=="look" and ani.since==600,"looks at the player at ten seconds")
	play(g,720)
	ani.update(h,g.time)
	check(ani.state=="look" and ani.since==600 and h.idle==600,"holds gaze instead of sleeping")
	check(h.pos==at and h.face==-1 and h.ground!=null,"cosmetic turn keeps feet and aim")
	ani.update(h,g.time,true)
	check(ani.state=="win","victory takes priority over looking")
	for button in [Drive.UP,Drive.USE,Drive.DOWN,Drive.JUMP,Drive.FIRE]:
		g=Tour.new(base())
		h=g.hero
		play(g,600)
		ani.update(h,g.time)
		g.step(0,button)
		ani.update(h,g.time)
		check(ani.state!="look" and not h.idle,"wake on button %d"%button)
		play(g,610,0,button)
		check(not h.idle,"held input prevents gaze %d"%button)
		if button==Drive.FIRE:g.step(0,0) # Charged release is itself an attack.
		play(g,599)
		ani.update(h,g.time)
		check(ani.state!="look" and h.idle==599,"restart full delay %d"%button)
		g.step(0,0)
		ani.update(h,g.time)
		check(ani.state=="look","resume gaze %d"%button)
	for direction in [-1,1]:
		g.step(direction,0)
		ani.update(h,g.time)
		check(ani.state!="look" and not h.idle and h.face==direction,"turn immediately")
		play(g,600)
		ani.update(h,g.time)
		check(ani.state=="look","gaze in both directions")
	h.hurt(h.pos+Vector2.RIGHT,g.events,g.stage)
	ani.update(h,g.time)
	check(ani.state=="hurt" and not h.idle,"react to hits while looking")
	h.spawn(at,g.stage)
	ani.update(h,g.time)
	check(ani.state=="idle" and not h.idle,"new timer on respawn")

func test_roll()->void:
	var level:=base()
	level.surfaces[0].w=175
	level.surfaces.append({"type":"slope","x":175,"y":500,"w":475,"h":400,"dy":201})
	level.surfaces.append({"type":"land","x":650,"y":701,"w":150,"h":350})
	level.surfaces.append({"type":"land","x":1194,"y":601,"w":1300,"h":350})
	level.surfaces.append({"type":"amber","x":691,"y":606,"w":54,"h":95})
	level.enemies=[{"type":"guard","x":451,"y":617,"travel":20,"skin":2}]
	var g:=Tour.new(level)
	play(g,18,1)
	play(g,26,1,Drive.DOWN)
	check(g.hero.tumble>0 and g.hero.vel.x==Runner.ROLL_SPEED and g.hero.sliding>0,"rolling downhill")
	check(g.enemies[0].slope==g.stage.all[1] and g.defeated==1,"roll through a guard on the bank")
	while g.hero.pos.x<730 and g.time<83:g.step(1,0)
	check(g.stage.all[4].broken and g.hero.tumble>0,"roll pierces amber")
	g.step(1,Drive.JUMP)
	check(has_event(g,"launch") and g.hero.vel.y< -770,"roll launch")
	play(g,57,1,Drive.JUMP)
	check(g.hero.ground==g.stage.all[3] and g.hero.tumble==0,"carry momentum across a gap")
	g=Tour.new(level)
	play(g,18,1)
	play(g,13,1,Drive.USE)
	g.step(-1,0)
	check(not g.hero.tumble and not g.hero.sliding,"turn against spin to brake")
	play(g,1,-1)
	check(g.hero.vel.x<Runner.ROLL_SPEED,"release control after roll")
	g=Tour.new(level)
	play(g,18,1)
	play(g,13,1,Drive.DOWN)
	g.step(1,Drive.JUMP)
	g.step(1,0)
	g.step(1,Drive.JUMP)
	check(not g.hero.tumble and g.hero.jumping==2,"double jump cancels roll")
	g=Tour.new(level)
	play(g,18,1)
	play(g,13,1,Drive.DOWN)
	g.hero.hurt(g.hero.pos,g.events,g.stage)
	check(not g.hero.tumble,"damage stops roll")

func test_pursuit()->void:
	var d:=base()
	d.fields=[{"type":"hunt","x":250,"y":50,"w":1480,"h":852,"a":450,"phase":42,"speed":291}]
	d.surfaces.append_array([{"type":"rusk","x":889,"y":394,"w":129,"h":43,"phase":1},
		{"type":"rusk","x":510,"y":454,"w":191,"h":48}])
	var g:=Tour.new(d)
	var q:=g.hunts[0]
	check(not q.t and q.decks[0].id==2,"route sorted by physical position")
	play(g,90)
	check(not q.t,"dormant until entry")
	g.hero.pos.x=263
	g.step(1,0)
	check(q.t==1 and has_event(g,"hunt"),"start cue")
	play(g,42)
	check(not q.next and g.hero.hp==Runner.MAX_HP,"no damage during cue")
	g.hero.pos=Vector2(959,394)
	g.hero.ground=q.decks[1]
	g.step(0,0)
	var catchup:=q.nose
	check(has_event(g,"chill") and q.pause and q.bells==1,"golden bell stops Gobe-pont")
	play(g,Pursuit.STUN-1)
	check(catchup==q.nose and q.bells==1,"cannot farm bells")
	for i in 235:
		g.step(0,0)
		if q.catches:break
	check(q.catches==1 and not q.decks[0].enabled,"bite removes plank")
	check(g.hero.vel.x>300 and g.hero.vel.y< -600 and g.hero.hp==3,"bite launches toward next plank")
	g.hero.pos=Vector2(1740,500)
	g.hero.vel=Vector2.ZERO
	g.step(0,0)
	check(q.won and g.switches.has(q.key) and g.style_points==0,"escape without clean run bonus")
	play(g,Pursuit.GRACE+1)
	check(q.decks[0].enabled and q.decks[1].enabled,"traversable on the way back")
	g.hero.pos.x=505
	play(g,77)
	check(q.off==Pursuit.GRACE,"no second chase")
	g=Tour.new(d)
	q=g.hunts[0]
	g.hero.pos.x=258
	g.step(0,0)
	g.hero.pos.x=1775
	g.step(0,0)
	check(g.style_points==650,"clean escape reward")
	g.hero.pos.x=252
	play(g,3)
	check(g.style_points==650,"no repeated reward")
	d.fields[0].speed=705
	check(not Route.validate(d,false).is_empty(),"hunt speed validated")

func test_lotus()->void:
	var level:=base()
	level.surfaces[0].w=180
	level.surfaces.append({"type":"bridge","x":779,"y":815,"w":287,"h":54,"link":"petals"})
	level.fields=[{"type":"lotus","x":227,"y":528,"w":152,"h":152,"travel":20,"a":-12,"period":190,"speed":967,"link":"petals"}]
	var g:=Tour.new(level)
	var h:=g.hero
	for i in 45:
		g.step(1,0)
		if h.bud==0:break
	check(has_event(g,"catch") and g.switches.has("petals") and h.bud==0,"lotus catch energizes bridge")
	var flower:Dictionary=level.fields[0]
	var origin:=Route.box(flower).get_center()
	play(g,7,0,Drive.JUMP)
	check(g.stage.all[1].enabled and h.bud==0 and h.center()==origin,"no repeated launch while holding")
	var ani:=Animator.new()
	play(g,599)
	ani.update(h,g.time)
	check(h.idle==599 and ani.state=="jump","close the flower without turning early")
	g.step(0,0)
	ani.update(h,g.time)
	check(h.idle==600 and ani.state=="look" and h.center()==origin,"face player in lotus at ten seconds")
	# Launch at the original phase, after four complete turns.
	play(g,4*int(flower.period)+1-600)
	ani.update(h,g.time)
	check(ani.state=="look" and h.bud==0,"keep watching while petals turn")
	var v:=Fields.petals(flower,g.t+1)
	g.step(0,Drive.JUMP)
	ani.update(h,g.time)
	check(ani.state=="dash" and not h.idle,"jump immediately ends the look")
	check(h.pollen==31 and h.bud<0 and has_event(g,"sling"),"new jump launches")
	play(g,25,1)
	check(h.center().distance_to(Fields.arc(origin,v,26))<0.03,"physical trajectory matches guide")
	g.step(1,Drive.JUMP)
	check(h.jumping==2 and not h.pollen and h.vel.y< -420,"recover with a mid-flight leap")
	g=Tour.new(level)
	play(g,44,1)
	g.step(0,Drive.DOWN)
	check(g.hero.bud==-1 and g.hero.vel.y>0 and not g.hero.pollen,"drop out of flower")
	play(g,6)
	check(g.hero.bud<0,"do not recatch on release")
	for kind in ["lotus","planet","rail","slope"]:
		var corrupt:=base()
		var field:={"type":kind,"x":306,"y":510}
		if kind=="slope":corrupt.surfaces.append(field)
		else:corrupt.fields.append(field)
		check(not Route.validate(corrupt,false).is_empty(),"missing extent rejected "+kind)
	check(Route.validate(level,false).is_empty(),"lotus circuit valid")
	level.fields[0].w=216
	check(not Route.validate(level,false).is_empty(),"reject misshapen flower")

func test_counterweight()->void:
	var d:=base()
	var right:={"type":"pulley","x":468,"y":586,"w":175,"h":51,"dy":118,"speed":157,"link":"pair"}
	var left:={"type":"pulley","x":38,"y":500,"w":192,"h":51,"dy":118,"speed":157,"link":"pair"}
	d.surfaces=[right,left,{"type":"gate","x":820,"y":14,"w":58,"h":650,"link":"pair"}]
	check(Route.validate(d,false).is_empty(),"valid pan pair")
	var g:=Tour.new(d)
	var pair:=g.stage.balances[0]
	check(pair.left.id==1 and g.hero.ground==pair.left,"pan ordering independent of creation order")
	play(g,14)
	check(pair.distance>19 and pair.distance<40 and not g.switches.has("pair"),"load moves pan progressively")
	check(is_equal_approx(g.hero.pos.y,pair.left.rect.position.y) and is_equal_approx(pair.left.delta.y,-pair.right.delta.y),"rider follows moving counterweight")
	var amount:=pair.distance
	play(g,64)
	check(is_equal_approx(pair.distance,118) and g.switches.has("pair") and not g.stage.all[2].enabled,"bottom stop unlocks exit")
	play(g,14)
	check(not has_event(g,"weigh") and is_equal_approx(g.hero.pos.y,618.0),"single activation at stop")
	g.hero.spawn(Vector2(554,468),g.stage)
	play(g,31)
	check(pair.distance<amount+30 and is_equal_approx(pair.right.rect.position.y+pair.left.rect.position.y,1086),"right pan inverts load")
	for j in 290:pair.tick(null,g.stage,g.switches,g.events)
	check(absf(pair.distance)<0.02 and not g.stage.all[2].enabled,"unloaded scale returns without closing exit")
	d.surfaces.remove_at(1)
	check(not Route.validate(d,false).is_empty(),"incomplete pan pair rejected")
	d.surfaces.append(left)
	left.dy=91
	check(not Route.validate(d,false).is_empty(),"reject inconsistent pan travel")
	var doc:=LevelDocument.new()
	doc.blank(4)
	var initial:int=doc.level.surfaces.size()
	doc.add("surfaces","pulley",Vector2(641,277))
	check(doc.level.surfaces.size()==initial+2 and Route.validate(doc.level).is_empty(),"one click inserts both pans")
	doc.clone_selection()
	check(doc.level.surfaces.size()==initial+4 and Route.validate(doc.level).is_empty() and doc.partner()==initial+2,"copy the pair with its own link")
	doc.select("surfaces",doc.partner())
	doc.delete_selection()
	check(doc.level.surfaces.size()==initial+2 and Route.validate(doc.level).is_empty(),"delete either pan to remove both")
	check(doc.restore() and doc.partner()==initial+3,"undo deletion restores pair and selection")
	check(doc.restore() and doc.restore() and doc.level.surfaces.size()==initial,"one undo per pair")

func test_terrain() -> void:
	var stage:=base()
	stage.surfaces.append({"type":"ceiling","x":199,"y":365,"w":302,"h":99})
	var g:=Tour.new(stage)
	play(g,30,1)
	check(is_equal_approx(g.hero.pos.x,182.0),"solid wall")
	g.step(1,Drive.DOWN)
	play(g,33,1)
	check(g.hero.pos.x>410 and g.hero.sliding>0,"stay small under tunnel")
	play(g,26,1)
	check(g.hero.pos.x>536 and not g.hero.sliding,"clear tunnel")
	var box:=base()
	box.surfaces.append({"type":"stone","x":40,"y":325,"w":250,"h":55})
	g=Tour.new(box)
	play(g,7,0,Drive.JUMP)
	check(g.hero.pos.y>=437 and g.hero.vel.y>=0,"head collision")
	var thin:=base()
	thin.surfaces.insert(0,{"type":"ledge","x":40,"y":399,"w":250,"h":6})
	thin.start.y=399
	g=Tour.new(thin)
	g.step(0,Drive.DOWN|Drive.JUMP)
	play(g,29)
	check(g.hero.ground!=null and g.hero.pos.y==500,"drop through ledge")
	var moving:=base()
	moving.surfaces[0].merge({"dx":64,"dy":40,"period":160})
	moving.surfaces[0].type="move"
	g=Tour.new(moving)
	play(g,40)
	check(g.hero.pos.is_equal_approx(Vector2(184,540)),"carried by moving platform")
	play(g,120)
	check(g.hero.pos.is_equal_approx(Vector2(120,500)),"platform returns")
	for kind in ["sand","cloud","crumble"]:
		var panel:=Platform.new({"type":kind,"x":10,"y":0,"w":200,"h":80},0)
		panel.touch(2)
		panel.tick(85,{})
		check(not panel.enabled,"disappear "+kind)
		panel.tick(205,{})
		check(panel.enabled and panel.rect==panel.original,"return "+kind)
	var elastic:=base()
	elastic.surfaces[0].type="spring"
	g=Tour.new(elastic)
	g.step(0,0)
	check(g.hero.vel.y<-1000 and not g.hero.ground,"spring")
	var box2:=base()
	box2.surfaces.append({"type":"glass","x":200,"y":392,"w":50,"h":108})
	g=Tour.new(box2)
	play(g,10,0,Drive.FIRE)
	check(g.stage.all[1].broken,"glass broken by fire")
	var pie:=base()
	pie.surfaces.insert(0,{"type":"crust","x":57,"y":420,"w":182,"h":20})
	pie.start.y=420
	g=Tour.new(pie)
	play(g,10,0,Drive.JUMP)
	g.step(0,Drive.DOWN)
	play(g,20)
	check(g.stage.all[0].broken and g.hero.pos.y==500,"dive breaks crust")

func test_tunnel_clearance() -> void:
	# On tick 26 the last 7.42 units of a slide can bring just one shoulder
	# under the lintel. The standing body must fit before the slide expires.
	for direction in [1,-1]:
		for overlap in [0.25,2.0,7.0]:
			var data:=base()
			var edge:=840.0+float(direction)*(26.0*445.0*Runner.STEP+Runner.HALF-float(overlap))
			var x:=edge if direction==1 else edge-185.0
			data.surfaces.append({"type":"ceiling","x":x,"y":73,"w":185,"h":388})
			var g:=Tour.new(data)
			g.hero.pos.x=840
			var lintel:=g.stage.all[1].rect
			g.step(direction,Drive.DOWN)
			play(g,25,direction)
			check(g.hero.sliding==1 and g.stage.head_blocked(g.hero.pos,Runner.HEIGHT),"last slide tick")
			g.step(direction,Drive.JUMP)
			check(g.hero.sliding>0 and not g.hero.body().intersects(lintel),"do not stand or jump into lintel")
			var overlaps:=false
			for tick in 35:
				g.step(direction,0)
				if g.hero.body().intersects(lintel):overlaps=true
			check(not overlaps and not g.hero.sliding and (g.hero.pos.x-edge)*direction>202,"stand beyond exit")
	var dead_end:=base()
	dead_end.surfaces.append({"type":"ceiling","x":185,"y":404,"w":300,"h":54})
	dead_end.surfaces.append({"type":"shale","x":464,"y":458,"w":69,"h":42})
	var stuck:=Tour.new(dead_end)
	play(stuck,56,1,Drive.DOWN)
	check(stuck.hero.sliding>0 and stuck.hero.pos.x==447,"stop crouched at a low wall")
	play(stuck,48,-1)
	check(not stuck.hero.sliding and stuck.hero.pos.x<167,"slide out of a dead end")
	# A hit may end the attack, but cannot create space to stand up.
	var danger:=base()
	danger.surfaces.append({"type":"ceiling","x":199,"y":365,"w":185,"h":99})
	danger.fields.append({"type":"spikes","x":247,"y":476,"w":42,"h":24})
	var hit:=Tour.new(danger)
	hit.step(1,Drive.DOWN)
	var overlap_on_hit:=false
	var knocked_back:=false
	for tick in 72:
		hit.step(1,0)
		if hit.hero.body().intersects(hit.stage.all[1].rect):overlap_on_hit=true
		if hit.hero.hit_stun and hit.hero.vel.x<0:knocked_back=true
	check(hit.hero.hp==3 and knocked_back,"knockback in tunnel")
	check(not overlap_on_hit and hit.hero.pos.x>401 and not hit.hero.sliding,"clear tunnel after damage")

func test_damage() -> void:
	var data:=base()
	data.fields.append({"type":"spikes","x":96,"y":458,"w":82,"h":42})
	var g:=Tour.new(data)
	g.step(0,0)
	check(g.hero.hp==3 and has_event(g,"hurt"),"hazard damage")
	check(g.hero.last_contact=="spikes","name the obstacle")
	g.hero.hp=0
	g.hero.hurt(g.start,g.events,g.stage,"shot")
	check(Outcome.hint(g).contains("pointes"),"invulnerability preserves reason")
	g.hero.hp=3
	play(g,60)
	check(g.hero.hp==3,"invulnerable after hit")
	g=Tour.new(data)
	g.hero.shield=40
	g.step(0,0)
	check(g.hero.hp==Runner.MAX_HP and not g.hero.shield,"shield")
	check(g.hero.last_contact=="","deflected contact excluded")
	var field:={"type":"laser","x":66,"y":458,"w":120,"h":30,"period":100}
	check(not Fields.active(field,15) and Fields.warning(field,51) and Fields.active(field,76),"hazard warning")
	var data2:=base()
	data2.enemies.append({"type":"walk","skin":0,"x":120,"y":500,"speed":0,"travel":1})
	data2.start.y=356
	g=Tour.new(data2)
	play(g,20)
	check(g.enemies[0].dead and g.defeated==1 and g.hero.vel.y<0,"bounce")
	data2.enemies[0].skin=2
	g=Tour.new(data2)
	play(g,20)
	check(g.hero.hp==3 and not g.enemies[0].dead,"spiny foe")
	g=Tour.new(data2)
	play(g,2)
	g.step(0,Drive.DOWN)
	play(g,6)
	check(g.enemies[0].dead and g.hero.hp==4,"pound spines")
	g=Tour.new(base())
	g.hero.lives=1
	g.hero.pos.y=1250
	g.step(0,0)
	check(g.state==Tour.State.FALL and g.hero.lives==0,"fall costs life")
	play(g,53)
	check(g.state==Tour.State.LOST and has_event(g,"lost"),"game over")
	var beam:=Shot.new("beam",Vector2(70,80),Vector2.ZERO,1,5,2)
	beam.area=Vector2(60,300)
	var target:=Rect2(67,50,6,12)
	beam.update(Vector2.ZERO)
	check(not beam.hits(target),"telegraph harmless")
	beam.update(Vector2.ZERO)
	check(beam.hits(target),"delayed area hits")
	for i in 6:beam.update(Vector2.ZERO)
	check(not beam.hits(target),"area expires")

func test_ice()->void:
	var level:=base()
	level.items=[{"type":"snowdrop","x":137,"y":475,"value":342}]
	level.enemies=[{"type":"chomper","x":321,"y":475,"travel":33,"dy":31,"period":163,"link":"Givre"}]
	level.surfaces.append({"type":"gate","x":849,"y":0,"w":49,"h":500,"link":"Givre"})
	var g:=Tour.new(level)
	var f:=g.enemies[0]
	g.step(0,0)
	check(g.hero.rime==342 and has_event(g,"rime"),"frost crown")
	g.step(0,Drive.FIRE)
	play(g,21)
	check(f.chill>0 and not f.dead and not f.strike(3,g.events),"croquepom can be iced but not killed")
	var pin:=f.pos
	play(g,75)
	check(pin==f.pos and f.chill>0,"ice stops the orbit")
	play(g,81)
	check(pin!=f.pos and not f.chill,"defrost and fly again")
	g.step(0,Drive.FIRE)
	play(g,24)
	g.hero.pos=f.pos-Vector2(0,67)
	g.hero.ground=null
	g.hero.vel.y=468
	g.step(0,0)
	check(g.hero.vel.y< -770 and not f.chill and f.strummed and has_event(g,"carom"),"frozen carom")
	g.step(0,0)
	check(not g.stage.all[-1].enabled and g.hero.dashes==1,"spring opens route")
	g.hero.spawn(Vector2(137,500),g.stage)
	check(not g.hero.rime,"revoke after death")
	g.step(0,0)
	check(g.hero.rime>0,"crown regrows")
	g=Tour.new(level)
	f=g.enemies[0]
	g.step(0,0)
	g.hero.pos=f.pos
	g.step(0,0)
	check(g.hero.hits==1,"unfrozen teeth hurt")
	level.enemies=[{"type":"guard","x":296,"y":500,"travel":15}]
	g=Tour.new(level)
	g.step(0,0)
	play(g,30,0,Drive.FIRE)
	check(g.enemies[0].chill and not g.enemies[0].dead,"crown freezes armor")
	g.step(1,Drive.DOWN)
	play(g,29,1,Drive.DOWN)
	check(g.enemies[0].dead and g.defeated==1,"slide shatters frozen armor")

func test_lancers()->void:
	var level:=base()
	level.enemies=[{"type":"lancer","link":"A","x":433,"y":500,"travel":134}]
	level.surfaces.append({"type":"gate","x":654,"y":62,"w":43,"h":438,"link":"A"})
	var g:=Tour.new(level)
	var f:=g.enemies[0]
	g.step(0,0)
	check(f.braced and f.telegraph and f.rush>60 and f.face<0,"Pavois wind-up")
	var target:=f.endpoint
	g.hero.pos.x=604
	play(g,39)
	check(f.face<0 and f.endpoint==target and f.pos.x==433,"lancer commits to direction")
	play(g,27)
	check(f.rest>0 and not f.braced and is_equal_approx(f.pos.x,target),"exposed while braking")
	play(g,111)
	check(f.face>0 and f.braced,"turn and brace again")
	g=Tour.new(level)
	f=g.enemies[0]
	g.step(0,Drive.FIRE)
	play(g,30)
	check(not f.dead and f.braced and f.ricochet>0,"light shot bounced")
	g=Tour.new(level)
	f=g.enemies[0]
	play(g,Runner.CHARGE_TICKS+1,0,Drive.FIRE)
	play(g,22)
	check(not f.dead and not f.braced and f.crack>0 and not f.rush,"charged shot breaks shield")
	g.step(0,Drive.FIRE)
	play(g,37)
	check(f.dead and g.defeated==1 and g.switches.has("A") and not g.stage.all[1].enabled,"second hit opens gate")
	level.enemies.append({"type":"lancer","link":"A","x":577,"y":500,"travel":71})
	g=Tour.new(level)
	g.step(0,0)
	g.shots.append(Shot.new("fire",Vector2(464,468),Vector2(-560,0)))
	play(g,4)
	check(g.enemies[0].dead and not g.switches.has("A") and g.stage.all[1].enabled,"back shot, gate still locked")
	g.hero.pos=Vector2(577,413)
	g.hero.ground=null
	g.hero.vel.y=456
	play(g,7)
	check(g.enemies[1].dead and g.hero.hp==4 and g.hero.vel.y<0 and g.switches.has("A"),"two sentries and stomp")
	g=Tour.new(level)
	g.step(0,0)
	g.hero.pos=Vector2(385,477)
	g.hero.ground=null
	g.step(1,Drive.USE)
	g.step(1,0)
	check(g.hero.hp==4 and g.hero.vel.x<0 and not g.enemies[0].dead,"dash bounces off guard")

func test_mechanisms() -> void:
	var data:=base()
	data.items=[
		{"type":"lever","x":120,"y":472,"link":"A"},
		{"type":"torch","x":250,"y":468,"link":"B","requires":"A"},
		{"type":"orb","x":422,"y":462,"link":"C"},
		{"type":"socket","x":655,"y":463,"link":"C"},
		{"type":"warp","x":900,"y":462,"to_x":1590,"to_y":500},
		{"type":"switch","x":1614,"y":468,"link":"D","value":35}]
	data.surfaces.append({"type":"gate","x":328,"y":240,"w":62,"h":260,"link":"A+B"})
	data.surfaces.append({"type":"gate","x":740,"y":240,"w":62,"h":260,"link":"C"})
	data.surfaces.append({"type":"bridge","x":1690,"y":445,"w":90,"h":36,"link":"D"})
	var g:=Tour.new(data)
	play(g,14,0,Drive.FIRE)
	check(not g.taken.has(1) and not g.switches.has("B"),"ordered torch")
	g.step(0,Drive.USE)
	check(g.switches.has("A") and g.stage.all[1].enabled,"partial channel")
	play(g,24,0,Drive.FIRE)
	check(g.switches.has("B") and not g.stage.all[1].enabled,"cross circuit")
	play(g,51,1)
	g.step(1,Drive.USE)
	check(g.hero.carrying=="C" and g.taken.has(2),"carry")
	play(g,37,1)
	g.step(1,Drive.USE)
	check(g.hero.carrying=="" and g.switches.has("C"),"deposit")
	play(g,37,1)
	g.step(0,Drive.USE)
	check(g.hero.pos==Vector2(1590,500) and g.camera_cut and g.hero.invul,"warp")
	g.step(0,0)
	g.step(0,Drive.USE)
	g.step(0,0)
	check(g.stage.all[3].enabled and not g.snapshot().switches.has("D"),"temporary bridge")
	play(g,36)
	check(not g.stage.all[3].enabled,"bridge times out")
	data=base()
	data.items=[{"type":"plate","x":120,"y":500,"link":"P"},{"type":"gong","x":238,"y":483,"link":"G"}]
	g=Tour.new(data)
	play(g,12,0,Drive.JUMP)
	g.step(0,Drive.DOWN)
	play(g,10)
	check(g.switches.has("P"),"plate")
	g.step(1,Drive.DOWN)
	play(g,16,1)
	check(g.switches.has("G"),"gong")
	data=base()
	for kind in ["shield","magnet","haste","life","secret","shard"]:
		data.items.append({"type":kind,"x":120,"y":474})
	for i in 3:data.items.append({"type":"star","x":123,"y":471,"value":i})
	for i in 50:data.items.append({"type":"coin","x":226,"y":471})
	g=Tour.new(data)
	play(g,4)
	check(g.hero.magnet and g.hero.shield and g.hero.haste,"powerups")
	check(g.coins==50 and g.hero.lives==5,"coin magnet and extra lives")
	check(g.stars==7 and g.secret and g.shards==1,"collection complete")
	play(g,790)
	check(not g.hero.magnet and not g.hero.shield and not g.hero.haste,"powers expire")
	g.hero.hp=0
	play(g,60)
	check(g.hero.lives==4 and g.coins==50,"life and coin rewards cannot be collected twice on retry")
	g.hero.hp=0
	play(g,60)
	check(g.hero.lives==3,"each death still costs one life")
	data=base()
	data.items=[{"type":"coin","x":120,"y":408},{"type":"coin","x":120,"y":395}]
	g=Tour.new(data)
	g.step(0,0)
	check(g.coins==1 and g.taken.has(0),"crest picks up only the nearer coin")
	g.step(0,Drive.JUMP)
	check(g.coins==2,"jump for higher coin")

func test_water() -> void:
	var data:=base()
	data.fields=[{"type":"current","x":0,"y":210,"w":850,"h":470,"force":84}]
	var g:=Tour.new(data)
	play(g,22,0,Drive.UP)
	check(g.hero.swimming and g.hero.pos.y<410 and g.hero.pos.x>142,"current and ascent")
	play(g,24,0,Drive.DOWN)
	check(g.hero.pos.y>480 and not g.hero.diving,"swim down")
	g.step(0,Drive.JUMP)
	check(g.hero.vel.y< -450,"swim jump")
	data.fields=[{"type":"vine","x":104,"y":156,"w":36,"h":351}]
	g=Tour.new(data)
	play(g,41,0,Drive.UP)
	check(g.hero.climbing and g.hero.pos.y<350,"climb")
	g.step(-1,Drive.JUMP)
	check(not g.hero.climbing and g.hero.vel.y< -590 and g.hero.vel.x<0,"jump from vine")
	data.fields=[{"type":"wind","x":85,"y":120,"w":112,"h":400,"force":-540}]
	g=Tour.new(data)
	play(g,27)
	check(g.hero.pos.y<325,"wind lift")
	data.fields=[{"type":"gravity","x":85,"y":120,"w":112,"h":400,"force":0.4}]
	g=Tour.new(data)
	play(g,27,0,Drive.JUMP)
	check(is_equal_approx(g.hero.pos.y,249.62),"low gravity")

func test_guardians() -> void:
	for world in 10:
		var sample:=base()
		sample.boss={"x":1050,"y":500}
		sample.id=world*10+9
		sample.items=[{"type":"star","x":1236,"y":459,"value":2}]
		var fight:=Tour.new(sample)
		fight.hero.pos.x=1215
		fight.step(0,0)
		check(fight.boss.active and not fight.stars,"the final star waits for its guardian")
		check(fight.stage.left==1050+Guardian.WEST and fight.stage.right==1050+Guardian.EAST,"arena closes")
		fight.boss.dead=true
		fight.step(0,0)
		check(fight.stars==4 and fight.stage.left==fight.stage.start.x-110 and fight.stage.right>fight.stage.goal.x,"arena and prize unlock")
		var b:=Guardian.new(world,Vector2(1050,500))
		var h:=Runner.new()
		h.pos=Vector2(560,500)
		var threats:Array[Shot]=[]
		var signals:=[]
		var moves:={}
		var phases:={}
		check(not b.hit(b.weak(),1,threats,signals),"dormant guardian")
		for i in 850:
			b.step(h,threats,signals)
			if b.timer==36:
				moves[b.action]=true
				check(b.warning()==1 and b.boundary()==1,"all first volleys have a warning")
		check(moves.size()>=3 and not threats.is_empty(),"patterns "+str(world))
		var total:=0
		while total<5000 and not b.dead:
			total+=1
			b.step(h,threats,signals)
			if not b.transition and b.timer in [78,100]:
				check((b.warning()==1)==b.casts(b.timer),"extra volley warning")
			if b.open:
				phases[b.phase]=true
				check(not b.hit(b.pos+Vector2(230,0),2,threats,signals),"body armored")
				if b.tough():check(not b.hit(b.weak(),1,threats,signals),"reinforced seal rejects simple fire")
				check(b.hit(b.weak(),2 if b.tough() else 1,threats,signals),"seal exposed")
				check(not b.hit(b.weak(),1,threats,signals),"no repeat hit in stun")
		check(b.dead and b.hp==0 and phases.size()==3 and threats.is_empty(),"3 phase victory "+str(world))

func test_constellation()->void:
	var d:=base()
	d.boss={"x":1050,"y":500}
	d.id=99
	d.surfaces.append({"type":"move","x":420,"y":320,"w":172,"h":42,"dx":56})
	var g:=Tour.new(d)
	var b:=g.boss
	var sky:=b.sky
	var h:=g.hero
	b.hp=1
	b.active=true
	b.phase=2
	b.open=true
	check(b.hit(b.weak(),2,g.shots,g.events),"last seal starts the constellation")
	check(b.aligning() and not b.dead and has_event(g,"awaken"),"the sky is still locked")
	h.hp=1
	for i in 9:
		if i%3==0:h.ground=sky.goal()
		sky.contact(h,g.shots,g.events)
		check(sky.count==i,"no early or repeated hits on a hidden platform")
		for t in (81 if i%3==0 else 21):b.step(h,g.shots,g.events)
		check(sky.goal().enabled and not sky.old[0].enabled,"only the new platforms are active")
		check(not g.shots.is_empty(),"the constellation fires back")
		check(not b.hit(b.weak(),2,g.shots,g.events),"charged shots cannot skip the jumps")
		h.ground=sky.tiles[(Constellation.ORDER[i]+1)%3]
		sky.contact(h,g.shots,g.events)
		check(sky.count==i,"unlit dais has no effect")
		h.ground=sky.goal()
		h.pos=sky.point()
		sky.contact(h,g.shots,g.events)
		check(sky.count==i+1 and not b.dead,"a lit dais powers one island")
		if i%3==2:
			check(h.hp==mini(Runner.MAX_HP,2+i/3) and g.shots.is_empty(),"a trio heals and cancels all shots")
	check(sky.goal()==null and has_event(g,"align"),"all nine islands are lit")
	for t in Constellation.FINISH-1:b.step(h,g.shots,g.events)
	check(b.dead and b.hp==0 and has_event(g,"seal"),"final victory after the light beams")
	check(not sky.active and sky.old[0].enabled and not sky.tiles[1].enabled,"restore arena after the finale")

func test_wards()->void:
	var g:=Tour.new(base())
	var h:=g.hero
	var seen:={}
	for world in 10:
		var b:=Guardian.new(world,Vector2(1050,500),true)
		b.active=true
		var w:=b.ward
		for part in 3:
			b.phase=part
			w.begin(part)
			check(b.locked()==bool(w.route.size()),"arena set-up")
			for i in w.route.size():
				var kind:=w.kind
				var events:=[]
				var shots:Array[Shot]=[]
				var a:=w.at
				check(w.index==i and Ritual.CLUE.has(kind) and Ritual.LABEL.has(kind),"target localized")
				seen[kind]=true
				b.open=true
				check(not b.hit(b.weak(),2,shots,events),"lock holds against charged shots")
				b.open=false
				h.spawn(Vector2(a.x,500),g.stage)
				w.contact(h,h.pos,g.stage,events)
				check(w.index==i,"standing still is never enough")
				match kind:
					"cap":
						h.pos=a
						h.vel.y=35
						w.contact(h,a-Vector2(0,2),g.stage,events)
						check(h.vel.y< -700,"golden bounce")
					"gear":
						h.sliding=4
						w.contact(h,h.pos,g.stage,events)
					"wind":
						h.dash=1
						h.dashes=0
						h.pos=a
						w.contact(h,h.pos,g.stage,events)
						check(h.dashes==1,"ring refreshes dash")
					"slab","fuse":
						if kind=="fuse":
							w.age=181
							w.tick(h,shots,events)
							check(w.lava.size.y>92,"rising lava")
							w.age=239
							w.tick(h,shots,events)
							check(not w.lava.has_area(),"falling lava")
						h.pulse=1
						w.contact(h,h.pos,g.stage,events)
						check(h.spring==14,"boost after impact")
					"pearl":
						var env:={}
						w.terrain(env,h)
						check(env.get("water",false),"flooded arena")
						h.surge=1
						w.contact(h,h.pos,g.stage,events)
						check(not w.water.has_area() or w.kind=="pearl","arena drains")
					"lens","bud","cage":
						var s:=Shot.new("fire",a,Vector2(700,0))
						check(w.absorb(s,events),"flame reaches target")
						if kind=="cage":
							check(s.dead and b.locked() and w.index==i,"ice resists simple fire")
							s=Shot.new("fire",a,Vector2(700,0))
							s.power=2
							w.absorb(s,events)
						elif kind=="lens":
							check(s.ritual_mirror and s.vel.y<0 and w.index==i,"mirror redirects before opening")
							for step in 24:
								s.update(h.center())
								if w.absorb(s,events):break
							check(s.dead,"reflected flame reaches prism")
					"return":
						for step in 138:w.tick(h,shots,events)
						check(shots.size()==2 and b.locked(),"repeated meteor after miss")
						g.boss=b
						g.at_rest=false
						g.shots=[shots.back()]
						g.shots[0].pos=h.center()
						h.dash=5
						g._projectiles()
						check(w.reflected and w.last.distance_to(h.center())<8 and has_event(g,"parry"),"meteor launch point")
				check(w.burst==35 and w.index==i+1,"ritual step "+kind)
			check(not b.locked(),"arena unlocked")
	check(seen.size()==Ritual.CLUE.size(),"every ward used")

func test_controls() -> void:
	var ctrl:=Controls.new()
	var prefs:=Journal.DEFAULTS.duplicate()
	prefs.touch=1
	ctrl.layout(Rect2(69,12,1280,720),prefs,true)
	ctrl.finger(2,ctrl.coords.right,true)
	ctrl.finger(3,ctrl.coords.jump,true)
	ctrl.finger(4,ctrl.coords.fire,true)
	ctrl.finger(5,ctrl.coords.use,true)
	check(ctrl.sample()==Vector2(1,Drive.FIRE|Drive.USE|Drive.JUMP),"four fingers")
	ctrl.finger(3,ctrl.coords.jump,false)
	ctrl.finger(5,ctrl.coords.use,false)
	ctrl.finger(2,ctrl.coords.left,true,true)
	check(ctrl.sample()==Vector2(-1,Drive.FIRE),"drag and release")
	ctrl.clear()
	ctrl.finger(2,ctrl.coords.jump,true)
	ctrl.finger(2,ctrl.coords.jump,false)
	check(ctrl.sample().y==Drive.JUMP and ctrl.sample()==Vector2.ZERO,"brief touch latched")
	for mirror in [true,false]:
		prefs.lefty=mirror
		ctrl.layout(Rect2(69,12,1280,720),prefs,true)
		ctrl.finger(0,ctrl.coords.fire,true)
		ctrl.finger(1,ctrl.coords.right,true)
		check(ctrl.sample()==Vector2(1,Drive.FIRE),"hold flame, run")
		for name in ["jump","use","jump"]:
			for step in range(1,11):
				ctrl.finger(0,ctrl.coords.fire.lerp(ctrl.coords[name],step*0.1),true,true)
				check(int(ctrl.sample().y)&Drive.FIRE!=0,"keep charge across button gap")
			check(ctrl.has("fire") and ctrl.has(name) and ctrl.sample()==Vector2(1,Drive.FIRE|Controls.ACTIONS[name]),"slide to "+name)
			ctrl.finger(0,ctrl.coords.fire,true,true)
			check(ctrl.sample()==Vector2(1,Drive.FIRE),"roll back to release only "+name)
		ctrl.finger(0,ctrl.coords.fire,false)
		check(ctrl.sample()==Vector2(1,0),"release thumb only")
		ctrl.clear()
	prefs.lefty=true
	ctrl.layout(Rect2(69,12,1280,720),prefs,false)
	check(ctrl.coords.jump.x<300 and ctrl.coords.right.x>ctrl.coords.left.x,"left handed")
	check(not ctrl.finger(8,ctrl.coords.use,true),"contextual action absent")
	var key:=InputEventKey.new()
	key.keycode=KEY_Q
	key.pressed=true
	check(ctrl.handle(key)=="left" and ctrl.sample()==Vector2(-1,0),"azerty")
	key.keycode=KEY_SHIFT
	ctrl.handle(key)
	check(is_equal_approx(ctrl.sample().x,-0.48),"walk modifier")
	ctrl.clear()
	var event:=InputEventJoypadButton.new()
	event.device=2
	event.button_index=JOY_BUTTON_X
	event.pressed=true
	check(ctrl.handle(event)=="fire" and ctrl.sample().y==Drive.FIRE and ctrl.joystick==2,"joypad action")
	var stick:=InputEventJoypadMotion.new()
	stick.axis=JOY_AXIS_LEFT_X
	stick.axis_value=0.15
	ctrl.handle(stick)
	check(ctrl.sample().x==0,"deadzone")
	stick.axis_value=0.89
	check(ctrl.handle(stick)=="right" and ctrl.sample().x>0.8 and ctrl.handle(stick)=="","analog and edge")
	ctrl.clear()
	check(ctrl.sample()==Vector2.ZERO and not ctrl.active_sample,"reset")
	stick.axis=JOY_AXIS_LEFT_Y
	stick.axis_value=.11
	ctrl.handle(stick)
	check(ctrl.sample()==Vector2.ZERO and not ctrl.active_sample,"ignore controller drift")
	stick.axis_value=.38
	ctrl.handle(stick)
	check(ctrl.sample()==Vector2.ZERO and ctrl.active_sample,"vertical motion before the up/down button threshold")
	stick.axis_value=0
	ctrl.handle(stick)
	check(ctrl.sample()==Vector2.ZERO and not ctrl.active_sample,"vertical release")
	key.keycode=KEY_SHIFT
	ctrl.handle(key)
	key.pressed=false
	ctrl.handle(key)
	check(ctrl.sample()==Vector2.ZERO and ctrl.active_sample,"brief modifier resets idle without a movement")
	check(ctrl.sample()==Vector2.ZERO and not ctrl.active_sample,"modifier is latched for just one sample")
	key.pressed=true
	for code in [KEY_LEFT,KEY_RIGHT]:
		key.keycode=code
		ctrl.handle(key)
	ctrl.sample()
	check(ctrl.sample()==Vector2.ZERO and ctrl.active_sample,"opposed keyboard directions")
	ctrl.clear()
	ctrl.finger(7,ctrl.coords.left,true)
	ctrl.finger(8,ctrl.coords.right,true)
	ctrl.sample()
	check(ctrl.sample()==Vector2.ZERO and ctrl.active_sample,"opposed directions held on glass")
	ctrl.clear()
	check(not ctrl.active_sample,"clear activity on pause")


func test_camera() -> void:
	var g:=Tour.new(Route.read(0))
	var ctrl:=Controls.new()
	var prefs:=Journal.DEFAULTS.duplicate()
	prefs.touch=1
	for format in [
		[Vector2(1280,720),Rect2(13,13,1254,694)],
		[Vector2(1565,720),Rect2(124,13,1317,658)],
		[Vector2(1280,960),Rect2(35,21,1210,904)],
		[Vector2(1440,720),Rect2(13,13,1414,694)]
	]:
		var rig:=CameraRig.new()
		rig.follow(g,format[0],Runner.STEP,0)
		var actor:=g.hero.center()-rig.offset
		for mode in [false,true]:
			prefs.lefty=mode
			ctrl.layout(format[1],prefs,true)
			check(format[1].grow(-48).has_point(actor),"hero inside the safe area")
			for key in ctrl.zones:
				check(actor.distance_to(ctrl.coords[key])>ctrl.zones[key]+42,"hero clear of "+key)
				var r:float=ctrl.zones[key]
				check(format[1].encloses(Rect2(ctrl.coords[key]-Vector2.ONE*r,Vector2.ONE*r*2)),"touch zone "+key)

func test_save() -> void:
	var path:=temp+"voyage.save"
	var j:=Journal.new(path)
	check(j.stats.stars==0 and j.open(0) and not j.open(1),"fresh profile")
	var first:={"stars":3,"time":985,"coins":33,"shards":8,"score":960,"secret":false}
	j.finish(0,first)
	check(j.open(1) and not j.open(2),"next stage")
	var second:={"stars":5,"time":1411,"coins":6,"shards":11,"score":1506,"secret":true}
	var previous:=j.finish(0,second)
	check(previous.stars==3 and j.stats.stars==3 and j.stats.coins==33 and j.stats.shards==11,"replay maxima")
	check(j.stats.secrets==1 and j.record(0).score==1506 and j.record(0).time==985,"independent records")
	j.finish(1,second)
	check(j.owns(1) and j.owns(2) and not j.owns(6),"costume thresholds")
	j.costume=1
	j.prefs.touch=1
	j.prefs.music=0
	j.prefs.sound=38
	j.prefs.graphics=Cadence.Preset.SPEED
	j.prefs.rumble=false
	j.deaths=12
	j.played=4370
	var d:=base()
	d.items=[{"type":"star","x":134,"y":471,"value":2},{"type":"orb","x":147,"y":467,"link":"X"},
		{"type":"key","x":222,"y":468,"link":"A"},{"type":"checkpoint","x":386,"y":500},
		{"type":"coin","x":260,"y":474}]
	var g:=Tour.new(d)
	g.step(1,Drive.USE)
	play(g,50,1)
	j.checkpoint=g.last_save.duplicate(true)
	check(g.flag==3 and not j.checkpoint.is_empty(),"flag armed")
	check(j.save(),"profile persisted")
	j=Journal.new(path)
	check(j.costume==1 and j.deaths==12 and j.played==4370 and j.wins==3,"profile round trip")
	check(j.prefs.graphics==Cadence.Preset.SPEED,"saved frame preference")
	check(j.prefs.sound==38 and j.prefs.music==0 and j.prefs.touch==1 and not j.prefs.rumble,"prefs round trip")
	var r:=Tour.new(d,j.checkpoint)
	check(r.flag==3 and r.hero.pos==Vector2(386,500) and r.coins==1 and r.stars==4,"resume progress")
	check(r.switches.has("A") and r.hero.carrying=="X" and r.taken.size()==4,"resume mechanisms")
	g.hero.hp=0
	g.step(0,0)
	play(g,53)
	check(g.hero.pos==Vector2(386,500) and g.state==Tour.State.PLAY and g.hero.lives==2 and g.hero.hp==Runner.MAX_HP,"respawn")
	check(g.last_save.lives==2 and g.last_save.deaths==1 and g.last_save.time==g.time,"checkpoint after death")
	var invalid:Dictionary=j.checkpoint.duplicate(true)
	invalid.dead=["bad"]
	check(not Tour.accepts(d,invalid),"reject broken save")
	invalid=j.checkpoint.duplicate(true)
	invalid.rev="0"
	check(Tour.new(d,invalid).flag==-1,"unmatched revision")
	j.finish(0,second)
	check(j.checkpoint.is_empty(),"successful run consumes checkpoint")
	write_text(path,"{")
	j=Journal.new(path)
	check(j.recovered and j.costume==1 and not j.checkpoint.is_empty(),"use valid backup")
	check(j.save(),"recover save after truncation")
	write_text(path,"{")
	j=Journal.new(path)
	check(j.recovered and j.costume==1,"backup still usable on second corruption")
	var payload:=JSON.stringify({"levels":{"0":{"stars":[],"secret":false,"time":356,"coins":0,"shards":0,"score":0}},"format":1})
	write_text(path,JSON.stringify({"contents":payload,"check":payload.sha256_text()}))
	j=Journal.new(path)
	check(j.recovered and j.stats.coins>0,"reject type error with valid checksum")
	var blocked:=Journal.new(temp+"missing/game.save")
	check(not blocked.save() and blocked.failed,"failure report")
	var fresh:=Journal.new("")
	for n in 100:
		var record:=first.duplicate()
		record.stars=7
		record.secret=true
		fresh.finish(n,record)
	check(fresh.stats.stars==300 and fresh.stats.secrets==100 and fresh.stats.seals==10 and fresh.unlocked()==99,"complete game")
	for i in Atlas.COSTUMES.size():
		check(fresh.owns(i),"earned "+Atlas.COSTUMES[i].name)

func test_album()->void:
	var path:=temp+"album.save"
	var j:=Journal.new(path)
	var d:=base()
	d.items=[{"type":"coin","x":152,"y":471},{"type":"coin","x":340,"y":471},
		{"type":"shard","x":587,"y":474},{"type":"shard","x":690,"y":473}]
	d.surfaces.append({"type":"cache","x":360,"y":341,"w":48,"h":54})
	d.surfaces.append({"type":"cache","link":"heart","x":530,"y":341,"w":48,"h":54})
	var a:=Tour.new(d)
	a._collect(0)
	a._collect(3)
	for i in [1,2]:
		a.stage.all[i].used=true
		a._reward(a.hero.pos,a.stage.all[i])
	a.time=481
	j.finish(0,a.result())
	var old:=j.record(0)
	check(old.coins==6 and old.shards==1 and old.album.coins.size()==2,"cache and loose coin share collection")
	j=Journal.new(path)
	var b:=Tour.new(d)
	var seen:=Album.previous(b,j)
	check(seen.has(Album.CACHE+1) and seen.has(3) and seen.size()==3,"disk id set and cache")
	check(Album.previous(Tour.new(d,{},true),j).is_empty(),"expert is independent")
	check(not b.coins and b.taken.is_empty() and not b.stage.all[1].used,"replay reset")
	b.time=590
	b._collect(0)
	b._collect(1)
	b._collect(2)
	j.finish(0,b.result())
	j.finish(0,b.result())
	check(j.stats.coins==7 and j.stats.shards==2 and j.record(0).best_coins==6,"union with independent bests")
	check(j.record(0).time==481 and b.coins==2 and old.album.coins.size()==2,"new tally preserves old result")
	d.rev=2
	check(Album.previous(Tour.new(d),j).is_empty(),"level revision invalidates marks")
	var c:=Tour.new(d)
	c.time=503
	c._collect(1)
	j.finish(0,c.result())
	check(j.record(0).coins==7 and Album.previous(c,j).size()==1,"legacy record floors remain")
	check(Album.valid(j.record(0).album),"valid archive")
	for malformed in [0,{},{"coins":[2.0,2],"shards":[]},{"coins":[4000],"shards":[]},{"coins":[],"shards":[2000]}]:
		check(not Album.valid(malformed),"invalid set")

func write_text(path:String,value:String) -> void:
	var stream:=FileAccess.open(path,FileAccess.WRITE)
	stream.store_string(value)
	stream.close()

func test_editor() -> void:
	var document:=LevelDocument.new()
	check(document.load_level(Route.file_name(0)),"editor opens")
	var old:int=document.level.items.size()
	document.add("items","coin",Vector2(223.8,392.6))
	check(document.index==old and Route.point(document.selected())==Vector2(220,390),"insert snapped")
	document.clone_selection()
	document.move(Vector2(148,334))
	check(document.index==old+1 and document.selected().x==150,"duplicate and move")
	document.delete_selection()
	check(document.level.items.size()==old+1,"remove")
	check(document.restore() and document.selected().y==330,"undo selection")
	check(document.restore(false) and document.level.items.size()==old+1,"redo")
	document.select("surfaces",0)
	var invalid:=document.selected().duplicate()
	invalid.erase("w")
	check(not document.update_from_json(JSON.stringify(invalid)),"structural validation")
	check(not document.update_from_json("{"),"JSON syntax")
	var meta:=document.inspector()
	meta.name="Le test de l’atelier"
	check(document.update_from_json(JSON.stringify(meta),true),"edit metadata")
	meta.id=null
	check(not document.update_from_json(JSON.stringify(meta),true),"guard malformed metadata")
	check(not document.save_copy(temp+"non-json.txt"),"refuse other extensions")
	check(not document.save_copy("res://levels/01/test-level.json"),"campaign protection")
	check(document.save_copy(temp+"stage.json"),"editor save copy")
	check(document.load_level(temp+"stage.json") and document.level.name==meta.name and document.level.items.size()==old+1,"editor reload")
	for index in [0,9,99]:
		document.blank(index)
		check(Route.validate(document.level).is_empty(),"blank "+str(index))
	document.add("items","orb",Vector2(400,400))
	check(not Route.validate(document.level).is_empty(),"unpaired orb")
	document.add("items","socket",Vector2(560,400))
	check(Route.validate(document.level).is_empty(),"paired orb")
	var loop:=base()
	loop.items=[{"type":"lever","x":100,"y":400,"link":"A","requires":"B"},{"type":"lever","x":130,"y":400,"link":"B","requires":"A"}]
	check(not Route.validate(loop,false).is_empty(),"reject circuit cycles")
	for key in ["id","rev","surfaces","start","goal","par","items","fields","hint"]:
		var bad:=base()
		bad[key]=null
		check(not Route.validate(bad).is_empty(),"reject bad "+key)

func test_passages()->void:
	var count:=0
	var styles:={}
	for id in 100:
		var data:=Route.read(id)
		var sky:=Skylight.new(id/10,id)
		sky.zones=data.scenery
		var origin:=sky.revision
		for zone:Dictionary in sky.zones:
			count+=1
			styles[zone.style]=true
			var x:float=zone.x+zone.w*.5
			sky.locate(x,false)
			check(sky.weight==1 and sky.mode!=sky.initial and sky.sun.is_normalized(),"interior light "+str(id))
			var peak:=sky.revision
			sky.locate(x,true)
			check(sky.revision==origin,"room restores local palette "+str(id))
			sky.locate(zone.x+330,false)
			check(sky.weight>0 and sky.weight<1,"gradual exposure "+str(id))
			sky.locate(x,false)
			check(sky.revision==peak,"light stable on return "+str(id))
		sky.locate(data.goal.x,false)
		check(sky.revision==origin,"exit condition "+str(id))
	check(count==266 and styles.size()==2,"passage count")
	for invalid in [null,[{"x":0,"w":3000}],[{"x":1,"w":1510,"style":"wild","sky":"none"}],[{"x":0,"w":1600,"style":"flat","sky":"day"}]]:
		var data:=base()
		data.scenery=invalid
		check(not Route.validate(data,false).is_empty(),"malformed scenery")

func test_campaign() -> void:
	var names:={}
	var environments:={}
	var panels:={}
	var items:={}
	var enemies:={}
	var guardians:=0
	var stars:=0
	var secrets:=0
	var checkpoints:=0
	for i in 100:
		var d:=Route.read(i)
		check(not names.has(d.name),"unique title "+str(i))
		names[d.name]=true
		check(Route.validate(d).is_empty(),"valid level "+str(i))
		guardians+=int(d.has("boss"))
		var stage:=Terrain.new(d)
		stage.tick(0,{})
		check(stage.on_surface(stage.start)!=null,"safe start "+str(i))
		check(stage.on_surface(stage.goal)!=null,"landing at exit "+str(i))
		for surface in d.surfaces:panels[surface.type]=true
		for field in d.fields:environments[field.type]=true
		for enemy in d.enemies:enemies[enemy.type]=true
		for item in d.items:
			items[item.type]=true
			stars+=int(item.type=="star")
			secrets+=int(item.type=="secret")
			checkpoints+=int(item.type=="checkpoint")
		check(visible_pickups(d),"legible collectibles "+str(i))
	check(guardians==10 and stars==300 and secrets==100 and checkpoints>=100,"campaign totals")
	check(panels.size()>=16 and items.size()>=20 and enemies.size()>=8 and environments.size()>=17,"variety")
	print("KINDS %d surfaces, %d fields, %d items, %d motions"%[panels.size(),environments.size(),items.size(),enemies.size()])

func visible_pickups(d:Dictionary) -> bool:
	var visible:=["coin","shard","life","magnet","haste","secret","star","key","heal","shield"]
	var terrain:=Terrain.new(d)
	for i in d.items.size():
		var item:Dictionary=d.items[i]
		if item.type not in visible:continue
		var at:=Route.point(item)
		for s:Platform in terrain.surfaces(at.x):
			if s.kind in ["land","ledge","ceiling","gate","stone"] and s.rect.has_point(at):
				return false
		for j in terrain.items(at.x):
			if j==i:continue
			var other:Dictionary=d.items[j]
			if other.type=="beacon":continue
			var distance:=34 if item.type=="coin" and other.type=="coin" else 47
			if at.distance_to(Route.point(other))<distance:return false
	return true

func test_advanced() -> void:
	var g:=Tour.new(base())
	play(g,12,1,Drive.JUMP)
	var start:=g.hero.pos
	g.step(1,Drive.USE)
	check(has_event(g,"dash") and g.hero.dash==Runner.FLASH_TICKS,"dash on action edge")
	play(g,Runner.FLASH_TICKS-1,1)
	check(is_equal_approx(g.hero.pos.y,start.y) and absf(g.hero.pos.x-start.x-196.3)<1,"flat dash arc")
	g.step(1,Drive.USE)
	check(g.hero.dashes==0 and not g.hero.dash,"no repeat dash in air")
	play(g,45,1)
	check(g.hero.ground and g.hero.dashes==1,"land restores dash")
	var scene:=base()
	scene.items.append({"type":"ring","x":298,"y":365})
	g=Tour.new(scene)
	play(g,12,1,Drive.JUMP)
	g.step(1,Drive.USE)
	play(g,13,1)
	check(g.hero.dashes==1 and g.rings.has(0),"ring restores air resource")
	g.step(1,Drive.USE)
	check(g.hero.dash>0,"ring enables second dash")
	scene=base()
	scene.items.append({"type":"lever","link":"A","x":157,"y":361})
	g=Tour.new(scene)
	play(g,11,1,Drive.JUMP)
	g.step(1,Drive.USE)
	check(g.switches.has("A") and not g.hero.dash,"air interactions take priority")
	scene=base()
	scene.surfaces.append({"type":"wall","x":232,"y":271,"w":76,"h":229})
	g=Tour.new(scene)
	play(g,23,1,Drive.JUMP)
	check(is_equal_approx(g.hero.pos.x,215.0) and g.hero.wall==1,"cling to marked wall")
	g.step(1,0)
	g.step(1,Drive.JUMP)
	check(g.hero.vel.x<0 and g.hero.vel.y< -700 and has_event(g,"kick") and g.hero.jumping==1,"wall rebound")
	g=Tour.new(base())
	play(g,13,0,Drive.JUMP)
	g.step(0,Drive.DOWN)
	play(g,9)
	g.step(0,Drive.JUMP)
	check(g.hero.vel.y< -1040 and has_event(g,"vault"),"jump timed on impact")
	play(g,34,0,Drive.JUMP)
	check(g.hero.pos.y<193,"vault reaches above normal double jump")
	scene=base()
	scene.surfaces.append({"type":"amber","x":225,"y":110,"w":63,"h":390})
	g=Tour.new(scene)
	play(g,12,1,Drive.JUMP)
	g.step(1,Drive.USE)
	play(g,9,1)
	check(g.stage.all[1].broken and g.hero.pos.x>290,"dash through amber")
	g=Tour.new(scene)
	play(g,34,0,Drive.FIRE)
	check(not g.stage.all[1].broken,"ordinary shot bounces off amber")
	play(g,8)
	check(g.stage.all[1].broken,"charged shot shatters amber")
	scene=base()
	scene.surfaces.append({"type":"cache","x":86,"y":320,"w":68,"h":60})
	scene.items.append({"type":"checkpoint","x":446,"y":500})
	g=Tour.new(scene)
	play(g,52,0,Drive.JUMP)
	check(g.coins==5 and g.stage.all[1].used,"cache from below")
	g.step(0,0)
	play(g,30,0,Drive.JUMP)
	check(g.coins==5,"empty cache retained")
	play(g,62,1)
	var restart:=Tour.new(scene,JSON.parse_string(JSON.stringify(g.last_save)))
	check(restart.flag==0 and restart.coins==5 and restart.stage.all[1].used,"cache persisted")
	scene=base()
	scene.enemies.append({"type":"bastion","x":339,"y":500,"travel":1,"skin":2})
	g=Tour.new(scene)
	play(g,35,0,Drive.FIRE)
	check(not g.enemies[0].dead and g.enemies[0].ricochet>0,"armour deflects a quick shot")
	play(g,21)
	check(g.enemies[0].dead and g.defeated==1,"armour yields on release")
	scene=base()
	scene.surfaces=[{"type":"wheel","x":148,"y":500,"w":184,"h":40,"dx":120,"dy":120,"period":240,"speed":-1,"phase":120}]
	g=Tour.new(scene)
	play(g,60)
	check(g.hero.ground and g.hero.pos.distance_to(Vector2(240,620))<0.1,"quarter turn on moving basket")
	scene=base()
	scene.surfaces=[{"type":"cart","x":25,"y":500,"w":190,"h":40,"dx":600,"dy":-80,"period":180}]
	g=Tour.new(scene)
	play(g,205)
	check(g.hero.pos.distance_to(Vector2(720,420))<0.1,"boarding launches cart")
	scene=base()
	scene.fields=[{"type":"chain","x":5,"y":452,"w":26,"h":26,"travel":160,"period":360}]
	g=Tour.new(scene)
	g.step(0,0)
	check(g.hero.hp==3,"rotating arm collides across its length")
	scene.fields[0].phase=90
	g=Tour.new(scene)
	g.step(0,0)
	check(g.hero.hp==4,"rotating arm has safe angles")
	scene.fields=[{"type":"spark","x":252,"y":140,"w":35,"h":360}]
	g=Tour.new(scene)
	play(g,12,1,Drive.JUMP)
	g.step(1,Drive.USE)
	play(g,30,1)
	check(g.hero.pos.x>307 and g.hero.hp==4,"dash phases through energy")
	g=Tour.new(scene)
	play(g,33,1)
	check(g.hero.hp==3,"walking into energy hurts")

	scene=base()
	scene.surfaces=[{"type":"land","x":0,"y":500,"w":251,"h":400},{"type":"land","x":728,"y":651,"w":900,"h":400},
		{"type":"slope","x":251,"y":500,"w":477,"dy":151,"h":400}]
	g=Tour.new(scene)
	var landed:=true
	var fast:=false
	for i in 114:
		g.step(1,0)
		if not g.hero.ground:landed=false
		if g.hero.vel.x>485:fast=true
	check(fast and landed and g.hero.pos.y==651,"carry speed over downhill seam")
	for i in 182:
		g.step(-1,0)
		if not g.hero.ground:landed=false
	check(landed and g.hero.pos.y==500,"reverse over uphill seam")

	scene=base()
	scene.fields=[{"type":"swing","x":84,"y":88,"w":72,"h":335,"travel":42,"period":220}]
	g=Tour.new(scene)
	g.step(0,Drive.JUMP)
	g.step(0,0)
	check(g.hero.swing==0 and has_event(g,"grip"),"natural catch on a swinging vine")
	play(g,14)
	check(g.hero.pos.distance_to(Fields.swing_end(scene.fields[0],g.t)+Vector2(0,48))<0.001,"hand follows the moving anchor")
	g.step(1,Drive.JUMP)
	check(g.hero.swing<0 and g.hero.vel.x>Runner.RUN_SPEED and g.hero.vel.y< -700 and has_event(g,"sling"),"launch in the direction of swing")
	play(g,4,1,Drive.JUMP)
	check(g.hero.swing<0 and g.hero.jumping==1,"cannot latch again during release")
	g=Tour.new(scene)
	g.step(0,Drive.JUMP)
	g.step(0,0)
	g.step(0,Drive.DOWN)
	check(g.hero.swing<0 and g.hero.vel.y>=0,"let go into a lower route")


	scene=base()
	scene.fields=[{"type":"boulder","x":276,"y":330,"w":1230,"h":170,"speed":458,"travel":32}]
	scene.surfaces.append({"type":"crate","x":632,"y":441,"w":60,"h":59})
	scene.enemies=[{"type":"bastion","x":882,"y":500,"travel":13,"skin":2}]
	g=Tour.new(scene)
	play(g,84)
	check(g.chases.is_empty(),"rolling pursuit only starts on crossing the threshold")
	play(g,42,1)
	check(g.chases.has(0) and g.hero.hp==4,"wind-up leaves room to run")
	play(g,120)
	check(g.hero.hp==3 and g.enemies[0].dead and g.stage.all[1].broken,"rock collides with player, crates and enemies")
	g=Tour.new(scene)
	play(g,48,1,Drive.FIRE)
	play(g,48,1,0)
	play(g,65,1,Drive.JUMP)
	check(g.hero.hp==4 and g.hero.pos.x>998,"runner keeps a lead")


	scene=base()
	scene.surfaces.append({"type":"prism","link":"iris","phase":0,"x":254,"y":435,"w":110,"h":45})
	scene.surfaces.append({"type":"prism","link":"iris","phase":1,"x":453,"y":467,"w":110,"h":45})
	scene.surfaces.append({"type":"prism","link":"far","phase":0,"x":1694,"y":490,"w":110,"h":45})
	g=Tour.new(scene)
	check(g.stage.all[1].enabled and not g.stage.all[2].enabled,"initial lights")
	play(g,18,1,Drive.JUMP)
	check(not g.stage.all[1].enabled and g.stage.all[2].enabled and g.stage.all[3].enabled,"a sustained press flips one group once")
	g.step(1,0)
	g.step(1,Drive.JUMP)
	check(g.stage.all[1].enabled and not g.stage.all[2].enabled and has_event(g,"flip"),"double jump restores the colour")
	scene=base()
	scene.items=[{"type":"mirror","x":351,"y":465},{"type":"mirror","x":351,"y":263},{"type":"torch","x":515,"y":263,"link":"pair"}]
	g=Tour.new(scene)
	g.step(0,Drive.FIRE)
	play(g,22)
	check(g.shots.size()==1 and g.shots[0].vel.y< -600,"mirror turns shot upwards")
	play(g,39)
	check(g.switches.has("pair") and g.shots.is_empty(),"two reflections activate a remote torch")


	scene=base()
	scene.fields=[{"type":"water","x":0,"y":206,"w":1030,"h":360},
		{"type":"cross","x":196,"y":342,"w":123,"h":165,"force":-349}]
	g=Tour.new(scene)
	play(g,45,1)
	check(g.hero.pos.x<215,"current resists paddling")
	g.step(1,Drive.USE)
	play(g,17,1)
	check(g.hero.pos.x>350 and g.hero.surge_time>0,"swim burst cuts through the current")
	g.step(1,Drive.USE)
	check(not g.hero.surge and not has_event(g,"surge"),"swim burst cooldown")
	scene.fields[1]={"type":"bubbles","x":68,"y":196,"w":129,"h":312,"force":653}
	g=Tour.new(scene)
	play(g,22,0,Drive.DOWN)
	check(g.hero.ground and g.hero.swimming,"dive against ascending bubbles")
	play(g,32)
	check(g.hero.pos.y<225,"bubble column launches towards surface")
	var wave:={"type":"lagoon","x":62,"y":390,"w":548,"h":302,"dy":78,"period":240}
	check(Fields.bounds(wave,60).position.y==468 and Fields.bounds(wave,180).position.y==312 and Fields.bounds(wave,60).end==Fields.bounds(wave,180).end,"lagoon waterline changes and bed remains fixed")


	scene=base()
	scene.fields=[{"type":"icicle","x":98,"y":239,"w":48,"h":101,"dy":160,"travel":147,"period":22}]
	g=Tour.new(scene)
	play(g,22)
	check(g.hero.hp==4 and g.drops[0]>0,"ice shakes before falling")
	play(g,25)
	check(g.hero.hp==3 and g.drops[0]==-1,"standing beneath the fall costs a heart")
	play(g,110)
	check(g.hero.hp==3,"shattered ice stays gone")
	g=Tour.new(scene)
	play(g,50,1,0)
	check(g.hero.hp==4 and g.drops[0]==-1,"escape before impact")
	scene.fields[0].x=240
	scene.fields[0].y=320
	scene.fields[0].dy=79
	g=Tour.new(scene)
	play(g,19,0,Drive.FIRE|Drive.UP)
	check(g.drops.get(0)==-1 and g.hero.hp==4,"diagonal flame shatters a hanging icicle")
	var panel:=Platform.new({"type":"floe","x":123,"y":340,"w":234,"h":30,"period":31},0)
	panel.touch(27)
	panel.tick(56,{})
	check(panel.enabled and panel.warning>0.8,"cracks before breaking")
	panel.tick(59,{})
	check(not panel.enabled,"a floe sinks after a short delay")
	panel.tick(178,{})
	check(panel.enabled and panel.warning==0,"ice reforms")


	scene=base()
	scene.items=[{"type":"feather","x":153,"y":456}]
	g=Tour.new(scene)
	play(g,13,1)
	check(g.hero.feather and not g.hero.gliding,"a feather equips on the ground")
	play(g,45,1,Drive.JUMP)
	check(g.hero.gliding and g.hero.vel.y<=108,"glide caps fall speed")
	play(g,6,1)
	check(g.hero.feather and not g.hero.gliding and g.hero.vel.y>108,"fold up to descend")
	play(g,2,1,Drive.JUMP)
	check(g.hero.vel.y<0,"a second jump can reopen the canopy")
	play(g,71,1)
	check(g.hero.ground and not g.hero.feather,"feather release on landing")


	scene=base()
	scene.fields=[{"type":"rail","x":228,"y":302,"h":198,"w":1440,"speed":540}]
	g=Tour.new(scene)
	play(g,25,1)
	check(g.hero.rail==0 and not g.hero.high_line,"slide onto lower rail")
	play(g,35,0,Drive.JUMP)
	check(g.hero.high_line and g.hero.pos.y==302,"pressing once switches lanes, holding does not")
	g.step(0,0)
	play(g,15,0,Drive.DOWN)
	check(g.hero.rail==0 and g.hero.pos.y==500 and not g.hero.diving,"release and use down to return")
	g.hero.hurt(g.hero.pos,[],g.stage)
	play(g,35,0)
	check(g.hero.hp==3 and g.hero.rail==0,"a hit on a rail can be survived")
	play(g,83,0)
	check(g.hero.rail==-1 and g.hero.pos.x>1668,"a rail launches the hero at its far end")
	scene.fields=[{"type":"press","x":57,"y":155,"w":132,"h":345,"period":150}]
	g=Tour.new(scene)
	play(g,76)
	check(g.hero.hp==4,"there is time to clear a raised press")
	play(g,14)
	check(g.hero.hp==3 and Fields.bounds(scene.fields[0],90).end.y==500,"press collision follows the head")


	scene=base()
	scene.fields=[{"type":"eruption","x":190,"y":110,"h":590,"w":739,"phase":20,"speed":120}]
	g=Tour.new(scene)
	play(g,87)
	check(g.volcanoes.is_empty() and g.lava_rect(0).position.y==600,"lava waits for its own trigger")
	play(g,21,1)
	var raised:=g.t
	check(g.volcanoes.has(0) and g.lava_rect(0).position.y==600,"eruption warm-up starts at entry")
	play(g,64)
	check(g.t==raised+64 and g.lava_rect(0).position.y<508,"surface rises with the simulation")
	play(g,11)
	check(g.hero.hp==3,"rising lava and collisions use the same timeline")
	g._restore(g.last_save)
	check(g.volcanoes.is_empty() and g.lava_rect(0).position.y==600,"reset after loss")
	scene=base()
	scene.surfaces=[{"type":"basalt","x":0,"y":500,"w":248,"h":52,"period":32,"speed":1312}]
	g=Tour.new(scene)
	play(g,28)
	check(g.hero.ground and g.hero.ground.warning>0.72,"catapult windup")
	play(g,6)
	check(g.hero.vel.y< -1190 and not g.hero.ground and g.hero.jumping==1,"launch preserves second jump")
	play(g,4,0,Drive.JUMP)
	check(g.hero.jumping==2,"can jump after launch")


	scene=base()
	scene.fields=[{"type":"planet","x":141,"y":302,"w":220,"h":220,"speed":351}]
	g=Tour.new(scene)
	g.hero.ground=null
	g.hero.pos=Vector2(251,302)
	play(g,4,1)
	var radius:=g.hero.center().distance_to(Vector2(251,412))
	check(g.hero.planet==0 and absf(radius-138.5)<0.2,"attach on approach and stand on a moon")
	play(g,70,1)
	check(g.hero.center().y>542 and absf(g.hero.angle)>2.8,"orbit below the planet")
	var normal:=Vector2.UP.rotated(g.hero.angle)
	g.step(1,Drive.JUMP)
	check(g.hero.planet<0 and g.hero.vel.dot(normal)>735 and g.hero.vel.y>552,"jump away from the southern hemisphere")
	g.step(1,0)
	g.step(1,Drive.JUMP)
	check(g.hero.vel.y< -615 and g.hero.jumping==2 and g.hero.planet<0,"escape retains a mid-air jump")
	scene.fields=[{"type":"nebula","x":5,"y":-122,"w":930,"h":672}]
	g=Tour.new(scene)
	play(g,30,1,Drive.JUMP)
	check(g.hero.pos.y<347 and g.hero.fx.has("space"),"hold jump to climb in zero gravity")
	play(g,34,1,Drive.DOWN)
	check(g.hero.vel.y>140 and not g.hero.diving,"downward thrust can reverse an ascent")
	g.step(1,Drive.USE|Drive.JUMP)
	check(g.hero.dash and g.hero.vel.y< -300 and g.hero.vel.x>300,"angled impulse")

	scene=base()
	scene.enemies=[{"type":"beat","x":120,"y":470,"travel":1,"link":"tambour"}]
	scene.surfaces.append({"type":"bridge","x":500,"y":258,"w":184,"h":50,"link":"tambour"})
	g=Tour.new(scene)
	play(g,12,0,Drive.JUMP)
	check(not g.enemies[0].hit and g.hero.hp==Runner.MAX_HP,"pass through a drum from below")
	while g.t<60 and not g.enemies[0].hit:g.step(0,Drive.JUMP)
	check(g.hero.vel.y== -914 and g.switches.has("tambour") and has_event(g,"chime"),"held jump powers a drum and its channel")
	g.step(0,0)
	check(g.stage.all[1].enabled and g.hero.dashes>0 and g.hero.jumping==1,"drum recharges the air dash and powers a bridge")
	g.step(0,Drive.DOWN)
	while g.t<88 and not has_event(g,"bounce"):g.step(0,0)
	check(not g.enemies[0].dead and not g.hero.diving and g.hero.vel.y== -1130 and g.combo==1,"drum stays reusable without farming combo")
	scene=base()
	scene.fields=[{"type":"nebula","x":182,"y":-122,"w":930,"h":672}]
	g=Tour.new(scene)
	g.step(1,Drive.JUMP)
	play(g,8,1,Drive.USE)
	check(g.hero.fx.has("space") and g.hero.vel.x==Runner.FLASH_SPEED,"entering space preserves a dash")
	scene=base()
	scene.enemies=[{"type":"roller","x":231,"y":500,"travel":1},{"type":"guard","x":421,"y":500,"travel":1,"skin":2}]
	scene.items=[{"type":"target","x":642,"y":464,"link":"B"}]
	scene.surfaces.append({"type":"gate","x":712,"y":40,"w":40,"h":460,"link":"B"})
	g=Tour.new(scene)
	play(g,27,1,Drive.DOWN)
	check(g.enemies[0].rolling>0 and g.enemies[1].dead,"sliding launches a Roulon through a guard")
	play(g,21)
	check(g.taken.has(0) and g.switches.has("B") and not g.stage.all[1].enabled,"Roulon activates a target")
	play(g,60)
	check(g.enemies[0].pos.distance_to(g.enemies[0].home)<2 and not g.enemies[0].rolling,"Roulon returns")
	scene.items[0].y=365
	scene.items[0].x=515
	g=Tour.new(scene)
	play(g,36,0,Drive.FIRE)
	play(g,32)
	check(g.switches.has("B") and not g.enemies[1].dead,"a charged launch arcs over the guard")
	g=Tour.new(scene)
	play(g,110,1,Drive.DOWN)
	check(not g.taken.has(0) and g.stage.all[1].enabled and not g.enemies[0].returning and not g.enemies[0].rolling,"a missed target is recoverable")
	scene=base()
	scene.id=20
	scene.enemies=[{"type":"guard","x":410,"y":500,"travel":1,"skin":2}]
	g=Tour.new(scene)
	g.step(0,Drive.FIRE)
	play(g,33)
	check(g.enemies[0].counter>0 and g.shots.is_empty(),"a guard signals its riposte")
	play(g,80)
	check(g.hero.hits==1,"a guard punishes a stationary attacker")
	g=Tour.new(scene)
	g.step(0,Drive.FIRE)
	play(g,77)
	g.step(1,Drive.DOWN)
	play(g,12,1)
	check(g.hero.hits==0 and g.enemies[0].counter==0,"slide beneath the riposte")

func test_trials()->void:
	var data:=base()
	data.items=[{"type":"life","x":120,"y":472},{"type":"coin","x":136,"y":465},{"type":"checkpoint","x":200,"y":500}]
	var g:=Tour.new(data,{},true)
	check(g.hero.lives==1 and g.blaze.goal=="combo","trial rules")
	g.coins=49
	g.step(1,0)
	check(g.hero.lives==1 and g.blaze.credit==240 and g.coins==50,"time instead of lives")
	g.hero.hits=1
	g.step(1,0)
	check(g.blaze.penalty==60 and g.blaze.delta==-1 and g.blaze.remaining==g.blaze.limit+178,"penalty once")
	play(g,25,1)
	check(g.flag==2,"pass a checkpoint")
	var other:=Tour.new(data,g.last_save,true)
	check(other.flag==-1 and other.time==0 and other.hero.lives==1,"trial ignores saved flags")
	g.hero.hp=0
	play(g,55)
	check(g.state==Tour.State.LOST and g.hero.lives==0 and g.blaze.failure=="fall","no respawn")
	g=Tour.new(base(),{},true)
	g.hero.pos=g.stage.goal
	g.step(0,0)
	check(g.state==Tour.State.LOST and g.blaze.failure=="goal" and has_event(g,"lost"),"early exit")
	g=Tour.new(base(),{},true)
	g.peak=g.blaze.need
	g.time=g.blaze.limit-1
	g.hero.pos=g.stage.goal
	g.step(0,0)
	check(g.state==Tour.State.LOST and g.blaze.failure=="timeout" and not has_event(g,"win"),"timeout at exit")
	g=Tour.new(base(),{},true)
	g.peak=g.blaze.need
	g.time=g.blaze.limit-2
	g.hero.pos=g.stage.goal
	g.step(0,0)
	check(g.state==Tour.State.WON and g.blaze.done() and g.blaze.remaining==1,"last possible tick")
	var result:=g.result()
	check(result.continuous and result.blaze and result.peak==g.blaze.need,"trial result")
	var path:=temp+"brasier.save"
	var logbook:=Journal.new(path)
	logbook.checkpoint={"id":0,"flag":2}
	logbook.finish(0,result)
	logbook=Journal.new(path)
	check(logbook.stats.trials==1 and logbook.stats.peak==g.peak and logbook.stats.stars==0,"separate trial records")
	check(not logbook.recovered and logbook.checkpoint.flag==2 and logbook.levels.is_empty(),"trial never erases flag")
	check(logbook.open(1) and logbook.unlocked()==0 and logbook.unlocked(true)==1,"next level available")
	check(logbook.record(0,true).time==result.time and logbook.record(0).time==0,"distinct clocks")
	result.time+=300
	result.score+=1000
	logbook.finish(0,result)
	check(logbook.record(0,true).time==result.time-300 and logbook.record(0,true).score==result.score,"independent bests")
	result.blaze=false
	result.stars=3
	logbook.finish(0,result)
	result.rev="2"
	result.time+=60
	result.stars=4
	logbook.finish(0,result)
	var record:=logbook.record(0)
	check(record.time==result.time and record.archive.time==result.time-60 and record.stars==7,"changed course keeps medals")
	for rule in [{},{"goal":"combo","time":0,"need":4},{"goal":"bad","time":60,"need":1},{"time":60,"goal":"dash","need":-1}]:
		check(not Blaze.valid(rule),"malformed rule")
	var all_goals:={}
	var chapter:={}
	var previous:=""
	for id in Blaze.rules.size():
		var rule:Dictionary=Blaze.rules[id]
		check(Blaze.valid(rule),"valid rule")
		check(rule.goal!=previous,"consecutive objectives at "+Atlas.label(id))
		previous=rule.goal
		all_goals[previous]=true
		chapter[previous]=true
		if id%10==9:
			check(chapter.size()>=8,"trial variety in world "+str(1+id/10))
			chapter.clear()
	check(all_goals.size()==Blaze.TECHNIQUES.size(),"all challenges used")

func save_run(course:Dictionary,file:Journal,delay:=0)->int:
	var tour:=Tour.new(course)
	var runner:=Encore.new(tour,file)
	for i in 2000:
		tour.step(Vector2(0 if i<delay else (0.4833 if i<delay+15 else 1),0).x,0)
		runner.frame(tour)
		if tour.state!=Tour.State.PLAY:break
	check(tour.state==Tour.State.WON,"replay test win")
	var result:=tour.result()
	result.ghost=runner.save_best(tour)
	file.finish(0,result)
	return result.time

func test_replay()->void:
	var path:=temp+"tape.save"
	var logbook:=Journal.new(path)
	var data:=base()
	data.items=[{"type":"checkpoint","x":540,"y":500}]
	for id in [40,48,93]:
		var reading:=Tour.new(Route.read(id))
		play(reading,840)
		check(reading.at_rest and reading.hero.hp==Runner.MAX_HP and reading.hero.pos==reading.start,"safe before input")
		reading.step(1,0)
		check(not reading.at_rest,"end spawn guard")
	var first:=save_run(data,logbook,10)
	var slower:=save_run(data,logbook,55)
	check(slower>first and logbook.record(0).ghost==first,"retain faster replay")
	var faster:=save_run(data,logbook)
	check(faster<first and logbook.record(0).ghost==faster,"replace replay")
	logbook=Journal.new(path)
	var current:=Tour.new(data)
	var duel:=Encore.new(current,logbook)
	check(duel.recording and duel.leader and duel.best==faster,"replay loaded")
	for i in 205:
		current.step(Vector2(0 if i<5 else (0.4833 if i<20 else 1),0).x,0)
		duel.frame(current)
		if current.flag>=0:break
	check(current.flag==0 and duel.difference==5 and duel.split_ticks>0 and duel.leader.hero.pos.x>current.hero.pos.x,"exact delta and analog")
	var restored:=Tour.new(data,current.last_save)
	var warm:=Encore.new(restored,logbook)
	check(not warm.recording and not warm.leader,"no replay at checkpoint")
	current.hero.hp=0
	current.step(0,0)
	duel.frame(current)
	check(not duel.recording and not duel.leader and not duel.split_ticks,"end race at fall")
	var other:=data.duplicate(true)
	other.rev=3
	check(not Encore.new(Tour.new(other),logbook).leader,"revision isolates race")
	check(not Encore.new(Tour.new(data,{},true),logbook).leader,"separate trial replays")
	var original:=FileAccess.get_file_as_bytes(duel.file_name)
	var invalid:=original.duplicate()
	invalid[3]^=0x44
	for blob:PackedByteArray in [invalid,original.slice(0,original.size()-15),PackedByteArray([0,5,0,8])]:
		var f:=FileAccess.open(duel.file_name,FileAccess.WRITE)
		f.store_buffer(blob)
		f.close()
		var retry:=Encore.new(Tour.new(data),logbook)
		check(not retry.leader and retry.recording,"ignore corrupt race")
	check(Journal.new(path).record(0).time==faster,"corrupt race keeps records")
	check(not Encore.new(Tour.new(data),Journal.new("")).recording,"no file for playtest")

func test_ribbons()->void:
	var path:=temp+"ribbons.save"
	var j:=Journal.new(path)
	var t:=Tour.new(base())
	var strand:=Ribbon.new(9)
	for id in 100:
		var result:=t.result()
		result.id=id
		result.shards=6 if id<7 else 7
		result.time=511
		j.finish(id,result)
	check(j.stats.shards==693 and j.owns_ribbon(6) and not j.owns_ribbon(7),"crystal rewards")
	j.ribbon=6
	j.save()
	j=Journal.new(path)
	check(not j.recovered and j.ribbon==6,"ribbon save")
	for id in 100:
		var result:=t.result()
		result.blaze=true
		result.time=526
		j.finish(id,result)
	for n in Atlas.RIBBONS.size():check(j.owns_ribbon(n),"all ribbons")
	for i in 122:
		t.step(1,0)
		strand.trace(t)
	check(strand.path.size()==Ribbon.N and strand.path[-1]==t.hero.center(),"bounded history")
	t.hero.pos.x+=192
	strand.trace(t)
	check(strand.path.size()==1,"no streak across a portal")

func test_sanctuaries()->void:
	var counts:={}
	for id in 100:
		var route:=Route.read(id)
		var g:=Tour.new(route)
		var hall:=g.sanctuary
		if not hall or hall.run:continue
		var exits:=[]
		var start:=Vector2.ZERO
		for entry:Dictionary in route.items:
			if entry.type!="warp":continue
			if hall.bounds.has_point(Route.point(entry)):
				exits.append(entry)
			elif hall.bounds.has_point(Vector2(entry.to_x,entry.to_y)):
				start=Vector2(entry.to_x,entry.to_y)
		var span:=Vector2(g.stage.left,g.stage.right)
		check(exits.size()==2 and start!=Vector2.ZERO and hall.total>0,"two-way room "+str(id))
		check(Soundscape.theme(g.world,false,hall)==g.world,"outside music "+str(id))
		g.transport(start)
		var cue:=Soundscape.theme(g.world,false,hall)
		counts[cue]=counts.get(cue,0)+1
		check(g.in_room() and g.stage.left==hall.bounds.position.x+Runner.HALF,"room bounds "+str(id))
		g.hero.pos=hall.prize+Vector2(0,39)
		g.step(0,0)
		check(not g.secret,"sealed relic "+str(id))
		for exit:Dictionary in exits:
			g.transport(start)
			g.hero.arrive(Route.point(exit)+Vector2(0,43),g.stage)
			g.hero.warp=0
			g.step(0,0)
			g.step(0,Drive.USE)
			check(not g.in_room() and g.hero.pos==Vector2(exit.to_x,exit.to_y) and span==Vector2(g.stage.left,g.stage.right),"restore bounds "+str(id))
			check(Soundscape.theme(g.world,false,hall)==g.world,"restore music "+str(id))
	check(counts=={12:23,13:18,14:11},"three distinct types of sanctuaries")
	check(Soundscape.theme(7,true)==10 and Soundscape.theme(9,true)==11,"boss music")
	var data:=Route.read(7)
	var g:=Tour.new(data)
	var hall:=g.sanctuary
	var entrance:Dictionary=data.items.filter(func(f):return f.type=="warp" and f.y>0)[0]
	g.hero.pos=Route.point(entrance)+Vector2(0,48)
	g.step(0,Drive.USE)
	check(g.in_room() and g.camera_cut and hall.age==1,"action warps into hall")
	var pt:=func(i:int)->Vector2:return Route.point(data.items[hall.wisps[i]])+Vector2(0,37)
	g.hero.pos=pt.call(1)
	hall.tick(g)
	check(hall.progress==0 and not hall.remaining,"skip ahead does not start clock")
	g.hero.pos=pt.call(0)
	hall.tick(g)
	check(hall.progress==1 and hall.remaining==hall.window,"first wisp starts clock")
	g.hero.pos=hall.start
	for i in hall.window:hall.tick(g)
	check(not hall.progress and not hall.solved and not hall.done and has_event(g,"arrive"),"timeout and free retry")
	for i in hall.total:
		g.hero.pos=pt.call(i)
		hall.tick(g)
	check(hall.solved and not hall.remaining and has_event(g,"dispel") and g.switches.has(hall.channel),"ordered wisps break seal")
	g.hero.pos.y=hall.bounds.end.y+2
	hall.tick(g)
	check(g.in_room() and g.hero.pos==hall.start and hall.solved,"fall after release")
	g.hero.pos=hall.prize+Vector2(0,37)
	g.step(0,0)
	check(g.secret,"claim freed relic")
	for key in ["link","x","value"]:
		var bad:=data.duplicate(true)
		var w:Dictionary=bad.items[hall.wisps[1]]
		w[key]="?" if key=="link" else (0 if key=="x" else 1)
		check(not Route.validate(bad).is_empty(),"malformed wisp "+key)
	var removed:=data.duplicate(true)
	removed.items=removed.items.filter(func(f):return f.type!="warp" or f.y>=0)
	check(not Route.validate(removed).is_empty(),"missing sanctuary exit")
	data=Route.read(79)
	g=Tour.new(data)
	hall=g.sanctuary
	g.hero.carrying="outside"
	g.transport(hall.bounds.position+Vector2(114,1030))
	var orb:int=data.items.find_custom(func(x):return x.type=="orb" and x.y< -5000)
	var socket:int=data.items.find_custom(func(x):return x.type=="socket" and x.y< -5000)
	check(not g.hero.carrying and hall.held_outside=="outside","outer carry slot protected")
	g._use(orb)
	var spawn:=hall.start
	g.transport(g.start)
	check(g.hero.carrying=="outside" and not g.taken.has(orb),"unplaced orb returns to its pedestal")
	g.transport(spawn)
	g._use(orb)
	g._use(socket)
	g.transport(g.start)
	check(g.hero.carrying=="outside" and g.taken.has(orb) and g.taken.has(socket),"mechanism keeps deposited orb")

func test_sunbuds()->void:
	var d:=base()
	d.surfaces+=[
		{"type":"sunbud","x":304,"y":398,"w":193,"h":60,"period":126,"phase":0},
		{"type":"sunbud","x":548,"y":315,"w":147,"h":60,"period":93,"phase":1}]
	var g:=Tour.new(d)
	var one:=g.stage.buds[0]
	var two:=g.stage.buds[1]
	var at:=Vector2(one.bud().x,one.rect.position.y)
	check(not one.enabled and g.stage.on_surface(at)==null,"cannot walk on a closed bud")
	g.step(0,Drive.FIRE)
	play(g,34)
	check(one.enabled and not two.heat and g.stage.on_surface(at)==one,"small flame opens normal flower")
	g.hero.arrive(at,g.stage)
	g.step(0,Drive.FIRE)
	play(g,23)
	check(not two.heat and not g.shots and g.message_time>0,"violet flower needs a charged flame")
	play(g,Runner.CHARGE_TICKS+1,0,Drive.FIRE)
	play(g,25)
	check(two.enabled and two.heat>two.period,"charged flowers hold twice as long")
	play(g,one.heat-14)
	check(one.warning>.51 and one.enabled and g.hero.ground==one,"petal warning")
	play(g,15)
	check(not one.enabled and not g.hero.ground and g.hero.vel.y>0,"closed flower releases the runner")
	var peak:=g.peak
	g.hero.arrive(g.start,g.stage)
	g.step(0,Drive.FIRE)
	play(g,31)
	check(one.enabled and g.peak==peak,"flower reopens without repeat combo")
	d.surfaces[1].phase=2
	check(not Route.validate(d,false).is_empty(),"unknown flower colour")

func test_zephyr()->void:
	var d:=base()
	d.surfaces[0].w=358
	d.surfaces.append({"type":"land","x":1980,"y":500,"w":601,"h":400})
	d.fields=[{"type":"airway","x":312,"y":103,"w":1710,"h":566,"speed":390,"a":397,"b":397},
		{"type":"archway","x":819,"y":187,"w":54,"h":174}]
	check(Route.validate(d,false).is_empty(),"flight course")
	var g:=Tour.new(d)
	var h:=g.hero
	for tick in 78:
		g.step(1,0)
		if h.manta>=0:break
	check(has_event(g,"takeoff") and h.manta==0 and not h.ground,"take off from pier")
	check(h.pos.y<=500-Zephyr.SADDLE,"ray clears the launch pier")
	var y:=h.pos.y
	play(g,21,0,Drive.JUMP|Drive.FIRE)
	check(h.pos.y<y and h.vel.y<0 and g.shots,"climb and shoot")
	var x:=h.pos.x
	play(g,18)
	check(h.vel.y>0 and h.pos.x>x,"cruise on release")
	g.step(0,Drive.USE)
	check(h.twirl==Zephyr.ROLL and has_event(g,"twirl"),"start roll")
	var arch:=Fields.bounds(d.fields[1],g.t)
	h.pos=arch.position+Vector2(24,231)
	Zephyr.check(1,arch,g)
	check(h.hp==Runner.MAX_HP,"roll protects")
	play(g,Zephyr.ROLL+1)
	g.step(0,Drive.USE)
	check(not h.twirl and h.glide_cool>0,"cannot spam roll")
	h.pos=arch.position+Vector2(24,231)
	Zephyr.check(1,arch,g)
	check(h.hp==Runner.MAX_HP-1 and h.manta>=0,"arch collision does not unseat rider")
	play(g,36,-1,Drive.JUMP)
	check(h.vel.x<0 and h.face<0,"able to turn around")
	for i in 200:
		g.step(-1,0)
		if h.manta<0 and h.ground:break
	check(h.pos.x<312 and h.ground==g.stage.all[0],"return landing on first pier")
	h.pos=Vector2(309,500)
	h.vel.x=230
	play(g,4,1)
	h.pos=arch.get_center()+Vector2(0,Runner.HEIGHT*.5)
	Zephyr.check(1,arch,g)
	check(has_event(g,"thread") and g.switches.has("flight#1"),"central thread scores")
	g.events.clear()
	Zephyr.check(1,arch,g)
	check(not has_event(g,"thread"),"reverse flight cannot farm a target")
	for i in 246:
		g.step(0,Drive.UP)
		if h.ground:break
	check(h.pos.x>=2022 and h.manta<0 and h.ground==g.stage.all[1],"automatic final landing even when climbing")
	h.spawn(g.start,g.stage)
	check(h.manta<0 and h.twirl==0,"clear flight on respawn")
	d.surfaces.append({"type":"wall","x":734,"y":351,"w":64,"h":243})
	check(not Route.validate(d,false).is_empty(),"reject walls in flight")
	d.surfaces.pop_back()
	d.fields[1].dy=202
	check(not Route.validate(d,false).is_empty(),"moving arch leaves lane")

func test_armadillo()->void:
	var d:=base()
	d.surfaces.append({"type":"shale","x":400,"y":325,"w":64,"h":175})
	d.surfaces.append({"type":"shale","x":594,"y":325,"w":64,"h":175})
	d.enemies=[{"type":"bastion","x":492,"y":500,"skin":2,"travel":1}]
	var g:=Tour.new(d)
	play(g,45,1,Drive.USE)
	check(not g.stage.all[1].broken and g.hero.pos.x<=383.05,"ordinary slides cannot tunnel")
	d.items=[{"type":"armadillo","x":120,"y":444,"value":240}]
	g=Tour.new(d)
	g.step(0,0)
	check(g.hero.shell==240 and has_event(g,"armor"),"wear armor")
	g.step(1,Drive.USE)
	check(g.hero.drilling() and g.hero.tumble and g.hero.sliding,"armored roll from rest")
	play(g,51,1,Drive.USE)
	check(g.stage.all[1].broken and g.stage.all[2].broken and g.enemies[0].dead and g.hero.hp==4,"bore through shale and armor")
	check(g.peak>=3 and g.hero.vel.x==Runner.ROLL_SPEED,"sustain armored roll for combo")
	g.step(-1,Drive.USE)
	check(not g.hero.tumble and not g.hero.sliding,"brake by reversing")
	g.hero.arrive(g.start,g.stage)
	g.step(0,0)
	check(g.hero.shell<200 and not has_event(g,"armor"),"no continuous refresh")
	play(g,130)
	check(g.hero.shell>205,"shrine regrows before expiry")
	g.hero.spawn(g.start,g.stage)
	check(not g.hero.shell,"armor removed on respawn")
	d.surfaces=[{"type":"shale","x":0,"y":500,"w":190,"h":65},{"type":"land","x":0,"y":752,"w":830,"h":500}]
	var g2:=Tour.new(d)
	play(g2,12,0,Drive.JUMP)
	g2.step(0,Drive.DOWN)
	play(g2,28)
	check(g2.stage.all[0].broken and g2.hero.ground==g2.stage.all[1],"dive into mine")
	d.items[0].value=78
	check(not Route.validate(d,false).is_empty(),"check minimum power duration")

func test_foam()->void:
	var d:=base()
	d.items=[{"type":"bubble","x":120,"y":443,"value":412}]
	var g:=Tour.new(d)
	g.step(0,0)
	check(g.hero.suds==412 and has_event(g,"suds"),"bubble shrine")
	g.step(0,Drive.FIRE)
	g.step(0,0)
	check(not g.foam.ttl and g.shots.size()==1,"ordinary breath still available")
	play(g,Runner.CHARGE_TICKS,0,Drive.FIRE)
	var expected:=g.foam.aim(g.hero,g.stage)
	g.step(0,Drive.JUMP)
	check(has_event(g,"blow") and g.foam.spot==expected and g.foam.ttl==Foam.DURATION,"spring follows displayed aim even at jump")
	play(g,36,1,Drive.JUMP)
	check(g.foam.ttl>0 and g.hero.jumping==1,"one way trampoline")
	for i in 12:
		g.step(1,Drive.DOWN)
		if has_event(g,"foam"):break
	check(g.foam.ttl==0 and g.foam.spent and g.hero.vel.y==-Foam.PLUNGE,"dive gives extra height")
	play(g,Runner.CHARGE_TICKS,0,Drive.FIRE)
	g.step(0,0)
	check(g.hero.suds>0 and g.foam.spent and not g.foam.ttl,"one rebound before landing")
	play(g,90)
	check(g.hero.ground!=null and not g.foam.spent,"landing recharges foam")
	play(g,Runner.CHARGE_TICKS,0,Drive.FIRE)
	g.step(0,0)
	check(g.foam.ttl==Foam.DURATION,"second breath")
	play(g,Foam.DURATION)
	check(not g.foam.ttl,"bubble expires without contact")
	d.surfaces.append({"type":"stone","x":311,"y":145,"w":49,"h":355})
	g=Tour.new(d)
	play(g,Runner.CHARGE_TICKS,0,Drive.FIRE)
	g.step(0,0)
	check(g.foam.spot.x+Foam.RADIUS<=311 and g.foam.ttl>0,"bubble does not reach through rock")
	g.transport(Vector2(50,500))
	check(not g.foam.ttl and g.hero.suds>0,"warp keeps suit and drops spring")
	d.items[0].value=7200
	check(not Route.validate(d,false).is_empty(),"check maximum bubble duration")

func test_survey()->void:
	var menu:=Interface.new()
	menu.journal=Journal.new("")
	menu.routes=JSON.parse_string(FileAccess.get_file_as_string(Route.CATALOG))
	for i in 100:
		menu.game=Tour.new(Route.read(i))
		var chart:=Cartography.new(menu)
		check(chart.sections==menu.game.stage.flags.size()+1 and chart.here==0,"sections %d"%i)
		var items:={}
		for j in chart.sections:
			chart.survey(j)
			check(chart.area.has_area() and chart.area.is_finite() and chart.advice()!="","pause section %d/%d"%[i,j])
			for item in menu.game.data.items:
				if item.type=="star" and chart.includes(Route.point(item)):items[int(item.value)]=true
		check(items.size()==3,"all stars represented %d"%i)
		var room:=menu.game.sanctuary
		if room:
			menu.game.transport(room.bounds.get_center())
			var page:=Cartography.new(menu)
			check(page.local and page.sections==chart.sections+1 and page.includes(room.prize),"survey indoors %d"%i)
	menu.free()

func test_practice()->void:
	var path:=temp+"practice.save"
	var book:=Journal.new(path)
	for w in 10:
		for i in Practice.CARDS.size():
			var drill:=Practice.new(i,w)
			var mark:="%d-%s"%[w+1,drill.label]
			var mov:=PackedVector2Array()
			check(Route.validate(drill.attempt.data,false).is_empty(),"playable practice "+mark)
			for step in 620:
				if drill.tick(Vector2.ZERO):mov.append(drill.sample)
				if drill.passed or drill.missed:break
			check(drill.passed and drill.attempt.state==Tour.State.PLAY and not drill.attempt.hero.hits,"demo "+mark)
			drill.restart(i,false)
			for act in mov:drill.tick(act)
			check(drill.passed and drill.progress==drill.target.size(),"player achieves same result "+mark)
			book.practice|=1<<i
	check(book.save(),"save progress in training")
	var saved:=Journal.new(path)
	check(saved.practice==Practice.all and Practice.count(saved.practice)==Practice.CARDS.size(),"all lessons saved")
	check(not saved.levels and saved.unlocked()==0 and not saved.played and not saved.wins,"separate practice records")

func test_azure()->void:
	var worlds:={}
	for id in 100:
		var route:=Route.read(id)
		var g:=Tour.new(route)
		var hall:=g.sanctuary
		if not hall or not hall.run:continue
		worlds[id/10]=true
		var intro:Dictionary={}
		var way_out:Dictionary={}
		for entry:Dictionary in route.items:
			if entry.type!="warp":continue
			if hall.bounds.has_point(Route.point(entry)):way_out=entry
			elif hall.bounds.has_point(Vector2(entry.to_x,entry.to_y)):intro=entry
		var h:=g.hero
		var dest:=Vector2(intro.to_x,intro.to_y)
		var back:=Vector2(way_out.to_x,way_out.to_y)
		var path:=hall.run.pads
		check(hall.total>=4 and Route.valid_exit(id,hall.to) and Route.summary(route).shortcut==hall.to,"azure version "+str(id))
		g.stars=3
		check(g.hidden(intro),"missing star "+str(id))
		g.stars=7
		check(not g.hidden(intro),"entry "+str(id))
		var trial:=Tour.new(route,{},true)
		trial.stars=7
		check(trial.hidden(intro),"no branch in time challenge "+str(id))
		h.shield=135
		h.haste=190
		h.carrying="outside"
		h.hp=1
		g.transport(dest)
		check(hall.inside and h.carrying=="" and not h.haste and not h.shield and not hall.remaining,"on loan "+str(id))
		h.ground=g.stage.all[path[1]]
		hall.tick(g)
		check(not hall.done and not hall.remaining,"respect order "+str(id))
		h.ground=g.stage.all[path[0]]
		hall.tick(g)
		check(hall.done==1 and hall.remaining==hall.window,"timer start "+str(id))
		hall.remaining=1
		hall.tick(g)
		check(not hall.done and not hall.remaining and h.pos==dest and g.shortcut<0,"timeout "+str(id))
		h.pos=hall.prize
		hall.tick(g)
		check(g.shortcut<0 and not hall.solved,"no skipping "+str(id))
		h.pos=hall.bounds.end+Vector2.DOWN
		hall.tick(g)
		check(h.pos==dest and hall.inside and not g.deaths,"drop "+str(id))
		h.invul=0
		h.hurt(h.center()+Vector2.RIGHT,g.events,g.stage,"shot")
		g.step(0,0)
		check(h.pos==dest and h.hp==1 and g.state==Tour.State.PLAY and not g.deaths,"hurt restores one heart "+str(id))
		g.transport(back)
		check(not hall.inside and h.carrying=="outside" and h.shield==135 and h.haste==190,"return restores bonuses "+str(id))
		g.transport(dest)
		for tile in path:
			h.ground=g.stage.all[tile]
			hall.tick(g)
		check(hall.done==hall.total and not hall.solved,"gate mandatory "+str(id))
		h.arrive(hall.prize+Vector2(0,73),g.stage)
		g.step(0,0)
		check(g.state==Tour.State.WON and g.result().shortcut==hall.to,"win via arch "+str(id))
		var path_name:=temp+"azure-"+str(id)+".save"
		var j:=Journal.new(path_name)
		j.finish(id,g.result())
		var branch:=Journal.new(path_name)
		check(branch.stats.shortcuts==1 and branch.open(hall.to) and branch.open(id+1) and branch.passages.get(hall.to)==id,"branch saved "+str(id))
		var normal:=g.result()
		normal.shortcut=-1
		normal.stars=1
		branch.finish(id,normal)
		check(Journal.new(path_name).open(hall.to),"normal replay keeps fork "+str(id))
	check(worlds.size()==10,"one exit per world")
	var document:=LevelDocument.new()
	document.blank(0)
	document.add("fields","shortcut",Vector2(490,-4750))
	check(not Route.validate(document.level) and document.selected().value==3,"workshop shortcut")
	check(document.restore() and document.level.surfaces.size()==2 and document.level.items.size()==5,"atomic undo course")
	check(document.restore(false) and document.level.surfaces.size()==6 and document.level.items.size()==7,"redo course")
	document.add("fields","shortcut",Vector2(750,-6800))
	check(document.last_error!="" and document.level.fields.size()==1,"only one side room")
	for invalid in [0,1,1.5,10,99]:
		var broken:=document.level.duplicate(true)
		broken.fields[0].value=invalid
		check(not Route.validate(broken).is_empty(),"malformed destination "+str(invalid))
	var orphan:=document.level.duplicate(true)
	orphan.surfaces.remove_at(3)
	check(not Route.validate(orphan).is_empty(),"reject orphan platform")
	orphan=document.level.duplicate(true)
	orphan.items.pop_back()
	check(not Route.validate(orphan).is_empty(),"no return trip")
	document.blank(98)
	document.add("fields","shortcut",Vector2(490,-4750))
	check(document.last_error!="" and not document.level.fields,"no room after penultimate course")

func test_cadence()->void:
	var clock:=Cadence.new()
	var now:=1000000
	clock.update(now)
	for i in 64:
		now+=39998 if i%10==0 else 16667
		clock.update(now)
	check(clock.tier==0,"a few late frames do not reduce quality")
	for q in [1,2]:
		for i in 64:
			now+=25000
			clock.update(now)
		check(clock.tier==q and clock.target()==60,"automatic render scale "+str(q))
	for i in 1100:
		now+=16667
		clock.update(now)
	check(clock.tier==2,"no upward oscillation during a jump")
	clock.begin_level()
	check(clock.tier==1,"try higher detail on scene change")
	for mode in [Cadence.Preset.QUALITY,Cadence.Preset.SPEED,Cadence.Preset.BATTERY]:
		clock.configure(mode)
		for j in 128:
			now+=50000
			clock.update(now)
		check(clock.target()==(30 if mode==Cadence.Preset.BATTERY else 60),"cap "+str(mode))
		check(clock.tier==(0 if mode==Cadence.Preset.QUALITY else 2),"forced scale "+str(mode))
	clock.configure(Cadence.Preset.AUTO)
	check(clock.target()==60 and not clock.tier,"reset auto")
	check(Cadence.buffer(Vector2(1280,720),0)==Vector2i(1280,720),"full buffer")
	check(Cadence.buffer(Vector2(1280,720),1)==Vector2i(1152,648),"balanced buffer")
	check(Cadence.buffer(Vector2(2880,1152),2).x<1600,"ultrawide budget")
	var path:=temp+"power.save"
	for econ in [true,false]:
		var old:=Journal.new(path)
		old.prefs.erase("graphics")
		old.prefs.power=econ
		check(old.save(),"save 1.x power")
		var renewed:=Journal.new(path)
		check(renewed.prefs.graphics==(Cadence.Preset.BATTERY if econ else Cadence.Preset.AUTO),"1.x power")
	DirAccess.remove_absolute(path)
	DirAccess.remove_absolute(path+".bak")
