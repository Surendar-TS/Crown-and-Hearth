extends "res://tests/raid.gd"

func take_post():
	var s=g.service
	for frame in 420:
		var v=(s.post-r.unit(0).point).rotated(g.orbit)
		r.player.keys.clear()
		if v.length()>105:
			if absf(v.x)>55: r.player.keys[KEY_D if v.x>0 else KEY_A]=true
			if absf(v.y)>55: r.player.keys[KEY_S if v.y>0 else KEY_W]=true
		g.step(1.0/60)
		if s.held>=s.HOLD_TIME: return
	assert(false,"Failed to reach and hold the standard")

func win():
	for i in range(r.first_foe,r.states.size()): r.damage(i,300,r.unit(i).point)
	advance(1)
	assert(not r.active)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://service_%s_"%Time.get_ticks_usec()
	var s=g.service
	var a=g.military
	var start=g.members.map(func(m): return m.point)
	var meals=g.life.meals
	s.sign_contract(s.CAPTAIN)
	assert(not r.active)
	g.trail.escorting=true
	s.sign_contract(s.SOLDIER)
	assert(not r.active)
	g.trail.escorting=false
	a.action("hire")
	a.action("pay")
	var soldiers=a.soldiers.duplicate(true)
	var silver=g.market.silver
	r.skirmish.group=r.Skirmish.SCOUTS
	s.sign_contract(s.SOLDIER)
	assert(g.paused and r.first_guest==4 and r.first_foe==7 and r.foes.size()==5)
	assert(r.title(4)=="Lord Harland" and r.is_archer(6) and s.home==start)
	assert(not a.actors and r.skirmish.morale()==100 and not s.entrusted())
	s.command(a.HOLD)
	a.command(0,a.HOLD)
	g.roster([4,5,6])
	assert(not g.selected and a.orders==[0,0])
	g.action("all")
	assert(s.order==a.ADVANCE and not r.states[5].guard)
	var malformed=s.capture().duplicate(true)
	malformed.order=a.HOLD
	assert(not s.valid(malformed,r.capture(),g.trail.capture(),4))
	malformed.order=a.ADVANCE
	malformed.actors.pop_back()
	assert(not s.valid(malformed,r.capture(),g.trail.capture(),4))
	r.unit(0).point=s.post
	g._physics_process(1.0)
	assert(s.held==0)
	advance(20)
	assert(s.held>0)
	r.unit(0).point=Vector2(0,75)
	advance(1)
	assert(s.held==0)
	r.unit(0).point=s.post
	advance(30)
	var partial=s.held
	r.fire_arrow(6,7,Vector2.UP)
	reload_game()
	s=g.service
	assert(s.held==partial and r.shots.back().owner==6 and r.shots.back().target==7)
	assert(s.role==s.SOLDIER and not g.military.actors)
	take_post()
	for i in [7,8,9]: r.damage(i,300,r.unit(i).point)
	advance(1)
	assert(r.skirmish.pending())
	reload_game()
	g.action("accept")
	s=g.service
	assert(s.trust==1 and s.fulfilled==1 and s.earnings==12 and g.market.silver==silver+12)
	assert(g.members.map(func(m):return m.point)==start and g.military.soldiers==soldiers)
	assert(not s.actors and not s.role and not g.gear.spoils and g.life.meals==meals)
	r.finish(true)
	g.action("accept")
	assert(g.market.silver==silver+12)
	reload_game()
	s=g.service
	s.sign_contract(s.CAPTAIN)
	assert(r.first_guest==5 and r.first_foe==8 and not s.entrusted())
	g.action("tactic/0/2")
	g.action("detachment/2")
	assert(r.states[4].guard and not r.states[6].guard)
	take_post()
	win()
	assert(s.trust==2 and s.earnings==32 and g.market.silver==silver+32)
	assert(g.military.soldiers[0].xp>=10)
	# At two trust, service as captain no longer requires a personal unit.
	g.military.action("assign",-1)
	s.sign_contract(s.CAPTAIN)
	assert(s.entrusted() and r.first_guest==4 and not g.military.actors)
	take_post()
	win()
	assert(s.trust==3 and s.earnings==52)
	# A battlefield loss still costs trust even after completing the hold.
	s.sign_contract(s.SOLDIER)
	take_post()
	for i in r.first_foe: r.damage(i,300,r.unit(i).point)
	advance(1)
	assert(r.result=="Service lost" and s.trust==2 and s.earnings==52)
	g.military.action("assign",0)
	g.market.enlist(2,Vector2(320,0))
	g.market.enlist(0,Vector2(-340,0))
	s.sign_contract(s.CAPTAIN)
	assert(s.entrusted() and r.first_guest==7 and r.first_foe==10)
	g.action("detachment/2")
	assert(r.states[8].guard and r.states[9].guard and not r.states[7].guard and not r.states[6].guard)
	g.action("tactic/0/1")
	r.command(14)
	assert(r.states[5].lock==14 and r.states[9].lock==-1 and r.states[8].guard)
	r.damage(7,300,r.unit(7).point)
	reload_game()
	s=g.service
	assert(s.entrusted() and s.order==2 and r.unit(7).health==0 and r.states[8].guard)
	assert(g.military.orders[0]==1 and r.states[5].lock==14)
	g.action("detachment/0")
	assert(not r.states[8].guard)
	g.military.action("assign",-1)
	assert(g.military.soldiers[0].unit==0)
	win()
	assert(r.result=="Order missed" and s.trust==1 and s.earnings==52)
	s.sign_contract(s.SOLDIER)
	g.action("retreat")
	g.action("withdraw")
	assert(s.trust==0 and s.fulfilled==3 and g.market.silver==silver+52 and g.life.meals==meals)
	assert(r.result=="Service abandoned" and not s.actors and not g.gear.spoils)
	r.begin()
	assert(r.foes.size()==2 and r.first_foe==7 and not s.role)
	win()
	assert(g.gear.spoils.size()==2 and s.earnings==52)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS service eligibility, orders, household, authority, mid-order save, pay, trust, missed order, withdrawal and camp return")
	quit()
