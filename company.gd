extends Node3D

const Marcher=preload("res://marcher.gd")
const Studies=preload("res://studies.gd")
const Road=preload("res://road.gd")
var TITLES=["Edwin","Elsbeth","Aldric","Hugo"]
const FORMS=["Box","Line","Column"]
const SPEEDS=[0.5,1.0,2.0,8.0]
var career=preload("res://progression.gd").new()
var village=preload("res://village.gd").new()
var trail=preload("res://expedition.gd").new()
var market=preload("res://market.gd").new()
var seasons=preload("res://seasons.gd").new()
var production=preload("res://production.gd").new()
var life=preload("res://settlement.gd").new()
var saves=preload("res://snapshots.gd").new()
var gear=preload("res://armoury.gd").new()
var fealty=preload("res://fealty.gd").new()
var service=preload("res://service.gd").new()
var military=preload("res://military.gd").new()
var field=preload("res://field_battle.gd").new()
var orders=preload("res://orders.gd").new()
var raid=preload("res://raid.gd").new()
var work=preload("res://labour.gd").new()
var road=Road.new()
var nav=road.nav
var members=[]
var founders=4
var selected=[]
var groups={}
var styles=[]
var paused=false
var help=false
var rate=1
var form=0
var run=false
var clock=0.0
var reached=false
var inside=0
var cam:Camera3D
var focus=Vector2(-96,45)
var orbit=-0.29
var pitch=0.79
var distance=1050.0
var dragging=false
var start=Vector2.ZERO
var cursor=Vector2.ZERO
var rotating=false
var hover_unit=-1
var hint=""
var hint_time=0.0
var hud=preload("res://company_hud.gd").new()
var canopies=[]
var active=false

func begin(camera,style,starting_count=4):
	cam=camera
	if members.is_empty():
		add_child(road)
		for i in road.trees.size():
			canopies.append(road.get_node("Pine"+str(i)))
		founders=starting_count
		TITLES.resize(founders)
		selected=range(founders)
		trail.passage=founders==1
		for i in founders:
			var unit=Marcher.new()
			members.append(unit)
			styles.append(style.duplicate() if i==0 else Studies.look(i))
			add_child(unit)
			unit.setup(styles[i],i)
			unit.point=[Vector2(-76,127),Vector2(83,-142),Vector2(100,70),Vector2(-105,-65)][i]
			unit.rotation.y=[-0.14,-0.73,0.08,-0.34][i]
		add_child(work)
		work.setup(self)
		add_child(life)
		life.setup(self)
		production.setup(self)
		career.setup(self)
		add_child(raid)
		raid.game=self
		add_child(field)
		field.game=self
		field.raid=raid
		military.game=self
		service.game=self
		gear.setup(self)
		add_child(market)
		market.setup(self)
		add_child(trail)
		trail.setup(self)
		add_child(village)
		village.setup(self)
		seasons.setup(self)
		hud.game=self
		add_child(hud)
	elif style!=styles[0]:
		var leader=members[0]
		var replacement=Marcher.new()
		add_child(replacement)
		styles[0]=style.duplicate()
		replacement.setup(style,0)
		replacement.transform=leader.transform
		replacement.targets=leader.targets
		replacement.route=leader.route
		replacement.running=leader.running
		replacement.goods=leader.goods
		replacement.tool=leader.tool
		replacement.auto_haul=leader.auto_haul
		for key in ["role","satiety","energy","next_job","health"]:
			replacement.set(key,leader.get(key))
		replacement.current=leader.current
		replacement.elapsed=leader.elapsed
		replacement.jobs=leader.jobs
		replacement.refresh_gear()
		replacement.animate(0)
		members[0]=replacement
		gear.refresh(0)
		leader.queue_free()
		hud.portrait(0)
	cam.far=5500
	cam.h_offset=0
	if village.river.away: work.panel="village"
	active=true
	visible=true
	hud.visible=true
	frame()

func leave():
	hud.camp_ui.dismiss()
	active=false
	visible=false
	work.panel=""
	work.cancel_preview()
	hud.visible=false
	rotating=false
	dragging=false
	help=false

func tell(t):
	hint=t
	hint_time=2.0

func frame():
	cam.size=distance
	var aim=Vector3(focus.x,53,focus.y)
	# Leave room for the gate and standard ahead of Edwin on approach.
	if field.siege: aim.z-=clampf(focus.y*0.5,0,minf(360,distance*0.15))
	cam.position=aim+Vector3(0,0,7600 if field.active else 1780).rotated(Vector3.LEFT,pitch).rotated(Vector3.UP,orbit)
	cam.look_at(aim)
	hover_unit=pick(cursor)
	hud.queue_redraw()

func center_at(p):
	focus=nav.bound(p)
	frame()

func ground_point(screen,height=0.0):
	var ray=cam.project_ray_origin(screen)
	var direction=cam.project_ray_normal(screen)
	var at=ray-direction*(ray.y-height)/direction.y
	return Vector2(at.x,at.z)

func project(p,height=0.0):
	return cam.unproject_position(Vector3(p.x,height,p.y))

func pick(pos):
	var answer=-1
	var best=INF
	for i in members.size():
		var p=members[i].point
		var d=Geometry2D.get_closest_point_to_segment(pos,project(p,14),project(p,164)).distance_to(pos)
		if d<maxf(14,33*900/cam.size) and d<best:
			answer=i
			best=d
	return answer

func _process(dt):
	if not active: return
	get_parent().lighting(life.hour())
	orders.update(dt)
	if not raid.active and not hud.camp_ui.clock_stopped():
		var move=Vector2(
			int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),
			int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W)))
		if move.length_squared()>0:
			trail.follow=false
			center_at(focus+move.normalized().rotated(-orbit)*distance*dt*0.88)
		if Input.is_key_pressed(KEY_Q) or Input.is_key_pressed(KEY_E):
			orbit+=dt*1.6*(int(Input.is_key_pressed(KEY_Q))-int(Input.is_key_pressed(KEY_E)))
			frame()
	hint_time-=dt
	if field.active:
		field.view.refresh(field)
		hud.queue_redraw()
		return
	if work.recipe>=0: work.move_preview()
	# Keep trunk footprints visible while removing foreground canopies.
	var screens=[]
	for m in members+military.actors+service.actors+raid.foes: screens.append(cam.to_local(m.position+Vector3.UP*87))
	for i in canopies.size():
		var tree=canopies[i]
		var center=cam.to_local(tree.get_aabb().get_center())
		var seen=true
		for p in screens:
			if center.z>p.z and absf(center.x-p.x)<140 and absf(center.y-p.y)<220:
				seen=false
				break
		tree.visible=seen and not tree.has_meta("felled")
	hud.queue_redraw()

func _physics_process(dt):
	if not active or paused or hud.camp_ui.clock_stopped(): return
	var reps=maxi(1,int(SPEEDS[rate]))
	for i in reps:
		step(dt*SPEEDS[rate]/reps)
		if paused: break

func step(dt):
	if raid.skirmish.pending(): return
	if field.active:
		raid.tick(dt)
		return
	var hour=floori(clock/life.HOUR)
	clock+=dt
	if floori(clock/life.HOUR)!=hour: career.hourly()
	work.effects()
	seasons.update(true)
	production.tick()
	life.tick(dt)
	market.tick(dt)
	road.fire.scale.y=1.0+0.1*sin(clock*14)+0.08*cos(clock*19)
	var moves=[]
	for m in members:
		var speed=m.pace()
		while not m.route.is_empty() and m.point.distance_to(m.route[0])<maxf(3.0,speed*dt):
			m.point=m.route.pop_front()
			if m.route.is_empty():
				m.targets.pop_front()
				work.arrive(m,m.jobs.pop_front())
		var velocity=Vector2.ZERO
		if m.route:
			velocity=m.point.direction_to(m.route[0])*speed
		moves.append(velocity)
	# Sweep likely crossing points before advancing. A companion who arrives
	# at an obstacle first gets priority, the next one can wait or pass.
	for i in members.size():
		var m=members[i]
		var p=m.point
		if m.route:
			if clock>=m.check_at:
				if m.checkpoint.distance_to(p)<52:
					# A parked group may seal a passage. Retry against the
					# static map and allow a few steps through the crowd.
					plan(m)
					if not m.route: continue
					m.squeezing=1.32
					moves[i]=p.direction_to(m.route[0])*(m.pace())
				m.checkpoint=p
				m.check_at=clock+1.6
			var desired=moves[i]*dt
			var dest=steer(i,p,desired,moves,dt)
			m.repath_delay-=dt
			if m.squeezing>0.0:
				m.squeezing-=dt
				if nav.clear_at(p+desired):
					dest=p+desired
			if dest.distance_squared_to(p)<0.1:
				m.waiting+=dt
				if m.waiting>0.18 and m.repath_delay<=0.0:
					m.repath_delay=0.3
					var neighbors=[]
					for other in members:
						if other!=m and other.point.distance_to(p)<152:
							neighbors.append(other.point)
					var route=nav.detour(p,m.targets[0],neighbors)
					if route: m.route=route
					if m.waiting>1.0:
						# Keep movement possible if another unit indefinitely
						# occupies the only passage.
						m.squeezing=0.65
						plan(m)
			else:
				m.waiting=maxf(0.0,m.waiting-dt*0.25)
			m.point=dest
			var delta=dest-p
			if delta.length_squared()>0.001:
				m.rotation.y=lerp_angle(m.rotation.y,atan2(delta.x,delta.y),minf(dt*13,1.0))
		m.speed=m.point.distance_to(p)/dt
		if not raid.active:
			work.tick(m,dt)
			m.animate(dt)
	raid.tick(dt)
	trail.tick(dt)
	village.tick(dt)
	inside=0
	for m in members:
		if m.point.distance_to(Road.CAMP)<=Road.RADIUS: inside+=1
	if inside==members.size() and not reached and not raid.active:
		reached=true
		tell("Company assembled at the watchfire")

func steer(i,p,desired,moves,dt):
	var m=members[i]
	var neighbors=[]
	for j in members.size():
		if i!=j and p.distance_squared_to(members[j].point)<135*135:
			neighbors.append(j)
	if not neighbors and nav.clear_at(p+desired):
		return p+desired
	var best=p
	var best_cost=INF
	var target=m.route[0]
	var near=p.distance_to(target)<18
	for angle in [0.0,0.42,-0.42,0.88,-0.88,1.25,-1.25]:
		if near and angle!=0: break
		var delta=desired.rotated(angle)
		var q=p+delta
		if not nav.clear_at(q) or (angle!=0 and not nav.visible_line(q,target)): continue
		var cost=absf(angle)*0.7
		for j in neighbors:
			var other=members[j]
			var sep=other.point-p
			var rel=delta/dt-moves[j]
			var next_distance=(other.point-q).length()
			var d=sep.length()
			if next_distance<58 and next_distance<d and (j<i or moves[j].dot(delta)<=0 or moves[j].length()<moves[i].length()):
				cost=INF
				break
			var t=clampf(sep.dot(rel)/maxf(rel.length_squared(),1),0,0.22)
			var nearest=(sep-t*rel).length()
			cost+=maxf(0.0,76.0-nearest)*0.044
		if cost<best_cost:
			best_cost=cost
			best=q
			if cost<0.01: break
	return best

func plan(m):
	m.waiting=0
	m.route.clear()
	while m.targets:
		if m.jobs[0]!=null and ((m.jobs[0].kind<2 and m.jobs[0].left==0) or (m.jobs[0].kind==2 and m.jobs[0].done)):
			m.jobs.pop_front()
			m.targets.pop_front()
			continue
		m.route=nav.path(m.point,m.targets[0])
		if m.route: return
		m.targets.pop_front()
		m.jobs.pop_front()
		tell("No route to that position")

func centroid(ids):
	var p=Vector2.ZERO
	for id in ids: p+=members[id].point
	return p/maxi(ids.size(),1)

func roster(ids,additive=false):
	if not additive: selected.clear()
	for id in ids:
		if id<0 or id>=members.size(): continue
		if raid.active and (id==0 or raid.duel): continue
		if additive and selected.has(id) and ids.size()==1:
			selected.erase(id)
		elif not selected.has(id):
			selected.append(id)
	selected.sort()

func halt():
	for i in selected:
		if raid.active:
			if members[i].health<=0: continue
			work.cancel(members[i])
			raid.clear_order(i)
		else: life.assign(members[i],0)

func offsets(n,forward):
	var out=[]
	var across=forward.orthogonal()
	var cols=n if form==1 else (1 if form==2 else mini(2,n))
	for i in n:
		var row=floori(float(i)/cols)
		var count=mini(cols,n-row*cols)
		out.append(across*(i%cols-(count-1)*0.5)*115-forward*row*119)
	var center=Vector2.ZERO
	for p in out: center+=p
	for i in n: out[i]-=center/n
	return out

# Comparing possible assignments for the selected company avoids crossing paths on formation turns.
func match_slots(starts,slots,idx=0):
	if slots.is_empty(): return [0.0,[]]
	var best=[INF,[]]
	for i in slots.size():
		var remaining=slots.duplicate()
		var target=remaining.pop_at(i)
		var cost=starts[idx].distance_squared_to(target)
		var tail=match_slots(starts,remaining,idx+1)
		if cost+tail[0]<best[0]:
			best=[cost+tail[0],[target]+tail[1]]
	return best

func order(at,append=false):
	if not selected:
		tell("Select someone first")
		return
	var ready=selected.filter(func(i):return members[i].health>0)
	if not ready:
		tell("Select a standing companion")
		return
	var starts=[]
	var reserved=[]
	var center=Vector2.ZERO
	for i in members.size():
		var m=members[i]
		var endpoint=m.point if m.targets.is_empty() else m.targets.back()
		if i not in ready:
			reserved.append(endpoint)
		else:
			starts.append(endpoint if append else m.point)
			center+=starts.back()
	center/=ready.size()
	var direction=center.direction_to(at)
	if direction.length()<0.1: direction=Vector2.DOWN.rotated(-orbit)
	var slots=[]
	var target=nav.bound(at)
	for offset in offsets(ready.size(),direction):
		var p=nav.free_slot(target+offset,reserved)
		if not p.is_finite():
			tell("Not enough space here")
			return
		reserved.append(p)
		slots.append(p)
	var assignment=match_slots(starts,slots)[1]
	for i in ready.size():
		var m=members[ready[i]]
		raid.clear_order(ready[i])
		if not append: work.cancel(m)
		m.running=run
		m.targets.append(assignment[i])
		m.jobs.append(null)
		if m.targets.size()==1 and m.current==null: plan(m)

func action(id,shift=false,double=false):
	var parts=id.split("/")
	var index=int(parts[1]) if parts.size()>1 else 0
	if village.river.away:
		if parts[0]=="close":
			work.panel="village"
			village.river.room=0
			return
		if parts[0] not in ["town","saves","write","read","confirm","back"]: return
	if raid.skirmish.pending() and parts[0] not in ["accept","spare","pursue","withdraw","stay","saves","write","read","confirm","back","close"]: return
	if raid.active and parts[0] in ["chronicle","life","records","stories","record","village","town","trail","market","gear","editor","build","packs","jobs","deposit","cook","rest","role","works","production","batch","catalogue","almanac","military","troop","service","sign_service","field"]:
		tell("Camp duties resume after the raid")
		return
	# A world click can arrive before the first redraw after Space.
	if raid.debrief and parts[0] in ["resume","pause","speed","recover"]:
		hud.areas.clear()
	if raid.active and parts[0] in ["pause","help","saves"]:
		raid.player.release_inputs()
		if parts[0]!="pause": orders.cancel()
	match parts[0]:
		"field":
			if not service.available():
				tell("Return to Briarwood Pass and finish the escort first")
				return
			dragging=false
			rotating=false
			field.summons_open=false
			field.siege_open=false
			field.provisions=1
			var eligible=field.candidates()
			field.general=2 if 2 in eligible else (eligible.front() if eligible else 0)
			field.size_side=20
			work.toggle("field")
		"line": field.action(parts[1],int(parts[2]) if parts.size()>2 else 0)
		"service":
			if not service.available():
				tell("Return to Briarwood Pass and finish the escort first")
				return
			rotating=false
			dragging=false
			work.toggle("service")
		"sign_service":
			if work.panel=="service": service.sign_contract(index)
		"detachment": service.command(index)
		"military":
			rotating=false
			dragging=false
			military.note=""
			work.toggle("military")
		"troop":
			if work.panel=="military": military.action(parts[1],int(parts[2]) if parts.size()>2 else 0)
		"tactic": military.command(index,int(parts[2]))
		"orders": orders.show_wheel(self)
		"battle_role": raid.team.cycle(index)
		"recipient": roster([index],shift)
		"records","stories":
			dragging=false
			rotating=false
			work.toggle("records")
			career.page=career.Stories.PAGE if parts[0]=="stories" else 0
			var member=selected[0] if selected.size()==1 else career.who
			career.show_member(index if parts[0]=="stories" else member)
		"record": career.action(parts[1],int(parts[2]) if parts.size()>2 else 0)
		"chronicle":
			dragging=false
			rotating=false
			if parts.size()>1: village.chronicle.action("tab",index)
			village.chronicle.confirm=false
			village.chronicle.note=""
			work.toggle("chronicle")
		"life":
			if work.panel=="chronicle" and parts.size()>1:
				village.chronicle.action(parts[1],int(parts[2]) if parts.size()>2 else 0)
		"village":
			dragging=false
			rotating=false
			village.open(index)
		"town": village.action(parts[1],int(parts[2]) if parts.size()>2 else 0)
		"trail":
			dragging=false
			rotating=false
			work.toggle("trail")
		"escort","march","track","scout","passage": trail.action(parts[0],index)
		"almanac":
			dragging=false
			rotating=false
			work.toggle("almanac")
		"market":
			rotating=false
			dragging=false
			market.note=""
			market.pending=-1
			market.tab=3 if index==3 else 0
			work.toggle("market")
		"market_focus":
			work.panel=""
			distance=860
			center_at(market.location())
		"shop","buy","sell","sign","deliver","hire","confirm_hire":
			market.action(parts[0],index,shift)
		"gear":
			rotating=false
			dragging=false
			gear.who=selected[0] if selected.size()==1 else mini(3,members.size()-1)
			gear.note=""
			hud.gear_item=gear.kits[gear.who].weapon
			work.toggle("gear")
			hud.show_outfit()
		"item":
			hud.gear_item=index
			gear.note=""
		"inspect":
			gear.who=index
			gear.note=""
			hud.show_outfit()
		"wear","store","craft":
			if gear.order(parts[0],index) and parts[0]!="craft": hud.show_outfit()
		"spin_kit": hud.turn_outfit(index)
		"raid":
			if raid.active: center_at(members[0].point)
			elif trail.escorting or members.any(func(m):return m.point.y < -1900): tell("Return to the pass before a raid")
			else:
				dragging=false
				rotating=false
				work.toggle("raid")
		"group":
			if work.panel=="raid" and index>=0 and index<raid.Skirmish.GROUPS.size(): raid.skirmish.group=index
		"archers": raid.enemy_bow=not raid.enemy_bow
		"retreat","stay","withdraw","accept","spare","pursue","stop_chase": raid.skirmish.choose(id)
		"begin","duel": raid.begin(id=="duel")
		"continue_road":
			action("resume")
			if trail.escorting: action("escort")
			else: action("trail")
		"recover":
			raid.debrief=false
			action("camp")
			action("jobs")
			tell("Send wounded companions to sleep. Press Space to resume time.")
		"guard": raid.command(-1,true)
		"attack": raid.command(index)
		"unit":
			roster([index],shift)
			if double: center_at(members[index].point)
		"help":
			work.panel=""
			work.cancel_preview()
			help=not help
			hud.camp_ui.help_page=0
		"production":
			production.note=""
			work.toggle("production")
		"batch": production.action(parts[1],int(parts[2]) if parts.size()>2 else 0,shift)
		"catalogue":
			work.industry=index==1
			work.improving=index==2
			work.confirm_remove=false
			work.message=""
		"jobs","packs","build": work.toggle(parts[0])
		"saves":
			dragging=false
			rotating=false
			saves.inspect()
			work.toggle("saves")
		"write","read","confirm","back": saves.action(self,parts[0],index)
		"works": work.manage(parts[1],int(parts[2]) if parts.size()>2 else 0)
		"role":
			var ids=selected if shift and selected else [index]
			for i in ids: life.assign(members[i],int(parts[2]))
		"eat": life.eat(members[index])
		"rest": life.rest(members[index])
		"cook": work.command(life.hearth,shift)
		"close": work.panel=""
		"tool":
			var who=int(parts[2])
			var m=members[who]
			m.tool=index
			m.refresh_gear()
		"haul":
			members[index].auto_haul=not members[index].auto_haul
		"deposit": work.command(work.depots[0],shift)
		"stock": center_at(work.depots[0].pos)
		"clearing":
			trail.follow=false
			distance=1120.0
			center_at(Vector2(1025,435))
			tell("Choose Place, then click on clear ground")
		"blueprint":
			work.preview(index)
			if work.recipe>=0: hint_time=0
		"rotate":
			work.quarter=(work.quarter+1)%4
			work.move_preview()
		"cancel": work.cancel_preview()
		"all": roster(range(members.size()))
		"pause","resume":
			paused=not paused
			raid.debrief=false
		"speed":
			raid.debrief=false
			rate=index
			paused=false
		"focus": center_at(centroid(selected if selected else range(members.size())))
		"form":
			form=index
			tell(FORMS[form]+" formation on next order")
		"halt": halt()
		"gait":
			run=not run
			for i in selected: members[i].running=run
		"editor": get_parent().ui.apply("company")
		"camp":
			trail.follow=false
			center_at(Road.CAMP)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and active and raid.active:
		raid.player.release_inputs()
		orders.cancel()
		paused=true
		rotating=false

func input_event(e):
	if e is InputEventKey and e.echo: return
	if not raid.active and hud.camp_ui.input(e): return
	if raid.active and help and e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var page=hud.hit(e.position)
		if page.begins_with("guide/"):
			hud.camp_ui.help_page=int(page.get_slice("/",1))
			return
	if work.panel=="field":
		if e is InputEventKey and e.pressed and e.keycode in [KEY_ESCAPE,KEY_F4]: work.panel=""
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var command=hud.hit(e.position)
			if command=="close" or command.begins_with("line/"): action(command)
		return
	if work.panel=="service":
		if e is InputEventKey and e.pressed:
			if e.keycode in [KEY_ESCAPE,KEY_F3]: work.panel=""
			elif e.keycode==KEY_F2: action("military")
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var command=hud.hit(e.position)
			if command in ["close","military","sign_service/1","sign_service/2"]: action(command)
		return
	if work.panel=="military":
		if e is InputEventKey and e.pressed:
			if e.keycode in [KEY_ESCAPE,KEY_F2]: work.panel=""
			elif e.keycode==KEY_L: action("gear")
			elif e.keycode>=KEY_1 and e.keycode<=KEY_6: military.action("select",e.keycode-KEY_1)
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var command=hud.hit(e.position)
			if command in ["close","gear"] or command.begins_with("troop/"): action(command)
		return
	if work.panel=="almanac":
		if e is InputEventKey and e.pressed:
			if e.keycode in [KEY_O,KEY_ESCAPE]: work.panel=""
			elif e.keycode==KEY_Y: action("production")
			elif e.keycode==KEY_M: action("market/3")
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var command=hud.hit(e.position)
			if command in ["close","market/3","production"]: action(command)
		return
	if work.panel=="records":
		if e is InputEventKey and e.pressed:
			if e.keycode in [KEY_P,KEY_ESCAPE]: work.panel=""
			elif e.keycode>=KEY_1 and e.keycode<KEY_1+members.size(): career.show_member(e.keycode-KEY_1)
			elif e.keycode in [KEY_LEFT,KEY_RIGHT]:
				career.show_member(posmod(career.who+(1 if e.keycode==KEY_RIGHT else -1),members.size()))
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var entry=hud.hit(e.position)
			if entry.get_slice("/",0) in ["record","spin_kit","close"]: action(entry)
		return
	if work.panel=="chronicle":
		if e is InputEventKey and e.pressed:
			if e.keycode==KEY_ESCAPE: action("close")
			elif e.keycode==KEY_K: action("saves")
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var id=hud.hit(e.position)
			if id.get_slice("/",0) in ["life","trail","village","close"]:
				hud.areas.clear()
				action(id)
		return
	if work.panel=="village":
		if e is InputEventKey and e.pressed and e.keycode in [KEY_U,KEY_ESCAPE]: work.panel=""
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var command=hud.hit(e.position)
			if command.get_slice("/",0) in ["close","town","chronicle"]: action(command)
		return
	if work.panel=="trail":
		if e is InputEventKey and e.pressed and e.keycode in [KEY_N,KEY_ESCAPE]: work.panel=""
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var op=hud.hit(e.position)
			if op.get_slice("/",0) in ["close","escort","march","scout","passage","chronicle"]: action(op)
		return
	if work.panel=="market":
		if e is InputEventKey and e.pressed and e.keycode in [KEY_M,KEY_ESCAPE]: work.panel=""
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var trade_id=hud.hit(e.position)
			if trade_id.get_slice("/",0) in ["shop","buy","sell","sign","deliver","hire","confirm_hire","market_focus","close"]: action(trade_id,e.shift_pressed)
		return
	if work.panel=="gear":
		if e is InputEventKey and e.pressed:
			if e.keycode in [KEY_ESCAPE,KEY_L]: work.panel=""
			elif e.keycode>=KEY_1 and e.keycode<KEY_1+members.size(): action("inspect/"+str(e.keycode-KEY_1))
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var item=hud.hit(e.position)
			if item.get_slice("/",0) in ["close","wear","store","craft","inspect","spin_kit","item","market"]: action(item)
		return
	if work.panel in ["saves","raid"]:
		if e is InputEventKey and e.pressed and (e.keycode==KEY_ESCAPE or e.keycode==(KEY_K if work.panel=="saves" else KEY_V)):
			work.panel=""
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var hit_id=hud.hit(e.position)
			var options=["write","read","confirm","back","close"] if work.panel=="saves" else ["close","begin","duel","archers","group"]
			if hit_id.get_slice("/",0) in options: action(hit_id)
		return
	if raid.skirmish.pending():
		if e is InputEventKey and e.pressed:
			if e.keycode==KEY_ESCAPE: action("stay")
			if e.keycode==KEY_K: action("saves")
		if e is InputEventMouseMotion: cursor=e.position
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var choice=hud.hit(e.position)
			if choice in ["accept","spare","pursue","withdraw","stay","saves"]: action(choice)
		return
	if raid.active and members.size()>1 and not raid.duel and not help and orders.input(self,e): return
	if raid.active and not help and e is InputEventKey:
		if field.active and e.pressed and e.ctrl_pressed and e.keycode>=KEY_1 and e.keycode<=KEY_4:
			field.action("select",e.keycode-KEY_1)
			return
		if raid.player.key(e): return
		if e.pressed and e.keycode==KEY_P:
			action("pause")
			return
	if e is InputEventKey and e.pressed and not e.echo:
		var key=e.keycode
		if key in [KEY_H,KEY_F1] or (help and key==KEY_ESCAPE):
			action("help")
			return
		if help: return
		if key==KEY_ESCAPE and (work.panel!="" or work.recipe>=0):
			work.panel=""
			work.cancel_preview()
			return
		if key==KEY_P: action("records")
		if key==KEY_O: action("almanac")
		if key==KEY_U: action("village")
		if key==KEY_N: action("trail")
		if key==KEY_M: action("market")
		if key==KEY_L: action("gear")
		if key==KEY_V: action("raid")
		if key==KEY_F2: action("military")
		if key==KEY_F3: action("service")
		if key==KEY_F4: action("field")
		if key==KEY_Z and raid.active: action("guard")
		if key==KEY_J: action("jobs")
		if key==KEY_K: action("saves")
		if key==KEY_I: action("packs")
		if key==KEY_Y: action("production")
		if key==KEY_B: action("build")
		if key==KEY_T: action("deposit",e.shift_pressed)
		if key==KEY_R and work.recipe>=0:
			action("rotate")
			return
		if key>=KEY_1 and key<=KEY_9:
			var index=key-KEY_0
			if e.ctrl_pressed or e.meta_pressed:
				groups[index]=selected.duplicate()
				tell("Group %d assigned"%index)
			elif index in groups:
				roster(groups[index],e.shift_pressed)
			elif index<=members.size():
				roster([index-1],e.shift_pressed)
			else: tell("Use Ctrl + %d to assign a group"%index)
		match key:
			KEY_TAB: action("all")
			KEY_SPACE: action("pause")
			KEY_F: action("focus")
			KEY_R: action("gait")
			KEY_X: action("halt")
			KEY_G: action("form/"+str((form+1)%3))
			KEY_ESCAPE: roster([])
			KEY_C: action("editor")
			KEY_MINUS: action("speed/"+str(maxi(0,rate-1)))
			KEY_EQUAL,KEY_PLUS: action("speed/"+str(mini(rate+1,3)))
	if e is InputEventMouseMotion:
		cursor=e.position
		if rotating and not help:
			orbit-=e.relative.x*0.007
			pitch=clampf(pitch+e.relative.y*0.005,0.61,1.31)
			frame()
		hover_unit=pick(cursor)
		hud.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if hud.hit(cursor)!="" or hover_unit!=-1 else Control.CURSOR_ARROW
	if not e is InputEventMouseButton: return
	cursor=e.position
	var hit=hud.hit(cursor)
	if e.button_index==MOUSE_BUTTON_MIDDLE:
		rotating=e.pressed and not help
		return
	if raid.active and not help and e.button_index in [MOUSE_BUTTON_LEFT,MOUSE_BUTTON_RIGHT]:
		if not e.pressed:
			raid.player.mouse(e)
			return
		if hit=="" and not e.ctrl_pressed:
			raid.player.mouse(e)
			return
		if e.ctrl_pressed and e.button_index==MOUSE_BUTTON_LEFT: return
	if e.button_index==MOUSE_BUTTON_LEFT and not e.pressed and dragging:
		dragging=false
		if help: return
		var ids=[]
		if start.distance_to(cursor)<6:
			var id=pick(start)
			if id>=0: ids.append(id)
		else:
			var box=Rect2(start,cursor-start).abs()
			for i in members.size():
				if box.has_point(project(members[i].point,80)): ids.append(i)
		roster(ids,e.shift_pressed)
		return
	if not e.pressed: return
	if work.recipe>=0 and e.button_index==MOUSE_BUTTON_RIGHT:
		work.cancel_preview()
		return
	if hit!="":
		if hit=="map":
			var p=hud.from_map(cursor)
			if e.button_index==MOUSE_BUTTON_LEFT:
				trail.follow=false
				center_at(p)
			elif e.button_index==MOUSE_BUTTON_RIGHT: order(p,e.shift_pressed)
		elif e.button_index==MOUSE_BUTTON_LEFT:
			action(hit,e.shift_pressed,e.double_click)
		return
	if help: return
	match e.button_index:
		MOUSE_BUTTON_LEFT:
			if work.recipe>=0:
				work.place(work.preview_point())
			else:
				dragging=true
				start=cursor
		MOUSE_BUTTON_RIGHT:
			if raid.active:
				var fighter=raid.pick(cursor)
				if fighter>=raid.first_foe: raid.command(fighter)
				elif fighter>=0: raid.aid(fighter)
				elif field.active: raid.team.issue(raid.team.DEFEND,ground_point(cursor))
				else: order(ground_point(cursor),e.shift_pressed)
				return
			var target=hud.target_at(cursor)
			if target!=null: work.command(target,e.shift_pressed)
			else: order(ground_point(cursor),e.shift_pressed)
		MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN:
			distance=clampf(distance*(0.89 if e.button_index==4 else 1.125),500,5500 if field.active else 1660)
			frame()
