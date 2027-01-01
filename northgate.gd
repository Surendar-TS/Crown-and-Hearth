extends RefCounted
## Mill Lane uses the campaign clock and purse. A sack stays with its owner
## until an explicit transfer, even when the room key expires.
const SAVE=["bag","chest","shelf","key_until","shifts","worked","grain","price","hours","trading",
	"visits","trust","due","extended","asked","advance","history","receipts",
	"wages","income","inputs","fees","rent","cover"]
const BUYERS=["Nell","Torsten","Alda"]
const VISITS=[11,14,17]
const HOURS=[[10,18],[10,13],[13,18]]
const RENT=5
const PAY=12
const ORDER=16
var bag=[0,0]
var chest=[0,0]
var shelf=0
var key_until=0
var shifts=0
var worked=false
var grain=8
var price=7
var hours=0
var trading=false
var visits=["","",""]
var trust=0
var due=0
var extended=false
var asked=false
var advance=0
var history=[]
var receipts=[]
var wages=0
var income=0
var inputs=0
var fees=0
var rent=0
var cover=0
var game
var page=0
var inside=false
var spot=0

func present():
	var hero=game.members[0]
	return not game.village.river.away and hero.health>0 and game.village.in_town(hero.point)

func start(place):
	game.members[0].point=game.nav.free_slot(game.village.SQUARE,[])
	game.trail.tick(0)
	game.village.tick(0)
	game.center_at(game.members[0].point)
	game.village.open(5)
	if place=="room":
		page=1
		game.village.note=action("lease",0)
	else:
		game.market.silver=0
		game.village.note=action("shift",0)

func morning():
	return game.market.day()*24+9

func now():
	return game.market.day()*24+floori(game.life.hour())

func stamp(at):
	return "Day %d, %02d:00"%[1+floori(at/24.0),at%24]

func receipt(message):
	receipts.push_front(game.life.stamp()+"    "+message)
	receipts.resize(mini(6,receipts.size()))

func remember(message):
	game.career.log_event(0,message)
	history.push_front(game.life.stamp()+"    "+message)
	history.resize(mini(5,history.size()))

func profit():
	# Cash basis. A customer's deposit is a liability until delivery.
	return income-inputs-fees-rent-cover

func need(i):
	return 1+int((game.market.day()+i)%3==0)

func limit(i):
	return [6,7,8][i]+int(trust>=2)-int(trust<0)+int(need(i)==2)

func scheduled(i):
	var window=HOURS[hours]
	return window[0]<=VISITS[i] and VISITS[i]<window[1]

func visit(i):
	var qty=need(i)
	if price>limit(i):
		visits[i]="Too dear"
	elif shelf<qty:
		visits[i]="Short of stock"
	else:
		shelf-=qty
		income+=price*qty
		game.market.silver+=price*qty
		visits[i]="Sold %d  ·  +%d"%[qty,price*qty]
	receipt(BUYERS[i]+"    "+visits[i])

func new_day():
	worked=false
	asked=false
	grain=8
	visits=["","",""]
	trading=false

func tick():
	if trading and (not present() or game.raid.active): trading=false
	if not (trading or due or key_until): return
	var at=now()
	if key_until and at>=key_until:
		key_until=0
		inside=false
		game.tell("Key returned. Claim stored goods at 3 Mill Lane.")
	if due and at>=due:
		due=0
		extended=false
		asked=true
		trust=maxi(-2,trust-1)
		remember("Missed supper. Merrin bought flour elsewhere.")
		game.tell("Merrin found another supplier. Check Mill Lane.")
	if trading:
		var hour=at%24
		if hour>=HOURS[hours][1]:
			trading=false
			return
		for i in VISITS.size():
			if scheduled(i) and VISITS[i]==hour and not visits[i]: visit(i)

func advance_to(at):
	# Keep needs, seasons, orders and other travellers running. Stop for combat.
	if game.trail.escorting: return false
	game.life.assign(game.members[0],0)
	var target=(at-9)*game.life.HOUR
	while game.clock<target:
		game.step(minf(0.125,target-game.clock))
		if game.raid.active: return false
	return true

func mill_fee():
	return 0 if shifts>=2 else 2

func complete(substitute):
	if substitute:
		if game.market.silver<12: return "Odo needs 12 silver to cover the delivery."
		game.market.silver-=12
		cover+=12
	else:
		if bag[1]<2: return "Bring two flour in your bag."
		bag[1]-=2
		trust=mini(4,trust+1)
	var total=ORDER-int(extended)*4
	game.market.silver+=total-advance
	income+=total
	var result="Odo supplied Merrin" if substitute else "Delivered flour to Merrin"
	remember(result+" for %d silver."%total)
	receipt(result+"   +%d   (advance %d)"%[total-advance,advance])
	due=0
	extended=false
	asked=true
	advance=0
	return result+". Paid in full."

func action(op,i):
	if op=="lane":
		page=i
		inside=false
		return ""
	if not present(): return "Bring "+game.TITLES[0]+" to Northgate."
	var market=game.market
	var hour=game.life.hour()
	match op:
		"shift":
			if worked: return "One paid shift per day. Come back tomorrow."
			if hour<7 or hour>14: return "Start between 07:00 and 14:00."
			if trading: return "Close the flour counter before working."
			if not advance_to(9+game.clock/game.life.HOUR+4): return "Finish travelling first."
			worked=true
			shifts+=1
			game.career.learn(0,game.career.COOK,12)
			wages+=PAY
			market.silver+=PAY
			receipt("Bess paid mill wages   +%d"%PAY)
			return "Bess paid 12 silver. "+("The stones are yours to use." if shifts>=2 else "One more shift earns free milling.")
		"grain":
			if hour<7 or hour>=18: return "Odo sells grain from 07:00 to 18:00."
			if grain<2: return "Odo is out of wheat. Check River for the next delivery."
			var cost=game.village.river.grain_price()
			if market.silver<cost: return "Work a shift to earn grain money."
			market.silver-=cost
			inputs+=cost
			grain-=2
			bag[0]+=2
			receipt("Odo   ·   2 wheat   −%d"%cost)
			return "Two wheat in your bag."
		"grind":
			if hour<7 or hour>17: return "Start milling between 07:00 and 17:00."
			if trading: return "Close the flour counter before milling."
			if bag[0]<2 or market.silver<mill_fee(): return "Bring two wheat and the milling fee."
			if not advance_to(9+game.clock/game.life.HOUR+1): return "Finish travelling first."
			market.silver-=mill_fee()
			fees+=mill_fee()
			bag[0]-=2
			bag[1]+=2
			game.career.learn(0,game.career.COOK,8)
			receipt("Ground 2 flour   ·   fee %d"%mill_fee())
			return "Two flour ready for Merrin or the counter."
		"lease":
			if market.silver<RENT: return "A night costs 5 silver. Ask Bess for work."
			if key_until>morning()+24: return "You’ve already paid ahead."
			market.silver-=RENT
			rent+=RENT
			key_until=maxi(key_until,morning() if hour>=9 else morning()-24)+24
			receipt("3 Mill Lane   ·   rent   −5")
			return "Your key fits the room above the shop."
		"endlease":
			key_until=0
			inside=false
			return "Key returned. Your chest stays here for collection."
		"enter":
			if key_until:
				inside=true
				spot=0
		"walk":
			if inside: spot=i
		"store","take":
			if op=="take" and not key_until:
				bag[i]+=chest[i]
				chest[i]=0
				return "Collected from the keeper."
			if not inside or spot!=1: return "Walk to the chest first."
			var delta=1 if op=="store" else -1
			if bag[i]-delta>=0 and chest[i]+delta>=0:
				bag[i]-=delta
				chest[i]+=delta
		"sleep":
			if not inside or spot!=2: return "Walk to the bed first."
			if trading: return "Close the counter before resting."
			var wake=morning()-2+24*int(hour>=7)
			if wake>key_until: return "Renew the key to stay until morning."
			var rest=clampf((wake-9-game.clock/game.life.HOUR)/6.0,0,1)
			if not advance_to(wake): return "Finish travelling first."
			var hero=game.members[0]
			hero.energy=minf(100,hero.energy+100*rest)
			hero.health=minf(100,hero.health+35*rest)
			return "Morning at Mill Lane. Check your key before 09:00."
		"stock","unstock":
			var delta=1 if op=="stock" else -1
			if bag[1]-delta>=0 and shelf+delta>=0:
				bag[1]-=delta
				shelf+=delta
		"price": price=clampi(price+i,4,10)
		"hours":
			if trading: return "Close the counter before changing hours."
			hours=(hours+1)%HOURS.size()
		"counter":
			if trading:
				trading=false
				return "Shutters closed. Unsold flour stays on the shelf."
			if hour>=HOURS[hours][1]: return "Too late today. Try another schedule or wait until morning."
			if not shelf: return "Move flour from your bag to the shelf first."
			trading=true
			for j in VISITS.size():
				if hour>=VISITS[j] and not visits[j]: visits[j]="Passed by"
			return "Open during posted hours. Wait here or close the panel to let time pass."
		"wait":
			var until=now()+1
			if trading:
				until=market.day()*24+HOURS[hours][1]
				for j in VISITS.size():
					if scheduled(j) and hour<VISITS[j]: until=mini(until,market.day()*24+VISITS[j])
			if not advance_to(until): return "Finish travelling first."
			return "Time passed. Check receipts and deadlines."
		"promise","credit":
			if asked or due or hour<6 or hour>=18: return "Merrin takes one order a day before 18:00."
			if advance: return "Repay the old advance before taking another order."
			if op=="credit":
				if trust<1: return "Deliver an order first to earn trust."
				advance=6
				market.silver+=advance
				receipt("Advance from Merrin   +6")
			due=market.day()*24+18
			asked=true
			remember("Promised Merrin two flour by supper.")
			return "Deliver two flour from your bag before 18:00."
		"extend":
			if due and not extended:
				due+=24
				extended=true
				remember("Merrin agreed to wait a day for 4 less.")
		"deliver","cover":
			if due: return complete(op=="cover")
		"repay":
			if not due and advance and market.silver>=advance:
				market.silver-=advance
				receipt("Repaid Merrin   −%d"%advance)
				advance=0
				return "Debt cleared."
			return "Earn enough silver to repay Merrin."
	return ""

static func valid(data):
	if not data is Dictionary or not data.has_all(SAVE): return false
	for key in ["worked","trading","extended","asked"]:
		if not data[key] is bool: return false
	for key in ["shelf","key_until","shifts","grain","price","hours","due","advance","wages","income","inputs","fees","rent","cover"]:
		if not data[key] is int or data[key]<0: return false
	if not data.trust is int or data.trust< -2 or data.trust>4: return false
	if data.hours>=HOURS.size() or data.price<4 or data.price>10 or data.grain>8: return false
	if data.advance not in [0,6] or (data.extended and not data.due): return false
	if data.grain%2 or (data.due and data.due%24!=18) or (data.key_until and data.key_until%24!=9): return false
	for pair in [data.bag,data.chest]:
		if not pair is Array or pair.size()!=2: return false
		for qty in pair:
			if not qty is int or qty<0: return false
	if not data.visits is Array or data.visits.size()!=3: return false
	for lines in [data.visits,data.history,data.receipts]:
		if not lines is Array or lines.size()>6: return false
		for line in lines:
			if not line is String or line.length()>160: return false
	return true
