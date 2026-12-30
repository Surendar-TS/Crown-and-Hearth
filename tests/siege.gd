extends "res://tests/raid.gd"

func start(role,cost):
	for op in ["field","line/sieges","line/provisions/"+str(cost),"line/"+role]: g.action(op)

func check_save():
	var data=g.saves.capture(g)
	var check=g.field.Check
	assert(check.valid(data,r.first_guest))
	var a=data.battle.field
	for key in ["gate","meals","held","swing","ram"]:
		var old=a.siege[key]
		a.siege[key]=-1
		assert(not check.valid(data,r.first_guest))
		a.siege[key]=old
	var side=g.field.siege.defender()
	a.arrival[side]=3
	assert(not check.valid(data,r.first_guest))
	a.arrival[side]=20.0
	data.units[0].point=Vector2(340,0)
	assert(not check.valid(data,r.first_guest))
	reload_game()

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://thornwatch_%s_"%Time.get_ticks_usec()
	var home=g.members.map(func(m):return m.point)
	var camp=g.focus
	for op in ["field","line/summons","line/swear","line/muster","line/sieges"]: g.action(op)
	g.life.meals=0
	g.action("line/assault")
	assert(not r.active and g.field.siege==null)
	g.life.meals=2
	g.action("line/provisions/2")
	g.action("line/assault")
	g.action("line/assault")
	var a=g.field
	var s=a.siege
	assert(g.paused and g.life.meals==0 and g.fealty.muster==20 and not g.fealty.serving)
	assert(s.damage()==30 and s.gate==100 and a.arrival==[-1.0,20.0])
	assert(not a.clear_at(Vector2.ZERO) and not a.visible_line(Vector2(0,180),Vector2(0,-180)))
	assert(not r.in_range(Vector2(150,180),Vector2(150,-180),750))
	assert(a.clear_at(a.free_slot(Vector2.ZERO,[])))
	# Stop the escort and keep Edwin and the companions at the rear.
	for j in 3:
		a.action("select",j)
		a.action("order",a.RETREAT)
	for m in g.members: m.point.y=1700
	advance(180)
	var stopped=s.ram
	advance(60)
	assert(not s.escorted(a) and s.ram==stopped and stopped>s.STOP and s.gate==100)
	for j in 3:
		a.action("select",j)
		a.action("order",a.ADVANCE)
	g.action("line/call")
	while r.active and s.gate==100 and a.elapsed<20: advance(6)
	advance(25)
	assert(s.gate>0 and s.gate<100 and s.swing>0 and a.lines[3].phase==a.FIGHTING)
	check_save()
	a=g.field
	s=a.siege
	assert(s.gate>0 and g.life.meals==0)
	while r.active and a.elapsed<21: advance(6)
	assert(not s.gate and a.clear_at(Vector2.ZERO))
	assert(a.visible_line(Vector2(0,350),Vector2(0,-350)))
	assert(not a.visible_line(Vector2(0,140),Vector2(500,-140)))
	assert(not a.clear_at(Vector2(300,0)))
	assert(a.lines[7].phase==a.FIGHTING and s.captain()=="Torsten")
	assert(a.actors.slice(r.first_guest,20).any(func(m):return m.point.y<0))
	check_save()
	a=g.field
	s=a.siege
	# Isolate control of the standard. Equal numbers erase capture progress.
	for i in a.actors.size():
		var m=a.actors[i]
		m.point=Vector2(0,1500 if i<20 else -1500)
	a.actors[0].point=s.standard()
	var opponent=a.lines[7].start
	assert(a.actors[opponent].health>0)
	a.rebuild()
	for i in 10: s.tick(a)
	assert(s.held==0.5)
	a.actors[opponent].point=s.standard()
	a.rebuild()
	s.tick(a)
	assert(s.held==0)
	a.actors[opponent].point.y=-1500
	a.rebuild()
	for i in 30: s.tick(a)
	assert(s.held==1.5)
	reload_game()
	assert(g.field.siege.held==1.5)
	advance(160)
	assert(not r.active and r.result=="Thornwatch taken" and "Torsten arrived" in g.field.siege_report)
	assert(g.members.map(func(m):return m.point)==home and g.focus==camp)
	assert("Thornwatch Gate" in g.career.records[1].log[0][1])
	assert(g.fealty.muster==20 and g.fealty.answered==0 and not g.field.siege)
	reload_game()
	assert("2 meals spent" in g.field.siege_report)
	g.action("resume")
	g.life.meals=2
	g.market.enlist(2,Vector2(340,0))
	g.market.enlist(0,Vector2(-310,0))
	g.military.action("hire")
	g.military.action("pay")
	start("defend",2)
	a=g.field
	assert(r.first_guest==7 and a.siege.gate==150 and a.siege.damage()==20)
	assert(a.siege.captain()=="Harland" and a.lines[3].phase==a.WAITING)
	for op in ["select/3","order/1","rally","call","handover","handover"]: g.action("line/"+op)
	assert(a.commands(2) and not a.commands(3) and a.lines[3].order==a.ADVANCE and a.rally_at==0)
	advance(1150)
	assert(a.lines[3].phase==a.WAITING and a.siege.gate==30)
	check_save()
	a=g.field
	advance(70)
	assert(a.siege.gate==10 and a.lines[3].phase==a.FIGHTING and not a.commands(3))
	assert(a.lines[3].alive==a.lines[3].count and a.arrival[0]==20)
	advance(150)
	assert(not a.siege.gate)
	# At the horn the standard matters even if the assault has more survivors.
	a.elapsed=60
	a.tally=[1,16]
	a.check_end()
	assert(not r.active and r.result=="Thornwatch held" and "Harland arrived" in a.siege_report)
	assert(g.life.meals==0 and not g.military.actors and not g.fealty.serving)
	g.action("resume")
	g.life.meals=1
	start("defend",1)
	assert(a.siege.gate==100)
	g.action("retreat")
	g.action("withdraw")
	assert(g.life.meals==0 and "en route" in a.siege_report)
	g.action("resume")
	g.action("field")
	g.action("line/lead")
	assert(not a.siege and not a.siege_report and a.clear_at(Vector2.ZERO) and a.commands(3))
	assert(a.arrival==[-1.0,-1.0])
	r.finish(false)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS siege costs, escort, collision, breach, capture, relief, authority, saves, horn and camp return")
	quit()
