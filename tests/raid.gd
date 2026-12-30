extends SceneTree
var scene
var g
var r

func _initialize(): call_deferred("test")

func bind_game():
	g=scene.company
	g.set_physics_process(false)
	r=g.raid

func advance(frames):
	for j in frames:
		g.step(1.0/60)
		for m in g.members+r.foes:
			assert(g.nav.clear_at(m.point))
			assert(m.health>=0)
		if not r.active: break

func reload_game():
	var snap=g.saves.capture(g)
	assert(g.saves.write_slot(g,0))
	var data=g.saves.read_slot(0)
	assert(data==snap)
	scene.load_settlement(data,g.saves.prefix)
	bind_game()
	assert(g.saves.capture(g)==snap)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://raid_test_%s_"%Time.get_ticks_usec()
	g.life.assign(g.members[0],1)
	g.members[0].goods=[1,0]
	r.begin()
	assert(g.paused and r.active and r.foes.size()==3)
	r.command(5)
	var start=g.clock
	g._physics_process(1.0)
	assert(g.clock==start)
	g.paused=false
	advance(100)
	for j in 120:
		if r.states.any(func(f):return f.wind>0): break
		advance(1)
	assert(r.states.any(func(f):return f.wind>0))
	reload_game()
	var checkpoint=g.saves.read_slot(0)
	advance(1500)
	if r.skirmish.phase==r.Skirmish.OFFER: g.action("accept")
	assert(not r.active and r.result=="Pass secured")
	assert(g.members[0].role==1 and g.members[0].goods==[1,0])
	var result=g.members.map(func(m):return m.health)
	assert(result.min()<50 and result.min()>0)
	scene.load_settlement(checkpoint,g.saves.prefix)
	bind_game()
	advance(1500)
	if r.skirmish.phase==r.Skirmish.OFFER: g.action("accept")
	assert(g.members.map(func(m):return m.health)==result)
	assert(g.paused and not r.active and not r.foes)
	reload_game()
	var patient=g.members[result.find(result.min())]
	g.life.rest(patient)
	for j in 60*50: g.step(1.0/60)
	assert(patient.health==100 and patient.current==null)
	g.action("all")
	g.halt()
	for j in 4:
		var m=g.members[j]
		m.point=g.nav.free_slot(Vector2(-1440+j*120,1480),[])
		m.health=100
	g.life.meals=5
	r.begin()
	advance(600)
	assert(r.plunder>0 and r.active)
	reload_game()
	advance(900)
	assert(r.result=="Camp overrun" and g.life.meals==2)
	r.begin()
	g.members[0].health=0
	g.roster([0,1])
	r.aid(0)
	advance(120)
	assert(r.states[1].tending>0)
	reload_game()
	advance(160)
	assert(g.members[0].health==35 and r.states[1].aid==-1)
	r.foes[0].point=g.members[1].point+Vector2(0,65)
	g.roster([1])
	r.command(-1,true)
	r.strike(4,1)
	assert(g.members[1].health==89)
	g.order(Vector2(0,0))
	assert(not r.states[1].guard and g.members[1].targets)
	for m in g.members: m.health=0
	advance(2)
	assert(not r.active and g.members.all(func(m):return m.health==20 and not m.armed))
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS raid, mid-swing replay, duties, injuries, healing, plunder, aid, brace and defeat")
	quit()

# Script the protagonist during longer campaign tests that require victory.
static func fight(company):
	var battle=company.raid
	var actor=battle.unit(0)
	if actor.health<=0: return
	var enemy=battle.nearest(actor.point,battle.first_foe,battle.states.size(),INF)
	if enemy<0: return
	var target=battle.unit(enemy).point
	company.cursor=company.project(target,90)
	var v=(target-actor.point).rotated(company.orbit)
	battle.player.keys.clear()
	var reach=680 if battle.player.can_draw() else 105
	if v.length()>reach:
		if absf(v.x)>40: battle.player.keys[KEY_D if v.x>0 else KEY_A]=true
		if absf(v.y)>40: battle.player.keys[KEY_S if v.y>0 else KEY_W]=true
	elif battle.states[0].cool<=0:
		for pressed in [true,false]:
			var click=InputEventMouseButton.new()
			click.button_index=MOUSE_BUTTON_LEFT
			click.pressed=pressed
			click.position=company.cursor
			company.input_event(click)
