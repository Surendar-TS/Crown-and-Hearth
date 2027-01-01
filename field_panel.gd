extends RefCounted
const TEAL=Color("80c9be")
const TIPS=[
	"March in ranks towards the nearest enemy formation.",
	"Keep this position and fight enemies within reach.",
	"Escort the leader on the move.",
	"Rush the enemy and break ranks for close combat.",
	"Swing around the enemy before closing in.",
	"Close ranks, hold ground and raise shields against attacks.",
	"Screen your archers from the nearest enemy formation.",
	"Regroup behind the front line.",
	"Let the formation’s own officer choose tactics."]

func briefing(h):
	var g=h.game
	var a=g.field
	h.draw_rect(Rect2(0,0,1440,900),Color("070c0bc0"))
	h.panel(Rect2(235,112,970,676),h.INK,h.GOLD)
	h.button("close",Rect2(1140,135,40,36),"X",false,17)
	h.button("line/independent",Rect2(302,137,263,53),"Briar Meadow",not a.summons_open and not a.siege_open,20)
	h.button("line/summons",Rect2(577,137,263,53),"Feudal service",a.summons_open,20)
	h.button("line/sieges",Rect2(852,137,263,53),"Sieges",a.siege_open,20)
	if a.siege_open:
		sieges(h)
		return
	if a.summons_open:
		summons(h)
		return
	h.text_at("Break the red host before the two-minute horn. At the horn the larger standing force wins.",255,232,930,22,h.IVORY)
	h.line(Vector2(291,263),Vector2(1149,263))
	h.text_at("Strength per side",285,312,870,21,h.GOLD,h.DISPLAY)
	for i in 4:
		var n=a.SIZES[i]
		h.button("line/size/"+str(i),Rect2(302+i*211,335,202,55),"%d vs %d"%[n,n],a.size_side==n,19)
	var paid=g.military.ready(g.market.day()).size()
	h.text_at("%d companions and you     •     %d paid soldiers     •     %d local troops"%[g.members.size()-1,paid,a.size_side-paid-g.members.size()],260,432,920,23,TEAL)
	h.text_at("Local captains command two infantry wings, archers and a reserve. Your own people keep their gear.",260,472,920,20,h.FADED)
	h.line(Vector2(291,500),Vector2(1149,500))
	if not a.general:
		h.text_at("You command the host. A companion or paid veteran can take command if you recruit one.",260,569,920,22,h.FADED)
		h.button("line/lead",Rect2(516,660,408,64),"Lead the host",true,21)
		return
	h.text_at("General",295,559,155,21,h.GOLD,h.DISPLAY)
	h.button("line/general",Rect2(459,521,247,56),a.officer()+"   ›",true,20)
	var plans={"Defensive":"Brace the line before advancing","Escort":"Keep one wing with the archers","Aggressive":"Flank early and charge"}
	h.text_at(plans[a.doctrine()],720,559,421,22,h.IVORY)
	h.text_at("You fight in person either way. Hand over command or take it back during battle.",260,626,920,22,h.FADED)
	h.button("line/lead",Rect2(302,660,408,64),"Lead the host",true,21)
	h.button("line/delegate",Rect2(730,660,407,64),"Delegate to "+a.officer(),false,20)
	h.text_at("Injuries and experience return to camp. Local troops stand down after the battle.",260,763,920,19,h.GOLD)

func sieges(h):
	var g=h.game
	var cost=g.field.provisions
	var stocked=cost==2
	var rules=g.field.Siege
	h.muster.banner(h,Vector2(480,235),0)
	h.muster.banner(h,Vector2(960,235),1)
	h.text_at("Thornwatch Gate",260,246,920,32,h.LIGHT,h.DISPLAY)
	h.text_at("20 per side     •     60 seconds     •     Defending relief arrives at 20 seconds",260,285,920,22,TEAL)
	h.line(Vector2(291,308),Vector2(1149,308))
	h.text_at("Provisions",302,351,198,20,h.GOLD,h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	h.button("line/provisions/1",Rect2(498,323,194,46),"1 meal",not stocked,18)
	h.button("line/provisions/2",Rect2(704,323,194,46),"2 meals",stocked,18)
	h.text_at("%d in camp"%g.life.meals,906,353,208,22,h.IVORY if g.life.meals>=cost else h.RED)
	h.text_at("A second meal feeds a larger ram crew or the carpenters who brace the gate.",260,405,920,22,h.FADED)
	for i in 2:
		var x=302+428*i
		var col=TEAL if i else h.GOLD
		h.panel(Rect2(x,430,408,204),Color("192724"),col)
		h.text_at("Hold the keep" if i else "Break through",x,471,408,22,col,h.DISPLAY)
		var lines=["Escort the ram to the gate.","Outnumber defenders in the ring","for four uninterrupted seconds.","Torsten leads the enemy relief."]
		if i: lines=["Guard the standard inside the wall.","Match the attackers in the ring","to reset their capture time.","Harland commands your relief."]
		for j in lines.size(): h.text_at(lines[j],x,510+j*32,408,21,h.IVORY)
	if g.life.meals>=cost:
		h.button("line/assault",Rect2(302,650,408,60),"Assault   ·   %d per hit"%rules.RAM_DAMAGE[cost-1],true,19)
		h.button("line/defend",Rect2(730,650,408,60),"Defend   ·   %d gate HP"%rules.GATE_HP[cost-1],true,19)
	else:
		h.text_at("Cook more meals in camp or reduce provisions.",260,689,920,24,h.RED)
	h.text_at("Provisions are spent on departure. This battle leaves any pending summons in place.",260,754,920,20,h.GOLD)

func siege_status(h):
	var a=h.game.field
	var s=a.siege
	var col=TEAL if s.defending else h.RED
	h.panel(Rect2(338,26,219,76),h.INK,h.GOLD)
	var stalled=s.gate and not s.escorted(a)
	h.text_at("Ram halted" if stalled else s.objective(),338,52,219,16,h.RED if stalled else h.LIGHT,h.DISPLAY)
	var label="Gate   %d / %d"%[s.gate,s.strength()] if s.gate else "Capture   %.1f / 4 s"%s.held
	h.text_at(label,338,80,219,20,h.IVORY)
	h.meter(350,89,195,100.0*s.gate/s.strength() if s.gate else 100*s.held/s.HOLD,h.GOLD)
	h.panel(Rect2(883,26,211,76),h.INK,col)
	h.text_at(s.captain()+"’s relief",883,54,211,16,col,h.DISPLAY)
	var relief=a.lines[s.relief()]
	var state="In %d s"%maxi(0,ceili(s.RELIEF-a.elapsed))
	if relief.phase!=a.WAITING:
		state="%d still fighting"%relief.alive if relief.phase==a.FIGHTING else "Stood down"
	h.text_at(state,883,84,211,20,h.IVORY)

func summons(h):
	var g=h.game
	var f=g.fealty
	var n=g.field.size_side
	var cost=f.MEALS[n]
	var ready=f.muster!=0
	h.muster.banner(h,Vector2(436,234),1)
	h.muster.banner(h,Vector2(1004,234),1)
	h.text_at("Lord Harland’s summons",260,245,920,32,h.LIGHT,h.DISPLAY)
	h.text_at("%s     •     %d answered     •     %d victories     •     %d refused     •     Favour %d/5"%[
		"Sworn vassal" if f.sworn else "Free company",f.answered,f.victories,f.refused,f.favour],260,283,920,21,TEAL)
	h.line(Vector2(291,305),Vector2(1149,305))
	h.text_at(f.summons()+"   ·   Briar Meadow",260,349,920,23,h.GOLD,h.DISPLAY)
	h.text_at("“"+f.orders()+"”",260,387,920,24,h.IVORY)
	h.text_at("You keep your companions and paid units. Harland leads the host and calls the reserves.",260,421,920,21,h.FADED)
	if not f.sworn:
		h.text_at("Swear an oath to bring a levy when called. You can wait, refuse or leave service.",260,489,920,23,h.IVORY)
		h.text_at("Calls alternate between attack and defence. On defence Harland lends you his archers.",260,526,920,21,h.FADED)
		h.text_at("Choose 4 to 72 levies. They cost 1 to 10 meals when you answer and go home after battle.",260,565,920,21,h.FADED)
		h.button("line/swear",Rect2(490,625,460,62),"Swear to Lord Harland",true,21)
	else:
		if ready:
			h.panel(Rect2(302,449,835,54),Color("253630"),TEAL)
			h.text_at("%d levies mustered    •    %d in your party    •    %d paid soldiers ready"%[
				f.MUSTERS[n],g.members.size(),g.military.ready(g.market.day()).size()],302,484,835,22,TEAL)
		else:
			for size_id in 4:
				var strength=g.field.SIZES[size_id]
				h.button("line/size/"+str(size_id),Rect2(302+211*size_id,449,202,54),"%d levies"%f.MUSTERS[strength],n==strength,18)
		var enough=g.life.meals>=cost
		var price="%d meal"%cost if cost==1 else "%d meals"%cost
		h.text_at("%d per side   •   Answering costs %s   •   %d in camp"%[n,price,g.life.meals],260,541,920,22,h.IVORY if enough else h.RED)
		if not ready:
			h.button("line/muster",Rect2(302,570,835,54),"Muster the west levy",true,19)
		else:
			h.button("line/disband",Rect2(302,570,266,54),"Stand down",false,17)
			if enough:
				h.button("line/answer",Rect2(583,570,554,54),"Answer summons   ·   "+price,true,19)
			else: h.text_at("Cook more meals or muster a smaller levy.",583,605,554,22,h.RED)
		h.button("line/refuse",Rect2(302,646,407,44),"Refuse call   ·   −1 favour",false,16)
		h.button("line/release",Rect2(730,646,407,44),"Leave service",false,16)
	h.text_at("Victory earns 1 favour. Retreat or refusal costs 1. At 2 favour the levy gains 10 morale at muster.",260,750,920,20,h.GOLD)

# Keep badges clear of the central controls, the company and other badges.
# Try above a rank first, then either flank or below its boots.
func badges(h,occupied):
	var g=h.game
	var a=g.field
	occupied.append(Rect2(330,0,770,106) if a.siege else Rect2(562,0,316,85))
	var scale_px=900.0/g.distance
	var front=[]
	for i in g.raid.first_guest:
		var p=g.project(a.actors[i].point,205)
		occupied.append(Rect2(p.x-40,p.y-23,80,205*scale_px+32))
	for i in 8:
		var line=a.lines[i]
		if line.phase!=a.FIGHTING: continue
		var box=Rect2(g.project(line.center,90),Vector2.ZERO)
		for j in range(line.start,line.start+line.count):
			if a.actors[j].health>0: box=box.expand(g.project(a.actors[j].point,90))
		box=box.grow_individual(40*scale_px,100*scale_px,40*scale_px,94*scale_px)
		front.append([i,box])
		occupied.append(box)
	for item in front:
		var i=item[0]
		var box=item[1]
		var line=a.lines[i]
		var center=box.get_center()
		var sign_x=signf(center.x-720) if center.x!=720 else 1.0
		var flank=Vector2(sign_x*(box.size.x/2+44),0)
		var top=Vector2(0,box.size.y/2+23)
		for p in [center-top,center+flank,center+top,center-flank,center-top*1.5]:
			var badge=Rect2(p.x-36,p.y-14,72,28)
			if not Rect2(330,6,770,680).encloses(badge): continue
			if occupied.any(func(other): return badge.intersects(other)): continue
			var col=h.RED if i>=4 else (h.LIGHT if i==a.selected else TEAL)
			var marked=g.fealty.serving and a.commands(i)
			h.panel(badge,h.INK,col)
			if marked: h.jewel(p-Vector2(25,0),5,h.GOLD)
			h.text_at("%d  ·  %d"%[i%4+1,line.alive],p.x-36+(6 if marked else 0),p.y+5,72,16,col)
			h.draw_rect(Rect2(p.x-36,p.y+11,72*line.morale/100.0,3),col)
			occupied.append(badge.grow(4))
			break

func draw(h):
	var g=h.game
	var a=g.field
	var r=g.raid
	if a.siege:
		h.circle_world(a.siege.standard(),a.siege.RADIUS,h.GOLD,2.5)
	badges(h,h.battlefield())
	if a.siege: siege_status(h)
	h.panel(Rect2(26,26,298,88),h.INK,h.GOLD)
	h.text_at(a.siege.title() if a.siege else "Briar Meadow",26,62,298,17 if a.siege else 22,h.LIGHT,h.DISPLAY)
	h.text_at("Allies   %d"%a.tally[0],30,96,139,21,TEAL)
	h.text_at("Enemy   %d"%a.tally[1],175,96,139,21,h.RED)
	h.button("help",Rect2(26,123,144,38),"Help  [H]",false,15)
	h.button("saves",Rect2(180,123,144,38),"Saves  [K]",false,15)
	h.button("retreat",Rect2(26,170,144,38),"Retreat",false,15)
	h.button("raid",Rect2(180,170,144,38),"Focus  [V]",false,15)
	if g.military.actors: h.muster.battle(h)
	h.panel(Rect2(571,26,298,51))
	h.button("pause",Rect2(578,32,137,39),"Play  [P]" if g.paused else "Pause  [P]",g.paused,16)
	h.text_at("%d s   ·   %s×"%[ceili((a.siege.LIMIT if a.siege else a.LIMIT)-a.elapsed),str(g.SPEEDS[g.rate])],719,60,145,20,h.GOLD)
	h.panel(Rect2(1108,26,306,105))
	if g.fealty.serving:
		h.text_at(g.fealty.summons()+"   ·   Harland",1110,61,302,19,h.LIGHT,h.DISPLAY)
		h.text_at("You lead the levy"+(" and bows" if a.commands(2) else ""),1110,102,302,21,TEAL)
	else:
		h.text_at("Command   ·   "+(a.officer() if a.delegated else g.TITLES[0]),1110,56,302,18,h.LIGHT,h.DISPLAY)
		if a.general: h.button("line/handover",Rect2(1119,72,284,44),"Resume command" if a.delegated else "Delegate to "+a.officer(),a.delegated,16)
	for i in 4:
		var line=a.lines[i]
		var y=140+i*74
		var box=Rect2(1108,y,306,69)
		h.areas["line/select/"+str(i)]=box
		var active=i==a.selected
		h.panel(box,Color("215954") if active else h.INK,h.GOLD if active else h.EDGE)
		var who=a.siege.captain() if a.siege and i==a.siege.relief() else a.CAPTAINS[i]
		if a.actors[line.start].health<=0 and line.phase!=a.WAITING: who+=" down"
		if g.fealty.serving: who=("You" if a.commands(i) else "Lord")+" · "+who
		if g.fealty.serving and a.commands(i): h.jewel(Vector2(1236,y+19),5,h.GOLD)
		h.text_at("%d   %s"%[i+1,a.line_name(i)],1119,y+25,122,16,h.LIGHT,h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		h.text_at(who,1239,y+25,155,18,h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
		var status=["Waiting",a.ORDERS[line.intent],"Routed","Fallen","Surrendered"][line.phase]
		if line.phase==a.WAITING and a.arrival[0]>=0: status="Marching"
		var up=line.count if line.phase==a.WAITING else (line.alive if line.phase==a.FIGHTING else 0)
		h.text_at("%d/%d   ·   %s"%[up,line.count,status],1120,y+51,211,18,h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		h.text_at("%d%%"%line.morale,1340,y+51,55,17,TEAL)
		h.meter(1120,y+57,281,line.morale,TEAL)
	var line=a.lines[a.selected]
	var y=445
	if a.siege and a.selected==a.siege.relief():
		h.panel(Rect2(1108,y,306,74))
		h.text_at("Harland’s command",1110,y+29,302,17,h.LIGHT,h.DISPLAY)
		h.text_at("Relief guards the standard.",1110,y+55,302,20,h.FADED)
	elif g.fealty.serving and not a.commands(a.selected):
		h.panel(Rect2(1108,y,306,74))
		h.text_at("Harland’s command",1110,y+29,302,17,h.LIGHT,h.DISPLAY)
		h.text_at("Select 1 or 3 to give orders." if a.commands(2) else "Select 1 to lead the levy.",1110,y+55,302,20,h.FADED)
	elif a.delegated:
		h.panel(Rect2(1108,y,306,74))
		h.text_at("Siege command" if a.siege else a.doctrine()+" command",1110,y+29,302,18,h.LIGHT,h.DISPLAY)
		h.text_at("The general issues orders.",1110,y+55,302,20,h.FADED)
	elif line.phase==a.FIGHTING:
		for i in a.ORDERS.size():
			h.button("line/order/"+str(i),Rect2(1108+(i%2)*156,y+floori(i/2.0)*42,150,38),a.ORDERS[i],line.order==i,14)
		var wait=ceili(a.rally_at-a.elapsed)
		h.button("line/rally",Rect2(1264,y+168,150,38),"Rally  %ds"%wait if wait>0 else "Rally",false,14)
	if a.lines[3].phase==a.WAITING and not (a.siege and a.siege.defending):
		if a.arrival[0]>=0:
			h.panel(Rect2(1108,662,306,47))
			h.text_at("Reserves in %d s"%maxi(0,ceili(a.arrival[0]-a.elapsed)),1110,693,302,21,TEAL)
		elif a.commands(3):
			h.button("line/call",Rect2(1108,662,306,47),"Call reserves   ·   +%d"%a.lines[3].count,true,16)
	var note=g.hint if g.hint_time>0 else "Ctrl + 1–4 select formations    •    Morale breaks at 0%    •    Hold Tab for companions"
	if a.siege and g.hint_time<=0:
		note="Outnumber defenders inside the gold ring for four seconds to capture the standard."
		if a.siege.defending: note="Match the attackers in the ring to reset their capture time. Hold until the horn."
		if a.siege.gate:
			note="Prepare for the breach. Defend the gold ring until the horn." if a.siege.defending else "Keep a fighter within 4.3 m of the ram. It strikes every two seconds at the gate."
	var hover=h.hit(g.cursor)
	if hover.begins_with("line/order/"): note=TIPS[int(hover.get_slice("/",2))]
	if a.siege and hover in ["line/order/0","line/order/8"]: note="Move in formation to the gate, then fight for the standard."
	if hover=="line/rally": note="Give the selected formation +25 morale. The next rally takes 12 seconds."
	h.player_bar(note)
	if g.work.panel=="saves": h.save_panel()
	elif g.help:
		h.areas.clear()
		h.guide()
	elif r.skirmish.pending(): h.battle_choice()
	else: g.orders.draw(h)
