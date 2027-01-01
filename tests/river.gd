extends "res://tests/northgate.gd"
## A penniless crossing, a disputed toll, the ferry and the reeve’s detour.
func river_action(op):
	g.action("town/"+op)

func test():
	scene=load("res://demo.tscn").instantiate()
	root.add_child(scene)
	scene.company.saves.prefix="user://test_river_%s_"%Time.get_ticks_usec()
	var title=scene.ui.title
	title.activate(scene.ui,"room")
	bind_game()
	var river=g.village.river
	var fresh=g.saves.capture(g)
	river_action("page/6")
	river_action("flood")
	assert(lane.grain==2 and river.grain_price()==8)
	river_action("dispute")
	assert(not river.route)
	river_action("slip")
	reload_game()
	river=g.village.river
	g.action("village/6")
	river_action("charter")
	river_action("dispute")
	assert(river.route==river.CHARTER and river.last_cart==0 and lane.grain==8)
	river_action("letter")
	river_action("cross")
	assert(river.away and not lane.present() and g.life.hour()==11)
	reload_game()
	river=g.village.river
	assert(river.away and river.letter and w.panel=="village")
	g.action("raid")
	river_action("page/5")
	river_action("shift")
	assert(not r.active and w.panel=="village" and not lane.shifts)
	river_action("room/3")
	river_action("post")
	river_action("post")
	assert(m.silver==36 and river.deliveries==1)
	river_action("room/1")
	for i in 5: river_action("buygrain")
	assert(lane.bag==[8,0] and m.silver==20 and not river.grain)
	river_action("return")
	river_action("letter")
	assert(not river.letter and lane.present() and g.life.hour()==12)
	river_action("page/5")
	river_action("grind")
	river_action("promise")
	river_action("deliver")
	river_action("credit")
	assert(lane.trust==1 and lane.bag==[6,0])
	# Cross the lease deadline and then miss supper while travelling.
	lane.advance_to(24+16)
	river_action("credit")
	assert(lane.advance==6)
	river_action("page/6")
	river_action("cross")
	river_action("return")
	assert(not lane.due and lane.advance==6 and lane.trust==0 and not lane.key_until)
	reload_game()
	assert(lane.bag==[6,0] and lane.advance==6)
	for method in ["ferry","ford","wait"]:
		scene.load_settlement(fresh,g.saves.prefix)
		bind_game()
		river=g.village.river
		g.action("village/6")
		river_action("flood")
		if method=="wait":
			lane.advance_to(59)
			assert(river.route==river.DETOUR and lane.grain==4)
		elif method=="ford":
			m.silver=0
			river_action("ferry")
			assert(not river.route and g.life.hour()==9)
			river_action("survey")
			river_action("sound/1")
			assert(not river.route and g.life.hour()==10)
			river_action("sound/0")
			assert(river.route==river.FORD and lane.grain==6)
		else:
			river_action("ferry")
			river_action("ferry")
			assert(m.silver==21 and river.route==river.FERRY and river.grain_price()==7 and lane.fees==6)
		var money=m.silver
		var start=lane.now()
		river_action("cross")
		assert(river.away)
		river_action("return")
		assert(lane.present() and m.silver==money and lane.now()==start+2*river.HOURS[river.route])
		assert(not r.active and g.trail.cleared==[false,false])
	var bad=g.saves.capture(g).village
	bad.river.grain=-1
	assert(not g.village.valid(bad))
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS river routes, zero silver, delayed cart, bag, letter, debt, deadlines and reload on both banks")
	quit()
