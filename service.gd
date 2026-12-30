extends RefCounted
## One commission lasts one battle. Only trust and the service record carry
## forward. The lord's household never occupies a paid or personal slot.
enum { NONE, SOLDIER, CAPTAIN }
const ROLES=["","Soldier","Captain"]
const PAY=[0,12,20]
const COMMAND_TRUST=2
const MAX_TRUST=5
const HOLD_TIME=2.5
const RADIUS=145.0
const RESULTS=["Commission fulfilled","Order missed","Service abandoned","Service lost"]
const NAMES=["Lord Harland","Beric","Willa"]
const KITS=[
	{"weapon":0,"armour":6,"shield":true},
	{"weapon":1,"armour":5,"shield":true},
	{"weapon":3,"armour":5,"shield":false}]
const SAVE=["trust","fulfilled","earnings","role","held","post","order","home"]
var game
var trust=0
var fulfilled=0
var earnings=0
var role=NONE
var held=0.0
var post=Vector2.ZERO
var order=0
var home=[]
var actors=[]

func available():
	return not game.raid.active and not game.trail.escorting and game.trail.battle<0 and not game.members.any(func(m):return m.point.y < -1900)

func can_captain():
	return trust>=COMMAND_TRUST or not game.military.ready(game.market.day()).is_empty()

func entrusted():
	return role==CAPTAIN and trust>=COMMAND_TRUST

func flank(rank):
	return "west" if rank==SOLDIER else "east"

func sign_contract(rank):
	if not available() or rank not in [SOLDIER,CAPTAIN]: return
	if rank==CAPTAIN and not can_captain(): return
	role=rank
	# Muster on the road, then return each person to their camp position.
	var reserved=[]
	for i in game.members.size():
		var m=game.members[i]
		home.append(m.point)
		var start=Vector2([0,-200,200,0,-300,300][i],[75,130,130,230,225,225][i])
		m.point=game.nav.free_slot(start,reserved)
		reserved.append(m.point)
	post=game.nav.free_slot(Vector2(-185 if rank==SOLDIER else 185,-265),[])
	game.raid.begin()
	game.tell("Harland’s order   •   Hold the "+flank(role)+" standard, then break the warband")

func deploy(saved):
	var reserved=game.members.map(func(m):return m.point)+game.military.actors.map(func(m):return m.point)
	for n in NAMES.size():
		var m=game.raid.Marcher.new()
		var style=game.Studies.look([2,3,1][n])
		style.merge({"dye":3,"cloth":3,"hat":3 if n==0 else 1,"cape":2 if n==0 else 0},true)
		game.raid.add_child(m)
		m.setup(style,game.raid.first_guest+n)
		m.outfit(KITS[n].weapon,KITS[n].armour,KITS[n].shield)
		if saved: game.saves.apply_values(m,saved.actors[n],game.military.ACTOR)
		else:
			var start=Vector2([0,135,-135][n],[-415,-450,-450][n])
			m.point=game.nav.free_slot(start,reserved)
			m.rotation.y=PI
			reserved.append(m.point)
		actors.append(m)

func tick(dt):
	var r=game.raid
	if held>=HOLD_TIME or r.skirmish.phase!=r.Skirmish.FIGHT: return
	var hero=game.members[0]
	if hero.health<=0 or hero.point.distance_to(post)>RADIUS:
		held=0.0
		return
	held=minf(HOLD_TIME,held+dt)
	if held>=HOLD_TIME: game.tell("Harland’s order   •   Break the warband")

func command(next):
	var r=game.raid
	if not r.active or not entrusted() or r.skirmish.pending(): return
	if next not in [0,1,2] or next==order: return
	order=next
	# The lord always retains his own command.
	for i in range(r.first_guest+1,r.first_foe):
		r.clear_order(i)
		r.states[i].guard=order==game.military.HOLD

func decide(i,dt):
	var r=game.raid
	if i==r.first_guest: return r.team.nearest(i,INF)
	if entrusted(): return game.military.follow_order(i,order,dt)
	# Household guards screen their own lord until explicitly entrusted.
	if actors[0].health>0: return game.military.guard_leader(i,actors[0].point,dt)
	return r.team.nearest(i,INF)

func settle(won,reason):
	if role==NONE: return
	var r=game.raid
	var success=won and held>=HOLD_TIME
	var before=trust
	trust=clampi(trust+(1 if success else -1),0,MAX_TRUST)
	var pay=PAY[role] if success else 0
	if success:
		fulfilled+=1
		earnings+=pay
		game.market.silver+=pay
		r.result=RESULTS[0]
	elif won: r.result=RESULTS[1]
	else: r.result=RESULTS[2] if reason=="withdraw" else RESULTS[3]
	r.report="%s   •   %d silver   •   Trust %d → %d"%[ROLES[role],pay,before,trust]
	game.career.log_event(0,r.result+"   •   "+r.report)
	for i in home.size(): game.members[i].point=home[i]
	game.center_at(home[0])
	for m in actors: m.queue_free()
	actors.clear()
	home.clear()
	role=NONE
	order=0
	post=Vector2.ZERO
	held=0.0

func capture():
	var data=game.saves.values(self,SAVE)
	data.actors=actors.map(func(m): return game.saves.values(m,game.military.ACTOR))
	return data

static func valid(data,battle,trail,count):
	if not data is Dictionary or not data.has_all(SAVE) or not data.get("actors") is Array: return false
	for k in ["trust","fulfilled","earnings","role","order"]:
		if not data[k] is int or data[k]<0: return false
	if data.trust>MAX_TRUST or data.trust>data.fulfilled or data.role>CAPTAIN or data.order>2: return false
	if data.earnings<data.fulfilled*PAY[SOLDIER] or data.earnings>data.fulfilled*PAY[CAPTAIN]: return false
	if (data.earnings-data.fulfilled*PAY[SOLDIER])%(PAY[CAPTAIN]-PAY[SOLDIER])!=0: return false
	if not data.held is float or not is_finite(data.held) or data.held<0 or data.held>HOLD_TIME: return false
	if not data.post is Vector2 or not data.post.is_finite() or not data.home is Array: return false
	if data.order and (data.role!=CAPTAIN or data.trust<COMMAND_TRUST): return false
	if data.role==NONE:
		return not data.actors and not data.home and data.held==0 and data.post==Vector2.ZERO
	if not battle.active or battle.duel or trail.battle>=0 or trail.escorting: return false
	if data.home.size()!=count or data.actors.size()!=NAMES.size(): return false
	for p in data.home+[data.post]:
		if not p is Vector2 or not p.is_finite() or absf(p.x)>1900 or absf(p.y)>1900: return false
	for m in data.actors:
		if not preload("res://military.gd").valid_actor(m): return false
	return true
