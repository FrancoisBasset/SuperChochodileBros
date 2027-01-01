extends SceneTree

## Pack the supplied poses as independent cells with space for mipmaps.
## Run with godot --headless -s scripts/sprites/pack.gd. The source folder
## is excluded from imports and from native builds. Numbers stay in reading
## order, except the detached projectile, which has its own final slot.
const SOURCE := "res://scripts/sprites/source/poses.png"
const TARGET := "res://assets/hero/chochodile.png"
const PROFILE := "res://assets/hero/animations.json"
const CELL := Vector2i(224,256)
const COLUMNS := 6
const CUTS := [
	[31,24,168,227], [286,29,161,221], [495,28,173,222], [751,25,174,224],
	[992,20,177,229], [1240,27,179,224], [33,321,169,200], [280,291,164,233],
	[505,283,170,226], [757,302,169,228], [993,324,179,198], [1235,343,169,179],
	[20,616,194,157], [274,579,178,207], [512,535,180,287], [771,539,174,281],
	[993,570,182,225], [28,846,186,222], [264,876,199,189], [514,825,175,235],
	[755,845,180,224], [1160,692,64,53]
]
# Crest of each pose, in source coordinates. Hats follow it when flipped.
const PINS := [
	[142,81], [343,85], [589,83], [858,81], [1117,76], [1311,75],
	[150,372], [364,343], [585,345], [848,353], [1104,373], [1360,383],
	[163,663], [390,638], [569,615], [822,607], [1108,627], [177,902],
	[305,935], [613,878], [846,895], [1192,718]
]
# Ropes and the projectile move independently of the hero. Cut along the
# silhouette, keeping the fingers and the far foot on either side of the pole.
const VINE := [502,554, 624,554, 624,609, 620,627, 641,630, 648,644, 647,674,
	664,671, 668,673, 671,678, 673,682, 672,688, 666,695, 658,702, 647,706, 647,722,
	653,725, 660,731, 668,733, 680,739, 684,746, 667,766, 649,776, 644,777, 644,815, 502,815]
const POLE := [766,558, 879,558, 879,617, 890,632, 894,637, 895,643, 894,646, 894,661,
	891,673, 891,681, 899,681, 903,683, 905,685, 904,688, 907,692, 906,696,
	903,701, 896,706, 891,710, 891,727, 899,729, 903,731, 905,734, 904,744,
	902,752, 898,760, 892,769, 884,779, 766,779]
const GLOVE := [914,651, 934,652, 932,689, 914,686, 914,675, 910,670, 909,666, 910,664,
	909,659, 910,657, 910,654, 911,651, 914,650]
const HEEL := [914,704, 954,704, 954,757, 914,757]
const FLAME := [1178,680, 1236,680, 1236,750, 1167,750, 1167,718, 1158,711, 1158,702, 1169,694]

func polygon(points:Array)->PackedVector2Array:
	var poly:=PackedVector2Array()
	for j in range(0,points.size(),2):
		poly.append(Vector2(points[j],points[j+1]))
	return poly

func crop_pose(page:Image,idx:int,box:Rect2i)->Image:
	var keep: Array[PackedVector2Array]=[]
	var flame:=polygon(FLAME)
	match idx:
		14:keep=[polygon(VINE)]
		15:keep=[polygon(POLE),polygon(GLOVE),polygon(HEEL)]
		21:keep=[flame]
	var part:=page.get_region(box)
	for y in part.get_height():
		for x in part.get_width():
			var pixel:=part.get_pixel(x,y)
			if pixel.a==0:continue
			var p:=Vector2(box.position)+Vector2(x+0.5,y+0.5)
			var coverage:=1.0
			if keep:
				coverage=0.0
				for sy in 3:
					for sx in 3:
						for shape in keep:
							if Geometry2D.is_point_in_polygon(p+Vector2(sx-1,sy-1)/3,shape):
								coverage+=1.0/9
								break
			if not coverage or (idx==16 and Geometry2D.is_point_in_polygon(p,flame)) or pixel.a8<14:
				pixel=Color.TRANSPARENT
			else:
				pixel.a=coverage*clampf((pixel.a8-13)/237.0,0,1)
			part.set_pixel(x,y,pixel)
	return part

func numbers(value:Variant)->Variant:
	if value is Dictionary:
		for k in value:value[k]=numbers(value[k])
	elif value is Array:
		for k in value.size():value[k]=numbers(value[k])
	elif value is float and is_equal_approx(value,roundf(value)):
		return int(value)
	return value

func _init()->void:
	var master:=Image.new()
	if master.load_png_from_buffer(FileAccess.get_file_as_bytes(SOURCE))!=OK or master.get_size()!=Vector2i(1448,1086):
		printerr("Expected ",SOURCE," (1448 × 1086)")
		quit(1)
		return
	var atlas:=Image.create(CELL.x*COLUMNS,CELL.y*ceili(CUTS.size()/float(COLUMNS)),false,Image.FORMAT_RGBA8)
	var regions:=[]
	var pins:=[]
	for i in CUTS.size():
		var v:Array=CUTS[i]
		var box:=Rect2i(v[0],v[1],v[2],v[3]).grow(3)
		var part:=crop_pose(master,i,box)
		var tight:=part.get_used_rect()
		var rect:=tight.grow(2)
		assert(tight.has_area() and rect.size.x<=CELL.x-12 and rect.size.y<=CELL.y-12,"Pose %d does not fit"%i)
		var to:=Vector2i(i%COLUMNS,i/COLUMNS)*CELL+(CELL-rect.size)/2
		atlas.blit_rect(part,tight,to+Vector2i(2,2))
		regions.append([to.x,to.y,rect.size.x,rect.size.y])
		var pin:=Vector2(PINS[i][0],PINS[i][1])-Vector2(box.position+rect.position)
		pin=pin/Vector2(rect.size)-Vector2(0.5,0)
		pins.append([snappedf(pin.x,0.001),snappedf(pin.y,0.001)])
	var config:Dictionary=JSON.parse_string(FileAccess.get_file_as_string(PROFILE))
	if atlas.save_png(TARGET)!=OK:
		printerr("Could not write ",TARGET," or ",PROFILE)
		quit(1)
		return
	var out:=FileAccess.open(PROFILE,FileAccess.WRITE)
	if not out:
		quit(1)
		return
	numbers(config)
	config.regions=regions
	config.anchors=pins
	# Keep each pose on one line to make subsequent adjustments reviewable.
	out.store_line("{")
	for i in config.size():
		var key:String=config.keys()[i]
		var comma:="" if i+1==config.size() else ","
		var value:=JSON.stringify(config[key],"",false)
		if key in ["regions","anchors","clips","adjust"]:
			var entries:=PackedStringArray()
			var list:bool=config[key] is Array
			for k in config[key]:
				entries.append(JSON.stringify(k) if list else JSON.stringify(k)+": "+JSON.stringify(config[key][k],"",false))
			value=("[\n    " if list else "{\n    ")+",\n    ".join(entries)+"\n  "+("]" if list else "}")
		out.store_line('  "%s": %s%s'%[key,value,comma])
	out.store_line("}")
	out.close()
	print("Packed ",regions.size()," tiles into ",atlas.get_size())
	quit()
