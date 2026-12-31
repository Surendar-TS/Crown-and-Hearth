extends "res://tests/controls.gd"
## Exercise context clicking, pack controls, blueprint and resuming via actual input.
func settle():
	await process_frame
	await RenderingServer.frame_post_draw

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	game=scene.company
	game.set_physics_process(false)
	await settle()
	var w=game.work
	var pine=w.resources[0]
	var rock=w.resources.filter(func(r):return r.kind==1)[0]
	key(KEY_I)
	await settle()
	mouse(Vector2(745,266))
	assert(game.members[0].tool==w.WOOD)
	mouse(Vector2(677,265))
	assert(game.members[0].tool==-1)
	key(KEY_ESCAPE)
	await settle()
	key(KEY_SPACE)
	key(KEY_R)
	mouse(Vector2(464,820))
	mouse(Vector2(568,820),MOUSE_BUTTON_LEFT,true)
	mouse(game.hud.pin_point(pine),MOUSE_BUTTON_RIGHT)
	assert(game.members[0].jobs[0]==pine)
	mouse(Vector2(781,821))
	mouse(Vector2(964,823),MOUSE_BUTTON_LEFT,true)
	mouse(game.hud.pin_point(rock),MOUSE_BUTTON_RIGHT)
	assert(game.members[3].jobs[0]==rock)
	key(KEY_SPACE)
	for i in 60*20: game.step(1.0/60)
	assert(w.stock==[8,6])
	key(KEY_TAB)
	key(KEY_B)
	await settle()
	await press_ui("clearing")
	await settle()
	await press_ui("blueprint/0")
	await settle()
	assert(w.recipe==0)
	key(KEY_R)
	assert(w.quarter==1)
	key(KEY_R)
	var plot=Vector2(1050,500)
	mouse(game.project(plot))
	assert(w.sites.size()==1 and w.sites[0].pos==plot)
	for i in 60*3: game.step(1.0/60)
	key(KEY_X)
	await settle()
	var pin=game.hud.pin_point(w.sites[0])
	mouse(pin,MOUSE_BUTTON_RIGHT)
	for i in 60*10: game.step(1.0/60)
	assert(w.completed==1 and w.stock==[2,2])
	print("PASS right-click harvest, pack tools, clearing focus, rotate, place, stop and resume")
	quit()
