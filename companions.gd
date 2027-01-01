extends RefCounted
## A standing order lasts for one battle. A role follows its career profile
## across battles, independent of hire order, equipment and civilian duties.
enum { FREE, FOLLOW, PROTECT, DEFEND, RETREAT, RESCUE }
enum { FIGHTER, MEDIC, GUARD, MARKSMAN }
const NAMES=["Fighter","Medic","Guard","Marksman"]
const TIPS=[
	"Fight nearby enemies with equipped weapons",
	"Revive nearby allies when the area is safe",
	"Intercept enemies near the leader",
	"Make space between bow shots when equipped with a bow"]
const ORDERS=["Free","Following","Protecting","Defending","Fall back","Rescue"]
const DEFAULTS=[FIGHTER,MEDIC,GUARD,MARKSMAN,MARKSMAN,FIGHTER,GUARD]
const OFFSETS=[Vector2(-120,80),Vector2(120,80),Vector2(0,180),Vector2(-210,145),Vector2(210,145)]
var roles=DEFAULTS.duplicate()
var raid

func _init(battle):
	raid=battle

func role(i):
	return roles[raid.game.career.records[i].id]

func cycle(i):
	if i<=0 or i>=raid.game.members.size() or raid.duel: return
	var id=raid.game.career.records[i].id
	roles[id]=(roles[id]+1)%NAMES.size()
	raid.game.tell("%s   •   %s"%[raid.title(i),NAMES[roles[id]]])

func issue(order,point=Vector2.ZERO):
	var g=raid.game
	if not raid.active or raid.duel: return
	var slots=[]
	for i in g.selected:
		if i<=0 or raid.unit(i).health<=0: continue
		var m=raid.unit(i)
		g.work.cancel(m)
		raid.clear_order(i)
		var f=raid.states[i]
		f.order=order
		if order==RETREAT:
			var enemy=raid.nearest(m.point,raid.first_foe,raid.states.size(),INF)
			var away=Vector2.DOWN
			if enemy>=0: away=raid.unit(enemy).point.direction_to(m.point)
			point=m.point+away*380
		if order in [DEFEND,RETREAT]:
			f.post=g.nav.free_slot(point,slots)
		slots.append(f.post)
	g.tell("Select a standing companion" if not slots else "%s   •   %d ordered"%[ORDERS[order],slots.size()])

func claimed(patient):
	for i in raid.aid_limit:
		if raid.states[i].aid==patient: return true
	return false

func assign_rescues():
	# Reserve each casualty once. Explicit rescue orders accept risk.
	# In free combat, medics help anyone and others can pick up Edwin.
	for patient in raid.aid_limit:
		var ally=raid.unit(patient)
		if ally.health>0 or claimed(patient): continue
		var safe=raid.nearest(ally.point,raid.first_foe,raid.states.size(),160)<0
		var best=-1
		var cost=INF
		for i in range(1,raid.game.members.size()):
			var f=raid.states[i]
			var m=raid.unit(i)
			if m.health<=0 or m.targets or f.aid>=0 or f.wind>0 or f.lock>=0 or f.guard: continue
			var d=m.point.distance_to(ally.point)
			var medic=role(i)==MEDIC
			var asked=f.order==RESCUE
			if not asked:
				if f.order!=FREE or not safe or d>660 or (patient!=0 and not medic): continue
				if raid.nearest(m.point,raid.first_foe,raid.states.size(),155)>=0: continue
			var score=d+(0 if asked else 10000)+(0 if medic else 350)
			if score<cost:
				best=i
				cost=score
		if best>=0:
			var f=raid.states[best]
			f.aid=patient
			f.target=-1
			f.route=[]
			f.replan=0
			raid.game.tell("%s moving to help %s"%[raid.title(best),raid.title(patient)])

func threat(center,radius):
	# Prefer an enemy already striking a friend inside the protected area.
	var best=-1
	var cost=INF
	var ids=raid.game.field.nearby(center,radius+28) if raid.game.field.active else range(raid.first_foe,raid.states.size())
	for j in ids:
		if j<raid.first_foe: continue
		var foe=raid.unit(j)
		var d=center.distance_to(foe.point)
		if foe.health<=0 or d>radius: continue
		var victim=raid.states[j].target
		if victim>=0 and victim<raid.first_foe and center.distance_to(raid.unit(victim).point)<=radius:
			d-=200 if victim==0 else 100
		if d<cost:
			cost=d
			best=j
	return best

func nearest(i,radius):
	return raid.nearest(raid.unit(i).point,raid.first_foe,raid.states.size(),radius)

func decide(i,dt):
	var f=raid.states[i]
	var m=raid.unit(i)
	var leader=raid.unit(0).point
	var bow=raid.is_archer(i) and f.ammo>0
	var reach=raid.Gear.REACH[3] if bow else raid.reach(i)
	if f.lock>=0: return f.lock
	if f.guard: return nearest(i,reach+1)
	if f.order==RETREAT:
		if m.point.distance_to(f.post)>45:
			raid.approach(i,f.post,dt)
			return -1
		f.order=FREE
		f.guard=true
		return nearest(i,reach+1)
	if f.order in [FOLLOW,PROTECT,DEFEND]:
		var center=f.post if f.order==DEFEND else leader
		var dest=f.post if f.order==DEFEND else leader+OFFSETS[i-1]
		var radius=300 if f.order==DEFEND else 360
		if m.point.distance_to(center)<radius+90:
			var enemy=nearest(i,reach+1) if f.order==FOLLOW else threat(center,radius)
			if enemy>=0: return enemy
		if m.point.distance_to(dest)>75:
			if not raid.game.nav.clear_at(dest): dest=raid.game.nav.free_slot(dest,[])
			raid.approach(i,dest,dt)
		return -1
	# Free combat and helpers between rescues.
	var job=role(i)
	if job==GUARD:
		var enemy=threat(leader,330)
		if enemy>=0: return enemy
		if m.point.distance_to(leader)>310 and nearest(i,reach+1)<0:
			raid.approach(i,leader,dt)
			return -1
	if job==MARKSMAN and bow:
		var close=nearest(i,220)
		if close>=0 and f.cool>0:
			var away=raid.unit(close).point.direction_to(m.point)
			var dest=m.point+away*105
			if raid.game.nav.clear_at(dest) and raid.game.nav.visible_line(m.point,dest):
				raid.approach(i,dest,dt)
				return -1
	return nearest(i,reach+1 if bow else 300)

static func valid(data):
	if not data is Dictionary or not data.get("roles") is Array or data.roles.size()!=DEFAULTS.size(): return false
	for id in data.roles:
		if not id is int or id<0 or id>=NAMES.size(): return false
	if not data.get("states") is Array: return false
	for f in data.states:
		if not f is Dictionary or not f.get("order") is int or f.order<0 or f.order>=ORDERS.size(): return false
		if not f.get("post") is Vector2 or not f.post.is_finite(): return false
	return true
