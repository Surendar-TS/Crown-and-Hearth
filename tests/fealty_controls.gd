extends "res://tests/skirmishes_controls.gd"

func check_lenses(a):
	var v=a.view
	var opening=game.distance
	assert(opening>=1050 and opening<=1500 and game.cam.size==opening)
	var fighter=a.lines[0].start
	var kit=v.batch_id(fighter,0,false,opening)
	var original=game.saves.capture(game)
	for orbit in 8:
		game.orbit=orbit*PI/4
		game.frame()
		await settle()
		assert(v.batches[kit].visible_instance_count>0)
	game.orbit=0.0
	for lens in [1050,1800,2500,3300,5000,3300,2500,1800,1050,opening]:
		game.distance=lens
		game.frame()
		await settle()
		var id=v.batch_id(fighter,0,false,lens)
		assert(id%(4*v.STYLES)==kit%(4*v.STYLES) and v.batches[id].visible_instance_count>0)
		if lens==5000:
			var enemy=a.lines[4].start
			var target=a.actors[enemy].point
			var cursor=game.project(target,90)
			# Newly visible batches must appear on the first frame, even
			# when zooming while paused. Compare just the red front rank.
			var area=Rect2i(Vector2i(cursor)-Vector2i(26,18),Vector2i(52,36))
			var first=root.get_texture().get_image().get_region(area).get_data()
			await settle()
			assert(root.get_texture().get_image().get_region(area).get_data()==first)
			assert(game.raid.pick(cursor)==enemy)
			assert(game.ground_point(cursor,90).distance_to(target)<0.1)
			var total=0
			for batch in v.batches: total+=batch.visible_instance_count
			assert(total==a.tally[0]+a.tally[1]-game.raid.first_guest)
	assert(game.saves.capture(game)==original)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	game=scene.company
	game.set_physics_process(false)
	var a=game.field
	var hud=game.hud
	await settle()
	await menu_item(4,"field")
	await click("line/summons")
	await click("line/swear")
	await click("line/size/2")
	await click("line/muster")
	assert(not hud.areas.has("line/answer") and game.clock==0)
	await click("line/disband")
	await click("line/size/0")
	await click("line/muster")
	await click("line/answer")
	assert(game.paused and a.active and game.fealty.serving and game.life.meals==1)
	await check_lenses(a)
	assert(not hud.areas.has("line/handover") and not hud.areas.has("line/call"))
	await click("line/order/3")
	key(KEY_3,true)
	await settle()
	assert(a.selected==2 and not hud.areas.has("line/order/3") and not hud.areas.has("line/rally"))
	await click("retreat")
	await click("withdraw")
	assert("Attack" in game.fealty.report and game.fealty.defending())
	await click("resume")
	game.market.enlist(2,Vector2(320,0))
	game.market.enlist(0,Vector2(-340,0))
	game.military.action("hire")
	game.military.action("pay")
	key(KEY_F4)
	await settle()
	await click("line/summons")
	await click("line/muster")
	await click("line/answer")
	assert(game.members.size()==6 and game.raid.first_guest==7)
	assert(game.distance<=1500 and a.commands(0) and a.commands(2) and not a.commands(3))
	await click("tactic/0/2")
	await click("line/select/2")
	await click("line/order/2")
	await click("line/rally")
	assert(a.rally_at==12 and a.lines[2].order==a.FOLLOW and game.military.orders[0]==2)
	await click("line/select/1")
	assert(not hud.areas.has("line/rally") and not hud.areas.has("line/call"))
	await click("retreat")
	await click("withdraw")
	await click("resume")
	await menu_item(4,"field")
	await click("line/summons")
	await click("line/refuse")
	await click("line/release")
	await click("line/independent")
	await click("line/lead")
	assert(hud.areas.has("line/handover") and hud.areas.has("line/call"))
	print("PASS muster panel, camera orbit, zoom, stable batches, picking, shortage, four and six members, attack and defence controls and return to independent command")
	quit()
