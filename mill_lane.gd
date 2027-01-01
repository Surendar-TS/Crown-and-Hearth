extends RefCounted
## Mill Lane shares the village modal, including its pause and travel controls.
const PAGES=["The mill","My room","Flour counter","Merrin","Accounts"]
const FLOOR=[Vector2(864,582),Vector2(665,492),Vector2(1060,492)]
var h
var lane
var avatar=FLOOR[0]
var last_frame=0

func line(s,y,color=null,size=22):
	h.text_at(s,502,y,750,size,color if color else h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)

func button(id,label,x,y,width,primary=false):
	h.button("town/"+id,Rect2(x,y,width,43),label,primary,18)

func draw(hud,v):
	h=hud
	lane=v.lane
	var a=lane
	h.panel(Rect2(162,247,285,478),Color("1a302a"))
	h.text_at(h.game.TITLES[0],174,291,261,24,h.LIGHT,h.DISPLAY)
	h.text_at("Bag    ·    %d wheat    %d flour"%a.bag,165,324,279,21,h.IVORY)
	for i in PAGES.size():
		button("lane/"+str(i),PAGES[i],180,348+53*i,248,a.page==i)
	h.text_at("Key until "+a.stamp(a.key_until) if a.key_until else "No room key",166,648,277,19,h.GOLD)
	if a.present():
		var caption="Wait to next hour"
		if a.trading:
			caption="Wait until closing"
			for i in a.VISITS.size():
				if a.scheduled(i) and h.game.life.hour()<a.VISITS[i]: caption="Next customer"
		button("wait",caption,180,665,248)
	else: button("go","Travel to Northgate",180,665,248,true)
	if not a.present() and a.page!=4:
		line("3 Mill Lane",291,h.GOLD,30)
		line("Bess offers paid work. Rent the room above the shop or trade flour.",344)
		line("Bring "+h.game.TITLES[0]+" to Northgate to visit in person.",386)
		line("Check safe passage in the journal [N] before travelling.",440,h.FADED)
		line("Your chest and shelf stay here when you leave.",482,h.FADED)
	else:
		match a.page:
			0: mill()
			1: room()
			2: counter()
			3: merrin()
			4: accounts()
	h.line(Vector2(163,747),Vector2(1275,747))
	var status="Merrin   ·   2 flour before "+a.stamp(a.due) if a.due else "Merrin   ·   %d silver owed"%a.advance
	h.text_at(status,160,790,385,20,h.GOLD)
	h.text_at(v.note if v.note else "The clock stops here. Work, wait or close the panel to pass time.",550,790,727,20,h.LIGHT if v.note else h.FADED)

func mill():
	var a=lane
	line("Bess   ·   Northgate mill",286,h.GOLD,29)
	line("“Lend a hand for two shifts and you can use my stones for free.”",326)
	line("%d shifts worked    ·    Start 07:00 – 14:00    ·    One shift a day"%a.shifts,365,h.FADED)
	if not a.worked: button("shift","Work 4 hours   ·   +12 silver",502,391,341,true)
	else: line("Today’s wages paid. Come back tomorrow.",421,h.GOLD)
	h.line(Vector2(502,464),Vector2(1253,464))
	line("Odo’s cart   ·   %d wheat left"%a.grain,508,h.GOLD,26)
	line("Buy before 18:00. Allow an hour to grind your wheat before closing.",547)
	button("grain","Buy 2 wheat   ·   %d silver"%h.game.village.river.grain_price(),502,572,343)
	button("grind","Mill 2 wheat into 2 flour   ·   "+("%d silver"%a.mill_fee() if a.mill_fee() else "Free"),863,572,382,true)
	line("Keep two flour in your bag for Merrin or stock the counter.",670,h.FADED)
	line("Close your counter before working, milling or going to bed.",703,h.FADED,20)

func room():
	var a=lane
	line("3 Mill Lane   ·   Above the shop",286,h.GOLD,28)
	if not a.inside:
		avatar=FLOOR[0]
		line("Five silver a night. Keep your key until 09:00 or renew it here.",334)
		button("lease","Renew   ·   5 silver" if a.key_until else "Rent room   ·   5 silver",502,364,223)
		if a.key_until:
			button("enter","Walk inside",745,364,220,true)
			button("endlease","End lease",985,364,228)
		h.line(Vector2(502,453),Vector2(1253,453))
		line("Chest    ·    %d wheat    %d flour"%a.chest,506,h.GOLD,25)
		line("When the lease ends the keeper holds everything free of charge.",548)
		if not a.key_until:
			for i in 2:
				if a.chest[i]: button("take/"+str(i),"Reclaim all "+["wheat","flour"][i],502+320*i,580,300)
		line("Sleep until 07:00. Six hours restores full energy and 35 health.",683,h.FADED)
		return
	line("Click the chest or bed to walk there.",322,h.FADED,20)
	button("lane/1","Step outside",1068,283,159)
	# Overhead floor plan. The party portrait follows the selected walking path.
	h.panel(Rect2(505,347,723,263),Color("574334"),h.GOLD)
	for i in 10:
		h.line(Vector2(506,365+25*i),Vector2(1227,365+25*i),Color("443529"))
		for j in 3:
			var x=572+224*j+(i%2)*107
			h.line(Vector2(x,365+25*i),Vector2(x,390+25*i),Color("443529"))
	h.panel(Rect2(756,385,214,153),Color("743e31"),Color("ce9650"))
	h.draw_rect(Rect2(766,395,194,133),Color("b58245"),false,2)
	h.jewel(Vector2(863,461),48,Color("b58245"))
	h.jewel(Vector2(863,461),38,Color("743e31"))
	h.jewel(Vector2(863,461),19,h.GOLD)
	h.panel(Rect2(800,592,128,21),Color("28231f"),h.GOLD)
	furniture(a.spot)
	var now=Time.get_ticks_msec()
	avatar=avatar.move_toward(FLOOR[a.spot],minf(64,(now-last_frame)*0.85))
	last_frame=now
	h.draw_circle(avatar,32,h.GOLD)
	h.draw_circle(avatar,30,h.INK)
	h.draw_texture_rect(h.portraits[0].get_texture(),Rect2(avatar-Vector2(28,28),Vector2(56,56)),false)
	if avatar!=FLOOR[a.spot]: return
	if a.spot==1:
		line("Chest    ·    %d wheat    %d flour"%a.chest,650,h.GOLD)
		for j in 4:
			var item=j%2
			button(("store/" if j<2 else "take/")+str(item),("Store " if j<2 else "Take ")+["wheat","flour"][item],502+184*j,668,178)
	elif a.spot==2:
		button("sleep","Sleep until 07:00",502,660,288,true)
		if a.due: h.text_at("Check Merrin’s deadline before sleeping.",805,689,433,20,h.GOLD)
	else: line("You’re at the door.",675,h.FADED)

func furniture(spot):
	# Stained floorboards, a brass-bound chest and a quilt by the window.
	var wood=Color("37271e")
	var brass=Color("cea465")
	var dark=Color("201d1b")
	for x in [511,1206]:
		h.draw_rect(Rect2(x,350,15,256),wood)
	h.draw_rect(Rect2(511,350,710,12),wood)
	h.panel(Rect2(803,346,120,24),Color("7fa5ac"),dark)
	for x in [811,839,867,895]:
		h.draw_rect(Rect2(x,350,22,12),Color("e9dca7"))
	h.draw_rect(Rect2(799,369,128,5),wood)
	for x in [776,945]:
		for y in [403,520]:
			h.jewel(Vector2(x,y),6,brass)
	h.panel(Rect2(584,379,159,74),wood,dark)
	h.panel(Rect2(584,373,159,57),Color("875131"),brass)
	for x in [597,715]:
		h.draw_rect(Rect2(x,374,14,77),dark)
		for y in [381,423,443]: h.draw_circle(Vector2(x+7,y),3,brass)
	h.panel(Rect2(649,425,28,21),brass,dark)
	h.draw_circle(Vector2(663,434),4,dark)
	h.panel(Rect2(970,370,196,94),wood,dark)
	h.panel(Rect2(978,374,178,81),Color("dfc28b"),wood)
	h.panel(Rect2(1110,380,38,66),Color("f5e5c0"),Color("c19a69"))
	h.panel(Rect2(978,374,126,81),Color("3c6866"),dark)
	for x in [985,1089]:
		h.draw_rect(Rect2(x,376,7,77),brass)
	for i in 2:
		var r=[Rect2(584,373,159,80),Rect2(970,370,196,94)][i]
		h.areas["town/walk/"+str(i+1)]=r
		if r.has_point(h.game.cursor) or spot==i+1: h.draw_rect(r.grow(3),h.GOLD,false,2)
		h.text_at(["Chest","Bed"][i],r.position.x-15*i,410 if i==0 else 420,r.size.x,21,h.LIGHT,h.DISPLAY)

func counter():
	var a=lane
	line("Flour counter    ·    %d on the shelf"%a.shelf,285,h.GOLD,28)
	button("stock","Stock 1",502,310,116)
	button("unstock","Take 1",625,310,116)
	button("price/-1","−",780,310,48)
	h.text_at("%d silver"%a.price,829,339,110,22,h.LIGHT)
	button("price/1","+",941,310,48)
	button("counter","Close counter" if a.trading else "Open counter",1012,310,234,true)
	button("hours","Hours    %02d:00 – %02d:00"%a.HOURS[a.hours],502,374,256)
	h.text_at("Close to change hours. Stay in town to sell.",773,402,480,21,h.FADED)
	line("Today’s buyers    ·    Trust and demand set their budgets.",474,h.GOLD)
	for i in 3:
		var y=526+i*58
		h.line(Vector2(502,y-33),Vector2(1245,y-33))
		line("%02d:00      %-12s"%[a.VISITS[i],a.BUYERS[i]],y)
		h.text_at("%d flour   ·   up to %d each"%[a.need(i),a.limit(i)],717,y,256,21,h.FADED)
		var state=a.visits[i]
		if not state:
			state="Expected" if a.scheduled(i) else "Outside hours"
			if h.game.life.hour()>=a.VISITS[i]: state="Passed by"
		h.text_at(state,985,y,248,21,h.GOLD)
	line("Each buyer visits once and wants the full quantity.",700,h.FADED,20)

func merrin():
	var a=lane
	line("Merrin   ·   The Rowan Inn    /    Trust %+d"%a.trust,286,h.GOLD,27)
	if a.due:
		line("Two flour by "+a.stamp(a.due)+"    ·    %d silver left to collect"%(a.ORDER-4*int(a.extended)-a.advance),337)
		button("deliver","Deliver 2 flour",502,369,222,true)
		button("cover","Odo supplies   ·   Pay 12",738,369,245)
		if not a.extended: button("extend","One more day   ·   −4",998,369,240)
	elif a.advance:
		line("I found another supplier. Please return my advance.",337)
		button("repay","Repay 6 silver",502,369,232)
	elif not a.asked and h.game.life.hour()>=6 and h.game.life.hour()<18:
		line("“Two flour before 18:00 for supper. I can pay 16 silver.”",337)
		button("promise","Give your word",502,369,240,true)
		if a.trust>0: button("credit","Accept with 6 silver in advance",757,369,340)
		else: h.text_at("Deliver once to earn an advance.",755,397,456,21,h.FADED)
	else: line("I place one order each day, between 06:00 and 18:00.",337)
	line("Merrin’s book",469,h.GOLD,24)
	for i in a.history.size(): line(a.history[i],510+42*i,h.IVORY,20)
	if not a.history: line("No promises yet.",518,h.FADED)

func accounts():
	var a=lane
	line("Mill Lane   ·   Cash profit  %+d silver"%a.profit(),286,h.GOLD,28)
	line("Income %d     −     Wheat %d     −     Fees %d     −     Rent %d     −     Cover %d"%[a.income,a.inputs,a.fees,a.rent,a.cover],335)
	line("Separate    ·    Wages %d    /    Unpaid advance %d"%[a.wages,a.advance],376,h.FADED)
	line("Recent receipts",432,h.GOLD,24)
	for i in a.receipts.size(): line(a.receipts[i],477+43*i,h.IVORY,20)
	if not a.receipts: line("Your first transaction will appear here.",477,h.FADED)
