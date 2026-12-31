extends RefCounted
## Batch counts include orders underway. Reservations come from real worker
## orders, so interruption, travel and load automatically release or restore them.
const FARM=5
const MILL=6
const BAKERY=7
const LODGE=8
const TANNERY=9
const FIRE=-1
const PRODUCER=8
const FIRST=9
const WHEAT=0
const VEG=1
const FLOUR=2
const MEAT=3
const HIDE=4
const LEATHER=5
const ITEMS=["Wheat","Vegetables","Flour","Meat","Hides","Leather"]
const JOBS=[
	{"name":"Sow wheat","verb":"Sowing","site":FARM,"time":4.0,"input":-1,"cost":0,"result":"4 wheat at harvest"},
	{"name":"Plant vegetables","verb":"Planting","site":FARM,"time":3.0,"input":-1,"cost":0,"result":"3 vegetables at harvest"},
	{"name":"Mill flour","verb":"Milling","site":MILL,"time":5.0,"input":WHEAT,"cost":2,"result":"2 wheat → 2 flour"},
	{"name":"Bake bread","verb":"Baking","site":BAKERY,"time":5.0,"input":FLOUR,"cost":2,"result":"2 flour → 5 meals"},
	{"name":"Vegetable stew","verb":"Stewing","site":FIRE,"time":4.0,"input":VEG,"cost":2,"result":"2 vegetables → 3 meals"},
	{"name":"Check snares","verb":"Hunting","site":LODGE,"time":7.0,"input":-1,"cost":0,"result":"2 meat + 1 hide"},
	{"name":"Roast meat","verb":"Roasting","site":FIRE,"time":4.0,"input":MEAT,"cost":1,"result":"1 meat → 2 meals"},
	{"name":"Tan hides","verb":"Tanning","site":TANNERY,"time":6.0,"input":HIDE,"cost":1,"result":"1 hide → 1 leather"},
	{"name":"Sew gambeson","verb":"Stitching","site":TANNERY,"time":8.0,"input":LEATHER,"cost":2,"result":"2 leather → 1 gambeson"}]
const SAVE=["goods","orders","next"]
var goods=[0,0,0,0,0,0]
var orders=[0,0,0,0,0,0,0,0,0]
var next=0
var game
var stations={}
var tasks=[]
var note=""
var last=""
var last_time=-10.0

func setup(g):
	game=g
	register(g.life.hearth,FIRE)

func hours(site,tier,crop=0):
	if site==LODGE: return 8-2*tier
	return game.seasons.growth(game.seasons.season,crop,tier)

func register(site,recipe):
	if stations.has(site.pos): return
	stations[site.pos]=site
	for row in JOBS.size():
		if JOBS[row].site!=recipe: continue
		var task={"kind":FIRST+row,"pos":site.pos,"extent":site.extent}
		if recipe==LODGE:
			# Save the job against the lodge, but walk to the nearby pine line.
			var pine=null
			for t in game.work.resources:
				if t.kind!=0: continue
				if pine==null or site.pos.distance_squared_to(t.pos)<site.pos.distance_squared_to(pine.pos): pine=t
			task.trap=pine
		tasks.append(task)
		game.work.targets.append(task)
	if recipe!=FIRE:
		# Keep placement order even when buildings finish out of order before a reload.
		var order={game.life.hearth.pos:-1}
		for i in game.work.sites.size(): order[game.work.sites[i].pos]=i
		tasks.sort_custom(func(a,b):return order[a.pos]<order[b.pos])
		refresh(site)

func unregister(site):
	stations.erase(site.pos)
	for task in tasks.duplicate():
		if task.pos==site.pos:
			tasks.erase(task)
			game.work.targets.erase(task)

func refresh(site):
	if site.recipe==FARM:
		site.mesh.field_stage(site.crop,site.crop>=0 and game.clock>=site.due)
	elif site.recipe==MILL:
		site.mesh.get_node("Sails").rotation.z=-game.clock*0.6

func tick():
	for site in game.work.sites:
		if site.tier and site.recipe in [FARM,MILL]: refresh(site)

func harvest(task):
	return task.kind-FIRST in [0,1] and stations[task.pos].crop>=0

func title(task):
	return "Harvest" if harvest(task) else JOBS[task.kind-FIRST].verb

func active():
	var current=[]
	for m in game.members:
		if m.current!=null and m.current.kind>=FIRST: current.append(m.current)
		for t in m.jobs:
			if t!=null and t.kind>=FIRST: current.append(t)
	return current

func reserved(row,busy):
	var n=0
	for task in busy:
		if task.kind==FIRST+row and not harvest(task): n+=1
	return n

func unreserved(item):
	var free=goods[item]
	for task in active():
		var spec=JOBS[task.kind-FIRST]
		if spec.input==item: free-=spec.cost
	return maxi(0,free)

func available(row,busy):
	var committed=reserved(row,busy)
	var n=orders[row]-committed
	var spec=JOBS[row]
	if spec.input>=0:
		n=mini(n,floori(float(goods[spec.input])/spec.cost)-committed)
	return n>0

func dispatch(m):
	var busy=active()
	# Reap ripe crops before allocating any new batches.
	for task in tasks:
		if not harvest(task): continue
		var site=stations[task.pos]
		if site.crop!=task.kind-FIRST or site.due>game.clock: continue
		if not busy.any(func(t):return t.pos==task.pos) and game.work.enqueue(m,task): return
	for i in JOBS.size():
		var row=(next+i)%JOBS.size()
		if not available(row,busy): continue
		for task in tasks:
			if task.kind!=FIRST+row: continue
			if busy.any(func(t):return t.pos==task.pos): continue
			var site=stations[task.pos]
			if JOBS[row].site==FARM and (site.crop>=0 or not hours(FARM,site.tier,row)): continue
			if JOBS[row].site==LODGE and site.due>game.clock: continue
			if game.work.enqueue(m,task):
				next=(row+1)%JOBS.size()
				return

func duration(task):
	var spec=JOBS[task.kind-FIRST]
	if harvest(task): return 3.0
	if spec.site in [MILL,BAKERY,TANNERY]:
		return spec.time*(1.0-0.2*(stations[task.pos].tier-1))
	return spec.time

func perform(m,task,who,dt):
	var row=task.kind-FIRST
	var spec=JOBS[row]
	var c=game.career
	var skill=c.FORAGE if spec.site in [FARM,LODGE] else (c.SMITH if spec.site==TANNERY else c.COOK)
	m.elapsed+=dt*c.work_rate(who,skill)
	if m.elapsed<duration(task): return
	var site=stations[task.pos]
	var result=""
	if harvest(task):
		if site.crop==row and site.due<=game.clock:
			var amount=site.harvest_size
			site.harvest_size=0
			goods[row]+=amount
			site.crop=-1
			site.due=0.0
			refresh(site)
			result="+%d "%amount+ITEMS[row].to_lower()
	elif orders[row]>0 and (spec.input<0 or goods[spec.input]>=spec.cost):
		# A worker can be on the way to an open field at the first frost.
		if spec.site==FARM and not hours(FARM,site.tier,row):
			game.work.finish(m)
			return
		orders[row]-=1
		if spec.input>=0: goods[spec.input]-=spec.cost
		match row:
			0,1:
				site.crop=row
				site.harvest_size=game.seasons.YIELDS[game.seasons.season][row]
				site.due=game.clock+hours(FARM,site.tier,row)*game.life.HOUR
				refresh(site)
				result=ITEMS[row]+" planted"
			2:
				goods[FLOUR]+=2
				result="+2 flour"
			3,4,6:
				var portions={3:5,4:3,6:2}[row]+int(c.records[who].focus[1]==c.COOK)
				game.life.meals+=portions
				result="+%d meals"%portions
			5:
				goods[MEAT]+=2
				goods[HIDE]+=1
				site.due=game.clock+hours(LODGE,site.tier)*game.life.HOUR
				result="+2 meat and 1 hide"
			7:
				goods[LEATHER]+=1
				result="+1 leather"
			8:
				game.gear.rack[5]+=1
				result="+1 gambeson on the rack"
	if result:
		c.learn(who,skill,8)
		last=game.TITLES[who]+"    •    "+result
		last_time=game.clock
		game.tell(last)
	game.work.finish(m)

func action(op,id,shift):
	if game.work.panel!="production" or game.raid.active: return
	note=""
	match op:
		"crew":
			var m=game.members[id]
			game.life.assign(m,0 if m.role==PRODUCER else PRODUCER)
		"add","less":
			var step=5 if shift else 1
			var locked=reserved(id,active())
			orders[id]=clampi(orders[id]+(step if op=="add" else -step),locked,99)
			if op=="less" and locked and orders[id]==locked: note="Select the worker and press X to release a batch in progress."
		"page": game.hud.production_panel.page=id
		"site":
			var recipe=JOBS[id].site
			if game.selected and game.work.available(recipe):
				game.action("clearing")
				game.action("blueprint/"+str(recipe))
			else:
				game.work.toggle("build")
				game.work.industry=true
				game.tell("Select builders and check the cost of the "+game.work.RECIPES[recipe].name.to_lower())
		"build":
			game.work.toggle("build")
			game.work.industry=true

static func valid(data):
	if not data is Dictionary or not data.has_all(SAVE): return false
	if not data.next is int or data.next<0 or data.next>=JOBS.size(): return false
	if not data.goods is Array or data.goods.size()!=ITEMS.size(): return false
	if not data.orders is Array or data.orders.size()!=JOBS.size(): return false
	for n in data.goods:
		if not n is int or n<0: return false
	for n in data.orders:
		if not n is int or n<0 or n>99: return false
	return true
