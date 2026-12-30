extends RefCounted
## Stable group and fighter IDs are part of the save format. The North Road
## still supplies the three original patrol positions, independent of camp.
enum { RAIDERS, SCOUTS, WARBAND }
enum { CAPTAIN, REAVER, CUTTHROAT, BOWMAN, SCOUT, WARDEN }
enum { FIGHT, OFFER, CHASE }
const CHASE_TIME=8.0
const GROUPS=["Raiders","Scouts","Warband"]
const BANDS=[[CAPTAIN,REAVER,CUTTHROAT],[SCOUT,BOWMAN],[CAPTAIN,REAVER,WARDEN,SCOUT,BOWMAN]]
const RESOLVE=[90,60,100]
const TYPES=[
	{"name":"Captain","look":0,"weapon":0,"hp":126,"damage":22,"period":1.70,"reach":114,"speed":125,"loot":6},
	{"name":"Reaver","look":1,"weapon":1,"hp":95,"damage":26,"period":1.98,"reach":107,"speed":140,"loot":1},
	{"name":"Cutthroat","look":2,"weapon":2,"hp":76,"damage":16,"period":1.25,"reach":94,"speed":155,"loot":2},
	{"name":"Bowman","look":2,"weapon":3,"hp":76,"damage":16,"period":1.18,"reach":96,"speed":155,"loot":3},
	{"name":"Scout","look":3,"weapon":2,"hp":64,"damage":13,"period":1.05,"reach":94,"speed":195,"loot":2},
	{"name":"Warden","look":4,"weapon":0,"hp":110,"damage":19,"period":1.85,"reach":113,"speed":118,"loot":4}]
var group=RAIDERS
var phase=FIGHT
var remaining=0.0
var summary=""
var confirming=false
var raid

func _init(battle):
	raid=battle

static func lineup(group_id,bow,duel,field):
	if duel: return [CAPTAIN]
	if field>=0:
		group_id=RAIDERS
		bow=field==1
	if group_id==RAIDERS and bow:
		return [CAPTAIN,REAVER,BOWMAN]
	return BANDS[group_id]

func current_group():
	if raid.game.service.role: return WARBAND
	return RAIDERS if raid.game.trail.battle>=0 else group

func reset():
	phase=FIGHT
	remaining=0.0
	confirming=false

# Derive morale from saved HP so reloading cannot apply a casualty twice.
func morale():
	if phase!=FIGHT or not raid.foes: return 0
	var total=0
	var hp=0.0
	var fallen=0
	var leader_lost=false
	for j in raid.foes.size():
		total+=raid.max_hp(raid.first_foe+j)
		hp+=raid.foes[j].health
		if raid.foes[j].health<=0:
			fallen+=1
			if raid.band[j]==CAPTAIN: leader_lost=true
	var base=RESOLVE[current_group()]
	var loss=65.0*(1.0-hp/total+float(fallen)/raid.foes.size())
	return clampi(ceili(base-loss)-(25 if leader_lost else 0),0,base)

func pending():
	return confirming or phase==OFFER

func pause_choice():
	var g=raid.game
	g.paused=true
	g.rotating=false
	g.orders.cancel()
	raid.player.release_inputs()

func check_break():
	if phase!=FIGHT or morale()>0: return
	phase=OFFER
	pause_choice()

func flee():
	phase=CHASE
	remaining=CHASE_TIME
	var g=raid.game
	var reserved=[]
	for i in range(raid.first_foe,raid.states.size()):
		raid.clear_order(i)
		var m=raid.unit(i)
		if m.health<=0: continue
		var closest=raid.nearest(m.point,0,raid.first_foe,INF)
		var away=raid.unit(closest).point.direction_to(m.point)
		if away==Vector2.ZERO: away=Vector2.UP
		var dest=g.nav.free_slot(m.point+away*1600,reserved)
		if dest.distance_to(m.point)<800:
			dest=g.nav.free_slot(m.point+away.orthogonal()*1600,reserved)
		raid.states[i].post=dest
		reserved.append(dest)
	g.rate=1
	g.paused=false
	g.tell("Pursuit   •   Click a fleeing enemy’s row to focus attacks")

func choose(action):
	if not raid.active or raid.duel: return
	if phase==OFFER:
		match action:
			"accept": raid.finish(true)
			"spare": raid.finish(true,"spare")
			"pursue": flee()
	elif phase==CHASE:
		if action=="stop_chase": raid.finish(true)
	elif confirming:
		if action=="withdraw": raid.finish(false,"withdraw")
		elif action=="stay": confirming=false
	elif action=="retreat":
		confirming=true
		pause_choice()

func resolve(won,reason):
	var left=raid.count_alive(raid.first_foe,raid.states.size())
	var surrendered=won and phase==OFFER and reason!="spare"
	var fate="surrendered" if surrendered else ("escaped" if won else "standing")
	summary="Enemies    •    %d down"%[raid.band.size()-left]
	if left: summary+="    •    %d %s"%[left,fate]
	if won and not raid.game.service.role:
		for j in raid.band.size():
			if surrendered or raid.foes[j].health<=0:
				raid.game.gear.reward(TYPES[raid.band[j]].loot)
	reset()

func capture():
	return {"group":group,"phase":phase,"remaining":remaining,"summary":summary}

func restore(data):
	group=data.group
	phase=data.phase
	remaining=data.remaining
	summary=data.summary

static func valid(battle,field):
	if not battle is Dictionary or not battle.get("active") is bool: return false
	if not battle.get("duel") is bool or not battle.get("enemies") is Array: return false
	if not battle.get("shots") is Array: return false
	var s=battle.get("skirmish")
	if not s is Dictionary or not s.get("group") is int or s.group<0 or s.group>=BANDS.size(): return false
	if not s.get("phase") is int or s.phase not in [FIGHT,OFFER,CHASE]: return false
	if not s.get("summary") is String or not battle.get("enemy_bow") is bool: return false
	if not s.get("remaining") is float or not is_finite(s.remaining): return false
	if s.phase==CHASE:
		if s.remaining<=0 or s.remaining>CHASE_TIME: return false
	elif s.remaining!=0: return false
	if not battle.active:
		return s.phase==FIGHT and field==-1 and not battle.shots and not battle.enemies and not battle.states
	if battle.duel and s.phase!=FIGHT: return false
	if s.phase!=FIGHT:
		var survivors=0
		for m in battle.enemies:
			if not m is Dictionary or not m.has("health"): return false
			if m.health>0: survivors+=1
		if not survivors: return false
	return true
