class_name PadSkin
extends RefCounted

## Keep the visual footprint smaller than the hit zones. Labels and icons
## report what the simulation will actually do on the next press.
const TINT:={"jump":Color("0abbb1"),"fire":Color("fa5e38"),"use":Color("ffb61f")}

static func _action(g:Tour)->String:
	var h:=g.hero
	if g.near>=0:return "Action"
	if h.hit_stun:return ""
	if h.manta>=0:return "Vrille"
	if h.swimming:return "Propulsion"
	if h.bud>=0 or h.planet>=0 or h.rail>=0 or h.swing>=0 or h.climbing or (h.sliding and h.tumble):return ""
	if h.ground:return "Rouler" if h.shell else "Glissade"
	if h.dashes and not h.diving and not h.sliding:return "Ruée"
	return ""

static func _icon(c:Interface,action:String,p:Vector2,r:float,color:Color)->void:
	match action:
		"Action":
			Glyph.draw(c,"use",p,r*0.93,color)
		"Glissade","Rouler":
			c.line_strip([p+Vector2(-0.49,-0.27)*r,p+Vector2(0,-0.03)*r,p+Vector2(0.48,-0.28)*r],color,r*0.18)
			c.pill(p+Vector2(0,r*0.32),Vector2(r*1.1,r*0.16),color,6)
		"Vrille":
			c.draw_arc(p,r*.47,0,PI*1.72,31,color,r*.17,true)
			var end:=p+Vector2.from_angle(PI*1.72)*r*.47
			c.triangle(end+Vector2(.33,.25)*r,end+Vector2(.08,-.32)*r,end+Vector2(-.26,.11)*r,color)
		"Propulsion":
			for i in 2:
				Glyph.draw(c,"up",p+Vector2(0,(i-0.42)*r*0.42),r*0.77,color)
		_:
			for i in 2:
				Glyph.draw(c,"right" if c.game.hero.face>0 else "left",p+Vector2((i-0.5)*r*0.41,0),r*0.83,color)

static func _button(c:Interface,name:String,at:Vector2,r:float,alpha:float,held:bool)->void:
	var h:=c.game.hero
	var label:String=Controls.NAMES[name]
	if name=="use":label=_action(c.game)
	if name=="jump":
		if h.manta>=0:label="Monter"
		elif h.bud>=0:label="Envol"
		elif h.rail>=0:label="Voie"
		elif h.swing>=0:label="Élan"
		elif h.feather and not h.ground:label="Planer"
		elif h.wall_coyote:label="Mur"
	var disabled:=not label or (label=="Vrille" and h.glide_cool>0) or (name=="fire" and (h.bud>=0 or h.tumble or h.pollen)) or (name=="use" and label=="Propulsion" and h.surge_time>0)
	var base:Color=TINT[name] if not disabled else Ink.NAVY
	var bubble:=name=="fire" and c.game.foam.ready(h) and not disabled
	if h.rime and name=="fire" and not disabled:
		base=Color("008fdd")
		label="Givre"
	elif bubble:
		base=Color("147edd")
		label="Bulle"
	var hot:=name=="use" and label=="Action"
	var p:=at+Vector2.DOWN*(5 if held else 0)
	if held:base=base.lightened(0.19)
	if hot:base=Color("ffdf54")
	if disabled:alpha*=0.46
	# When the centre clears over a hazard retain the silhouette of the
	# touch target, including an inner contrast line against bright skies.
	var rim:=maxf(alpha,.47 if not disabled else .21)
	if not held:
		c.draw_arc(p+Vector2(0,4),r,0,TAU,55,Color(Ink.DARK,0.57*rim),6,true)
	c.draw_circle(p,r,Color(base,(0.77 if held else 0.62)*alpha),true,-1,true)
	c.draw_arc(p,r*0.88,0,PI,26,Color(base.darkened(0.25),0.50*alpha),r*0.16,true)
	c.draw_arc(p,r,0,TAU,56,Color(Ink.WHITE,0.93*rim),3.7,true)
	c.draw_arc(p,r-6,PI*1.14,PI*1.59,21,Color(Ink.WHITE,0.54*alpha),3.0,true)
	var color:=Color(Ink.WHITE,maxf(.36,alpha) if name=="jump" else alpha)
	if name=="fire":
		if h.charge:
			var power:=float(h.charge)/Runner.CHARGE_TICKS
			c.draw_arc(p,r+5,-PI*0.5,TAU*power-PI*0.5,46,Color(Ink.HONEY,alpha),6,true)
			if power==1 and not h.rime:
				c.glow(p,r*1.33,Color(1.0,0.84,0.23,alpha*0.55))
				label="Relâche !"
		if h.rime:Regalia.flake(c,p,.57*r,color,c.clock*.44)
		elif bubble:Lustre.bead(c,p,.62*r,alpha)
		else:c.icon("fire",p+Vector2(1,-1),r*1.42,color)
	elif name=="jump":
		Glyph.draw(c,name,p,r,color)
		if h.bud>=0:
			c.draw_arc(p,r+6+2*sin(c.clock*7),0,TAU,51,Color(Ink.HONEY,alpha*0.85),3.7,true)
		if not h.ground and h.bud<0 and not h.swimming and h.rail<0 and h.manta<0 and h.swing<0 and h.planet<0 and h.jumping<2:
			Glyph.draw(c,"up",p-Vector2(0,r*0.43),r*0.60,color)
	else:
		_icon(c,label,p,r,Color(Ink.WHITE if disabled else Ink.NAVY,alpha))
		if hot:c.draw_arc(p,r+6+2*sin(c.clock*7),0,TAU,51,Color(Ink.HONEY,alpha*0.85),3.5,true)
		if label=="Vrille" and h.glide_cool:
			c.draw_arc(p,r+5,-PI*.5,TAU*(1-h.glide_cool/float(Zephyr.RECOVERY))-PI*.5,44,Color(Ink.MINT,alpha),6,true)
		if label=="Propulsion" and h.surge_time:
			c.draw_arc(p,r+5,-PI*0.5,TAU*(1-h.surge_time/57.0)-PI*0.5,44,Color(Ink.MINT,alpha),7,true)
	if alpha>0.85 and c.journal.prefs.hints and (c.game.t<273 or hot or label in ["Relâche !","Envol","Vrille","Monter","Rouler","Givre"]):
		c.txt(label,p-Vector2(0,r+17),18,Ink.WHITE,true,4,Ink.NAVY,119.0)

## A shot, a live enemy or a seal must never disappear under a thumb pad.
## The player keeps the same target even if a foe retreats to the corner.
static func _clearance(g:Tour,p:Vector2,r:float)->float:
	var space:=p.distance_to(g.hero.center())-r-14
	for hunt:Pursuit in g.hunts:
		if hunt.t and not hunt.off:
			space=minf(space,p.distance_to(hunt.bite())-r-95)
			for plank:Platform in hunt.decks:
				if plank.enabled:space=minf(space,p.distance_to(plank.rect.get_center())-r-plank.rect.size.x*.29)
	if g.boss and g.boss.active and not g.boss.dead:
		if g.boss.locked():space=minf(space,p.distance_to(g.boss.ward.at)-r-18)
		if g.boss.aligning():space=minf(space,p.distance_to(g.boss.sky.point()-Vector2(0,42))-r-42)
		space=minf(space,p.distance_to(g.boss.weak())-r-20)
		space=minf(space,p.distance_to(g.boss.pos-Vector2(0,93))-r-35)
	for i in g.stage.fields(p.x):
		var f:Dictionary=g.data.fields[i]
		if f.type=="archway":
			var arch:=Fields.bounds(f,g.t)
			for y in [arch.position.y,arch.get_center().y,arch.end.y]:
				space=minf(space,p.distance_to(Vector2(arch.get_center().x,y))-r-25)
		if f.type=="lotus":space=minf(space,p.distance_to(Fields.bounds(f,g.t).get_center())-r-26)
	for shot in g.shots:
		if not shot.ally and not shot.dead:
			space=minf(space,p.distance_to(shot.pos)-r-shot.radius)
	for enemy in g.enemies:
		if not enemy.dead and absf(p.x-enemy.pos.x)<182:
			space=minf(space,p.distance_to(enemy.pos-Vector2(0,26))-r-7)
	return clampf(space/67.0,0.22,1.0)

static func paint(c:Interface)->void:
	var offset:=c.field.camera.offset if c.field else Vector2.ZERO
	for name in c.pad.coords:
		if name=="use" and not c.pad.accessible:continue
		var p:Vector2=c.pad.coords[name]
		var held:=c.practice.highlighted(name) if c.practice and c.practice.demo else c.pad.has(name)
		var r:float=c.pad.zones[name]*(0.82 if held else 0.91)
		var alpha:=_clearance(c.game,p+offset,r)
		if c.practice and c.practice.demo and held:
			alpha=1.0
			c.glow(p,r*1.86,Color("ffd238b0"))
			c.draw_arc(p,r+10,0,TAU,51,Ink.HONEY,7,true)
		if TINT.has(name):
			_button(c,name,p,r,alpha,held)
		else:
			if held:p.y+=3
			var base:=Color(Interface.TEAL,0.72*alpha) if held else Color(Ink.DARK,0.36*alpha)
			c.draw_circle(p,r,base,true,-1,true)
			c.draw_arc(p,r,0.0,TAU,43,Color(Ink.WHITE,(0.98 if held else 0.74)*maxf(.51,alpha)),3.0,true)
			Glyph.draw(c,name,p,r*0.92,Color(Ink.WHITE,alpha*0.96))
