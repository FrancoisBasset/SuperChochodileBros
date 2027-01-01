class_name Logbook
extends RefCounted

## Each entry jumps straight to the matching level on the chart,
## without starting it or overwriting another checkpoint.
const SELECT_W:=94.0
const LABELS:=["Niveaux","Étoiles","Reliques","Fragments","Pièces","Brasiers"]
const ICONS:=["compass","star","bag","shard","coin","fire"]

static func draw(c:Interface)->void:
	var page:=c.page
	var w:=maxi(0,page-1)
	var j:=c.journal
	var p:=c.center
	c.sky(page!=0)
	c.header("Carnet de voyage" if not page else Atlas.WORLDS[w],"Statistiques et records" if not page else "Carnet   •   Monde %d"%page)
	var x:=p.x+50
	var by:=p.y-192
	c.button("ledger/0",Vector2(p.x-501,by),122,61,"Tout",Interface.GOLD if not page else Interface.SURF,"stats",not page,20)
	for i in 10:
		var pos:=Vector2(x+(i-4.5)*SELECT_W,by)
		var action:="ledger/%d"%(i+1)
		var active:=i+1==page
		c.register(action,Rect2(pos-Vector2(45,39),Vector2(90,80)),active)
		var color:=Interface.GOLD if active else Interface.PLATE
		c.pill(pos,Vector2(87,61),color,20,Ink.WHITE if c.hot(action) else (Ink.HONEY if active else Interface.ICE),4 if c.hot(action) else 1)
		var icon:=pos-Vector2(11,7+2.7*sin(c.clock*2.7+i))
		c.sprite("islands",i,icon,71)
		var label:=pos+Vector2(25,11)
		c.draw_circle(label,16,Ink.NAVY,true,-1,true)
		c.txt(str(i+1),label,20,Ink.HONEY if active else Ink.WHITE)
	if not page:_totals(c,j)
	else:_region(c,j,w)

static func _totals(c:Interface,j:Journal)->void:
	var p:=c.center
	var vals:=[j.levels.size(),j.stats.stars,j.stats.secrets,j.stats.shards,j.stats.coins,j.stats.trials]
	var limits:=[100,300,100,0,0,100]
	for row:Dictionary in c.routes:
		limits[3]+=int(row.shards)
		limits[4]+=int(row.coins)
	var at:=p+Vector2(-386,22)
	c.card(at,Vector2(320,277),Color("1a3654e8"),33)
	c.glow(at,191,Color("79f6fc81"))
	if c.scene and c.scene.place=="stats" and c.scene.leaf==0:
		c.draw_texture_rect(c.scene.get_texture(),c.box,false)
	else:c.sprite("islands",j.unlocked()/10,at,217)
	c.pill(at+Vector2(0,-110),Vector2(257,41),Ink.NAVY,21)
	c.txt("Passages azur    %d / 10"%j.stats.shortcuts,at+Vector2(0,-110),21,Ink.MINT)
	c.txt("Sceaux",at+Vector2(-57,97),23,Ink.WHITE)
	c.icon("crown",at+Vector2(17,94),47)
	c.txt("%d / 10"%j.stats.seals,at+Vector2(71,97),23,Ink.HONEY)
	for i in 6:
		var pos:=p+Vector2(-20+376*(i%2),-75+97*(i/2))
		c.card(pos,Vector2(353,83),Interface.PLATE,23)
		c.icon(ICONS[i],pos+Vector2(-140,0),54)
		var done:bool=vals[i]>=limits[i]
		c.txt(LABELS[i],pos+Vector2(-102,-10),20,Ink.WHITE,false,0,Ink.DARK,106,1)
		var value:="%d / %d"%[vals[i],limits[i]]
		c.txt(value,pos+Vector2(155,-10),24,Ink.MINT if done else Ink.HONEY,true,0,Ink.DARK,153,-1)
		var f:=clampf(float(vals[i])/limits[i],0,1)*smoothstep(0,.51,c.screen_time)
		c.pill(pos+Vector2(25,14),Vector2(261,11),Ink.DARK,6)
		if f>0:c.pill(pos+Vector2(25+127*(f-1),14),Vector2(254*f,6),Interface.TEAL if not done else Ink.HONEY,3)
	c.card(p+Vector2(0,231),Vector2(1085,103),Interface.PLATE,24)
	var labels:=["Score aventure","Victoires","Vies perdues","Temps de jeu","Enchaînement"]
	var nums:=[str(j.stats.score),str(j.wins),str(j.deaths),_time(j.played),"×"+str(j.stats.peak)]
	for i in 5:
		var a:=p+Vector2((i-2)*211,213)
		if i:c.draw_line(a-Vector2(104,16),a-Vector2(104,-54),Color("326088"),2,true)
		c.txt(nums[i],a,30,Ink.HONEY,true,0,Ink.NAVY,190)
		c.txt(labels[i],a+Vector2(0,39),19,Interface.ICE,false)
	c.txt("Choisis un monde pour voir les objets manquants et tes records par niveau.",p+Vector2(0,315),19,Ink.WHITE,false,4)

static func _time(t:int)->String:
	if t<216000:return Atlas.clock(t)
	return "%d h %02d"%[t/216000,(t/3600)%60]

static func _region(c:Interface,j:Journal,w:int)->void:
	var p:=c.center
	var complete:=0
	var crowns:=0
	var sum:=0
	for i in 10:
		var a:=p+Vector2(552*(i/5)-276,-78+80*(i%5))
		var id:=i+w*10
		var goal:Dictionary=c.routes[id]
		var best:=j.record(id)
		var open:=j.open(id)
		var tag:="inspect/%d"%id
		var finish:bool=best.time>0
		var full:bool=finish and best.stars==7 and best.secret and best.coins>=goal.coins and best.shards>=goal.shards
		var expert:=j.record(id,true)
		sum+=int(best.time)
		if full:complete+=1
		if expert.time:crowns+=1
		c.register(tag,Rect2(a-Vector2(264,37),Vector2(528,74)))
		c.pill(a+Vector2.DOWN*3,Vector2(532,73),Ink.DARK,21)
		var tone:=Color("115966") if full else (Interface.PLATE if open else Color("1a2a4af4"))
		c.pill(a,Vector2(532,73),tone.lightened(.11) if c.hot(tag) else tone,21,Ink.HONEY if c.hot(tag) else (Ink.MINT if full else Color("6595bd")),4 if c.hot(tag) else 2)
		c.draw_circle(a+Vector2(-231,0),23,Interface.TEAL if finish else (Interface.GOLD if open else Ink.DARK),true,-1,true)
		if open:c.txt(str(i+1),a+Vector2(-231,-1),26,Ink.NAVY)
		else:c.icon("lock",a+Vector2(-231,0),26)
		c.txt(goal.name,a+Vector2(-193,-16),22,Ink.WHITE if open else Interface.MUTED,true,0,Ink.NAVY,287,1)
		c.stars(a+Vector2(-156,15),best.stars,24)
		c.sprite("treasures",w+10,a+Vector2(-88,15),25,Ink.WHITE if best.secret else Color("7582a7"))
		var at:=a+Vector2(-51,16)
		for slot in ["coins","shards"]:
			c.icon("coin" if slot=="coins" else "shard",at,25)
			c.txt("%d/%d"%[best[slot],goal[slot]],at+Vector2(17,0),18,Ink.MINT if best[slot]>=goal[slot] else Interface.ICE,true,0,Ink.DARK,74,1)
			at.x+=101
		c.txt(Atlas.clock(best.time,true) if finish else "—",a+Vector2(163,-15),20,Ink.HONEY,true,0,Ink.NAVY,104)
		c.icon("fire",a+Vector2(133,15),25,Ink.WHITE if expert.time else Interface.MUTED.darkened(.4))
		if expert.time:c.txt(Atlas.clock(expert.time,true),a+Vector2(186,16),17,Ink.MINT)
		if open:Glyph.draw(c,"right",a+Vector2(242,0),19,Ink.MILK)
	var label:="%d / 10 collections complètes    •    %d / 10 Brasiers"%[complete,crowns]
	if sum:label+="    •    Temps cumulé   "+Atlas.clock(sum,true)
	c.txt(label,p+Vector2(0,304),22,Ink.MILK,true,6,Ink.NAVY,1080)
