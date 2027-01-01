extends Node
## Camp duties use the same queue as explicit player orders. Only idle workers
## look for another task. A bed is reserved from dispatch through waking up.
const HOUR=16.0
const HEARTH_POS=Vector2(1450,133)
const FORAGE=4
const COOK=5
const REST=6
const ROLES=["Manual","Woodcutter","Miner","Builder","Forager","Cook","Sawyer","Mason","Producer"]
var game
var work
var beds=[]
var patches=[]
var hearth
var food=6
var meals=2

func setup(g):
	game=g
	work=g.work
	bed(Vector2(1060,-260),Vector2(156,140),1,"Tent")
	hearth={"pos":HEARTH_POS,"extent":Vector2(58,58),"kind":COOK}
	work.targets.append(hearth)
	for origin in [Vector2(540,-372),Vector2(-545,210),Vector2(1340,-720),Vector2(-810,-1010)]:
		var p=g.nav.free_slot(origin,[])
		var shrub=work.Craft.new()
		g.road.add_child(shrub)
		shrub.position=Vector3(p.x,0,p.y)
		shrub.berries()
		var patch={"pos":p,"kind":FORAGE,"extent":Vector2(37,37),"mesh":shrub,"left":6,"regrow":0.0}
		patches.append(patch)
		work.targets.append(patch)

func bed(pos,extent,count,label,mesh=null):
	var b={"pos":pos,"kind":REST,"extent":extent,"capacity":count,"label":label,"mesh":mesh}
	beds.append(b)
	work.targets.append(b)
	return b

func vacancies(b):
	var slots=b.capacity
	for m in game.members:
		if m.current==b or m.jobs.has(b): slots-=1
	return slots

func capacity():
	var n=0
	for b in beds: n+=b.capacity
	return n

func stamp(hours_ahead=0):
	var mins=floori(game.clock*60/HOUR+0.0000001)+540+hours_ahead*60
	return "Day %d    %02d:%02d"%[1+floori(mins/1440.0),floori(mins/60.0)%24,mins%60]

func hour():
	return fposmod(9+game.clock/HOUR,24)

func tick(dt):
	work.replenish()
	for patch in patches:
		if patch.left==0 and game.clock>=patch.regrow:
			patch.left=6
			patch.mesh.get_node("Fruit").show()
	for m in game.members:
		var asleep=m.current!=null and m.current.kind==REST
		m.satiety=maxf(0,m.satiety-dt/HOUR*(2 if asleep else 5))
		if asleep: continue
		m.energy=maxf(0,m.energy-dt/HOUR*(5 if m.current!=null or m.route else 3))
		if m.satiety<=35 and meals>0: eat(m)
		if game.raid.active or not m.role or m.current!=null or m.targets or game.clock<m.next_job: continue
		m.next_job=game.clock+1.0
		if (m.energy<24 or m.health<50) and rest(m,false): continue
		var choices=[]
		match m.role:
			1,2:
				if m.load_count() and (m.auto_haul or m.load_count()==work.CAP):
					if m.auto_haul: work.enqueue(m,work.nearest_depot(m.point))
					continue
				if m.tool in [-1,m.role-1]:
					for r in work.resources:
						if r.kind==m.role-1 and r.left>0: choices.append(r)
			3:
				for site in work.sites:
					if not site.done: choices.append(site)
			4:
				for patch in patches:
					if patch.left>0: choices.append(patch)
			5:
				if food>=2 and meals<12: choices.append(hearth)
			6,7:
				var k=m.role-6
				if work.needs_batch(k): choices.append(work.benches[k])
			8: game.production.dispatch(m)
		dispatch(m,choices)

func dispatch(m,choices):
	choices.sort_custom(func(a,b):return a.pos.distance_squared_to(m.point)<b.pos.distance_squared_to(m.point))
	for t in choices:
		if work.enqueue(m,t): return true
	return false

func assign(m,role):
	work.cancel(m)
	m.role=role
	m.next_job=0
	m.running=game.run
	if role in [1,2]:
		m.auto_haul=true
		m.tool=-1
	m.refresh_gear()

func eat(m):
	if meals==0:
		game.tell("Cook more meals at the watchfire")
	elif m.satiety>=99:
		game.tell("Already full")
	else:
		meals-=1
		m.satiety=minf(100,m.satiety+65)
		game.career.update_spirit(game.members.find(m),4,0)

func rest(m,manual=true):
	if m.current!=null and m.current.kind==REST: return true
	var choices=beds.filter(func(b):return vacancies(b)>0 or m.jobs.has(b))
	if not choices:
		if manual: game.tell("All beds reserved. Build another cot.")
		return false
	if manual: work.cancel(m)
	return dispatch(m,choices)

func perform(m,t,dt):
	var c=game.career
	var i=game.members.find(m)
	m.elapsed+=dt*(1.0 if t.kind==REST else c.work_rate(i,c.FORAGE if t.kind==FORAGE else c.COOK))
	match t.kind:
		FORAGE:
			if t.left==0: work.finish(m)
			elif m.elapsed>=2:
				t.left-=1
				food+=1
				c.learn(i,c.FORAGE,8)
				if not t.left:
					t.regrow=game.clock+HOUR*8
					t.mesh.get_node("Fruit").hide()
				work.finish(m)
		COOK:
			if food<2:
				game.tell("Forage for two portions of berries")
				work.finish(m)
			elif m.elapsed>=4:
				food-=2
				var servings=4 if c.records[i].focus[1]==c.COOK else 3
				meals+=servings
				c.learn(i,c.COOK,12)
				game.tell("Porridge ready    +%d meals"%servings)
				work.finish(m)
		REST:
			m.energy=minf(100,m.energy+dt*2.5)
			m.health=minf(100,m.health+dt*t.get("healing",3.0))
			if m.energy>=100 and m.health>=100: work.finish(m)
