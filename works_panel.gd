extends RefCounted
## Companion to the existing blueprint list. All coordinates use the HUD canvas.
const FILL=Color("1c302a")
const RULE=Color("505946")
var h
var w

func left(label,x,y,width,size,col,display=false):
	h.text_at(label,x,y,width,size,col,h.DISPLAY if display else h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)

func material(k,p):
	if k==0:
		for i in 3:
			var a=p+Vector2(-13+i*2,4-i*6)
			h.line(a,a+Vector2(22,4),Color("815334"),6)
			h.line(a-Vector2(0,2),a+Vector2(22,2),Color("daa76b"),3)
	else:
		for i in 3:
			var a=p+[Vector2(-13,0),Vector2(1,0),Vector2(-6,-10)][i]
			h.draw_rect(Rect2(a,Vector2(12,9)),Color("8d9f9c"))
			h.draw_rect(Rect2(a,Vector2(12,3)),Color("d5ded5"))

func renewal(k):
	var soon=INF
	for t in w.depleted:
		if t.kind==k: soon=minf(soon,t.regrow)
	var label=["Pines","Rocks"][k]
	if is_inf(soon): return label+"   •   "+str(w.RENEW_HOURS[k])+" h to renew"
	return label+"   •   next in %d h"%ceili((soon-w.game.clock)/w.game.life.HOUR)

func draw(hud):
	h=hud
	w=h.game.work
	var bounds=Rect2(344,158,438,615)
	h.panel(bounds,Color("101d1bfc"),h.GOLD)
	left("Camp works",364,195,255,23,h.LIGHT,true)
	h.text_at("%.0f s per batch"%w.batch_time(),610,194,150,19,h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	h.line(Vector2(365,210),Vector2(761,210),RULE)
	for k in 2:
		var y=223+80*k
		h.panel(Rect2(362,y,402,71),FILL,RULE)
		material(k,Vector2(385,y+34))
		left(w.REFINED[k],407,y+27,115,16,h.IVORY,true)
		left("1 "+w.NAMES[k].to_lower()+" each",407,y+52,115,17,h.FADED)
		h.text_at(str(w.refined[k]),505,y+45,44,23,h.LIGHT,h.DISPLAY)
		h.button("works/make/"+str(k),Rect2(553,y+16,91,40),"Make 1",false,14)
		h.text_at("Target",649,y+22,106,13,h.FADED,h.DISPLAY)
		h.button("works/less/"+str(k),Rect2(654,y+28,30,31),"−",false,17)
		h.text_at(str(w.goals[k]),684,y+51,36,21,h.LIGHT)
		h.button("works/more/"+str(k),Rect2(720,y+28,30,31),"+",false,17)
	var worker="Select a worker for one batch."
	if w.game.selected: worker="Make 1 sends "+w.game.TITLES[w.game.selected[0]]+" to the stockpile."
	h.text_at(worker,354,403,418,19,h.IVORY)
	h.text_at("Assign a Sawyer or Mason in Jobs [J] to refill.",354,427,418,19,h.FADED)
	for k in 2:
		h.icon(k,Vector2(380+k*201,454),0.85)
		left(renewal(k),398+k*201,460,178,17,h.GOLD)
	h.line(Vector2(365,477),Vector2(761,477),h.EDGE)
	if w.sites: building(w.sites[w.site_index])
	else:
		h.icon(2,Vector2(563,538),1.6)
		h.text_at("No buildings yet",360,591,406,20,h.LIGHT,h.DISPLAY)
		h.text_at("Place a blueprint to manage it here.",360,628,406,20,h.IVORY)
		h.text_at("Each building has three tiers.",360,656,406,19,h.FADED)
	h.text_at(w.message if w.message else "Select workers by portrait or number.",354,751,418,19,h.LIGHT if w.message else h.FADED)
	h.areas["works-bg"]=bounds

func benefit(t,level):
	match t.recipe:
		0: return "%d s batches, %.2f s unloading"%[5-level,0.55-0.2*(level-1)]
		1: return "%.2f m light radius"%((345+155*(level-1))/100.0)
		2: return "%d beds"%(1+level)
		3: return "Heal %d HP per second"%(3+2*(level-1))
		4: return "Market open until %d:00"%(20+level)
		5:
			var wheat=w.game.production.hours(5,level)
			var veg=w.game.production.hours(5,level,1)
			if not wheat: return "Winter vegetables in %d h"%veg if veg else "Winter sowing needs tier II"
			return "Wheat in %d h, vegetables in %d h"%[wheat,veg]
		8: return "Reset snares in %d h"%w.game.production.hours(8,level)
		_: return "%d%% of base processing time"%(120-20*level)

func building(t):
	h.button("works/browse/-1",Rect2(362,492,42,38),"<")
	h.button("works/browse/1",Rect2(722,492,42,38),">")
	h.text_at("%d / %d    •    %s"%[w.site_index+1,w.sites.size(),w.RECIPES[t.recipe].name],404,518,318,17,h.LIGHT,h.DISPLAY)
	if w.confirm_remove:
		var refund=w.salvage(t)
		h.text_at("Demolish this site?",357,566,412,19,h.RED,h.DISPLAY)
		h.text_at("Recover %d timber and %d stone"%[refund[0],refund[1]],358,601,410,20,h.IVORY)
		h.text_at("plus %d planks and %d cut stone."%[refund[2],refund[3]],358,627,410,20,h.IVORY)
		h.text_at("Standing crops will be lost." if t.crop>=0 else "Orders at this site will end.",358,653,410,18,h.FADED)
		h.button("works/confirm",Rect2(363,674,191,44),"Confirm",true,16)
		h.button("works/back",Rect2(570,674,193,44),"Keep",false,16)
		return
	var level=t.tier if t.done else t.tier+1
	var label="Tier "+w.TIERS[level]+"    •    "+benefit(t,level)
	h.text_at(label,355,565,416,20,h.REST_COLOR)
	if not t.done:
		var status="Upgrading" if t.tier else "Building"
		h.text_at(status+"    %d%%"%floori(t.progress*100),360,604,406,19,h.IVORY)
		h.draw_rect(Rect2(373,619,380,6),RULE)
		h.draw_rect(Rect2(373,619,380*t.progress,6),h.GOLD)
	elif level<3:
		var cost=w.upgrade_cost(t)
		h.text_at("Next    •    "+benefit(t,level+1),355,599,416,20,h.IVORY)
		for k in 2:
			material(k,Vector2(436+140*k,630))
			left(str(cost[k])+" "+w.REFINED[k].to_lower(),458+140*k,637,125,19,h.GOLD if w.refined[k]>=cost[k] else h.RED)
	else:
		h.text_at("Fully upgraded",365,619,396,19,h.GOLD,true)
	h.button("works/locate",Rect2(362,674,96,44),"View",false,15)
	if not t.done or level<3:
		h.button("works/construct",Rect2(466,674,167,44),"Upgrade  "+w.TIERS[level+1] if t.done else "Assign crew",not t.done or w.can_upgrade(t),15)
	h.button("works/remove",Rect2(641,674,123,44),"Demolish",false,14)
