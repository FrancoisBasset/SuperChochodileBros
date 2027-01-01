extends SceneTree
# Developer tool. Report tight, padded source rectangles for the animation player.
func _init() -> void:
	var all := {"powers":[], "portraits":[]}
	for i in 6:
		all.powers.append([i%3*256,i/3*256,256,256])
	for row in 2:
		for i in Atlas.COSTUMES.size():
			all.portraits.append([192*i,192*row,192,192])
	for entry in [
		["art/costumes",3,2],
		["art/treasures",5,5,[0,259,505,747,970,1254]],
		["art/fauna_0",3,5,[0,320,644,962,1264,1619]],
		["art/fauna_1",3,5,[0,313,632,964,1262,1619]],
		["art/garden_0",3,5,[0,314,610,916,1219,1536]],
		["art/garden_1",3,5,[0,323,648,966,1285,1619]],
		["art/guardians_a",3,2,[0,510,1024]],
		["art/guardians_b",3,2,[0,482,1024]],
		["art/platforms",2,5,[0,277,503,744,968,1254]],
		["art/cliffs",2,5,[0,284,500,738,970,1254]],
		["art/mechanisms",4,4],
		["art/dangers",4,5,[0,273,550,817,1086,1402]],
		["art/islands",2,5,[0,313,603,900,1203,1536]]
	]:
		var path := "res://assets/%s.png" % entry[0]
		if not FileAccess.file_exists(path):
			continue
		var img := Image.new()
		var read_error := img.load_png_from_buffer(FileAccess.get_file_as_bytes(path))
		assert(read_error == OK)
		var frames := []
		for row in entry[2]:
			var y0 := roundi(row*img.get_height()/float(entry[2]))
			var y1 := roundi((row+1)*img.get_height()/float(entry[2]))
			if entry.size()>3:
				y0=entry[3][row]
				y1=entry[3][row+1]
			var xs := PackedInt32Array()
			for col in entry[1]+1:
				var x := roundi(col*img.get_width()/float(entry[1]))
				var best := x
				var cost := INF
				if col>0 and col<entry[1]:
					for i in range(x-48,x+49):
						var sum := absf(x-i)*0.20
						for j in range(y0,y1,2):
							sum += 14*img.get_pixel(i,j).a
						if sum<cost:
							cost=sum
							best=i
				xs.append(best)
			for col in entry[1]:
				var bounds := Rect2i(xs[col],y0,xs[col+1]-xs[col],y1-y0)
				var top := 10000
				var bottom := -1
				var left := 10000
				var right := -1
				for y in range(y0,y1):
					for x in range(xs[col],xs[col+1]):
						if img.get_pixel(x,y).a>0.42:
							left = mini(left,x)
							right = maxi(right,x)
							top = mini(top,y)
							bottom = maxi(bottom,y)
				var r := Rect2i(left,top,right-left+1,bottom-top+1).grow(2).intersection(bounds)
				frames.append([r.position.x,r.position.y,r.size.x,r.size.y])
		all[entry[0].get_file()] = frames
		print(entry[0]," ",img.get_size()," ",frames)
	# The hand-painted islands interleave a few pixels of adjacent silhouettes.
	# Inset each edge independently to keep neighboring rooftops outside the UVs.
	var rows := [[2,301],[3,310],[315,596],[313,596],[617,907],[608,895],[910,1201],[911,1203],[1207,1525],[1205,1530]]
	for i in rows.size():
		var tile:Array=all.islands[i]
		tile[1]=rows[i][0]
		tile[3]=rows[i][1]-tile[1]
	var f := FileAccess.open("res://assets/art/regions.json",FileAccess.WRITE)
	f.store_string(JSON.stringify(all)+"\n")
	f.close()
	quit()
