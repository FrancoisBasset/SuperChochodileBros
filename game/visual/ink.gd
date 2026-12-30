class_name Ink
extends Node2D

## Common canvas primitives. Coordinates are logical screen units, type is centered optically.
const NAVY := Color("172447")
const DARK := Color("111d3c")
const BLUE := Color("4073de")
const MINT := Color("58f3d9")
const HONEY := Color("ffcd3c")
const RED := Color("f55753")
const MILK := Color("fff9e8")
const WHITE := Color.WHITE
const SKY := Color("8edcff")
const INK := Color("182b4b")
const FADE := Color(0.045,0.10,0.23,0.85)
# Four-point glints are concave. Use a fixed fan around vertex 8 to avoid
# triangulation on every draw and precision loss far from the origin.
var _glint_indices := PackedInt32Array([
	8,0,1, 8,1,2, 8,2,3, 8,3,4, 8,4,5, 8,5,6, 8,6,7, 8,7,0
])
const TYPE := {
	"coin":0,"shard":1,"star":2,"heart":3,"fire":4,"key":5,"shield":6,"magnet":7,"haste":8,
	"life":9,"heal":3,"lock":20,"prize":21,"crown":22,"bag":23,"compass":24
}
var art: ArtBank
var clock := 0.0
var styles := {}

func rounded(rect: Rect2, color: Color, radius: float, border := Color.TRANSPARENT, thickness := 0) -> void:
	var r := mini(roundi(radius),floori(minf(rect.size.x,rect.size.y)*0.5))
	if r < 1:
		draw_rect(rect,color)
		return
	var key := hash([color,r,border,thickness])
	if not styles.has(key):
		if styles.size() > 380:
			styles.clear()
		var s := StyleBoxFlat.new()
		s.bg_color = color
		s.set_corner_radius_all(r)
		s.corner_detail = 9
		if thickness > 0:
			s.border_color = border
			s.set_border_width_all(thickness)
		styles[key]=s
	draw_style_box(styles[key],rect)

func pill(c: Vector2, size: Vector2, color: Color, r := 22.0, border := Color.TRANSPARENT, edge_width := 0) -> void:
	rounded(Rect2(c-size*0.5,size),color,r,border,edge_width)

func text_width(s: String, points: int, bold := true) -> float:
	return (art.large if bold else art.small).get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,points).x

func txt(s: String, p: Vector2, pts: int, color := WHITE, bold := true, outline := 0, border := NAVY, limit := 0.0, align := 0) -> void:
	var f := art.large if bold else art.small
	var w := f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
	if limit and w>limit:
		pts = maxi(9,floori(pts*limit/w))
		w = f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,pts).x
	var pos := (p+Vector2(-w*(0.5-align*0.5),roundf(pts*(0.345 if bold else 0.35)))).round()
	if outline>0:
		draw_string_outline(f,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,pts,outline,border)
	draw_string(f,pos,s,HORIZONTAL_ALIGNMENT_LEFT,-1,pts,color)

func para(s: String, center: Vector2, width: float, size := 22, color := WHITE, line := 1.28) -> void:
	var rows := PackedStringArray()
	var buffer := ""
	for word in s.split(" "):
		var candidate := (buffer+" "+word).strip_edges()
		if text_width(candidate,size,false)>width:
			if buffer:
				rows.append(buffer)
			buffer = word
		else:
			buffer = candidate
	if buffer!="":
		rows.append(buffer)
	for i in rows.size():
		txt(rows[i],center + Vector2(0,(i-(rows.size()-1)*0.5)*line*size),size,color,false,0,NAVY,width)

func paint(key: String, frame: int, rect: Rect2, color := WHITE) -> void:
	if not art.textures.has(key):
		return
	draw_texture_rect_region(art.textures[key],rect,art.region_rect(key,frame),color)

func sprite(key: String, frame: int, center: Vector2, size: float, color := WHITE, bottom := false, angle := 0.0, scale_xy := Vector2.ONE) -> void:
	if not art.textures.has(key):
		return
	var src := art.region_rect(key,frame)
	var dims := src.size * (size/maxf(src.size.x,src.size.y))
	var offset := Vector2(-dims.x*0.5,-dims.y if bottom else -dims.y*0.5)
	if angle or scale_xy != Vector2.ONE:
		draw_set_transform(center, angle, scale_xy)
		draw_texture_rect_region(art.textures[key],Rect2(offset,dims),src,color)
		draw_set_transform_matrix(Transform2D.IDENTITY)
	else:
		draw_texture_rect_region(art.textures[key],Rect2(center+offset,dims),src,color)

func icon(key: String, center: Vector2, size := 36.0, color := WHITE, angle := 0.0) -> void:
	sprite("treasures",TYPE[key],center,size,color,false,angle)

func glow(p: Vector2, radius: float, color: Color, stretch := 1.0) -> void:
	var d := Vector2(radius,radius*stretch)
	draw_texture_rect(art.halo,Rect2(p-d,d*2),false,color)

func ellipse(p: Vector2, rx: float, ry: float, color: Color, tilt := 0.0) -> void:
	if rx<=0.0 or ry<=0.0 or color.a<=0.0:return
	draw_set_transform(p,tilt,Vector2(1,ry/rx))
	draw_circle(Vector2.ZERO,rx,color,true,-1,true)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func shadow(p: Vector2, radius: float, opacity := 0.48) -> void:
	glow(p,radius,Color(0.044,0.022,0.12,opacity),0.22)

func starlet(p: Vector2, size: float, color := WHITE, angle := 0.0) -> void:
	if size<0.7 or color.a<0.01:return
	var a:=Vector2.from_angle(angle)*size
	var b:=Vector2(-a.y,a.x)
	var c:=(a+b)*0.19091883
	var d:=(b-a)*0.19091883
	var points:=PackedVector2Array([p+a,p+c,p+b,p+d,p-a,p-c,p-b,p-d,p])
	RenderingServer.canvas_item_add_triangle_array(get_canvas_item(),_glint_indices,points,PackedColorArray([color]))

func stars(center: Vector2, mask: int, size: float, curved := false) -> void:
	for i in 3:
		var hot := bool(mask & (1<<i))
		var p := center + Vector2((i-1)*size*1.12,-size*0.20 if curved and i==1 else 0)
		if hot and curved:
			glow(p,size,Color("ffb01a5a"))
		icon("star",p,size,WHITE if hot else Color(0.28,0.36,0.56,0.75),(i-1)*0.17 if curved else 0.0)

func cover(texture: Texture2D, box: Rect2, tint := WHITE, bias := Vector2(0.5,0.5), extra := 1.0) -> void:
	var size := texture.get_size()
	var factor := maxf(box.size.x/size.x,box.size.y/size.y)*extra
	var part := box.size/factor
	draw_texture_rect_region(texture,box,Rect2((size-part)*bias,part),tint)

func line_strip(points: Array, color: Color, thickness := 3.0) -> void:
	draw_polyline(PackedVector2Array(points),color,thickness,true)

func triangle(a: Vector2,b: Vector2,c: Vector2,color: Color) -> void:
	if absf((b-a).cross(c-a))<0.25:return
	draw_colored_polygon(PackedVector2Array([a,b,c]),color)
