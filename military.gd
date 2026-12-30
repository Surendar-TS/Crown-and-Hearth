extends RefCounted
## Campaign soldiers have stable enlistment numbers. Only the paid muster
## gets battle indices, between the personal party and the enemy band.
const Gear=preload("res://armoury.gd")
const Marcher=preload("res://marcher.gd")
const NAMES=["Bram","Freya","Leof","Matilda","Rolf","Hilda"]
const UNITS=["Oak","Hart"]
const ORDERS=["Advance","Guard","Hold"]
enum { ADVANCE, GUARD, HOLD }
const FEE=5
const VETERAN_XP=10
# Career profiles 1–6 are companions. Soldiers start at 7.
const FIRST=7
const ACTOR=["point","rotation","health","gait","breath","speed","sprint","blend"]
var game
var soldiers=[]
var officers=[-1,-1]
var who=0
var note=""
var deployed=[]
var actors=[]
var orders=[ADVANCE,ADVANCE]
var muster_day=-1
var report=""

func wage(s):
	return 3 if s.veteran else 2

func ready(day):
	var ids=[]
	for id in soldiers.size():
		var s=soldiers[id]
		if s.unit>=0 and s.paid==day: ids.append(id)
	return ids

func officer_name(unit):
	var key=officers[unit]
	if key>=FIRST: return NAMES[key-FIRST]
	for i in game.members.size():
		if game.career.records[i].id==key: return game.TITLES[i]
	return "None"

func cycle_officer(unit):
	var options=[-1]
	for i in range(1,game.members.size()):
		var key=game.career.records[i].id
		if key!=officers[1-unit]: options.append(key)
	for id in soldiers.size():
		if soldiers[id].veteran and soldiers[id].unit==unit: options.append(FIRST+id)
	officers[unit]=options[(options.find(officers[unit])+1)%options.size()]

func spend(amount):
	if game.market.silver<amount:
		note="You need %d more silver."%(amount-game.market.silver)
		return false
	game.market.silver-=amount
	return true

func action(op,id=0):
	if game.raid.active: return
	note=""
	match op:
		"hire":
			if soldiers.size()>=NAMES.size() or not spend(FEE): return
			who=soldiers.size()
			soldiers.append({"unit":0,"paid":-1,"xp":0,"veteran":false,"hp":100,
				"weapon":2,"armour":-1,"shield":false})
			note=NAMES[who]+" joined Oak with a short blade. Pay today’s wage to deploy."
			return
		"select":
			if id>=0 and id<soldiers.size(): who=id
			return
		"officer":
			if id in [0,1]: cycle_officer(id)
			return
	if soldiers.is_empty(): return
	var s=soldiers[who]
	match op:
		"pay":
			var day=game.market.day()
			if s.paid==day or not spend(wage(s)): return
			s.paid=day
			note=NAMES[who]+" paid until midnight."
		"assign":
			if id not in [-1,0,1] or id==s.unit: return
			if s.unit>=0 and officers[s.unit]==FIRST+who: officers[s.unit]=-1
			s.unit=id
		"promote":
			if s.veteran or s.xp<VETERAN_XP: return
			s.veteran=true
			note=NAMES[who]+" can now lead their unit. The higher wage starts with the next payment."
		"heal":
			if s.hp>=100: return
			if not game.life.meals:
				note="One meal is needed for recovery."
				return
			game.life.meals-=1
			s.hp=100
		"equip": equip(s,id)

func equip(s,id):
	if id<0 or id>=Gear.NAMES.size(): return
	var rack=game.gear.rack
	if id==Gear.SHIELD and s.weapon==Gear.BOW:
		note="Switch to a melee weapon before issuing a buckler."
		return
	if id==s.weapon:
		note="Choose a replacement weapon to return this one."
		return
	if id==s.armour or (id==Gear.SHIELD and s.shield):
		if id==Gear.SHIELD: s.shield=false
		else: s.armour=-1
		rack[id]+=1
		return
	if rack[id]<=0:
		note="No spare "+Gear.NAMES[id].to_lower()+". Craft one in the armoury [L]."
		return
	rack[id]-=1
	if id<Gear.SHIELD:
		rack[s.weapon]+=1
		s.weapon=id
		if id==Gear.BOW and s.shield:
			s.shield=false
			rack[Gear.SHIELD]+=1
	elif id==Gear.SHIELD: s.shield=true
	else:
		if s.armour>=0: rack[s.armour]+=1
		s.armour=id

func muster(saved):
	muster_day=saved.day if saved else game.market.day()
	deployed=ready(muster_day)
	orders=saved.orders.duplicate() if saved else [ADVANCE,ADVANCE]
	var reserved=game.members.map(func(m): return m.point)
	for n in deployed.size():
		var id=deployed[n]
		var s=soldiers[id]
		var m=Marcher.new()
		var style=game.Studies.look([2,1,3,1,2,1][id])
		style.merge({"dye":[2,5][s.unit],"cloth":[2,5][s.unit],"hair":id,"skin":id%5,"hat":2 if s.veteran else 0},true)
		game.raid.add_child(m)
		m.setup(style,game.members.size()+n)
		m.outfit(s.weapon,s.armour,s.shield)
		m.health=s.hp
		if saved: game.saves.apply_values(m,saved.actors[n],ACTOR)
		else:
			var offset=Vector2((-1 if s.unit==0 else 1)*(205+105*(n%3)),95*floori(n/3.0)-100)
			m.point=game.nav.free_slot(game.members[0].point+offset,reserved)
			reserved.append(m.point)
		actors.append(m)

func soldier(i):
	return soldiers[deployed[i-game.members.size()]]

func officer_index(unit):
	var key=officers[unit]
	if key>=FIRST:
		var n=deployed.find(key-FIRST)
		return game.members.size()+n if n>=0 else -1
	for i in game.members.size():
		if game.career.records[i].id==key: return i
	return -1

func bonus(i):
	var s=soldier(i)
	var leader=officer_index(s.unit)
	var amount=3 if s.veteran else 0
	if leader>=0:
		var m=game.raid.unit(leader)
		if m.health>0 and m.point.distance_to(game.raid.unit(i).point)<=400: amount+=2
	return amount

func command(unit,order):
	var r=game.raid
	if not r.active or not actors or unit not in [0,1] or order not in [ADVANCE,GUARD,HOLD]: return
	orders[unit]=order
	for i in range(game.members.size(),r.first_guest):
		if soldier(i).unit==unit:
			r.clear_order(i)
			r.states[i].guard=order==HOLD

func decide(i,dt):
	return follow_order(i,orders[soldier(i).unit],dt)

func follow_order(i,order,dt):
	var r=game.raid
	match order:
		HOLD:
			r.states[i].guard=true
			var reach=Gear.REACH[3] if r.is_archer(i) and r.states[i].ammo>0 else r.reach(i)
			return r.team.nearest(i,reach+1)
		GUARD: return guard_leader(i,r.unit(0).point,dt)
	return r.team.nearest(i,INF)

func guard_leader(i,center,dt):
	var r=game.raid
	var target=r.team.threat(center,360)
	if target<0 and r.unit(i).point.distance_to(center)>255: r.approach(i,center,dt)
	return target

func hit(i):
	if i>=game.members.size() and i<game.raid.first_guest: soldier(i).xp+=2

func stand_down(won):
	var wounded=0
	var eligible=0
	for n in deployed.size():
		var s=soldiers[deployed[n]]
		s.hp=ceili(actors[n].health) if actors[n].health>0 else 20
		if won: s.xp+=VETERAN_XP
		if s.hp<100: wounded+=1
		if not s.veteran and s.xp>=VETERAN_XP: eligible+=1
		actors[n].queue_free()
	report=""
	if deployed:
		report="%d soldiers   •   %d wounded   •   %d eligible for promotion   [F2]"%[deployed.size(),wounded,eligible]
	actors.clear()
	deployed.clear()
	muster_day=-1
	orders=[ADVANCE,ADVANCE]

func capture():
	return {"report":report,"soldiers":soldiers,"officers":officers,"day":muster_day,"orders":orders,
		"actors":actors.map(func(m): return game.saves.values(m,ACTOR))}

func restore(data):
	report=data.report
	soldiers=data.soldiers.duplicate(true)
	officers=data.officers.duplicate()

static func valid(data,careers,today,field):
	if not data is Dictionary or not data.get("report") is String: return false
	if not data.get("soldiers") is Array or data.soldiers.size()>NAMES.size(): return false
	if not data.get("officers") is Array or data.officers.size()!=2: return false
	if not data.get("orders") is Array or data.orders.size()!=2: return false
	for order in data.orders:
		if not order is int or order not in [ADVANCE,GUARD,HOLD]: return false
	if not data.get("day") is int or data.day>today: return false
	if (field and data.day<0) or (not field and data.day!=-1): return false
	var count=0
	for s in data.soldiers:
		if not s is Dictionary: return false
		for key in ["unit","paid","xp","hp","weapon","armour"]:
			if not s.get(key) is int: return false
		if s.unit not in [-1,0,1] or s.paid< -1 or s.paid>today or s.hp<1 or s.hp>100 or s.xp<0: return false
		if not s.get("veteran") is bool or (s.veteran and s.xp<VETERAN_XP): return false
		if s.weapon not in [0,1,2,3] or s.armour not in [-1,5,6]: return false
		if not s.get("shield") is bool or (s.shield and s.weapon==Gear.BOW): return false
		if field and s.unit>=0 and s.paid==data.day: count+=1
	for unit in 2:
		var key=data.officers[unit]
		if not key is int: return false
		if key==-1: continue
		if key<=0 or key==data.officers[1-unit]: return false
		if key<FIRST:
			if not careers.any(func(p): return p.id==key): return false
		else:
			if key-FIRST>=data.soldiers.size(): return false
			var s=data.soldiers[key-FIRST]
			if not s.veteran or s.unit!=unit: return false
	if not data.get("actors") is Array or data.actors.size()!=count: return false
	for m in data.actors:
		if not valid_actor(m): return false
	return true

static func valid_actor(m):
	if not m is Dictionary or not m.has_all(ACTOR): return false
	if not m.point is Vector2 or not m.point.is_finite() or not m.rotation is Vector3 or not m.rotation.is_finite(): return false
	for k in ["health","gait","breath","speed","sprint","blend"]:
		if typeof(m[k]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(m[k]): return false
	return m.health>=0 and m.health<=100
