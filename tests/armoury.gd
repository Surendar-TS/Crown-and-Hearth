extends SceneTree
var scene
var g
var a
var r

func _initialize(): call_deferred("test")

func bind_game():
	g=scene.company
	g.set_physics_process(false)
	r=g.raid
	a=g.gear

func reload_game():
	var before=g.saves.capture(g)
	assert(g.saves.write_slot(g,0))
	var data=g.saves.read_slot(0)
	assert(before==data)
	scene.load_settlement(data,g.saves.prefix)
	bind_game()
	assert(g.saves.capture(g)==before)

func total(id):
	var n=a.rack[id]
	for k in a.kits: n+=k.bag[id]
	return n

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://equipment_test_%s_"%Time.get_ticks_usec()
	assert(a.kits[3].weapon==3 and a.kits[3].bag[1]==1 and a.kits[2].armour==6)
	assert(not a.order("craft",6))
	assert(g.work.stock==[0,0])
	g.work.stock=[3,4]
	assert(a.order("craft",6))
	assert(not a.order("craft",6))
	assert(g.work.spent==[3,4] and g.work.stock==[0,0] and total(6)==2)
	assert(a.order("wear",6) and a.order("wear",5))
	assert(a.kits[0].armour==5 and a.order("store",6))
	assert(not a.order("store",0))
	a.who=1
	assert(a.order("wear",6) and a.order("wear",3))
	assert(not a.kits[1].shield and not a.order("wear",4))
	assert(a.order("wear",2) and a.kits[1].shield)
	assert(a.order("store",3))
	assert(total(6)==2 and total(3)==2 and a.rack[3]==1)
	reload_game()
	assert(g.members[0].vest and a.kits[0].armour==5 and a.rack[3]==1)
	a.who=1
	assert(a.order("wear",3))
	r.enemy_bow=true
	r.begin()
	assert(not a.order("store",6))
	assert(g.members[1].bow.visible and not g.members[1].buckler.visible)
	assert(r.unit(6).bow.visible)
	r.command(5)
	g.paused=false
	for j in 180:
		g.step(1.0/60)
		if r.shots.size()>=2: break
	assert(r.shots.size()>=2 and r.states[3].ammo==7)
	var old=r.models[0].position
	reload_game()
	assert(r.models[0].position.is_equal_approx(old))
	var saved=g.saves.read_slot(0)
	for j in 100: g.step(1.0/60)
	var first=g.saves.capture(g)
	scene.load_settlement(saved,g.saves.prefix)
	bind_game()
	for j in 100: g.step(1.0/60)
	assert(g.saves.capture(g)==first)
	# The leader no longer pursues targets on a companion order.
	# Close on the bowman and strike when in reach.
	var prior=a.rack.duplicate()
	for j in 2400:
		if r.skirmish.phase==r.Skirmish.OFFER: g.action("accept")
		if not r.active: break
		preload("res://tests/raid.gd").fight(g)
		g.step(1.0/60)
	assert(r.result=="Pass secured" and not r.models)
	for id in [1,3,6]: assert(a.rack[id]==prior[id]+1)
	var held=a.rack.duplicate()
	r.finish(true)
	reload_game()
	assert(a.rack==held and a.spoils==[6,1,3])
	r.begin()
	var archer=g.members[3]
	var foe=r.unit(4)
	archer.point=Vector2(0,0)
	foe.point=Vector2(0,-450)
	r.shoot(3,4)
	var hp=foe.health
	foe.point=Vector2(150,-450)
	r.fly(1.0)
	assert(foe.health==hp)
	r.shoot(3,4)
	r.fly(1.0)
	assert(foe.health==hp-r.power(3))
	archer.point=Vector2(225,-500)
	foe.point=Vector2(525,-500)
	var count=r.states[3].ammo
	r.shoot(3,4)
	assert(r.states[3].ammo==count and not r.shots)
	for i in 4: g.members[i].health=100
	r.states[2].guard=true
	r.damage(2,20,g.members[2].point)
	assert(g.members[2].health==93)
	r.damage(0,20,g.members[0].point)
	assert(g.members[0].health==83)
	r.states[3].ammo=0
	r.command(4)
	g.step(1.0/60)
	assert(archer.blade.visible and not archer.bow.visible)
	r.finish(false)
	assert(not a.spoils and held==a.rack)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS crafting, exchange, armour, shields, arrows, cover, mid-flight reload, loot and fallback")
	quit()
