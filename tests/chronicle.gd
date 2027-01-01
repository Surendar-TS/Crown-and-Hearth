extends "res://tests/northgate.gd"
## No gifts, grants of stock, wins or clock edits. A civilian to the crown.
var c

func bind_game():
	super.bind_game()
	c=g.village.chronicle

func start():
	scene=load("res://demo.tscn").instantiate()
	root.add_child(scene)
	scene.company.saves.prefix="user://test_chronicle_%s_"%Time.get_ticks_usec()
	scene.ui.title.activate(scene.ui,"room")
	bind_game()

func play(tab,ops):
	if w.panel!="chronicle": g.action("chronicle")
	g.action("life/tab/"+str(tab))
	for op in ops.split(" "):
		g.action("life/"+op)
		assert(m.silver>=0)
		assert(c.valid(g.village.capture().chronicle,m.day()))

func test():
	start()
	play(1,"visit pupil")
	play(4,"relief relief")
	assert(c.court.relief==1 and c.town.stores==1)
	play(0,"scout evening enter step21 step14 step7 step0 step1 step2")
	assert(c.watch.pos==1) # Crates block the direct path.
	play(0,"step0 step7 step14 step21 step28 step29 step30")
	assert(c.watch.pos==29)
	play(0,"leave lift side step13 take restore")
	assert(c.watch.closed and not c.watch.marked)
	play(1,"morning visit court teach")
	play(4,"relief")
	play(0,"scout lift evening side step13 step12 step11 step4 copy leave report")
	assert(c.watch.cases==1 and c.home.courtship==0)
	reload_game()
	play(1,"morning visit teach")
	play(4,"relief")
	play(3,"grant well market")
	assert(c.town.land and c.town.stores==3)
	play(2,"buy")
	assert(c.deeds[0].owned)
	play(1,"morning visit marry share teach adopt")
	assert(c.home.spouse==0 and c.home.training==4 and c.home.child>=0)
	play(2,"sell")
	assert(c.deeds[0].owned)
	play(4,"relief morning relief")
	play(3,"elect")
	assert(c.town.reeve and c.town.families==2)
	play(5,"charter help help")
	assert(c.court.lord and c.court.heard==1 and c.town.fund==0)
	play(6,"rule")
	assert(not c.court.crown)
	play(6,"morning rule compact oaths heir2 review")
	assert(c.court.crown and c.court.compact and c.confirm)
	reload_game()
	play(6,"retire")
	assert(c.court.generation==1)
	play(5,"roads dues")
	assert(c.town.roads and c.town.dues==0)
	play(2,"lot/1 credit sell")
	assert(c.deeds[1].debt==13 and c.deeds[1].owned)
	play(6,"review retire")
	assert(g.TITLES[0]=="Robin" and c.court.generation==2 and c.court.crown)
	assert(c.deeds[1].debt==13)
	assert(c.home.training==0 and c.home.spouse== -1 and c.home.child>=0)
	assert(g.career.records[0].skills[g.career.BUILD]>=24)
	reload_game()
	play(3,"morning morning morning morning morning morning")
	assert(c.town.families<2 and not c.court.crown and c.court.lord)
	var bad=g.village.capture().duplicate(true)
	bad.chronicle.court.crown=true
	bad.chronicle.court.lord=false
	assert(not g.village.valid(bad))
	bad=g.village.capture().duplicate(true)
	bad.chronicle.deeds[2].staff=true
	assert(not g.village.valid(bad))
	print("PASS civilian election, charter, household, succession, shortages, saves and validation")
	quit()
