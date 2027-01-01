extends RefCounted
## A slot contains values only. Rebind jobs by kind and map position after
## regenerating terrain, completed facilities and navigation footprints.
const VERSION=27
const Fealty=preload("res://fealty.gd")
const Service=preload("res://service.gd")
const Skirmish=preload("res://skirmish.gd")
const Production=preload("res://production.gd")
const MATERIALS=["stock","spent","refined","goals","renewed"]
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
	data.founders=g.founders
	data.hero=g.TITLES[0]
	data.battle=g.raid.capture()
	data.military=g.military.capture()
	data.service=g.service.capture()
	data.fealty=values(g.fealty,Fealty.SAVE)
	data.gear=g.gear.capture()
	data.market=g.market.capture()
	data.trail=g.trail.capture()
	data.village=g.village.capture()
	data.careers=g.career.records
	data.production=values(g.production,Production.SAVE)
	data.label=g.life.stamp()+"    •    "
	if g.village.river.away: data.label+="Alderwick    •    %d silver"%g.market.silver
	elif g.fealty.serving: data.label+="Levy   •   "+g.fealty.summons()
	elif g.field.siege: data.label+=g.field.siege.title()
	elif g.raid.active: data.label+="Briar Meadow" if g.field.active else "Raid in progress"
	elif g.members.size()==1: data.label+="Solo    •    %d silver"%g.market.silver
	else: data.label+="%d people    •    %d silver"%[g.members.size(),g.market.silver]
	data.style=g.styles[0]
	data.materials=values(w,MATERIALS)
	data.pantry=values(g.life,["food","meals"])
	data.nodes=w.resources.map(func(t): return t.left)
	data.regrowth=w.resources.map(func(t): return t.regrow)
	data.berries=g.life.patches.map(func(t): return values(t,["left","regrow"]))
	data.sites=w.sites.map(func(t): return values(t,["pos","recipe","turn","progress","tier","crop","due","harvest_size"]))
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
	if data.version>=25: g.TITLES[0]=data.hero
	g.seasons.update()
	apply_values(w,data.materials,MATERIALS if data.version>=13 else ["stock","spent"])
	w.rack.set_stock(w.stock)
	apply_values(g.life,data.pantry,["food","meals"])
	for i in w.resources.size():
		var t=w.resources[i]
		t.left=data.nodes[i]
		if data.version>=13: t.regrow=data.regrowth[i]
		w.update_node(t)
	for i in g.life.patches.size():
		var p=g.life.patches[i]
		p.left=data.berries[i].left
		p.regrow=data.berries[i].regrow
		p.mesh.get_node("Fruit").visible=p.left>0
	if data.version>=14: apply_values(g.production,data.production,Production.SAVE)
	for site in data.sites:
		var t=w.create_site(site.pos,site.recipe,site.turn)
		if data.version>=14: apply_values(t,site,["crop","due"])
		if data.version>=15: t.harvest_size=site.harvest_size
		elif t.crop>=0: t.harvest_size=[4,3][t.crop]
		t.progress=site.progress
		t.done=t.progress>=1.0
		t.tier=site.tier if data.version>=13 else int(t.done)
		w.apply_tier(t)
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
	if data.version>=10: g.village.restore(data.village,data.version)
	else: g.village.tick(0)
	if data.version>=19: g.military.restore(data.military)
	if data.version>=22: apply_values(g.fealty,data.fealty,Fealty.SAVE)
	if data.version>=20: apply_values(g.service,data.service.duplicate(true),Service.SAVE)
	if data.version>=6:
		g.raid.restore(data.battle,data.military if data.version>=19 else null,
			data.service if data.version>=20 else null)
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
	if not data is Dictionary or data.get("version") not in [5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24,25,26,VERSION]: return null
	if data.version>=25 and not preload("res://title.gd").valid_name(data.get("hero")): return null
	if data.version>=17 and not preload("res://companions.gd").valid(data.get("battle")): return null
	if data.version>=10:
		if not data.has("village") or not preload("res://village.gd").valid(data.village,data.version): return null
	if data.version>=9:
		if not data.has("trail") or not data.trail is Dictionary or not data.trail.has_all(preload("res://expedition.gd").SAVE): return null
		var dims=Vector2i(144,132) if data.version==9 else preload("res://expedition.gd").SIZE
		if not data.trail.seen is PackedByteArray or data.trail.seen.size()!=dims.x*dims.y: return null
		if data.trail.battle not in [-1,0,1] or data.trail.legs not in [0,1,2]: return null
		if data.trail.charted.size()!=3 or data.trail.cleared.size()!=2 or data.trail.opened.size()!=3: return null
	if data.version>=6 and not data.get("battle") is Dictionary: return null
	if data.version>=23 and not data.battle.get("siege_report","") is String: return null
	if data.version>=18:
		if not Skirmish.valid(data.battle,data.trail.battle): return null
		if data.battle.skirmish.phase==Skirmish.OFFER and not data.get("paused",false): return null
	elif data.version>=6 and data.battle.has("skirmish"): return null
	if data.version>=8 and not data.has("market"): return null
	if data.version>=15 and not preload("res://market.gd").valid(data.market): return null
	if data.version>=7 and not data.has("gear"): return null
	if not data.has_all(WORLD+["style","materials","pantry","nodes","berries","sites","units","label"]): return null
	if data.version>=14 and not Production.valid(data.get("production")): return null
	if data.version>=13 and not valid_camp(data): return null
	var founders=4
	if data.version>=24:
		if not data.get("founders") is int or data.founders not in [1,4]: return null
		if not data.trail.get("passage") is bool: return null
		if data.trail.passage and (data.trail.escorting or data.trail.battle!=-1): return null
		founders=data.founders
	elif data.has("founders"): return null
	var count=founders
	if data.version>=8:
		if not data.market.hires is Array or data.market.hires.size()>6-founders: return null
		for id in data.market.hires:
			if (id not in [0,1] and not (id==2 and data.version>=10)) or data.market.hires.count(id)!=1: return null
			count+=1
	if data.version>=11:
		if not data.has("careers") or not preload("res://progression.gd").valid(data.careers,data.market.hires,data.version,founders): return null
	if data.units.size()!=count or data.berries.size()!=4: return null
	if data.version>=26 and data.village.river.away:
		if data.battle.active or data.trail.escorting or data.village.lane.trading: return null
		for unit in data.units:
			if not unit.get("point") is Vector2 or not unit.point.is_finite(): return null
			if not preload("res://village.gd").in_town(unit.point): return null
			if typeof(unit.get("health")) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(unit.health) or unit.health<=0: return null
			if not unit.get("targets") is Array or not unit.get("task") is Array: return null
			if unit.role or unit.targets or unit.task: return null
	if data.version>=7 and data.gear.kits.size()!=count: return null
	var service_role=Service.NONE
	if data.version>=20:
		if not Service.valid(data.get("service"),data.battle,data.trail,count): return null
		service_role=data.service.role
		if not data.selected is Array: return null
		for member in data.selected:
			if not member is int or member<0 or member>=count: return null
		count+=data.service.actors.size()
	if data.version>=19:
		var today=preload("res://market.gd").day_at(data.clock)
		var field=data.battle.active and not data.battle.duel and service_role!=Service.SOLDIER
		if not preload("res://military.gd").valid(data.get("military"),data.careers,today,field): return null
		if service_role==Service.CAPTAIN and data.service.trust<Service.COMMAND_TRUST and not data.military.actors: return null
		count+=data.military.actors.size()
	if data.version>=22 and not Fealty.valid(data): return null
	var large=data.version>=6 and data.battle.has("field")
	if large:
		if data.version<21 or not preload("res://field_save.gd").valid(data,count): return null
	if data.version>=6 and data.battle.active:
		var battle=data.battle
		var foes=3
		if data.version>=16:
			if not battle.get("duel") is bool or not valid_player(battle.get("player")): return null
			if battle.duel:
				if data.trail.battle>=0: return null
				foes=1
		elif battle.has("duel") or battle.has("player"): return null
		# Meadow troops on both sides use field.troops instead of
		# battle.enemies. Aid still ends at the paid muster.
		if large: foes=0
		elif data.version>=18:
			var group=Skirmish.WARBAND if service_role else battle.skirmish.group
			foes=Skirmish.lineup(group,battle.enemy_bow,battle.duel,data.trail.battle).size()
		var total=2*battle.field.size_side if large else count+foes
		if battle.states.size()!=total or battle.enemies.size()!=foes: return null
		if data.version>=18:
			for index in battle.states.size():
				var f=battle.states[index]
				if data.version>=19 and f.get("aid",-1)!=-1:
					if index>=data.units.size() or not f.aid is int or f.aid>=count: return null
				for key in ["target","lock","victim","aid"]:
					if not f.get(key) is int or f[key]< -1 or f[key]>=total: return null
		for shot in battle.get("shots",[]):
			if not shot is Dictionary: return null
			var owner=shot.get("owner",-1)
			if not owner is int or owner< -1 or owner>=total: return null
			if not shot.get("target") is int or shot.target< -1 or shot.target>=total: return null
	for unit in data.units:
		if not unit.has_all(UNIT+["task","jobs"]) or unit.jobs.size()!=unit.targets.size(): return null
	return data

func valid_player(p):
	if not p is Dictionary or not p.has_all(preload("res://personal.gd").SAVE): return false
	for k in ["stamina","regen_wait","dash_time"]:
		if not p[k] is float or not is_finite(p[k]) or p[k]<0: return false
	if p.stamina>100 or p.regen_wait>0.55 or p.dash_time>preload("res://personal.gd").DASH_TIME: return false
	for k in ["aim","dash"]:
		if not p[k] is Vector2 or not p[k].is_finite() or p[k].length()>1.001: return false
	return p.heavy is bool and p.bash is bool

func valid_camp(data):
	if not data.materials is Dictionary or not data.materials.has_all(MATERIALS): return false
	for key in MATERIALS:
		var amounts=data.materials[key]
		if not amounts is Array or amounts.size()!=2: return false
		for n in amounts:
			if not n is int or n<0 or (key=="goals" and n>99): return false
	if not data.get("regrowth") is Array or not data.nodes is Array or data.regrowth.size()!=data.nodes.size(): return false
	for i in data.nodes.size():
		var left=data.nodes[i]
		var due=data.regrowth[i]
		if not left is int or left<0 or left>8: return false
		if not due is float or not is_finite(due) or due<0 or (left==0)!=(due>0): return false
	if not data.sites is Array: return false
	var positions={}
	var stall=false
	for site in data.sites:
		if not site is Dictionary or not site.has_all(["pos","recipe","turn","progress","tier"]): return false
		if not site.pos is Vector2 or not site.pos.is_finite() or site.pos in positions: return false
		positions[site.pos]=site
		if not site.recipe is int or site.recipe<0 or site.recipe>=preload("res://labour.gd").RECIPES.size(): return false
		if not site.tier is int or site.tier<0 or site.tier>3: return false
		if data.version<14 and site.recipe>=Production.FARM: return false
		if data.version>=14:
			if not site.get("crop") is int or site.crop not in [-1,0,1]: return false
			if data.version>=15:
				if not site.get("harvest_size") is int: return false
				if site.harvest_size not in [[0],[4,6],[3,5]][site.crop+1]: return false
			if not site.get("due") is float or not is_finite(site.due) or site.due<0: return false
			if site.crop>=0 and (site.recipe!=Production.FARM or site.due==0): return false
			if site.due>0 and (site.tier==0 or (site.crop<0 and site.recipe!=Production.LODGE)): return false
		if site.recipe==4:
			if stall: return false
			stall=true
		if not site.turn is int or site.turn<0 or site.turn>3: return false
		if not site.progress is float or not is_finite(site.progress) or site.progress<0 or site.progress>1: return false
		if (site.tier==0 and site.progress==1) or (site.tier==3 and site.progress<1): return false
	if not data.units is Array: return false
	for unit in data.units:
		if not unit is Dictionary or not unit.get("role") is int or unit.role<0 or unit.role>=preload("res://settlement.gd").ROLES.size(): return false
		if unit.role==Production.PRODUCER and data.version<14: return false
		if not unit.get("jobs") is Array: return false
		for ref_key in unit.jobs+[unit.get("task")]:
			if not ref_key is Array: return false
			if ref_key.is_empty(): continue
			if ref_key.size()!=2 or not ref_key[0] is int or not ref_key[1] is Vector2: return false
			if ref_key[0]<Production.FIRST: continue
			var row=ref_key[0]-Production.FIRST
			if data.version<14 or row>=Production.JOBS.size(): return false
			var recipe=Production.JOBS[row].site
			if recipe==Production.FIRE:
				if ref_key[1]!=preload("res://settlement.gd").HEARTH_POS: return false
			else:
				var site=positions.get(ref_key[1])
				if not site or not site.tier or site.recipe!=recipe: return false
				if site.crop>=0 and site.crop!=row: return false
	return true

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
