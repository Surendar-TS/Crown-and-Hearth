extends SceneTree
var scene
var g
var m
var w
var r
var original=[0,0]

func _initialize(): call_deferred("test")

func bind_game():
	g=scene.company
	g.set_physics_process(false)
	m=g.market
	w=g.work
	r=g.raid

func balance():
	var total=[0,0]
	for res in w.resources: total[res.kind]+=res.left
	for k in 2:
		total[k]+=w.spent[k]+w.stock[k]+m.exports[k]-m.imports[k]
		for person in g.members: total[k]+=person.goods[k]
	return total

func advance(n):
	for j in n:
		g.step(1.0/60)
		for person in g.members:
			assert(g.nav.clear_at(person.point))
			assert(person.jobs.size()==person.targets.size())
	assert(original==balance())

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
	g.saves.prefix="user://test_market_%s_"%Time.get_ticks_usec()
	original=balance()
	assert(m.is_open() and m.silver==32 and m.vendor==0)
	var money=m.silver+m.funds
	m.action("buy",0)
	assert(w.stock==[1,0] and m.silver==28 and m.goods[0]==11)
	m.action("sell",0)
	m.action("sell",0)
	assert(w.stock==[0,0] and m.silver==30 and m.funds+m.silver==money)
	m.action("sell",3)
	assert(m.silver==30 and g.gear.kits[0].weapon==0)
	m.action("buy",3)
	assert(g.gear.rack[0]==1 and m.silver==10)
	m.action("buy",9)
	assert(m.silver==10 and m.goods[9]==1)
	m.action("sell",3)
	m.action("sell",6)
	assert(m.silver==30 and g.gear.rack[3]==0)
	m.action("sign",0)
	m.action("deliver",0)
	assert(m.orders[0]==1)
	m.action("hire",1)
	assert(g.members.size()==4)
	m.action("confirm_hire",1)
	assert(g.TITLES[4]=="Ansel" and g.gear.kits[4].armour==6 and m.silver==2)
	m.action("hire",0)
	m.action("confirm_hire",0)
	assert(g.members.size()==5)
	reload_game()
	g.action("all")
	g.action("gait")
	w.command(w.resources[0])
	advance(60*23)
	assert(w.stock[0]==8)
	m.action("deliver",0)
	m.action("deliver",0)
	assert(m.silver==23 and w.stock[0]==3 and m.orders[0]==2)
	m.action("sell",2)
	m.action("hire",0)
	m.action("confirm_hire",0)
	m.action("confirm_hire",0)
	assert(g.members.size()==6 and m.hires==[1,0] and m.silver==1)
	assert(g.TITLES[5]=="Rowan" and g.gear.kits[5].weapon==3)
	g.action("all")
	assert(g.selected.size()==6)
	g.form=1
	g.order(Vector2(20,450))
	advance(60*20)
	assert(g.members.all(func(p):return not p.targets))
	g.form=0
	g.groups[7]=[4,5]
	w.command(w.resources.filter(func(t):return t.kind==1)[0])
	advance(60*22)
	w.command(w.resources.filter(func(t):return t.kind==0 and t.left>0)[0])
	advance(60*23)
	assert(w.stock==[11,6])
	w.preview(4)
	w.quarter=1
	assert(w.place(Vector2(1050,500)))
	reload_game()
	assert(g.groups[7]==[4,5] and w.stock==[6,4])
	advance(60*18)
	assert(m.stall and m.stall.done and g.life.capacity()==1)
	assert(m.closing()==21 and m.price(9,true)==29 and m.price(9,false)==18)
	w.preview(4)
	assert(w.recipe==-1)
	m.action("sign",1)
	g.clock=10*16
	advance(2)
	assert(m.is_open() and m.orders[1]==1)
	g.clock=12*16
	advance(2)
	assert(m.orders[1]==3 and not m.is_open())
	var purse=m.silver
	m.action("sell",1)
	assert(m.silver==purse)
	g.clock=23*16
	advance(2)
	assert(m.is_open() and m.vendor==1 and m.orders==[0,0,0] and m.funds==100)
	reload_game()
	assert(m.stall and m.vendor==1 and m.hires==[1,0] and g.members.size()==6)
	r.enemy_bow=true
	r.begin()
	assert(not m.trader.visible and r.first_foe==6 and r.states.size()==9 and r.is_archer(8))
	g.paused=false
	r.command(7)
	for j in 1000:
		g.step(1.0/60)
		if r.shots: break
	assert(r.shots and r.active)
	reload_game()
	assert(r.shots and r.unit(5)==g.members[5] and r.unit(6)==r.foes[0])
	for j in 3000:
		g.step(1.0/60)
		if r.skirmish.phase==r.Skirmish.OFFER: g.action("accept")
		if not r.active: break
	assert(not r.active and m.trader.visible and balance()==original)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS silver, finite stock, transfers, contracts, hires, formation, marketplace, six-person raid and reload")
	quit()
