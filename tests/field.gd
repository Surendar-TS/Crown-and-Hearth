extends "res://tests/raid.gd"

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://field_%s_"%Time.get_ticks_usec()
	g.trail.escorting=true
	g.action("field")
	assert(not g.work.panel)
	g.trail.escorting=false
	var start=g.members.map(func(m):return m.point)
	var kits=g.gear.kits.duplicate(true)
	g.military.action("hire")
	g.military.action("pay")
	g.military.soldiers[0].xp=10
	g.military.action("promote")
	g.military.action("hire")
	g.action("field")
	g.action("line/general")
	g.action("line/general")
	assert(g.field.officer()=="Bram")
	g.action("line/lead")
	var a=g.field
	assert(r.active and a.active and g.paused and a.actors.size()==40)
	assert(r.first_guest==5 and r.first_foe==20 and g.military.deployed==[0])
	assert(g.members.size()==4 and g.selected==[1,2,3])
	# Check every order on a live line, including an officer's own tactics.
	for id in a.ORDERS.size():
		a.action("order",id)
		assert(a.lines[0].order==id)
		if id!=a.FREE: assert(a.lines[0].intent==id)
	var first=a.lines[0].start
	var slot=r.unit(first).offset
	g.action("line/order/1")
	g.action("line/handover")
	g.action("line/order/3")
	g.action("line/call")
	assert(a.delegated and a.arrival[0]==-1 and a.lines[0].order==a.HOLD)
	g.action("line/handover")
	g.action("line/rally")
	g.action("line/rally")
	g.action("line/call")
	g._physics_process(1)
	assert(a.elapsed==0 and a.lines[0].spirit==25)
	g.paused=false
	advance(120)
	assert(r.unit(first).offset==slot and a.lines[3].phase==a.WAITING)
	g.action("line/call")
	assert(a.arrival[0]==4.0)
	# Edwin can land a real strike on a field fighter. Save with a bow shot in flight.
	var foe=r.first_foe
	r.unit(foe).point=r.unit(0).point+Vector2.UP*88
	a.rebuild()
	r.player.aim=Vector2.UP
	r.player.impact()
	assert(r.unit(foe).health<100)
	r.states[3].ranged=true
	r.fire_arrow(3,foe,r.unit(3).point.direction_to(r.unit(foe).point))
	g.action("line/handover")
	reload_game()
	a=g.field
	assert(r.shots.size()==1 and a.delegated and a.officer()=="Bram")
	var broken=g.saves.capture(g)
	broken.battle.field.lines[0].start=0
	assert(not a.Check.valid(broken,r.first_guest))
	broken=g.saves.capture(g)
	broken.battle.field.general=0
	assert(not a.Check.valid(broken,r.first_guest))
	r.damage(4,120,r.unit(4).point)
	advance(140)
	assert(not a.delegated and a.lines[3].phase==a.FIGHTING)
	var deployed=a.actors.size()
	g.action("line/call")
	advance(30)
	assert(a.actors.size()==deployed and a.arrival[0]==4.0)
	# A surrounded survivor surrenders while an isolated one scatters.
	for wing in [4,5]:
		for i in range(a.lines[wing].start,a.lines[wing+1].start-1): r.damage(i,300,r.unit(i).point)
	r.unit(a.lines[5].start-1).point=Vector2(2300,0)
	r.unit(a.lines[6].start-1).point=Vector2(-2300,0)
	r.unit(first).health=100
	r.unit(first+1).health=100
	r.unit(first).point=Vector2(2300,-125)
	r.unit(first+1).point=Vector2(2300,125)
	a.rebuild()
	a.command_tick()
	assert(a.lines[4].phase==a.SURRENDERED and a.lines[5].phase==a.ROUTED)
	assert("1 held" in a.report(1) and "1 scattered" in a.report(1))
	reload_game()
	g.action("retreat")
	g.action("withdraw")
	assert(not g.field.active and not r.active and r.debrief)
	assert(g.members.map(func(m):return m.point)==start and g.nav==g.road.nav)
	assert(g.gear.kits==kits and g.military.soldiers[0].hp<100 and g.military.soldiers[1].hp==100)
	assert(g.clock==0 and g.life.meals==2 and "scattered" in r.report)
	g.action("resume")
	g.action("field")
	g.action("line/size/3")
	g.action("line/delegate")
	advance(5)
	reload_game()
	a=g.field
	assert(a.actors.size()==500 and a.delegated and a.lines[0].intent==a.WALL)
	a.summon(1)
	advance(255)
	for i in range(250,500): r.damage(i,200,r.unit(i).point)
	advance(20)
	assert(r.result=="Meadow won" and not a.active and g.career.records[0].wins==1)
	reload_game()
	assert(g.military.soldiers[0].xp>=20 and "250 down" in r.skirmish.summary)
	r.begin(true)
	assert(r.duel and r.foes.size()==1 and r.first_foe==4)
	r.finish(true)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS field deployment, strike, formation authority, orders, reserve, morale, saves, injuries and camp return")
	quit()
