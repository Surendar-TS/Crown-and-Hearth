extends RefCounted
## An illustrated district map and the three doors off the quay.
var h
var v
var r
const INK=Color("1d302f")
const BRASS=Color("d4a864")
const WOOD=Color("50382b")
const CREAM=Color("e6c891")
const ROOFS=[Color("943e2b"),Color("34585a"),Color("ab672e")]

func box(x,y,w,d,c):
	h.draw_rect(Rect2(x,y,w,d),c)

func text(s,x,y,w,size=21,col=null,title=false):
	h.text_at(s,x,y,w,size,col if col else h.IVORY,h.DISPLAY if title else h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)

func button(id,label,x,y,w,primary=false):
	h.button("town/"+id,Rect2(x,y,w,43),label,primary,17)

func house(x,y,n):
	box(x-48,y-4,99,9,Color("30251855"))
	box(x-41,y-54,82,54,WOOD)
	box(x-38,y-50,76,46,CREAM)
	box(x+19,y-91,12,40,WOOD)
	box(x+17,y-91,16,5,BRASS)
	h.draw_colored_polygon(PackedVector2Array([Vector2(x-53,y-48),Vector2(x-25,y-85),Vector2(x+25,y-85),Vector2(x+53,y-48)]),ROOFS[n])
	for i in 4: box(x-26-i*7,y-82+9*i,52+14*i,2,Color("231e2338"))
	box(x-44,y-50,88,5,WOOD)
	box(x-10,y-34,20,34,WOOD)
	for d in [-1,1]:
		box(x+26*d-7,y-35,14,19,INK)
		box(x+26*d-5,y-33,10,15,BRASS)
		box(x+26*d-1,y-33,2,15,WOOD)
		box(x+16*d-2,y-46,4,43,WOOD)

func landscape():
	# Chart of the same banks before and after the flood.
	box(0,0,450,376,Color("dac797"))
	h.draw_circle(Vector2(363,56),33,Color("e7ad52"))
	for i in 3:
		var path=PackedVector2Array([Vector2(0,172)])
		for j in 11:
			path.append(Vector2(45*j,64+30*i+25*sin(j*1.6+i*2)))
		path.append(Vector2(450,172))
		h.draw_colored_polygon(path,[Color("a9ab82"),Color("77896a"),Color("586f55")][i])
	box(0,170,450,206,Color("809255"))
	for i in 22:
		var x=14+posmod(i*67,420)
		var y=109+posmod(i*43,65)
		box(x-2,y-19,4,27,WOOD)
		for j in 2:
			var a=y-11*j
			h.draw_colored_polygon(PackedVector2Array([Vector2(x-11,a),Vector2(x,a-32),Vector2(x+11,a)]),Color("284b3c"))
	for i in 3:
		var cx=83+142*i
		house(cx,191-14*(i%2),i)
	for x in 450:
		var y=225+roundi(14*sin(x*0.022))
		box(x,y-6,1,96,Color("c1ad70"))
		box(x,y,1,85,Color("376763"))
	for i in 55:
		var x=posmod(i*47,428)
		box(x,234+14*sin(x*0.022)+posmod(i*11,63),9+i%14,2,Color("9ac3a966"))
	for j in 15:
		if j in [5,6,7,8,9]: continue
		box(200,195+j*9,50,8,WOOD)
		box(202,195+j*9,46,5,Color("98704c"))
	for x in [195,247]:
		for y in [200,231,289,320]: box(x,y-10,8,21,WOOD)
	if r.route==r.CHARTER:
		box(95,204,52,129,WOOD)
		for j in 12:
			box(98,205+11*j,46,10,Color("a99775") if j%2 else Color("857962"))
	if r.route==r.FORD:
		for i in 8: h.draw_circle(Vector2(75+6*sin(i),225+13*i),7,Color("b9af93"))
	if r.route==r.FERRY or r.away:
		h.draw_colored_polygon(PackedVector2Array([Vector2(293,275),Vector2(383,275),Vector2(366,291),Vector2(305,291)]),WOOD)
		box(334,203,4,73,WOOD)
		h.draw_colored_polygon(PackedVector2Array([Vector2(341,210),Vector2(373,268),Vector2(341,268)]),CREAM)
	if r.away:
		for i in 3:
			var cx=83+142*i
			var area=Rect2(162+cx-64,337,128,126)
			h.areas["town/door/"+str(i+1)]=area
			var hot=area.has_point(h.game.cursor)
			box(cx-64,185,128,29,BRASS if hot else INK)
			h.text_at(["Bakehouse","Heron Inn","Kit’s house"][i],cx-64,206,128,18,INK if hot else CREAM)
	box(0,333,450,43,INK)
	h.text_at("Alderwick" if r.away else r.ROUTES[r.route],0,362,450,21,h.LIGHT,h.DISPLAY)

func interior():
	box(0,0,450,376,WOOD)
	for i in 14:
		box(6,6+i*26,438,24,Color("77553b") if i%2 else Color("825d40"))
	box(55,62,340,233,ROOFS[r.room-1])
	h.draw_rect(Rect2(64,71,322,215),CREAM,false,2)
	for x in [88,362]:
		box(x-39,10,78,15,INK)
		for dx in [-26,0,26]: box(x+dx-2,10,4,15,BRASS)
	for y in [98,227]:
		box(18,y-25,100,50,WOOD)
		box(22,y-21,92,42,Color("b47c46"))
		for j in 3:
			var x=39+25*j
			if r.room==1:
				h.draw_circle(Vector2(x,y),12,CREAM)
				box(x-2,y-8,4,16,BRASS)
			elif r.room==2:
				h.draw_circle(Vector2(x,y),10,INK)
				h.draw_circle(Vector2(x,y),6,BRASS)
			else:
				box(x-8,y-14,16,28,ROOFS[j])
				box(x-8,y-4,16,4,CREAM)
	box(313,47,109,227,WOOD)
	box(320,54,95,213,Color("be8b51"))
	for i in 6: box(320,68+i*34,95,3,WOOD)
	if r.room==1:
		h.draw_circle(Vector2(366,147),43,INK)
		h.draw_circle(Vector2(366,147),28,Color("c25d28"))
		h.draw_circle(Vector2(365,146),17,BRASS)
	elif r.room==2:
		box(330,67,75,191,CREAM)
		box(334,105,67,148,Color("376463"))
		box(334,112,67,4,BRASS)
	else:
		for i in 11: box(330+i*7,70,3,173,CREAM)
		for j in 6: box(327,70+16*j,80,14,ROOFS[j%3])
	h.draw_circle(Vector2(215,167),47,BRASS)
	h.draw_circle(Vector2(215,167),44,INK)
	h.draw_texture_rect(h.portraits[0].get_texture(),Rect2(175,127,80,80),false)
	box(167,298,98,37,INK)
	box(0,333,450,43,INK)
	h.text_at(r.STOPS[r.room],0,362,450,21,h.LIGHT,h.DISPLAY)

func draw(hud,village):
	h=hud
	v=village
	r=v.river
	if r.away:
		for i in 4: button("room/"+str(i),r.STOPS[i],162+280*i,173,272,r.room==i)
	h.panel(Rect2(161,248,452,378),INK,h.GOLD)
	h.draw_set_transform(Vector2(162,249))
	if r.away and r.room: interior()
	else: landscape()
	h.draw_set_transform(Vector2.ZERO)
	text("Bag    ·    %d wheat     %d flour"%v.lane.bag,164,667,445,22,h.LIGHT)
	var deadline="Merrin   ·   "+v.lane.stamp(v.lane.due) if v.lane.due else "Advance owed   ·   %d silver"%v.lane.advance
	text(deadline,164,699,446,20,h.FADED)
	if r.away: town()
	else: crossing()
	h.line(Vector2(162,740),Vector2(1276,740))
	h.text_at(v.note if v.note else "Travel advances time for everyone. Check promises and leases before leaving.",160,790,1120,22,h.LIGHT if v.note else h.FADED)

func crossing():
	if not v.lane.present() or r.flood<0:
		text("A cart in the rain",651,292,627,30,h.LIGHT,true)
		text("The mill bridge is down. Odo and his grain are on the far bank.",651,349,627)
		text("Northgate needs wheat. Alderwick’s baker will buy your flour.",651,386,627)
		if not v.lane.present():
			text("Bring the company to Northgate. For a peaceful journey,",651,467,627)
			text("enable safe passage on the North Road [N].",651,503,627)
			button("go","Travel to Northgate",651,558,300,true)
		else:
			text("Taking the job starts a shortage at Mill Lane. Odo’s stock",651,465,627)
			text("falls to at most two wheat until the next cart arrives.",651,501,627)
			text("If you leave it, the reeve opens a detour in two days.",651,537,627,21,h.FADED)
			button("flood","Help Odo",651,587,300,true)
		return
	text(r.ROUTES[r.route],651,289,625,29,h.LIGHT,true)
	if not r.ready():
		text("Close the counter, finish escorts and gather everyone here.",651,348,630)
		if v.lane.trading: button("page/5","Mill Lane",651,402,288)
		elif not v.game.trail.escorting: button("go","Gather in Northgate",651,402,288)
		return
	if r.surveying:
		text("Odo’s map",651,342,613,24,h.GOLD,true)
		text("“My wheels need firm gravel. Avoid the deep pool",651,389,620)
		text("where the millrace meets the river.”",651,422,620)
		text("Choose a bank to sound. Allow three hours to mark a safe",651,477,620,20,h.FADED)
		text("route for the cart. A failed survey takes one hour.",651,506,620,20,h.FADED)
		button("sound/0","Willow gravel bar",651,548,291)
		button("sound/1","Mill pool",957,548,296)
		button("survey","Back to the crossing",651,640,291)
	elif not r.route:
		text("Open one route for everyone. Travel ends current duties.",651,326,626,20,h.FADED)
		button("survey","Survey ford   ·   3 h",651,352,264)
		text("Free   ·   3 h each way   ·   6 wheat daily",933,380,355,19)
		button("ferry","Fund ferry   ·   1 h",651,411,264)
		text("6 silver once   ·   2 h each way   ·   8 wheat",933,439,355,19)
		h.line(Vector2(651,478),Vector2(1270,478))
		text("A disputed toll",651,519,603,23,h.LIGHT,true)
		text("Check both records to open the one-hour causeway for free.",651,552,626)
		button("slip","Read toll slip",651,575,181,bool(r.clues&1))
		button("charter","Read charter",844,575,185,bool(r.clues&2))
		if r.clues==3: button("dispute","Claim exemption   ·   1 h",1041,575,231,true)
		text("On day %d the reeve opens a four-hour detour if you wait."%(r.flood+3),651,684,627,20,h.FADED)
	else:
		text("Odo brings %d wheat at %02d:00. Two wheat cost %d silver."%[r.STOCK[r.route],r.cart_hour(),r.grain_price()],651,341,627)
		text("Alderwick buys flour and sells wheat. Pack at Mill Lane.",651,382,627)
		if not r.letter and r.posted!=v.day:
			button("letter","Carry Nell’s letter   ·   earn 9 silver on delivery",651,426,604,true)
		else: text("Deliver Nell’s letter to Kit at the weaver’s house." if r.letter else "Nell posts another letter tomorrow.",651,456,620,22,h.GOLD)
		h.line(Vector2(651,505),Vector2(1270,505))
		var arrival=v.game.life.stamp(r.HOURS[r.route])
		text("Everyone travels. Duties end. Arrive   ·   "+arrival,651,559,627,20,h.FADED)
		button("cross","To Alderwick   ·   %d h   ·   Free"%r.HOURS[r.route],651,593,604,true)
		if v.lane.key_until: text("Room key until "+v.lane.stamp(v.lane.key_until),651,693,627,20,h.GOLD)

func town():
	text(["The river steps","Rye & barley","The Heron Inn","Kit’s loom"][r.room],651,290,627,29,h.LIGHT,true)
	match r.room:
		0:
			text("A bell rings across the water. The first ovens are hot.",651,354,627)
			text("Visit the bakehouse to sell flour or stock up on wheat.",651,394,627)
			text("Kit is waiting for Nell’s letter." if r.letter else "Look for courier work in Northgate.",651,459,627,22,h.GOLD)
			button("room/1","Enter bakehouse",651,496,289,true)
			button("room/3","Visit Kit",955,496,299)
		1:
			text("A sack of flour costs less once the baker has her first.",651,340,627)
			text("%d flour still wanted   ·   %d wheat for sale"%[r.demand,r.grain],651,391,627,23,h.GOLD)
			button("sellflour","Sell 1 flour   ·   +%d silver"%r.flour_price(),651,430,292,v.lane.bag[1]>0 and r.demand>0)
			button("buygrain","Buy 2 wheat   ·   4 silver",957,430,298)
			text("Today’s stock and orders reset at midnight.",651,538,627,20,h.FADED)
		2:
			text("A bowl of stew and a bed for two hours.",651,345,627)
			text("A full meal and up to 45 energy for "+v.game.TITLES[0]+".",651,383,627)
			button("rest","Eat & rest   ·   3 silver",651,431,380,true)
			text("Notice board   ·   Carts use the "+r.ROUTES[r.route]+".",651,534,627,21,h.GOLD)
		3:
			text("“My sister Nell writes from Northgate. Any news?”",651,348,627)
			if r.letter: button("post","Give Kit the letter   ·   +9 silver",651,409,390,true)
			else: text("No letter in your bag.",651,434,627,22,h.FADED)
			if v.chronicle.watch.marked: button("smuggle","Sell the pin   ·   +22 silver",651,467,390)
			text("Letters delivered   ·   %d"%r.deliveries,651,533,627,22,h.GOLD)
	h.line(Vector2(651,590),Vector2(1270,590))
	button("return","Back to Northgate   ·   %d h   ·   Free"%r.HOURS[r.route],651,628,604)
	text("Arrive   ·   "+v.game.life.stamp(r.HOURS[r.route]),651,708,614,20,h.FADED)
