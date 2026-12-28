extends SceneTree
## Deterministic economy checks, no graphics required.
var g
var w
var scene
var original=[0,0]

func _initialize(): call_deferred("test")

func advance(n):
	for i in roundi(n*60):
		g.step(1.0/60)
		for m in g.members:
			assert(m.targets.size()==m.jobs.size())
			assert(m.load_count()<=w.CAP)
			assert(g.nav.clear_at(m.point))
	var total=totals()
	assert(total==original,"Lost or duplicated materials")

func totals():
	var result=[0,0]
	for r in w.resources:
		assert(r.left>=0)
		result[r.kind]+=r.left
	for k in 2:
		result[k]+=w.stock[k]+w.spent[k]
		for m in g.members: result[k]+=m.goods[k]
	return result

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	g=scene.company
	g.set_physics_process(false)
	w=g.work
	original=totals()
	var wood=w.resources[0]
	var rock=w.resources.filter(func(r):return r.kind==1)[0]
	g.action("gait")
	g.roster([0])
	g.action("tool/1/0")
	w.command(wood)
	assert(g.members[0].targets.is_empty())
	g.action("tool/0/0")
	g.action("haul/0")
	w.command(wood)
	advance(10)
	assert(g.members[0].goods==[4,0] and w.stock==[0,0])
	w.preview(1)
	assert(w.recipe==-1)
	g.action("editor")
	scene.ui.apply("face/1")
	scene.ui.apply("company")
	assert(g.members[0].goods==[4,0] and g.members[0].tool==0)
	g.action("deposit")
	advance(12)
	assert(w.stock==[4,0])
	g.action("haul/0")
	g.action("tool/-1/0")
	g.roster([0,1,2,3])
	w.command(wood)
	w.command(rock,true)
	advance(50)
	assert(w.stock==[8,6] and wood.left==0 and rock.left==0)
	assert(not wood.mesh.visible and not wood.trunk.visible)
	w.preview(0)
	assert(not w.place(Vector2.ZERO) and w.stock==[8,6])
	var spot=Vector2(1050,500)
	assert(w.place(spot))
	assert(w.stock==[2,2] and not g.nav.clear_at(spot))
	advance(3.2)
	g.halt()
	var site=w.sites[0]
	var fraction=site.progress
	assert(fraction>0 and fraction<1)
	advance(1)
	assert(site.progress==fraction)
	w.command(site)
	advance(10)
	assert(w.completed==1 and w.depots.size()==2 and w.stock==[2,2])
	assert(w.nearest_depot(spot)==w.depots[1])
	w.preview(1)
	assert(not w.place(spot))
	g.action("rotate")
	assert(w.place(Vector2(625,225)))
	advance(12)
	assert(w.sites[1].done and w.stock==[0,1])
	assert(w.sites[1].mesh.get_node("Lamp").visible)
	# One companion should repeatedly empty the same tree and return to work.
	g.roster([2])
	var near_tree=w.resources[4]
	w.command(near_tree)
	advance(45)
	assert(near_tree.left==0 and w.stock==[8,1])
	print("PASS tools, capacity, queued extraction, manual and automatic deliveries, conservation, construction, interruption and resumption")
	quit()
