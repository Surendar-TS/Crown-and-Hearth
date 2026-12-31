extends Node
## Orders travel with their approach points in each marcher's movement queue.
## Only delivered materials are spendable. A site pays its cost once, at placement.
const Craft=preload("res://craft.gd")
const Industry=preload("res://production_art.gd")
const WOOD=0
const STONE=1
const BUILD=2
const DROP=3
const CAP=4
const SAW=7
const CUT=8
const REFINED=["Planks","Cut stone"]
const YIELD_COUNT=[8,6]
const RENEW_HOURS=[24,36]
# Each row is the plank and cut stone price for tiers II and III.
const UPGRADES=[
	[[3,2],[5,4]], [[1,1],[2,2]], [[4,2],[6,4]], [[2,0],[3,1]], [[3,1],[4,3]],
	[[2,1],[3,2]], [[3,2],[5,3]], [[2,2],[3,3]], [[3,1],[4,2]], [[2,1],[3,2]]]
const TIERS=["Site","I","II","III"]
const NAMES=["Timber","Stone","Construction","Stockpile"]
const TOOLS=["Axe","Pick","Hammer"]
const RECIPES=[
	{"name":"Storehouse","cost":[6,4],"size":Vector2(322,280),"seconds":12.0},
	{"name":"Lantern post","cost":[2,1],"size":Vector2(76,86),"seconds":5.0},
	{"name":"Hearth cottage","cost":[8,4],"size":Vector2(372,326),"seconds":15.0},
	{"name":"Camp cot","cost":[2,0],"size":Vector2(98,206),"seconds":4.0},
	{"name":"Marketplace","cost":[5,2],"size":Vector2(320,230),"seconds":10.0},
	{"name":"Farm","cost":[3,1],"size":Vector2(296,238),"seconds":8.0},
	{"name":"Windmill","cost":[5,3],"size":Vector2(282,260),"seconds":13.0},
	{"name":"Bakery","cost":[4,3],"size":Vector2(286,246),"seconds":10.0},
	{"name":"Hunting lodge","cost":[5,2],"size":Vector2(294,254),"seconds":11.0},
	{"name":"Tannery","cost":[3,2],"size":Vector2(270,212),"seconds":8.0}
]
var game
var resources=[]
var stock=[0,0]
var spent=[0,0]
var refined=[0,0]
var goals=[4,4]
var renewed=[0,0]
var depleted=[]
var benches=[]
var industry=false
var improving=false
var site_index=0
var confirm_remove=false
var message=""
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
	for t in resources: t.regrow=0.0
	# Keep the two work orders distinct from the drop-off at the same position.
	for kind in [SAW,CUT]:
		var bench={"pos":depots[0].pos,"extent":depots[0].extent,"kind":kind}
		benches.append(bench)
		targets.append(bench)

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
		if m.current.kind>=game.production.FIRST: return game.production.title(m.current)
		return ["Chopping","Mining","Building","Unloading","Foraging","Cooking","Sleeping","Sawing","Cutting"][m.current.kind]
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
	var spot=approach(m,t.get("trap",t),start)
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
	var dir=t.get("trap",t).pos-m.point
	m.rotation.y=lerp_angle(m.rotation.y,atan2(dir.x,dir.y),minf(1,dt*14))
	if t.kind>=game.production.FIRST:
		game.production.perform(m,t,who,dt)
	elif t.kind>=SAW:
		process_goods(m,t.kind-SAW,who,dt)
	elif t.kind>=4:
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
			update_node(t)
			chips(m.point,dir,t.kind)
			if t.left==0 or m.load_count()==CAP:
				finish(m,m.auto_haul,m.auto_haul and t.left>0)
	elif t.kind==DROP:
		m.elapsed+=dt
		if m.elapsed>=0.55-0.2*(t.get("tier",1)-1):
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
		var seconds=RECIPES[t.recipe].seconds*(1.0+0.25*t.tier)
		t.progress=minf(1.0,t.progress+dt*c.work_rate(who,c.BUILD)/seconds)
		c.contribution(who,(t.progress-before)*seconds)
		if t.tier==0: t.mesh.phase(t.progress)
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
	improving=false
	confirm_remove=false
	message=""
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
	ghost=Industry.new() if k>=game.production.FARM else Craft.new()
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
	if t.done: return
	t.tier+=1
	t.progress=1.0
	t.done=true
	apply_tier(t)

# Rebuild services from a saved tier without finishing a pending upgrade.
func apply_tier(t):
	if t.tier==0:
		t.mesh.phase(t.progress)
		return
	t.mesh.phase(1)
	t.mesh.improve(t.recipe,t.tier)
	match t.recipe:
		0:
			if t.service==null:
				completed+=1
				t.service={"pos":t.pos,"extent":t.extent,"kind":DROP,"mesh":t.mesh}
				depots.append(t.service)
				targets.append(t.service)
			t.service.tier=t.tier
		2,3:
			if t.service==null:
				t.service=game.life.bed(t.pos,t.extent,1,"Cottage" if t.recipe==2 else "Cot",t.mesh)
			if t.recipe==2: t.service.capacity=1+t.tier
			else: t.service.healing=3+2*(t.tier-1)
		4: game.market.set_stall(t)
	if t.recipe>=game.production.FARM: game.production.register(t,t.recipe)

func create_site(p,k,turn):
	var dims=RECIPES[k].size
	var bounds=dims if turn%2==0 else Vector2(dims.y,dims.x)
	var building=Industry.new() if k>=game.production.FARM else Craft.new()
	game.road.add_child(building)
	building.position=Vector3(p.x,0,p.y)
	building.rotation.y=turn*PI/2
	building.structure(k)
	if k in [0,2,6,7,8]: building.get_node("Finish").material_override=game.seasons.roofs
	var t={"pos":p,"extent":bounds/2.0,"kind":BUILD,"recipe":k,"turn":turn,"mesh":building,"done":false,"progress":0.0}
	game.nav.obstacle(p.x,p.y,bounds.x,bounds.y)
	t.crop=-1
	t.harvest_size=0
	t.due=0.0
	t.tier=0
	t.service=null
	sites.append(t)
	site_index=sites.size()-1
	targets.append(t)
	return t

func update_node(t):
	if t.kind==STONE:
		t.mesh.scale.y=0.23+0.77*t.left/6.0
	if t.left==0:
		if t.regrow<=0: t.regrow=game.clock+RENEW_HOURS[t.kind]*game.life.HOUR
		depleted.append(t)
		if t.kind==WOOD:
			t.mesh.hide()
			t.trunk.hide()
			t.mesh.set_meta("felled",true)

func replenish():
	for j in range(depleted.size()-1,-1,-1):
		var t=depleted[j]
		if game.clock<t.regrow: continue
		depleted.remove_at(j)
		t.regrow=0.0
		t.left=YIELD_COUNT[t.kind]
		renewed[t.kind]+=t.left
		if t.kind==WOOD:
			t.mesh.remove_meta("felled")
			t.mesh.show()
			t.trunk.show()
		else: update_node(t)

func batch_time():
	var best=1
	for d in depots: best=maxi(best,d.get("tier",1))
	return 5.0-best

func reserved(k):
	var count=0
	for m in game.members:
		if m.current==benches[k]: count+=1
		count+=m.jobs.count(benches[k])
	return count

func needs_batch(k):
	var pending=reserved(k)
	return stock[k]>pending and refined[k]+pending<goals[k]

func process_goods(m,k,who,dt):
	var c=game.career
	m.elapsed+=dt*c.work_rate(who,c.BUILD)
	if m.elapsed<batch_time(): return
	# Other uses of the shared stockpile take priority until the batch finishes.
	if stock[k]>0:
		stock[k]-=1
		spent[k]+=1
		refined[k]+=1
		rack.set_stock(stock)
		c.learn(who,c.BUILD,6)
		last_gain="+1 "+("plank" if k==WOOD else "cut stone")
		last_change=game.clock
	else: game.tell("No "+NAMES[k].to_lower()+" left in storage")
	finish(m)

func upgrade_cost(t):
	return UPGRADES[t.recipe][t.tier-1]

func can_upgrade(t):
	if not t.done or t.tier>=3: return false
	var cost=upgrade_cost(t)
	return refined[0]>=cost[0] and refined[1]>=cost[1]

func salvage(t):
	var raw=RECIPES[t.recipe].cost
	var result=[floori(raw[0]*0.5),floori(raw[1]*0.5),0,0]
	var paid=t.tier if not t.done else t.tier-1
	for j in paid:
		for k in 2: result[2+k]+=UPGRADES[t.recipe][j][k]
	for k in 2: result[2+k]=floori(result[2+k]*0.5)
	return result

func demolish(t):
	# Remove only orders tied to this footprint. Keep other queued work in order.
	for m in game.members:
		var working=m.current!=null and m.current.pos==t.pos
		var reroute=false
		for j in range(m.jobs.size()-1,-1,-1):
			if m.jobs[j]!=null and m.jobs[j].pos==t.pos:
				m.jobs.remove_at(j)
				m.targets.remove_at(j)
				if j==0: reroute=true
		if reroute: m.route.clear()
		if working: finish(m)
		elif reroute and m.current==null: game.plan(m)
	if t.service!=null:
		targets.erase(t.service)
		if t.recipe==0:
			completed-=1
			depots.erase(t.service)
		else: game.life.beds.erase(t.service)
	if t.recipe>=game.production.FARM: game.production.unregister(t)
	if t.recipe==4 and t.tier>0: game.market.set_stall(null)
	var refund=salvage(t)
	for k in 2:
		stock[k]+=refund[k]
		spent[k]-=refund[k]
		refined[k]+=refund[2+k]
	rack.set_stock(stock)
	game.nav.remove_obstacle(Rect2(t.pos-t.extent,t.extent*2))
	targets.erase(t)
	sites.erase(t)
	game.hud.pins.clear()
	t.mesh.queue_free()
	site_index=clampi(site_index,0,maxi(0,sites.size()-1))

func manage(op,index):
	if panel!="build" or game.raid.active: return
	message=""
	if op not in ["remove","confirm"]: confirm_remove=false
	match op:
		"more","less":
			goals[index]=clampi(goals[index]+(1 if op=="more" else -1),0,99)
			return
		"make":
			if not game.selected: message="Select a worker first."
			elif game.members[game.selected[0]].current==benches[index] or game.members[game.selected[0]].jobs.has(benches[index]):
				message="This worker already has that order."
			elif stock[index]<=reserved(index): message="Deliver more "+NAMES[index].to_lower()+" first."
			else:
				var m=game.members[game.selected[0]]
				cancel(m)
				m.running=game.run
				if enqueue(m,benches[index]): message=game.TITLES[game.selected[0]]+" assigned to the stockpile."
			return
	if not sites: return
	var t=sites[site_index]
	match op:
		"browse": site_index=posmod(site_index+index,sites.size())
		"locate":
			panel=""
			game.trail.follow=false
			game.distance=950
			game.center_at(t.pos)
		"construct":
			if not game.selected:
				message="Select builders first."
				return
			if t.done:
				if not can_upgrade(t):
					message="Prepare the materials shown below."
					return
				var cost=upgrade_cost(t)
				for k in 2: refined[k]-=cost[k]
				t.progress=0.0
				t.done=false
			command(t)
			message="Builders assigned." if game.members.any(func(m):return m.jobs.has(t)) else "No clear approach to this site."
		"remove": confirm_remove=true
		"confirm":
			if not confirm_remove: return
			confirm_remove=false
			demolish(t)
			message="Site cleared. Salvage returned to storage."
