class_name Iris
extends Ink

## The cut closes on the selected island and opens around the new spawn.
## No scene snapshots or extra viewport are needed. Draw just the loader
## if the level is still streaming when the aperture closes.
const SURFACE:=preload("res://game/ui/iris.gdshader")
var panel:=ColorRect.new()
var coat:=ShaderMaterial.new()
var focus:=Vector2.ZERO
var extent:=Vector2.ZERO
var radius:=0.0
var phase:=0.0
var trim:=Color.WHITE
var caption:=""
var cheap:=false
var actor:=Animator.new()
var suit:=0

func _init()->void:
	panel.show_behind_parent=true
	panel.mouse_filter=Control.MOUSE_FILTER_IGNORE
	add_child(panel)
	coat.shader=SURFACE
	panel.material=coat
	hide()

func advance(c:Interface)->void:
	visible=c.switch_alpha>0
	if not visible:return
	var w:=c.world
	art=c.art
	suit=c.journal.costume
	clock=c.clock
	extent=c.box.size
	cheap=c.detail()==2
	trim=Color("ff7043") if c.expert else Color(Atlas.COLORS[w][5])
	var pivot:=c.center
	if c.loading_name:
		match c.screen:
			"levels":pivot=Frontispiece.route(c)[c.index%10]-Vector2(0,40)
			"victory","lost":pivot+=Vector2(-296,-46)
			"intro":pivot+=Vector2(-185,-104)
			"menu":pivot=c.safe.position+extent*Vector2(.74,.49)
	else:
		if c.game and c.field:pivot=c.game.hero.center()-c.field.camera.offset
	focus=pivot.clamp(Vector2.ZERO,extent)
	var t:=c.switch_alpha
	var far:=Vector2(maxf(focus.x,extent.x-focus.x),maxf(focus.y,extent.y-focus.y)).length()
	radius=lerpf(far*1.15+8.0,-96.,smoothstep(0,1,t))
	phase=.39*t if c.loading_name else .39*(2.-t)
	caption=c.loading_name if t>=1 else ""
	if radius<0:
		# Merge the pivot with the centre while the opening disappears.
		focus=focus.lerp(extent*.5,smoothstep(0.,74.,-radius))
	panel.size=extent
	coat.set_shader_parameter("pivot",focus)
	coat.set_shader_parameter("angle",phase)
	coat.set_shader_parameter("extent",extent)
	coat.set_shader_parameter("radius",radius)
	coat.set_shader_parameter("trim",trim)
	coat.set_shader_parameter("wash",Color(Atlas.COLORS[w][6]).lerp(BLUE,.58))
	coat.set_shader_parameter("cheap",cheap)
	queue_redraw()

func _draw()->void:
	if not cheap and radius>18.:
		var amount:=smoothstep(18,86,radius)
		for j in 12:
			var a:=TAU*j/12.
			var size:=(.973+.054*cos(a*6.)+.033*cos(a*3.-.6))*radius
			var p:=focus+Vector2.from_angle(a-phase)*(size+8)
			glow(p,35,Color(trim,.64*amount))
			starlet(p,(16 if j%2==0 else 8)*amount,MILK,1.9*phase)
	if not caption:return
	glow(focus-Vector2(0,75),190,Color(trim,.34))
	shadow(focus-Vector2(0,9),76)
	actor.state="run"
	actor.paint(self,focus-Vector2(0,11),int(clock*60),suit,1.0,1.43)
	txt(caption,focus+Vector2(0,58),36,MILK,true,6,NAVY,extent.x-90)
	var amount:=maxf(.04,art.progress())
	var at:=focus+Vector2(0,113)
	pill(at,Vector2(370,19),DARK,11,MILK,2)
	pill(at+Vector2((amount-1)*180,0),Vector2(360*amount,10),trim,5)
	starlet(at+Vector2(360*amount-180,0),15,MILK,clock*2.7)
