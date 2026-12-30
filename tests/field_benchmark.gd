extends "res://tests/raid.gd"
## Same inputs for both lenses. Headless runs to completion. With a display,
## sample rendered frames after contact instead of timing a full replay.
func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	var sizes=[20,50,100,250]
	if "--stretch" in OS.get_cmdline_user_args(): sizes.append(500)
	var graphical=DisplayServer.get_name()!="headless"
	var camp=g.saves.capture(g)
	for n in sizes:
		var result=[]
		for lens in [1050,5000]:
			scene.load_settlement(camp.duplicate(true),"user://bench_")
			bind_game()
			await process_frame
			var a=g.field
			g.action("field")
			a.size_side=n
			g.action("line/lead")
			g.action("line/call")
			g.distance=lens
			g.frame()
			g.paused=false
			var samples=[]
			var frames=[]
			var report=[]
			for tick in (390 if graphical else 7201):
				if tick==30: r.player.keys[KEY_W]=true
				if tick==130: r.player.keys.clear()
				if tick==240: a.action("handover",0)
				if tick==520 and a.delegated: a.action("handover",0)
				var start=Time.get_ticks_usec()
				g.step(1.0/60)
				samples.append(Time.get_ticks_usec()-start)
				if graphical and tick>=359:
					await process_frame
					await RenderingServer.frame_post_draw
					if tick>=360: frames.append(Time.get_ticks_usec()-start)
				if not r.active: break
				if tick%120==0:
					report.append([a.tally.duplicate(),a.lines.map(func(l):return [l.phase,l.morale,l.intent,l.alive])])
			if not graphical: assert(not r.active)
			report.append([r.result,r.report,r.skirmish.summary,g.members.map(func(m):return m.health)])
			if result: assert(result==report,"Camera changed the battle")
			result=report
			print("%d vs %d  zoom %d   %d steps   mean/p95 simulation ms %s   frame ms %s   %s"%[n,n,lens,samples.size(),stats(samples),stats(frames),r.result])
	print("PASS camera parity and field benchmark")
	quit()

func stats(samples):
	if not samples: return "n/a"
	samples.sort()
	return "%.2f/%.2f"%[samples.reduce(func(a,b):return a+b,0)*0.001/samples.size(),samples[floori(samples.size()*0.95)]*0.001]
