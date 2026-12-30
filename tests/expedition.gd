extends SceneTree
var scene
var g
var t
var r

func _initialize(): call_deferred("test")
func bind_game():
	g=scene.company
	g.set_physics_process(false)
	g.saves.prefix="user://test_north_"
	t=g.trail
	r=g.raid

func reload_game():
	var snap=g.saves.capture(g)
	assert(g.saves.write_slot(g,0))
	var data=g.saves.read_slot(0)
	assert(data==snap)
	scene.load_settlement(data,g.saves.prefix)
	bind_game()
	assert(t.capture()==snap.trail)
	assert(r.active==snap.battle.active)
	if r.active:
		assert(r.states==snap.battle.states and r.shots==snap.battle.shots)
		assert(r.goal==t.cart_point())

func advance():
	g.step(1.0/60)
	for m in g.members:
		assert(g.nav.clear_at(m.point))
		assert(m.jobs.size()==m.targets.size())
	for i in 2:
		for b in t.bands[i]: assert(g.nav.clear_at(b.point))

func walk(id):
	g.action("march/"+str(id))
	for j in 5300:
		advance()
		assert(not g.paused)
		if not g.members.any(func(m):return m.targets): return
	assert(false,"March stalled")

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	assert(t.charted==[false,false,false] and not t.merchant.visible)
	var fresh=g.saves.capture(g)
	var initial=t.seen.duplicate()
	g.center_at(t.GATE)
	advance()
	assert(t.seen==initial)
	g.action("escort")
	var encounters=0
	var reloaded=false
	var intercept=false
	for j in 6300:
		if g.raid.active: preload("res://tests/raid.gd").fight(g)
		advance()
		# Accepting surrender at Fox Hollow can get us past Crow Hill
		# between patrols. Turn east beside the cart to intercept it.
		if not intercept and encounters==1 and t.cart_z< -4260 and not r.active:
			g.order(t.CAMPS[1]+Vector2(-500,300))
			intercept=true
		if j==840:
			assert(t.seen!=initial and t.escorting and t.cart_z<t.START.y)
			reload_game()
		if g.raid.skirmish.phase==g.raid.Skirmish.OFFER: g.action("accept")
		if g.paused:
			if r.active:
				assert(t.battle==encounters and t.at_risk())
				encounters+=1
				assert(not t.bands[t.battle][0].visible)
				r.command(r.first_foe+1)
				g.action("resume")
			else:
				assert(r.result.ends_with("secured") and r.debrief)
				g.action("continue_road")
		if r.active and r.shots and not reloaded:
			reload_game()
			reloaded=true
		if t.legs==1: break
	assert(encounters==2 and reloaded and t.legs==1 and not t.escorting)
	assert(g.market.silver==66 and t.cleared==[true,true])
	reload_game()
	for i in [1,2,0]:
		var before=g.market.silver
		walk(i)
		print("Cache ",i," ",t.opened," at ",g.members[0].point)
		assert(t.opened[i] and g.market.silver==before+t.PAY[i])
		for j in 50: advance()
		assert(g.market.silver==before+t.PAY[i])
	reload_game()
	assert(t.opened.count(true)==3 and g.market.silver==119)
	g.action("escort")
	for j in 6200:
		advance()
		if t.legs==2: break
	assert(not t.escorting and t.legs==2 and g.market.silver==145)
	g.action("escort")
	assert(not t.escorting and g.market.silver==145)
	walk(4)
	assert(g.reached)
	reload_game()
	assert(t.legs==2 and t.opened.count(true)==3 and g.market.silver==145)
	print("PASS both escort legs, two ambushes, field reload, fog, all caches, homecoming and single payouts")
	# Abandon the cart during an ambush. A lost run can be retried.
	scene.load_settlement(fresh,g.saves.prefix)
	bind_game()
	g.action("escort")
	for j in 2000:
		advance()
		if r.active: break
	assert(r.active and t.at_risk())
	g.action("resume")
	g.run=true
	g.order(g.Road.CAMP)
	for j in 2000:
		advance()
		if not r.active: break
	assert(r.plunder>=r.LOOT_TIME and not t.escorting and t.legs==0 and not t.cleared[0])
	assert(r.result=="Escort lost" and g.market.silver==32)
	g.action("resume")
	g.action("escort")
	assert(t.escorting and t.cart_z==t.START.y)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS cargo theft, retreat and retry")
	quit()

