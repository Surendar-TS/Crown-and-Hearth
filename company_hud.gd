extends Control
const DISPLAY=preload("res://fonts/cinzel.ttf")
const TEXT=preload("res://fonts/eb-garamond.ttf")
const GOLD=Color("e0bb78")
const LIGHT=Color("ffdda0")
const INK=Color("101815f7")
const EDGE=Color("8d754e")
const IVORY=Color("ffefd3")
const FADED=Color("cac4ae")
const MAP=Rect2(1234,31,174,174)
const MAP_CENTER=Vector2(1321,118)
var game
var field_panel=preload("res://field_panel.gd").new()
var commissions=preload("res://service_panel.gd").new()
var muster=preload("res://military_panel.gd").new()
var almanac=preload("res://almanac.gd").new()
var production_panel=preload("res://production_panel.gd").new()
var works=preload("res://works_panel.gd").new()
var book=preload("res://record_book.gd").new()
var pins=[]
var areas={}
var portraits=[]
var rings=[]

func _ready():
	size=Vector2(1440,900)
	mouse_filter=Control.MOUSE_FILTER_PASS
	for i in game.members.size(): add_portrait(i)

func add_portrait(i):
	portrait(i)
	var ring=MeshInstance3D.new()
	var mesh=ImmediateMesh.new()
	var mat=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.cull_mode=BaseMaterial3D.CULL_DISABLED
	mat.albedo_color=LIGHT
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP,mat)
	for j in 65:
		for r in [44,48]:
			mesh.surface_add_vertex(Vector3(cos(j*TAU/64)*r,1.8,sin(j*TAU/64)*r))
	mesh.surface_end()
	ring.mesh=mesh
	ring.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	game.members[i].add_child(ring)
	rings.append(ring)

func portrait(i):
	# Capture the actual character once in its own world, with a neutral key light.
	var vp=SubViewport.new()
	vp.size=Vector2i(180,180)
	vp.own_world_3d=true
	vp.transparent_bg=true
	vp.msaa_3d=Viewport.MSAA_2X
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(vp)
	var head=preload("res://figure.gd").new()
	head.build(game.styles[i])
	vp.add_child(head)
	head.rotation.y=0.26
	var camera=Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=65
	camera.position=Vector3(0,164,230)
	vp.add_child(camera)
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("d9edfa")
	env.ambient_light_energy=0.59
	camera.environment=env
	var light=DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-32,27,0)
	light.light_energy=0.77
	vp.add_child(light)
	if i==portraits.size():
		portraits.append(vp)
	else:
		portraits[i].queue_free()
		portraits[i]=vp
		if rings.size()>i:
			rings[i].reparent(game.members[i],false)

func hit(pos):
	for key in areas:
		if areas[key].has_point(pos): return key
	return ""

func text_at(s,x,y,w,pt=20,col=IVORY,font=TEXT,align=HORIZONTAL_ALIGNMENT_CENTER):
	draw_string(font,Vector2(x,y),s,align,w,pt,col)

func panel(r,fill=INK,c=EDGE):
	draw_rect(r,Color("03090566"))
	draw_rect(r,fill)
	draw_rect(r,c,false,1)

func line(a,b,c=EDGE,w=1.0):
	draw_line(a,b,c,w,true)

func jewel(p,r,c):
	draw_colored_polygon(PackedVector2Array([p+Vector2.UP*r,p+Vector2.RIGHT*r,p+Vector2.DOWN*r,p+Vector2.LEFT*r]),c)

func button(id,r,label,active=false,pt=17):
	areas[id]=r
	var hot=r.has_point(game.cursor)
	panel(r,Color("423928") if active else (Color("29322c") if hot else INK),GOLD if active or hot else EDGE)
	text_at(label,r.position.x,r.get_center().y+pt*0.36,r.size.x,pt,LIGHT if active or hot else IVORY,DISPLAY)

func map_origin():
	return Vector2(0,clampf(game.focus.y+500,game.nav.NORTH+game.nav.LIMIT,0))

func to_map(p):
	return MAP_CENTER+(p-map_origin())*(84.0/game.nav.LIMIT)

func from_map(p):
	return map_origin()+(p-MAP_CENTER)*(game.nav.LIMIT/84.0)

func map_panel():
	panel(MAP.grow(5),INK,GOLD)
	areas["map"]=MAP
	if map_origin().y<0:
		north_map()
		return
	draw_rect(MAP,Color("414a33"))
	line(to_map(Vector2(0,-1900)),to_map(Vector2(0,1900)),Color("957347"),20)
	for b in game.raid.foes:
		if b.health>0 and MAP.grow(-5).has_point(to_map(b.point)): jewel(to_map(b.point),5,RED)
	for patch in game.life.patches:
		if patch.left: jewel(to_map(patch.pos),3,Color("f27e6e"))
	for resource in game.work.resources:
		if not resource.left: continue
		var spot=to_map(resource.pos)
		if MAP.grow(-4).has_point(spot):
			if resource.kind==0: draw_circle(spot,3.5,Color("1b3026"))
			else: jewel(spot,3,Color("b8b8a1"))
	for r in game.nav.solids:
		if maxf(r.size.x,r.size.y)>64:
			draw_rect(Rect2(to_map(r.position),r.size*(84.0/game.nav.LIMIT)),Color("281d14"))
	if game.trail.escorting:
		jewel(to_map(game.trail.cart_point()).clamp(MAP.position+Vector2.ONE*6,MAP.end-Vector2.ONE*6),6,REST_COLOR)
	var camp=to_map(game.Road.CAMP)
	draw_arc(camp,13,0,TAU,28,GOLD,1.4,true)
	jewel(camp,4.5,LIGHT)
	for d in game.work.depots:
		draw_rect(Rect2(to_map(d.pos)-Vector2(3,3),Vector2(6,6)),Color("f8ce82"))
	var corners=[]
	for corner in [Vector2(0,0),Vector2(1440,0),Vector2(1440,900),Vector2(0,900),Vector2(0,0)]:
		corners.append(to_map(game.ground_point(corner).clampf(-1900,1900)))
	draw_polyline(PackedVector2Array(corners),Color("ffe7c9aa"),1.1,true)
	for i in game.members.size():
		var p=to_map(game.members[i].point).clamp(MAP.position+Vector2.ONE*4,MAP.end-Vector2.ONE*4)
		draw_circle(p,3.6,INK)
		draw_circle(p,2.6,LIGHT if i in game.selected else IVORY)
	draw_rect(MAP,EDGE,false,1)
	text_at("N",1309,44,24,14,LIGHT,DISPLAY)

func circle_world(p,r,col,width=2.0):
	var pts=PackedVector2Array()
	for j in 49:
		pts.append(game.project(p+Vector2.from_angle(TAU*j/48)*r,2))
	draw_polyline(pts,col,width,true)

func draw_orders():
	# Painted boundary for the playable ground, also visible when zoomed out.
	var limit=game.nav.LIMIT
	var north=float(game.nav.NORTH)/limit
	var corners=[Vector2(-1,north),Vector2(1,north),Vector2(1,1),Vector2(-1,1)]
	for j in 4:
		var a=game.project(corners[j]*limit,1)
		var b=game.project(corners[(j+1)%4]*limit,1)
		draw_dashed_line(a,b,Color("f3c8808a"),2,13)
	var camp=game.Road.CAMP
	var flag=game.project(camp,30)
	if not game.raid.active and not game.reached and not game.work.sites and game.work.recipe<0:
		circle_world(camp,game.Road.RADIUS,Color("ffe09694"),2)
		jewel(flag,13,INK)
		jewel(flag,10,GOLD)
		jewel(flag,6,INK)
		jewel(flag,3,LIGHT)
	for i in game.members.size():
		var m=game.members[i]
		var selected=i in game.selected
		var sleeping=m.current!=null and m.current.kind==6
		rings[i].visible=selected and not sleeping
		if sleeping: continue
		if not selected and i==game.hover_unit and hit(game.cursor)=="":
			circle_world(m.point,46,Color("ffffffe3"))
		if not selected: continue
		var pos=game.project(m.point,208)
		if game.cam.size>1020 and not game.raid.active:
			jewel(pos,6,INK)
			jewel(pos,4,LIGHT)
		if not m.targets: continue
		var prev=game.project(m.point,2)
		for pt in m.route:
			var point=game.project(pt,2)
			draw_dashed_line(prev,point,Color("ffeaabac"),1.6,6)
			prev=point
		for j in m.targets.size():
			var point=game.project(m.targets[j],2)
			if j>0:
				draw_dashed_line(prev,point,Color("ffeaab75"),1.6,7)
			prev=point
			circle_world(m.targets[j],23,LIGHT if j==0 else GOLD)
			jewel(point,4,GOLD)
	if game.dragging and game.start.distance_to(game.cursor)>6:
		var r=Rect2(game.start,game.cursor-game.start).abs()
		draw_rect(r,Color("e7c17c22"))
		draw_rect(r,LIGHT,false,1.5)

func badge(i,x,y):
	var c=game.career
	var row=c.records[i]
	var pos=Vector2(x,y)
	jewel(pos,14,INK)
	jewel(pos,12,GOLD if c.points(row)>0 else EDGE)
	jewel(pos,10,Color("21463b") if c.points(row)>0 else INK)
	text_at(str(c.level(row)),x-12,y+5,24,14,LIGHT)

func roster_panel():
	if game.members.size()>4:
		expanded_roster()
		return
	for i in 4:
		var m=game.members[i]
		var selected=i in game.selected
		var x=358+183*i
		var r=Rect2(x,789,175,88)
		areas["unit/"+str(i)]=r
		var border=LIGHT if selected else EDGE
		panel(r,Color("27281ff7") if selected else INK,LIGHT if r.has_point(game.cursor) else border)
		var face=Rect2(x+6,796,64,64)
		draw_rect(face,Color("585643") if selected else Color("323a34"))
		draw_texture_rect(portraits[i].get_texture(),face,false)
		draw_rect(face,EDGE,false,1)
		badge(i,x+13,803)
		text_at(game.TITLES[i],x+78,819,92,17,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		var state=("Idle" if not m.role else "On duty") if not m.targets else ("Run" if m.running else "Walk")
		var duty=game.work.title(m)
		if duty!="": state=duty
		elif m.targets.size()>1: state+="  +"+str(m.targets.size()-1)
		if game.raid.active:
			state=game.raid.status(i)
		elif m.health<50 and not m.current and not m.targets:
			state="Injured"
		if m.load_count()>0 and not game.raid.active:
			for j in 4:
				var c=Color("d19d5e") if j<m.goods[0] else Color("c5ccd0")
				draw_rect(Rect2(x+11+14*j,852,11,5),c if j<m.load_count() else INK)
		text_at(state,x+78,847,90,19,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if game.raid.active or m.health<100:
			draw_rect(Rect2(x+6,841,64,19),INK)
			text_at("%d HP"%ceili(m.health),x+6,856,64,16,LIGHT if m.health>=50 else RED)
		if game.raid.active:
			if game.raid.is_archer(i):
				text_at(str(game.raid.states[i].ammo),x+147,811,25,15,LIGHT)
			meter(x+7,865,161,m.health,REST_COLOR if m.health>=50 else RED)
			continue
		meter(x+7,865,78,m.satiety,GOLD)
		meter(x+90,865,78,m.energy,REST_COLOR)
		if selected:
			line(Vector2(x+2,789),Vector2(x+173,789),GOLD,2)
			jewel(Vector2(x+87,789),6,LIGHT)

func company_orders():
	roster_panel()
	panel(Rect2(26,789,308,88))
	text_at("%d selected"%game.selected.size(),37,819,284,18,GOLD,DISPLAY)
	button("all",Rect2(34,831,92,38),"All",false,15)
	button("focus",Rect2(133,831,93,38),"Focus",false,15)
	button("halt",Rect2(233,831,93,38),"Stop",false,15)
	panel(Rect2(1105,789,309,88))
	text_at("Formation",1110,819,154,17,GOLD,DISPLAY)
	button("gait",Rect2(1265,797,141,31),"Run   [R]" if game.run else "Walk   [R]",game.run,15)
	for i in 3:
		button("form/"+str(i),Rect2(1113+i*99,831,95,38),game.FORMS[i],game.form==i,15)

func guide():
	draw_rect(Rect2(0,0,1440,900),Color("050a09ab"))
	panel(Rect2(374,115,692,670),INK,GOLD)
	text_at("Combat controls" if game.raid.active else "Company controls",374,182,692,32,LIGHT,DISPLAY)
	var rows=[
		["Select or draw a box","Left click or drag"],
		["Add to selection","Shift + click or drag"],
		["Select all / clear","Tab / Esc"],
		["Save group / recall","Ctrl + 1–9 / 1–9"],
		["Move / queue a move","Right click / Shift + right click"],
		["Walk or run / stop","R / X"],
		["Next formation","G"],
		["Pan / orbit and tilt","WASD / middle drag"],
		["Zoom / focus selection","Scroll / F"],
		["Pause / change speed","Space / minus or plus"],
		["Map focus / map order","Left click / right click"],
		["Character creator","C"],
		["Chop / mine / unload","Right-click a pine, rock or depot"],
		["Packs / unload selected","I / T"],
		["Build / rotate / cancel","B / R / Esc"],
		["Jobs, meals, sleep / saves","J / K"],
		["Forage / cook / sleep","Right-click berries, pot or bed"],
		["Duel or raid / combat help","V / H in battle"],
		["Gear / troops / service / field","L / F2 / F3 / F4"],
		["Trade, contracts and hiring","M outside combat"],
		["North Road and escorts","N outside combat"],
		["Northgate village","U outside combat"],
		["Company records","P outside combat"],
		["Production / almanac","Y / O outside combat"]]
	if game.raid.active:
		rows=[
			["Move / sprint","WASD / hold Shift"],
			["Face an enemy","Aim with the mouse"],
			["Strike / heavy attack","Click / hold and release"],
			["Draw bow / fire","Hold left / release"],
			["Block from the front","Hold right with buckler"],
			["Bash / interrupt","Q at close range"],
			["Dodge / backstep","Space with / without WASD"],
			["Revive nearby ally","E, stay beside them"],
			["Pause / resume","P"],
			["Orbit / zoom","Middle drag / wheel"],
			["Select companions","Portraits or 2–6"],
			["All / open orders","Tap / hold Tab"],
			["Change role","Click role beside a name"],
			["Command soldiers","Advance, Guard or Hold"],
			["Harland’s standard","Stand in the circle for 2.5 s"],
			["Focus attacks","Click a raider row"],
			["Move, attack or aid","Ctrl + right-click"],
			["Brace / release orders","Z / X"],
			["Save or load","K"],
			["Leave a group fight","Retreat under enemy morale"],
			["At zero enemy morale","Accept, pursue or let go"]]
	if game.field.active:
		rows[14]=["Select formation","Ctrl + 1–4 or click a line"]
		rows[15]=["Formation orders","Right panel under your lines"]
		rows[19]=["Call reserves","Arrive after four seconds"]
		rows[20]=["Rally / hand over","Right panel, while leading"]
		if game.field.siege:
			rows[19]=["Capture the ring","Outnumber guards for 4 s"]
			rows[20]=["Defending relief",game.field.siege.captain()+" arrives at 20 s"]
		elif game.fealty.serving:
			rows[19]=["Reserve","Called by Lord Harland"]
			rows[20]=["Your formations","Levy and Bows" if game.field.commands(2) else "Levy"]
	for i in rows.size():
		var y=205+20*i
		text_at(rows[i][0],421,y,279,22,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(rows[i][1],705,y,312,22,IVORY,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	text_at("Orders can be issued while paused.",400,686,640,21,GOLD)
	button("help",Rect2(608,709,224,48),"Return   [H]",true)

func _draw():
	if not game.active: return
	areas.clear()
	if game.work.panel=="field":
		field_panel.briefing(self)
		return
	if game.field.active:
		field_panel.draw(self)
		return
	if game.work.panel=="service":
		commissions.draw(self)
		return
	if game.work.panel=="military":
		muster.draw(self)
		return
	if game.work.panel=="almanac":
		almanac.draw(self)
		return
	if game.work.panel=="records":
		book.draw(self)
		return
	if game.work.panel=="village":
		village_panel()
		return
	if game.work.panel=="trail":
		journal()
		return
	if game.work.panel=="market":
		market_panel()
		return
	if game.work.panel=="gear":
		armoury_panel()
		return
	shroud()
	draw_orders()
	trail_marks()
	if game.raid.active: battlefield()
	else:
		resource_marks()
		camp_header()
		market_shortcut()
	button("help",Rect2(175,123,149,38),"Controls   [H]",false,15)
	for i in 3:
		button("speed/"+str(i),Rect2(680+59*i,26,54,42),["½","1x","2x"][i],game.rate==i and not game.paused,18)
	button("pause",Rect2(589,26,86,42),"Play" if game.paused else "Pause",game.paused,16)
	camp_bar()
	map_panel()
	for m in game.service.actors:
		if m.health>0:
			jewel(to_map(m.point).clamp(MAP.position+Vector2.ONE*5,MAP.end-Vector2.ONE*5),4,commissions.BLUE)
	for n in game.military.actors.size():
		var m=game.military.actors[n]
		if m.health>0:
			var unit=game.military.soldiers[game.military.deployed[n]].unit
			jewel(to_map(m.point).clamp(MAP.position+Vector2.ONE*5,MAP.end-Vector2.ONE*5),4,muster.COLORS[unit])
	if not game.raid.active:
		stock_panel()
		if not game.work.panel and game.work.recipe<0 and not game.raid.debrief: trail_shortcuts()
	if not game.raid.duel:
		company_orders()
	var note=""
	if game.hint_time>0: note=game.hint
	elif game.work.recipe>=0: note="Click to place    •    R rotate    •    Esc cancel"
	elif not game.raid.active and not game.raid.result and game.clock<11 and not game.paused and not game.members.any(func(m):return m.current!=null or m.jobs): note="Right-click a pine or rock to gather supplies"
	if game.raid.active:
		if game.raid.duel: draw_set_transform(Vector2(0,88))
		player_bar(note)
		if game.raid.duel: draw_set_transform(Vector2.ZERO)
	elif note and not game.raid.debrief and not game.work.panel:
		panel(Rect2(494,724,452,42))
		text_at(note,494,752,452,21,IVORY)
	if game.raid.debrief and not game.help and not game.work.panel and game.work.recipe<0:
		aftermath()
	if game.work.panel=="raid":
		briefing()
		return
	if game.work.panel=="packs": pack_panel()
	if game.work.panel=="build": build_panel()
	if game.work.panel=="jobs": job_panel()
	if game.work.panel=="production": production_panel.draw(self)
	if game.work.panel=="saves":
		save_panel()
		return
	if not game.raid.debrief and not game.raid.active and not game.help and game.work.recipe<0 and hit(game.cursor)=="":
		resource_hint()
	if game.help:
		areas.clear()
		guide()
	elif game.raid.active and not game.raid.duel:
		if game.raid.skirmish.pending(): battle_choice()
		else: game.orders.draw(self)

func icon(kind,p,scale=1.0):
	draw_set_transform(p,0,Vector2.ONE*scale)
	if kind==0:
		for off in [Vector2(0,-5),Vector2(-5,4),Vector2(5,4)]:
			line(off+Vector2(-4,-2),off+Vector2(2,1),Color("a86b38"),9)
			draw_circle(off+Vector2(3,1),4.3,Color("e5b774"))
			draw_circle(off+Vector2(3,1),2.0,Color("95572d"))
	elif kind==1:
		draw_colored_polygon(PackedVector2Array([Vector2(-11,4),Vector2(-6,-6),Vector2(2,-10),Vector2(10,-5),Vector2(12,4),Vector2(6,9),Vector2(-6,9)]),Color("85908f"))
		draw_colored_polygon(PackedVector2Array([Vector2(-9,1),Vector2(-6,-6),Vector2(2,-10),Vector2(10,-5),Vector2(1,1)]),Color("d9dccc"))
		line(Vector2(1,1),Vector2(6,8),Color("b9c1ba"),2)
	elif kind==2:
		line(Vector2(-7,9),Vector2(5,-6),GOLD,4)
		line(Vector2(-2,-10),Vector2(10,0),IVORY,7)
	elif kind==4:
		line(Vector2(-3,0),Vector2(6,-10),Color("94b96e"),4)
		for v in [Vector2(-5,0),Vector2(5,0),Vector2(0,7)]:
			draw_circle(v,4.7,Color("e56f59"))
			draw_circle(v-Vector2(1,1),1.6,LIGHT)
	elif kind==5:
		draw_colored_polygon(PackedVector2Array([Vector2(-11,0),Vector2(11,0),Vector2(6,8),Vector2(-6,8)]),GOLD)
		for x in [-5,0,5]: line(Vector2(x,-3),Vector2(x+2,-9),IVORY,2)
	elif kind==6:
		draw_rect(Rect2(-11,-1,22,6),GOLD)
		draw_rect(Rect2(-9,-6,7,4),IVORY)
		for x in [-11,9]: draw_rect(Rect2(x,-3,3,12),IVORY)
	else:
		panel(Rect2(-11,-7,22,16),Color("704632"),GOLD)
		line(Vector2(-10,-1),Vector2(10,-1),GOLD,2)
		draw_rect(Rect2(-2,-2,4,6),LIGHT)
	draw_set_transform(Vector2.ZERO)

func stock_panel():
	var w=game.work
	panel(Rect2(344,26,224,64))
	areas["stock"]=Rect2(344,26,224,64)
	text_at("Stockpile",349,47,214,15,GOLD,DISPLAY)
	for i in 2:
		icon(i,Vector2(373+108*i,68))
		text_at(str(w.stock[i]),392+i*108,76,40,23,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if not w.completed:
			text_at("/ "+str([6,4][i]),423+i*108,75,29,18,FADED)
	line(Vector2(456,55),Vector2(456,79),EDGE)
	if game.clock-w.last_change<2.2:
		panel(Rect2(345,96,222,35))
		text_at(w.last_gain,345,120,222,19,LIGHT)
	else:
		button("almanac",Rect2(344,96,224,36),game.seasons.today()+"   [O]",false,15)
		jewel(Vector2(361,114),5,game.seasons.TINT[game.seasons.season])
	button("packs",Rect2(876,26,152,42),"Packs   [I]",w.panel=="packs",16)
	button("build",Rect2(1039,26,156,42),"Build   [B]",w.panel=="build" or w.recipe>=0,16)

func pin_point(t):
	var h=87
	if t.kind==0: h=145 if t.mesh.visible else 170
	if t.kind==1: h=t.extent.x*1.3*t.mesh.scale.y
	if t.kind==2: h=[225,185,260,80,240,92,330,260,245,176][t.recipe] if t.progress>0.28 else 63
	if t.kind==3: h=210 if t==game.work.depots[0] else 302
	if t.kind==5: h=165
	if t.kind==6: h={"Cot":92,"Cottage":354,"Tent":210}[t.label]
	return game.project(t.pos,h)+Vector2(0,-13)

func resource_marks():
	pins.clear()
	if game.work.recipe>=0 or game.help: return
	var near=[]
	for t in game.work.targets:
		if t.kind>=game.work.SAW: continue
		if (t.kind in [0,1,4] and t.left==0) or (t.kind==2 and t.done): continue
		var p=pin_point(t)
		if not Rect2(23,101,1388,652).has_point(p): continue
		if p.x>1200 and p.y<(488 if game.trail.escorting else 361) or p.x<345 and p.y<511 or p.y<137: continue
		near.append([t,p,p.distance_squared_to(Vector2(720,430))])
	near.sort_custom(func(a,b): return a[2]<b[2])
	var counts=[0,0,0,0,0,0,0]
	for item in near:
		var t=item[0]
		var p=item[1]
		if counts[t.kind]>=(2 if t.kind<2 else 10): continue
		if pins.any(func(q):return q[1].distance_to(p)<52): continue
		counts[t.kind]+=1
		pins.append(item)
		var color=LIGHT if p.distance_to(game.cursor)<23 else EDGE
		draw_circle(p,18,INK)
		draw_arc(p,18,0,TAU,32,color,1.5,true)
		icon(t.kind,p)
		jewel(p+Vector2(0,18),3.5,GOLD)
		if t.kind==6 and game.life.vacancies(t)<t.capacity:
			panel(Rect2(p.x-20,p.y+20,40,23))
			text_at("%d/%d"%[t.capacity-game.life.vacancies(t),t.capacity],p.x-20,p.y+37,40,17,LIGHT)
		if t.kind==2:
			draw_rect(Rect2(p.x-33,p.y+23,66,7),INK)
			draw_rect(Rect2(p.x-32,p.y+24,64*t.progress,5),GOLD)
	for site in game.work.sites:
		if site.crop<0: continue
		var pos=game.project(site.pos,99)
		if not Rect2(80,140,1280,575).has_point(pos) or (pos.x<380 and pos.y<510): continue
		if pos.x>1175 and pos.y<(488 if game.trail.escorting else 361): continue
		var hours=ceili((site.due-game.clock)/game.life.HOUR)
		panel(Rect2(pos-Vector2(48,14),Vector2(96,28)),INK,REST_COLOR if hours<=0 else EDGE)
		var crop_label="Ripe" if hours<=0 else "%d h"%hours
		text_at("%s  •  %d"%[crop_label,site.harvest_size],pos.x-45,pos.y+6,90,16,REST_COLOR if hours<=0 else LIGHT,DISPLAY)
	for m in game.members:
		if m.current==null or m.current.kind in [2,3,6]: continue
		var duration=4.0 if m.current.kind==5 else (2.0 if m.current.kind==4 else 1.0)
		if m.current.kind>=game.production.FIRST: duration=game.production.duration(m.current)
		elif m.current.kind>=game.work.SAW: duration=game.work.batch_time()
		var p=game.project(m.point,197)
		panel(Rect2(p.x-24,p.y-3,48,6))
		draw_rect(Rect2(p.x-23,p.y-2,46*minf(1,m.elapsed/duration),4),LIGHT)

func target_at(pos):
	for entry in pins:
		if entry[1].distance_to(pos)<23: return entry[0]
	var best=null
	var score=INF
	for t in game.work.targets:
		if t.kind>=game.work.SAW: continue
		if (t.kind in [0,1,4] and t.left<=0) or (t.kind==2 and t.done): continue
		var h=80.0
		var width=t.extent.x
		if t.kind==0:
			h=290.0 if t.mesh.visible else 166.0
			width=65 if t.mesh.visible else 26
		elif t.kind==1: h=t.extent.x*t.mesh.scale.y
		elif t.kind==3: h=118 if t==game.work.depots[0] else 215
		elif t.kind==2: h=[170,160,235,50,215,65,276,238,228,158][t.recipe] if t.progress>=0.28 else 42
		elif t.kind==6: h={"Cottage":250,"Tent":170,"Cot":50}[t.label]
		var p=game.project(t.pos,0)
		var top=game.project(t.pos,h)
		var closest=Geometry2D.get_closest_point_to_segment(pos,p,top)
		var d=pos.distance_to(closest)
		if d>clampf(width*900/game.distance,15,164): continue
		if d<score:
			score=d
			best=t
	return best

func resource_hint():
	if game.cursor.x<4 or game.cursor.y<4: return
	var t=target_at(game.cursor)
	if t==null: return
	var label=""
	match t.kind:
		0: label="Chop pine    •    %d timber left"%t.left
		1: label="Mine rock    •    %d stone left"%t.left
		2: label="Resume building    •    %d%%"%roundi(t.progress*100)
		3: label="Deliver supplies"
		4: label="Forage    •    %d portions left"%t.left
		5: label="Cook    •    2 berries for 3 meals"
		6: label="%s    •    %d free beds"%[t.label,game.life.vacancies(t)]
	var p=(game.cursor+Vector2(21,19)).clamp(Vector2(8,8),Vector2(1146,705))
	panel(Rect2(p,Vector2(280,60)))
	icon(t.kind,p+Vector2(24,29))
	text_at(label,p.x+41,p.y+25,228,20,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	text_at("Right-click to assign",p.x+41,p.y+46,228,17,GOLD,TEXT,HORIZONTAL_ALIGNMENT_LEFT)

func pack_panel():
	var extra=[0,42,106][game.members.size()-4]
	var r=Rect2(406,125,628,545+extra)
	panel(r,INK,GOLD)
	text_at("Company packs",431,169,578,27,LIGHT,DISPLAY)
	button("close",Rect2(977,139,39,35),"X",false,16)
	text_at("Each companion carries four units. Auto chooses a tool for each job.",417,198,606,19,FADED)
	for i in game.members.size():
		var m=game.members[i]
		var y=219+i*(90 if not extra else 76)
		line(Vector2(429,y-6),Vector2(1011,y-6))
		var face=Rect2(431,y+3,65,65)
		draw_texture_rect(portraits[i].get_texture(),face,false)
		draw_rect(face,GOLD if i in game.selected else EDGE,false,1)
		areas["unit/"+str(i)]=face
		text_at(game.TITLES[i],510,y+24,127,18,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		for j in 4:
			panel(Rect2(510+30*j,y+35,26,27),Color("282d26"))
			if j<m.load_count():
				icon(0 if j<m.goods[0] else 1,Vector2(523+j*30,y+48),0.84)
		text_at("Tool",651,y+23,194,16,GOLD,DISPLAY)
		for j in 3:
			button("tool/%d/%d"%[j-1,i],Rect2(651+j*69,y+31,64,34),["Auto","Axe","Pick"][j],m.tool==j-1,14)
		text_at("Delivery",868,y+23,141,16,GOLD,DISPLAY)
		button("haul/"+str(i),Rect2(873,y+31,131,34),"Auto haul" if m.auto_haul else "Manual",m.auto_haul,14)
	line(Vector2(429,573+extra),Vector2(1011,573+extra))
	text_at("Select portraits to choose who delivers.",431,621+extra,338,20,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	button("deposit",Rect2(765,591+extra,239,48),"Unload selected   [T]",true,15)
	areas["pack-bg"]=r

func build_panel():
	works.draw(self)
	var w=game.work
	var r=Rect2(799,158,395,615)
	panel(r,Color("101d1bfc"),GOLD)
	button("catalogue/0",Rect2(818,168,112,35),"Camp",not w.industry,15)
	button("catalogue/1",Rect2(938,168,183,35),"Workshops",w.industry,15)
	button("close",Rect2(1138,169,39,34),"X",false,16)
	for row in 5:
		var k=row+5 if w.industry else row
		var y=219+row*100 if row<2 else 472+(row-2)*99
		var spec=w.RECIPES[k]
		line(Vector2(818,y-9),Vector2(1173,y-9),works.RULE)
		text_at(spec.name,822,y+22,235,18,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		var detail=["Drop-off point","Lights the trail","2 beds","1 bed","Better prices","Wheat or vegetables","Grinds flour","Bakes bread","Meat and hides","Leather and gear"][k]
		text_at(detail,996,y+80,172,18,FADED)
		for j in 2:
			icon(j,Vector2(836+71*j,y+57))
			text_at(str(spec.cost[j]),853+71*j,y+65,28,23,IVORY if w.stock[j]>=spec.cost[j] else Color("f09068"))
		var ready=w.available(k)
		button("blueprint/"+str(k),Rect2(996,y+14,172,43),"Place" if ready else "Needs supplies",ready,15)
	button("clearing",Rect2(822,421,346,37),"View camp clearing",false,16)
	areas["build-bg"]=r

const REST_COLOR=Color("8bc5bc")
func meter(x,y,w,value,col):
	draw_rect(Rect2(x,y,w,5),Color("393a32"))
	draw_rect(Rect2(x,y,w*value/100,5),col if value>=20 else Color("ed7459"))

func camp_bar():
	var l=game.life
	var pane=game.work.panel
	if not game.raid.active: button("jobs",Rect2(26,170,141,38),"Jobs   [J]",pane=="jobs",15)
	button("saves",Rect2(26,217,141,38) if pane in ["jobs","production"] else Rect2(175,170,149,38),"Saves   [K]",false,15)
	panel(Rect2(589,76,204,38))
	var p=Vector2(612,95)
	if l.hour()<6 or l.hour()>=19:
		draw_circle(p,10,REST_COLOR)
		draw_circle(p+Vector2(4,-4),8,Color("101815"))
	else:
		draw_circle(p,7,LIGHT)
		for j in 8:
			var v=Vector2.RIGHT.rotated(j*PI/4)
			line(p+v*9,p+v*12,GOLD,1.8)
	text_at(l.stamp(),628,103,157,21,LIGHT)
	button("speed/3",Rect2(798,76,54,38),"8x",game.rate==3 and not game.paused,17)
	if game.paused and not game.raid.skirmish.pending():
		panel(Rect2(589,121,263,34))
		text_at("Paused   •   Orders open" if not game.raid.active else "P to resume",589,144,263,19,LIGHT)
	if game.raid.active: return
	panel(Rect2(876,76,319,38))
	var counts=pantry_labels()
	for i in 3:
		var x=895+i*105
		icon(4+i,Vector2(x,95),0.85)
		text_at(counts[i],x+15,102,80,18,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	areas["jobs/bar"]=Rect2(876,76,319,38)

func pantry_labels():
	var l=game.life
	return ["1 berry" if l.food==1 else "%d berries"%l.food,
		"1 meal" if l.meals==1 else "%d meals"%l.meals,
		"1 bed" if l.capacity()==1 else "%d beds"%l.capacity()]

func job_panel():
	var l=game.life
	var extra=[0,36,87][game.members.size()-4]
	var r=Rect2(221,169,998,531+extra-(9 if extra>70 else 0))
	panel(r,INK,GOLD)
	text_at("Company duties",246,199,945,25,LIGHT,DISPLAY)
	button("close",Rect2(1156,181,39,35),"X",false,16)
	text_at("Shift-click a duty for all selected. Set workshop targets in Build [B]. Stop [X] clears duties.",255,223,930,20,FADED)
	for i in game.members.size():
		var m=game.members[i]
		var y=240+[89,78,74][game.members.size()-4]*i
		line(Vector2(246,y-7),Vector2(1194,y-7))
		var face=Rect2(246,y+4,65,65)
		draw_texture_rect(portraits[i].get_texture(),face,false)
		draw_rect(face,GOLD if i in game.selected else EDGE,false,1)
		areas["unit/"+str(i)]=face
		text_at(game.TITLES[i],323,y+24,109,17,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		var state=game.work.title(m)
		if not state and m.health<100: state="%d HP"%ceili(m.health)
		if not state and m.role==game.production.PRODUCER: state="Producer"
		if not state and not m.targets and m.role in [6,7]:
			var k=m.role-6
			if game.work.refined[k]>=game.work.goals[k]: state="At target"
			elif not game.work.stock[k]: state="Need "+game.work.NAMES[k].to_lower()
		if not state: state="Travelling" if m.targets else ("Waiting" if m.role else "Idle")
		text_at(state,323,y+54,108,19,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		for j in 2:
			var value=[m.satiety,m.energy][j]
			var col=[GOLD,REST_COLOR][j]
			text_at(["Food","Rest"][j]+"  %d%%"%roundi(value),441,y+19+j*34,104,17,col)
			meter(446,y+25+j*34,93,value,col)
		var columns=[562,656,785,899,993]
		for j in 8:
			var duty=[0,1,2,6,3,4,5,7][j]
			var x=columns[j%4]
			var rect=Rect2(x,y+floori(j/4.0)*36,columns[j%4+1]-x-5,32)
			button("role/%d/%d"%[i,duty],rect,l.ROLES[duty],m.role==duty,14)
		button("eat/"+str(i),Rect2(998,y+13,82,46),"Eat",false,15)
		button("rest/"+str(i),Rect2(1087,y+13,104,46),"Sleep",false,15)
	line(Vector2(246,590+extra),Vector2(1194,590+extra))
	icon(5,Vector2(268,632+extra),1.35)
	text_at("Watchfire porridge",303,626+extra,306,18,GOLD,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	text_at("2 berries make 3 meals",303,654+extra,306,20,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	text_at("     •     ".join(pantry_labels()),550,642+extra,355,21,IVORY)
	button("cook",Rect2(921,611+extra,270,50),"Cook with selected",true,16)
	areas["jobs-bg"]=r

func save_panel():
	areas.clear()
	draw_rect(Rect2(0,0,1440,900),Color("050a09ab"))
	var s=game.saves
	panel(Rect2(351,207,738,486),INK,GOLD)
	text_at("Settlement records",380,265,680,30,LIGHT,DISPLAY)
	button("close",Rect2(1027,224,39,35),"X",false,16)
	text_at("Time stands still while the ledger is open.",385,298,670,21,FADED)
	for i in 3:
		var y=329+i*86
		line(Vector2(380,y-7),Vector2(1060,y-7))
		text_at("Slot %d"%(i+1),389,y+23,300,17,GOLD,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(s.labels[i],389,y+55,402,21,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if s.pending: continue
		button("write/"+str(i),Rect2(805,y+11,116,45),"Save",false,16)
		if s.labels[i] not in ["Empty","Unreadable"]:
			button("read/"+str(i),Rect2(932,y+11,116,45),"Load",false,16)
	line(Vector2(380,580),Vector2(1060,580))
	if s.pending:
		var prompt="Replace the save in slot %d?" if s.pending=="write" else "Load slot %d and lose unsaved changes?"
		text_at(prompt%(s.slot+1),380,642,410,21,LIGHT)
		button("back",Rect2(805,610,116,45),"Cancel",false,15)
		button("confirm",Rect2(932,610,116,45),"Confirm",true,15)
	else:
		text_at(s.message if s.message else "Local saves   •   Esc to return",380,644,680,22,LIGHT)

const RED=Color("ee8364")
const CRIMSON=Color("8c3029")
func camp_header():
	panel(Rect2(26,26,298,88))
	jewel(Vector2(54,56),13,GOLD)
	jewel(Vector2(54,56),9,INK)
	jewel(Vector2(54,56),4,LIGHT)
	var north=game.village.local and game.focus.y< -5600
	text_at("Northgate" if north else "Briarwood Pass",79,64,233,23,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	var status="Raise a storehouse" if game.work.completed==0 else ("Build beds for everyone" if game.life.capacity()<game.members.size() else "Camp established")
	if game.life.meals==0: status="Cook at the watchfire"
	if game.work.sites.any(func(t): return not t.done):
		status="Finish construction"
	if north: status="Reputation    •    "+game.village.rank_title()
	text_at(status,43,96,263,21,GOLD,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	areas["camp"]=Rect2(26,26,298,88)
	button("editor",Rect2(26,123,141,38),"Creator   [C]",false,15)
	if game.work.panel not in ["jobs","production"]:
		button("raid",Rect2(26,217,141,39),"Raid   [V]",false,15)
		button("gear",Rect2(175,217,149,39),"Gear   [L]",false,15)

func crossed(p,c):
	for side in [-1,1]:
		var dir=Vector2(side,-1).normalized()
		line(p-dir*13,p+dir*12,c,3)
		line(p-dir*7-dir.orthogonal()*4,p-dir*7+dir.orthogonal()*4,GOLD,2)
		jewel(p-dir*13,2.7,GOLD)

func briefing():
	areas.clear()
	draw_rect(Rect2(0,0,1440,900),Color("050908af"))
	panel(Rect2(337,163,766,561),INK,GOLD)
	panel(Rect2(348,174,744,539),Color("141c19"),EDGE)
	crossed(Vector2(720,204),RED)
	text_at("Raid on Briarwood",363,254,714,34,LIGHT,DISPLAY)
	var r=game.raid
	var s=r.skirmish
	text_at("Protect the stockpile. Eight seconds of looting costs up to three meals.",360,293,720,22,FADED)
	for id in s.GROUPS.size():
		var group=[s.SCOUTS,s.RAIDERS,s.WARBAND][id]
		var label="%s   •   %d"%[s.GROUPS[group],s.BANDS[group].size()]
		button("group/"+str(group),Rect2(382+id*228,318,220,47),label,group==s.group,17)
	var names=s.lineup(s.group,r.enemy_bow,false,-1).map(func(id):return s.TYPES[id].name)
	text_at("    •    ".join(names),365,406,710,24,LIGHT)
	var tactics=["Bring down the Captain to shake the band.","A swift knife fighter closes in while a bowman fires.","The Warden raises a buckler while closing on a target."]
	text_at(tactics[s.group],368,437,704,21,IVORY)
	line(Vector2(390,460),Vector2(1050,460))
	var morale="Enemy morale   •   %d"%s.RESOLVE[s.group]
	if game.military.soldiers:
		morale+="      |      Soldiers ready   •   %d"%game.military.ready(game.market.day()).size()
	text_at(morale,377,494,686,18,GOLD,DISPLAY)
	text_at("Wounds and losses break morale. Accept surrender or give chase.",367,526,706,21,IVORY)
	text_at("A duel pits Edwin alone against the Captain. Injuries count. No loot.",380,570,680,21,FADED)
	if s.group==s.RAIDERS:
		button("archers",Rect2(463,588,513,34),"Third raider    •    Bowman" if r.enemy_bow else "Third raider    •    Cutthroat",r.enemy_bow,15)
	else:
		text_at("P to start or pause    •    H for combat controls",380,610,680,20,GOLD)
	button("close",Rect2(376,634,145,51),"Cancel",false,17)
	button("duel",Rect2(531,634,201,51),"Duel captain",false,16)
	button("begin",Rect2(742,634,319,51),"Sound the horn",true,18)

func player_bar(note):
	var r=game.raid
	var p=r.player
	var f=r.states[0]
	var hero=r.unit(0)
	var state="Ready"
	if hero.health<=0: state="Down"
	elif p.charging:
		state="Drawing" if f.ranged else "Charging"
		if p.charge>=(r.wind_time(0) if f.ranged else p.CHARGE): state="Release!"
	elif f.guard: state="Blocking"
	elif f.aid>=0: state="First aid"
	elif p.dash_time>0: state="Dodge"
	elif f.cool>0: state="%.1f s"%f.cool
	panel(Rect2(344,697,746,77),INK,GOLD)
	text_at("Edwin",354,724,99,18,LIGHT,DISPLAY)
	text_at("%d HP"%ceili(hero.health),458,724,87,19,IVORY)
	meter(366,734,168,hero.health,REST_COLOR)
	text_at("Stamina   %d"%int(p.stamina),557,724,190,19,GOLD)
	meter(557,734,190,p.stamina,GOLD)
	var weapon=game.gear.NAMES[hero.weapon_id]
	if r.is_archer(0): weapon="Bow   •   %d"%f.ammo if p.can_draw() else "Short blade"
	text_at(weapon,760,724,175,19,IVORY)
	text_at(state,937,724,141,18,LIGHT,DISPLAY)
	var progress=1.0-clampf(f.cool/r.attack_period(0),0,1)
	if p.charging: progress=p.charge/(r.wind_time(0) if f.ranged else p.CHARGE)
	meter(768,734,302,100*progress,LIGHT)
	if not note:
		note="WASD move    •    Left strike    •    Right block    •    Space dodge    •    P pause"
		if hero.health<=0: note="Select a companion, then Ctrl + right-click Edwin to give aid"
	var hit_id=hit(game.cursor)
	if hit_id.begins_with("battle_role/") and not game.orders.open:
		var id=int(hit_id.get_slice("/",1))
		note=r.team.TIPS[r.team.role(id)]+"    •    Click to change role"
	if hit_id.get_slice("/",0) in ["tactic","detachment"] and not game.orders.open:
		var order=int(hit_id.split("/")[-1])
		note=["Close on the nearest enemy","Intercept threats near Edwin","Stay in place and brace with bucklers"][order]
	text_at(note,356,763,722,19,FADED)

func battlefield():
	var r=game.raid
	if game.service.role: commissions.standard(self)
	pins.clear()
	var hovered=r.pick(game.cursor)
	var hero=r.unit(0)
	if hero.health>0:
		var p=r.player
		var tint=REST_COLOR if r.states[0].guard else LIGHT
		var tip=hero.point+p.aim*94
		var side=p.aim.orthogonal()*11
		var base=tip-p.aim*20
		circle_world(hero.point,47,tint,2.4)
		draw_colored_polygon(PackedVector2Array([game.project(tip,4),game.project(base+side,4),game.project(base-side,4)]),tint)
	var ids=range(r.states.size())
	if game.field.active:
		ids=range(r.first_guest)
		for i in game.field.nearby(hero.point,265):
			if i>=r.first_foe and r.unit(i).point.distance_to(hero.point)<265: ids.append(i)
		if hovered>=r.first_foe and hovered not in ids: ids.append(hovered)
	for i in ids:
		var m=r.unit(i)
		var f=r.states[i]
		if r.duel and i>0 and i<r.first_foe: continue
		if m.health<=0:
			if i<r.first_foe:
				var pin=game.project(m.point,57)
				draw_circle(pin,15,INK)
				draw_arc(pin,15,0,TAU,24,RED,1.5,true)
				line(pin-Vector2(8,0),pin+Vector2(8,0),RED,5)
				line(pin-Vector2(0,8),pin+Vector2(0,8),RED,5)
			continue
		if i in game.selected and f.order in [r.team.DEFEND,r.team.RETREAT]:
			circle_world(f.post,30,GOLD)
			jewel(game.project(f.post,8),5,LIGHT)
		var hostile=i>=r.first_foe
		var locked=hostile and game.selected.any(func(j):return r.states[j].lock==i)
		var col=RED if hostile else REST_COLOR
		var p=game.project(m.point,198)
		if game.field.active and i!=0 and not locked and hovered!=i:
			# A full row of rings, quivers and health bars can hide Edwin.
			# Retain attack timing and injuries even in the compact view.
			if hostile or (game.distance>2100 and f.tending<=0 and not f.guard):
				if m.health<r.max_hp(i):
					draw_rect(Rect2(p.x-11,p.y-3,22,5),INK)
					draw_rect(Rect2(p.x-10,p.y-2,20*m.health/r.max_hp(i),3),col)
				if f.wind>0:
					draw_rect(Rect2(p.x-10,p.y+3,20*(1-f.wind/r.wind_time(i)),3),GOLD)
				continue
		if hostile:
			circle_world(m.point,40,LIGHT if hovered==i or locked else CRIMSON,2.7)
		panel(Rect2(p.x-26,p.y-4,52,8),INK,IVORY if locked else Color("141511"))
		draw_rect(Rect2(p.x-24,p.y-2,48*m.health/r.max_hp(i),4),col)
		if not hostile and i>=r.first_guest:
			jewel(p+Vector2(33,0),8 if i==r.first_guest else 5,commissions.BLUE)
		elif not hostile and i>=game.members.size():
			var unit=game.military.soldier(i).unit
			jewel(p+Vector2(33,0),6,muster.COLORS[unit])
		if locked:
			draw_colored_polygon(PackedVector2Array([p+Vector2(-7,-18),p+Vector2(7,-18),p+Vector2(0,-9)]),LIGHT)
		if f.wind>0:
			draw_rect(Rect2(p.x-24,p.y+5,48*(1-f.wind/r.wind_time(i)),3),GOLD)
		if f.tending>0:
			draw_rect(Rect2(p.x-24,p.y+5,48*f.tending/r.game.career.aid_time(i),4),REST_COLOR)
		if f.guard: jewel(p+Vector2(-32,0),5,GOLD)
		if r.is_archer(i):
			var capacity=r.Gear.QUIVER if hostile else game.gear.quiver(i)
			for j in capacity:
				draw_rect(Rect2(p.x-24+48.0*j/capacity,p.y+10,3 if capacity>8 else 4,4),LIGHT if j<f.ammo else INK)
	var hit_labels=[]
	if game.field.active and hero.health>0:
		var head=game.project(hero.point,198)
		hit_labels.append(Rect2(head.x-28,head.y-26,56,33))
	for hit_mark in r.marks:
		if hit_mark.has("impact") and hit_mark.age<0.19:
			var center=game.project(hit_mark.impact,111)
			var t=hit_mark.age/0.19
			for j in 7:
				var ray=Vector2.RIGHT.rotated(j*TAU/7+hit_mark.point.x)
				var distance=(23+j%3*8)*t
				line(center+ray*distance,center+ray*(distance+14*(1-t)),LIGHT if j%2 else GOLD,2.5*(1-t))
		var p=game.project(hit_mark.point,219+hit_mark.age*62)
		var amount=hit_mark.amount
		if game.field.active:
			# Stack simultaneous hits away from heads. Repeated misses at
			# the same point only need one label.
			p.y-=32
			var label_box=Rect2(p.x-27,p.y-19,54,23)
			if amount==0 and hit_labels.any(func(rect): return rect.intersects(label_box)): continue
			while hit_labels.any(func(rect): return rect.intersects(label_box)):
				label_box.position.y-=24
				p.y-=24
			if label_box.position.y<80: continue
			hit_labels.append(label_box)
		var label="-%d"%amount if amount>0 else ("Miss" if amount==0 else "+%d"%(-amount))
		text_at(label,p.x-25,p.y+2,52,22,INK,DISPLAY)
		text_at(label,p.x-26,p.y,52,22,(LIGHT if hit_mark.get("block",false) else RED) if amount>0 else REST_COLOR,DISPLAY)
	if game.field.active:
		if hero.health>0:
			var crown=game.project(hero.point,198)-Vector2(0,16)
			jewel(crown,9,INK)
			jewel(crown,6,LIGHT)
		return hit_labels
	panel(Rect2(26,26,298,88),INK,RED)
	crossed(Vector2(54,54),RED)
	var trail=game.trail
	var field=trail.battle>=0
	if not game.service.role:
		text_at("Duel" if r.duel else ("Road ambush" if field else "Bandit raid"),79,64,230,24,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(("Defend the cart" if trail.at_risk() else "Defeat the patrol") if field else ("Defeat the Captain" if r.duel else "Protect the stockpile"),43,96,263,21,GOLD,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	button("raid",Rect2(26,123,141,38),"Focus   [V]",false,15)
	if not r.duel:
		game.orders.roster(self)
		if game.military.actors: muster.battle(self)
	if not r.duel: button("guard",Rect2(26,170,141,38),"Brace   [Z]",false,15)
	panel(Rect2(344,26,224,88))
	if game.service.role: commissions.objective(self)
	elif r.duel:
		text_at("Single combat",344,61,224,18,GOLD,DISPLAY)
		text_at("No loot at stake",344,91,224,21,IVORY)
	elif field and not trail.at_risk():
		text_at(trail.TITLES[trail.battle],344,61,224,18,GOLD,DISPLAY)
		text_at("Patrol    •    %d standing"%r.count_alive(r.first_foe,r.states.size()),344,91,224,21,IVORY)
	else:
		text_at("Merchant cart" if field else "Stockpile",344,54,224,16,GOLD,DISPLAY)
		text_at("Secure" if r.plunder<=0 else "Looting    %.1f s"%(r.LOOT_TIME-r.plunder),344,81,224,21,REST_COLOR if r.plunder<=0 else RED)
		draw_rect(Rect2(363,91,186,6),Color("303631"))
		draw_rect(Rect2(363,91,186*(1-r.plunder/r.LOOT_TIME),6),REST_COLOR if r.plunder<=0 else RED)
	var enemies=Rect2(876,26,319,88 if r.duel else 114+41*r.foes.size())
	panel(enemies)
	var s=r.skirmish
	var group=s.GROUPS[s.current_group()]
	text_at("Opponent" if r.duel else group,890,52,286,16,RED,DISPLAY)
	for j in r.foes.size():
		var i=r.first_foe+j
		var b=r.unit(i)
		var y=62+j*41
		var row=Rect2(887,y,297,36)
		var active=game.selected.any(func(k):return r.states[k].lock==i)
		if b.health>0 and not r.duel:
			areas["attack/"+str(i)]=row
			if active or row.has_point(game.cursor) or hovered==i:
				panel(row,Color("472622"),RED)
		text_at(r.title(i),897,y+24,115,19,IVORY if b.health>0 else EDGE,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		draw_rect(Rect2(1008,y+16,104,5),Color("422e26"))
		draw_rect(Rect2(1008,y+16,104*b.health/r.max_hp(i),5),RED)
		text_at(str(ceili(b.health)) if b.health>0 else "Out",1119,y+24,53,18,FADED)
	if not r.duel:
		var y=enemies.end.y-74
		var chasing=s.phase==s.CHASE
		var value=s.morale()
		var caption="Fleeing    •    %.1f s"%s.remaining if chasing else "Morale    %d"%value
		text_at(caption,893,y+17,148,19,GOLD,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		meter(1040,y+8,136,100*s.remaining/s.CHASE_TIME if chasing else value,GOLD)
		if chasing: button("stop_chase",Rect2(889,y+29,293,35),"End pursuit",false,15)
		else: button("retreat",Rect2(889,y+29,293,35),"Retreat",false,15)
	areas["raiders"]=enemies

func battle_choice():
	var r=game.raid
	var offer=r.skirmish.phase==r.Skirmish.OFFER
	areas.clear()
	draw_rect(Rect2(0,0,1440,900),Color("05090895"))
	panel(Rect2(350,308,740,276),INK,GOLD)
	crossed(Vector2(720,344),GOLD)
	text_at("The enemy offers surrender" if offer else "Retreat from battle?",370,397,700,30,LIGHT,DISPLAY)
	if offer:
		var n=r.count_alive(r.first_foe,r.states.size())
		var terms="Harland takes the spoils." if game.service.role else "Accept to collect their gear."
		text_at("Morale broken    •    %d standing    •    %s"%[n,terms],370,435,700,22,IVORY)
		text_at("Pursue for eight seconds or let them go. Escapees keep their gear.",370,466,700,21,FADED)
		button("accept",Rect2(383,497,275,52),"Accept surrender",true,17)
		button("pursue",Rect2(670,497,186,52),"Pursue",false,17)
		button("spare",Rect2(868,497,189,52),"Let them go",false,16)
	else:
		var cost="Meals lost at the stockpile    •    %d"%mini(3,game.life.meals)
		if game.fealty.serving: cost="−1 favour. The levy stands down. Provisions are spent."
		elif game.field.siege: cost="Both hosts stand down. Siege provisions stay spent."
		elif game.field.active: cost="Both hosts will stand down. Your camp supplies are safe."
		elif game.service.role: cost="No pay and −1 trust. Your camp supplies are safe."
		elif game.trail.battle>=0:
			cost="The escort will end unpaid." if game.trail.escorting else "The patrol will keep the road."
			cost+=" Regroup at the watchfire."
		text_at(cost,370,435,700,22,IVORY)
		text_at("Injuries remain. The company loses morale and takes no loot.",370,466,700,21,FADED)
		button("stay",Rect2(416,497,300,52),"Stay   [Esc]",true,17)
		button("withdraw",Rect2(728,497,300,52),"Confirm retreat",false,17)
	button("saves",Rect2(635,600,170,38),"Saves   [K]",false,15)

func aftermath():
	var r=game.raid
	var pad=(game.members.size()-4)*73
	var box=Rect2(393-pad,460,654+pad*2,291)
	var tint=GOLD if r.result.ends_with("secured") or r.result in ["Duel won","Meadow won","Thornwatch held","Thornwatch taken",game.service.RESULTS[0]] else RED
	if game.military.report:
		panel(Rect2(box.position.x,407,box.size.x,46),INK,GOLD)
		text_at(game.military.report,box.position.x,438,box.size.x,21,LIGHT)
	panel(box,INK,tint)
	crossed(Vector2(450,532),tint)
	crossed(Vector2(990,532),tint)
	text_at(r.result,448,505 if r.skirmish.summary else 543,544,30,tint,DISPLAY)
	text_at(r.skirmish.summary,410,541,620,22,GOLD)
	text_at(r.report,412,574,616,21,IVORY)
	for i in game.members.size():
		var m=game.members[i]
		var x=415-pad+i*151
		text_at("%s   %d HP"%[game.TITLES[i],ceili(m.health)],x,607,143,19,IVORY)
		meter(x+12,615,119,m.health,REST_COLOR if m.health>=50 else RED)
	if r.result.ends_with(" secured") and r.result!="Pass secured":
		button("continue_road",Rect2(435,642,275,44),"Guard cart" if game.trail.escorting else "North Road",true,16)
	else: button("recover",Rect2(435,642,275,44),"Manage recovery",true,16)
	button("resume",Rect2(730,642,275,44),"Resume   [Space]",false,16)
	if game.field.siege_report:
		text_at(game.field.siege_report,410,723,620,20,field_panel.TEAL)
	elif game.fealty.report:
		text_at(game.fealty.report,410,723,620,20,field_panel.TEAL)
	elif r.result in game.service.RESULTS:
		var status="Reed Guard available to captains" if game.service.trust>=game.service.COMMAND_TRUST else "Earn 2 trust for detachment command"
		text_at("Service   [F3]    •    "+status,410,723,620,19,commissions.BLUE)
	elif game.gear.spoils:
		var loot=game.gear.spoils.map(func(id):return game.gear.NAMES[id])
		text_at("Loot on rack   •   "+"   •   ".join(loot),410-pad,723,620+pad*2,18,GOLD)
	else:
		text_at("Equip your company in Gear   [L]",410,723,620,19,FADED)
	areas["report"]=box

# A separate camera shows the same skinned equipment used in the field.
var fitting
var mannequin
var facing=0.86

func show_outfit(member=-1):
	if fitting==null:
		fitting=SubViewport.new()
		fitting.size=Vector2i(672,688)
		fitting.own_world_3d=true
		fitting.transparent_bg=true
		fitting.msaa_3d=Viewport.MSAA_2X
		add_child(fitting)
		var camera=Camera3D.new()
		camera.projection=Camera3D.PROJECTION_ORTHOGONAL
		camera.size=234
		camera.position=Vector3(0,158,400)
		fitting.add_child(camera)
		camera.look_at(Vector3(0,91,0))
		var env=Environment.new()
		env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
		env.ambient_light_color=Color("c4e0ec")
		env.ambient_light_energy=0.50
		camera.environment=env
		for side in [-1,1]:
			var lamp=DirectionalLight3D.new()
			lamp.rotation_degrees=Vector3(-37,30 if side==1 else -134,0)
			lamp.light_color=Color("ffdeb4") if side==1 else Color("ffe2ac")
			lamp.light_energy=0.82 if side==1 else 1.2
			fitting.add_child(lamp)
	if is_instance_valid(mannequin):
		mannequin.hide()
		mannequin.queue_free()
	mannequin=game.Marcher.new()
	fitting.add_child(mannequin)
	var i=game.gear.who if member<0 else member
	var k=game.gear.kits[i]
	mannequin.setup(game.styles[i],i)
	mannequin.outfit(k.weapon,k.armour,k.shield)
	mannequin.arm(k.weapon,false)
	var pose=game.raid.make_state()
	pose.ranged=k.weapon==3
	if pose.ranged: pose.wind=0.19
	mannequin.battle_pose(pose,0.78)
	turn_outfit(0)

func turn_outfit(step):
	facing+=step*PI/4
	mannequin.rotation.y=facing
	fitting.render_target_update_mode=SubViewport.UPDATE_ONCE

func item_icon(id,p):
	draw_set_transform(p,0,Vector2.ONE)
	match id:
		0,2:
			var dir=Vector2(0.69,-0.72)
			line(-dir*19,dir*14,GOLD,4)
			line(-dir*6-dir.orthogonal()*8,-dir*6+dir.orthogonal()*8,LIGHT,4)
			line(-dir*4,dir*(21 if id==0 else 12),Color("c7d8dc"),6)
			jewel(-dir*18,3.7,GOLD)
		1:
			line(Vector2(-12,16),Vector2(9,-15),GOLD,4)
			draw_colored_polygon(PackedVector2Array([Vector2(0,-16),Vector2(9,-12),Vector2(18,-8),Vector2(14,4),Vector2(6,-2),Vector2(3,-7),Vector2(-4,-10)]),Color("acbdc2"))
			line(Vector2(18,-8),Vector2(14,4),IVORY,3)
		3:
			draw_arc(Vector2(-10,8),22,-1.65,0.12,14,GOLD,3,true)
			line(Vector2(-12,-14),Vector2(12,11),FADED,1.6)
			line(Vector2(-14,14),Vector2(14,-14),IVORY,2)
			jewel(Vector2(14,-14),4,IVORY)
		4:
			draw_circle(Vector2.ZERO,16,GOLD)
			draw_circle(Vector2.ZERO,14,Color("215450"))
			for a in [Vector2.UP,Vector2.RIGHT]: line(-a*13,a*13,LIGHT,2)
			draw_circle(Vector2.ZERO,6,EDGE)
			draw_circle(Vector2.ZERO,4,IVORY)
		5,6:
			var c=Color("b06e47") if id==5 else Color("8da2af")
			draw_colored_polygon(PackedVector2Array([Vector2(-12,15),Vector2(-10,-5),Vector2(-18,-3),Vector2(-16,-12),Vector2(-6,-16),Vector2(0,-9),Vector2(6,-16),Vector2(16,-12),Vector2(18,-3),Vector2(10,-5),Vector2(12,15)]),c)
			for j in 4: line(Vector2(-8,-5+4*j),Vector2(8,-5+4*j),c.darkened(0.4),1.6)
			line(Vector2(-11,10),Vector2(11,10),GOLD,3)
	draw_set_transform(Vector2.ZERO)

func armoury_panel():
	var a=game.gear
	var k=a.kits[a.who]
	draw_rect(Rect2(0,0,1440,900),Color("050b0ac8"))
	panel(Rect2(91,63,1258,774),Color("101915"),GOLD)
	draw_rect(Rect2(99,71,1242,758),Color("5a5138"),false,1)
	crossed(Vector2(152,117),GOLD)
	text_at("Company armoury",190,131,580,34,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	for j in 2:
		var x=917+167*j
		icon(j,Vector2(x,118),1.2)
		text_at("%d "%game.work.stock[j]+["timber","stone"][j],x+25,126,112,22,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	button("close",Rect2(1262,96,48,43),"X",false,17)
	var span=1196.0/game.members.size()
	for i in game.members.size():
		var x=128+i*span
		var spec=a.kits[i]
		var rect=Rect2(x,164,span-12,78)
		areas["inspect/"+str(i)]=rect
		var selected=a.who==i
		panel(rect,Color("313628") if selected else Color("18241f"),LIGHT if selected or rect.has_point(game.cursor) else Color("4f503d"))
		draw_texture_rect(portraits[i].get_texture(),Rect2(x+5,169,68,68),false)
		text_at(game.TITLES[i],x+77,195,span-93,18,LIGHT if selected else IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(a.NAMES[spec.weapon],x+77,222,span-92,17,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if selected: jewel(Vector2(x+span-28,176),5,GOLD)
	var center=Vector2(304,479)
	panel(Rect2(128,264,352,464),Color("192824"),EDGE)
	for ring in 5: draw_circle(center,161-20*ring,Color("284039").lightened(0.028*ring))
	draw_arc(center,162,0,TAU,80,EDGE,1,true)
	for j in 32:
		var d=Vector2.RIGHT.rotated(j*TAU/32)
		line(center+d*153,center+d*159,EDGE,1)
	text_at(game.TITLES[a.who],143,303,322,23,LIGHT,DISPLAY)
	draw_set_transform(Vector2(303,606),0,Vector2(1,0.22))
	draw_circle(Vector2.ZERO,76,Color("071310a5"))
	draw_set_transform(Vector2.ZERO)
	draw_texture_rect(fitting.get_texture(),Rect2(136,303,336,344),false)
	button("spin_kit/-1",Rect2(142,581,42,37),"<",false,21)
	button("spin_kit/1",Rect2(424,581,42,37),">",false,21)
	text_at(a.NAMES[k.weapon]+("  +  Buckler" if k.shield else ""),134,662,340,21,IVORY)
	text_at("%d damage   •   %d%% armour"%[a.personal_damage(a.who,k.weapon),a.reduction(a.who)],134,695,340,20,GOLD)
	for col in [["Equipment",510,200],["Pack",723,66],["Rack",794,64],["Loadout",862,124],["Return",987,90],["Materials",1087,116],["Make",1212,92]]:
		text_at(col[0],col[1],288,col[2],15,GOLD,DISPLAY)
	for id in 7:
		var y=304+61*id
		var on=a.equipped(k,id)
		if on: draw_rect(Rect2(500,y,807,60),Color("20362e"))
		line(Vector2(500,y),Vector2(1306,y),Color("445044"))
		item_icon(id,Vector2(527,y+30))
		text_at(a.NAMES[id],558,y+25,168,21,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		var stats=a.STATS[id]
		if id<4 and a.personal_damage(a.who,id)>a.DAMAGE[id]: stats=stats.replace(str(a.DAMAGE[id])+" damage",str(a.personal_damage(a.who,id))+" damage")
		if id==a.BOW: stats="%d damage   •   %d arrows"%[a.personal_damage(a.who,id),a.quiver(a.who)]
		if id>=5 and game.village.upgrades[2]: stats=["23% protection","38% protection"][id-5]
		text_at(stats,558,y+47,175,16,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(str(k.bag[id]),723,y+38,66,22,LIGHT if k.bag[id] else Color("838671"))
		text_at(str(a.rack[id]),794,y+38,64,22,REST_COLOR if a.rack[id] else Color("838671"))
		if on: text_at("Equipped",860,y+37,128,15,REST_COLOR,DISPLAY)
		elif id==4 and k.weapon==3: text_at("Two hands",860,y+37,128,17,FADED)
		elif k.bag[id] or a.rack[id]:
			button("wear/"+str(id),Rect2(867,y+11,114,39),"Equip" if k.bag[id] else "Take",false,14)
		else: text_at("—",862,y+37,124,19,EDGE)
		if k.bag[id] and not (id<4 and on):
			button("store/"+str(id),Rect2(996,y+11,72,39),"Rack",false,13)
		var afford=true
		for j in 2:
			var cost=a.cost_for(id)[j]
			icon(j,Vector2(1100+j*56,y+29),0.81)
			text_at(str(cost),1111+j*56,y+37,33,20,IVORY if game.work.stock[j]>=cost else RED)
			if game.work.stock[j]<cost: afford=false
		button("craft/"+str(id),Rect2(1213,y+11,91,39),"Craft",afford,14)
	line(Vector2(128,750),Vector2(1308,750))
	text_at(a.note if a.note else "The highlighted companion earns Smithing XP for crafting. Finished gear goes on the shared rack.",139,793,1161,22,LIGHT if a.note else FADED)

func expanded_roster():
	var span=752.0/game.members.size()
	for i in game.members.size():
		var m=game.members[i]
		var x=344+i*span
		var r=Rect2(x,789,span-6,88)
		var selected=i in game.selected
		var col=LIGHT if selected else EDGE
		areas["unit/"+str(i)]=r
		panel(r,Color("27281ff7") if selected else INK,LIGHT if r.has_point(game.cursor) else col)
		draw_texture_rect(portraits[i].get_texture(),Rect2(x+3,794,46,46),false)
		badge(i,x+10,801)
		text_at(game.TITLES[i],x+47,811,span-56,14,IVORY,DISPLAY)
		var duty=game.work.title(m)
		if game.raid.active: duty=game.raid.status(i)
		if not duty: duty="Moving" if m.targets else ("On duty" if m.role else "Idle")
		text_at(duty,x+4,855,span-14,17,FADED)
		var info="%d HP"%ceili(m.health) if game.raid.active or m.health<100 else "%d / 4"%m.load_count()
		text_at(info,x+47,834,span-56,16,RED if m.health<50 else GOLD)
		if game.raid.active:
			meter(x+6,864,span-18,m.health,REST_COLOR)
		else:
			meter(x+6,864,span/2-12,m.satiety,GOLD)
			meter(x+span/2,864,span/2-12,m.energy,REST_COLOR)
		if selected: jewel(Vector2(x+span/2-3,789),5,LIGHT)

const SILVER=Color("d3e0e2")
func coin(p,r=10.0):
	draw_circle(p+Vector2(0,2),r,Color("55636a"))
	draw_circle(p,r,SILVER)
	draw_circle(p,r*0.81,Color("849599"))
	draw_circle(p,r*0.68,Color("b9c9cd"))
	jewel(p,r*0.50,Color("52656c"))
	jewel(p,r*0.26,IVORY)

func market_shortcut():
	var m=game.market
	if game.work.panel in ["jobs","production"]:
		button("production",Rect2(26,264,174,38),"Production [Y]",game.work.panel=="production",15)
		return
	if game.work.panel in ["","build"] and game.work.recipe<0:
		button("production",Rect2(26,359,298,38),"Production   [Y]",false,16)
	button("market",Rect2(26,265,298,38),"",false)
	text_at("Market  [M]",31,290,145,15,IVORY,DISPLAY)
	coin(Vector2(200,283),9)
	text_at(str(m.silver),212,290,50,19,SILVER)
	draw_circle(Vector2(301,284),5,REST_COLOR if m.is_open() else EDGE)
	if game.work.panel or game.work.recipe>=0: return
	button("military",Rect2(26,405,298,38),"Military company   [F2]",false,15)
	button("service",Rect2(26,451,298,38),"Mercenary service   [F3]",false,15)
	button("field",Rect2(26,497,298,38),"Battles & sieges  [F4]",false,14)
	var c=game.career
	var available=0
	var ready=[]
	for i in c.records.size():
		available+=c.points(c.records[i])
		if c.records[i].story==c.Stories.READY: ready.append(i)
	button("records",Rect2(26,312,180 if ready else 298,39),"Records   [P]"+("   +%d"%available if available else ""),available>0,16)
	if ready:
		button("stories/"+str(ready[0]),Rect2(211,312,113,39),"Stories  %d"%ready.size(),true,15)
	if c.notice and c.notice_until>game.clock and not game.raid.debrief:
		panel(Rect2(353,672,734,39),INK,GOLD)
		text_at(c.notice,353,698,734,20,LIGHT)
	var p=game.project(m.location(),342 if m.stall else 198)
	if not Rect2(32,166,1375,516).has_point(p) or (p.x<352 and p.y<501) or (p.x>1180 and p.y<245): return
	if not m.is_open() and not m.stall: return
	areas["market/pin"]=Rect2(p-Vector2(22,22),Vector2(44,44))
	draw_circle(p,20,INK)
	draw_arc(p,20,0,TAU,32,LIGHT if p.distance_to(game.cursor)<22 else GOLD,1.5,true)
	coin(p,11)
	jewel(p+Vector2(0,19),4,GOLD)

var visitors={}
func visitor(id):
	if visitors.has(id): return visitors[id].get_texture()
	var vp=SubViewport.new()
	vp.size=Vector2i(476,476)
	vp.own_world_3d=true
	vp.transparent_bg=true
	vp.msaa_3d=Viewport.MSAA_2X
	vp.render_target_update_mode=SubViewport.UPDATE_ONCE
	add_child(vp)
	visitors[id]=vp
	var m=game.market
	var figure=preload("res://figure.gd").new()
	vp.add_child(figure)
	var style=game.village.style(id-5) if id>=5 else (m.TRADERS[id] if id<2 else m.RECRUITS[id-2])
	figure.build(m.Figure.DEFAULT.merged(style,true))
	figure.rotation.y=0.40
	var camera=Camera3D.new()
	vp.add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=108
	camera.position=Vector3(0,135,256)
	var env=Environment.new()
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("e8eefb")
	env.ambient_light_energy=0.55
	camera.environment=env
	for sign_x in [-1,1]:
		var lamp=DirectionalLight3D.new()
		lamp.rotation_degrees=Vector3(-27,33 if sign_x==1 else -128,0)
		lamp.light_color=Color("ffe1be") if sign_x==1 else Color("ffc688")
		lamp.light_energy=0.85
		vp.add_child(lamp)
	return vp.get_texture()

func market_panel():
	areas.clear()
	var m=game.market
	var live=m.is_open()
	draw_rect(Rect2(0,0,1440,900),Color("030a09cd"))
	panel(Rect2(92,63,1256,774),Color("111b18"),GOLD)
	draw_rect(Rect2(100,71,1240,758),Color("665438"),false,1)
	text_at("Briarwood market",133,131,613,35,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	text_at(game.life.stamp(),752,124,209,22,FADED)
	coin(Vector2(1021,117),15)
	text_at("%d silver"%m.silver,1050,126,202,24,SILVER,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	button("close",Rect2(1260,96,48,43),"X",false,17)
	var base=Color("1d3834") if m.vendor==0 else Color("263344")
	panel(Rect2(129,164,315,568),base.darkened(0.35),EDGE)
	draw_rect(Rect2(130,165,313,248),base)
	for j in 4: draw_circle(Vector2(286,302),110-j*18,base.lightened(0.038+j*0.024))
	draw_arc(Vector2(286,302),112,0,TAU,80,EDGE,1,true)
	decorate_stand(130,165,313)
	draw_texture_rect(visitor(m.vendor),Rect2(166,172,242,242),false)
	line(Vector2(129,414),Vector2(444,414))
	text_at(m.VISITORS[m.vendor],133,453,306,24,LIGHT,DISPLAY)
	text_at(["Provisioner","Ironmonger"][m.vendor],133,480,306,20,FADED)
	coin(Vector2(199,511),10)
	text_at("Purse   %d silver"%m.funds,213,518,166,20,SILVER)
	line(Vector2(155,543),Vector2(416,543))
	var hours="Open until %02d:00"%m.closing() if live else "Returns at 08:00"
	text_at(hours,134,578,306,21,REST_COLOR if live else RED,DISPLAY)
	if m.stall:
		text_at("Marketplace prices",135,612,304,21,GOLD)
		text_at("Save on purchases and earn more.",135,636,304,18,FADED)
	else:
		text_at("Build a marketplace for better",135,612,304,20,FADED)
		text_at("prices and longer visits.",135,636,304,20,FADED)
	button("market_focus",Rect2(153,664,265,45),"View marketplace" if m.stall else "View roadside stop",false,15)
	for j in 4:
		var tab=[0,3,1,2][j]
		button("shop/"+str(tab),Rect2([473,656,870,1101][j],164,[174,205,222,207][j],51),["Trade","Workshops","Contracts","Recruit"][j],m.tab==tab,17)
	match m.tab:
		0,3: trade_rows(m,live)
		1: order_rows(m,live)
		2: recruit_rows(m,live)
	line(Vector2(129,753),Vector2(1308,753))
	var hint=["Equipment trades use the shared rack. Return personal gear in the armoury first.","Orders draw from camp storage. The buyer pays the full reward on delivery.","New recruits join permanently with their own gear. Build enough beds for everyone.","Shift-click to trade five. Available stock excludes ingredients reserved by workers."][m.tab]
	if not live: hint="The market is closed. The next visit starts at 08:00."
	text_at(m.note if m.note else hint,133,797,1175,22,LIGHT if m.note else FADED)

func decorate_stand(x,y,w):
	for j in 11:
		var dx=x+j*w/11.0
		var tint=Color("367369") if j%2 else Color("dbc186")
		draw_rect(Rect2(dx,y,w/11.0+0.6,18),tint)
		draw_colored_polygon(PackedVector2Array([Vector2(dx,y+18),Vector2(dx+w/22.0,y+28),Vector2(dx+w/11.0,y+18)]),tint.darkened(0.10))

func trade_icon(m,id,x,y):
	if id<m.PRODUCE:
		if id<3: icon([0,1,5][id],Vector2(x,y),1.06)
		else: item_icon(id-3,Vector2(x,y))
	elif id<m.REFINED: production_panel.icon(self,id-m.PRODUCE,x,y)
	else:
		works.h=self
		works.material(id-m.REFINED,Vector2(x,y))

func trade_rows(m,live):
	var workshop=m.tab==3
	var wanted=m.demand(m.visit)[1]
	var start=m.PRODUCE if workshop else 0
	var count=m.goods.size()-start if workshop else m.PRODUCE
	for c in [["Goods",504,163],["Available" if workshop else "In camp",706,110],["Trader",828,104],["Buy",967,150],["Sell",1141,148]]:
		text_at(c[0],c[1],251,c[2],16,GOLD,DISPLAY)
	for row in count:
		var i=start+row
		var y=265+row*47
		if i==wanted:
			draw_rect(Rect2(473,y,835,46),Color("433827"))
			jewel(Vector2(483,y+23),5,GOLD)
		elif row%2==0: draw_rect(Rect2(473,y,835,46),Color("1a2924"))
		trade_icon(m,i,507,y+23)
		text_at(m.label(i),545,y+30,185,22,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(str(m.available(i)),706,y+30,110,22,LIGHT if m.available(i) else EDGE)
		text_at(str(m.goods[i]),828,y+30,104,22,FADED)
		for j in 2:
			var price=m.price(i,j==0)
			var ok=live and ((m.goods[i]>0 and m.silver>=price) if j==0 else (m.available(i)>0 and m.funds>=price))
			var rect=Rect2(967+174*j,y+5,150,36)
			var hot=rect.has_point(game.cursor)
			areas[("buy/" if j==0 else "sell/")+str(i)]=rect
			panel(rect,Color("354238") if hot else (Color("23382f") if ok else INK),LIGHT if hot else (EDGE if ok else Color("3d4a40")))
			text_at(("Buy" if j==0 else "Sell"),rect.position.x+8,y+29,65,15,IVORY if ok else Color("86918a"),DISPLAY)
			coin(Vector2(rect.position.x+90,y+23),8)
			text_at(str(price),rect.position.x+103,y+30,38,20,SILVER if ok else Color("86918a"))

	if workshop:
		panel(Rect2(473,658,835,74),Color("292d22"),EDGE)
		jewel(Vector2(505,695),7,GOLD)
		text_at("In demand   •   "+m.label(wanted),532,689,480,20,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at("Worth 1 extra silver today. Tomorrow’s buyer wants "+m.label(m.demand(m.visit+1)[1]).to_lower()+".",532,714,576,19,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		button("shop/1",Rect2(1110,675,177,40),"View orders",false,15)

func order_rows(m,live):
	text_at("Supply orders",474,258,460,23,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	text_at("Due today at %02d:00"%m.closing(),924,258,380,21,GOLD,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in m.orders.size():
		var y=288+i*153
		var job=m.contract(i)
		var count=m.available(job[1])
		panel(Rect2(473,y,835,143),Color("1c2b25") if i!=2 else Color("302e22"),EDGE)
		draw_circle(Vector2(540,y+70),38,INK)
		draw_arc(Vector2(540,y+70),38,0,TAU,48,EDGE,2)
		trade_icon(m,job[1],540,y+70)
		text_at(job[0],605,y+38,400,22,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at("Deliver %d × %s"%[job[2],m.label(job[1])],605,y+71,395,22,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		text_at("%d / %d available"%[count,job[2]],605,y+103,381,19,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		meter(605,y+116,332,minf(100,count*100.0/job[2]),REST_COLOR)
		coin(Vector2(1092,y+39),12)
		text_at("%d silver"%job[3],1102,y+47,158,22,SILVER,DISPLAY)
		var state=m.orders[i]
		if live and state<2:
			button(("sign/" if state==0 else "deliver/")+str(i),Rect2(1033,y+79,243,56),"Accept order" if state==0 else "Deliver",state==1,16)
		else:
			text_at("Paid" if state==2 else ("Expired" if state==3 else "Closed"),1033,y+111,243,21,REST_COLOR if state==2 else FADED,DISPLAY)

func recruit_rows(m,live):
	text_at("Available for hire",474,265,498,24,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	var beds=game.life.capacity()
	text_at("%d / 6 companions    •    %d %s"%[game.members.size(),beds,"bed" if beds==1 else "beds"],922,265,382,21,GOLD,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 2:
		var y=294+i*220
		panel(Rect2(473,y,835,198),Color("1c2b25"),EDGE)
		draw_rect(Rect2(474,y+1,190,196),Color("36483a") if not i else Color("4a3a2c"))
		draw_texture_rect(visitor(i+2),Rect2(474,y+7,190,190),false)
		text_at(m.NAMES[i],690,y+52,316,26,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(["Woodland archer","Armoured axeman"][i],690,y+86,319,21,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		for j in 2:
			var id=[[3,5],[1,6]][i][j]
			item_icon(id,Vector2(711+j*167,y+138))
			text_at(game.gear.NAMES[id],736+j*167,y+145,130,18,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if i in m.hires or game.members.size()>=6:
			text_at("Recruited" if i in m.hires else "Company full",1036,y+105,243,20,REST_COLOR,DISPLAY)
		else:
			coin(Vector2(1092,y+60),12)
			text_at("%d silver"%m.FEE[i],1102,y+69,158,22,SILVER,DISPLAY)
			var confirm=m.pending==i
			if live:
				button(("confirm_hire/" if confirm else "hire/")+str(i),Rect2(1047,y+104,225,51),"Confirm hire" if confirm else "Hire",confirm,16)
			else: text_at("Closed",1047,y+140,225,19,FADED,DISPLAY)

# Map the persistent discovery texture onto the ground plane. Camera movement
# never reveals terrain. Only the company's footsteps update the texture.
func shroud():
	var t=game.trail
	var origin=game.project(t.ORIGIN)
	draw_set_transform_matrix(Transform2D(game.project(t.ORIGIN+Vector2(t.STEP,0))-origin,game.project(t.ORIGIN+Vector2(0,t.STEP))-origin,origin))
	draw_texture(t.fog,Vector2.ZERO)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func north_map():
	var t=game.trail
	draw_rect(MAP,Color("414a33"))
	var mid=MAP.get_center().x
	line(Vector2(mid,MAP.position.y),Vector2(mid,MAP.end.y),Color("957347"),18)
	for p in game.canopies:
		var pos=to_map(Vector2(p.get_aabb().get_center().x,p.get_aabb().get_center().z))
		if MAP.grow(-3).has_point(pos): draw_circle(pos,3.1,Color("1b3026"))
	var source=Rect2((from_map(MAP.position)-t.ORIGIN)/t.STEP,MAP.size*(game.nav.LIMIT/84.0)/t.STEP)
	source=source.intersection(Rect2(Vector2.ZERO,Vector2(t.SIZE)))
	draw_texture_rect_region(t.fog,Rect2(to_map(t.ORIGIN+source.position*t.STEP),source.size*t.STEP*(84.0/game.nav.LIMIT)),source)
	if game.village.visited:
		for rect in game.nav.solids:
			if rect.position.y> -5900 or rect.size.x<120: continue
			var mark=Rect2(to_map(rect.position),rect.size*(84.0/game.nav.LIMIT)).intersection(MAP)
			if mark.has_area(): draw_rect(mark,Color("966543"))
		var square=to_map(game.village.SQUARE)
		if MAP.grow(-6).has_point(square): jewel(square,5,GOLD)
	for j in 3:
		var p=to_map(t.CHESTS[j])
		if t.charted[j] and MAP.grow(-5).has_point(p): jewel(p,5,EDGE if t.opened[j] else LIGHT)
	for b in game.raid.foes+t.bands[0]+t.bands[1]:
		if b.visible and b.health>0 and MAP.grow(-5).has_point(to_map(b.point)): jewel(to_map(b.point),4,RED)
	var lo=MAP.position+Vector2.ONE*4
	var hi=MAP.end-Vector2.ONE*4
	if t.escorting: jewel(to_map(t.cart_point()).clamp(lo,hi),6,REST_COLOR)
	for m in game.members:
		var p=to_map(m.point).clamp(lo,hi)
		draw_circle(p,3.8,INK)
		draw_circle(p,2.6,LIGHT)
	var corners=PackedVector2Array()
	for corner in [Vector2(0,0),Vector2(1440,0),Vector2(1440,900),Vector2(0,900),Vector2(0,0)]:
		corners.append(to_map(game.ground_point(corner)).clamp(lo,hi))
	draw_polyline(corners,Color("ffe7c9aa"),1.1,true)
	draw_rect(MAP,EDGE,false,1)
	text_at("N",1309,44,24,14,LIGHT,DISPLAY)

func trail_marks():
	var t=game.trail
	if t.escorting:
		var p=game.project(t.cart_point(),263)
		jewel(p,15,INK)
		jewel(p,11,REST_COLOR)
		jewel(p,7,INK)
		jewel(p,4,IVORY)
	if game.raid.active or game.work.panel or game.work.recipe>=0 or game.raid.debrief: return
	for band in t.bands:
		for b in band:
			if b.visible:
				var p=game.project(b.point,208)
				jewel(p,10,INK)
				jewel(p,7,RED)
	for i in 3:
		if not t.charted[i] or t.opened[i]: continue
		var p=game.project(t.CHESTS[i],123)
		var guarded=i<2 and not t.cleared[i]
		if not Rect2(340,165,830,543).has_point(p): continue
		var r=Rect2(p-Vector2(77,16),Vector2(154,33))
		button("march/"+str(i),r,"Guarded" if guarded else "Claim cache",true,14)
		jewel(p+Vector2.DOWN*21,5,RED if guarded else GOLD)

func trail_shortcuts():
	var t=game.trail
	button("trail",Rect2(1229,223,184,41),"North Road   [N]",true,15)
	button("village",Rect2(1229,272,184,36),"Northgate   [U]",game.village.local,14)
	if game.village.local: resident_pins()
	if game.focus.y< -900 or t.escorting or t.follow:
		button("track",Rect2(1229,438 if t.escorting else 316,184,36),"Follow party",t.follow,14)
	if not t.escorting: return
	panel(Rect2(1229,316,184,113))
	text_at("Northgate" if t.legs==0 else "Briarwood",1230,342,182,16,LIGHT,DISPLAY)
	var waiting=not t.close_to(t.cart_point(),385)
	text_at("Waiting for guards" if waiting else "Cart guarded",1230,368,182,19,GOLD if waiting else REST_COLOR)
	var done=absf(t.cart_z-(t.START.y if t.legs==0 else t.GATE.y))/absf(t.START.y-t.GATE.y)
	draw_rect(Rect2(1243,376,156,4),EDGE)
	draw_rect(Rect2(1243,376,156*done,4),REST_COLOR)
	button("escort",Rect2(1238,388,166,33),"Regroup" if waiting else "Guard cart",false,14)

func chart_point(p):
	return Vector2(413,608)+p*0.066

func atlas():
	var t=game.trail
	var sheet=Rect2(241,94,344,698)
	panel(sheet,Color("394638"),GOLD)
	draw_rect(sheet.grow(-7),EDGE,false,1)
	var rng=RandomNumberGenerator.new()
	rng.seed=912
	for j in 350:
		var p=Vector2(rng.randf_range(263,562),rng.randf_range(120,764))
		if absf(p.x-413)<28: continue
		var h=rng.randf_range(3,10)
		var c=Color("253b30") if j%3 else Color("48523a")
		draw_colored_polygon(PackedVector2Array([p+Vector2(-h,h),p+Vector2(0,-h),p+Vector2(h,h)]),c)
	for j in 42:
		var a=Vector2(413+sin(j*0.81)*5,147+j*14)
		var b=Vector2(413+sin((j+1)*0.81)*5,147+(j+1)*14)
		line(a,b,Color("816248"),14)
		line(a,b,Color("a98556"),10)
	var north=Rect2(251,105,324,650)
	var region=Rect2(((north.position-Vector2(413,608))/0.066-t.ORIGIN)/t.STEP,north.size/(0.066*t.STEP))
	region=region.intersection(Rect2(Vector2.ZERO,Vector2(t.SIZE)))
	draw_texture_rect_region(t.fog,Rect2(chart_point(t.ORIGIN+region.position*t.STEP),region.size*t.STEP*0.066),region)
	for i in 3:
		if not t.charted[i] and not (i==2 and game.village.rumour): continue
		var p=chart_point(t.CHESTS[i])
		jewel(p,11,INK)
		jewel(p,8,EDGE if t.opened[i] else LIGHT)
		text_at(t.TITLES[i],p.x-69,p.y+30,138,17,IVORY)
	for i in 2:
		var p=chart_point([game.village.SQUARE,game.Road.CAMP][i])
		jewel(p,11,INK)
		jewel(p,8,GOLD)
		jewel(p,4,INK)
		var x=332 if i==0 else 401
		var y=123 if i==0 else 650
		text_at(["Northgate","Briarwood"][i],x,y+12,162,18,LIGHT,DISPLAY)
	for m in game.members:
		var p=chart_point(m.point)
		draw_circle(p,5,INK)
		draw_circle(p,3,IVORY)
	if t.escorting: jewel(chart_point(t.cart_point()),7,REST_COLOR)
	var compass=Vector2(295,691)
	draw_arc(compass,28,0,TAU,32,EDGE,1.5,true)
	for j in 8:
		var v=Vector2.UP.rotated(j*PI/4)
		draw_colored_polygon(PackedVector2Array([compass-v.orthogonal()*5,compass+v*(38 if j%2==0 else 18),compass+v.orthogonal()*5]),GOLD if j==0 else EDGE)
	jewel(compass,5,INK)
	text_at("N",275,647,40,16,LIGHT,DISPLAY)
	text_at("The Briarwood Pass",261,770,305,17,GOLD,DISPLAY)

func journal():
	var t=game.trail
	draw_rect(Rect2(0,0,1440,900),Color("050a09b8"))
	panel(Rect2(209,62,1022,762),INK,GOLD)
	atlas()
	button("close",Rect2(1160,90,42,40),"×",false,22)
	text_at("The North Road",624,136,530,34,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	text_at("Expedition journal    •    "+game.life.stamp(),625,170,540,22,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	line(Vector2(625,189),Vector2(1194,189))
	var title=["A cart for Northgate","The return cargo","Trade route secured"][t.legs]
	text_at(title,625,228,400,22,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	if t.legs<2:
		coin(Vector2(1066,221),10)
		text_at("%d silver"%t.TOLLS[t.legs],1081,229,110,21,GOLD)
	var copy=[
		["Walk with Edric to the northern gate. His cart waits if you","fall behind. Protect the cargo when the patrol attacks."],
		["Bring Edric back to the pass with his cargo. Stay near the","green diamond to keep the cart moving."],
		["Edric is home. Both deliveries are paid. Seek out the","remaining caches or return to your watchfire."]][t.legs]
	for i in 2: text_at(copy[i],625,264+26*i,569,22,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	if t.legs<2:
		button("escort",Rect2(625,311,300,46),"Continue escort" if t.escorting else "Accept and march",true,16)
		button("scout/5",Rect2(938,311,254,46),"View cart" if t.escorting else "View departure",false,15)
	else: button("scout/4",Rect2(625,311,566,46),"View camp",true)
	text_at("Field discoveries",625,412,380,21,GOLD,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	text_at("%d / 3 recovered"%t.opened.count(true),986,412,205,21,FADED,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	for i in 3:
		var y=430+i*68
		var known=t.charted[i] or (i==2 and game.village.rumour)
		panel(Rect2(625,y,567,60),Color("1d2a24"),Color("495143"))
		var guarded=i<2 and not t.cleared[i]
		jewel(Vector2(652,y+29),9,(RED if guarded else GOLD) if known else EDGE)
		jewel(Vector2(652,y+29),5,INK)
		text_at(t.TITLES[i] if known else ["Western smoke","Eastern smoke","Between the camps"][i],676,y+25,304,18,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		var status="Uncharted    •    "+["West of the lower bend","East of the upper bend","Search the western woods"][i]
		if known: status="Recovered" if t.opened[i] else ("Patrol nearby" if guarded else "%d silver and 2 meals"%t.PAY[i])
		text_at(status,676,y+48,362,18,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if i==2 and game.village.rumour and not t.charted[i]: status="Rumour from the Rowan Inn"
		if known: button("march/"+str(i),Rect2(1047,y+10,130,40),"March",false,15)
	line(Vector2(625,651),Vector2(1192,651))
	text_at("March orders select everyone and switch duties to Manual.",620,686,582,21,FADED)
	button("march/3",Rect2(625,716,177,49),"Scout north",false,15)
	button("march/7",Rect2(813,716,185,49),"Enter village",true,15)
	button("march/4",Rect2(1010,716,182,49),"March home",false,15)

func resident_pins():
	var v=game.village
	for i in 4:
		var m=v.people[i]
		if not m.visible or not v.available(i): continue
		var p=game.project(m.point,222)
		if not Rect2(389,153,763,529).has_point(p): continue
		var r=Rect2(p-Vector2(64,15),Vector2(128,31))
		button("village/"+str(i),r,v.VENUES[i],false,14)
		jewel(p+Vector2.DOWN*20,5,GOLD if v.available(i) else EDGE)

func village_panel():
	var v=game.village
	var k=v.tab
	var open=v.available(k)
	draw_rect(Rect2(0,0,1440,900),Color("040b0cba"))
	panel(Rect2(118,65,1204,770),Color("101b18"),GOLD)
	draw_rect(Rect2(126,73,1188,754),Color("534d36"),false,1)
	jewel(Vector2(177,126),20,GOLD)
	jewel(Vector2(177,126),16,Color("21463b"))
	jewel(Vector2(177,126),7,LIGHT)
	text_at("Northgate",215,139,365,36,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	text_at(game.life.stamp(),664,133,250,23,FADED)
	coin(Vector2(1024,124),13)
	text_at("%d silver"%game.market.silver,1050,133,155,21,SILVER,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	button("close",Rect2(1232,99,48,47),"×",false,23)
	for j in 4:
		button("town/page/"+str(j),Rect2(162+282*j,173,272,51),v.VENUES[j],k==j,19)
	panel(Rect2(162,247,305,478),Color("1a302a"))
	decorate_stand(162,247,305)
	var center=Vector2(315,393)
	for ring in 6: draw_circle(center,115-ring*16,Color("243d35").lightened(0.019*ring))
	draw_arc(center,116,0,TAU,72,EDGE,2,true)
	draw_texture_rect(visitor(5+k),Rect2(195,275,240,240),false)
	line(Vector2(185,515),Vector2(442,515))
	text_at(v.NAMES[k],172,553,285,26,LIGHT,DISPLAY)
	text_at(v.ROLES[k],172,581,285,22,FADED)
	var hours=v.HOURS[k]
	text_at("%02d:00  –  %02d:00"%hours,172,617,285,22,GOLD)
	if open:
		button("town/lore",Rect2(175,633,279,37),"Back" if v.story==-2 else v.LORE[k][0],v.story==-2,13)
	button("town/view" if v.local else "town/go",Rect2(175,677,279,37),"View square" if v.local else "March to village",true,16)
	var speech=[
		["A road is only as safe as its last bend.","Help us and the town will remember your name."],
		["There’s room by the fire. My regulars know these woods","and some of them are looking for work."],
		["Pay for the pattern once. I’ll fit every matching piece","in your company, even gear you pick up later."],
		["I restock each night. I have %d silver to spend today."%v.purse,"I can take supplies from your stores or spare gear from the rack."]][k]
	if k==0 and v.story>=0: speech=v.LINES[v.story]
	elif k==0 and v.reputation==3: speech=["We can hear the carts again, even after sundown.","You’ve earned a place at our table."]
	elif k==1 and v.story==0: speech=["A carter left a chest in the western woods between the camps.","I’ve marked the spot in your journal. Find it with N."]
	if v.story==-2: speech=v.LORE[k].slice(1)
	if not v.local:
		speech=["Send a companion through the gate to visit Northgate.","March orders take everyone and set camp duties to Manual."]
	elif not open:
		speech=["Closed for the day. Come back at %02d:00."%hours[0],"Close this panel to let time pass."]
	for i in 2: text_at(speech[i],504,282+i*30,768,24,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	line(Vector2(503,340),Vector2(1272,340))
	if not open and k==0 and v.visited:
		village_jobs(v,false)
	elif not open:
		village_status(v)
	elif k==0: village_jobs(v)
	elif k==1: village_inn(v)
	elif k==2: village_forge(v)
	else: village_goods(v)
	line(Vector2(163,748),Vector2(1274,748))
	for j in 3:
		var p=Vector2(181+j*26,783)
		jewel(p,10,GOLD if j<v.reputation else EDGE)
		jewel(p,6,Color("327763") if j<v.reputation else INK)
	text_at(v.rank_title(),263,791,213,19,GOLD,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	var footer=["Complete village jobs to earn trust and better prices.","Known    •    Cheaper wares, hiring and forge work.","Trusted    •    The market pays more for your goods.","Honoured    •    Northgate’s best prices are yours."][v.reputation]
	text_at(v.note if v.note else footer,480,791,792,22,LIGHT if v.note else FADED)

func village_status(v):
	text_at("Village directory",504,392,660,22,GOLD,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	for i in 4:
		var y=412+i*75
		panel(Rect2(503,y,770,65),Color("1c2b25"),Color("495143"))
		text_at(v.VENUES[i],522,y+40,186,18,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(["Jobs and reputation","Rumours, rest and hiring","Equipment upgrades","Goods and supplies"][i],717,y+40,349,21,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		text_at("%02d:00 – %02d:00"%v.HOURS[i],1060,y+40,193,21,GOLD)

func village_jobs(v,live=true):
	for i in 3:
		var y=364+120*i
		var chosen=v.story==i
		var done=v.quests[i]==2
		panel(Rect2(503,y,769,105),Color("23372e") if chosen else Color("1c2b25"),GOLD if chosen else Color("52573e"))
		jewel(Vector2(530,y+34),8,REST_COLOR if done else GOLD)
		text_at(v.QUESTS[i],553,y+41,369,21,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(v.report(i) if v.quests[i]==1 else v.NEED[i],553,y+76,365,22,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		coin(Vector2(927,y+52),10)
		text_at(str(v.PAY[i]),942,y+61,60,22,GOLD)
		var r=Rect2(1016,y+29,235,49)
		if done: text_at("Complete",1016,y+61,235,18,REST_COLOR,DISPLAY)
		elif not live: text_at("In progress" if v.quests[i] else "Available",1016,y+61,235,16,GOLD,DISPLAY)
		elif not chosen: button("town/ask/"+str(i),r,"Ask about job" if not v.quests[i] else "Report back",false,15)
		else: button("town/quest/"+str(i),r,"Accept" if not v.quests[i] else ("Deliver" if i==1 else "Claim reward"),true,15)

func village_inn(v):
	button("town/rumour",Rect2(503,358,244,46),"Any rumours?",false,16)
	button("town/bed",Rect2(762,358,510,46),"Rest here    •    +35 HP    •    6 silver",false,16)
	var m=game.market
	for i in 3:
		var y=419+i*103
		panel(Rect2(503,y,769,94),Color("1c2b25"),Color("444f40"))
		draw_texture_rect(visitor(i+2),Rect2(511,y+2,90,90),false)
		text_at(m.NAMES[i],620,y+37,266,20,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(["Archer in gambeson","Axeman in mail","Northgate sword guard"][i],620,y+69,297,21,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if i in m.hires or game.members.size()>=6:
			text_at("Recruited" if i in m.hires else "Company full",932,y+56,314,18,REST_COLOR,DISPLAY)
		else:
			coin(Vector2(948,y+46),10)
			text_at(str(v.fee(i)),960,y+54,59,22,GOLD)
			var confirm=v.pending==i
			button(("town/confirm/" if confirm else "town/hire/")+str(i),Rect2(1033,y+24,215,46),"Confirm hire" if confirm else "Hire",confirm,16)

func village_forge(v):
	for i in 3:
		var y=364+i*120
		panel(Rect2(503,y,769,105),Color("1c2b25"),Color("52573e"))
		item_icon([0,3,6][i],Vector2(546,y+53))
		text_at(v.PATTERNS[i],586,y+40,426,20,LIGHT,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(v.BONUS[i],586,y+75,415,20,FADED,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		if v.upgrades[i]: text_at("Fitted",1022,y+63,223,18,REST_COLOR,DISPLAY)
		else: button("town/forge/"+str(i),Rect2(1014,y+28,235,49),"Fit    •    %d silver"%(v.COST[i]-2*v.reputation),false,15)

func village_goods(v):
	var m=game.market
	for col in [["Goods",515,185],["Owned",705,90],["Stall",804,94],["Buy",913,160],["Sell",1092,158]]:
		text_at(col[0],col[1],371,col[2],16,GOLD,DISPLAY)
	for i in v.GOODS.size():
		var id=v.GOODS[i]
		var y=387+57*i
		if i%2==0: draw_rect(Rect2(504,y,767,55),Color("1b3029"))
		if id<3: icon(6 if id==2 else id,Vector2(534,y+27))
		else: item_icon(id-3,Vector2(534,y+27))
		text_at(m.label(id),563,y+34,155,20,IVORY,TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		text_at(str(m.owned(id)),705,y+34,90,21,FADED)
		text_at(str(v.stock[i]),804,y+34,94,21,FADED)
		for j in 2:
			var x=913+179*j
			button(("town/buy/" if j==0 else "town/sell/")+str(i),Rect2(x,y+7,160,40),str(v.price(i,j==0)),false,17)
			coin(Vector2(x+116,y+26),8)
