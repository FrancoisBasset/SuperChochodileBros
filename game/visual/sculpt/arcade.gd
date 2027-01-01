class_name Cloister
extends RefCounted

## One backdrop for each type of trial. The tinted vistas stay visible
## through the colonnade. Columns advance faster than the interior lights.
const TINT:=["183645","173859","4e204a","42205e","0b3156","222572","44447e","462345","572239","241458"]

static func backdrop(c:Ink,o:Vector2,v:Vector2,g:Tour,eco:bool)->void:
	var hall:=g.sanctuary
	var tint:=Color(TINT[g.world])
	if hall.run:tint=tint.lerp(Color("014974"),.59)
	var gold:=Color("ffbe6c") if hall.wardens else Color("83fffd")
	var light:=tint.lerp(gold,.31)
	var tone:=Color(tint.darkened(.22),.93)
	c.draw_rect(Rect2(Vector2.ZERO,v),tone)
	var x:float=(o.x-hall.bounds.position.x)*.18
	var y:=v.y*.49-(o.y+v.y*.59-hall.start.y)*.17
	for n in range(floori(x/464)-1,ceili((x+v.x)/464)+1):
		var mid:=Vector2(n*464-x,y+89*sin(n*6.8))
		c.glow(mid,556.0,Color(light,0.84),1.12)
		c.glow(mid-Vector2(0,421),233,Color(gold,0.14),1.97)
	c.draw_texture_rect(c.art.edge,Rect2(Vector2.ZERO,v),false,Color("14113aca"))
	# Darken the solid sides outside the room so a wall does not look
	# like another playable passage behind the column.
	var left:=hall.bounds.position.x-o.x
	var right:=hall.bounds.end.x-o.x
	if left>0:c.draw_rect(Rect2(0,0,left,v.y),Color("080f2bcb"))
	if right<v.x:c.draw_rect(Rect2(right,0,v.x-right,v.y),Color("080f2bcb"))
	if eco:return
	for i in 66:
		var px:=fposmod(657.5*i-x*1.67+cos(7.7*i+c.clock)*43,v.x+61)-27
		var py:=fposmod(631.2*i-c.clock*(12+4*(i%4))+y,v.y+31)-16
		var glow:=0.55+sin(2.3*c.clock+i*9.4)*0.37
		c.draw_circle(Vector2(px,py),(i%4)*.79+.61,Color(gold,glow),true,-1,true)

static func gallery(d:Diorama,room:Sanctuary)->void:
	var origin:=room.bounds.position.x
	var dx:=d.o.x-origin
	var y:=d.view.y*0.32-(d.o.y+d.view.y*0.61-room.start.y)*0.44
	var west:=dx*.52
	var span:=523
	if room.run:_race(d,room)
	else:_cloister(d,room,west,y,span)
	for side:int in [-1,1]:
		var edge:float=(room.bounds.position.x if side<0 else room.bounds.end.x)-d.o.x
		if edge> -110 and edge<d.view.x+110:
			var rate:=d.o.y-room.start.y
			for i in range(floori(rate/360)-1,ceili((rate+d.view.y)/360)+1):
				d._piece("tablet",edge+side*59,i*360-rate,-106,Vector3.ONE,Diorama.METAL)
	if room.solved or room.run:return
	var p:=room.prize-d.o
	if p.x<d.view.x+75 and p.x> -75:
		d._piece("seal",p.x,p.y,247,Vector3.ONE*0.94,Diorama.LOOT,Vector3(-Diorama.ANGLE,0,d.time*.67))

static func _cloister(d:Diorama,room:Sanctuary,west:float,y:float,span:float)->void:
	for j in range(floori(west/span)-1,ceili((west+d.view.x)/span)+1):
		var x:=float(j*span-west)
		var rot:=Vector3(-Diorama.ANGLE,0,0)
		if x < -355 or x > d.view.x+355:continue
		if not d.sparse and not j%2:
			var size:=Vector3.ONE*(.79 if room.wardens else 0.96)
			var py:=y+90+61*(j%2)
			d._piece("rose_window",x,py,-1717,size,Diorama.DISTANCE,rot)
			if room.wisps:
				d._piece("sunwheel",x,py,-1647,size,Diorama.MIDDLE,Vector3(-Diorama.ANGLE,0,d.time*.174))
		if not d.sparse and j%2:
			var bank:=["orchids","mask","scarab","prisms","jelly","chateau","sakura","belfry","totem","eclipse"]
			var scale:float=[.52,.38,.48,.72,1.08,.51,.73,.65,.38,.39][d.world]
			d._piece(bank[d.world],x,y+268,-1511,Vector3.ONE*scale,Diorama.DISTANCE)
		d._piece("arcade",x,y+21,-1090,Vector3.ONE*1.09,Diorama.MIDDLE,rot)
		if j%2 and not d.sparse:
			var swing:=0.078*sin(d.time*1.32+j)
			d._piece("lamp",x+329*swing,y+41,-711,Vector3.ONE,Diorama.FOLIAGE,Vector3(-Diorama.ANGLE,0,swing))

static func _race(d:Diorama,room:Sanctuary)->void:
	var dx:=(d.o.x-room.bounds.position.x)*.59
	var dy:=(d.o.y+d.view.y*.59-room.start.y)*.47
	var window:=Rect2(Vector2.ZERO,d.view).grow(161)
	for i in range(floori(dx/706)-1,ceili((dx+d.view.x)/706)+1):
		var x:=i*706.0-dx
		var y:=d.view.y*.56-fposmod(dy-i*675.0+533,1066)+533
		for j in range(-1,2):
			var yy:=y+j*1066
			if yy< -496 or yy>d.view.y+496:continue
			var spin:=d.time*.13*(1 if i%2 else -1)
			d._piece("azur_bank",x,yy,-1251,Vector3.ONE*1.41,Diorama.DISTANCE,Vector3(-Diorama.ANGLE,0,spin))
			if not d.sparse:
				var yaw:=sin(i+d.time*.53)*.39
				d._piece("voyager",x,yy+sin(i+d.time*1.35)*61,-1155,Vector3.ONE,Diorama.DISTANCE,Vector3(-Diorama.ANGLE,yaw,.12*sin(d.time)))
	for i in room.run.pads.size():
		var s:=d.current.all[room.run.pads[i]]
		var p:=Vector2(s.rect.get_center().x,s.rect.position.y)-d.o
		if window.has_point(p) and s.enabled:
			d._piece("azure_pad",p.x,p.y,78,Vector3(minf(1.,s.rect.size.x/111.),1.,1.),Diorama.LOOT if i<=room.done else Diorama.MIDDLE)
	var target:=room.prize-d.o
	if window.has_point(target):gate(d,target,1.0,room.done==room.total)

static func gate(d:Diorama,p:Vector2,s:float,active:bool)->void:
	var mat:=Diorama.LOOT if active else Diorama.MIDDLE
	d._piece("meridian",p.x,p.y,125,Vector3.ONE*s,mat,Vector3(-Diorama.ANGLE,0,0))
	if active:
		d._piece("azimuth",p.x,p.y,187,Vector3.ONE*s*(1.0+.11*sin(d.time*3)),Diorama.LOOT,Vector3(-Diorama.ANGLE,0,d.time*.91))
	else:d._piece("seal",p.x,p.y,199,Vector3.ONE*.88*s,Diorama.LOOT,Vector3(-Diorama.ANGLE,0,d.time*.56))

static func wisp(d:Diorama,f:Dictionary,hall:Sanctuary)->void:
	var index:=int(f.value)-1
	if index<hall.progress or hall.solved:return
	var lit:=int(index==hall.progress)
	var p:=Route.point(f)-d.o
	if p.x< -76 or p.x>d.view.x+76:return
	var phase:=d.time*4.5+index
	p+=Vector2(5*cos(phase*.66),6*sin(phase))
	var size:=(1.03 if lit else .78)*Vector3.ONE
	d._piece("wisp%d"%lit,p.x,p.y,216,size,Diorama.LOOT,Vector3(-Diorama.ANGLE,.3*sin(phase),.09*cos(phase)))
	var wing:=sin(phase*6.3)*.51+.16
	for sign_x:int in [-1,1]:
		d._piece("wing%d"%lit,p.x+11*sign_x,p.y-2,206,size,Diorama.LOOT,Vector3(-Diorama.ANGLE,0.0 if sign_x>0 else PI,sign_x*wing))

## The effect expands from the destination. It leaves the controls live
## on the first frame and keeps platforms visible through the opening.
static func passage(c:Ink,p:Vector2,v:Vector2,t:float,eco:bool)->void:
	var r:=73.0+smoothstep(-.17,1.0,t)*v.x*.61
	var a:=(1-t)*(1-t)
	c.draw_rect(Rect2(Vector2.ZERO,v),Color("462675",a*.33))
	c.glow(p,r*1.6,Color("d693ff",a*.73))
	var steps:=42 if eco else 82
	c.draw_arc(p,r,0,TAU,steps,Color("b386ff",a*.48),45*a+1,true)
	c.draw_arc(p,r,0,TAU,steps,Color("fff0ff",a),9*a+1,true)
	for j in (7 if eco else 17):
		var ray:=Vector2.from_angle(j*2.39+t*.53)
		c.starlet(p+ray*r*(.63+(j%8)*.055),(7+5*sin(j*9))*sqrt(a),Color(Ink.MILK,1.0-t),t*2.3+j)
