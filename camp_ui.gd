extends RefCounted
## One set of destinations for the world view and its management screens.
## Menus own their clicks and suspend the clock without altering manual pause.
const TABS=["Camp","Company","Trade","Travel","Warfare"]
const ENTRIES=[
	[["build","Build & improve","B","Place buildings or open Camp works"],
	["jobs","Duties & rest","J","Assign work, cook and recover"],
	["production","Production","Y","Run farms and workshops"],
	["almanac","Almanac","O","Plan around the seasons"]],
	[["chronicle","Life & land","F6","Household, deeds and the road to rule"],
	["records","Records & stories","P","Skills, training and personal choices"],
	["packs","Packs & tools","I","Check loads and deliveries"],
	["gear","Armoury","L","Craft and equip weapons and armour"],
	["editor","Character","C","Change your appearance"]],
	[["market","Briarwood market","M","Buy, sell and recruit companions"],
	["contracts","Merchant orders","","Fulfil contracts with camp goods"],
	["market/3","Workshop trade","","Trade produce and refined materials"]],
	[["trail","North Road","N","Safe passage, scouting and escorts"],
	["village","Northgate","U","Visit the inn, market or Mill Lane"],
	["village/6","River crossing","","Carry goods to Alderwick via Northgate"]],
	[["raid","Briarwood Pass","V","Defend the camp or fight a duel"],
	["military","Military company","F2","Recruit, equip and pay soldiers"],
	["service","Mercenary service","F3","Take a commission from Harland"],
	["field","Battles & sieges","F4","Lead a host or answer a summons"]],
	[["saves","Save & load","K","Manage your three settlement slots"],
	["help","How to play","H","Controls and guidance by activity"]]]
const LIVE=["","build","packs","jobs","production"]
const NIGHT=Color("142328")
const MID=Color("253a3c")
const TEAL=Color("215954")
const PAPER=Color("f3e6c7")
const BRASS=Color("cfaa6b")
const RULE=Color("54615a")
const MUTE=Color("b4c4b8")
const NAME=Color("ffefd1")
const DARK=Color("233732")
const LEFT=HORIZONTAL_ALIGNMENT_LEFT
const RIGHT=HORIZONTAL_ALIGNMENT_RIGHT
var h
var g
var opened=-1
var folded=false
var guided=false
var return_item=-1
var help_page=0
var duty=-1
var tip=""
var guidance={}

func bind(hud):
	h=hud
	g=h.game

func rect(x,y,w,d,c):
	h.draw_rect(Rect2(x,y,w,d),c)

func label(t,x,y,w,sz=19,c=NAME,title=false,align=LEFT):
	h.text_at(t,x,y,w,sz,c,h.DISPLAY if title else h.TEXT,align)

func stroke(x,y,u,v,c,w=1.0):
	h.line(Vector2(x,y),Vector2(u,v),c,w)

func box(r,c=NIGHT,border=BRASS):
	h.draw_rect(Rect2(r.position+Vector2(0,4),r.size).grow(2),Color("030b1050"))
	h.draw_rect(r,c)
	h.draw_rect(r,border,false,1)
	for corner in [r.position,r.end,Vector2(r.end.x,r.position.y),Vector2(r.position.x,r.end.y)]:
		h.jewel(corner,3,border)

func hot(id,r,description=""):
	h.areas[id]=r
	if r.has_point(g.cursor):
		if description: tip=description
		return true
	return false

func path(coords,c,w=2.0):
	var points=PackedVector2Array()
	for n in range(0,coords.size(),2): points.append(Vector2(coords[n],coords[n+1]))
	h.draw_polyline(points,c,w,true)

func poly(coords,c):
	var points=PackedVector2Array()
	for n in range(0,coords.size(),2): points.append(Vector2(coords[n],coords[n+1]))
	h.draw_colored_polygon(points,c)

# Small heraldic marks, all drawn in a 28 px square.
func emblem(i,x,y,c):
	h.draw_set_transform(Vector2(x-14,y-14))
	match i:
		0:
			path([1,15,14,4,27,15],c)
			path([5,14,5,24,23,24,23,14],c)
			path([11,24,11,16,17,16,17,24],c)
			path([20,9,20,5,23,5,23,12],c)
		1:
			for dx in [-8,8]:
				h.draw_arc(Vector2(14+dx,11),3,0,TAU,16,c,1.6,true)
				h.draw_arc(Vector2(14+dx,22),5,PI,TAU,16,c,1.6,true)
			h.draw_circle(Vector2(14,9),5,NIGHT)
			h.draw_arc(Vector2(14,9),4,0,TAU,18,c,2,true)
			path([7,25,7,21,10,17,18,17,21,21,21,25,7,25],c)
		2:
			path([4,23,24,23,24,12,4,12,4,23],c)
			path([2,12,6,5,22,5,26,12,2,12],c)
			for j in 3: h.draw_arc(Vector2(6+8*j,12),4,0,PI,10,c,1.6,true)
			stroke(10,6,10,12,c,1.5)
			stroke(18,6,18,12,c,1.5)
		3:
			h.draw_arc(Vector2(14,14),10,0,TAU,32,c,1.5,true)
			poly([21,4,17,16,7,24,11,12],c)
			poly([10,20,13,14,16,16],NIGHT)
			for j in 4: h.jewel(Vector2(14,14)+Vector2.RIGHT.rotated(j*PI/2)*12,2,c)
		4:
			for d in [1,-1]:
				path([14-10*d,24,14-4*d,18,14+8*d,4,14+11*d,3,14+10*d,7,14-4*d,19],c,1.7)
				stroke(14-9*d,15,14-2*d,22,c,2)
				h.jewel(Vector2(14-10*d,24),2,c)
		5:
			for j in 3: stroke(4,7+7*j,24,7+7*j,c,2)
		6:
			for j in 3:
				path([3,6+j*6,14,11+j*6,25,6+j*6],c,2)
	h.draw_set_transform(Vector2.ZERO)

func crest():
	poly([21,0,79,0,79,60,50,78,21,60],Color("0c1a20"))
	poly([24,0,76,0,76,58,50,74,24,58],Color("22635c"))
	poly([50,0,76,0,76,58,50,74],Color("194a48"))
	path([27,0,27,56,50,70,73,56,73,0],BRASS,1.4)
	poly([37,15,45,20,50,11,55,20,63,15,59,25,41,25],h.LIGHT)
	stroke(41,28,59,28,BRASS,2)
	for j in 3:
		var y=31+j*7
		poly([50,y,40-j*3,y+10,50,y+7,60+j*3,y+10],h.LIGHT)
	stroke(50,44,50,59,h.LIGHT,2)
	h.jewel(Vector2(50,60),2,BRASS)

func active_tab():
	for i in ENTRIES.size():
		for row in ENTRIES[i]:
			if row[0]==g.work.panel: return i
	return -1

func north():
	return g.village.local and g.focus.y< -5600

func top():
	rect(0,0,1440,68,Color("060e1255"))
	rect(0,0,1440,64,NIGHT)
	rect(0,63,1440,1,BRASS)
	crest()
	hot("camp",Rect2(20,0,60,71),"View the camp")
	var place="Northgate" if north() else ("North Road" if g.focus.y< -1550 else "Briarwood Pass")
	label(place,92,28,205,20,NAME,true)
	label("%s   ·   Day %d"%[g.seasons.NAMES[g.seasons.season],g.market.day()+1],93,50,190,17,MUTE)
	if hot("almanac",Rect2(85,5,204,53),"Seasons and harvests   [O]"):
		rect(92,56,130,1,BRASS)
	var current=opened if opened!=-1 else active_tab()
	for i in 5:
		var x=296+139*i
		var r=Rect2(x,0,139,63)
		var over=hot("nav/"+str(i),r)
		if current==i or over:
			h.draw_rect(r,TEAL if current==i else MID)
			rect(x,60,139,3,h.LIGHT)
		stroke(x,18,x,46,RULE)
		emblem(i,x+26,31,h.LIGHT if over else BRASS)
		label(TABS[i],x+48,38,90,20,NAME)
		if i==1 and (ready_stories() or unspent()): h.jewel(Vector2(x+128,19),4,h.LIGHT)
		if i==2 and g.market.orders.has(1): h.jewel(Vector2(x+115,19),4,h.LIGHT)
	stroke(991,16,991,48,RULE)
	var hour=g.life.hour()
	var sun=Vector2(1019,31)
	if hour<6 or hour>=19:
		h.draw_circle(sun,10,h.REST_COLOR)
		h.draw_circle(sun+Vector2(5,-3),9,NIGHT)
	else:
		h.draw_circle(sun,7,h.LIGHT)
		for i in 8:
			var ray=Vector2.RIGHT.rotated(i*PI/4)
			h.line(sun+ray*9,sun+ray*12,BRASS,1.7)
	label(g.life.stamp().right(5),1041,39,62,22)
	if g.work.panel in LIVE and not g.help and opened<0 and duty<0:
		var pause=Rect2(1110,12,42,39)
		h.draw_rect(pause,BRASS if g.paused else MID)
		if hot("pause",pause,"Resume   [Space]" if g.paused else "Pause   [Space]"): h.draw_rect(pause,NAME,false,1)
		if g.paused: poly([1125,22,1125,41,1140,31],NIGHT)
		else:
			for x in [1125,1134]: rect(x,24,4,15,NAME)
		for i in 4:
			var x=1158+44*i
			var r=Rect2(x,12,41,39)
			var over=hot("speed/"+str(i),r,"Set game speed")
			if i==g.rate or over: h.draw_rect(r,TEAL if i==g.rate else MID)
			label(["½","1×","2×","8×"][i],x,39,41,19,h.LIGHT if i==g.rate else NAME,false,HORIZONTAL_ALIGNMENT_CENTER)
	else:
		label("Time paused",1113,38,130,19,BRASS)
		if opened<0 and duty<0:
			h.button("home",Rect2(1245,12,95,38),"Return",false,16)
	stroke(1353,16,1353,48,RULE)
	if hot("nav/5",Rect2(1355,1,83,61),"Save, load and controls") or opened==5:
		rect(1366,9,56,45,TEAL)
	emblem(5,1394,31,h.LIGHT)
	h.areas["header-bg"]=Rect2(0,0,1440,64)

func ready_stories():
	var ready=[]
	for i in g.career.records.size():
		if g.career.records[i].story==g.career.Stories.READY: ready.append(i)
	return ready

func unspent():
	var n=0
	for row in g.career.records: n+=g.career.points(row)
	return n

func description(row):
	match row[0]:
		"records": return "%d skill points to spend"%unspent() if unspent() else row[3]
		"market":
			if not g.market.is_open(): return "Closed until morning"
			return "%d silver   ·   Open until %02d:00"%[g.market.silver,g.market.closing()]
		"contracts": return "%d active   ·   %d delivered"%[g.market.orders.count(1),g.market.orders.count(2)]
		"jobs": return "%s   ·   %s for %d people"%[h.pantry_labels()[1],h.pantry_labels()[2],g.members.size()]
		"village": return g.village.rank_title() if g.village.local else "View the village and plan a visit"
		"military": return "%d of %d soldiers paid today"%[g.military.ready(g.market.day()).size(),g.military.soldiers.size()] if g.military.soldiers else row[3]
		"field","service","raid":
			if not g.service.available(): return "Return to the pass after escort duty"
	return row[3]

func dropdown():
	# Keep only navigation and the open list clickable.
	var menu_hits={}
	for key in h.areas:
		if key.begins_with("nav/"): menu_hits[key]=h.areas[key]
	h.areas=menu_hits
	tip=""
	rect(0,65,1440,835,Color("0715195e"))
	var rows
	var x
	var y=66
	if opened==6:
		rows=[["gait","Walk" if g.run else "Run","R","Change the selected party’s pace"]]
		for i in 3: rows.append(["form/"+str(i),g.FORMS[i],"G","Current formation" if g.form==i else "Use on the next move"])
		x=25
		y=777-rows.size()*66
	else:
		rows=ENTRIES[opened].duplicate()
		if opened==5 and guided: rows.append(["end_tour","End walkthrough","","Keep your camp and continue in free play"])
		if opened==5: rows.append(["title","Main menu","","Resume, load or start a new game"])
		if opened==1 and ready_stories():
			var who=ready_stories()[0]
			rows.push_front(["stories/"+str(who),g.TITLES[who]+"’s story","","Choose a response in Records"])
		x=1056 if opened==5 else 296+139*opened
	box(Rect2(x,y,358,rows.size()*66+12))
	for i in rows.size():
		var row=rows[i]
		var top_y=y+6+66*i
		var over=hot(row[0],Rect2(x+6,top_y,346,65))
		if over or row[0]==g.work.panel:
			rect(x+6,top_y,346,65,TEAL if over else MID)
			rect(x+6,top_y,3,65,BRASS)
		if i: stroke(x+20,top_y,x+334,top_y,RULE)
		label(row[1],x+22,top_y+26,274,21,h.LIGHT)
		label(description(row),x+22,top_y+50,319,17,MUTE)
		if row[2]:
			label(row[2],x+295,top_y+25,41,15,BRASS,true,RIGHT)
		else: label("›",x+306,top_y+27,28,23,BRASS,false,RIGHT)

func dismiss():
	opened=-1
	duty=-1
	g.dragging=false
	g.rotating=false
	h.areas.clear()
	h.queue_redraw()

func go(id,shift=false):
	dismiss()
	if id=="" or id=="header-bg": return
	g.help=false
	if id=="end_tour":
		guided=false
		return
	if id=="home" and return_item>=0 and g.work.panel=="market":
		resume_gear()
		return
	return_item=-1
	if id in ["home","camp","stock"]:
		g.work.panel=""
		if id!="home":
			g.trail.follow=false
			g.action(id)
		return
	if id=="title":
		var ui=g.get_parent().ui
		ui.title.open(ui)
		return
	if id=="improve":
		g.action("build")
		g.action("catalogue/2")
		return
	if id=="contracts":
		g.work.panel=""
		g.action("market")
		g.market.tab=1
		return
	if id in ["village/6","market/3","editor","help","almanac","service","raid","field"] or id.begins_with("stories/"):
		g.work.panel=""
	g.action(id,shift)

func resume_gear():
	var who=g.gear.who
	g.action("gear")
	g.action("inspect/"+str(who))
	h.gear_item=return_item
	return_item=-1

func input(e):
	if g.village.river.away:
		# Keep the ledger and title available on the far bank. Esc returns
		# to the quay without skipping the journey back to Northgate.
		if e is InputEventKey and e.pressed:
			if e.keycode in [KEY_ESCAPE,KEY_U,KEY_K]:
				g.action("saves" if e.keycode==KEY_K and g.work.panel!="saves" else "close")
			return true
		if e is InputEventMouseMotion:
			g.cursor=e.position
			h.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if h.hit(g.cursor) else Control.CURSOR_ARROW
		if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
			var hit=h.hit(e.position)
			h.areas.clear()
			if hit=="title": go("title")
			elif hit: g.action(hit)
		return true
	if e is InputEventKey and e.pressed:
		if e.keycode==KEY_F6:
			go("chronicle")
			return true
		if return_item>=0 and g.work.panel=="market" and e.keycode in [KEY_M,KEY_ESCAPE] and opened<0:
			resume_gear()
			return true
		if opened>=0 or duty>=0:
			dismiss()
			if e.keycode==KEY_ESCAPE: return true
		return false
	if e is InputEventMouseMotion:
		g.cursor=e.position
		var target=h.hit(g.cursor)
		if opened>=0 or duty>=0 or g.work.panel not in LIVE:
			h.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if target and not target.ends_with("-bg") else Control.CURSOR_ARROW
		if opened>=0 or duty>=0: return true
	if not e is InputEventMouseButton: return false
	var modal=opened>=0 or duty>=0
	if not e.pressed: return modal
	g.cursor=e.position
	var id=h.hit(g.cursor)
	if e.button_index!=MOUSE_BUTTON_LEFT:
		if modal: dismiss()
		return modal or g.cursor.y<=64 or g.work.panel!=""
	if id.begins_with("nav/"):
		var n=int(id.get_slice("/",1))
		var close=n==opened
		dismiss()
		if not close: opened=n
		return true
	if opened>=0:
		go(id,e.shift_pressed)
		return true
	if duty>=0:
		dismiss()
		if id.begins_with("role/"): g.action(id,e.shift_pressed)
		return true
	if id=="market" and g.work.panel=="gear":
		return_item=h.gear_item
		g.action("market")
		return true
	if id=="close" and return_item>=0 and g.work.panel=="market":
		resume_gear()
		return true
	if id.begins_with("choose/"):
		duty=int(id.get_slice("/",1))
		return true
	if id.begins_with("guide/"):
		help_page=int(id.get_slice("/",1))
		return true
	if id.begins_with("profile/"):
		g.action("unit/"+id.get_slice("/",1),e.shift_pressed,e.double_click)
		return true
	if id=="camp_return":
		go("home")
		return true
	if id=="camp":
		go(id)
		return true
	if id=="plan":
		folded=not folded
		return true
	if id.begins_with("supply/"):
		go(["stock","stock","jobs","jobs","jobs","market"][int(id.get_slice("/",1))])
		return true
	if id=="suggest":
		follow_plan()
		return true
	if id in ["home","almanac","header-bg"] and g.cursor.y<=64:
		go(id)
		return true
	if id=="" and g.work.panel!="" and g.work.panel in LIVE:
		return true
	if id=="production" and g.work.panel=="jobs":
		go(id)
		return true
	return false

func supplies():
	var values=[g.work.stock[0],g.work.stock[1],g.life.food,g.life.meals,g.life.capacity(),g.market.silver]
	var tips=["Timber   ·   View stockpile","Stone   ·   View stockpile","Berries   ·   Cook at the fire","Meals   ·   Manage food","Beds   ·   Manage rest","Silver   ·   Visit the market"]
	var box_r=Rect2(928,80,488,46)
	box(box_r,NIGHT,RULE)
	for i in 6:
		var x=933+i*80
		if i in [2,5]: stroke(x,89,x,117,RULE)
		if hot("supply/"+str(i),Rect2(x+1,83,78,40),tips[i]): rect(x+2,84,76,38,MID)
		if i==5: h.coin(Vector2(x+21,103),10)
		else: h.icon([0,1,4,5,6][i],Vector2(x+21,103))
		label(str(values[i]),x+41,111,39,21)

func plan(title,detail,action,id,tag="Camp guide"):
	return {"title":title,"detail":detail,"action":action,"id":id,"tag":tag}

func assigned(mate,kind):
	if mate.current!=null and mate.current.kind==kind: return true
	return mate.jobs.any(func(job):return job!=null and job.kind==kind)

# A second click during a delivery should focus the workers without replacing their orders.
func supply_step(goal,k):
	for mate in g.members:
		if assigned(mate,k) or (mate.goods[k]>0 and assigned(mate,g.work.DROP)):
			goal.action="View workers"
			goal.id="watch/"+str(k)
			return goal
	if g.members.any(func(mate):return mate.goods[k]>0):
		goal.action="Check deliveries"
		goal.id="packs"
	else:
		goal.action=["Gather timber","Mine stone"][k]
		goal.id="gather/"+str(k)
	return goal

# This optional walkthrough reads the live campaign. It never gives the player resources.
func first_day():
	var m=g.market
	if g.raid.result:
		return plan("Back at camp","Your progress is yours to keep.","Continue in free play","end_tour","First day   ·   Complete")
	if not m.orders.has(2) and m.is_open():
		var order=m.contract(0)
		return plan("Earn your first silver","Accept "+order[0]+" for %d silver."%order[3],"See merchant orders","contracts","First day   ·   2 of 4")
	if g.gear.kits[0].armour<0 and (g.gear.rack[5] or g.gear.kits[0].bag[5]):
		return plan("Protect "+g.TITLES[0],"Equip the gambeson from the rack.","Open armoury","outfit","First day   ·   3 of 4")
	return plan("Defend the pass","Face the scouts or keep building.","Review the raid","scouts","First day   ·   4 of 4")

func next_step():
	var w=g.work
	var life=g.life
	var v=g.village
	var m=g.market
	if g.trail.escorting:
		var near=g.trail.close_to(g.trail.cart_point(),385)
		return plan("Guard the cart","Stay close to Edric." if near else "Edric is waiting for guards.","Follow cart" if near else "Regroup","escort","North Road")
	if v.lane.due:
		var deadline=v.lane.stamp(v.lane.due)
		if v.lane.present():
			return plan("Supper for Merrin","2 flour before "+deadline,"Check promise","supper","Mill Lane")
		return plan("Supper for Merrin","2 flour before "+deadline,"Open journal","trail","Mill Lane")
	if v.local:
		if v.lane.present() and v.lane.trading:
			return plan("Flour counter","%d flour at %d silver each"%[v.lane.shelf,v.lane.price],"Visit counter","counter","Mill Lane")
		for i in v.quests.size():
			if v.quests[i]==1:
				return plan(v.QUESTS[i],"Ready to report" if v.ready_for(i) else v.NEED[i],"Visit guildhall","village","Northgate")
		return plan("Explore Northgate","Local standing  ·  "+v.rank_title(),"Visit village","village","Travel")
	if g.members.any(func(mate):return mate.point.y< -1900):
		return plan("On the North Road","Check the route and supply caches.","Open journal","trail","Travel")
	if guided and g.raid.result and w.completed: return first_day()
	if g.members.any(func(mate):return mate.health<50):
		return plan("Tend the injured","A bed restores health and energy.","Assign rest","jobs","Company")
	if life.meals==0:
		if life.food>=2: return plan("Prepare meals","Two berries make three meals.","Open duties","jobs")
		return plan("Gather berries","Find food near the watchfire.","Forage","gather/4")
	for i in m.orders.size():
		if m.orders[i]!=1: continue
		var order=m.contract(i)
		var have=m.available(order[1])
		var result=plan(order[0],"%s   %d / %d   ·   %d silver"%[m.label(order[1]),have,order[2],order[3]],"Review order","contracts","Trade order")
		if guided: result.tag="First day   ·   2 of 4"
		if have<order[2]:
			if order[1]<2:
				return supply_step(result,order[1])
			elif order[1]==2:
				result.id="jobs"
				result.action="Prepare meals"
			elif order[1]>=m.PRODUCE:
				result.id="improve" if order[1]>=m.REFINED else "production"
				result.action="Open works" if result.id=="improve" else "Open production"
				if result.id=="production": result.id="produce/"+str(order[1]-m.PRODUCE)
			else:
				result.id="gear"
				result.action="Open armoury"
		return result
	for site in w.sites:
		if not site.done:
			var underway=g.members.any(func(mate):return mate.current==site or mate.jobs.has(site))
			return plan(w.RECIPES[site.recipe].name,"%d%% complete"%floori(site.progress*100),"View site" if underway else "Resume building","site/"+str(w.sites.find(site)),"Construction")
	if g.founders==1 and not v.visited and not w.completed and g.trail.passage:
		return plan("A day in Northgate","Rent a stall or ask Alda for work.","Travel safely   ·   N","trail","Your first journey")
	if not w.completed:
		var goal=plan("Raise a storehouse","","Choose a site","blueprint/0")
		var cost=w.RECIPES[0].cost
		goal.cost=cost
		if guided: goal.tag="First day   ·   1 of 4"
		for k in 2:
			if w.stock[k]<cost[k]: return supply_step(goal,k)
		return goal
	if guided: return first_day()
	for i in g.production.orders.size():
		if not g.production.orders[i]: continue
		var job=g.production.JOBS[i]
		var state=h.production_panel
		var page=state.group_for(i)
		var detail="%d queued   ·   "%g.production.orders[i]
		var crew=g.members.any(func(mate):return mate.role==g.production.PRODUCER)
		if not g.production.tasks.any(func(task):return task.kind==g.production.FIRST+i):
			detail+="Build "+g.work.RECIPES[job.site].name.to_lower()
		elif not crew: detail+="Assign a producer"
		elif job.input>=0 and g.production.goods[job.input]<job.cost: detail+="Needs "+g.production.ITEMS[job.input].to_lower()
		else: detail+="Crew assigned"
		return plan(job.name,detail,"View production","queue/"+str(page),"Workshop")
	if life.capacity()<g.members.size():
		return plan("Make room to rest","%s for %d people"%[h.pantry_labels()[2],g.members.size()],"View cottages","housing")
	return plan("Camp established","Check the season’s growing conditions.","View almanac","almanac")

func follow_plan():
	var id=guidance.id
	var k=int(id.get_slice("/",1))
	var w=g.work
	if id.get_slice("/",0) in ["site","watch","gather"]: g.trail.follow=false
	match id.get_slice("/",0):
		"supper","counter":
			go("village/5")
			g.action("town/lane/3" if id=="supper" else "town/lane/2")
		"outfit":
			go("gear")
			g.action("inspect/0")
			h.gear_item=5
		"scouts":
			go("raid")
			g.action("group/"+str(g.raid.Skirmish.SCOUTS))
		"produce","queue":
			h.production_panel.page=k if id.begins_with("queue/") else [0,0,1,0,0,2][k]
			go("production")
		"site":
			if k>=w.sites.size(): return
			var site=w.sites[k]
			g.center_at(site.pos)
			if not site.done and not g.members.any(func(mate):return mate.current==site or mate.jobs.has(site)):
				w.command(site)
		"watch":
			for mate in g.members:
				if assigned(mate,k) or (mate.goods[k]>0 and assigned(mate,w.DROP)):
					g.center_at(mate.point)
					return
		"gather":
			if not g.selected:
				g.tell("Select a portrait to give an order.")
				return
			var pool=g.life.patches if k==4 else w.resources
			var start=g.centroid(g.selected)
			var closest=null
			for t in pool:
				if t.kind!=k or t.left<=0: continue
				if closest==null or start.distance_squared_to(t.pos)<start.distance_squared_to(closest.pos): closest=t
			if closest==null:
				g.tell("Depleted supplies will regrow. Try the market.")
				return
			g.center_at(closest.pos)
			w.command(closest)
		"housing":
			w.industry=false
			g.action("build")
		"blueprint":
			if not g.selected:
				g.tell("Select builders first")
				return
			g.action("clearing")
			g.action(id)
		_: go(id)

# Layered silhouettes along the edge of the field journal.
func landscape():
	var far=Color("697968")
	poly([197,101,223,84,234,88,274,65,316,83,340,69,340,117,197,117],Color("d2c6a6"))
	poly([186,115,235,90,268,97,318,72,340,84,340,117,186,117],Color("acb097"))
	for p in [Vector2(219,111),Vector2(244,114),Vector2(321,97),Vector2(331,108),Vector2(302,93)]:
		var x=p.x
		var y=p.y
		for i in 3:
			var width=5+i*2
			poly([x,y-35+i*8,x+width,y-20+i*8,x-width,y-20+i*8],far)
		stroke(x,y-10,x,y+1,far,2)
	poly([240,114,240,90,255,74,273,91,273,116],Color("a67b50"))
	poly([270,91,307,91,307,110,270,116],Color("795b3f"))
	poly([254,73,291,73,312,92,270,92],Color("75503c"))
	path([237,93,254,72,273,93,310,93],DARK,2)
	for x in [273,288,304]: stroke(x,94,x,113,DARK,2)
	rect(249,96,12,18,DARK)
	rect(253,84,4,6,DARK)
	poly([140,119,207,108,255,113,304,106,340,91,340,121,140,121],Color("576851"))

func journal():
	guidance=next_step()
	var q=guidance
	var goal=q.has("cost")
	var height=44 if folded else (199 if goal else 184)
	var bounds=Rect2(24,80,340,height)
	box(bounds,PAPER)
	h.draw_set_transform(bounds.position)
	rect(0,0,340,43,TEAL)
	rect(0,42,340,2,BRASS)
	h.jewel(Vector2(22,22),6,BRASS)
	h.jewel(Vector2(22,22),3,TEAL)
	label(q.tag,39,28,259,16,h.LIGHT,true)
	path([304,19 if folded else 25,311,25 if folded else 19,318,19 if folded else 25],NAME)
	if not folded:
		if goal: landscape()
		label(q.title,18,78,306,19 if goal else 21,DARK,true)
		if not goal: label(q.detail,18,109,306,19,DARK)
		else:
			for i in 2:
				var x=20+i*154
				var value=g.work.stock[i]
				var target=q.cost[i]
				label(["Timber","Stone"][i],x,137,86,18,DARK)
				label("%d / %d"%[value,target],x+70,137,68,18,DARK,false,RIGHT)
				rect(x,141,139,4,Color("c9ba97"))
				rect(x,141,139*minf(1.0,float(value)/target),4,TEAL)
		var btn=Rect2(40,bounds.end.y-46,308,36)
		var over=hot("suggest",btn,"Give this order to the selected party" if q.id.begins_with("gather/") else "")
		rect(16,height-46,308,36,Color("327568") if over else TEAL)
		label(q.action,30,height-22,260,19,NAME)
		label("›",298,height-21,16,24,h.LIGHT)
	h.draw_set_transform(Vector2.ZERO)
	hot("plan",Rect2(bounds.position,Vector2(340,44)),"Show guidance" if folded else "Collapse guidance")
	h.areas["plan-bg"]=bounds

func party():
	var base=Rect2(24,789,1181,90)
	box(base,NIGHT,RULE)
	var count=g.selected.size()
	label("%d selected"%count if count!=1 else g.TITLES[g.selected[0]],45,821,207,19,NAME,true)
	for i in 3:
		var x=41+90*i
		var over=hot(["all","focus","halt"][i],Rect2(x,832,83,34),["Select everyone   [Tab]","Centre on selection   [F]","Stop work and movement   [X]"][i])
		rect(x,832,83,34,TEAL if over else MID)
		label(["All","Focus","Stop"][i],x,855,83,18,NAME,false,HORIZONTAL_ALIGNMENT_CENTER)
	var span=768.0/g.members.size()
	for i in g.members.size():
		var x=333+span*i
		var mate=g.members[i]
		var selected=i in g.selected
		var r=Rect2(x,795,span-4,78)
		var over=hot("unit/"+str(i),r,"%s    ·    Health %d   Food %d   Rest %d"%[g.TITLES[i],ceili(mate.health),roundi(mate.satiety),roundi(mate.energy)])
		if over or selected: h.draw_rect(r,TEAL if over else MID)
		if selected: rect(x,795,span-4,2,BRASS)
		var small=g.members.size()>4
		var size=46 if small else 66
		var face=Rect2(x+6,806 if small else 801,size,size)
		h.draw_rect(face,Color("514a37") if selected else Color("303938"))
		h.draw_texture_rect(h.portraits[i].get_texture(),face,false)
		h.draw_rect(face,BRASS if selected else RULE,false,1)
		h.badge(i,x+10,807)
		var status=g.work.title(mate)
		if not status: status="Moving" if mate.targets else (g.life.ROLES[mate.role] if mate.role else "Idle")
		if mate.health<50: status="Injured"
		var tx=x+size+14
		label(g.TITLES[i],tx,824,span-size-22,16 if small else 19,NAME)
		label(status,x+8 if small else tx,869 if small else 848,span-18 if small else span-92,16 if small else 17,h.RED if mate.health<50 else MUTE)
		var bw=span-size-25
		var by=833 if small else 857
		h.meter(tx,by,bw*0.47,mate.satiety,h.GOLD)
		h.meter(tx+bw*0.53,by,bw*0.47,mate.energy,h.REST_COLOR)
		if mate.health<100: h.meter(face.position.x,face.end.y-4,size,mate.health,h.RED)
		if mate.load_count():
			for j in mate.load_count(): rect(face.position.x+3+10*j,face.end.y-10,8,4,BRASS if j<mate.goods[0] else Color("bdcecf"))
	var over=hot("nav/6",Rect2(1107,796,90,75),"Formation and pace   [G]  [R]")
	if over: rect(1107,796,90,75,TEAL)
	emblem(6,1152,816,BRASS)
	label(g.FORMS[g.form],1107,846,90,17,NAME,false,HORIZONTAL_ALIGNMENT_CENTER)
	label("Run" if g.run else "Walk",1107,865,90,15,MUTE,false,HORIZONTAL_ALIGNMENT_CENTER)
	h.areas["party-bg"]=base

func overview():
	var c=g.career
	var w=g.work
	if w.recipe>=0:
		box(Rect2(24,94,340,107))
		label("Place "+w.RECIPES[w.recipe].name,43,130,310,20,h.LIGHT,true)
		h.button("rotate",Rect2(42,147,145,38),"Rotate   [R]")
		h.button("cancel",Rect2(198,147,146,38),"Cancel   [Esc]")
		h.areas["preview-bg"]=Rect2(24,94,340,107)
	if not g.raid.debrief and w.recipe<0:
		journal()
		var stories=ready_stories()
		var reserved=h.areas["plan-bg"]
		if stories and not guided:
			reserved.size.y+=52
			var y=h.areas["plan-bg"].end.y+12
			h.button("stories/"+str(stories[0]),Rect2(24,y,340,40),g.TITLES[stories[0]]+" has a story   ›",true,16)
		h.resource_marks(reserved)
		h.market_pin()
		if g.village.local: h.resident_pins()
		if g.focus.y< -900 or g.trail.escorting or g.trail.follow:
			h.button("track",Rect2(1230,629,184,36),"Following party" if g.trail.follow else "Follow party",g.trail.follow,15)
	if g.trail.escorting:
		var t=g.trail
		var progress=absf(t.cart_z-(t.START.y if t.legs==0 else t.GATE.y))/absf(t.START.y-t.GATE.y)
		rect(1230,668,184,4,RULE)
		rect(1230,668,184*progress,4,h.REST_COLOR)
	if g.raid.debrief: h.aftermath()
	elif g.hint_time>0: notice(g.hint)
	elif g.paused and w.recipe<0: notice("Paused    ·    Give orders or press Space to resume")
	elif guided and guidance.get("id","")=="scouts" and w.recipe<0:
		notice("Prefer a peaceful day? Open the top-right menu to end the walkthrough.")
	elif w.recipe>=0: notice("Click to build when the preview turns green")
	elif c.notice and c.notice_until>g.clock: notice(c.notice)
	elif g.clock-w.last_change<2.2: notice(w.last_gain)
	elif g.clock<11 and not g.raid.result and not g.members.any(func(m):return m.current!=null or m.jobs):
		notice("Right-click to move or gather    ·    Drag to select")
	if w.recipe<0 and not g.raid.debrief and not h.hit(g.cursor) and opened<0: h.resource_hint()

func notice(s,y=729):
	var w=clampf(h.TEXT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,19).x+52,160,880)
	box(Rect2(720-w/2,y,w,40),Color("102026ee"),RULE)
	label(s,729-w/2,y+26,w-18,19,NAME,false,HORIZONTAL_ALIGNMENT_CENTER)

func clock_stopped():
	return opened>=0 or duty>=0 or g.help or g.work.panel not in LIVE

func draw():
	tip=""
	if g.village.river.away:
		if g.work.panel=="saves": h.save_panel()
		else: h.village_panel()
		rect(0,0,1440,64,NIGHT)
		crest()
		label("Alderwick   ·   River market",97,40,600,23,h.LIGHT,true)
		label("Time paused",798,40,196,20,MUTE)
		if g.work.panel!="saves": h.button("saves",Rect2(981,12,199,39),"Save & load   [K]")
		h.button("title",Rect2(1194,12,195,39),"Main menu")
		return
	var pane=g.work.panel
	if pane!="market": return_item=-1
	if pane in LIVE and not g.help:
		h.shroud()
		h.draw_orders()
		h.trail_marks()
		if not pane:
			h.pins.clear()
			box(h.MAP.grow(10),NIGHT)
			h.map_panel()
			hot("map",h.MAP,"Click to look   ·   Right-click to move")
		elif pane!="build":
			rect(0,64,1440,836,Color("0713129c"))
		party()
		supplies()
		if not pane: overview()
		elif pane=="build": h.build_panel()
		elif pane=="jobs": h.job_panel()
		elif pane=="packs": h.pack_panel()
		else: h.production_panel.draw(h)
		if pane=="build" and g.hint_time>0: notice(g.hint)
		elif pane and g.hint_time>0:
			label(g.hint,34,115,740,20,h.LIGHT)
		elif pane=="jobs" and g.paused:
			label("Time is paused. Press Space to start work and recovery.",34,115,740,20,h.LIGHT)
	elif g.help: h.guide()
	else:
		match pane:
			"field": h.field_panel.briefing(h)
			"service": h.commissions.draw(h)
			"military": h.muster.draw(h)
			"almanac": h.almanac.draw(h)
			"records": h.book.draw(h)
			"chronicle": h.chronicle_panel.draw(h)
			"village": h.village_panel()
			"trail": h.journal()
			"market": h.market_panel()
			"gear": h.armoury_panel()
			"raid": h.briefing()
			"saves": h.save_panel()
	top()
	if duty>=0: duties()
	elif opened>=0: dropdown()
	elif tip:
		var w=h.TEXT.get_string_size(tip,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+34
		var x=clampf(g.cursor.x-w/2,10,1430-w)
		var y=g.cursor.y+24 if g.cursor.y<650 else g.cursor.y-54
		box(Rect2(x,y,w,36),NIGHT,RULE)
		label(tip,x+17,y+24,w-30,18,NAME)

func duties():
	h.areas.clear()
	rect(0,0,1440,900,Color("081214ac"))
	box(Rect2(417,194,606,503))
	label("Duty for "+g.TITLES[duty],449,247,510,26,NAME,true)
	label("Shift-click to assign the whole selection.",450,280,540,20,MUTE)
	var tasks=["Follow your orders","Gather timber","Gather stone","Finish construction","Pick berries","Prepare meals","Cut planks","Dress stone"]
	for j in 8:
		var x=446+(j%2)*277
		var y=304+floori(j/2.0)*78
		var on=g.members[duty].role==j
		var over=hot("role/%d/%d"%[duty,j],Rect2(x,y,267,70))
		rect(x,y,267,70,TEAL if on or over else MID)
		label(g.life.ROLES[j],x+16,y+28,233,19,h.LIGHT,true)
		label(tasks[j],x+16,y+53,235,18,NAME)
	label("Assign producers in Camp  ›  Production.",450,654,527,19,MUTE)
	h.button("dismiss",Rect2(956,216,42,38),"×")

func instructions(rows):
	var pages
	if g.raid.active:
		pages=[["Fighting",rows.slice(0,10)],["Orders",rows.slice(10,18)],["Outcomes",rows.slice(18)]]
	else:
		pages=[["First steps",[
			["Select people","Click portraits or drag around the party."],
			["Gather supplies","Right-click a pine or rock to send workers."],
			["Follow deliveries","Auto haul brings full packs to the stockpile."],
			["Raise a storehouse","Deliver six timber and four stone, then build."],
			["Feed the party","Open Camp → Duties & rest to cook."],
			["Choose your path","Try a merchant order or explore the road."],
			["Save your progress","Open the menu at top right or press K."]]],
			["Movement",rows.slice(0,11)],["Camp",rows.slice(12,17)+[rows[23]]],
			["Other activities",[rows[11]]+rows.slice(17,23)]]
	help_page=clampi(help_page,0,pages.size()-1)
	rect(0,0,1440,900,Color("051212b5"))
	box(Rect2(263,130,914,641))
	label("Battle guide" if g.raid.active else "How to play",308,193,734,32,h.LIGHT,true)
	var span=828.0/pages.size()
	for i in pages.size():
		h.button("guide/"+str(i),Rect2(307+i*span,221,span-6,42),pages[i][0],i==help_page,16)
	var lines=pages[help_page][1]
	for i in lines.size():
		var y=307+i*minf(48,365.0/lines.size())
		label(lines[i][0],310,y,365,20,MUTE)
		label(lines[i][1],643,y,484,20,NAME,false,RIGHT)
		stroke(310,y+10,1128,y+10,Color("344340"))
	h.button("help",Rect2(916,695,212,44),"Return   [H]",true)
