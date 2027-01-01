class_name Interface
extends Ink

signal command(action: String)

const SKY_BLUE := Color("1fa9e8")
const CORAL := Color("ff6051")
const GOLD := Color("ffcc39")
const TEAL := Color("20cdaf")
const PAPER := Color("fffcf0")
const ICE := Color("d2eeff")
const MUTED := Color("b0cfe9")
const PLATE := Color("182e55ef")
const ORANGE := Color("ff842c")
const SURF := Color("203c68")
const SHADOW := Color(0.038,0.071,0.18,0.42)
const CELEBRATE := 0.62

var screen := "title"
var screen_time := 0.0
var quiet := 0.0
var safe := Rect2(0,0,1280,720)
var box := Rect2(0,0,1280,720)
var center := Vector2.ZERO
var hits := {}
var focus := ""
var default_focus := ""
var hover := ""
var holding := {}
var sliding := {}
var keyboard := false
var journal: Journal
var pad: Controls
var game: Tour
var field: Playfield
var routes: Array
var world := 0
var index := 0
var page := 0
var result := {}
var previous := {}
var survey:Cartography
var practice:Practice
var manual_page:=0
var new_costume := -1
var new_ribbon := -1
var notice := ""
var notice_for := 0.0
var iris:=Iris.new()
var switch_alpha := 0.0
var loading_name := ""
var paused_from := false
var costume_view := Animator.new()
var fitting:=0
var fitting_start:=0.0
var fitting_pose:=0
var fitting_angle:=0.0
var grabbing:={}
var fitting_at:Vector2:
	get:return center+Vector2(-355,56)
var guided := false
var preview_only := false
var expert := false
var scene:Frontispiece

func _init()->void:
	add_child(iris)

func setup(bank: ArtBank,storage: Journal,controls: Controls,levels: Array) -> void:
	art=bank
	journal=storage
	pad=controls
	routes=levels
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	resize()

func resize() -> void:
	box = get_viewport_rect()
	safe = box
	if OS.has_feature("mobile"):
		var real:=Vector2(DisplayServer.window_get_size())
		var usable:=Rect2(DisplayServer.get_display_safe_area())
		if usable.has_area() and real.x>0 and real.y>0:
			var ratio := box.size/real
			safe = box.intersection(Rect2(usable.position*ratio,usable.size*ratio))
	safe=safe.grow(-13)
	center=safe.get_center()
	pad.layout(safe,journal.prefs,game!=null)
	queue_redraw()

func show_screen(target: String) -> void:
	screen=target
	survey=Cartography.new(self) if target=="pause" and game else null
	if scene and not target in Frontispiece.SCREENS:
		scene.queue_free()
		scene=null
	screen_time=0.0
	quiet=0.0
	notice_for=0
	clear_gestures()
	focus=""
	default_focus=""
	hover=""
	hits.clear()
	page=0
	queue_redraw()

## A gesture lost to the system has no matching up event. Keep the last
## preview angle, release ownership and never activate the control below.
func cancel_gesture(id:int)->void:
	holding.erase(id)
	sliding.erase(id)
	grabbing.erase(id)

func clear_gestures()->void:
	holding.clear()
	sliding.clear()
	grabbing.clear()

func detail()->int:
	if field:return field.cadence.tier
	return 2 if journal.prefs.graphics>=Cadence.Preset.SPEED else 0

func tick(dt: float) -> void:
	clock+=dt
	if screen in Frontispiece.SCREENS:
		if holding or grabbing or pad.pressed or pad.stick:
			quiet=0.0
		else:
			quiet+=dt
			# Avoid an extra frame at 30 Hz (300 / 30 can sum to just below ten).
			if quiet>=Runner.LOOK_SECONDS-0.000001:quiet=Runner.LOOK_SECONDS
	if screen in Frontispiece.SCREENS and DisplayServer.get_name()!="headless":
		if not scene:
			scene=Frontispiece.new()
			add_child(scene)
		scene.update(self)
	screen_time+=dt
	notice_for=maxf(0,notice_for-dt)
	pad.layout(safe,journal.prefs,game!=null)
	queue_redraw()

func toast(text: String,seconds := 2.0) -> void:
	notice=text
	notice_for=seconds

func hit(point: Vector2) -> String:
	for name in hits:
		if hits[name].has_point(point):
			return name
	return ""

func finger(id: int,p: Vector2,down: bool,drag := false) -> bool:
	keyboard=false
	if down:quiet=0.0
	if down and not drag and screen=="victory" and screen_time<CELEBRATE+0.22:
		screen_time=CELEBRATE+0.23
		return true
	if screen=="collection" and page==0:
		if grabbing.has(id):
			if not down:grabbing.erase(id)
			else:
				fitting_angle=wrapf(fitting_angle+(p.x-float(grabbing[id]))*.017,-PI,PI)
				grabbing[id]=p.x
			return true
		if down and not drag and Rect2(fitting_at-Vector2(198,199),Vector2(396,325)).has_point(p):
			grabbing[id]=p.x
			return true
	if drag:
		if id == -1:
			hover=hit(p)
		if sliding.has(id):
			_send_slider(sliding[id],p.x)
			return true
		return holding.has(id)
	if down:
		var action:=hit(p)
		if not action and screen=="title":
			action="begin"
		if action:
			holding[id]=action
			if action.begins_with("volume_"):
				sliding[id]=action
				_send_slider(action,p.x)
			return true
	elif holding.has(id):
		var action: String=holding[id]
		holding.erase(id)
		if sliding.has(id):
			_send_slider(action,p.x)
			sliding.erase(id)
			command.emit("save_prefs")
		elif action==hit(p) or (action=="begin" and screen=="title"):
			command.emit(action)
		return true
	return false

func _send_slider(key: String,x: float) -> void:
	if not hits.has(key):
		return
	var r: Rect2=hits[key]
	var value:=roundi(clampf((x-r.position.x)/r.size.x,0,1)*100)
	command.emit("volume/%s/%d"%[key.trim_prefix("volume_"),value])

func navigate(key: String) -> void:
	if not key:
		return
	keyboard=true
	quiet=0.0
	if screen=="victory" and screen_time<CELEBRATE+0.22:
		screen_time=CELEBRATE+0.23
		return
	if key=="back" or key=="pause":
		command.emit("back")
		return
	if screen=="training":
		if key=="guide":
			command.emit("watch" if not practice.demo else "try")
			return
		if not practice.demo and not practice.passed:
			if key=="enter":command.emit("again")
			return
	if screen=="title":
		command.emit("begin")
		return
	if screen=="play":
		if key=="guide":
			command.emit("guide")
		return
	if not hits.has(focus):
		focus=default_focus if hits.has(default_focus) else (str(hits.keys()[0]) if hits else "")
	if key in ["jump","enter","use"] and focus:
		if not focus.begins_with("volume_"):
			command.emit(focus)
		return
	if key=="guide":
		if screen=="guide":command.emit("back")
		elif hits.has("guide"):command.emit("guide")
		return
	if key=="fire":
		command.emit("back")
		return
	if key not in Controls.DIR or not hits.has(focus):return
	var vector: Vector2={"left":Vector2.LEFT,"right":Vector2.RIGHT,"up":Vector2.UP,"down":Vector2.DOWN}[key]
	if focus.begins_with("volume_") and vector.x!=0:
		var field:=focus.trim_prefix("volume_")
		var value:=clampi(int(journal.prefs[field]+10*vector.x),0,100)
		command.emit("volume/%s/%d"%[field,value])
		command.emit("save_prefs")
		return
	# Rows snake back on themselves. Vertical movement keeps the same column
	# even as the islands drift and their relative distances change.
	if focus.begins_with("select/") or focus.begins_with("world/"):
		var prefix:=focus.get_slice("/",0)+"/"
		var id:=int(focus.get_slice("/",1))
		var pos:=id%10
		var col:=pos if pos<5 else 9-pos
		if (vector.y>0 and pos<5) or (vector.y<0 and pos>=5):
			focus=prefix+str(id-pos+9-pos)
			return
		if vector.x!=0 and col+int(vector.x) in range(5):
			focus=prefix+str(id+int(vector.x)*(1 if pos<5 else -1))
			return
		if screen=="levels":
			if vector.x!=0:
				focus="next_world" if vector.x>0 else "prev_world"
			elif vector.y>0 and hits.has("level"):
				focus="level"
			elif vector.y<0:
				focus=("home" if col>2 else ("mode" if col>0 else "back"))
			return
		if vector.y<0:focus="back"
		return
	var best:=INF
	var found:=focus
	for name in hits:
		var diff: Vector2=hits[name].get_center()-hits[focus].get_center()
		if diff.dot(vector)<12:continue
		var distance:=diff.length()+2.1*absf(diff.dot(vector.orthogonal()))
		if distance<best:
			best=distance
			found=name
	focus=found
	if focus.begins_with("suit/"):
		preview_outfit(focus.get_slice("/",1).to_int())

func preview_outfit(id:int)->void:
	if id!=fitting:
		fitting=id
		fitting_angle=0
		fitting_start=clock

func register(name: String,b: Rect2,main := false) -> bool:
	hits[name]=b
	if main:
		default_focus=name
		if focus=="":focus=name
	return holding.values().has(name)

func hot(name: String) -> bool:
	return (keyboard and focus==name) or (not keyboard and hover==name) or holding.values().has(name)

func button(name: String,p: Vector2,w: float,h: float,label: String,base := GOLD,symbol := "",main := false,font_size := 28) -> void:
	var r:=Rect2(p-Vector2(w,h)*0.5,Vector2(w,h))
	var down:=register(name,r.grow(3),main)
	var selected:=hot(name)
	var dark_words:=base in [GOLD,PAPER,TEAL,MINT]
	var fore := NAVY if dark_words else WHITE
	var col:=base.lightened(0.13) if selected else base
	var bottom:=base.darkened(0.29)
	var bevel:=5 if h<67 else 7
	var radius:=minf(h*0.48,24 if h<70 else 32)
	if not down:
		rounded(Rect2(r.position+Vector2(-2,bevel+3),r.size+Vector2(4,4)),SHADOW,radius+4)
	if selected and keyboard:
		rounded(r.grow(9),WHITE,radius+9)
	if down:r.position.y+=bevel
	else:
		rounded(Rect2(r.position+Vector2(-3,bevel-3),r.size+Vector2(6,6)),DARK,radius+3)
		rounded(Rect2(r.position+Vector2(0,bevel),r.size),bottom,radius)
	rounded(r.grow(3),DARK,radius+3)
	rounded(r,bottom.lerp(base,.37),radius)
	rounded(r.grow_individual(0,0,0,-4),col,radius-1,col.lightened(.47),3)
	var top:=r.grow_individual(-5,-4,-5,-h*.49)
	rounded(top,Color(1.0,1.0,1.0,.102),radius*.7)
	if h>=58:
		draw_line(r.position+Vector2(radius,7),r.position+Vector2(radius+w*.17,7),Color(1,1,1,.62),3.2,true)
		draw_arc(r.position+Vector2.ONE*radius,radius-7,3.54,4.61,12,Color(1,1,1,.43),3.6,true)
	var b:=r.get_center()
	var text_offset:=0.0
	if symbol:
		var size:=minf(h*0.42,33)
		var total:=text_width(label,font_size)+size*1.71
		var left:=b.x-minf(total*0.5,w*0.42)
		Glyph.draw(self,symbol,Vector2(left+size*0.72,b.y),size,fore if symbol not in Ink.TYPE else WHITE)
		text_offset=size*0.79
	var rim:=Color("ffffff77") if dark_words else col.darkened(.32)
	txt(label,b+Vector2(text_offset,.8),font_size,rim,true,0,NAVY,w-text_offset*2-18)
	txt(label,b+Vector2(text_offset,-2),font_size,fore,true,0,NAVY,w-text_offset*2-18)

func circle_button(name: String,at: Vector2,r: float,symbol: String,base := PLATE,main := false) -> void:
	var size:=Vector2.ONE*r*2
	var pressed:=register(name,Rect2(at-size*0.5,size).grow(4),main)
	var selected:=hot(name)
	var mid:=at+Vector2(0,3) if pressed else at
	draw_circle(at+Vector2(0,5),r+1,SHADOW,true,-1,true)
	draw_circle(at+Vector2(0,3),r+3,DARK,true,-1,true)
	draw_circle(mid,r+3,GOLD if selected else Color("ffffffef"),true,-1,true)
	draw_circle(mid,r,base.lightened(0.13) if selected else base,true,-1,true)
	draw_arc(mid,r-4,3.66,4.6,18,Color(1,1,1,.35),2.6,true)
	Glyph.draw(self,symbol,mid,r,WHITE if not base==GOLD else NAVY)

func badge(p: Vector2,symbol: String,s: String,w:=120.0,h:=48.0,base:=PLATE) -> void:
	pill(p,Vector2(w,h),base,h/2,Color("ffffff55"),2)
	icon(symbol,p+Vector2(-w*0.5+h*0.49,0),h*0.79)
	txt(s,p+Vector2(h*0.33,0),roundi(h*0.54),WHITE,true,0,DARK,w-h*1.08)

func card(p: Vector2,size: Vector2,color:=PLATE,r:=35) -> void:
	pill(p+Vector2(0,10),size+Vector2(9,7),SHADOW,r+7)
	pill(p,size+Vector2(8,8),DARK,r+4)
	pill(p,size,color,r,Color("87c2ed"),3)
	draw_line(p-Vector2(size.x*0.5-46,size.y*0.5-8),p-Vector2(size.x*0.5-94,size.y*0.5-8),Color("ffffff48"),3,true)

func header(title: String,kicker := "",back := "back") -> void:
	circle_button(back,Vector2(safe.position.x+54,safe.position.y+50),31,"back")
	var x:=center.x
	var y:=safe.position.y
	if kicker:
		txt(kicker.to_upper(),Vector2(x,y+21),17,GOLD,false,5,NAVY)
	txt(title,Vector2(x,y+(59 if kicker else 44)),44,WHITE,true,9,NAVY,safe.size.x-410)

func sky(world_specific := false) -> void:
	var source: Texture2D=art.image_for(world) if world_specific else art.textures.get("chart",art.textures.title)
	cover(source,box,WHITE,Vector2(0.5+0.29*sin(0.08*clock),0.50),1.035)
	draw_rect(box,Color(0.04,0.08,0.23,0.34 if world_specific else 0.14))
	draw_texture_rect(art.shade,box,false,Color(0.06,0.08,0.24,0.37))
	draw_texture_rect(art.edge,box,false,Color(0.06,0.08,0.24,0.49))
	motes()

func motes() -> void:
	for i in (12 if detail()==2 else 34):
		var p := Vector2(fposmod(831.5*i+clock*7,box.size.x),fposmod(147.9*i-clock*11,box.size.y))
		var k:=0.6+0.39*sin(i+clock*1.78)
		starlet(p,2+5*k,Color(1,1,1,k*0.8),i*0.9)

func pager(maximum: int,dy: float) -> void:
	var y := center.y+dy
	var stride:=minf(50,(safe.size.x-260)/maximum)
	var edge:=maximum*stride*0.5+43
	circle_button("prev_page",Vector2(center.x-edge,y),29,"left")
	circle_button("next_page",Vector2(center.x+edge,y),29,"right")
	for i in maximum:
		var p:=Vector2(center.x+(i-(maximum-1)*0.5)*stride,y)
		var item:="page/%d"%i
		register(item,Rect2(p-Vector2(stride*0.5,26),Vector2(stride,52)))
		if hot(item):draw_circle(p,17,WHITE,true,-1,true)
		draw_circle(p,11 if i==page else 7,GOLD if i==page else MUTED,true,-1,true)

func screen_top() -> void:
	if notice_for>0:
		var sz:=minf(safe.size.x-100,text_width(notice,22,false)+72)
		var at:=Vector2(center.x,center.y+307 if screen=="collection" else safe.end.y-62)
		pill(at,Vector2(sz,51),DARK,25,TEAL,2)
		txt(notice,at,22,WHITE,false,0,DARK,sz-36)
	if journal.failed:
		var pos:=Vector2(center.x,safe.position.y+99)
		pill(pos,Vector2(474,36),Color("a7213e"),19)
		txt("Échec de sauvegarde • Vérifie l’espace libre",pos,18)
