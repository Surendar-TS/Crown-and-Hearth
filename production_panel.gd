extends RefCounted
## Live batch ledger. Let the HUD own hit testing and screen scaling.
const DARK=Color("101d1bfc")
const ROW=Color("1c302a")
const RULE=Color("495947")
const GREEN=Color("8ec9ae")
var h
var g
var p

func left(label,x,y,width,size,color,display=false):
	h.text_at(label,x,y,width,size,color,h.DISPLAY if display else h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)

func icon(hud,k,x,y):
	h=hud
	var v=Vector2(x,y)
	match k:
		0:
			for j in [-1,1]:
				h.line(v+Vector2(0,13),v+Vector2(j*6,-13),h.GOLD,2)
				for n in 3: h.jewel(v+Vector2(j*(4+n),-2-5*n),4,h.LIGHT)
		1:
			for j in [-1,1]: h.line(v,v+Vector2(j*8,-11),GREEN,5)
			h.draw_circle(v+Vector2(0,4),9,Color("cb6d46"))
			h.draw_circle(v+Vector2(-3,1),3,Color("f6b468"))
		2:
			h.draw_circle(v+Vector2(0,4),11,Color("d0ba93"))
			h.draw_rect(Rect2(x-6,y-12,12,12),Color("f7e6bb"))
			h.line(v+Vector2(-8,-5),v+Vector2(8,-5),h.EDGE,3)
		3:
			h.line(v+Vector2(-7,7),v+Vector2(9,-9),h.IVORY,5)
			h.draw_circle(v+Vector2(-3,2),10,Color("b85b47"))
			h.draw_circle(v+Vector2(-6,4),6,Color("ed997c"))
		4:
			h.draw_rect(Rect2(x-8,y-10,16,20),Color("bb8650"))
			for dx in [-7,7]:
				for dy in [-9,9]: h.jewel(v+Vector2(dx,dy),5,Color("bb8650"))
		5:
			for j in [-1,1]:
				h.line(v+Vector2(-7,j*5),v+Vector2(8,j*5-3),Color("a2613d"),10)
				h.draw_circle(v+Vector2(-7,j*5),5,Color("dfa466"))
				h.draw_circle(v+Vector2(-7,j*5),2,Color("673922"))

func status(row,busy,crew):
	var spec=p.JOBS[row]
	for i in g.members.size():
		var m=g.members[i]
		if m.current!=null and m.current.kind==p.FIRST+row:
			var label="Harvesting" if p.harvest(m.current) else g.TITLES[i]
			return [label+"   %d%%"%mini(100,floori(100*m.elapsed/p.duration(m.current))),GREEN]
		if m.jobs.any(func(t):return t!=null and t.kind==p.FIRST+row): return [g.TITLES[i]+" en route",GREEN]
	var found=false
	var open=false
	var suitable=false
	var soon=INF
	var own=INF
	for task in p.tasks:
		if task.kind!=p.FIRST+row: continue
		found=true
		var site=p.stations[task.pos]
		if spec.site!=p.FARM or p.hours(p.FARM,site.tier,row): suitable=true
		if spec.site==p.FARM and site.crop>=0:
			if site.crop==row: own=minf(own,site.due)
			continue
		if spec.site==p.FARM and not p.hours(p.FARM,site.tier,row): continue
		if spec.site==p.LODGE and site.due>g.clock:
			soon=minf(soon,site.due)
			continue
		if not busy.any(func(t):return t.pos==task.pos): open=true
	if not found: return ["Build first",h.GOLD if p.orders[row] else h.FADED]
	if own<INF:
		if own<=g.clock: return ["Ripe for harvest",GREEN] if crew else ["Assign crew",h.GOLD]
		return ["Growing   •   %d h"%ceili((own-g.clock)/g.life.HOUR),GREEN]
	if not suitable: return ["Wait for spring" if row==p.WHEAT else "Needs tier II",h.GOLD]
	if not open and soon<INF: return ["Reset in %d h"%ceili((soon-g.clock)/g.life.HOUR),h.GOLD]
	if not p.orders[row]: return ["Idle",h.FADED]
	if not crew: return ["Assign crew",h.GOLD]
	if not open: return ["Occupied",h.FADED]
	if not p.available(row,busy): return ["Needs "+p.ITEMS[spec.input].to_lower(),h.GOLD]
	return ["Queued",GREEN]

func draw(hud):
	h=hud
	g=h.game
	p=g.production
	var r=Rect2(221,166,998,610)
	h.panel(r,DARK,h.GOLD)
	left("Production",244,203,247,25,h.LIGHT,true)
	h.button("batch/build",Rect2(946,178,195,35),"Build workshops",false,14)
	h.button("close",Rect2(1156,178,39,35),"X",false,16)
	var crew=0
	for m in g.members: crew+=int(m.role==p.PRODUCER)
	left("Click a name to assign or release a producer.",486,201,445,19,h.FADED)
	var span=960.0/g.members.size()
	for i in g.members.size():
		var x=244+i*span
		var active=g.members[i].role==p.PRODUCER
		var rect=Rect2(x,221,span-8,49)
		h.areas["batch/crew/"+str(i)]=rect
		h.panel(rect,Color("254436") if active else ROW,h.GOLD if rect.has_point(g.cursor) else (GREEN if active else RULE))
		h.draw_texture_rect(h.portraits[i].get_texture(),Rect2(x+3,223,45,45),false)
		left(g.TITLES[i],x+53,242,span-60,15,h.IVORY,true)
		left(g.life.ROLES[g.members[i].role],x+53,261,span-60,16,GREEN if active else h.FADED)
	for k in 6:
		var x=246+k*160
		icon(h,k,x+15,301)
		left(p.ITEMS[k],x+35,307,95,18,h.IVORY)
		h.text_at(str(p.goods[k]),x+111,308,39,20,h.LIGHT)
		if k<5: h.line(Vector2(x+154,286),Vector2(x+154,316),RULE)
	h.line(Vector2(244,324),Vector2(1195,324),RULE)
	for col in [["Order",258],["Workplace",455],["Batch",626],["Status",867],["Queued",1079]]:
		left(col[0],col[1],348,160,15,h.GOLD,true)
	var busy=p.active()
	for i in p.JOBS.size():
		var spec=p.JOBS[i]
		var y=359+41*i
		if i%2==0: h.draw_rect(Rect2(244,y,951,40),ROW)
		left(spec.name,258,y+26,191,20,h.IVORY)
		var label="Watchfire" if spec.site==p.FIRE else g.work.RECIPES[spec.site].name
		left(label,455,y+26,165,19,h.FADED)
		var result=spec.result
		if spec.site==p.FARM:
			var amount=g.seasons.YIELDS[g.seasons.season][i]
			result="%d %s per plot"%[amount,p.ITEMS[i].to_lower()] if amount else "No winter sowing"
		left(result,626,y+26,239,19,h.IVORY)
		var state=status(i,busy,crew)
		left(state[0],867,y+26,169,19,state[1])
		h.button("batch/less/"+str(i),Rect2(1044,y+4,40,32),"−",false,18)
		h.text_at(str(p.orders[i]),1084,y+27,64,21,h.LIGHT if p.orders[i] else h.FADED)
		h.button("batch/add/"+str(i),Rect2(1148,y+4,40,32),"+",false,18)
	var tip="Shift-click + or − for five batches. Producers harvest ripe fields automatically."
	if not crew: tip="Assign a producer above to start work. This replaces their duty and current orders."
	if g.clock-p.last_time<4: tip=p.last
	if p.note: tip=p.note
	h.text_at(tip,236,757,964,20,h.LIGHT)
	h.areas["production-bg"]=r
