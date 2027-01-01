extends RefCounted
## The family clock is independent of the eight-day crop rotation.
const NAMES=["Orla","Jory"]
const STYLES=[
	{"garb":3,"cloth":4,"dye":4,"hair":3,"cut":3,"beard":0,"skin":3,"hat":0,"cape":1},
	{"garb":1,"cloth":2,"hair":4,"cut":2,"beard":3,"skin":2,"build":2,"hat":0,"cape":0}]
const TRADES=["dyer","mason"]
const LOTS=["Cottage","Field","Mill","Shop"]
const PRICES=[24,20,34,28]
const DAYS_PER_YEAR=32

static func initial():
	return {"orla":0,"jory":0,"visit":false,"courtship":-1,"spouse":-1,"share":false,
		"child":-1,"care":0,"tended":false,"training":0,"lesson":false,"pupil":0}

static func deed():
	return {"owned":false,"debt":0,"lease":0,"wear":0,"upgrade":false,"worked":false,
		"let":false,"low":false,"staff":false}

static func bond(i):
	return ["orla","jory"][i]

static func pupil(c):
	var names=["Robin","Fen","Bryn","Ivo"]
	var i=c.home.pupil
	return names[(i+1)%names.size()] if names[i]==c.game.TITLES[0] else names[i]

static func housed(c):
	var d=c.deeds[0]
	return (d.owned or d.lease>0) and not d.let and d.wear<4

static func age(c):
	return 12+floori((c.day()-c.home.child)/float(DAYS_PER_YEAR))

static func family_options(c):
	var h=c.home
	var i=c.person
	var name=NAMES[i]
	var score=h[bond(i)]
	var ready=housed(c) or c.lane().key_until
	var met="Already visited today" if h.visit else ""
	if name!=c.game.TITLES[0]:
		c.offer("visit","Help "+name,"Sort the dyes. +1 friendship." if i==0 else "Dress the stones. +1 friendship.",1,0,met)
		c.offer("rival","Compete","Win 4 silver at the fair. Lose 1 friendship.",1,0,met)
		if h.spouse<0:
			if h.courtship==i:
				c.offer("marry","Exchange vows","Needs 4 friendship and a room or cottage.",1,5,"Not ready" if score<4 or not ready else "")
				c.offer("part","Stay friends","End the courtship on good terms.")
			elif h.courtship<0:
				c.offer("court","Ask to court","An invitation is welcome at 2 friendship.",1,0,"Build friendship" if score<2 else "")
		elif h.spouse==i:
			c.offer("share","Separate purses" if h.share else "Share expenses","Trade adds 3 nightly, board costs 2 or 4 without a home.",0,0,"Make peace first" if not h.share and score<1 else "")
	if h.child<0:
		c.offer("adopt","Foster Elin","Offer a twelve-year-old a home. Needs a spare cottage.",1,4,"Need a cottage" if not housed(c) else "")
	else:
		c.offer("care","Teach Elin" if age(c)<18 else "Visit Elin","A shared meal and a lesson build confidence.",1,1,"Already cared for" if h.tended else "")
	if not h.training:
		c.offer("pupil","Take on "+pupil(c),"An adult apprentice. Three daily lessons to qualify.",1,3)
	elif h.training<4:
		c.offer("teach","Train "+pupil(c),"One workshop lesson each day. +2 silver.",2,0,"Lesson complete" if h.lesson else "")

static func property_options(c):
	var i=c.lot
	var d=c.deeds[i]
	if not d.owned:
		c.offer("buy","Buy "+LOTS[i].to_lower(),"Freehold. Keep any work done during your lease.",0,PRICES[i])
		var half=PRICES[i]>>1
		c.offer("credit","Buy on credit","Owe %d silver. Pay 2 nightly before you can sell."%(half+3),0,half)
		if not d.lease:
			c.offer("lease","Lease for 4 days","Expires on day %d. Improvements stay here."%(c.day()+5),0,7)
			return
	if d.debt: c.offer("clear","Clear the debt","Pay off this deed. Missed payments stay with the title.",0,d.debt)
	var occupied=i==0 and c.home.child>=0 and age(c)<18
	if not d.let and not d.staff:
		var task=["Recover energy. An improved cottage also heals 15.","Harvest 2 wheat. No winter harvest.","Mill 2 wheat into 3 flour.","Sell 1 flour for 9 silver."][i]
		var reason=""
		if d.worked: reason="Already worked"
		elif d.wear==4: reason="Repair first"
		elif i==1 and c.game.seasons.season==3: reason="Winter"
		elif i==2 and c.lane().bag[0]<2: reason="Need 2 wheat"
		elif i==3 and not c.lane().bag[1]: reason="Need flour"
		c.offer("work",["Rest","Reap","Grind","Open shop"][i],task+(" Upgrades add 1." if i else ""),2,0,reason)
	if d.wear: c.offer("repair","Repair","Restore all four uses.",1,3 if c.home.spouse==1 else 5)
	if not d.upgrade: c.offer("improve","Improve","Better yields, rent and resale value.",2,8)
	if d.owned and not d.staff:
		c.offer("let","End tenancy" if d.let else "Let to a family","Collect rent nightly. High winter rent drives tenants out.",0,0,"Elin lives here" if occupied and not d.let else "")
		if d.let: c.offer("low","Full rent" if d.low else "Cut rent","Full rent 6. Reduced rent 3 and local goodwill.")
	if i and not d.let:
		c.offer("staff","Dismiss steward" if d.staff else "Hire steward","Costs 2 per shift. Uses the bag at midnight.",0,0 if d.staff else 3)
	if d.owned:
		var sale="End tenancy" if d.let else ("Dismiss steward" if d.staff else "")
		if d.debt: sale="Clear the debt"
		if occupied: sale="Elin lives here"
		if i==0 and c.home.spouse>=0 and c.home[bond(c.home.spouse)]<5: sale="Spouse asks for 5 trust"
		c.offer("sell","Sell for %d"%value(i,d),"Convey title and improvements to a new owner.",0,0,sale)

static func value(i,d):
	return PRICES[i]-6+int(d.upgrade)*5-d.wear

static func produce(c,i):
	var d=c.deeds[i]
	var n=int(d.upgrade)
	match i:
		0:
			var lead=c.game.members[0]
			lead.energy=100
			lead.health=minf(100,lead.health+15*n)
		1: c.lane().bag[0]+=2+n
		2:
			c.lane().bag[0]-=2
			c.lane().bag[1]+=3+n
		3:
			c.lane().bag[1]-=1
			c.game.market.silver+=9+n
	d.worked=true
	d.wear+=1

static func midnight(c):
	var h=c.home
	var m=c.game.market
	if h.share:
		var board=2 if housed(c) or c.lane().key_until else 4
		m.silver+=3
		if m.silver>=board: m.silver-=board
		else:
			m.silver=0
			h.share=false
			c.log_event("Board unpaid. Your spouse divided the purses.")
	if h.child>=0 and age(c)<18 and not h.tended: h.care=maxi(0,h.care-1)
	h.visit=false
	h.tended=false
	h.lesson=false
	for i in 4:
		var d=c.deeds[i]
		if not d.worked and d.wear<4:
			if d.let:
				if c.game.seasons.season==3 and not d.low:
					d.let=false
					c.favour(-2)
					c.log_event("Winter rent drove the "+LOTS[i].to_lower()+" tenants away.")
				else:
					m.silver+=(3 if d.low else 6)+int(d.upgrade)
					d.wear+=1
					if d.low: c.favour(1)
			elif d.staff and m.silver>=2:
				if (i==1 and c.game.seasons.season!=3) or (i==2 and c.lane().bag[0]>=2) or (i==3 and c.lane().bag[1]):
					m.silver-=2
					produce(c,i)
		if d.debt:
			var due=mini(d.debt,2)
			if m.silver>=due:
				m.silver-=due
				d.debt-=due
				if not d.debt: c.log_event(LOTS[i]+" debt paid in full.")
			else:
				c.log_event(LOTS[i]+" payment missed. Balance held at %d."%d.debt)
		d.worked=false
		if d.lease:
			d.lease-=1
			if not d.lease:
				c.deeds[i]=deed()
				c.log_event(LOTS[i]+" lease expired. Contents remain in the bag.")
				continue
		if d.wear==4 and (d.staff or d.let): c.log_event(LOTS[i]+" needs repairs before it can earn again.")

static func resolve(c,op):
	var h=c.home
	var name=NAMES[c.person]
	var key=bond(c.person)
	var d=c.deeds[c.lot]
	var lot=LOTS[c.lot]
	match op:
		"visit","rival":
			h.visit=true
			h[key]=clampi(h[key]+(1 if op=="visit" else -1),-3,5)
			if op=="rival": c.game.market.silver+=4
			else: c.game.career.learn(0,c.game.career.BUILD if c.person else c.game.career.FORAGE,5)
			return name+" considers you a rival." if h[key]<0 else name+" · friendship %d of 5."%h[key]
		"court":
			h.courtship=c.person
			return name+" accepted your invitation."
		"part": h.courtship=-1
		"marry":
			h.spouse=c.person
			h.courtship=-1
			return "Married "+name+". Your spouse keeps their own trade."
		"share": h.share=not h.share
		"adopt":
			h.child=c.day()
			h.tended=true
			h.care=1
			return "Elin moved in. One birthday every 32 days."
		"care":
			h.care=mini(5,h.care+1)
			h.tended=true
			return "Elin’s confidence rose to %d of 5."%h.care
		"pupil","teach":
			h.training+=1
			h.lesson=true
			if op=="teach": c.game.market.silver+=2
			return pupil(c)+" qualified to inherit." if h.training==4 else pupil(c)+" joined you in the workshop."
		"clear": d.debt=0
		"buy","credit":
			if op=="credit": d.debt=(PRICES[c.lot]>>1)+3
			d.owned=true
			d.lease=0
		"lease": d.lease=4
		"work":
			produce(c,c.lot)
			var n=int(d.upgrade)
			return ["Rested in the cottage.","Harvested %d wheat."%(2+n),"Ground two wheat into %d flour."%(3+n),"Sold one flour for %d silver."%(9+n)][c.lot]
		"repair": d.wear=0
		"improve": d.upgrade=true
		"let": d.let=not d.let
		"low": d.low=not d.low
		"staff": d.staff=not d.staff
		"sell":
			c.game.market.silver+=value(c.lot,d)
			c.deeds[c.lot]=deed()
			return lot+" sold."
	return "Household agreement recorded." if c.tab==1 else lot+" accounts updated."

static func valid(data,check):
	var h=data.home
	if not check.call(h,{"orla":[-3,5],"jory":[-3,5],"visit":true,"spouse":[-1,1],"courtship":[-1,1],
		"child":[-1,99999999],"care":[0,5],"tended":true,"share":true,"lesson":true,"training":[0,4],"pupil":[0,3]}): return false
	if h.share and h.spouse<0 or h.spouse>=0 and h.courtship>=0: return false
	if h.child<0 and (h.care or h.tended) or h.lesson and not h.training: return false
	if not data.deeds is Array or data.deeds.size()!=4: return false
	for i in 4:
		var d=data.deeds[i]
		if not check.call(d,{"owned":true,"debt":[0,(PRICES[i]>>1)+3],"lease":[0,4],"wear":[0,4],"upgrade":true,"worked":true,
			"let":true,"low":true,"staff":true}): return false
		if d.owned and d.lease or (d.let or d.debt) and not d.owned or d.staff and (not i or d.let): return false
		if not d.owned and not d.lease and d!=deed(): return false
	return true
