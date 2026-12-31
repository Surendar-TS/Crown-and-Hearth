extends "res://tests/raid.gd"
## Replay the same actions on either side of a graphics change. Pass a fresh,
## writable output directory after "--". No campaign saves are touched.
var folder

func shot(label):
	g.frame()
	# Give both versions the same settled frame. The controls test
	# checks the very first frame of a newly visible batch separately.
	for frame in 2:
		await process_frame
		await RenderingServer.frame_post_draw
	var image=root.get_texture().get_image()
	assert(image.get_size()==Vector2i(1440,900))
	assert(image.save_png(folder.path_join(label+".png"))==OK)
	print(label,"  size ",g.distance,"  orbit ",g.orbit)

func test():
	assert(DisplayServer.get_name()!="headless")
	folder=OS.get_cmdline_user_args()[0]
	assert(DirAccess.make_dir_recursive_absolute(folder)==OK)
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	await process_frame
	await shot("camp")
	for op in ["field","line/summons","line/swear","line/size/0","line/muster","line/answer"]: g.action(op)
	await shot("opening")
	g.distance=1050
	await shot("close")
	g.orbit=PI
	await shot("reversed")
	g.orbit=0.0
	g.distance=5000
	await shot("wide")
	g.distance=1500
	g.frame()
	g.paused=false
	r.player.keys[KEY_W]=true
	advance(366)
	r.player.keys.clear()
	assert(g.field.nearest(g.members[0].point,r.first_foe,g.field.actors.size(),160)>=0)
	await shot("contact")
	g.paused=true
	g.action("retreat")
	g.action("withdraw")
	g.action("resume")
	g.market.enlist(2,Vector2(320,0))
	g.market.enlist(0,Vector2(-340,0))
	g.military.action("hire")
	g.military.action("pay")
	for op in ["field","line/summons","line/muster","line/answer"]: g.action(op)
	await shot("defence")
	g.distance=5000
	g.orbit=PI
	g.frame()
	g.paused=false
	for tick in 1020:
		advance(1)
		if g.field.lines[3].phase==g.field.FIGHTING: break
	assert(g.field.lines[3].phase==g.field.FIGHTING and not g.field.commands(3))
	await shot("reinforcements")
	print("PASS meadow captures")
	quit()
