class_name Presentation
extends Interface

func _draw() -> void:
	hits.clear()
	if not art:
		return
	match screen:
		"title","menu": AtlasUI.title(self)
		"worlds": AtlasUI.worlds(self)
		"levels": AtlasUI.levels(self)
		"intro": _prologue()
		"briefing": _briefing()
		"guide": Cabinet.guide(self)
		"collection": Cabinet.collection(self)
		"credits": Cabinet.credits(self)
		"stats": Cabinet.statistics(self)
		"settings": Cabinet.settings(self)
		"epilogue": Cabinet.epilogue(self)
		"play": HUD.play(self)
		"pause": HUD.pause(self)
		"victory": HUD.victory(self)
		"lost": HUD.lost(self)
	screen_top()

func _prologue() -> void:
	sky(true)
	var p:=center
	var offset:=Vector2(0,90*pow(maxf(0,1-screen_time*2.7),3))
	var at:=p+offset
	header(Atlas.WORLDS[world],"Chapitre %02d" % (world+1))
	glow(at-Vector2(0,106),324,Color("ffffcead"))
	if scene and scene.place=="intro":draw_texture_rect(scene.get_texture(),box,false)
	else:sprite("islands",world,at-Vector2(0,102+9*sin(clock*1.63)),327)
	card(at+Vector2(0,166),Vector2(884,236))
	para(Atlas.INTRO[world],at+Vector2(0,111),795,24,MILK)
	button("depart",at+Vector2(0,213),315,70,"En route !",GOLD,"play",true,32)

func _briefing()->void:
	sky(true)
	draw_rect(box,Color("42153465"))
	header(routes[index].name,"Brasier   •   "+Atlas.label(index))
	var b:=Blaze.new(index)
	var at:=center+Vector2(0,21+86*pow(maxf(0,1-screen_time*3.6),3))
	var size:=minf(safe.size.x-90,954)
	card(at,Vector2(size,493),Color("2a204bf5"),38)
	glow(at-Vector2(0,177),222,Color("f45f373c"))
	icon("fire",at-Vector2(0,216+4*sin(clock*4)),125,WHITE,0.07*sin(clock*3))
	txt(b.objective(),at-Vector2(0,126),47,HONEY)
	para(b.hint(),at-Vector2(0,47),size-110,24,MILK)
	pill(at+Vector2(0,43),Vector2(size-150,69),Color("1a183a"),30)
	icon("life",at+Vector2(-302,43),44)
	txt("Une seule vie",at+Vector2(-191,42),24,WHITE)
	txt(Atlas.clock(b.limit),at+Vector2(0,42),39,HONEY)
	txt("Dégâts    −1 s",at+Vector2(199,42),24,WHITE)
	txt("Chaque vie ramassée donne 2 s. Les drapeaux soignent sans sauvegarder.",at+Vector2(0,101),20,ICE,false,0,NAVY,size-91)
	button("depart",at+Vector2(0,175),337,74,"C’est parti !",GOLD,"play",true,32)
	var best:=journal.record(index,true)
	var line:="Ta sauvegarde d’aventure reste intacte."
	if best.time:line="Record personnel   •   %s   •   %d points"%[Atlas.clock(best.time,true),best.score]
	txt(line,at+Vector2(0,281),21,MILK,true,5)
