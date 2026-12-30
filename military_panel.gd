extends RefCounted
## The muster roll pauses camp. Unit commands remain live in combat.
const COLORS=[Color("8bc5bc"),Color("e0bb78")]

func banner(h,p,unit):
	var c=COLORS[unit]
	h.draw_colored_polygon(PackedVector2Array([p+Vector2(-12,-15),p+Vector2(12,-15),p+Vector2(12,8),p+Vector2(0,16),p+Vector2(-12,8)]),c)
	h.jewel(p,7,h.INK)
	h.jewel(p,3,c)

func draw(h):
	var g=h.game
	var a=g.military
	var day=g.market.day()
	h.draw_rect(Rect2(0,0,1440,900),Color("050b0ac8"))
	h.panel(Rect2(74,56,1292,788),Color("101915"),h.GOLD)
	h.draw_rect(Rect2(82,64,1276,772),Color("5a5138"),false,1)
	h.crossed(Vector2(137,119),h.GOLD)
	h.text_at("Military company",174,130,480,34,h.LIGHT,h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	h.text_at(g.life.stamp(),684,124,200,23,h.IVORY)
	h.coin(Vector2(932,116))
	h.text_at("%d silver"%g.market.silver,953,124,142,23,h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	h.button("gear",Rect2(1103,93,157,45),"Armoury [L]",false,16)
	h.button("close",Rect2(1272,93,49,45),"×",false,23)
	h.line(Vector2(111,157),Vector2(1329,157))
	h.text_at("Muster roll",111,199,352,23,h.GOLD,h.DISPLAY)
	h.text_at("%d ready    •    %d of 6 enlisted"%[a.ready(day).size(),a.soldiers.size()],111,231,352,21,h.FADED)
	for id in a.NAMES.size():
		var y=253+id*73
		var row=Rect2(109,y,356,66)
		if id>=a.soldiers.size():
			h.draw_rect(row,Color("17211d"))
			h.text_at(a.NAMES[id]+"    ·    Available",109,y+40,356,20,h.EDGE)
			continue
		var s=a.soldiers[id]
		var active=id==a.who
		h.panel(row,Color("353329") if active else h.INK,h.GOLD if active or row.has_point(g.cursor) else h.EDGE)
		h.areas["troop/select/"+str(id)]=row
		if s.unit>=0: banner(h,Vector2(137,y+33),s.unit)
		h.text_at("%d   %s"%[id+1,a.NAMES[id]],162,y+28,178,18,h.LIGHT if active else h.IVORY,h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		var rank="Veteran" if s.veteran else ("Promote" if s.xp>=a.VETERAN_XP else "Recruit")
		var duty=a.UNITS[s.unit] if s.unit>=0 else "Reserve"
		h.text_at("%s   •   %s   •   %d HP"%[rank,duty,s.hp],162,y+53,255,18,h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		h.text_at("Paid" if s.paid==day else "Unpaid",360,y+28,97,19,h.REST_COLOR if s.paid==day else h.RED)
	if a.soldiers.size()<a.NAMES.size():
		h.button("troop/hire",Rect2(109,702,356,53),"Recruit %s   ·   %d silver"%[a.NAMES[a.soldiers.size()],a.FEE],true,17)
	else: h.text_at("Full roster",109,738,356,22,h.FADED)
	if a.soldiers.is_empty():
		h.panel(Rect2(492,182,835,352),Color("15211b"))
		h.crossed(Vector2(909,251),h.GOLD)
		h.text_at("Raise a unit",500,312,819,31,h.LIGHT,h.DISPLAY)
		h.text_at("Recruit a soldier with a short blade for 5 silver.",500,365,819,25,h.IVORY)
		h.text_at("Choose Oak or Hart, issue gear and pay 2 silver for today’s service.",500,407,819,23,h.IVORY)
		h.text_at("Paid soldiers join raids and road battles. Edwin still duels alone.",500,464,819,22,h.FADED)
	else:
		details(h,a,a.soldiers[a.who],day)
	units(h,a)
	h.line(Vector2(111,772),Vector2(1329,772))
	var hint="Only paid unit members deploy. Wages expire at midnight. Select a soldier with 1–6."
	h.text_at(a.note if a.note else hint,112,809,1216,22,h.LIGHT if a.note else h.FADED)

func details(h,a,s,day):
	var g=h.game
	h.panel(Rect2(492,182,414,352))
	h.text_at(a.NAMES[a.who]+"   ·   "+("Veteran" if s.veteran else "Recruit"),499,224,400,24,h.LIGHT,h.DISPLAY)
	h.text_at("%d HP    •    %d XP    •    %d silver per day"%[s.hp,s.xp,a.wage(s)],500,258,398,20,h.IVORY)
	for i in 3:
		var id=[0,1,-1][i]
		h.button("troop/assign/"+str(id),Rect2(510+i*128,279,121,41),["Oak","Hart","Reserve"][i],s.unit==id,15)
	if s.paid!=day:
		h.button("troop/pay",Rect2(510,335,378,45),"Pay today   ·   %d silver"%a.wage(s),true,17)
	else: h.text_at("Paid until midnight",510,364,378,22,h.REST_COLOR)
	if s.hp<100: h.button("troop/heal",Rect2(510,391,378,39),"Recover   ·   1 meal",false,15)
	else: h.text_at("Fit for duty",510,417,378,20,h.FADED)
	if s.veteran: h.text_at("+3 damage   •   Eligible for command",510,479,378,21,h.GOLD)
	else:
		if s.xp>=a.VETERAN_XP:
			h.button("troop/promote",Rect2(510,445,378,40),"Promote   ·   3 silver per day",true,15)
		else: h.text_at("Promotion at 10 XP",510,471,378,21,h.GOLD)
		h.text_at("+2 XP per hit    •    +10 per victory",510,510,378,19,h.FADED)
	h.text_at("Shared rack",926,207,401,22,h.GOLD,h.DISPLAY)
	for id in g.gear.NAMES.size():
		var y=222+id*41
		var worn=g.gear.equipped(s,id)
		var row=Rect2(926,y,401,39)
		if worn or row.has_point(g.cursor): h.panel(row,Color("313125"),h.GOLD)
		h.areas["troop/equip/"+str(id)]=row
		h.item_icon(id,Vector2(952,y+19))
		h.text_at(g.gear.NAMES[id],984,y+26,155,20,h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		h.text_at("× %d"%g.gear.rack[id],1138,y+26,61,20,h.FADED)
		var label=("Return" if id>=g.gear.SHIELD else "Equipped") if worn else "Issue"
		h.text_at(label,1201,y+25,119,15,h.LIGHT if worn else (h.IVORY if g.gear.rack[id] else h.EDGE),h.DISPLAY)
	h.text_at("Replaced gear returns to the rack.",926,533,401,19,h.FADED)

func units(h,a):
	h.text_at("Unit officers",492,582,835,22,h.GOLD,h.DISPLAY)
	for unit in 2:
		var x=492+unit*425
		var members=a.soldiers.filter(func(s):return s.unit==unit)
		h.panel(Rect2(x,600,410,96))
		banner(h,Vector2(x+34,648),unit)
		h.text_at(a.UNITS[unit],x+65,641,114,21,COLORS[unit],h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		h.text_at("%d assigned"%members.size(),x+65,670,120,18,h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		h.button("troop/officer/"+str(unit),Rect2(x+187,622,204,51),a.officer_name(unit)+"   ›",false,17)
	h.text_at("Click to cycle companions and unit veterans. Soldiers within 4 m of their officer deal +2 damage.",483,737,854,20,h.IVORY)

func battle(h):
	var g=h.game
	var a=g.military
	var y=460
	for unit in 2:
		var total=0
		var up=0
		for n in a.deployed.size():
			if a.soldiers[a.deployed[n]].unit==unit:
				total+=1
				if a.actors[n].health>0: up+=1
		if not total: continue
		h.panel(Rect2(26,y,298,95))
		var name=a.officer_name(unit)
		var leader=a.officer_index(unit)
		if leader<0: name="Unled"
		elif g.raid.unit(leader).health<=0: name+=" down"
		h.text_at("%s   ·   %d/%d   ·   %s"%[a.UNITS[unit],up,total,name],28,y+31,294,20,COLORS[unit])
		for order in 3:
			h.button("tactic/%d/%d"%[unit,order],Rect2(33+order*96,y+44,92,41),a.ORDERS[order],a.orders[unit]==order,13)
		y+=104
