extends RefCounted
const TEAL=Color("80c9be")
const TIPS=[
	"March in ranks towards the nearest enemy formation.",
	"Keep this position and fight enemies within reach.",
	"Escort Edwin on the move.",
	"Rush the enemy and break ranks for close combat.",
	"Swing around the enemy before closing in.",
	"Close ranks, hold ground and raise shields against attacks.",
	"Screen your archers from the nearest enemy formation.",
	"Regroup near the rear of the meadow.",
	"Let the formation’s own officer choose tactics."]

func briefing(h):
	var g=h.game
	var a=g.field
	h.draw_rect(Rect2(0,0,1440,900),Color("070c0bc0"))
	h.panel(Rect2(235,112,970,676),h.INK,h.GOLD)
	h.button("close",Rect2(1140,135,40,36),"X",false,17)
	h.text_at("Briar Meadow",260,190,920,40,h.LIGHT,h.DISPLAY)
	h.text_at("Break the red host before the two-minute horn. At the horn the larger standing force wins.",255,232,930,22,h.IVORY)
	h.line(Vector2(291,263),Vector2(1149,263))
	h.text_at("Strength per side",285,312,870,21,h.GOLD,h.DISPLAY)
	for i in 4:
		var n=a.SIZES[i]
		h.button("line/size/"+str(i),Rect2(302+i*211,335,202,55),"%d vs %d"%[n,n],a.size_side==n,19)
	var paid=g.military.ready(g.market.day()).size()
	h.text_at("%d companions and Edwin     •     %d paid soldiers     •     %d local troops"%[g.members.size()-1,paid,a.size_side-paid-g.members.size()],260,432,920,23,TEAL)
	h.text_at("Local captains command two infantry wings, archers and a reserve. Your own people keep their gear.",260,472,920,20,h.FADED)
	h.line(Vector2(291,500),Vector2(1149,500))
	h.text_at("General",295,559,155,21,h.GOLD,h.DISPLAY)
	h.button("line/general",Rect2(459,521,247,56),a.officer()+"   ›",true,20)
	var plans={"Defensive":"Brace the line before advancing","Escort":"Keep one wing with the archers","Aggressive":"Flank early and charge"}
	h.text_at(plans[a.doctrine()],720,559,421,22,h.IVORY)
	h.text_at("You fight as Edwin either way. Hand over command or take it back during battle.",260,626,920,22,h.FADED)
	h.button("line/lead",Rect2(302,660,408,64),"Lead the host",true,21)
	h.button("line/delegate",Rect2(730,660,407,64),"Delegate to "+a.officer(),false,20)
	h.text_at("Injuries and experience return to camp. Local troops stand down after the battle.",260,763,920,19,h.GOLD)

func draw(h):
	var g=h.game
	var a=g.field
	var r=g.raid
	h.battlefield()
	for i in 8:
		var line=a.lines[i]
		if line.phase!=a.FIGHTING: continue
		var p=g.project(line.center,270)
		var col=h.RED if i>=4 else (h.LIGHT if i==a.selected else TEAL)
		h.panel(Rect2(p.x-34,p.y-14,68,23),h.INK,col)
		h.text_at("%s  ·  %d"%[str(i%4+1),line.alive],p.x-33,p.y+3,66,16,col)
		h.draw_rect(Rect2(p.x-34,p.y+9,68*line.morale/100.0,3),col)
	h.panel(Rect2(26,26,298,88),h.INK,h.GOLD)
	h.text_at("Briar Meadow",26,62,298,22,h.LIGHT,h.DISPLAY)
	h.text_at("Allies   %d"%a.tally[0],30,96,139,21,TEAL)
	h.text_at("Enemy   %d"%a.tally[1],175,96,139,21,h.RED)
	h.button("help",Rect2(26,123,144,38),"Help  [H]",false,15)
	h.button("saves",Rect2(180,123,144,38),"Saves  [K]",false,15)
	h.button("retreat",Rect2(26,170,144,38),"Retreat",false,15)
	h.button("raid",Rect2(180,170,144,38),"Focus  [V]",false,15)
	g.orders.roster(h)
	if g.military.actors: h.muster.battle(h)
	h.panel(Rect2(571,26,298,51))
	h.button("pause",Rect2(578,32,137,39),"Play  [P]" if g.paused else "Pause  [P]",g.paused,16)
	h.text_at("%d s   ·   %s×"%[ceili(a.LIMIT-a.elapsed),str(g.SPEEDS[g.rate])],719,60,145,20,h.GOLD)
	h.panel(Rect2(1108,26,306,105))
	h.text_at("Command   ·   "+(a.officer() if a.delegated else "Edwin"),1110,56,302,18,h.LIGHT,h.DISPLAY)
	h.button("line/handover",Rect2(1119,72,284,44),"Resume command" if a.delegated else "Delegate to "+a.officer(),a.delegated,16)
	for i in 4:
		var line=a.lines[i]
		var y=140+i*74
		var box=Rect2(1108,y,306,69)
		h.areas["line/select/"+str(i)]=box
		var active=i==a.selected
		h.panel(box,Color("27332c") if active else h.INK,h.GOLD if active else h.EDGE)
		var who=a.CAPTAINS[i]
		if a.actors[line.start].health<=0 and line.phase!=a.WAITING: who+=" down"
		h.text_at("%d   %s"%[i+1,a.LINES[i]],1119,y+25,122,16,h.LIGHT,h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		h.text_at(who,1239,y+25,155,18,h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
		var status=["Waiting",a.ORDERS[line.intent],"Routed","Fallen","Surrendered"][line.phase]
		if line.phase==a.WAITING and a.arrival[0]>=0: status="Marching"
		var up=line.count if line.phase==a.WAITING else (line.alive if line.phase==a.FIGHTING else 0)
		h.text_at("%d/%d   ·   %s"%[up,line.count,status],1120,y+51,211,18,h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		h.text_at("%d%%"%line.morale,1340,y+51,55,17,TEAL)
		h.meter(1120,y+57,281,line.morale,TEAL)
	var line=a.lines[a.selected]
	var y=445
	if a.delegated:
		h.panel(Rect2(1108,y,306,74))
		h.text_at(a.doctrine()+" command",1110,y+29,302,18,h.LIGHT,h.DISPLAY)
		h.text_at("The general issues orders.",1110,y+55,302,20,h.FADED)
	elif line.phase==a.FIGHTING:
		for i in a.ORDERS.size():
			h.button("line/order/"+str(i),Rect2(1108+(i%2)*156,y+floori(i/2.0)*42,150,38),a.ORDERS[i],line.order==i,14)
		var wait=ceili(a.rally_at-a.elapsed)
		h.button("line/rally",Rect2(1264,y+168,150,38),"Rally  %ds"%wait if wait>0 else "Rally",false,14)
	if a.lines[3].phase==a.WAITING:
		if a.arrival[0]>=0:
			h.panel(Rect2(1108,662,306,47))
			h.text_at("Reserves in %d s"%maxi(0,ceili(a.arrival[0]-a.elapsed)),1110,693,302,21,TEAL)
		elif not a.delegated:
			h.button("line/call",Rect2(1108,662,306,47),"Call reserves   ·   +%d"%a.lines[3].count,true,16)
	h.roster_panel()
	var note=g.hint if g.hint_time>0 else "Ctrl + 1–4 select formations    •    Morale breaks at 0%    •    Hold Tab for companions"
	var hover=h.hit(g.cursor)
	if hover.begins_with("line/order/"): note=TIPS[int(hover.get_slice("/",2))]
	if hover=="line/rally": note="Give the selected formation +25 morale. The next rally takes 12 seconds."
	h.player_bar(note)
	if g.work.panel=="saves": h.save_panel()
	elif g.help:
		h.areas.clear()
		h.guide()
	elif r.skirmish.pending(): h.battle_choice()
	else: g.orders.draw(h)
