extends "res://tests/fealty.gd"

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://test_spurs_%s_"%Time.get_ticks_usec()
	briefing()
	for op in ["swear","size/0","muster","answer"]: g.action("line/"+op)
	victory()
	assert(g.fealty.victories==1)
	g.action("resume")
	g.action("passage")
	g.action("march/7")
	for i in 6200:
		g.step(1.0/60)
		if g.village.river.ready(): break
	assert(g.village.river.ready())
	g.action("chronicle")
	for op in ["tab/4","harland","drill","morning","drill","knight"]: g.action("life/"+op)
	assert(not g.village.chronicle.court.knight)
	for op in ["morning","drill","knight","release","tab/3","grant"]: g.action("life/"+op)
	assert(g.village.chronicle.court.knight and g.village.chronicle.town.land)
	for op in ["well","market","food","morning","civic","join","civic","morning","elect","tab/5","charter","aid","aid"]: g.action("life/"+op)
	assert(g.village.chronicle.court.lord and g.fealty.answered==2)
	reload_game()
	assert(g.fealty.victories==1 and g.fealty.sworn and not g.fealty.defending())
	print("PASS feudal campaign, squire drills, knighthood, release and free land")
	quit()
