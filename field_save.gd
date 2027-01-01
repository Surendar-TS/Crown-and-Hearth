extends RefCounted
## Derive roster boundaries from the paid muster, never from saved offsets.
const Siege=preload("res://siege.gd")

static func counts(total,levy=0):
	var fifth=floori(total/5.0)
	var west=levy if levy else floori((total-2*fifth)/2.0)
	return [west,total-2*fifth-west,fifth,fifth]

static func number(n):
	return typeof(n) in [TYPE_FLOAT,TYPE_INT] and is_finite(n)

static func position(p):
	return p is Vector2 and p.is_finite() and absf(p.x)<=3150 and absf(p.y)<=3150

static func valid(data,count):
	var battle=data.battle
	if not battle.active or battle.duel or battle.skirmish.phase!=0 or data.service.role: return false
	if data.trail.battle>=0 or data.trail.escorting: return false
	var field=battle.field
	if not field is Dictionary or not field.get("size_side") is int or field.size_side not in [20,50,100,250,500]: return false
	if not field.get("general") is int or field.general<0 or field.general>=count: return false
	if field.general==0 and (data.units.size()!=1 or field.get("delegated")): return false
	if field.general>=data.units.size():
		var paid=data.military.soldiers.filter(func(s):return s.unit>=0 and s.paid==data.military.day)
		if not paid[field.general-data.units.size()].veteran: return false
	if not field.get("delegated") is bool or not field.get("selected") is int or field.selected not in [0,1,2,3]: return false
	if not field.get("ticks") is int or field.ticks<0: return false
	for key in ["elapsed","fraction","rally_at"]:
		if not number(field.get(key)) or field[key]<0: return false
	if field.elapsed>120 or field.fraction>=0.05: return false
	if data.military.day!=preload("res://market.gd").day_at(data.clock): return false
	for unit in data.units+data.military.actors:
		if not position(unit.get("point")): return false
	if not field.get("home") is Array or field.home.size()!=data.units.size(): return false
	for p in field.home:
		if not position(p) or absf(p.x)>1900 or absf(p.y)>1900: return false
	var cam=field.get("camera")
	if not cam is Dictionary or cam.size()!=4 or not cam.get("focus") is Vector2 or not cam.focus.is_finite(): return false
	for k in ["pitch","distance","orbit"]:
		if not number(cam.get(k)): return false
	if not field.get("troops") is Array or field.troops.size()!=2*field.size_side-count: return false
	for m in field.troops:
		if not m is Dictionary or not position(m.get("point")): return false
		for k in ["health","angle","gait","speed"]:
			if not number(m.get(k)): return false
		if m.health<0 or m.health>100: return false
	if not field.get("lines") is Array or field.lines.size()!=8: return false
	if not field.get("arrival") is Array or field.arrival.size()!=2: return false
	for at in field.arrival:
		if not number(at): return false
		if field.has("siege") and at==Siege.RELIEF: continue
		if at!=-1 and (at<4 or at>field.elapsed+4): return false
	if not field.get("tally") is Array or field.tally.size()!=2: return false
	for value in field.tally:
		if not value is int or value<0 or value>field.size_side: return false
	var serving=data.version>=22 and data.fealty.serving
	var levy=preload("res://fealty.gd").MUSTERS[field.size_side] if serving else 0
	var sizes=counts(field.size_side-count,levy)+counts(field.size_side)
	var start=count
	for id in 8:
		var line=field.lines[id]
		if not line is Dictionary or line.get("start")!=start or line.get("count")!=sizes[id]: return false
		for key in ["anchor","center","goal"]:
			if not position(line.get(key)): return false
		for key in ["start","count","phase","alive","morale","intent","order"]:
			if not line.get(key) is int: return false
		if line.phase not in [0,1,2,3,4] or line.alive<0 or line.alive>line.count or not number(line.get("spirit")): return false
		if line.order<0 or line.order>8 or line.intent<0 or line.intent>8 or line.morale<0 or line.morale>100: return false
		if line.phase==0 and (id%4!=3 or line.alive): return false
		if line.phase==3 and line.alive: return false
		if line.phase in [2,4] and not line.alive: return false
		if id%4==3 and line.phase!=0 and field.arrival[int(id>=4)]<0: return false
		if line.phase!=1:
			for j in line.count:
				if field.troops[start-count+j].health!=0: return false
		start+=sizes[id]
	if field.has("siege") and not Siege.valid(data): return false
	for i in battle.states.size():
		var f=battle.states[i]
		if not f.has_all(["wind","follow","cool","hit","victim","guard","ammo","ranged","target"]): return false
		for key in ["wind","follow","cool","hit","tending","replan"]:
			if not number(f.get(key)): return false
		if not number(f.get("stun",0)) or not f.guard is bool or not f.ranged is bool: return false
		if not f.ammo is int or f.ammo<0 or f.ammo>10: return false
		if i>0 and f.wind>0 and (not f.victim is int or f.victim<0): return false
		if i>=count and f.get("aid")!=-1: return false
	for shot in battle.shots:
		if not shot is Dictionary or not number(shot.get("duration")) or shot.duration<=0: return false
		if not number(shot.get("time")) or not number(shot.get("damage")): return false
		for k in ["from","to"]:
			if not shot.get(k) is Vector2 or not shot[k].is_finite(): return false
	return true
