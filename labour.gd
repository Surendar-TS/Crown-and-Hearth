extends Node
## Orders travel with their approach points in each marcher's movement queue.
## Only delivered materials are spendable. A site pays its cost once, at placement.
const Craft=preload("res://craft.gd")
const WOOD=0
const STONE=1
const BUILD=2
const DROP=3
const CAP=4
const NAMES=["Timber","Stone","Construction","Stockpile"]
const TOOLS=["Axe","Pick","Hammer"]
const RECIPES=[
	{"name":"Storehouse","cost":[6,4],"size":Vector2(322,280),"seconds":12.0},
	{"name":"Lantern post","cost":[2,1],"size":Vector2(76,86),"seconds":5.0},
	{"name":"Hearth cottage","cost":[8,4],"size":Vector2(372,326),"seconds":15.0},
	{"name":"Camp cot","cost":[2,0],"size":Vector2(98,206),"seconds":4.0},
	{"name":"Marketplace","cost":[5,2],"size":Vector2(320,230),"seconds":10.0}
]
var game
var resources=[]
var stock=[0,0]
var spent=[0,0]
var depots=[]
var sites=[]
var targets=[]
var rack
var panel=""
var recipe=-1
var quarter=0
var ghost
var completed=0
var last_gain=""
var last_change=-10.0

func setup(g):
	game=g
	for i in g.road.trees.size():
		var p=g.road.trees[i]
		if maxf(absf(p.x),absf(p.y))>g.nav.LIMIT-65: continue
		resources.append({"pos":p,"kind":WOOD,"extent":Vector2(28,28),"left":8,"mesh":g.canopies[i],"trunk":g.road.get_node("Trunk"+str(i))})
	for i in g.road.blocks.size():
		var p=g.road.blocks[i]
		var rock=g.road.get_node("Rock"+str(i))
		var r=rock.get_aabb().size.x*0.5
		resources.append({"pos":p,"kind":STONE,"extent":Vector2(r,r),"left":6,"mesh":rock})
	rack=Craft.new()
	g.road.add_child(rack)
	rack.depot()
	rack.position=Vector3(774,0,-192)
	depots.append({"pos":Vector2(774,-192),"kind":DROP,"extent":Vector2(71,51),"mesh":rack})
	targets=depots.duplicate()+resources

func cancel(m):
	m.current=null
	m.elapsed=0
	m.jobs.clear()
	m.targets.clear()
	m.route.clear()
	m.squeezing=0
	m.checkpoint=Vector2.INF
	m.check_at=0
	m.refresh_gear()

func title(m):
	if m.current!=null:
		return ["Chopping","Mining","Building","Unloading","Foraging","Cooking","Sleeping"][m.current.kind]
	if m.jobs and m.jobs[0]!=null and m.jobs[0].kind==DROP: return "Hauling"
	return ""

func nearest_depot(p):
	var best=depots[0]
	for d in depots:
		if d.pos.distance_squared_to(p)<best.pos.distance_squared_to(p): best=d
	return best

func busy_slots(m):
	var result=[]
	for other in game.members:
		if other==m: continue
		if other.targets: result.append(other.targets[0])
		else: result.append(other.point)
	return result

func approach(m,target,from):
	var candidates=[]
	var nav=game.nav
	var reserved=busy_slots(m)
	var center=nav.cell(target.pos)
	var radius=ceili(maxf(target.extent.x,target.extent.y)/nav.CELL)+4
	for x in range(-radius,radius+1):
		for y in range(-radius,radius+1):
			var p=Vector2(center+Vector2i(x,y))*nav.CELL
			if not nav.clear_at(p): continue
			var edge=((p-target.pos).abs()-target.extent).max(Vector2.ZERO).length()
			if edge>95 or edge<32: continue
			var c=0.34*p.distance_to(from)+edge*2.8
			for other in reserved:
				c+=maxf(0.0,85-p.distance_to(other))*18
			candidates.append([c,p])
	candidates.sort_custom(func(a,b):return a[0]<b[0])
	for option in candidates:
		if game.nav.path(from,option[1]): return option[1]
	return Vector2.INF

func enqueue(m,t,front=false):
	var start=m.point if front or not m.targets else m.targets.back()
	var spot=approach(m,t,start)
	if not spot.is_finite():
		game.tell("No clear approach here")
		return false
	if front:
		m.targets.push_front(spot)
		m.jobs.push_front(t)
	else:
		m.targets.append(spot)
		m.jobs.append(t)
	if m.current==null and (front or m.targets.size()==1):
		m.check_at=0.0
		m.checkpoint=Vector2.INF
		game.plan(m)
	return true

func command(t,append=false):
	if not game.selected:
		game.tell("Select a companion first")
		return
	if t.kind==5 and game.life.food<2 and not append:
		game.tell("Forage for two portions of berries")
		return
	var assigned=0
	for i in game.selected:
		var m=game.members[i]
		if t.kind==6 and game.life.vacancies(t)<=0 and not (m.current==t or m.jobs.has(t)): continue
		if t.kind<BUILD:
			if m.tool!=-1 and m.tool!=t.kind: continue
			if not m.auto_haul and m.load_count()==CAP and not append: continue
		if t.kind==DROP and not m.load_count() and not append: continue
		if not append: cancel(m)
		m.running=game.run
		if enqueue(m,t): assigned+=1
	if t.kind==6 and assigned<game.selected.size():
		game.tell("%d assigned. Build more beds for the rest."%assigned)
	elif not assigned:
		game.tell("No cargo to unload" if t.kind==DROP else "Check tools and free space in Packs [I]")
	elif assigned<game.selected.size():
		game.tell("%d assigned. Check tools and packs for the rest."%assigned)

func arrive(m,task):
	m.current=task
	m.elapsed=0.0
	m.refresh_gear()
	if task==null and m.targets: game.plan(m)

func finish(m,haul=false,resume=false):
	var t=m.current
	m.current=null
	m.elapsed=0
	m.refresh_gear()
	if resume: enqueue(m,t,true)
	if haul and m.load_count(): enqueue(m,nearest_depot(m.point),true)
	if m.targets and not m.route: game.plan(m)

func tick(m,dt):
	var t=m.current
	if t==null: return
	var who=game.members.find(m)
	var c=game.career
	var dir=t.pos-m.point
	m.rotation.y=lerp_angle(m.rotation.y,atan2(dir.x,dir.y),minf(1,dt*14))
	if t.kind>=4:
		game.life.perform(m,t,dt)
	elif t.kind<BUILD:
		if m.tool!=-1 and m.tool!=t.kind:
			finish(m)
			game.tell("Wrong tool. Choose Auto in Packs [I]")
			return
		if t.left==0 or m.load_count()>=CAP:
			finish(m,m.auto_haul,m.auto_haul and t.left>0)
			return
		m.elapsed+=dt*c.work_rate(who,c.WOOD+t.kind)
		if m.elapsed>=1.0:
			m.elapsed-=1.0
			t.left-=1
			m.goods[t.kind]+=1
			c.learn(who,c.WOOD+t.kind,6)
			m.refresh_gear()
			if t.kind==STONE:
				t.mesh.scale.y=0.23+0.77*t.left/6.0
			elif t.left==0:
				t.mesh.hide()
				t.trunk.hide()
				t.mesh.set_meta("felled",true)
			chips(m.point,dir,t.kind)
			if t.left==0 or m.load_count()==CAP:
				finish(m,m.auto_haul,m.auto_haul and t.left>0)
	elif t.kind==DROP:
		m.elapsed+=dt
		if m.elapsed>=0.55:
			for k in 2: stock[k]+=m.goods[k]
			last_gain="+%d timber    +%d stone"%m.goods
			last_change=game.clock
			m.goods=[0,0]
			rack.set_stock(stock)
			finish(m)
	else:
		if t.done:
			finish(m)
			return
		m.elapsed+=dt
		var before=t.progress
		var seconds=RECIPES[t.recipe].seconds
		t.progress=minf(1.0,t.progress+dt*c.work_rate(who,c.BUILD)/seconds)
		c.contribution(who,(t.progress-before)*seconds)
		t.mesh.phase(t.progress)
		if t.progress>=1.0:
			complete(t)
			game.tell(RECIPES[t.recipe].name+" complete")
			finish(m)

var bursts=[]
func chips(origin,delta,kind):
	var mesh=Craft.new()
	game.road.add_child(mesh)
	mesh.part("Chips")
	var p=origin+delta.normalized()*47
	mesh.position=Vector3(p.x,84 if kind==0 else 46,p.y)
	for i in 5:
		mesh.box((i-2)*8,i%3*9,3*(i%2),7,3,5,"d9aa69" if kind==0 else "b9b6ac",0.15,i*0.8)
	mesh.part("")
	bursts.append([mesh,game.clock,mesh.position.y])

func effects():
	for i in range(bursts.size()-1,-1,-1):
		var fx=bursts[i][0]
		var t=game.clock-bursts[i][1]
		if t>=0.44:
			fx.queue_free()
			bursts.remove_at(i)
		else:
			fx.rotation.y=t*5
			fx.scale=Vector3.ONE*(1-t*1.7)
			fx.position.y=bursts[i][2]+100*t-560*t*t

func available(k):
	var c=RECIPES[k].cost
	return stock[0]>=c[0] and stock[1]>=c[1]

func toggle(which):
	cancel_preview()
	panel="" if panel==which else which

func cancel_preview():
	if is_instance_valid(ghost): ghost.queue_free()
	ghost=null
	recipe=-1

func preview(k):
	if k==4 and sites.any(func(t):return t.recipe==4):
		game.tell("A marketplace already stands or is under way")
		return
	if not game.selected:
		game.tell("Select builders first")
		return
	if not available(k):
		game.tell("Deliver more supplies to the stockpile")
		return
	cancel_preview()
	panel=""
	recipe=k
	quarter=0
	ghost=Craft.new()
	game.road.add_child(ghost)
	ghost.structure(k)
	ghost.phase(1)
	ghost.get_node("Lamp").hide()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	for child in ghost.get_children():
		if child is MeshInstance3D:
			child.material_override=mat
			child.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	move_preview()

func footprint():
	var dims=RECIPES[recipe].size
	return dims if quarter%2==0 else Vector2(dims.y,dims.x)

func preview_point():
	return game.ground_point(game.cursor).snapped(Vector2(25,25))

func valid_site(p):
	var size=footprint()
	var rect=Rect2(p-size/2.0,size)
	var buffered=rect.grow(67)
	if not Rect2(-1840,-1840,3680,3680).encloses(buffered): return false
	if rect.intersects(Rect2(-292,-2000,584,4000)): return false
	for patch in game.life.patches:
		if buffered.has_point(patch.pos): return false
	for r in game.nav.solids:
		if buffered.intersects(r): return false
	for m in game.members:
		if buffered.has_point(m.point): return false
		for pt in m.targets:
			if buffered.has_point(pt): return false
	return true

func move_preview():
	if recipe<0: return
	var p=preview_point()
	ghost.position=Vector3(p.x,0,p.y)
	ghost.rotation.y=quarter*PI/2
	ghost.get_node("Base").material_override.albedo_color=Color("89e7a378") if valid_site(p) else Color("e6655378")

func place(p):
	if recipe<0 or not available(recipe) or not valid_site(p):
		game.tell("Choose clear ground off the road")
		return false
	if not game.selected:
		game.tell("Select builders before placing")
		return false
	var t=create_site(p,recipe,quarter)
	for k in 2:
		var amount=RECIPES[recipe].cost[k]
		stock[k]-=amount
		spent[k]+=amount
	rack.set_stock(stock)
	cancel_preview()
	for m in game.members:
		if m.route: game.plan(m)
	command(t)
	return true

func complete(t):
	t.done=true
	if t.recipe==0:
		completed+=1
		var depot={"pos":t.pos,"extent":t.extent,"kind":DROP,"mesh":t.mesh}
		depots.append(depot)
		targets.append(depot)
	elif t.recipe==4:
		game.market.set_stall(t)
	elif t.recipe>=2:
		game.life.bed(t.pos,t.extent,2 if t.recipe==2 else 1,"Cottage" if t.recipe==2 else "Cot",t.mesh)

func create_site(p,k,turn):
	var dims=RECIPES[k].size
	var bounds=dims if turn%2==0 else Vector2(dims.y,dims.x)
	var building=Craft.new()
	game.road.add_child(building)
	building.position=Vector3(p.x,0,p.y)
	building.rotation.y=turn*PI/2
	building.structure(k)
	var t={"pos":p,"extent":bounds/2.0,"kind":BUILD,"recipe":k,"turn":turn,"mesh":building,"done":false,"progress":0.0}
	game.nav.obstacle(p.x,p.y,bounds.x,bounds.y)
	sites.append(t)
	targets.append(t)
	return t
