extends "res://tests/settlement.gd"

const PLOT=Vector2(1050,500)

func make_site(kind):
	w.preview(kind)
	assert(w.place(PLOT),"Could not place "+w.RECIPES[kind].name)
	return w.sites.back()

func remove_site():
	if w.panel!="build": g.action("build")
	var n=w.sites.size()
	g.action("works/remove")
	assert(w.sites.size()==n and w.confirm_remove)
	g.action("works/remove")
	assert(w.sites.size()==n)
	g.action("works/confirm")
	assert(w.sites.size()==n-1 and not w.confirm_remove)
	assert(g.nav.clear_at(PLOT))

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://test_foundations_%s_"%Time.get_ticks_usec()
	g.action("gait")
	g.roster([0,1])
	w.command(w.resources[0])
	g.roster([2,3])
	w.command(w.resources.filter(func(t):return t.kind==1)[0])
	advance(23)
	assert(w.stock==[8,6] and w.depleted.size()==2)
	g.roster([0,1,2])
	g.action("role/0/6",true)
	g.action("role/3/7")
	w.goals=[2,2]
	for i in 1200:
		advance(1.0/60)
		if g.members.any(func(m):return m.current!=null and m.current.kind>=7): break
	assert(g.members.any(func(m):return m.current!=null and m.current.kind>=7))
	roundtrip()
	advance(18)
	assert(w.refined==[2,2] and w.stock==[6,4] and w.spent==[2,2])
	assert(g.career.records[3].skills[5]>0)
	g.action("all")
	g.halt()
	var tree=w.resources[0]
	var stone=w.depleted.filter(func(t):return t.kind==1)[0]
	g.clock=tree.regrow-0.1
	g.paused=true
	g._physics_process(1)
	assert(tree.left==0 and tree.mesh.has_meta("felled"))
	g.paused=false
	advance(0.2)
	assert(tree.left==8 and tree.trunk.visible and not tree.mesh.has_meta("felled"))
	assert(stone.left==0 and w.renewed==[8,0])
	g.clock=stone.regrow-0.1
	advance(0.2)
	assert(stone.left==6 and stone.mesh.scale.y==1.0 and w.renewed==[8,6])
	assert(not w.depleted)
	# Production spends delivered goods only on completion. Cancelling is free.
	g.roster([0])
	g.action("build")
	g.action("works/make/0")
	g.halt()
	assert(w.stock==[6,4] and w.refined==[2,2])
	g.action("all")
	var store=make_site(0)
	advance(16)
	assert(store.tier==1 and w.depots.size()==2)
	g.action("build")
	g.action("works/construct")
	assert(store.done and w.refined==[2,2])
	w.refined=[9,7]
	g.action("works/construct")
	assert(not store.done and w.refined==[6,5] and store.mesh.get_node("Finish").visible)
	advance(1.5)
	assert(store.progress>0 and store.progress<1)
	g.halt()
	var progress=store.progress
	roundtrip()
	store=w.sites[0]
	assert(store.progress==progress and store.tier==1 and w.depots.size()==2)
	g.action("build")
	g.action("works/construct")
	advance(12)
	assert(store.done and store.tier==2 and w.refined==[6,5] and w.batch_time()==3)
	g.action("works/construct")
	advance(12)
	assert(store.tier==3 and w.depots.size()==2 and w.batch_time()==2)
	assert(store.mesh.has_node("Tier3") and w.refined==[1,1])
	g.action("works/construct")
	assert(store.done and store.tier==3)
	g.roster([0])
	g.members[0].goods=[1,0]
	w.command(store.service)
	w.command(life.hearth,true)
	g.action("works/remove")
	g.action("works/back")
	assert(w.sites.size()==1)
	remove_site()
	assert(w.depots.size()==1 and w.completed==0 and w.batch_time()==4)
	assert(w.stock==[3,2] and w.refined==[5,4])
	assert(g.members[0].jobs==[life.hearth] and g.members[0].route)
	g.action("all")
	g.halt()
	roundtrip()
	assert(w.sites.is_empty() and w.stock==[3,2])
	# Rebuild on the same plot. Each service must disappear with its building.
	w.stock=[70,70]
	w.refined=[70,70]
	g.order(Vector2.ZERO)
	advance(16)
	for kind in [1,2,3,4]:
		var t=make_site(kind)
		w.complete(t)
		g.action("build")
		for tier in [2,3]:
			g.action("works/construct")
			assert(not t.done)
			w.complete(t)
			assert(t.tier==tier and t.done)
			match kind:
				1: assert(t.mesh.get_node("Lamp").omni_range==345+155*(tier-1))
				2: assert(life.capacity()==tier+2 and life.beds.size()==2)
				3: assert(t.service.healing==3+2*(tier-1))
				4: assert(g.market.closing()==20+tier)
		g.halt()
		if kind==3:
			g.roster([0])
			g.members[0].energy=4
			w.command(t.service)
			advance(14)
			assert(g.members[0].current==t.service)
		remove_site()
		assert(g.members[0].current==null and g.members[0].rig.visible)
		assert(life.capacity()==1 and g.market.closing()==18 and g.market.stall==null)
		g.action("all")
		if kind==3:
			g.order(Vector2.ZERO)
			advance(16)
	var unfinished=make_site(2)
	assert(not unfinished.done)
	remove_site()
	assert(g.members.all(func(m):return not m.jobs and not m.targets))
	var data=g.saves.capture(g)
	assert(g.saves.valid_camp(data))
	data.sites.append({"pos":PLOT,"turn":0,"recipe":0,"progress":0.5,"tier":3})
	assert(not g.saves.valid_camp(data))
	data.sites.clear()
	data.materials.goals[0]=-1
	assert(not g.saves.valid_camp(data))
	data.materials.goals[0]=2
	data.regrowth[0]=INF
	assert(not g.saves.valid_camp(data))
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS renewal, work limits, processing and upgrade reloads, all tiers, demolition, queues and rebuilding")
	quit()
