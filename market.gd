extends Node3D
## Daily visitors, a shared purse and orders backed by physical camp goods.
const Craft=preload("res://craft.gd")
const Traveller=preload("res://marcher.gd")
const Figure=preload("res://figure.gd")
const STOP=Vector2(-195,-490)
const VISITORS=["Marta of Wick","Oswin Vale"]
const TRADERS=[
	{"garb":3,"cut":3,"hat":0,"hair":3,"skin":1,"beard":0,"cloth":2,"dye":5,"face":2,"weapon":0,"build":0,"belt":1},
	{"garb":1,"hat":1,"hair":5,"beard":3,"skin":3,"cloth":5,"dye":3,"face":3,"weapon":0,"belt":1}]
const NAMES=["Rowan","Ansel","Sigrid"]
const FEE=[24,28,32]
const RECRUITS=[
	{"garb":1,"cut":2,"hat":0,"hair":4,"skin":3,"beard":0,"cloth":1,"dye":2,"face":2,"weapon":0,"build":0,"belt":1},
	{"garb":2,"cut":1,"hat":2,"hair":1,"beard":2,"skin":2,"cloth":5,"dye":4,"face":1,"weapon":0,"build":2,"belt":1},
	{"garb":2,"cut":3,"hat":0,"cape":2,"hair":3,"skin":2,"cloth":3,"dye":2,"face":0,"beard":0,"weapon":0,"belt":2}]
# Goods 0–2 belong to the stockpile and pantry. The rest follow armoury IDs.
const BUY=[5,6,5,20,18,12,16,12,13,30]
const SELL=[2,3,2,11,10,6,9,6,7,17]
const STOCK=[[12,8,8,2,1,2,2,1,2,1],[8,12,6,1,2,2,1,3,1,2]]
const CONTRACTS=[
	[["Bridge repairs",0,5,21],["Road patrol",2,4,16]],
	[["Mill foundations",1,5,24],["Village levy",7,2,22]]]
const SAVE=["silver","funds","goods","visit","orders","hires","imports","exports"]
var silver=32
var funds=100
var goods=[]
var visit=-1
var orders=[0,0]
var hires=[]
var imports=[0,0]
var exports=[0,0]
var tab=0
var pending=-1
var note=""
var stall
var game
var trader
var cart
var travelling=false
var vendor:int:
	get: return visit%2

func setup(g):
	game=g
	cart=Craft.new()
	add_child(cart)
	cart.wagon()
	tick(0)

func day():
	return floori((game.clock/game.life.HOUR+9)/24)

func closing():
	return 20+stall.tier if stall!=null else 18

func is_open():
	var hour=game.life.hour()
	return hour>=8 and hour<closing() and not game.raid.active

func location():
	return STOP if stall==null else stall.pos

func set_stall(site):
	stall=site
	position_visitor(0)

func new_visitor():
	if is_instance_valid(trader):
		trader.hide()
		trader.queue_free()
	trader=Traveller.new()
	add_child(trader)
	trader.setup(Figure.DEFAULT.merged(TRADERS[vendor],true),vendor)

func tick(dt):
	if visit!=day():
		visit=day()
		goods=STOCK[vendor].duplicate()
		funds=100
		orders=[0,0]
		new_visitor()
	position_visitor(dt)

func position_visitor(dt):
	var h=game.life.hour()
	var open=is_open()
	travelling=(h>=7 and h<8) or (h>=closing() and h<closing()+1)
	if h>=closing():
		for j in 2:
			if orders[j]==1: orders[j]=3
	trader.visible=(open or travelling) and not game.raid.active
	cart.visible=trader.visible and (travelling or stall==null)
	if not trader.visible: return
	if open and stall!=null:
		trader.position=stall.mesh.transform*Vector3(0,14,28)
		trader.rotation.y=stall.mesh.rotation.y
		trader.speed=0
	else:
		var incoming=h<8
		var progress=clampf(h-7 if incoming else 1.0-(h-closing()),0,1)
		var p=Vector2(-155,-1940).lerp(STOP,progress)
		cart.position=Vector3(p.x,0,p.y-84)
		trader.point=p+Vector2(0,69)
		trader.rotation.y=(0.0 if incoming else PI) if travelling else 0.91
		trader.speed=92 if travelling else 0
		cart.rotation.y=PI if travelling and not incoming else 0
		if travelling and not incoming:
			trader.point=p-Vector2(0,69)
			cart.position.z=p.y+84
	trader.animate(dt)

func label(id):
	return ["Timber","Stone","Meal"][id] if id<3 else game.gear.NAMES[id-3]

func owned(id):
	if id<2: return game.work.stock[id]
	if id==2: return game.life.meals
	return game.gear.rack[id-3]

func change(id,amount):
	if id<2:
		game.work.stock[id]+=amount
		if amount>0: imports[id]+=amount
		else: exports[id]-=amount
		game.work.rack.set_stock(game.work.stock)
	elif id==2: game.life.meals+=amount
	else: game.gear.rack[id-3]+=amount

func price(id,buying):
	var deal=1 if stall!=null else 0
	var specialty=(vendor==0 and id in [0,2,6]) or (vendor==1 and id in [1,4,9])
	if buying: return maxi(SELL[id]+deal+1,BUY[id]-deal-int(specialty))
	return SELL[id]+deal

func trade(id,buying):
	if not is_open(): return "Trading is closed."
	var cost=price(id,buying)
	if buying and not goods[id]: return "The trader has sold out of this item."
	if buying and silver<cost: return "You need more silver."
	if not buying and not owned(id):
		return "Return spare equipment to the rack in Gear [L]." if id>=3 else "There is none in camp storage."
	if not buying and funds<cost: return "The trader cannot afford this item."
	var amount=1 if buying else -1
	silver-=amount*cost
	funds+=amount*cost
	goods[id]-=amount
	change(id,amount)
	return ("Bought " if buying else "Sold ")+label(id).to_lower()+" for %d silver."%cost

func action(op,id):
	note=""
	if op in ["hire","confirm_hire"] and (game.members.size()>=6 or id not in [0,1]):
		note="The company can have up to six companions."
		return
	if op=="shop":
		tab=id
		pending=-1
		return
	if not is_open():
		note="Come back during the trader’s visit."
		return
	match op:
		"buy","sell": note=trade(id,op=="buy")
		"sign":
			if orders[id]!=0: return
			orders[id]=1
			note="Order accepted. Deliver before %02d:00 today."%closing()
		"deliver":
			if orders[id]!=1: return
			var job=CONTRACTS[vendor][id]
			if owned(job[1])<job[2]:
				note="Gather the full order in camp storage first."
				return
			change(job[1],-job[2])
			orders[id]=2
			silver+=job[3]
			note="Order fulfilled. Received %d silver."%job[3]
		"hire":
			if id in hires: return
			if silver<FEE[id]:
				note="Earn %d more silver to hire %s."%[FEE[id]-silver,NAMES[id]]
				return
			pending=id
			note="Confirm a one-time payment of %d silver for %s."%[FEE[id],NAMES[id]]
		"confirm_hire":
			if pending!=id or id in hires or silver<FEE[id]: return
			var reserved=game.members.map(func(m):return m.point)
			reserved.append(trader.point)
			var spot=game.nav.free_slot(location()+Vector2(118,130),reserved)
			if not spot.is_finite():
				note="There is no room for a recruit here."
				return
			silver-=FEE[id]
			enlist(id,spot)
			pending=-1
			note="%s joined the company. Press %d to select them."%[NAMES[id],game.members.size()]

func enlist(id,spot):
	if id in hires or game.members.size()>=6: return
	hires.append(id)
	var index=game.members.size()
	var m=Traveller.new()
	game.members.append(m)
	game.TITLES.append(NAMES[id])
	game.career.join_member(4+id)
	game.styles.append(Figure.DEFAULT.merged(RECRUITS[id],true))
	game.add_child(m)
	m.setup(game.styles[index],index)
	m.point=spot
	var kit={"weapon":3,"armour":5,"shield":false,"bag":[0,0,0,1,0,1,0]} if id==0 else {"weapon":1,"armour":6,"shield":true,"bag":[0,1,0,0,1,0,1]}
	if id==2: kit={"weapon":0,"armour":6,"shield":true,"bag":[1,0,0,0,1,0,1]}
	game.gear.kits.append(kit)
	game.gear.refresh(index)
	game.hud.add_portrait(index)

func capture():
	return game.saves.values(self,SAVE)

func restore(data):
	for key in SAVE:
		if key!="hires": set(key,data[key])
	for id in data.hires: enlist(id,Vector2.ZERO)
	new_visitor()
	position_visitor(0)
