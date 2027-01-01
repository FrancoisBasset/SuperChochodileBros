class_name Album
extends RefCounted

## Each entry names a physical pickup in a specific revision of the level.
## A cache pays five at a time and uses a separate range. Lives, timers and
## scores always use the current run. Only victories can extend the album.
const CACHE:=2000
const BONUS:=5

static func bag(g:Tour)->Dictionary:
	var coins:=[]
	var shards:=[]
	for i in g.taken:
		match g.data.items[i].type:
			"coin":coins.append(int(i))
			"shard":shards.append(int(i))
	for panel in g.stage.all:
		if panel.kind=="cache" and panel.used and panel.link not in ["heart","shield"]:
			coins.append(CACHE+panel.id)
	return {"coins":coins,"shards":shards}

static func valid(entry:Variant)->bool:
	if not entry is Dictionary:return false
	for field in ["coins","shards"]:
		var ids:Variant=entry.get(field)
		var upper:=CACHE*(2 if field=="coins" else 1)
		if not ids is Array or ids.size()>upper:return false
		var seen:={}
		for i in ids:
			if not Journal._integer(i,upper-1) or seen.has(int(i)):return false
			seen[int(i)]=true
	return true

static func combine(history:Dictionary,result:Dictionary)->void:
	var archive:Dictionary=history.get("album",{}).duplicate()
	var entry:Dictionary=result.get("album",{})
	for field in ["coins","shards"]:
		history["best_"+field]=maxi(int(history.get("best_"+field,history[field])),int(result[field]))
		var found:={}
		for visits:Dictionary in [archive,entry]:
			for key in visits.get(field,[]):found[int(key)]=true
		var total:=0
		for i:int in found:total+=BONUS if i>=CACHE else 1
		archive[field]=found.keys()
		# v1 saves hold counts only. Keep the existing record until the
		# precise union of newly identified objects exceeds that floor.
		history[field]=maxi(total,maxi(int(history[field]),int(result[field])))
	history.album=archive

static func previous(g:Tour,book:Journal)->Dictionary:
	if g.blaze:return {}
	var record:=book.record(g.id)
	if g._version!=record.get("rev",""):return {}
	var album:Dictionary=record.get("album",{})
	var result:={}
	for field in ["coins","shards"]:
		for index in album.get(field,[]):result[int(index)]=true
	return result
