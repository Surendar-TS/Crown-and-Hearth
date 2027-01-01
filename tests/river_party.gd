extends "res://tests/market.gd"
## Start with four founders and take the peaceful road both ways.
func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://river_group_"+str(Time.get_ticks_usec())
	g.action("passage")
	g.action("march/7")
	for i in 6200:
		g.step(1.0/60)
		if g.village.river.ready(): break
	assert(g.village.river.ready() and not r.active)
	g.action("village/6")
	for op in ["flood","ferry","letter","cross"]:
		g.action("town/"+op)
	assert(g.village.river.away)
	reload_game()
	assert(g.village.river.away and g.members.size()==4 and g.village.river.letter)
	g.action("town/return")
	g.action("close")
	g.action("march/4")
	for i in 6200:
		g.step(1.0/60)
		if g.inside==4: break
	assert(g.inside==4 and m.silver==26 and not r.active)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS four travellers from camp to Alderwick and home under safe passage, far-bank reload")
	quit()
