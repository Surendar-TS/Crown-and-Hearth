extends "res://tests/market.gd"
## Round trip on foot. Each job is paid exactly once, including after reload.
func travel(id):
	g.action("march/"+str(id))
	for j in 7700:
		if g.raid.active: preload("res://tests/raid.gd").fight(g)
		g.step(1.0/60)
		if g.raid.skirmish.phase==g.raid.Skirmish.OFFER: g.action("accept")
		if g.paused:
			if r.active: r.command(r.first_foe+1)
			else:
				assert(r.result.ends_with("secured"))
				g.action("march/"+str(id))
				# The second patrol can miss the party after the first skirmish.
				if not g.trail.cleared[1]: g.order(g.trail.CAMPS[1])
			g.action("resume")
		if not g.members.any(func(person):return person.targets) and not r.active: return
	assert(false,"Could not reach waypoint")

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://test_gate_%s_"%Time.get_ticks_usec()
	original=balance()
	var v=g.village
	assert(g.gear.order("wear",3) and g.gear.order("wear",5))
	g.action("village")
	g.action("town/page/3")
	g.action("town/buy/0")
	assert(not v.local and m.silver==32 and w.stock[0]==0)
	g.action("close")
	travel(7)
	assert(v.local and v.visited and v.available(0) and g.trail.cleared.count(true)==2)
	g.action("village")
	g.action("town/ask/0")
	g.action("town/quest/0")
	assert(v.quests[0]==1 and m.silver==32)
	g.action("town/quest/0")
	assert(v.reputation==1 and m.silver==60)
	g.action("town/ask/0")
	g.action("town/quest/0")
	assert(m.silver==60)
	g.action("town/ask/1")
	g.action("town/quest/1")
	g.action("town/quest/1")
	assert(v.quests[1]==1 and g.life.meals==2)
	g.action("town/page/3")
	var sum=m.silver+v.purse
	g.action("town/buy/0")
	g.action("town/sell/0")
	g.action("town/buy/2")
	g.action("town/buy/2")
	assert(balance()==original and v.stock[2]==10 and g.life.meals==4)
	assert(sum==m.silver+v.purse)
	g.action("town/page/0")
	g.action("town/ask/1")
	g.action("town/quest/1")
	assert(v.reputation==2 and g.life.meals==0 and v.price(0,false)==3)
	g.action("town/ask/2")
	g.action("town/quest/2")
	g.action("town/page/1")
	g.action("town/rumour")
	assert(v.rumour and v.quests[2]==1)
	# A fighter who stayed standing may have less HP than a revived one.
	var before_rest=g.members.map(func(p):return p.health)
	g.action("town/bed")
	for i in g.members.size():
		assert(g.members[i].health==minf(100,before_rest[i]+35))
		assert(g.members[i].energy==100 and g.members[i].satiety==100)
	g.action("close")
	reload_game()
	v=g.village
	assert(v.visited and v.local and v.rumour and v.quests==[2,2,1])
	travel(2)
	assert(not v.local and g.trail.opened[2])
	travel(7)
	assert(v.local and v.available(0))
	g.action("village")
	g.action("town/ask/2")
	g.action("town/quest/2")
	assert(v.reputation==3 and v.rank_title()=="Honoured")
	g.action("town/page/2")
	for i in 3:
		var money=m.silver
		g.action("town/forge/"+str(i))
		g.action("town/forge/"+str(i))
		assert(v.upgrades[i] and m.silver==money-v.COST[i]+6)
	assert(g.gear.damage(0)==24 and g.gear.damage(3)==31 and g.gear.reduction(2)==38)
	g.action("town/page/1")
	g.action("town/confirm/2")
	assert(g.members.size()==4)
	g.action("town/hire/2")
	g.action("town/confirm/2")
	assert(g.members.size()==5 and g.TITLES[4]=="Sigrid" and v.in_town(g.members[4].point))
	assert(g.gear.reduction(4)==38 and g.gear.kits[4].weapon==0)
	g.action("close")
	reload_game()
	v=g.village
	assert(v.reputation==3 and v.upgrades==[true,true,true] and m.hires==[2])
	# Check every scheduled walk and overnight restock without waiting in real time.
	var pos=v.people[0].point
	for minute in range(0,1440,3):
		g.clock=(15+minute/60.0)*16
		m.tick(0)
		v.tick(0)
		for villager in v.people: assert(g.nav.clear_at(villager.point))
		if minute==180:
			assert(not v.available(0) and not v.people[0].visible)
			g.action("village/3")
			var money=m.silver
			g.action("town/buy/0")
			assert(m.silver==money)
			g.action("close")
		if minute==900: assert(v.people[0].point==pos)
		if minute==1275: assert(v.people[0].point!=pos and v.available(1) and not v.available(3))
	assert(v.day==1 and v.stock==v.STOCK and v.purse==120)
	g.clock=48*16
	advance(1)
	m.silver=90
	m.action("hire",1)
	m.action("confirm_hire",1)
	m.action("hire",0)
	m.action("confirm_hire",0)
	assert(g.members.size()==6 and m.hires==[2,1] and m.silver==62)
	reload_game()
	assert(g.members.size()==6 and g.TITLES[4]=="Sigrid" and g.TITLES[5]=="Ansel")
	travel(4)
	assert(g.reached and not g.village.local)
	g.gear.who=0
	assert(g.gear.order("wear",0))
	r.begin()
	# Verify forge bonuses separately from any wounds carried home.
	for i in [0,3,4]:
		var base=31 if i==3 else 24
		assert(g.gear.personal_damage(i,g.gear.kits[i].weapon)==base)
		assert(r.power(i)==(roundi(base*0.8) if g.members[i].health<50 else base))
	r.damage(4,100,g.members[4].point)
	assert(g.members[4].health==38)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS village round trip, quests, rumours, rest, trade, schedules, reputation, upgrades, Sigrid, reload and combat")
	quit()
