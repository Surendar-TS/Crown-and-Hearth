extends RefCounted
## A book of accounts, with a playable floor plan and a growing riverside town.
const Watch=preload("res://watch.gd")
const Home=preload("res://household.gd")
const Council=preload("res://council.gd")
const BLUE=Color("192f31")
const TEAL=Color("286558")
const MOSS=Color("b0d7b5")
const RUST=Color("f4a488")
const LEFT=HORIZONTAL_ALIGNMENT_LEFT
var h
var c
var g
var bank
var art=preload("res://river_panel.gd").new()

func text(s,x,y,width,size=20,col=null,title=false):
	var font=h.DISPLAY if title else h.TEXT
	while size>13 and font.get_string_size(s,LEFT,-1,size).x>width: size-=1
	h.text_at(s,x,y,width,size,col if col else h.IVORY,font,LEFT)

func button(id,label,x,y,width,hot=false):
	h.button("life/"+id,Rect2(x,y,width,41),label,hot,18)

func floor_plan():
	var w=c.watch
	var active=w.pos>=0
	for i in 35:
		var x=122+55*(i%7)
		var y=285+55*floori(i/7.0)
		var r=Rect2(x,y,52,52)
		var fill=Color("354744")
		if i in Watch.HIDES: fill=Color("204e50")
		elif Watch.lit(i,w.beat): fill=Color("845337")
		if i in Watch.CRATES: fill=Color("584339")
		h.draw_rect(r,fill)
		if i in Watch.CRATES:
			h.draw_rect(r.grow(-5),Color("b48654"),false,2)
			h.line(r.position+Vector2(6,6),r.end-Vector2(6,6),Color("b48654"),2)
			continue
		if active and i!=w.pos and Watch.near(i,w.pos):
			h.areas["life/step"+str(i)]=r
			h.draw_rect(r,h.LIGHT if r.has_point(g.cursor) else MOSS,false,3 if r.has_point(g.cursor) else 1)
		var label=""
		if i==Watch.PIN: label="Pin"
		elif i==Watch.BOOK: label="Book"
		elif i==Watch.DOOR: label="In"
		elif i in Watch.HIDES: label="Hide"
		if i==Watch.PATH[w.beat]:
			h.draw_circle(r.get_center(),12,h.GOLD)
			h.jewel(r.get_center(),7,h.INK)
		elif i==Watch.PATH[(w.beat+1)%8] and w.scouted:
			h.draw_arc(r.get_center(),10,0,TAU,20,h.GOLD,2)
		if i==w.pos:
			h.draw_circle(r.get_center(),20,TEAL)
			h.draw_arc(r.get_center(),21,0,TAU,32,MOSS,2)
			label="You"
		h.text_at(label,x,y+32,52,19,h.IVORY)
	text("Gold lantern    ·    Ring marks the next step",110,590,410,19,h.GOLD)
	text("Click an adjacent tile. Each step takes 10 minutes.",110,620,408,19)
	text("Avoid amber tiles after the porter moves.",110,648,405,19,h.FADED)

func landscape():
	var t=c.town
	var p=c.court
	if c.tab in [3,5] and t.land:
		if not bank:
			bank=preload("res://stonebrook.gd").new()
			h.add_child(bank)
		bank.update_town(t,g.seasons.season,p.crown)
		var frame=Rect2(107,281,410,183)
		h.draw_texture_rect(bank.get_texture(),frame,false)
		h.draw_rect(frame,h.GOLD,false,1)
		return
	h.draw_set_transform(Vector2(107,281))
	art.h=h
	art.box(0,0,410,183,Color("e0bd8a"))
	h.draw_circle(Vector2(327,45),25,Color("ffe7a4"))
	for n in 3:
		for i in 7:
			var x=i*68
			var y=88+n*19
			h.draw_colored_polygon(PackedVector2Array([Vector2(maxi(0,x-57),y+19),Vector2(x,30+n*21+(i%2)*19),Vector2(mini(410,x+57),y+19)]),[Color("b79365"),Color("808662"),Color("516d55")][n])
	art.box(0,131,410,52,Color("8c985d"))
	for dy in [0,9,16]:
		h.draw_polyline(PackedVector2Array([Vector2(1,142+dy),Vector2(95,149+dy),Vector2(220,144+dy),Vector2(409,161+dy)]),Color("477c7b") if dy!=10 else Color("6ba09a"),10,true)
	if t.roads:
		for i in 6: art.box(166,137+i*7,43,6,Color("654b3d"))
	for i in [14,31,74,327,382,398]:
		for j in 3:
			var y=94+i%35-10*j
			h.draw_colored_polygon(PackedVector2Array([Vector2(i-12,y),Vector2(i,y-23),Vector2(i+12,y)]),Color("274f43"))
	if t.well:
		art.box(220,111,26,24,Color("524c41"))
		art.box(216,111,34,6,Color("dfc897"))
	if t.market:
		for i in 6: art.box(279+8*i,109,8,23,Color("aa4a2d") if i%2 else Color("ffe1ac"))
	for i in t.families:
		h.draw_set_transform(Vector2(159+71*i,384+24*(i%2)),0,Vector2(0.65,0.65))
		art.house(0,0,i%3)
	if c.tab in [1,2] or p.lord:
		h.draw_set_transform(Vector2(254,417))
		art.house(0,0,c.lot%3 if c.tab==2 else 1)
	if c.tab==1:
		h.draw_set_transform(Vector2(107,281))
		h.draw_circle(Vector2(80,95),75,Color("2a4139"))
		h.draw_arc(Vector2(80,95),75,0,TAU,64,h.GOLD,2)
		h.draw_texture_rect(h.visitor(11+c.person),Rect2(9,24,142,142),false)
	if c.tab==6:
		h.draw_set_transform(Vector2(107,281))
		h.draw_circle(Vector2(203,85),57,BLUE)
		h.draw_arc(Vector2(203,85),50,0,TAU,64,h.GOLD,2)
		var col=h.LIGHT if p.crown else h.EDGE
		h.draw_colored_polygon(PackedVector2Array([Vector2(169,69),Vector2(190,83),Vector2(203,57),Vector2(216,83),Vector2(237,69),Vector2(228,99),Vector2(178,99)]),col)
		art.box(178,103,50,4,col)
	h.draw_set_transform(Vector2.ZERO)
	h.draw_rect(Rect2(107,281,410,183),h.GOLD,false,1)

func facts(lines):
	for i in lines.size():
		h.jewel(Vector2(116,490+32*i),4,h.GOLD)
		text(lines[i],130,497+32*i,387,20,h.IVORY if i%2==0 else h.FADED)

func heading(a,b):
	text(a,574,270,750,26,h.LIGHT,true)
	text(b,575,303,750,21,h.FADED)

func page():
	var w=c.watch
	var f=c.home
	var t=c.town
	var p=c.court
	if c.tab!=0: landscape()
	match c.tab:
		0:
			text("Odo’s storehouse",110,263,412,24,h.GOLD,true)
			floor_plan()
			var status="No witness" if not w.seen else "Porter saw you"
			if w.fine: status="Fine due · %d silver"%w.fine
			elif w.marked: status+="   ·   Carrying the pin"
			heading(status,"Cases solved   ·   %d      Investigate the book or steal the pin before midnight."%w.cases)
		1:
			for i in 2: button("person/"+str(i),Home.NAMES[i]+"   ·   "+Home.TRADES[i],107+209*i,229,201,c.person==i)
			var family="Independent household"
			if f.spouse>=0: family="Married to "+Home.NAMES[f.spouse]+("   ·   Shared purse" if f.share else "   ·   Separate purses")
			elif f.courtship>=0: family="Courting "+Home.NAMES[f.courtship]
			facts([family,"Orla   %d / 5      ·      Jory   %d / 5"%[f.orla,f.jory],
				"Cottage" if Home.housed(c) else ("Room at Mill Lane" if c.lane().key_until else "No private home"),
				"Elin   ·   Age %d   ·   Confidence %d / 5"%[Home.age(c),f.care] if f.child>=0 else "No ward",
				Home.pupil(c)+"   ·   %d / 3 lessons"%[f.training-1] if f.training else "No apprentice"])
			heading("Under one roof","One visit and one lesson per day. A spouse or trained adult can inherit.")
		2:
			for i in 4: button("lot/"+str(i),Home.LOTS[i],107+104*i,229,98,c.lot==i)
			var d=c.deeds[c.lot]
			var tenure="Freehold" if d.owned else ("%d days left"%d.lease if d.lease else "Available")
			if d.debt: tenure+="   ·   Owe %d"%d.debt
			facts([Home.LOTS[c.lot]+"   ·   "+tenure,"Condition   %d / 4"%[4-d.wear]+("   ·   Improved" if d.upgrade else ""),
				("Reduced rent" if d.low else "Full rent") if d.let else ("Steward employed" if d.staff else "No tenant or staff"),
				"Bag   ·   %d wheat   /   %d flour"%c.lane().bag,"Repairs cost 3 with Jory, otherwise 5."])
			heading("Deeds and dues","Work once a day. Tenants and stewards settle accounts at midnight.")
		3,5:
			text("Stonebrook   ·   East bank",109,263,410,23,h.GOLD,true)
			facts(["%d families    ·    %d / 10 support"%[t.families,t.support],
				("Well open" if t.well else "No water")+"    ·    "+("Stalls open" if t.market else "No market"),
				"Granary   ·   %d nights"%t.stores,"Public silver   %d    ·    %s dues"%[t.fund,Council.DUES[t.dues]],
				"Aid before day %d"%(p.aid+1) if p.lord else ("Elected reeve" if t.reeve else "No charter")])
			if c.tab==3: heading("A place on the map","A family arrives each midnight with water, stalls and food. Hunger drives one away.")
			elif p.lord: heading("Court   ·   "+("Adjourned" if p.verdict else Council.PETITIONS[c.day()%3]),"One petition a day. Send aid before the deadline or lose 2 support.")
			else: heading("The lord’s court","Win the reeve’s seat. Earn distinction through Service or the Night watch.")
		4:
			text(Council.PATRONS[p.patron],109,263,410,24,h.GOLD,true)
			facts(["Knight of the pass" if p.knight else "Squire drills   ·   %d / 3"%p.merit,
				"Civil commendation" if p.relief>=3 else "Relief shifts   ·   %d / 3"%p.relief,
				"Commissions fulfilled   ·   %d"%g.service.fulfilled,"Levy victories   ·   %d"%g.fealty.victories,
				"Duty complete today" if p.duty else "Available for duty"])
			heading("The price of an oath","One shift a day. Relief earns a charter path without military service.")
		6:
			text("Generation %d   ·   %s"%[p.generation,g.TITLES[0]],109,263,410,23,h.GOLD,true)
			var vote=Council.votes(c)
			var seats=[]
			for i in 3:
				seats.append(("Sealed   ·   " if vote[i] else "Need   ·   ")+["3 families, 6 support","Inn trust, a case or a village quest","Treaty, spurs or civil honour"][i])
			var heir=Council.heirs(c)[p.heir]
			facts(seats+["Heir   ·   "+(heir if heir else "None eligible or named"),"Tax limit signed" if p.compact else "Reigns   ·   %d"%p.reigns])
			heading("Long live "+g.TITLES[0]+"!" if p.crown else "A crown and an heir",
				"Keep 2 families and 3 support at midnight to hold the crown." if p.crown else "Gather three seals. Name an adult heir in any walk of life.")

func draw(hud):
	h=hud
	g=h.game
	c=g.village.chronicle
	h.draw_rect(Rect2(0,64,1440,836),Color("061113ce"))
	h.panel(Rect2(66,86,1308,782),Color("102021"),h.GOLD)
	text("Life & land",103,139,300,34,h.LIGHT,true)
	text(g.life.stamp(),456,135,243,23,h.IVORY)
	h.coin(Vector2(698,127),12)
	text("%d silver"%g.market.silver,722,135,178,23,h.LIGHT)
	h.button("village/5",Rect2(956,106,162,43),"Mill Lane")
	h.button("village/6",Rect2(1130,106,143,43),"River")
	h.button("close",Rect2(1285,106,52,43),"×")
	for i in 7: button("tab/"+str(i),c.TABS[i],95+i*179,166,172,i==c.tab)
	h.panel(Rect2(89,216,446,458),BLUE,h.EDGE)
	page()
	if not c.lane().present():
		text("Bring "+g.TITLES[0]+" to Northgate to act here.",575,373,710,24,h.GOLD)
		h.button("trail",Rect2(575,405,260,44),"Take the North Road")
	elif c.lane().trading:
		text("Close the Mill Lane counter before taking on other work.",575,377,710,23,h.GOLD)
	else:
		var y=321
		for row in c.choices():
			if row.id.begins_with("step"): continue
			var time=""
			if row.hours: time=str(row.hours)+" h" if row.hours>=1 else "%d min"%roundi(row.hours*60)
			if row.cost: time+=("   ·   " if time else "")+str(row.cost)+" silver"
			button(row.id,row.label,574,y,204,not row.reason and y==321)
			var status=(row.reason+"     " if row.reason else "")+time
			if status: text(status,795,y+15,527,17,RUST if row.reason else h.GOLD)
			text(row.detail,795,y+(37 if status else 28),535,20)
			y+=50
	h.line(Vector2(97,691),Vector2(1343,691))
	var notice=c.note
	if not notice and c.tab==1:
		var replies=["“Help me with the madder and I’ll show you how to read the hedgerows.”","“Mend a wall beside me. You can tell a lot about someone by the stones they choose.”"]
		var score=c.home[Home.bond(c.person)]
		if score<0: notice="“I remember the fair. Are you here to help or to compete again?”"
		elif c.home.spouse==c.person: notice="“I want us to agree before we sell our home. Let’s have five good days together.”"
		else: notice=replies[c.person]
	if not notice:
		var due=c.lane().due
		notice="Merrin needs two flour before "+c.lane().stamp(due)+"." if due else "Waiting advances all deadlines. Paid mill shifts start between 07:00 and 14:00."
		if c.town.families and c.town.stores<=1: notice="Stonebrook has %d nights of food left. Stock the granary to keep your families."%c.town.stores
	text(notice,105,727,1210,22,h.LIGHT)
	var skip=int(c.note!="" and not c.journal.is_empty() and c.journal[0].ends_with(c.note))
	for i in mini(2,c.journal.size()-skip):
		text(c.journal[i+skip],105,760+26*i,1200,19,h.FADED)
	text("Northgate    ·    "+g.seasons.today(),105,836,490,21,h.GOLD)
	if c.lane().present():
		button("wait","Wait 1 hour",735,808,166)
		if g.life.hour()<18: button("evening","Until 18:00",913,808,181)
		button("morning","Next day   ·   09:00",1106,808,229)
