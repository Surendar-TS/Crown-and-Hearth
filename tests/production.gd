extends "res://tests/settlement.gd"

const PLOTS=[Vector2(1025,500),Vector2(625,125),Vector2(1075,125),Vector2(650,925),Vector2(1550,-300),Vector2(700,-1075)]

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://test_production_%s_"%Time.get_ticks_usec()
	g.action("gait")
	w.stock=[30,25]
	for i in PLOTS.size():
		w.preview([5,6,7,8,9,5][i])
		assert(w.place(PLOTS[i]),"Placement "+str(i))
		if i==0:
			assert(not g.production.stations.has(PLOTS[i]))
			advance(18)
			assert(w.sites[0].done)
		else:
			g.halt()
			w.complete(w.sites[i])
	assert(g.production.stations.size()==7 and w.stock==[7,13])
	var meals=life.meals
	var armour=g.gear.rack[5]
	for m in g.members: m.satiety=100
	g.action("production")
	for i in 4: g.action("batch/crew/"+str(i))
	# A job without its input must wait without blocking the rest of the queue.
	g.action("batch/add/3")
	advance(2)
	assert(g.production.active().is_empty())
	g.production.orders=[1,1,2,2,1,2,4,2,1]
	advance(1.1)
	assert(g.production.active().size()==3)
	g.action("batch/less/0")
	assert(g.production.orders[0]==1)
	advance(13)
	assert(w.sites[0].crop==0 and w.sites[0].due>g.clock)
	assert(w.sites[0].mesh.get_node("Seedlings").visible)
	assert(w.sites[3].due>g.clock)
	g.paused=true
	roundtrip()
	var now=g.clock
	g._physics_process(5.0)
	assert(g.clock==now)
	g.paused=false
	advance(115)
	assert(w.sites[0].crop==-1 and w.sites[5].crop==-1)
	advance(52)
	assert(g.production.orders.max()==0)
	assert(g.production.goods==[0,1,0,0,0,0])
	assert(life.meals==meals+21 and g.gear.rack[5]==armour+1)
	roundtrip()
	# Upgrade every new service, checking its job is still registered only once.
	g.action("all")
	g.halt()
	w.refined=[50,50]
	g.action("build")
	for i in 5:
		w.site_index=i
		var site=w.sites[i]
		var entries=g.production.tasks.size()
		for tier in [2,3]:
			g.action("works/construct")
			assert(not site.done and g.production.stations.has(site.pos))
			w.complete(site)
			assert(site.tier==tier and g.production.tasks.size()==entries)
			if site.recipe==5:
				assert(g.production.hours(5,tier)==8-tier)
			elif site.recipe==8:
				assert(g.production.hours(8,tier)==8-tier*2)
			else:
				for task in g.production.tasks:
					if task.pos!=site.pos: continue
					var base=g.production.JOBS[task.kind-g.production.FIRST].time
					assert(is_equal_approx(g.production.duration(task),base*(1.2-tier*0.2)))
	g.halt()
	roundtrip()
	g.action("production")
	for i in 4: g.action("batch/crew/"+str(i))
	g.production.orders[2]=2
	g.production.goods[0]=2
	for m in g.members: m.energy=100
	for i in 160:
		advance(0.1)
		if g.members.any(func(m):return w.title(m)=="Milling"): break
	assert(g.members.any(func(m):return w.title(m)=="Milling"))
	roundtrip()
	var damaged=g.saves.capture(g)
	var busy=damaged.units.filter(func(u):return u.task and u.task[0]==g.production.FIRST+2)[0]
	busy.task[1]=PLOTS[2]
	assert(not g.saves.valid_camp(damaged))
	w.demolish(w.sites[1])
	assert(g.production.active().is_empty() and g.production.goods[0]==2)
	assert(g.production.orders[2]==2 and not g.production.stations.has(PLOTS[1]))
	var data=g.saves.capture(g)
	assert(g.production.valid(data.production))
	data.production.orders[2]=100
	assert(not g.production.valid(data.production))
	data.sites[0].crop=0
	assert(not g.saves.valid_camp(data))
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS field growth, hunting cooldown, crew reservations, meals, leather armour, reload and demolition")
	quit()
