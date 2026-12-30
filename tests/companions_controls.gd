extends "res://tests/raid_controls.gd"

func release_tab():
	var event=InputEventKey.new()
	event.keycode=KEY_TAB
	root.push_input(event,true)

func point(pos):
	var motion=InputEventMouseMotion.new()
	motion.position=pos
	root.push_input(motion,true)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	game=scene.company
	game.set_physics_process(false)
	game.market.enlist(2,Vector2(320,0))
	game.market.enlist(0,Vector2(-340,0))
	var r=game.raid
	var wheel=game.orders
	r.begin()
	await settle()
	var t=r.team
	mouse(game.hud.areas["recipient/2"].get_center())
	assert(game.selected==[2])
	mouse(game.hud.areas["battle_role/4"].get_center())
	assert(t.role(4)==t.MARKSMAN and game.selected==[2])
	mouse(game.hud.areas["orders"].get_center())
	point(wheel.CENTER+Vector2(-115,-115))
	await settle()
	assert(wheel.open and game.paused)
	mouse(game.cursor)
	assert(not wheel.open and r.states[2].order==t.PROTECT and r.states[1].order==t.FREE)
	key(KEY_TAB)
	wheel.update(0.2)
	point(wheel.CENTER+Vector2.UP*150)
	release_tab()
	assert(r.states[2].order==t.FOLLOW and not wheel.open)
	key(KEY_TAB)
	release_tab()
	assert(game.selected==[1,2,3,4,5])
	key(KEY_P)
	var strike=InputEventMouseButton.new()
	strike.button_index=MOUSE_BUTTON_LEFT
	strike.position=Vector2(980,590)
	strike.pressed=true
	root.push_input(strike,true)
	assert(r.player.charging)
	key(KEY_TAB)
	wheel.update(0.2)
	strike.pressed=false
	root.push_input(strike,true)
	assert(not r.player.charging and r.states[0].wind==0)
	release_tab()
	mouse(game.hud.areas.orders.get_center())
	mouse(wheel.CENTER+Vector2.RIGHT*165)
	assert(wheel.pending==wheel.DEFEND and not game.paused)
	mouse(Vector2(980,590))
	assert(wheel.pending==-1 and r.states[5].order==t.DEFEND)
	assert(r.states[0].order==t.FREE and not r.player.charging)
	await settle()
	mouse(game.hud.areas.orders.get_center())
	mouse(wheel.CENTER+Vector2(100,-100))
	mouse(game.hud.areas["attack/7"].get_center())
	assert(r.states[1].lock==7 and r.states[5].lock==7 and r.states[0].lock==-1)
	mouse(game.hud.areas.orders.get_center())
	key(KEY_ESCAPE)
	assert(not wheel.open and r.states[5].lock==7)
	mouse(game.hud.areas.orders.get_center())
	key(KEY_K)
	assert(not wheel.open and game.work.panel=="saves")
	key(KEY_ESCAPE)
	r.finish(false)
	assert(not wheel.open and wheel.pending==-1)
	r.begin(true)
	await settle()
	key(KEY_TAB)
	wheel.update(0.3)
	assert(not wheel.open and not game.hud.areas.has("orders"))
	print("PASS orders wheel, individual and group selection, roles, hold and release, targeting, cancellation and duel lock")
	quit()
