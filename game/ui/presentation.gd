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
	sprite("islands",world,at-Vector2(0,102+9*sin(clock*1.63)),327)
	card(at+Vector2(0,166),Vector2(884,236))
	para(Atlas.INTRO[world],at+Vector2(0,111),795,24,MILK)
	button("depart",at+Vector2(0,213),315,70,"En route !",GOLD,"play",true,32)
