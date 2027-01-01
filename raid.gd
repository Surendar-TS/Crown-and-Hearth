extends Node3D
## Camp and North Road encounters. Stable fighter indices keep targeting and attack
## timing reproducible when a game is saved between wind-up and impact.
const Marcher=preload("res://marcher.gd")
const Skirmish=preload("res://skirmish.gd")
var skirmish=Skirmish.new(self)
var band=[]
const STARTS=[Vector2(0,-880),Vector2(-146,-794),Vector2(147,-810),Vector2(-175,-995),Vector2(175,-995)]
const LOOKS=[
	{"build":2,"garb":2,"hat":3,"cape":2,"beard":3,"hair":0,"skin":2,"mark":3},
	{"build":2,"garb":1,"hat":0,"cut":4,"beard":2,"hair":3,"skin":3,"face":1},
	{"build":0,"garb":0,"hat":1,"cape":1,"hair":0,"skin":0,"beard":1,"mark":1},
	{"build":0,"garb":1,"hat":0,"cut":3,"hair":2,"skin":1,"cape":1},
	{"build":2,"garb":2,"hat":3,"beard":2,"hair":1,"skin":2,"cape":1}
]
const Gear=preload("res://armoury.gd")
const Personal=preload("res://personal.gd")
var player
var team=preload("res://companions.gd").new(self)
var duel=false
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
var first_guest:int:
	get: return game.members.size()+game.military.actors.size()

var first_foe:int:
	get: return game.field.size_side if game.field.active else first_guest+game.service.actors.size()

var aid_limit:int:
	get: return first_guest if game.field.active else first_foe

func enemy(i):
	return Skirmish.TYPES[band[i-first_foe]]

func max_hp(i):
	if i<first_foe or game.field.active: return 100
	var base=enemy(i).hp
	return roundi(base*0.76) if game.trail.battle>=0 else base

func unit(i):
	if game.field.active: return game.field.actors[i]
	if i>=first_foe: return foes[i-first_foe]
	if i>=first_guest: return game.service.actors[i-first_guest]
	if i<game.members.size(): return game.members[i]
	return game.military.actors[i-game.members.size()]

func title(i):
	if game.field.active and i>=first_guest: return game.field.line_name(unit(i).line)
	if i>=first_foe: return enemy(i).name
	if i>=first_guest: return game.service.NAMES[i-first_guest]
	if i<game.members.size(): return game.TITLES[i]
	return game.military.NAMES[game.military.deployed[i-game.members.size()]]

func make_state():
	return {"order":team.FREE,"post":Vector2.ZERO,"ammo":Gear.QUIVER,"ranged":false,"target":-1,"lock":-1,"guard":false,"aid":-1,"tending":0.0,
		"follow":0.0,"cool":0.0,"wind":0.0,"victim":-1,"hit":0.0,"route":[],"replan":0.0}

func make_bandit(j,kind):
	var spec=Skirmish.TYPES[kind]
	var b=Marcher.new()
	var style=game.Studies.Figure.DEFAULT.merged({"dye":4,"cloth":4,"weapon":0,"hands":2,"belt":1},true)
	b.setup(style.merged(LOOKS[spec.look],true),j+first_foe)
	b.health=spec.hp
	b.arm(spec.weapon,true)
	return b

func spawn(saved_muster=null,saved_service=null):
	states.clear()
	active=true
	if not duel and game.service.role!=game.service.SOLDIER: game.military.muster(saved_muster)
	if game.service.role: game.service.deploy(saved_service)
	game.market.position_visitor(0)
	marks.clear()
	goal=game.nav.free_slot(Vector2(692,-125),[])
	var trail=game.trail
	if trail.at_risk(): goal=trail.cart_point()
	band=Skirmish.lineup(skirmish.current_group(),enemy_bow,duel,trail.battle)
	var reserved=[]
	for j in band.size():
		var b=make_bandit(j,band[j])
		add_child(b)
		b.health=max_hp(first_foe+j)
		b.point=trail.bands[trail.battle][j].point if trail.battle>=0 else game.nav.free_slot(STARTS[j],reserved)
		reserved.append(b.point)
		if duel:
			b.point=game.nav.free_slot(game.members[0].point+Vector2.UP*325,game.members.map(func(m):return m.point))
		foes.append(b)
	for i in first_foe+foes.size():
		states.append(make_state())
		if i<game.members.size(): states[i].ammo=game.gear.quiver(i)
		var kind=game.gear.kit(i).weapon if i<first_foe else enemy(i).weapon
		if duel and i>0 and i<first_foe: unit(i).hide()
		unit(i).arm(kind,i>=first_foe)
		states[i].ranged=is_archer(i)
		unit(i).battle_pose(states[i],wind_time(i))

func begin(solo=false,large=false):
	if active or (large and (solo or not game.service.available())): return
	duel=solo
	game.work.panel=""
	game.work.cancel_preview()
	game.dragging=false
	game.rotating=false
	for m in game.members: game.work.cancel(m)
	game.gear.spoils.clear()
	result=""
	game.fealty.report=""
	game.field.siege_report=""
	debrief=false
	report=""
	plunder=0
	skirmish.reset()
	skirmish.summary=""
	if large:
		active=true
		game.military.muster(null)
		game.field.enter()
	else: spawn()
	game.paused=true
	game.rate=1
	player=Personal.new(self)
	if large:
		game.action("all")
		if game.field.siege:
			game.tell(game.field.siege.objective()+"   •   Ctrl + 1–4 selects a line")
			return
		game.tell(game.fealty.orders() if game.fealty.serving else "Break their formations   •   Ctrl + 1–4 selects a line")
		return
	game.distance=850 if duel else (1500 if foes.size()>3 or game.military.actors else 1250)
	game.pitch=0.74
	game.orbit=-1.18 if duel else -0.19
	player.aim=unit(0).point.direction_to(foes[0].point)
	unit(0).rotation.y=atan2(player.aim.x,player.aim.y)
	if duel: foes[0].rotation.y=unit(0).rotation.y+PI
	game.action("all")
	game.center_at(unit(0).point)
	game.tell("Aim with the mouse   •   H for combat controls")

func count_alive(first,last):
	var n=0
	for i in range(first,last):
		if unit(i).health>0: n+=1
	return n

func nearest(p,first,last,limit):
	if game.field.active: return game.field.nearest(p,first,last,limit)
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
	f.order=team.FREE
	f.post=Vector2.ZERO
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
		if i==0 or duel: continue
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
	if team.claimed(id):
		game.tell(title(id)+" already has help")
		return
	var helper=-1
	var dist=INF
	for i in game.selected:
		if i==0 or duel: continue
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
	var ids=game.field.nearby(game.ground_point(pos,90),300) if game.field.active else range(first_foe+foes.size())
	for i in ids:
		if i>=aid_limit and i<first_foe: continue
		var m=unit(i)
		if (i<first_foe)!=(m.health<=0): continue
		var base=game.project(m.point,8)
		var head=game.project(m.point,58 if i<first_foe else 198)
		var d=Geometry2D.get_closest_point_to_segment(pos,base,head).distance_to(pos)
		if d<maxf(6 if game.field.active else 25,43*900/game.distance) and d<score:
			best=i
			score=d
	return best

func status(i):
	var m=unit(i)
	if m.health<=0: return "Down"
	if not active: return "Injured" if m.health<50 else ""
	var f=states[i]
	if duel and i>0 and i<first_foe: return "Watching"
	if f.aid>=0: return "Giving aid"
	if i==0:
		if player.dash_time>0: return "Dodging"
		if player.charging: return "Drawing" if f.ranged else "Charging"
		if f.guard: return "Blocking"
		if f.wind>0: return "Striking"
		return "You"
	if m.targets: return "Moving"
	if f.order!=team.FREE: return team.ORDERS[f.order]
	if f.lock>=0: return "Attacking"
	if f.ranged: return "Aiming" if f.wind>0 else ("Holding" if f.guard else "Archer")
	if f.guard: return "Braced"
	if f.wind>0: return "Striking"
	if f.lock>=0 or f.target>=0: return "Fighting"
	return "Ready"

func tick(dt):
	for i in range(marks.size()-1,-1,-1):
		marks[i].age+=dt
		if marks[i].age>0.72: marks.remove_at(i)
	if not active or skirmish.pending(): return
	fly(dt)
	if game.service.role: game.service.tick(dt)
	if not duel: team.assign_rescues()
	var looting=false
	var limit=first_foe+foes.size()
	if game.field.active:
		game.field.tick(dt)
		limit=first_guest
	for i in limit:
		var f=states[i]
		var m=unit(i)
		f.hit=maxf(0,f.hit-dt)
		f.cool=maxf(0,f.cool-dt)
		f.follow=maxf(0,f.follow-dt)
		f.replan-=dt
		if m.health<=0: continue
		if i<first_foe and m.targets: continue
		m.speed=0
		if i==0:
			player.tick(dt)
			continue
		if duel and i<first_foe: continue
		if f.get("stun",0)>0:
			f.stun=maxf(0,f.stun-dt)
			continue
		if i>=first_foe and skirmish.phase==Skirmish.CHASE:
			approach(i,f.post,dt)
			continue
		if f.aid>=0:
			if unit(f.aid).health>0: end_aid(i)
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
		var target=-1
		if i<game.members.size(): target=team.decide(i,dt)
		elif i<first_guest: target=game.military.decide(i,dt)
		elif i<first_foe: target=game.service.decide(i,dt)
		elif duel: target=0
		else:
			var search=Gear.REACH[3]+1 if is_archer(i) and f.ammo>0 else 600
			target=nearest(m.point,0,first_foe,search)
		if i>=first_foe and band[i-first_foe]==Skirmish.WARDEN:
			f.guard=target>=0 and not in_range(m.point,unit(target).point,reach(i))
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
			elif not f.guard or i>=first_foe: approach(i,p,dt)
		elif i>=first_foe:
			if game.service.role or (game.trail.battle>=0 and not game.trail.at_risk()):
				var ally=nearest(m.point,0,first_foe,INF)
				if ally>=0: approach(i,unit(ally).point,dt)
			elif in_range(m.point,goal,72):
				face(m,goal,dt)
				looting=true
			else: approach(i,goal,dt)
	plunder=clampf(plunder+dt*(1 if looting else -0.45),0,LOOT_TIME)
	for i in limit:
		var m=unit(i)
		m.animate(dt)
		m.battle_pose(player.pose() if i==0 else states[i],wind_time(i))
	if unit(0).health>0 and game.focus!=unit(0).point:
		game.center_at(unit(0).point)
	if game.field.active: game.field.check_end()
	elif not count_alive(first_foe,states.size()): finish(true)
	elif not count_alive(0,1 if duel else first_foe) or plunder>=LOOT_TIME: finish(false)
	elif skirmish.phase==Skirmish.CHASE:
		skirmish.remaining-=dt
		if skirmish.remaining<=0: finish(true)
	elif not duel: skirmish.check_break()

func in_range(a,b,r):
	return a.distance_to(b)<=r and game.nav.visible_line(a,b)

func face(m,p,dt):
	var v=p-m.point
	m.rotation.y=lerp_angle(m.rotation.y,atan2(v.x,v.y),minf(1,dt*16))

func approach(i,p,dt):
	var m=unit(i)
	if game.field.active:
		game.field.move(i,p,dt,214*m.condition())
		return
	var f=states[i]
	if f.replan<=0 or not f.route:
		# Give companions heading to a post room to pass a stationary line.
		var obstacles=[]
		if i<first_foe and f.order in [team.FOLLOW,team.DEFEND,team.PROTECT,team.RETREAT]:
			for j in first_foe:
				if i==j or unit(j).health<=0: continue
				var q=unit(j).point
				if q.distance_to(m.point)<350 and q.distance_to(p)>80: obstacles.append(q)
		f.route=game.nav.detour(m.point,p,obstacles) if obstacles else game.nav.path(m.point,p)
		if obstacles and not f.route: f.route=game.nav.path(m.point,p)
		f.replan=0.26
	while f.route and m.point.distance_to(f.route[0])<6: f.route.pop_front()
	if not f.route: return
	var dir=m.point.direction_to(f.route[0])
	var speed=(enemy(i).speed if i>=first_foe else 214*m.condition())
	var stride=minf(speed*dt,m.point.distance_to(f.route[0]))
	var best=INF
	var dest=m.point
	for angle in [0.0,0.55,-0.55,1.15,-1.15,1.65,-1.65]:
		var q=m.point+dir.rotated(angle)*stride
		if not game.nav.clear_at(q) or not game.nav.visible_line(m.point,q): continue
		var cost=q.distance_to(f.route[0])
		for j in states.size():
			if j==i or unit(j).health<=0 or (duel and j>0 and j<first_foe): continue
			var d=q.distance_to(unit(j).point)
			if d<79: cost+=1.65*(79-d)
		if cost<best:
			dest=q
			best=cost
		if is_zero_approx(angle) and best<=q.distance_to(f.route[0])+0.01: break
	face(m,dest,dt)
	m.speed=dest.distance_to(m.point)/dt
	m.point=dest

func end_aid(i):
	var order=states[i].order
	clear_order(i)
	states[i].order=order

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
		end_aid(i)

func strike(i,j):
	var m=unit(i)
	var victim=unit(j)
	if states[i].ranged:
		shoot(i,j)
		return
	if victim.health<=0 or not in_range(m.point,victim.point,reach(i)+9): return
	damage(j,power(i),m.point.lerp(victim.point,0.57),m.point)
	game.career.hit(i,j,false)

func damage(j,amount,impact,source=null):
	var victim=unit(j)
	var blocked=states[j].guard and victim.shield_on
	if blocked and j==0: blocked=player.blocks(source)
	if blocked: amount=ceili(amount*0.5)
	if game.field.active and j>=first_guest:
		victim.health=maxf(0,victim.health-amount)
		states[j].hit=0.22
		if victim.point.distance_squared_to(unit(0).point)<450*450:
			marks.append({"point":victim.point,"amount":amount,"age":0.0,"impact":impact,"block":blocked})
		return
	if j<first_foe: amount=maxi(1,roundi(amount*(100-game.gear.reduction(j))/100.0))
	victim.health=maxf(0,victim.health-amount)
	states[j].hit=0.22
	marks.append({"point":victim.point,"amount":amount,"age":0.0,"impact":impact,"block":blocked})
	if victim.health==0:
		game.work.cancel(victim)
		clear_order(j)
		if j==0: player.release_inputs()
		if j<first_foe:
			if j<game.members.size(): game.career.records[j].downs+=1
			game.tell(title(j)+" down   •   Ctrl + right-click for aid")

func finish(won,reason=""):
	if not active: return
	active=false
	game.orders.cancel()
	game.market.position_visitor(0)
	for node in models: node.queue_free()
	models.clear()
	shots.clear()
	game.career.aftermath(won)
	if not duel and not game.field.active: skirmish.resolve(won,reason)
	debrief=true
	result="Pass secured" if won else "Camp overrun"
	if duel: result="Duel won" if won else "Duel lost"
	var lost=0 if duel or won or game.field.active or game.service.role or game.trail.battle>=0 else mini(3,game.life.meals)
	game.life.meals-=lost
	var field_battle=game.field.active
	if field_battle: game.field.leave(won,reason)
	var wounded=0
	for m in game.members:
		game.work.cancel(m)
		if m.health<=0: m.health=20
		m.show()
		m.disarm()
		if m.health<100: wounded+=1
		m.next_job=game.clock+1.0
	if not field_battle: report=("%d wounded   •   Sleep to heal"%wounded) if won else ("%d meals lost   •   Sleep to heal"%lost)
	if game.trail.battle>=0: game.trail.resolve(won)
	if reason=="withdraw": result="Company retreated"
	if duel: report=game.TITLES[0]+"   •   %d HP remaining   •   Sleep to heal"%ceili(unit(0).health)
	if game.service.role: game.service.settle(won,reason)
	game.military.stand_down(won)
	duel=false
	player=null
	game.action("all")
	for b in foes: b.queue_free()
	foes.clear()
	states.clear()
	game.hint_time=0
	game.rate=1
	game.paused=true

func capture():
	var data={"shots":shots,"enemy_bow":enemy_bow,"debrief":debrief,"active":active,"result":result,"report":report,"plunder":plunder,"states":states,"enemies":[]}
	data.skirmish=skirmish.capture()
	data.duel=duel
	data.roles=team.roles.duplicate()
	if game.field.siege_report: data.siege_report=game.field.siege_report
	if game.field.active: data.field=game.field.capture()
	if active: data.player=game.saves.values(player,Personal.SAVE)
	for b in foes:
		data.enemies.append(game.saves.values(b,["point","rotation","health","gait","breath","speed","sprint","blend"]))
	return data

func restore(data,saved_muster=null,saved_service=null):
	if data.has("skirmish"): skirmish.restore(data.skirmish)
	team.roles=data.get("roles",team.DEFAULTS).duplicate()
	enemy_bow=data.get("enemy_bow",false)
	game.field.siege_report=data.get("siege_report","")
	result=data.result
	debrief=data.get("debrief",false)
	report=data.report
	plunder=data.plunder
	if not data.active: return
	duel=data.get("duel",false)
	if data.has("field"):
		active=true
		states=data.states.duplicate(true)
		game.military.muster(saved_muster)
		game.field.enter(data.field)
	else:
		spawn(saved_muster,saved_service)
		states=data.states.duplicate(true)
	player=Personal.new(self)
	if data.has("player"):
		game.saves.apply_values(player,data.player,Personal.SAVE)
	else:
		# Retire the old AI pursuit, retaining any swing already committed.
		game.work.cancel(unit(0))
		var f=states[0]
		f.lock=-1
		f.target=-1
		f.guard=false
		if f.wind>0 and f.victim>=first_foe:
			player.aim=unit(0).point.direction_to(data.enemies[f.victim-first_foe].point)
		game.action("all")
	for state in states:
		if not state.has("order"):
			state.order=team.FREE
			state.post=Vector2.ZERO
		if not state.has("ammo"):
			state.ammo=Gear.QUIVER
			state.ranged=false
	for shot in data.get("shots",[]): add_shot(shot)
	for j in foes.size():
		var values=data.enemies[j]
		game.saves.apply_values(foes[j],values,values.keys())
	for i in (first_guest if game.field.active else first_foe+foes.size()):
		unit(i).animate(0)
		unit(i).battle_pose(states[i],wind_time(i))

func is_archer(i):
	return unit(i).weapon_id==Gear.BOW

func reach(i):
	if is_archer(i): return Gear.REACH[3] if states[i].ranged else Gear.REACH[2]
	return Gear.REACH[unit(i).weapon_id] if i<first_foe or game.field.active else enemy(i).reach

func wind_time(i):
	return 0.78 if states[i].ranged else WIND

func attack_period(i):
	var id=unit(i).weapon_id
	if is_archer(i) and not states[i].ranged: id=2
	if i<game.members.size(): return Gear.PERIOD[id]*game.career.recovery(i,id==Gear.BOW)
	if i<first_foe or game.field.active: return Gear.PERIOD[id]
	return Gear.PERIOD[id] if is_archer(i) else enemy(i).period

func power(i):
	if game.field.active and i>=first_guest:
		return Gear.DAMAGE[2 if is_archer(i) and not states[i].ranged else unit(i).weapon_id]
	var amount=enemy(i).damage if i>=first_foe else 0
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
	fire_arrow(i,j,src.point.direction_to(dst.point))

func fire_arrow(i,j,direction):
	var src=unit(i)
	var dest=unit(j).point if j>=0 else src.point+direction*Gear.REACH[3]
	# A shot aimed into empty ground stops at the first obstruction.
	if j<0:
		for d in range(10,Gear.REACH[3],10):
			var p=src.point+direction*d
			# The ram's walking clearance does not block arrows. Use the
			# same wall sight line as an aimed shot at a siege fighter.
			var clear=game.nav.clear_at(p)
			if game.field.siege: clear=game.field.bound(p)==p and game.field.visible_line(src.point,p)
			if not clear:
				dest=p
				break
	states[i].ammo-=1
	var origin=src.point+direction*minf(52,src.point.distance_to(dest)*0.5)
	var shot={"owner":i,"to":dest,"from":origin,"time":0.0,"target":j,"damage":power(i),
		"duration":maxf(0.14,origin.distance_to(dest)/1230.0)}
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
		var victim=unit(shot.target) if shot.target>=0 else null
		if victim and victim.health>0 and victim.point.distance_to(shot.to)<=55:
			damage(shot.target,shot.damage,victim.point,shot.from)
			game.career.hit(shot.get("owner",-1),shot.target,true)
		else:
			marks.append({"point":shot.to,"amount":0,"age":0.0})
		models.pop_at(n).queue_free()
		shots.remove_at(n)
