extends RefCounted
## The company stays together on an excursion. Mill Lane owns all carried goods
## and advances the same campaign clock for surveys, crossings and lodging.
const SAVE=["flood","route","clues","away","letter","posted","grain","demand","deliveries","last_cart"]
enum { CLOSED, FORD, FERRY, CHARTER, DETOUR }
const ROUTES=["Bridge washed out","Willow Ford","Bell Ferry","Charter causeway","Ridge detour"]
const HOURS=[0,3,2,1,4]
const COST=[0,0,6,0,0]
const WHEAT=[8,6,7,5,7]
const STOCK=[2,6,8,8,4]
const STOPS=["Quayside","Bakehouse","Heron Inn","Weaver’s house"]
var game
var flood=-1
var route=CLOSED
var clues=0
var away=false
var letter=false
var posted=-1
var grain=8
var demand=6
var deliveries=0
var last_cart=-1
var room=0
var surveying=false
var lane:
	get: return game.village.lane

func grain_price():
	return 6 if flood<0 else WHEAT[route]

func flour_price():
	return 7+int(route in [FORD,DETOUR])+int(demand==6)

func cart_hour():
	return 7+HOURS[route]

func tick():
	if flood<0: return
	var today=game.market.day()
	if route==CLOSED and today>=flood+2:
		open_route(DETOUR)
	if route and last_cart<today and game.life.hour()>=cart_hour():
		last_cart=today
		lane.grain=STOCK[route]
		lane.receipt("Odo arrived by "+ROUTES[route]+"   ·   %d wheat"%lane.grain)

func new_day():
	grain=8
	demand=6
	if flood>=0: lane.grain=0 if route else 2

func open_route(which):
	route=which
	surveying=false
	game.career.log_event(0,"Odo’s cart took the "+ROUTES[route]+".")
	if route==FORD: game.career.learn(0,game.career.FORAGE,10)

func ready():
	return not game.trail.escorting and not lane.trading and game.members.all(
		func(m):return m.health>0 and game.village.in_town(m.point))

func advance(hours):
	if not ready(): return false
	for m in game.members: game.life.assign(m,0)
	game.trail.follow=false
	return lane.advance_to(9+game.clock/game.life.HOUR+hours)

func resolve(which):
	if route or flood<0: return ""
	if which==CHARTER and clues!=3: return "Check both the toll slip and the old charter."
	if game.market.silver<COST[which]: return "The ferry needs 6 silver. Survey the ford for free."
	var time=3 if which==FORD else 1
	if not advance(time): return "Gather the company and close the counter first."
	if route: return "The reeve has opened the ridge detour."
	game.market.silver-=COST[which]
	if COST[which]:
		lane.fees+=COST[which]
		lane.receipt("Bell Ferry   −%d"%COST[which])
	open_route(which)
	tick()
	return "Odo is free. "+ROUTES[route]+" is open to everyone."

func action(op,i):
	var market=game.market
	if not away:
		if not lane.present(): return "Travel to Northgate first."
		if op=="flood" and flood<0:
			flood=market.day()
			lane.grain=mini(lane.grain,2)
			game.career.log_event(0,"The mill bridge washed out. Odo is stranded.")
			return "Two days until the reeve opens a detour. Help Odo sooner or wait."
		if flood<0: return ""
		if not route:
			match op:
				"survey":
					surveying=not surveying
					return ""
				"sound":
					if not surveying: return ""
					if i==0: return resolve(FORD)
					if not advance(1): return "Gather the company and close the counter first."
					if route: return "The reeve opened the ridge detour while you were out."
					return "The mill pool is too deep. Look for a gravel bed by the willows."
				"ferry": return resolve(FERRY)
				"slip":
					clues|=1
					return "Odo’s slip charges six silver for a cart of grain."
				"charter":
					clues|=2
					return "The charter exempts grain carts. Only loaded wool carts pay."
				"dispute": return resolve(CHARTER)
			return ""
		if op=="letter" and not letter and posted!=market.day():
			posted=market.day()
			letter=true
			return "Deliver Nell’s letter to the weaver’s house in Alderwick."
	else:
		match op:
			"room","door":
				if i>=0 and i<STOPS.size(): room=i
				return ""
			"smuggle":
				var c=game.village.chronicle
				if room!=3 or not c.watch.marked: return ""
				var receipt=c.Watch.sell(c,22)
				c.log_event(receipt)
				return receipt
			"post":
				if room!=3 or not letter: return ""
				letter=false
				deliveries+=1
				market.silver+=9
				lane.income+=9
				lane.receipt("Letter delivered   +9")
				return "Kit sent her thanks to Nell. You earned 9 silver."
			"buygrain":
				if room!=1: return ""
				if grain<2: return "The granary refills at midnight."
				if market.silver<4: return "You need 4 silver. The return journey is free."
				lane.bag[0]+=2
				grain-=2
				market.silver-=4
				lane.inputs+=4
				lane.receipt("Alderwick   ·   2 wheat   −4")
				return "Two wheat packed for Northgate."
			"sellflour":
				if room!=1: return ""
				if not demand: return "The baker has enough flour for today."
				if not lane.bag[1]: return "Bring flour from Mill Lane in your bag."
				var price=flour_price()
				lane.bag[1]-=1
				demand-=1
				market.silver+=price
				lane.income+=price
				lane.receipt("Alderwick   ·   1 flour   +%d"%price)
				return "Sold one flour for %d silver."%price
			"rest":
				if room!=2: return ""
				if market.silver<3: return "A meal and two hours of rest cost 3 silver."
				if not advance(2): return ""
				market.silver-=3
				lane.fees+=3
				var hero=game.members[0]
				hero.energy=minf(100,hero.energy+45)
				hero.satiety=100
				lane.receipt("Heron Inn   −3")
				return "Supper and a rest. Check the time before crossing."
	if (op=="cross" and not away) or (op=="return" and away):
		if not route or not advance(HOURS[route]): return "Gather everyone in Northgate, finish escorts and close your counter."
		away=not away
		room=0
		return "Welcome to Alderwick. Choose a door." if away else "Back in Northgate. Your purchases are in your bag."
	return ""

static func valid(data):
	if not data is Dictionary or not data.has_all(SAVE): return false
	for k in ["away","letter"]:
		if not data[k] is bool: return false
	for k in ["route","clues","grain","demand","deliveries","last_cart","posted","flood"]:
		if not data[k] is int or data[k]<(-1 if k in ["flood","posted","last_cart"] else 0): return false
	if data.route>DETOUR or data.clues>3 or data.grain>8 or data.grain%2 or data.demand>6: return false
	if (data.route and data.flood<0) or (data.route==CHARTER and data.clues!=3): return false
	if not data.route and (data.away or data.letter or data.deliveries or data.last_cart>=0 or data.posted>=0): return false
	if data.flood<0 and data.clues: return false
	if data.deliveries and data.posted<0: return false
	return not data.letter or (data.posted>=0 and data.posted>=data.flood)
