extends RefCounted
## Midnight settles communal accounts even when the company is across the river.
const Home=preload("res://household.gd")
const PATRONS=["Independent","Harland","Maud"]
const DUES=["Exempt","Penny","Double"]
const PETITIONS=["Flooded cottages","Orphaned apprentices","A carter’s broken axle"]

static func hamlet():
	return {"resident":false,"land":false,"well":false,"market":false,"stores":0,"families":0,
		"support":0,"fund":0,"reeve":false,"roads":false,"dues":1}

static func initial():
	return {"patron":0,"duty":false,"merit":0,"relief":0,"knight":false,"lord":false,
		"verdict":false,"heard":0,"aid":0,"treaty":false,"crown":false,"compact":false,
		"oaths":false,"heir":0,"generation":1,"previous":"","reigns":0}

static func midnight(c):
	var t=c.town
	var p=c.court
	p.duty=false
	p.verdict=false
	if not t.land: return
	if t.well and t.market and t.stores:
		t.stores-=1
		if t.families<(5 if t.roads else 3):
			t.families+=1
			c.favour(1)
			c.log_event("Another family settled at Stonebrook.")
		t.fund+=t.dues*t.families
		if t.dues==2: c.favour(-1)
		elif t.dues==0: c.favour(1)
	elif t.families:
		t.families-=1
		c.favour(-2)
		c.log_event("No supper at Stonebrook. One family left.")
	if p.lord and p.aid<=c.day():
		c.favour(-2)
		p.aid=c.day()+4
		c.log_event("Aid overdue. The council withdrew two votes.")
	if p.crown and (t.support<3 or t.families<2):
		p.crown=false
		c.log_event("The council withdrew the crown. You keep the charter.")

static func votes(c):
	var t=c.town
	var p=c.court
	return [t.families>=3 and t.support>=6,
		c.lane().trust>=1 or c.watch.cases>0 or c.game.village.reputation>0,
		p.treaty or p.knight or p.relief>=3]

static func heirs(c):
	var h=c.home
	var names=["","","",""]
	if h.spouse>=0 and h[Home.bond(h.spouse)]>=3: names[1]=Home.NAMES[h.spouse]
	if h.training==4: names[2]=Home.pupil(c)
	if h.child>=0 and Home.age(c)>=18 and h.care>=3: names[3]="Elin"
	return names

static func options(c):
	var t=c.town
	var p=c.court
	var w=c.watch
	var ban="Settle with the watch" if w.fine or w.marked else ""
	var river=c.game.village.river
	var duty="Served today" if p.duty else ""
	match c.tab:
		3:
			if not t.resident: c.offer("join","Join Northgate","Register as a resident. Founding is optional.")
			else: c.offer("civic","Keep the square","Resident’s wage of 5. Counts as daily service.",2,0,duty)
			if not t.land:
				c.offer("land","Buy the bank","Found Stonebrook on the east bank.",0,16,ban)
				c.offer("grant","Seek a grant","Free land for a knight or three relief shifts.",0,0,ban if ban else ("Earn a commendation" if p.relief<3 and not p.knight else ""))
				return
			if not t.well:
				c.offer("well","Dig a well","Bring fresh water to the bank.",2,4)
				c.offer("wood","Build with timber","Use 2 timber from camp instead.",0,0,"Need 2 timber" if c.game.market.available(0)<2 else "")
			if not t.market: c.offer("market","Open the stalls","A public market. Free with an open river route.",1,0 if river.route else 5)
			c.offer("food","Stock the granary","Buy four nights of food. One ration feeds the hamlet.",0,6)
			c.offer("donate","Donate wheat","Two wheat from your bag feed four nights.",0,0,"Need 2 wheat" if c.lane().bag[0]<2 else "")
			if not t.reeve: c.offer("elect","Stand for reeve","Needs 2 families and 3 local support.",1,0,ban if ban else ("Gather support" if t.families<2 or t.support<3 else ""))
		4:
			if not p.patron:
				c.offer("harland","Serve Harland","Squire · 10 per drill. Release costs 6.",0,0,ban)
				c.offer("maud","Serve Maud","Envoy · 8 per boundary hearing. Free release.",0,0,ban)
			else:
				if p.patron==1: c.offer("drill","Drill the guard","Squire training. +10 silver and melee practice.",3,0,duty)
				else: c.offer("settle","Mark boundaries","Arbitrate between farms. +8 silver and 1 support.",2,0,duty)
				c.offer("release","Leave service","End the appointment. Keep earned honours.",0,6 if p.patron==1 else 0)
			c.offer("relief","Carry relief","Earn 6 silver, 1 support and a ration for Stonebrook.",3,0,duty)
			if river.flood>=0 and not river.route:
				c.offer("repair_road","Clear the ridge","Open Odo’s detour early. Counts as relief.",4,0,duty)
			if not p.knight:
				var earned=p.merit>=3 and (c.game.service.fulfilled or c.game.fealty.victories)
				c.offer("knight","Win the spurs","Serve Harland 3 times and win an F3 or F4 campaign.",0,0,ban if ban else ("Prove service" if not earned else ""))
		5:
			if not p.lord:
				var earned=p.knight or p.relief>=3 or c.watch.cases>=2
				c.offer("charter","Seal the charter","Reeve with spurs, 3 relief shifts or 2 solved cases.",1,0,ban if ban else ("Need standing" if not t.reeve or not earned else ""))
				return
			if not p.verdict:
				var need=["Shelter a family. +1 ration","Fund lessons. +1 household visit","Fix Odo’s axle. +2 wheat at mill"][c.day()%3]
				c.offer("help","Grant petition",need+"   ·   3 public silver, +2 support",1,0,"Need public funds" if t.fund<3 else "")
				c.offer("reject","Deny petition","Take a 3 silver filing fee. Lose 2 support.",1)
			c.offer("dues","Change dues","Next rate · "+DUES[next_rate(c)]+". Double costs 1 support nightly.")
			if not t.roads: c.offer("roads","Pave the road","Spend 6 public silver. Room for two more families.",2,0,"Need public funds" if t.fund<6 else "")
			if p.aid<=c.day()+4:
				var levy="Answer Harland’s summons with aid. +1 support." if c.game.fealty.sworn else "Meet the four-day levy. Gain 1 support."
				c.offer("aid","Send silver",levy,0,6)
				c.offer("grain","Send provisions","Send 2 wheat instead of silver.",0,0,"Need 2 wheat" if c.lane().bag[0]<2 else "")
		6:
			if not p.crown:
				if not p.treaty: c.offer("treaty","Treat with Kit","Needs one Alderwick delivery. Secures the third seat.",1,4,"Deliver a letter" if not river.deliveries else "")
				c.offer("rule","Seek election","Charter, a settled record and all three seats.",1,0,ban if ban else ("Council divided" if not p.lord or not votes(c).all(func(v):return v) else ""))
			else:
				if not p.compact: c.offer("compact","Limit taxes","Ban double dues permanently. Gain 2 support.")
				if not p.oaths: c.offer("oaths","Accept oaths","Add 8 silver to the public fund. Lose 1 support.")
				c.offer("abdicate","Abdicate","Keep the charter. The council can elect again.")
			var names=heirs(c)
			for i in range(1,4):
				if names[i] and names[i]!=c.game.TITLES[0] and p.heir!=i:
					c.offer("heir"+str(i),"Name "+names[i],["","Spouse","Qualified apprentice","Adult ward"][i]+" may succeed you.")
			if p.heir and names[p.heir]:
				c.offer("retire" if c.confirm else "review","Confirm retirement" if c.confirm else "Retire","New skills and ties. Keep property, kit, debts and offices.",0,0,ban)

static func next_rate(c):
	return (c.town.dues+1)%(2 if c.court.compact else 3)

static func succeed(c):
	var p=c.court
	var g=c.game
	var h=c.home
	var name=heirs(c)[p.heir]
	p.previous=g.TITLES[0]
	g.TITLES[0]=name
	p.generation+=1
	var skill=g.career.BUILD
	if p.heir==1 and h.spouse==0: skill=g.career.FORAGE
	if p.heir==2:
		h.training=0
		h.lesson=false
		h.pupil=(h.pupil+1)%4
	if p.heir==3:
		h.child=-1
		h.care=0
		h.tended=false
	h.spouse=-1
	h.courtship=-1
	h.share=false
	h.orla=0
	h.jory=0
	p.heir=0
	p.patron=0
	p.merit=0
	p.relief=0
	p.knight=false
	var career=g.career
	career.records[0]=career.new_record(0)
	career.note=""
	career.notice=""
	career.pending=-1
	career.answer=-1
	career.learn(0,skill,24)
	return "%s retired. %s took the household seal."%[p.previous,name]

static func resolve(c,op):
	var t=c.town
	var p=c.court
	var g=c.game
	match op:
		"join":
			t.resident=true
			return "Registered in Northgate. The square offers a daily wage."
		"land","grant":
			t.land=true
			return "Founded Stonebrook. Supply water, stalls and food by midnight."
		"well","wood":
			if op=="wood": g.market.change(0,-2)
			t.well=true
			return "Fresh water flows at Stonebrook."
		"market":
			t.market=true
			return "The stalls are open to visiting traders."
		"donate","food":
			if op=="donate": c.lane().bag[0]-=2
			t.stores+=4
			return "The granary now holds %d nights of food."%t.stores
		"elect":
			t.reeve=true
			return "Stonebrook elected you reeve. Seek a charter at court."
		"maud","harland","release":
			p.patron={"maud":2,"harland":1,"release":0}[op]
			return "Appointment recorded. "+PATRONS[p.patron]+"."
		"civic","drill","settle","relief","repair_road":
			p.duty=true
			if op=="repair_road":
				var river=g.village.river
				river.open_route(river.DETOUR)
				river.tick()
				p.relief+=1
				c.favour(1)
				return "You cleared the ridge. Odo can haul grain again."
			var pay={"civic":5,"drill":10,"settle":8,"relief":6}[op]
			g.market.silver+=pay
			if op=="drill":
				p.merit+=1
				g.career.learn(0,g.career.MELEE,8)
			else: c.favour(1)
			if op=="relief":
				t.stores+=1
				p.relief+=1
				if p.relief==3: return "Civil commendation earned. Stonebrook offers land."
			return "Daily service completed. Earned %d silver."%pay
		"knight":
			p.knight=true
			return "Harland named you a knight. Claim your grant at Stonebrook."
		"charter":
			p.lord=true
			p.aid=c.day()+4
			return "Charter confirmed. Send aid before day %d."%(p.aid+1)
		"help","reject":
			p.heard+=1
			p.verdict=true
			if op=="help":
				t.fund-=3
				match c.day()%3:
					0: t.stores+=1
					1: c.home.visit=false
					2: c.lane().grain=mini(8,c.lane().grain+2)
			else: g.market.silver+=3
			c.favour(2 if op=="help" else -2)
			return "Petition granted." if op=="help" else "Petition denied."
		"dues":
			t.dues=next_rate(c)
			return "Each family now pays %d silver a night."%t.dues
		"roads":
			t.roads=true
			t.fund-=6
			return "The road is paved. Up to five families can settle."
		"grain","aid":
			if op=="grain": c.lane().bag[0]-=2
			p.aid+=4
			c.favour(1)
			if g.fealty.sworn:
				g.fealty.supply()
				return g.fealty.report
			return "Aid received. Next payment before day %d."%(p.aid+1)
		"treaty":
			p.treaty=true
			return "Alderwick recognised your claim."
		"rule":
			p.crown=true
			p.reigns+=1
			return "Three seals, one crown. Long live "+g.TITLES[0]+"!"
		"compact":
			p.compact=true
			t.dues=mini(1,t.dues)
			c.favour(2)
		"oaths":
			p.oaths=true
			t.fund+=8
			c.favour(-1)
		"abdicate":
			p.crown=false
		"heir1","heir2","heir3":
			p.heir=int(op.right(1))
			return heirs(c)[p.heir]+" will inherit."
		"review":
			c.confirm=true
			return "Save first if needed. Confirm to end "+g.TITLES[0]+"’s career."
		"retire": return succeed(c)
	return "The clerk entered your decision in the rolls."

static func valid(data,today,check):
	var t=data.town
	var p=data.court
	var n=[0,99999999]
	if not check.call(t,{"land":true,"resident":true,"well":true,"market":true,"stores":n,"families":[0,5],
		"support":[0,10],"fund":n,"reeve":true,"roads":true,"dues":[0,2]}): return false
	if not check.call(p,{"patron":[0,2],"duty":true,"merit":n,"relief":n,"knight":true,"lord":true,
		"verdict":true,"heard":n,"aid":n,"treaty":true,"crown":true,"compact":true,"oaths":true,
		"heir":[0,3],"generation":[1,99999999],"reigns":n}): return false
	if not p.get("previous") is String or p.previous.length()>12 or data.home.child>today: return false
	if not t.land and (t.well or t.market or t.reeve or t.families): return false
	if t.families and not (t.well and t.market) or t.families>3 and not t.roads: return false
	if p.lord and (not t.reeve or p.aid<=today or p.aid>today+8): return false
	if not p.lord and (t.roads or p.crown or p.heard or p.aid or p.reigns): return false
	if (p.oaths or p.crown or p.compact) and not p.reigns or p.compact and t.dues==2: return false
	if p.heir==1 and data.home.spouse<0 or p.heir==2 and data.home.training!=4: return false
	return p.heir!=3 or (data.home.child>=0 and today-data.home.child>=6*Home.DAYS_PER_YEAR)
