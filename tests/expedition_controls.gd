extends "res://tests/controls.gd"

func settle():
	await process_frame
	await RenderingServer.frame_post_draw

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	game=scene.company
	game.set_physics_process(false)
	var t=game.trail
	await settle()
	await menu_item(3,"trail")
	await settle()
	assert(game.work.panel=="trail")
	game._physics_process(1)
	assert(game.clock==0)
	key(KEY_M)
	assert(game.work.panel=="trail")
	mouse(Vector2(743,333))
	await settle()
	assert(t.escorting and t.follow and game.work.panel=="")
	key(KEY_V)
	assert(game.work.panel=="")
	for j in 851: game.step(1.0/60)
	await settle()
	assert(game.focus.y< -1750)
	var map=game.hud
	assert(map.from_map(map.to_map(game.focus)).distance_to(game.focus)<0.01)
	var target=game.focus+Vector2(20,-130)
	mouse(map.to_map(target))
	assert(not t.follow and game.focus.distance_to(target)<0.01)
	key(KEY_N)
	await settle()
	mouse(Vector2(1060,331))
	await settle()
	assert(game.focus==t.cart_point())
	await press_ui("track")
	assert(t.follow)
	for j in 900:
		game.step(1.0/60)
		if game.raid.active: break
	assert(game.raid.active and game.paused)
	key(KEY_N)
	assert(game.work.panel=="")
	await settle()
	mouse(Vector2(1025,123))
	assert(game.raid.states[0].lock==-1 and game.raid.states[1].lock==5)
	key(KEY_P)
	for j in 1800:
		game.step(1.0/60)
		if game.raid.skirmish.phase==game.raid.Skirmish.OFFER: game.action("accept")
		if not game.raid.active: break
	await settle()
	assert(game.raid.debrief and t.cleared[0])
	mouse(Vector2(554,663))
	assert(t.escorting and t.follow and not game.paused)
	key(KEY_N)
	await settle()
	mouse(Vector2(1111,460))
	assert(game.work.panel=="" and game.members[0].targets[0].distance_to(t.CHESTS[0])<240)
	print("PASS journal, modal pause, escort orders, north map, follow, ambush controls and cache navigation")
	quit()
