extends SceneTree
var scene
var g
var w
var life
func _initialize(): call_deferred("test")

func bind_game():
	g=scene.company
	g.set_physics_process(false)
	w=g.work
	life=g.life

func advance(seconds):
	for j in roundi(seconds*60):
		g.step(1.0/60)
		for m in g.members:
			assert(m.jobs.size()==m.targets.size())
			assert(g.nav.clear_at(m.point))
		for b in life.beds: assert(life.vacancies(b)>=0)

func roundtrip():
	var before=g.saves.capture(g)
	assert(g.saves.write_slot(g,0))
	var data=g.saves.read_slot(0)
	assert(data==before)
	scene.load_settlement(data,g.saves.prefix)
	bind_game()
	assert(g.saves.capture(g)==before)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://test_settlement_"
	g.action("gait")
	g.roster([0,1])
	w.command(w.resources[0])
	g.roster([2,3])
	w.command(w.resources.filter(func(t):return t.kind==1)[0])
	advance(4)
	roundtrip()
	advance(16)
	assert(w.stock==[8,6])
	g.roster([0])
	w.preview(2)
	assert(w.place(Vector2(1050,500)))
	g.groups[5]=[0,1]
	g.roster([1])
	g.members[1].energy=10
	life.rest(g.members[1])
	g.roster([2])
	w.command(life.hearth)
	g.order(Vector2(600,100),true)
	life.assign(g.members[3],4)
	advance(4)
	assert(w.sites[0].progress>0 and w.sites[0].progress<1)
	assert(g.members[1].current==life.beds[0] and life.vacancies(life.beds[0])==0)
	assert(g.members[2].current==life.hearth)
	g.paused=true
	g.rate=3
	g.center_at(Vector2(1000,450))
	roundtrip()
	var time=g.clock
	g._physics_process(1.0)
	assert(g.clock==time)
	g.paused=false
	advance(16)
	assert(life.meals==5 and life.food>4 and life.capacity()==3)
	assert(w.spent==[8,4] and w.stock==[0,2])
	g.action("all")
	g.halt()
	for m in g.members: m.energy=8
	for m in g.members: life.rest(m)
	assert(g.members[3].targets.is_empty())
	advance(8)
	assert(g.members[2].current==life.beds[1])
	roundtrip()
	advance(34)
	assert(g.members[0].energy>92)
	g.members[0].satiety=12
	var meals=life.meals
	advance(1)
	assert(g.members[0].satiety>70 and life.meals==meals-1)
	life.assign(g.members[0],1)
	life.assign(g.members[1],2)
	life.assign(g.members[2],4)
	life.assign(g.members[3],5)
	advance(6)
	assert(w.title(g.members[3])=="Sleeping")
	advance(56)
	assert(w.stock[0]>=8 and w.stock[1]>=8 and life.meals>=12)
	g.halt()
	g.roster([1])
	w.preview(3)
	w.quarter=1
	var placed=false
	for pos in [Vector2(650,475),Vector2(1425,575),Vector2(-625,-425),Vector2(637,-1075)]:
		if w.valid_site(pos):
			placed=w.place(pos)
			break
	assert(placed)
	g.halt()
	life.assign(g.members[1],3)
	advance(24)
	assert(life.capacity()==4)
	g.members[1].energy=5
	w.command(life.beds.back())
	advance(3)
	assert(g.members[1].current==life.beds.back())
	roundtrip()
	g.halt()
	assert(life.vacancies(life.beds.back())==1)
	g.action("all")
	g.halt()
	var start=g.clock
	advance(385)
	assert(g.clock-start>384 and life.patches.all(func(t):return t.left==6))
	var broken=FileAccess.open(g.saves.path(0),FileAccess.WRITE)
	broken.store_string("broken slot")
	broken.close()
	assert(g.saves.read_slot(0)==null)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS mid-task reloads, food, jobs, clock, reservations, houses, cots and corrupt slot rejection")
	quit()
