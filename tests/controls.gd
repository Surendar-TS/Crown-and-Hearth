extends SceneTree
## Use a graphical display for the HUD assertions in this test.
var scene
var game

func _initialize():
	call_deferred("test")

func mouse(pos,button=MOUSE_BUTTON_LEFT,shift=false,end=Vector2.INF):
	for pressed in [true,false]:
		var event=InputEventMouseButton.new()
		event.pressed=pressed
		event.button_index=button
		event.shift_pressed=shift
		event.position=pos if pressed or not end.is_finite() else end
		root.push_input(event,true)
		if pressed and end.is_finite():
			var drag=InputEventMouseMotion.new()
			drag.position=end
			drag.relative=end-pos
			root.push_input(drag,true)

func key(code,ctrl=false):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=true
	event.ctrl_pressed=ctrl
	root.push_input(event,true)

func press_ui(id,shift=false):
	assert(game.hud.areas.has(id),id)
	mouse(game.hud.areas[id].get_center(),MOUSE_BUTTON_LEFT,shift)
	await process_frame
	await RenderingServer.frame_post_draw

func menu_item(tab,id):
	await press_ui("nav/"+str(tab))
	await press_ui(id)

func set_duty(who,role,group=false):
	await press_ui("choose/"+str(who))
	await press_ui("role/%d/%d"%[who,role],group)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	game=scene.company
	await process_frame
	await RenderingServer.frame_post_draw
	assert(game.active and game.selected.size()==4)
	key(KEY_SPACE)
	assert(game.paused)
	mouse(game.project(game.members[0].point,86))
	assert(game.selected==[0])
	mouse(Vector2(585,834),MOUSE_BUTTON_LEFT,true)
	assert(game.selected==[0,1])
	key(KEY_6,true)
	mouse(Vector2(433,197),MOUSE_BUTTON_LEFT,false,Vector2(917,647))
	assert(game.selected.size()==4)
	key(KEY_6)
	assert(game.selected==[0,1])
	mouse(Vector2(524,438),MOUSE_BUTTON_RIGHT)
	mouse(Vector2(795,551),MOUSE_BUTTON_RIGHT,true)
	assert(game.members[0].targets.size()==2 and game.members[3].targets.is_empty())
	var at=game.members[0].point
	await physics_frame
	await physics_frame
	assert(game.members[0].point==at)
	key(KEY_X)
	assert(game.members[0].targets.is_empty())
	key(KEY_TAB)
	assert(game.selected==[0,1,2,3])
	key(KEY_G)
	assert(game.form==1)
	key(KEY_R)
	assert(game.run)
	mouse(game.hud.to_map(game.Road.CAMP),MOUSE_BUTTON_RIGHT)
	for m in game.members:
		assert(m.targets.size()==1 and m.running)
	var angle=game.orbit
	mouse(Vector2(570,451),MOUSE_BUTTON_MIDDLE,false,Vector2(649,472))
	assert(game.orbit!=angle)
	var original=game.distance
	mouse(Vector2(701,451),MOUSE_BUTTON_WHEEL_DOWN)
	assert(game.distance>original)
	await press_ui("speed/2")
	assert(not game.paused and game.rate==2)
	key(KEY_H)
	assert(game.help)
	key(KEY_ESCAPE)
	assert(not game.help)
	game.set_physics_process(false)
	for i in 600:
		game.step(1.0/60)
	assert(game.reached and game.inside==4)
	key(KEY_F)
	assert(game.focus.distance_to(game.Road.CAMP)<90)
	key(KEY_C)
	assert(not game.active)
	await process_frame
	var old=scene.ui.style.face
	scene.ui.apply("face/1")
	key(KEY_C)
	await process_frame
	assert(game.active and game.styles[0].face!=old)
	assert(game.hud.rings[0].get_parent()==game.members[0])
	key(KEY_SPACE)
	mouse(Vector2(820,525),MOUSE_BUTTON_RIGHT)
	assert(game.members[0].route.size()>=1)
	print("PASS company controls, local and map orders, camp arrival, leader customization")
	quit()
