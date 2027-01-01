class_name WorkshopBoard
extends Control

## Draw the actual game geometry and art. The overlay displays the exact editable
## rectangles, including invisible triggers, and uses the same camera for picking.
signal selection_changed
signal modified
signal coordinates(position:Vector2,zoom:float)
signal placed
signal rejected(message:String)
const PALETTE:={"surfaces":Color("64ffe3"),"fields":Color("fd9264"),"items":Color("ffe16c"),"enemies":Color("ff809e")}
var ink:=Ink.new()
var before_select:Callable
var doc:LevelDocument
var game:Tour
var landscape:Landscape
var horizon:Horizon
var objects:Interactions
var actors:Encounter
var camera:=Vector2.ZERO
var zoom:=0.66
var held:=false
var dragging:=false
var pan:=false
var grab:=Vector2.ZERO
var insert_group:=""
var insert_kind:=""
var show_lines:=true
var show_grid:=true
var layers:={"surfaces":true,"fields":true,"items":true,"enemies":true}
var pointer:=Vector2.ZERO

func setup(document:LevelDocument,bank:ArtBank) -> void:
	doc=document
	clip_contents=true
	focus_mode=Control.FOCUS_CLICK
	custom_minimum_size=Vector2(470,330)
	size_flags_horizontal=Control.SIZE_EXPAND_FILL
	size_flags_vertical=Control.SIZE_EXPAND_FILL
	ink.art=bank
	ink.draw.connect(_paint)
	add_child(ink)
	resized.connect(refresh)
	ink.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	refresh()

func refresh() -> void:
	if not doc or doc.level.is_empty():return
	game=Tour.new(doc.level)
	landscape=Landscape.new(game.stage)
	objects=Interactions.new(game)
	actors=Encounter.new(game)
	horizon=Horizon.new(game.world,game.id)
	if ink.art.region!=game.world:ink.art.prepare(game.world)
	ink.scale=Vector2.ONE*zoom
	ink.queue_redraw()

func _process(_dt:float) -> void:
	if ink.art:
		var loading:=not ink.art.stream.is_empty()
		ink.art.poll()
		if loading:ink.queue_redraw()

func home() -> void:
	var start:=Route.point(doc.level.start)
	camera=start-Vector2(200,size.y*0.66)/zoom
	ink.queue_redraw()

func center_on(p:Vector2) -> void:
	camera=p-size/(2*zoom)
	ink.queue_redraw()

func magnify(at:Vector2,factor:float) -> void:
	var world:=camera+at/zoom
	zoom=clampf(zoom*factor,0.07,2.4)
	camera=world-at/zoom
	ink.scale=Vector2.ONE*zoom
	ink.queue_redraw()
	coordinates.emit(world,zoom)

func _rect(group:String,item:Dictionary) -> Rect2:
	if group=="surfaces" and item.type=="slope":
		var b:=Route.box(item)
		b.position.y+=minf(0,item.get("dy",0))
		b.size.y+=absf(item.get("dy",0))
		return b
	if group in ["fields","surfaces"]:return Route.box(item)
	var at:=Route.point(item)
	if group=="boss":return Rect2(at-Vector2(101,193),Vector2(202,193))
	if group in ["goal","start","enemies"]:return Rect2(at-Vector2(32,64),Vector2(64,64))
	if item.type=="checkpoint":return Rect2(at-Vector2(28,114),Vector2(64,114))
	return Rect2(at-Vector2(22,22),Vector2(44,44))

func pick(at:Vector2,cycle:=false) -> bool:
	var list:=[]
	for tag in ["boss","start","goal"]:
		if doc.level.has(tag) and _rect(tag,doc.level[tag]).has_point(at):list.append([tag,-1])
	for section in ["items","enemies","surfaces","fields"]:
		if not layers[section]:continue
		for i in range(doc.level[section].size()-1,-1,-1):
			if _rect(section,doc.level[section][i]).grow(2/zoom).has_point(at):
				list.append([section,i])
	if list.is_empty():return false
	var which:=0
	if cycle:
		for i in list.size():
			if list[i][0]==doc.section and list[i][1]==doc.index:
				which=(i+1)%list.size()
				break
	doc.select(list[which][0],list[which][1])
	grab=Route.point(doc.selected())-at
	selection_changed.emit()
	ink.queue_redraw()
	return true

func _gui_input(event:InputEvent) -> void:
	if event is InputEventMouseButton:
		var at:Vector2=camera+event.position/zoom
		match event.button_index:
			MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:magnify(event.position,1.19 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1.0/1.19)
			MOUSE_BUTTON_MIDDLE,MOUSE_BUTTON_RIGHT:
				pan=event.pressed
				mouse_default_cursor_shape=CURSOR_DRAG if pan else CURSOR_ARROW
			MOUSE_BUTTON_LEFT:
				if not event.pressed:
					if dragging:
						dragging=false
						modified.emit()
					held=false
					return
				grab_focus()
				if before_select.is_valid() and not before_select.call():
					accept_event()
					return
				if insert_group:
					doc.add(insert_group,insert_kind,at)
					if doc.last_error:
						rejected.emit(doc.last_error)
						accept_event()
						return
					layers[insert_group]=true
					if not event.shift_pressed:insert_group=""
					placed.emit()
					modified.emit()
				else:
					held=pick(at,event.alt_pressed)
		accept_event()
	if event is InputEventMouseMotion:
		pointer=camera+event.position/zoom
		coordinates.emit(pointer,zoom)
		if pan:
			camera-=event.relative/zoom
			ink.queue_redraw()
		elif held and event.button_mask&MOUSE_BUTTON_MASK_LEFT:
			if not dragging:
				doc.remember()
				dragging=true
			doc.move(pointer+grab,not event.shift_pressed)
			refresh()
		elif insert_group:ink.queue_redraw()

func _paint() -> void:
	if not game:return
	var view:=size/zoom
	var visible_rect:=Rect2(camera,view)
	horizon.background(ink,camera,view,true,clampf(camera.x/game.stage.goal.x,0,1))
	ink.draw_rect(Rect2(Vector2.ZERO,view),Color("0c1a37a4"))
	if layers.surfaces:
		if show_lines:
			for pair in game.stage.balances:
				var a:=pair.left.rect.get_center()-camera
				var b:=pair.right.rect.get_center()-camera
				var top:=pair.top-camera.y
				var rope:=[a,Vector2(a.x,top),Vector2(b.x,top),b]
				ink.line_strip(rope,Color("422454"),7/zoom)
				ink.line_strip(rope,Ink.HONEY,3/zoom)
				for center in [rope[1],rope[2]]:
					ink.draw_circle(center,14/zoom,Ink.HONEY)
					ink.draw_circle(center,8/zoom,Ink.NAVY)
		landscape.draw(ink,camera,view,game)
	if layers.fields:objects.draw_fields(ink,camera,view,false)
	if layers.items:
		if game.sanctuary and game.sanctuary.run:
			game.sanctuary.inside=game.sanctuary.bounds.intersects(visible_rect)
			game.stars=7
		objects.draw_objects(ink,camera,view)
	if layers.enemies:actors.inhabitants(ink,camera,view)
	actors.guardian(ink,camera)
	if layers.fields:objects.draw_fields(ink,camera,view,true)
	ink.sprite(ink.art.sheet.atlas,ink.art.pose("idle"),game.stage.start-camera,84,Color.WHITE,true)
	if show_grid:
		var grid:=100 if zoom>0.3 else 500
		for y in range(floori(camera.y/grid),ceili(visible_rect.end.y/grid)+1):
			var py:=y*grid-camera.y
			ink.draw_line(Vector2(0,py),Vector2(view.x,py),Color("efefff40"),1/zoom)
		for x in range(floori(camera.x/grid),ceili(visible_rect.end.x/grid)+1):
			var px:=x*grid-camera.x
			ink.draw_line(Vector2(px,0),Vector2(px,view.y),Color("efefff40"),1/zoom)
			ink.txt(str(x*grid),Vector2(px,15/zoom),maxi(8,roundi(13/zoom)),Color.WHITE,false,roundi(3/zoom))
	for key in LevelDocument.GROUPS:
		if not layers[key]:continue
		for i in doc.level[key].size():
			var o:Dictionary=doc.level[key][i]
			var box:=_rect(key,o)
			if not visible_rect.intersects(box):continue
			box.position-=camera
			if show_lines:
				ink.draw_rect(box,Color(PALETTE[key],0.81),false,1.2/zoom)
				if o.has("link") or o.type=="beacon":
					var label:String=o.get("link","i")
					if o.type=="beacon":label="i"
					if key=="surfaces" and game.sanctuary and game.sanctuary.run and i in game.sanctuary.run.pads:
						label+=" "+str(int(o.value))
					if o.type=="shortcut":label+=" › "+Atlas.label(o.value)
					ink.txt(label,box.position+Vector2(9,-12)/zoom,maxi(10,roundi(15/zoom)),PALETTE[key],true,roundi(4/zoom))
			if o.has("to_x") and o.has("to_y"):
				ink.draw_dashed_line(Route.point(o)-camera,Vector2(o.to_x,o.to_y)-camera,Color("d9a1ff"),2/zoom,9/zoom)
	var selected:=doc.selected()
	if selected:
		var rect:=_rect(doc.section,selected)
		rect.position-=camera
		ink.draw_rect(rect.grow(3/zoom),Color("121f33"),false,5/zoom)
		ink.draw_rect(rect.grow(3/zoom),Color("fff37d"),false,2.5/zoom)
		var mate:=doc.partner()
		if mate>=0:
			var pan:Dictionary=doc.level.surfaces[mate]
			var other:=Route.box(pan)
			other.position-=camera
			ink.draw_rect(other.grow(2/zoom),Ink.HONEY,false,2/zoom)
			var line:=Vector2(0,pan.dy)
			ink.draw_dashed_line(other.get_center()-line,other.get_center()+line,Ink.HONEY,2/zoom,10/zoom)
		var pin:=Route.point(selected)-camera
		ink.draw_circle(pin,5/zoom,Color("fff37d"))
		if selected.get("dx",0) or selected.get("dy",0):
			var travel:=Vector2(selected.get("dx",0),selected.get("dy",0))
			if selected.get("type")=="slope":
				ink.draw_line(pin,pin+Vector2(rect.size.x,travel.y),Ink.HONEY,4/zoom,true)
			elif selected.get("type")=="wheel":
				ink.ellipse(rect.get_center(),absf(travel.x),absf(travel.y),Color(Ink.HONEY,0.19))
			else:
				var start:=rect.get_center() if selected.get("type") in ["cart","lift","recoil"] else rect.get_center()-travel
				ink.draw_dashed_line(start,rect.get_center()+travel,Color.WHITE,2/zoom,10/zoom)
	if insert_group:
		var cursor:=doc.snap_point(pointer)-camera
		ink.draw_circle(cursor,24/zoom,Color(PALETTE[insert_group],0.5))
		ink.draw_circle(cursor,6/zoom,Color.WHITE)
		ink.txt(insert_kind,cursor-Vector2(0,42/zoom),maxi(10,roundi(17/zoom)),Ink.MILK,true,roundi(4/zoom))
