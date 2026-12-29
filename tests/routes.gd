extends SceneTree
func _initialize():
	call_deferred("test")
func test():
	var s=load("res://workshop.tscn").instantiate()
	root.add_child(s)
	var g=s.company
	var rng=RandomNumberGenerator.new()
	rng.seed=3313
	var fail=0
	var closest=INF
	var overlap=0
	var totals=0
	for trial in 34:
		var target=Vector2(rng.randf_range(-1810,1810),rng.randf_range(-1810,1810))
		if trial==0: target=g.Road.CAMP
		g.form=trial%3
		g.run=(trial%4!=0)
		g.order(target)
		var slots=g.members.map(func(m):return m.targets.back() if m.targets else Vector2.INF)
		var done=false
		for j in 2800:
			g.step(1.0/60.0)
			done=true
			for i in 4:
				var m=g.members[i]
				for k in i:
					var d=m.point.distance_to(g.members[k].point)
					closest=minf(closest,d)
					if d<44: overlap+=1
				if m.targets: done=false
				assert(g.nav.clear_at(m.point))
				assert(m.rig.get_bone_count()==13)
			totals+=1
			if done:break
		if not done or Vector2.INF in slots:
			fail+=1
			print("Fail ",trial," ",slots," final: ",g.members.map(func(m):return [m.point,m.route]))
		if trial==0: assert(g.inside==4)
	print("Closest distance ",closest, " overlap: ",overlap," frames: ",totals," failures: ",fail)
	quit(1 if fail else 0)
