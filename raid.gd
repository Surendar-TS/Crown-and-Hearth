extends Node3D
## The first encounter. Stable fighter indices keep targeting and attack
## timing reproducible when a game is saved between wind-up and impact.
const Marcher=preload("res://marcher.gd")
const NAMES=["Captain","Reaver","Cutthroat"]
const STARTS=[Vector2(0,-880),Vector2(-146,-794),Vector2(147,-810)]
const LOOKS=[
	{"build":2,"garb":2,"hat":3,"cape":2,"beard":3,"hair":0,"skin":2,"mark":3},
	{"build":2,"garb":1,"hat":0,"cut":4,"beard":2,"hair":3,"skin":3,"face":1},
	{"build":0,"garb":0,"hat":1,"cape":1,"hair":0,"skin":0,"beard":1,"mark":1}
]
const HP=[126,95,76]
const POWER=[22,26,16]
const PERIOD=[1.7,1.98,1.25]
const REACH=[114,107,94]
const Gear=preload("res://armoury.gd")
var enemy_bow=false
var shots=[]
var models=[]
const WIND=0.43
const LOOT_TIME=8.0
var game
var foes=[]
var states=[]
var active=false
var result=""
var debrief=false
var report=""
var plunder=0.0
var marks=[]
var goal=Vector2.ZERO

# Allies occupy the first slots. Recruitment is disabled during a raid.
var first_foe:int:
	get: return game.members.size()

func max_hp(i):
	if i<first_foe: return 100
	var base=HP[i-first_foe]
	return roundi(base*0.76) if game.trail.battle>=0 else base

func unit(i):
	return game.members[i] if i<first_foe else foes[i-first_foe]

func title(i):
	if i==first_foe+2 and enemy_bow: return "Bowman"
	return game.TITLES[i] if i<first_foe else NAMES[i-first_foe]

func make_state():
	return {"ammo":Gear.QUIVER,"ranged":false,"target":-1,"lock":-1,"guard":false,"aid":-1,"tending":0.0,
		"follow":0.0,"cool":0.0,"wind":0.0,"victim":-1,"hit":0.0,"route":[],"replan":0.0}

func make_bandit(j,bow):
	var b=Marcher.new()
	var style=game.Studies.Figure.DEFAULT.merged({"dye":4,"cloth":4,"weapon":0,"hands":2,"belt":1},true)
	b.setup(style.merged(LOOKS[j],true),j+first_foe)
	b.health=HP[j]
	b.arm([0,1,3 if bow else 2][j],true)
	return b

func spawn():
	states.clear()
	active=true
	game.market.position_visitor(0)
	marks.clear()
	goal=game.nav.free_slot(Vector2(692,-125),[])
	var trail=game.trail
	if trail.at_risk(): goal=trail.cart_point()
	for j in 3:
		var b=make_bandit(j,enemy_bow)
		add_child(b)
		b.health=max_hp(first_foe+j)
		b.point=trail.bands[trail.battle][j].point if trail.battle>=0 else game.nav.free_slot(STARTS[j],[])
		foes.append(b)
	for i in first_foe+foes.size():
		states.append(make_state())
		if i<first_foe: states[i].ammo=game.gear.quiver(i)
		var kind=game.gear.kits[i].weapon if i<first_foe else [0,1,3 if enemy_bow else 2][i-first_foe]
		unit(i).arm(kind,i>=first_foe)
		states[i].ranged=is_archer(i)
		unit(i).battle_pose(states[i],wind_time(i))

func begin():
	if active: return
	game.work.panel=""
	game.work.cancel_preview()
	game.dragging=false
	game.rotating=false
	for m in game.members: game.work.cancel(m)
	game.gear.spoils.clear()
	result=""
	debrief=false
	report=""
	plunder=0
	if game.trail.battle>=0: enemy_bow=game.trail.battle==1
	spawn()
	game.paused=true
	game.rate=1
	game.distance=1430
	game.pitch=0.74
	game.orbit=-0.19
	game.action("all")
	focus()
	game.tell("Right-click a raider to attack")

func focus():
	var points=[]
	for i in range(first_foe,states.size()):
		if unit(i).health>0: points.append(unit(i).point)
	if points:
		var center=Vector2.ZERO
		for p in points: center+=p
		center/=points.size()
		var id=nearest(center,0,first_foe,INF)
		if id>=0: center=center.lerp(unit(id).point,0.5)
		game.center_at(center)

func count_alive(first,last):
	var n=0
	for i in range(first,last):
		if unit(i).health>0: n+=1
	return n

func nearest(p,first,last,limit):
	var best=-1
	for i in range(first,last):
		if unit(i).health<=0: continue
		var d=unit(i).point.distance_to(p)
		if d<limit:
			best=i
			limit=d
	return best

func clear_order(i):
	if not active: return
	var f=states[i]
	f.lock=-1
	f.target=-1
	f.guard=false
	f.aid=-1
	f.tending=0
	f.wind=0
	f.victim=-1
	f.route=[]
	f.replan=0

func command(id=-1,guard=false):
	if not active: return
	var n=0
	for i in game.selected:
		if unit(i).health<=0: continue
		game.work.cancel(unit(i))
		clear_order(i)
		states[i].lock=id
		states[i].guard=guard
		n+=1
	if not n: game.tell("Select a standing companion")
	elif guard: game.tell("Holding ground   •   Shields raised")
	elif id>=first_foe: game.tell("Focus attacks on the "+title(id))

func aid(id):
	var helper=-1
	var dist=INF
	for i in game.selected:
		var d=unit(i).point.distance_to(unit(id).point)
		if unit(i).health>0 and d<dist:
			helper=i
			dist=d
	if helper<0:
		game.tell("Select a standing companion to give aid")
		return
	game.work.cancel(unit(helper))
	clear_order(helper)
	states[helper].aid=id
	game.tell(title(helper)+" moving to aid "+title(id))

func pick(pos):
	var best=-1
	var score=INF
	for i in first_foe+foes.size():
		var m=unit(i)
		if (i<first_foe)!=(m.health<=0): continue
		var base=game.project(m.point,8)
		var head=game.project(m.point,58 if i<first_foe else 198)
		var d=Geometry2D.get_closest_point_to_segment(pos,base,head).distance_to(pos)
		if d<maxf(25,43*900/game.distance) and d<score:
			best=i
			score=d
	return best

func status(i):
	var m=unit(i)
	if m.health<=0: return "Down"
	if not active: return "Injured" if m.health<50 else ""
	var f=states[i]
	if f.aid>=0: return "Giving aid"
	if m.targets: return "Moving"
	if f.ranged: return "Aiming" if f.wind>0 else ("Holding" if f.guard else "Archer")
	if f.guard: return "Braced"
	if f.wind>0: return "Striking"
	if f.lock>=0 or f.target>=0: return "Fighting"
	return "Ready"

func tick(dt):
	for i in range(marks.size()-1,-1,-1):
		marks[i].age+=dt
		if marks[i].age>0.72: marks.remove_at(i)
	if not active: return
	fly(dt)
	var looting=false
	for i in first_foe+foes.size():
		var f=states[i]
		var m=unit(i)
		f.hit=maxf(0,f.hit-dt)
		f.cool=maxf(0,f.cool-dt)
		f.follow=maxf(0,f.follow-dt)
		f.replan-=dt
		if m.health<=0: continue
		if i<first_foe and m.targets: continue
		m.speed=0
		if f.aid>=0:
			if unit(f.aid).health>0: clear_order(i)
			else:
				tend(i,dt)
				continue
		if f.wind>0:
			f.wind=maxf(0,f.wind-dt)
			if f.wind==0:
				f.follow=0.31
				strike(i,f.victim)
			continue
		if f.lock>=0 and unit(f.lock).health<=0: f.lock=-1
		var target=f.lock
		if target==-1:
			var search=600 if i>=first_foe else (reach(i)+1 if f.guard else 300)
			if is_archer(i) and f.ammo>0: search=Gear.REACH[3]+1
			target=nearest(m.point,0,first_foe,search) if i>=first_foe else nearest(m.point,first_foe,states.size(),search)
		if target!=f.target:
			f.replan=0
			f.target=target
		if target>=0:
			var p=unit(target).point
			f.ranged=is_archer(i) and f.ammo>0 and m.point.distance_to(p)>Gear.KNIFE_RANGE
			if in_range(m.point,p,reach(i)):
				face(m,p,dt)
				if f.cool<=0:
					f.wind=wind_time(i)
					f.victim=target
					f.cool=attack_period(i)
			elif not f.guard: approach(i,p,dt)
		elif i>=first_foe:
			if game.trail.battle>=0 and not game.trail.at_risk():
				var ally=nearest(m.point,0,first_foe,INF)
				if ally>=0: approach(i,unit(ally).point,dt)
			elif in_range(m.point,goal,72):
				face(m,goal,dt)
				looting=true
			else: approach(i,goal,dt)
	plunder=clampf(plunder+dt*(1 if looting else -0.45),0,LOOT_TIME)
	for i in first_foe+foes.size():
		var m=unit(i)
		m.animate(dt)
		m.battle_pose(states[i],wind_time(i))
	if not count_alive(first_foe,states.size()): finish(true)
	elif not count_alive(0,first_foe) or plunder>=LOOT_TIME: finish(false)

func in_range(a,b,r):
	return a.distance_to(b)<=r and game.nav.visible_line(a,b)

func face(m,p,dt):
	var v=p-m.point
	m.rotation.y=lerp_angle(m.rotation.y,atan2(v.x,v.y),minf(1,dt*16))

func approach(i,p,dt):
	var m=unit(i)
	var f=states[i]
	if f.replan<=0 or not f.route:
		f.route=game.nav.path(m.point,p)
		f.replan=0.26
	while f.route and m.point.distance_to(f.route[0])<6: f.route.pop_front()
	if not f.route: return
	var dir=m.point.direction_to(f.route[0])
	var speed=([125,140,155][i-first_foe] if i>=first_foe else 214*m.condition())
	var stride=minf(speed*dt,m.point.distance_to(f.route[0]))
	var best=INF
	var dest=m.point
	for angle in [0.0,0.55,-0.55,1.15,-1.15,1.65,-1.65]:
		var q=m.point+dir.rotated(angle)*stride
		if not game.nav.clear_at(q) or not game.nav.visible_line(m.point,q): continue
		var cost=q.distance_to(f.route[0])
		for j in states.size():
			if j==i or unit(j).health<=0: continue
			var d=q.distance_to(unit(j).point)
			if d<79: cost+=1.65*(79-d)
		if cost<best:
			dest=q
			best=cost
		if is_zero_approx(angle) and best<=q.distance_to(f.route[0])+0.01: break
	face(m,dest,dt)
	m.speed=dest.distance_to(m.point)/dt
	m.point=dest

func tend(i,dt):
	var f=states[i]
	var ally=unit(f.aid)
	var m=unit(i)
	if not in_range(m.point,ally.point,94):
		approach(i,ally.point,dt)
		return
	face(m,ally.point,dt)
	f.tending+=dt
	if f.tending>=game.career.aid_time(i):
		ally.health=game.career.aid_health(i)
		game.career.rescue(i,f.aid)
		ally.rig.transform=Transform3D.IDENTITY
		marks.append({"point":ally.point,"amount":-ally.health,"age":0.0})
		game.tell(title(f.aid)+" back on their feet")
		clear_order(i)

func strike(i,j):
	var m=unit(i)
	var victim=unit(j)
	if states[i].ranged:
		shoot(i,j)
		return
	if victim.health<=0 or not in_range(m.point,victim.point,reach(i)+9): return
	damage(j,power(i),m.point.lerp(victim.point,0.57))
	game.career.hit(i,j,false)

func damage(j,amount,impact):
	var victim=unit(j)
	var blocked=states[j].guard and victim.shield_on
	if blocked: amount=ceili(amount*0.5)
	if j<first_foe: amount=maxi(1,roundi(amount*(100-game.gear.reduction(j))/100.0))
	victim.health=maxf(0,victim.health-amount)
	states[j].hit=0.22
	marks.append({"point":victim.point,"amount":amount,"age":0.0,"impact":impact,"block":blocked})
	if victim.health==0:
		game.work.cancel(victim)
		clear_order(j)
		if j<first_foe:
			game.career.records[j].downs+=1
			game.tell(title(j)+" down   •   Right-click to give aid")

func finish(won):
	if not active: return
	active=false
	game.market.position_visitor(0)
	for node in models: node.queue_free()
	models.clear()
	shots.clear()
	game.career.aftermath(won)
	if won: game.gear.reward(enemy_bow)
	debrief=true
	result="Pass secured" if won else "Camp overrun"
	var lost=0 if won or game.trail.battle>=0 else mini(3,game.life.meals)
	game.life.meals-=lost
	var wounded=0
	for m in game.members:
		game.work.cancel(m)
		if m.health<=0: m.health=20
		m.disarm()
		if m.health<100: wounded+=1
		m.next_job=game.clock+1.0
	report=("%d wounded   •   Sleep to heal"%wounded) if won else ("%d meals lost   •   Sleep to heal"%lost)
	if game.trail.battle>=0: game.trail.resolve(won)
	for b in foes: b.queue_free()
	foes.clear()
	states.clear()
	game.hint_time=0
	game.rate=1
	game.paused=true

func capture():
	var data={"shots":shots,"enemy_bow":enemy_bow,"debrief":debrief,"active":active,"result":result,"report":report,"plunder":plunder,"states":states,"enemies":[]}
	for b in foes:
		data.enemies.append(game.saves.values(b,["point","rotation","health","gait","breath","speed","sprint","blend"]))
	return data

func restore(data):
	enemy_bow=data.get("enemy_bow",false)
	result=data.result
	debrief=data.get("debrief",false)
	report=data.report
	plunder=data.plunder
	if not data.active: return
	spawn()
	states=data.states
	for state in states:
		if not state.has("ammo"):
			state.ammo=Gear.QUIVER
			state.ranged=false
	for shot in data.get("shots",[]): add_shot(shot)
	for j in 3:
		var values=data.enemies[j]
		game.saves.apply_values(foes[j],values,values.keys())
	for i in first_foe+foes.size():
		unit(i).animate(0)
		unit(i).battle_pose(states[i],wind_time(i))

func is_archer(i):
	return unit(i).weapon_id==Gear.BOW

func reach(i):
	if is_archer(i): return Gear.REACH[3] if states[i].ranged else Gear.REACH[2]
	return Gear.REACH[unit(i).weapon_id] if i<first_foe else REACH[i-first_foe]

func wind_time(i):
	return 0.78 if states[i].ranged else WIND

func attack_period(i):
	var id=unit(i).weapon_id
	if is_archer(i) and not states[i].ranged: id=2
	if i<first_foe: return Gear.PERIOD[id]*game.career.recovery(i,id==Gear.BOW)
	return Gear.PERIOD[id] if is_archer(i) else PERIOD[i-first_foe]

func power(i):
	var amount=POWER[i-first_foe] if i>=first_foe else 0
	if i<first_foe:
		var id=unit(i).weapon_id
		if is_archer(i) and not states[i].ranged: id=2
		amount=game.gear.personal_damage(i,id)
	elif is_archer(i): amount=Gear.DAMAGE[3] if states[i].ranged else Gear.DAMAGE[2]
	return roundi(amount*0.8) if i<first_foe and unit(i).health<50 else amount

func shoot(i,j):
	var src=unit(i)
	var dst=unit(j)
	if states[i].ammo<=0 or dst.health<=0 or not in_range(src.point,dst.point,Gear.REACH[3]): return
	states[i].ammo-=1
	var origin=src.point+src.point.direction_to(dst.point)*52
	var shot={"owner":i,"to":dst.point,"from":origin,"time":0.0,"target":j,"damage":power(i),
		"duration":maxf(0.14,origin.distance_to(dst.point)/1230.0)}
	add_shot(shot)

func add_shot(shot):
	var arrow=preload("res://craft.gd").new()
	add_child(arrow)
	arrow.arrow()
	shots.append(shot)
	models.append(arrow)
	place_shot(shot,arrow)

# Coordinates are centimetres. Solve the vertical launch velocity from
# gravity and travel time, and orient the fletching along the tangent.
func place_shot(s,node):
	var t=s.time
	var d=s.duration
	var p=s.from.lerp(s.to,t/d)
	var vy=(98.0-128.0)/d+490*d
	node.position=Vector3(p.x,128+vy*t-490*t*t,p.y)
	var v=(s.to-s.from)/d
	node.look_at(node.global_position+Vector3(v.x,vy-980*t,v.y),Vector3.UP,true)

func fly(dt):
	for n in range(shots.size()-1,-1,-1):
		var shot=shots[n]
		shot.time+=dt
		if shot.time<shot.duration:
			place_shot(shot,models[n])
			continue
		var victim=unit(shot.target)
		if victim.health>0 and victim.point.distance_to(shot.to)<=55:
			damage(shot.target,shot.damage,victim.point)
			game.career.hit(shot.get("owner",-1),shot.target,true)
		else:
			marks.append({"point":shot.to,"amount":0,"age":0.0})
		models.pop_at(n).queue_free()
		shots.remove_at(n)
