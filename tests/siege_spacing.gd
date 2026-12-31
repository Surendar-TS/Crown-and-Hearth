extends "res://tests/siege.gd"

# Isolate the steering rule from melee and neighbour avoidance. Change
# sides and round each end, including the case where only the rear is open.
func check_routes(s):
	var sign_y=s.direction()
	for position in [s.START,500.0,s.STOP]:
		s.ram=position
		var points=[Vector2(-350,position),Vector2(120,position),Vector2(-150,position+300)]
		if position!=s.STOP: points.append(Vector2(-150,position-300))
		for origin in points:
			for dest in points:
				var p=origin*Vector2(1,sign_y)
				var target=dest*Vector2(1,sign_y)
				for step in 180:
					if p.distance_to(target)<1: break
					p=p.move_toward(s.route(p,target),9)
					assert(s.clear(p,s.gate) and not s.inside_ram(p))
				assert(p.distance_to(target)<1)
	s.ram=s.START

func run_siege(role,meals,expected):
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	start(role,meals)
	if role=="assault": g.action("line/call")
	var a=g.field
	var s=a.siege
	check_routes(s)
	var post=a.free_slot(s.ram_center(),[])
	assert(a.clear_at(post) and post.distance_to(s.ram_center())<=s.HALF_WIDTH)
	if not s.defending:
		var hero=a.actors[0]
		var at=hero.point
		r.player.move(Vector2(-8,0),1.0/60)
		assert(hero.point==at)
		# Empty-ground and aimed shots both clear the escort lane.
		var bow=a.actors[3]
		var origin=bow.point
		bow.point=s.ram_center()+Vector2(350,0)
		r.fire_arrow(3,-1,Vector2.LEFT)
		assert(r.shots.back().to.x<s.RAM_X-s.HALF_WIDTH)
		bow.point=origin
	var first=4 if s.defending else 0
	var nearest=INF
	var breach=0.0
	var crossed=[false,false]
	for sample in 250:
		assert(r.active)
		for i in a.actors.size():
			var m=a.actors[i]
			if m.health<=0: continue
			assert(a.clear_at(m.point))
			if s.gate and absf(m.point.y)<450:
				for j in i:
					if a.actors[j].health>0: nearest=minf(nearest,m.point.distance_to(a.actors[j].point))
		if s.gate and sample==60:
			for id in [first,first+1]:
				var line=a.lines[id]
				for i in range(line.start,line.start+line.count):
					assert(absf(a.actors[i].point.y)<400)
		if not s.gate:
			if not breach: breach=a.elapsed
			for wing in 2:
				var line=a.lines[first+wing]
				for i in range(line.start,line.start+line.count):
					if a.actors[i].point.y*s.direction() < -s.WALL: crossed[wing]=true
			if crossed.all(func(b):return b): break
		advance(6)
	assert(absf(breach-expected)<0.05)
	assert(nearest>=70 and crossed==[true,true])
	print("%s, provisions %d, breach %.1fs, minimum gate spacing %.1fcm"%[role,meals,breach,nearest])
	scene.free()

func test():
	run_siege("assault",1,15.2)
	run_siege("assault",2,13.2)
	run_siege("defend",1,15.2)
	run_siege("defend",2,21.2)
	print("PASS ram clearance, wing staging, spacing and passage on both sides")
	quit()
