extends RefCounted
## Painted by CompanyHUD. Keep all hit regions in the parent control so
## keyboard, mouse and window scaling share one coordinate system.
const Stories=preload("res://stories.gd")
const GREEN=Color("8ec9ae")
const RULE=Color("525944")
const FILL=Color("192a25")
const DARK=Color("101b19")
var h
var g
var c
var p
var hover=-1
var offset=0

func left(s,x,y,w,size=21,color=Color("f6ebd3"),display=false):
	h.text_at(s,x,y,w,size,color,h.DISPLAY if display else h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)

func bar(x,y,w,fraction,col):
	h.draw_rect(Rect2(x,y,w,6),Color("394039"))
	h.draw_rect(Rect2(x,y,w*clampf(fraction,0,1),6),col)

func draw(hud):
	h=hud
	g=h.game
	c=g.career
	p=c.records[c.who]
	h.draw_rect(Rect2(0,0,1440,900),Color("030909ce"))
	h.panel(Rect2(82,45,1276,808),DARK,h.GOLD)
	h.draw_rect(Rect2(90,53,1260,792),Color("615539"),false,1)
	for x in [90,1350]:
		for y in [53,845]: h.jewel(Vector2(x,y),5,h.GOLD)
	var mark=Vector2(147,101)
	h.jewel(mark,24,h.EDGE)
	h.jewel(mark,21,Color("223d33"))
	for sign_x in [-1,1]:
		h.line(mark+Vector2(sign_x*10,-8),mark+Vector2(sign_x*10,6),h.GOLD,2)
		for y in [-8,6]:
			h.line(mark+Vector2(sign_x*10,y),mark+Vector2(0,y+4),h.LIGHT,2)
	h.line(mark+Vector2(0,-4),mark+Vector2(0,11),h.LIGHT,2)
	left("Company records",193,115,565,34,h.LIGHT,true)
	h.text_at(g.life.stamp(),808,109,238,22,h.FADED)
	h.coin(Vector2(1096,101),12)
	left("%d silver"%g.market.silver,1121,109,135,20,h.SILVER,true)
	h.button("close",Rect2(1267,79,48,43),"×",false,23)
	var span=1200.0/g.members.size()
	for i in g.members.size():
		var x=125+i*span
		var r=Rect2(x,146,span-10,71)
		var chosen=c.who==i
		var row=c.records[i]
		h.areas["record/member/"+str(i)]=r
		h.panel(r,Color("3c3829") if chosen else FILL,h.GOLD if chosen or r.has_point(g.cursor) else RULE)
		h.draw_texture_rect(h.portraits[i].get_texture(),Rect2(x+5,151,60,60),false)
		left(g.TITLES[i],x+73,175,span-88,18,h.IVORY,true)
		left("Level %d"%c.level(row),x+73,201,span-89,19,h.GOLD if chosen else h.FADED)
		if row.story==Stories.READY:
			h.jewel(Vector2(x+span-31,167),11,GREEN)
			h.text_at("!",x+span-43,173,24,18,DARK,h.DISPLAY)
		if c.points(row)>0:
			h.jewel(Vector2(x+span-31,195),11,h.GOLD)
			h.text_at("+",x+span-43,201,24,19,DARK,h.DISPLAY)
	portrait()
	hover=-1
	for i in 4:
		var label=["Skills","Attributes","Story","History"][i]
		if i==Stories.PAGE and p.story==Stories.READY: label+="   !"
		if i==1 and c.points(p)>0: label+="   +%d"%c.points(p)
		h.button("record/page/"+str(i),Rect2(505+i*205,239,195,48),label,c.page==i,18)
	match c.page:
		0: skills()
		1: attributes()
		Stories.PAGE: story()
		3: history()
	h.line(Vector2(125,778),Vector2(1315,778))
	var tip=["Reach rank 2, then choose one combat and one trade specialisation. Switch them freely.",
		"Each level earns one permanent point. Invest up to four points per attribute.",
		"Stories marked with ! can wait. Each companion can keep one permanent benefit.",
		"Use the arrows or number keys to browse companions. The last twelve milestones are kept."][c.page]
	if hover>=0: tip=c.PRACTICE[hover]+"    •    "+effect(hover)+"    •    "+c.FOCUS[hover]+" when focused"
	elif c.note: tip=c.note
	h.text_at(tip,125,819,1190,22,h.LIGHT if c.note or hover>=0 else h.FADED)

func portrait():
	var m=g.members[c.who]
	h.panel(Rect2(125,239,356,517),Color("192d29"),h.EDGE)
	# The same rig as the armoury, framed by a circular brass dial.
	var center=Vector2(303,446)
	for j in 8: h.draw_circle(center,137-15*j,Color("274338").lightened(j*0.018))
	for j in 48:
		var d=Vector2.RIGHT.rotated(j*TAU/48)
		h.line(center+d*134,center+d*(144 if j%4==0 else 140),h.GOLD if j%4==0 else h.EDGE,1)
	h.draw_arc(center,137,0,TAU,80,h.EDGE,1,true)
	h.text_at(g.TITLES[c.who],133,277,340,26,h.LIGHT,h.DISPLAY)
	h.text_at("Household successor" if p.id==0 and g.village.chronicle.court.previous else c.ORIGIN[p.id],133,301,340,20,h.FADED)
	h.draw_set_transform(Vector2(303,566),0,Vector2(1,0.21))
	h.draw_circle(Vector2.ZERO,73,Color("071310ab"))
	h.draw_set_transform(Vector2.ZERO)
	h.draw_texture_rect(h.fitting.get_texture(),Rect2(152,293,302,309),false)
	h.button("spin_kit/-1",Rect2(141,542,38,36),"<")
	h.button("spin_kit/1",Rect2(425,542,38,36),">")
	var maxed=c.level(p)==c.MAX_LEVEL
	var xp=c.total(p)
	left("Level %d"%c.level(p),147,619,115,19,h.GOLD,true)
	h.text_at("%d XP   •   Max"%xp if maxed else "%d / %d XP"%[xp,c.level(p)*c.STEP],257,619,198,21,h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	bar(148,629,306,1.0 if maxed else (xp%c.STEP)/float(c.STEP),h.GOLD)
	for j in 3:
		var value=[ceili(m.health),p.morale,p.loyalty][j]
		var x=149+j*105
		h.text_at(["Health","Morale","Loyalty"][j],x,674,96,16,h.FADED,h.DISPLAY)
		var col=[h.RED,GREEN,h.LIGHT][j] if value>=35 else h.RED
		h.text_at(str(value),x,711,96,26,col,h.DISPLAY)
		bar(x+5,725,86,value/100.0,col)

func symbol(s,at):
	match s:
		0: h.crossed(at,h.GOLD)
		1: h.item_icon(3,at)
		2:
			h.line(at+Vector2(-10,0),at+Vector2(10,0),GREEN,7)
			h.line(at+Vector2(0,-10),at+Vector2(0,10),GREEN,7)
		8:
			h.line(at-Vector2(7,-11),at+Vector2(4,-7),h.GOLD,5)
			h.line(at+Vector2(-6,-12),at+Vector2(13,-3),h.SILVER,9)
		_: h.icon([0,1,2,4,5][s-3],at,1.12)

func effect(s):
	var rank=c.rank_of(p,s)
	if s<=1: return "%d%% shorter attack cooldown"%(2*rank)
	if s==2: return "%.1f seconds to revive to %d HP"%[c.aid_time(c.who),c.aid_health(c.who)]
	if s==8:
		if rank==0: return "Rank 1 saves timber on large recipes"
		if rank<3: return "Save 1 timber on 3-timber recipes"
		return "Save timber and stone on large recipes"
	return "%d%% of base work speed"%roundi(c.work_rate(c.who,s)*100)

func skills():
	for j in 2:
		left(["Combat","Trades"][j],505+411*j,326,370,19,h.GOLD,true)
	for i in 9:
		var x=505 if i<3 else 916
		var y=342+70*(i if i<3 else i-3)
		var r=Rect2(x,y,399,62)
		var active=i in p.focus
		var rank=c.rank_of(p,i)
		var hot=r.has_point(g.cursor)
		if hot: hover=i
		h.areas["record/study/"+str(i)]=r
		h.panel(r,Color("234034") if active else (Color("2b352b") if hot else FILL),GREEN if active else (h.GOLD if hot else RULE))
		symbol(i,Vector2(x+33,y+30))
		left(c.SKILLS[i],x+63,y+26,154,19,h.IVORY,true)
		left("Rank %d"%rank,x+218,y+26,87,18,h.GOLD)
		var end=c.THRESHOLDS[mini(rank+1,5)]
		var step=c.THRESHOLDS[rank]
		bar(x+64,y+42,129,1.0 if rank==5 else (p.skills[i]-step)/float(end-step),GREEN if active else h.GOLD)
		left("%d / %d XP"%[p.skills[i],end] if rank<5 else "Master",x+204,y+51,105,16,h.FADED)
		if rank>=2:
			h.panel(Rect2(x+309,y+13,79,36),Color("335544") if active else DARK,GREEN if active else h.EDGE)
			h.text_at("Active" if active else "Focus",x+309,y+36,79,14,GREEN if active else h.GOLD,h.DISPLAY)
		elif i==c.KNACK[p.id]:
			h.text_at("+2 XP",x+308,y+37,81,17,GREEN)
	h.panel(Rect2(505,555,399,199),Color("202a22"),RULE)
	left(c.TRAITS[p.id],525,590,350,19,h.GOLD,true)
	left("+2 XP for "+c.SKILLS[c.KNACK[p.id]]+" practice",525,616,358,20,h.IVORY)
	h.line(Vector2(526,632),Vector2(880,632),RULE)
	for j in 2:
		var key=p.focus[j]
		var y=662+55*j
		left(["Combat","Trade"][j],525,y,120,16,h.FADED,true)
		left(c.SKILLS[key] if key>=0 else "No focus chosen",654,y,226,20,GREEN if key>=0 else h.FADED)
		if key>=0: left(c.FOCUS[key],525,y+23,362,18,h.GOLD)

func attributes():
	left("Training",506,332,450,21,h.GOLD,true)
	h.text_at("%d available"%c.points(p),1020,332,289,21,h.LIGHT,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	var details=[
		["Forestry, mining and building speed", "Each point adds 1 melee damage."],
		["Foraging and cooking speed","Each point adds 1 arrow damage."],
		["Less morale lost to hunger, fatigue and wounds","Each point cuts first aid time by 0.1 s."]]
	for i in 3:
		var y=351+118*i
		h.panel(Rect2(505,y,810,105),FILL,RULE)
		h.jewel(Vector2(561,y+52),36,h.EDGE)
		h.jewel(Vector2(561,y+52),33,DARK)
		h.text_at(str(c.stat(p,i)),523,y+61,76,25,h.LIGHT,h.DISPLAY)
		left(c.ATTRS[i],614,y+32,177,19,h.LIGHT,true)
		left(details[i][0],614,y+60,450,20,h.IVORY)
		left(details[i][1],614,y+85,450,19,h.FADED)
		for j in 4: h.jewel(Vector2(808+j*23,y+25),7,h.GOLD if j<p.spent[i] else Color("40544a"))
		if c.points(p)>0 and p.spent[i]<4:
			h.button("record/train/"+str(i),Rect2(1119,y+30,175,45),"Confirm" if c.pending==i else "Train   +1",c.pending==i,16)
		else: h.text_at("Full" if p.spent[i]==4 else "No points",1119,y+61,175,16,h.FADED,h.DISPLAY)
	var k=g.gear.kits[c.who]
	h.item_icon(k.weapon,Vector2(531,730))
	left("%s    •    %d damage"%[g.gear.NAMES[k.weapon],g.gear.personal_damage(c.who,k.weapon)],563,739,348,21,h.IVORY)
	left("%d%% armour    •    %.1f s first aid"%[g.gear.reduction(c.who),c.aid_time(c.who)],962,739,350,21,h.IVORY)

func history():
	left("Before Briarwood",505,331,386,19,h.GOLD,true)
	h.text_at("Victories  %d    •    Times downed  %d"%[p.wins,p.downs],855,331,457,20,h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	var lines=c.LIVES[p.id]
	if p.id==0 and g.village.chronicle.court.previous:
		lines=["You took the household seal from "+g.village.chronicle.court.previous+".","The company’s property and obligations passed to you."]
	for i in 2: left(lines[i],505,363+27*i,805,22,h.IVORY)
	h.line(Vector2(505,409),Vector2(1315,409),RULE)
	left("Milestones",505,446,331,19,h.GOLD,true)
	offset=clampi(offset,0,ceili(p.log.size()/6.0)-1)
	if p.log.size()>6:
		h.button("record/log",Rect2(1120,417,193,36),"Older entries" if offset==0 else "Recent entries",false,14)
	for j in 6:
		var index=j+offset*6
		if index>=p.log.size(): break
		var entry=p.log[index]
		var y=482+j*32
		h.jewel(Vector2(511,y-6),5,GREEN if index==0 else h.EDGE)
		left(entry[0],531,y,177,18,h.FADED)
		left(entry[1],713,y,595,20,h.IVORY)
	h.line(Vector2(505,664),Vector2(1315,664),RULE)
	left("High morale speeds up work. Loyal companions learn faster.",505,699,548,20,h.IVORY)
	left("A daily bonus adds 12 morale and 6 loyalty.",505,728,531,20,h.FADED)
	if p.paid!=g.market.day(): h.button("record/bonus",Rect2(1057,685,258,50),"Pay 5 silver",false,16)
	else: h.text_at("Paid today",1055,718,260,17,GREEN,h.DISPLAY)

func story():
	var tale=Stories.TALES[p.id]
	var locked=p.story==Stories.LOCKED
	var ready=p.story==Stories.READY
	var status="A story awaits" if ready else ("To unlock" if locked else "Remembered")
	var tint=h.GOLD if locked else GREEN
	h.panel(Rect2(505,308,810,229),Color("1c302a"),RULE)
	h.jewel(Vector2(564,368),38,h.EDGE)
	h.jewel(Vector2(564,368),35,DARK)
	symbol(c.KNACK[p.id],Vector2(564,368))
	left(status,623,353,660,16,tint,true)
	left(tale.title,622,392,660,29,h.LIGHT,true)
	h.line(Vector2(533,417),Vector2(1287,417),RULE)
	if locked:
		left(tale.task+".",535,461,752,24,h.IVORY)
		left("Check back on the next full hour outside battle.",535,500,752,21,h.FADED)
	else:
		for j in 3: left(tale.lines[j],535,453+j*30,752,23,h.IVORY)
	if p.story>=0:
		var reply=tale.choices[p.story]
		h.panel(Rect2(505,555,810,199),FILL,h.EDGE)
		left(reply[0],535,605,748,22,h.GOLD,true)
		left(reply[2],535,649,748,24,h.IVORY)
		h.line(Vector2(535,676),Vector2(1285,676),RULE)
		left(Stories.EFFECTS[reply[1]],535,723,748,22,GREEN)
		return
	for j in 2:
		var reply=tale.choices[j]
		var x=505+j*412
		var chosen=c.answer==j
		h.panel(Rect2(x,555,398,199),Color("27372a") if chosen else FILL,h.GOLD if chosen else RULE)
		h.text_at(reply[0],x+10,602,378,19,h.LIGHT,h.DISPLAY)
		h.text_at(Stories.EFFECTS[reply[1]],x+8,645,382,21,GREEN)
		if ready:
			h.button("record/answer/"+str(j),Rect2(x+52,678,294,49),"Confirm" if chosen else "Choose",chosen,17)
		else:
			h.line(Vector2(x+57,701),Vector2(x+119,701),RULE)
			h.line(Vector2(x+279,701),Vector2(x+341,701),RULE)
			h.text_at("Locked",x+119,707,160,16,h.FADED,h.DISPLAY)
