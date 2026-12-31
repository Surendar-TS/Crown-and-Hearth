extends "res://tests/skirmishes_controls.gd"

func capture(label):
	var folder=OS.get_environment("THORNWATCH_CAPTURES")
	if folder:
		var image=root.get_texture().get_image()
		assert(image.save_png(folder+"/"+label+".png")==OK)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	game=scene.company
	game.set_physics_process(false)
	var a=game.field
	var hud=game.hud
	await settle()
	key(KEY_F4)
	await settle()
	await click("line/sieges")
	await click("line/provisions/2")
	capture("briefing")
	await click("line/provisions/1")
	await click("line/assault")
	assert(game.paused and a.siege and a.view.fort.gate.visible and game.life.meals==1)
	capture("assault")
	await click("line/call")
	assert(a.arrival[0]==4 and a.arrival[1]==20)
	for j in 360: game.step(1.0/60)
	await settle()
	assert(a.view.fort.ram.position.z==a.siege.STOP)
	capture("ram")
	for j in 690: game.step(1.0/60)
	assert(not a.siege.gate)
	await settle()
	assert(not a.view.fort.gate.visible and not a.view.fort.ram.visible and a.view.fort.debris.visible)
	capture("breach")
	# Reproduce a tower crossing the player's sight line during tactical pause.
	var edwin=a.actors[0]
	var original=edwin.point
	edwin.point=Vector2(0,30)
	game.distance=1450
	game.pitch=0.61
	game.orbit=PI/2
	game.center_at(edwin.point)
	var snapshot=a.capture()
	await settle()
	var fort=a.view.fort
	var chest=Vector3(edwin.point.x,90,edwin.point.y)
	assert(fort.screened.has(game.cam.to_local(chest)))
	capture("through")
	game.orbit=0
	game.frame()
	await settle()
	assert(not fort.screened.has(game.cam.to_local(chest)))
	assert(a.capture()==snapshot)
	capture("front")
	edwin.point=original
	game.center_at(original)
	await click("retreat")
	await click("withdraw")
	assert(not a.siege and "Torsten" in a.siege_report)
	await click("resume")
	await menu_item(4,"field")
	await click("line/sieges")
	await click("line/provisions/2")
	assert(not hud.areas.has("line/defend") and not hud.areas.has("line/assault"))
	await click("line/provisions/1")
	await click("line/defend")
	key(KEY_4,true)
	await settle()
	assert(a.siege.defending and a.selected==3 and game.life.meals==0)
	assert(not hud.areas.has("line/call") and not hud.areas.has("line/order/1"))
	capture("defence")
	await click("line/handover")
	for j in 1220: game.step(1.0/60)
	await settle()
	assert(a.lines[3].phase==a.FIGHTING and a.delegated)
	await click("line/handover")
	assert(not hud.areas.has("line/rally") and not a.commands(3) and a.commands(2))
	capture("relief")
	await click("retreat")
	await click("withdraw")
	assert("Harland arrived" in a.siege_report)
	capture("report")
	print("PASS siege briefing, pricing, gate and ram, breach, relief authority, handover and return")
	quit()
