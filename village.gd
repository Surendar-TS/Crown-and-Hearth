extends Node3D
## Northgate's services share the existing purse, equipment and stockpile.
## Resident positions are sampled from the same clock as the camp and escort.
const SQUARE=Vector2(0,-6620)
const VENUES=["Guildhall","Rowan Inn","Forge","Market"]
const NAMES=["Reeve Alda","Merrin","Torsten","Lina","Odo","Nell"]
const ROLES=["Village reeve","Innkeeper","Blacksmith","Market trader","Carter","Weaver"]
const STYLES=[
	{"garb":3,"dye":3,"cloth":6,"hair":5,"cut":3,"beard":0,"face":3,"skin":2,"hat":0,"cape":1},
	{"garb":0,"dye":4,"cloth":5,"hair":3,"cut":1,"beard":4,"build":2,"hat":1,"cape":0},
	{"garb":1,"cloth":0,"dye":5,"hair":1,"beard":3,"cut":4,"skin":3,"build":2,"cape":0},
	{"garb":3,"dye":2,"hair":0,"cloth":5,"beard":0,"cut":2,"skin":4,"build":0,"face":2,"cape":1},
	{"garb":0,"cloth":1,"hair":4,"beard":2,"hat":1,"dye":1,"cape":0},
	{"garb":3,"cloth":4,"cut":3,"hair":4,"beard":0,"dye":5,"cape":0}]
const LORE=[
	["Why the bell?", "When the road was cut, we rang it to lead stragglers home.","Now we ring it when a cart gets through."],
	["Who is Sigrid?", "She kept the gate through two winters. She wants to see","what lies south of the pass. She brings her own sword and mail."],
	["How do patterns work?", "I send a copy south to your armourer. Switch weapons or","hire someone tomorrow and the same improvements apply."],
	["How do I get a better price?", "Do a job for Alda and I’ll lower my prices. Finish a second","and I’ll pay you an extra silver for every item."]]
const HOURS=[[7,20],[6,23],[7,19],[8,19]]
const WORK=[Vector2(0,-7175),Vector2(-520,-6735),Vector2(558,-6665),Vector2(507,-6200),Vector2(800,-6325),Vector2(-505,-6460)]
const HOMES=[Vector2(1190,-6910),Vector2(-1160,-6900),Vector2(1330,-6240),Vector2(1075,-6240),Vector2(-1250,-6240),Vector2(-1090,-6240)]
const QUESTS=["A safe road","Supper for the watch","The missing seal"]
const NEED=["Map both camps or defeat patrols","Deliver 4 meals","Open the lost strongbox"]
const LINES=[
	["My watch can hold the gate, but not the whole road.","Map both camps in the journal [N] or drive off the patrols."],
	["Four sentries have the night watch. Their cook is ill.","Can you spare four prepared meals from your stores?"],
	["Our seal was locked in a carter’s chest west of the road.","Find it between the camps. Keep the silver inside."]]
const PAY=[28,18,22]
const PATTERNS=["Tempered edges","Steel arrowheads","Reinforced seams"]
const BONUS=["+4 melee damage, including backup knives","+4 arrow damage","+8 points of protection on worn armour"]
const COST=[22,18,26]
const GOODS=[0,1,2,6,8,9]
const STOCK=[12,10,12,3,3,2]
# Each household buys once per market day. A large order earns less per unit.
const RENT=4
const CUSTOMERS=[1,4,5]
const WANTS=[[2,11,12,13],[0,1,16,0],[1,14,15,10]]
var renting=false
var sales=[0,0,0]
var chronicle=preload("res://chronicle.gd").new()
var river=preload("res://river.gd").new()
var lane=preload("res://northgate.gd").new()
var at_stall=false
const SAVE=["quests","upgrades","rumour","day","purse","stock","visited"]
var game
var houses=preload("res://borough.gd").new()
var people=[]
var schedules=[]
var quests=[0,0,0]
var upgrades=[false,false,false]
var rumour=false
var visited=false
var day=-1
var purse=0
var stock=[]
var tab=0
var story=-1
var pending=-1
var note=""
var local=false
var reputation:int:
	get: return quests.count(2)

func setup(g):
	game=g
	chronicle.game=g
	lane.game=g
	river.game=g
	add_child(houses)
	houses.build(g)
	for i in STYLES.size():
		var m=g.Marcher.new()
		add_child(m)
		m.setup(style(i),i)
		people.append(m)
		schedules.append(routine(i))
	tick(0)

func style(i):
	return game.Studies.Figure.DEFAULT.merged(STYLES[i],true).merged({"weapon":0,"hands":0,"belt":1},true)

func routine(i):
	# Walk the same collision grid as the company. Stop at home at night.
	var home=game.nav.free_slot(HOMES[i],[])
	var post=game.nav.free_slot(WORK[i],[])
	var supper=game.nav.free_slot(Vector2(-314-i*64,-6660+107*(i%2)),[])
	var start=HOURS[i][0] if i<4 else 7
	var end=HOURS[i][1] if i<4 else 17
	var stops=[[0,home],[start-1.5,home],[start,post]]
	if i>=4:
		var stop=game.nav.free_slot(Vector2(160,-6800+(i-4)*395),[])
		stops.append_array([[10,post],[11,stop],[13,stop],[14,post]])
	stops.append([end,post])
	if i!=1: stops.append_array([[end+1,supper],[22,supper]])
	stops.append([24,home])
	var legs=[]
	for j in range(1,stops.size()):
		var a=stops[j-1]
		var b=stops[j]
		var path=[a[1]]
		if a[1]!=b[1]: path.append_array(game.nav.path(a[1],b[1]))
		var length=0.0
		for k in range(1,path.size()): length+=path[k-1].distance_to(path[k])
		legs.append({"from":a[0],"until":b[0],"path":path,"length":length})
	return legs

func locate(i,hour,dt):
	var m=people[i]
	for leg in schedules[i]:
		if hour>=leg.until: continue
		var duration=leg.until-leg.from
		var remaining=leg.length*(hour-leg.from)/duration
		m.point=leg.path[0]
		m.speed=leg.length/(duration*game.life.HOUR)
		m.rotation.y=[0.25,0.51,-0.72,-0.53,-1.3,1.5][i]
		for k in range(1,leg.path.size()):
			var a=leg.path[k-1]
			var b=leg.path[k]
			var d=a.distance_to(b)
			if remaining<=d:
				m.point=a.move_toward(b,remaining)
				m.rotation.y=atan2(b.x-a.x,b.y-a.y)
				break
			remaining-=d
		m.visible=leg.from>0
		if m.visible: m.animate(dt)
		break

func tick(dt):
	if day!=game.market.day():
		day=game.market.day()
		lane.new_day()
		river.new_day()
		chronicle.new_day()
		stock=STOCK.duplicate()
		purse=120
		renting=false
		sales=[0,0,0]
	lane.tick()
	river.tick()
	local=game.members.any(func(m):return m.health>0 and in_town(m.point))
	if local and not visited:
		visited=true
		var t=game.trail
		for x in [-1050,0,1050]:
			for z in [-7330,-6330]:
				t.uncover(Vector2i(((Vector2(x,z)-t.ORIGIN)/t.STEP).floor()))
		t.fog.update(t.image)
		game.tell("Northgate    •    Press U to talk")
		game.hint_time=4
	# Avoid animating distant villagers. All positions derive from time.
	visible=visited or game.focus.y< -3900
	if not local and game.focus.y>= -3900: return
	var hour=game.life.hour()
	for i in people.size(): locate(i,hour,dt)
	if river.flood>=0 and river.last_cart!=day: people[4].hide()
	houses.update_lamps(game.clock,hour)

static func in_town(p):
	return p.y<=-5925 and absf(p.x)<1530

func rank_title():
	return ["Strangers","Known","Trusted","Honoured"][reputation]

func available(i):
	return local and not game.raid.active and game.life.hour()>=HOURS[i][0] and game.life.hour()<HOURS[i][1]

func open(i):
	game.work.toggle("village")
	switch_to(i)

func switch_to(i):
	lane.inside=false
	at_stall=i==4
	tab=3 if at_stall else i
	story=-1
	pending=-1
	note=""

func ready_for(i):
	match i:
		0: return (game.trail.charted[0] and game.trail.charted[1]) or game.trail.cleared.count(true)==2
		1: return game.life.meals>=4
		_: return game.trail.opened[2]

func report(i):
	match i:
		0:
			if game.trail.cleared.count(true)==2: return "Both patrols defeated"
			return "%d of 2 camps mapped"%game.trail.charted.slice(0,2).count(true)
		1: return "%d meals in storage"%game.life.meals
		_: return "Seal recovered" if game.trail.opened[2] else "Search west of the road"

func price(i,buy):
	var id=GOODS[i]
	var m=game.market
	# Avoid a profitable loop with the travelling merchants.
	if buy: return maxi(m.SELL[id]+2,m.BUY[id]-int(reputation>=1)-int(reputation>=3))
	return m.SELL[id]+int(reputation>=2)

func trade(i,buy):
	var id=GOODS[i]
	var m=game.market
	var cost=price(i,buy)
	if buy and not stock[i]: return "Sold out until tomorrow."
	if buy and m.silver<cost: return "You need more silver."
	if not buy and m.owned(id)<1: return "Nothing to sell from shared storage."
	if not buy and purse<cost: return "The stall has run out of silver."
	var qty=1 if buy else -1
	m.change(id,qty)
	stock[i]-=qty
	m.silver-=qty*cost
	purse+=qty*cost
	return ("Bought " if buy else "Sold ")+m.label(id).to_lower()+" for %d silver."%cost

func wanted(i,days_ahead=0):
	return WANTS[i][(day+days_ahead)%WANTS[i].size()]

func takings(i,qty):
	return qty*(game.market.BUY[wanted(i)]+(3 if qty==1 else 0))

func revenue():
	var total=0
	for i in sales.size(): total+=takings(i,sales[i])
	return total

func serve(op,i):
	var m=game.market
	if op=="rent":
		if renting: return
		if m.silver<RENT:
			note="You need %d silver to rent the stall."%RENT
			return
		m.silver-=RENT
		renting=true
		note="The stall is yours until 19:00 today."
		return
	if op not in ["single","bulk"] or not renting or i<0 or i>=sales.size() or sales[i]: return
	var qty=1 if op=="single" else 3
	var id=wanted(i)
	if m.available(id)<qty:
		note="Need %d × %s. You have %d free after reservations."%[qty,m.label(id),m.available(id)]
		return
	m.change(id,-qty)
	sales[i]=qty
	var paid=takings(i,qty)
	m.silver+=paid
	note="%s bought %d × %s for %d silver."%[NAMES[CUSTOMERS[i]],qty,m.label(id).to_lower(),paid]
	game.career.log_event(0,note)

func fee(i):
	return game.market.FEE[i]-2*reputation

func recruit(i,confirm):
	var m=game.market
	if i in m.hires or game.members.size()>=6: return "There are no open places."
	if m.silver<fee(i): return "You need more silver."
	if not confirm:
		pending=i
		return "Confirm the permanent hire. Your company can have six members."
	if pending!=i: return "Choose someone to hire first."
	var spot=game.nav.free_slot(Vector2(-389,-6606),game.members.map(func(person):return person.point))
	if not spot.is_finite(): return "The inn yard is crowded. Make room first."
	pending=-1
	m.silver-=fee(i)
	m.enlist(i,spot)
	return m.NAMES[i]+" joined the company at the inn."

func quest(i):
	if quests[i]==2: return
	if quests[i]==0:
		quests[i]=1
		note="Accepted    •    "+NEED[i]
	elif not ready_for(i):
		note=report(i)
	else:
		if i==1: game.life.meals-=4
		quests[i]=2
		game.market.silver+=PAY[i]
		note="Earned %d silver. Your company is now %s in Northgate."%[PAY[i],rank_title()]
		story=-1

func action(op,i):
	if game.work.panel!="village" or game.raid.active: return
	if river.away:
		note=river.action(op,i)
		return
	if op=="go":
		game.trail.march(7)
		return
	if op=="view":
		game.work.panel=""
		game.trail.follow=false
		game.distance=1530
		game.orbit=-0.18
		game.pitch=0.75
		game.center_at(SQUARE+Vector2(0,-236))
		return
	if op=="page":
		switch_to(i)
		return
	if tab==6:
		note=river.action(op,i)
		return
	if tab==5:
		note=lane.action(op,i)
		return
	if not available(tab): return
	if at_stall:
		note=""
		serve(op,i)
		return
	if op=="lore":
		story=-1 if story==-2 else -2
		pending=-1
		note=""
		return
	var m=game.market
	note=""
	match tab:
		0:
			if op=="ask": story=i
			if op=="quest" and story==i: quest(i)
		1:
			if op in ["hire","confirm"]: note=recruit(i,op=="confirm")
			elif op=="rumour":
				rumour=true
				story=0
				pending=-1
			elif op=="bed":
				pending=-1
				if m.silver<6:
					note="A hot supper and beds cost 6 silver."
					return
				var stayed=0
				for person in game.members:
					if not in_town(person.point): continue
					if person.health>=100 and person.energy>=100 and person.satiety>=100: continue
					person.health=minf(100,person.health+35)
					game.career.update_spirit(game.members.find(person),8,1)
					person.energy=100
					person.satiety=100
					stayed+=1
				if stayed:
					m.silver-=6
					note="Supper and rest for %d    •    Up to 35 HP restored each."%stayed
				else: note="Everyone here is already rested."
		2:
			if op=="forge" and not upgrades[i]:
				var cost=COST[i]-2*reputation
				if m.silver<cost: note="You need %d more silver."%(cost-m.silver)
				else:
					m.silver-=cost
					upgrades[i]=true
					note=PATTERNS[i]+" applied to all matching gear."
		3:
			if op in ["buy","sell"]: note=trade(i,op=="buy")

func capture():
	var data=game.saves.values(self,SAVE)
	data.chronicle=game.saves.values(chronicle,chronicle.SAVE)
	data.river=game.saves.values(river,river.SAVE)
	data.lane=game.saves.values(lane,lane.SAVE)
	data.renting=renting
	data.sales=sales
	return data

func restore(data,version=27):
	game.saves.apply_values(self,data,SAVE)
	if version>=27: game.saves.apply_values(chronicle,data.chronicle.duplicate(true),chronicle.SAVE)
	if version>=26:
		game.saves.apply_values(river,data.river,river.SAVE)
		if river.away:
			game.work.panel="village"
			switch_to(6)
	if version>=25: game.saves.apply_values(lane,data.lane.duplicate(true),lane.SAVE)
	renting=data.get("renting",false)
	sales=data.get("sales",[0,0,0]).duplicate()
	tick(0)

static func valid(data,version=27):
	if not data is Dictionary or not data.has_all(SAVE): return false
	if version>=27 and not preload("res://chronicle.gd").valid(data.get("chronicle"),data.day): return false
	if version>=26:
		if not preload("res://river.gd").valid(data.get("river")): return false
		if not data.day is int or maxi(data.river.flood,maxi(data.river.posted,data.river.last_cart))>data.day: return false
	if version>=25 and not preload("res://northgate.gd").valid(data.get("lane")): return false
	if version>=24:
		if not data.get("renting") is bool or not data.get("sales") is Array or data.sales.size()!=CUSTOMERS.size(): return false
		for qty in data.sales:
			if not qty is int or qty not in [0,1,3] or (qty and not data.renting): return false
	if not data.rumour is bool or not data.visited is bool: return false
	if not data.quests is Array or data.quests.size()!=3 or not data.upgrades is Array or data.upgrades.size()!=3: return false
	if not data.stock is Array or data.stock.size()!=GOODS.size(): return false
	for q in data.quests:
		if q not in [0,1,2]: return false
	for u in data.upgrades:
		if not u is bool: return false
	for n in data.stock:
		if not n is int or n<0: return false
	return data.purse is int and data.purse>=0 and data.day is int and data.day>=0
