extends RefCounted
## A slot contains values only. Rebind jobs by kind and map position after
## regenerating terrain, completed facilities and navigation footprints.
const VERSION=12
const WORLD=["clock","selected","groups","paused","rate","form","run","reached","inside","focus","orbit","pitch","distance"]
const UNIT=["point","rotation","targets","route","running","goods","tool","auto_haul","elapsed","role","next_job","satiety","energy","speed","gait","breath","sprint","blend","waiting","squeezing","repath_delay","checkpoint","check_at","health"]
var prefix="user://briarwood_"
var labels=[]
var pending=""
var slot=0
var message=""

func values(obj,keys):
	var result={}
	for k in keys: result[k]=obj.get(k)
	return result

func apply_values(obj,dict,keys):
	for k in keys: obj.set(k,dict[k])

func ref(t):
	return [] if t==null else [t.kind,t.pos]

func resolve(w,key):
	if key.is_empty(): return null
	for t in w.targets:
		if t.kind==key[0] and t.pos==key[1]: return t
	return null

func capture(g):
	var w=g.work
	var data=values(g,WORLD)
	data.version=VERSION
	data.battle=g.raid.capture()
	data.gear=g.gear.capture()
	data.market=g.market.capture()
	data.trail=g.trail.capture()
	data.village=g.village.capture()
	data.careers=g.career.records
	data.label=g.life.stamp()+"    •    "
	data.label+="Raid in progress" if g.raid.active else "%d people    •    %d silver"%[g.members.size(),g.market.silver]
	data.style=g.styles[0]
	data.materials=values(w,["stock","spent"])
	data.pantry=values(g.life,["food","meals"])
	data.nodes=w.resources.map(func(t): return t.left)
	data.berries=g.life.patches.map(func(t): return values(t,["left","regrow"]))
	data.sites=w.sites.map(func(t): return values(t,["pos","recipe","turn","progress"]))
	data.units=[]
	for m in g.members:
		var unit=values(m,UNIT)
		unit.task=ref(m.current)
		unit.jobs=m.jobs.map(ref)
		data.units.append(unit)
	return data.duplicate(true)

func restore(g,data):
	var w=g.work
	apply_values(g,data,WORLD)
	apply_values(w,data.materials,["stock","spent"])
	w.rack.set_stock(w.stock)
	apply_values(g.life,data.pantry,["food","meals"])
	for i in w.resources.size():
		var t=w.resources[i]
		t.left=data.nodes[i]
		if t.kind==1: t.mesh.scale.y=0.23+0.77*t.left/6.0
		elif t.left==0:
			t.mesh.hide()
			t.trunk.hide()
			t.mesh.set_meta("felled",true)
	for i in g.life.patches.size():
		var p=g.life.patches[i]
		p.left=data.berries[i].left
		p.regrow=data.berries[i].regrow
		p.mesh.get_node("Fruit").visible=p.left>0
	for site in data.sites:
		var t=w.create_site(site.pos,site.recipe,site.turn)
		t.progress=site.progress
		t.mesh.phase(t.progress)
		if t.progress>=1: w.complete(t)
	if data.version>=8: g.market.restore(data.market)
	if data.version>=11:
		g.career.records=data.careers.duplicate(true)
		if data.version==11:
			for p in g.career.records: p.story=g.career.Stories.LOCKED
	else:
		for i in g.career.records.size():
			g.career.records[i].log.clear()
			g.career.log_event(i,"Began keeping records at Briarwood")
	for i in g.members.size():
		var m=g.members[i]
		var unit=data.units[i]
		apply_values(m,unit,UNIT)
		m.current=resolve(w,unit.task)
		for key in unit.jobs: m.jobs.append(resolve(w,key))
		m.refresh_gear()
		m.animate(0)
	if data.version>=7: g.gear.restore(data.gear)
	else: g.gear.setup(g,true)
	if data.version>=9: g.trail.restore(data.trail)
	if data.version>=10: g.village.restore(data.village)
	else: g.village.tick(0)
	if data.version>=6: g.raid.restore(data.battle)
	g.frame()

func path(i):
	return prefix+str(i+1)+".dat"

func write_slot(g,i):
	var tmp=path(i)+".tmp"
	var file=FileAccess.open(tmp,FileAccess.WRITE)
	if not file: return false
	var payload=var_to_bytes(capture(g))
	var hash=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(payload)
	file.store_buffer(hash.finish())
	file.store_buffer(payload)
	file.flush()
	var ok=file.get_error()==OK
	file.close()
	return ok and DirAccess.rename_absolute(tmp,path(i))==OK

func read_slot(i):
	if not FileAccess.file_exists(path(i)): return null
	var file=FileAccess.open(path(i),FileAccess.READ)
	if not file or file.get_length()<=32 or file.get_length()>4000000: return null
	var digest=file.get_buffer(32)
	var payload=file.get_buffer(file.get_length()-32)
	var hash=HashingContext.new()
	hash.start(HashingContext.HASH_SHA256)
	hash.update(payload)
	if hash.finish()!=digest: return null
	var data=bytes_to_var(payload)
	if not data is Dictionary or data.get("version") not in [5,6,7,8,9,10,11,VERSION]: return null
	if data.version>=10:
		if not data.has("village") or not preload("res://village.gd").valid(data.village): return null
	if data.version>=9:
		if not data.has("trail") or not data.trail is Dictionary or not data.trail.has_all(preload("res://expedition.gd").SAVE): return null
		var dims=Vector2i(144,132) if data.version==9 else preload("res://expedition.gd").SIZE
		if not data.trail.seen is PackedByteArray or data.trail.seen.size()!=dims.x*dims.y: return null
		if data.trail.battle not in [-1,0,1] or data.trail.legs not in [0,1,2]: return null
		if data.trail.charted.size()!=3 or data.trail.cleared.size()!=2 or data.trail.opened.size()!=3: return null
	if data.version>=8 and not data.has("market"): return null
	if data.version>=7 and not data.has("gear"): return null
	if data.version>=6 and not data.has("battle"): return null
	if not data.has_all(WORLD+["style","materials","pantry","nodes","berries","sites","units","label"]): return null
	var count=4
	if data.version>=8:
		if data.market.hires.size()>2: return null
		for id in data.market.hires:
			if (id not in [0,1] and not (id==2 and data.version>=10)) or data.market.hires.count(id)!=1: return null
			count+=1
	if data.version>=11:
		if not data.has("careers") or not preload("res://progression.gd").valid(data.careers,data.market.hires,data.version): return null
		for shot in data.battle.get("shots",[]):
			var owner=shot.get("owner",-1)
			if not owner is int or owner< -1 or owner>=count+3: return null
	if data.units.size()!=count or data.berries.size()!=4: return null
	if data.version>=7 and data.gear.kits.size()!=count: return null
	if data.version>=6 and data.battle.active and data.battle.states.size()!=count+3: return null
	for unit in data.units:
		if not unit.has_all(UNIT+["task","jobs"]) or unit.jobs.size()!=unit.targets.size(): return null
	return data

func inspect():
	pending=""
	message=""
	labels.clear()
	for i in 3:
		var data=read_slot(i)
		labels.append(data.label if data else ("Unreadable" if FileAccess.file_exists(path(i)) else "Empty"))

func action(g,op,i):
	if op=="back":
		pending=""
		return
	if op=="confirm":
		if not pending: return
		op=pending
		i=slot
		pending=""
	elif op=="read" or FileAccess.file_exists(path(i)):
		pending=op
		slot=i
		message=""
		return
	if op=="write":
		var ok=write_slot(g,i)
		inspect()
		message="Saved to slot %d"%(i+1) if ok else "Could not save. Check available disk space."
	elif op=="read":
		var data=read_slot(i)
		if data and data.nodes.size()==g.work.resources.size():
			g.get_parent().load_settlement(data,prefix)
		else: message="Unable to open this settlement."
