extends RefCounted
## Input and drawing only. The battle owns all orders once issued.
const CENTER=Vector2(720,436)
const OUTER=224
const INNER=89
const STEP=TAU/8
const HOLD=0.18
enum { FOLLOW, ATTACK, DEFEND, AID, RETREAT, FREE, HOLD_GROUND, PROTECT }
const LABELS=["Follow me","Attack","Defend area","Help wounded","Fall back","Fight freely","Hold here","Protect me"]
const HINTS=["Stay close and fight within reach","Choose a raider to pursue","Choose ground to patrol","Revive fallen allies, even under fire","Withdraw from danger and brace","Resume individual roles","Brace at your current position","Intercept threats near Edwin"]
var open=false
var pending=-1
var tab_time=-1.0
var moved=false

func cancel():
	open=false
	pending=-1
	tab_time=-1.0

func update(dt):
	if tab_time<0: return
	tab_time+=dt
	if tab_time>=HOLD and not open:
		open=true
		moved=false

func show_wheel(g):
	cancel()
	if not g.selected: g.action("all")
	open=true
	moved=false

func sector(pos):
	var offset=pos-CENTER
	if offset.length()<INNER or offset.length()>OUTER: return -1
	return posmod(roundi((offset.angle()+PI/2)/STEP),8)

func choose(g,id):
	cancel()
	var r=g.raid
	var team=r.team
	match id:
		FOLLOW: team.issue(team.FOLLOW)
		ATTACK,DEFEND: pending=id
		AID: team.issue(team.RESCUE)
		RETREAT: team.issue(team.RETREAT)
		FREE: team.issue(team.FREE)
		HOLD_GROUND: r.command(-1,true)
		PROTECT: team.issue(team.PROTECT)

func input(g,e):
	if e is InputEventKey:
		if e.keycode==KEY_TAB:
			if e.pressed:
				cancel()
				if not g.selected: g.action("all")
				tab_time=0.0
			elif tab_time>=0:
				if not open: g.action("all")
				elif moved: choose(g,sector(g.cursor))
				if tab_time>=0: cancel()
			return true
		if e.pressed and e.keycode==KEY_ESCAPE and (open or pending>=0 or tab_time>=0):
			cancel()
			return true
		return false
	if not open and pending<0: return false
	if e is InputEventMouseMotion:
		g.cursor=e.position
		moved=true
		return true
	if not e is InputEventMouseButton: return false
	g.cursor=e.position
	if not e.pressed:
		if e.button_index==MOUSE_BUTTON_MIDDLE: g.rotating=false
		if e.button_index==MOUSE_BUTTON_LEFT: g.raid.player.charging=false
		if e.button_index==MOUSE_BUTTON_RIGHT: g.raid.player.mouse(e)
		return true
	if e.button_index==MOUSE_BUTTON_RIGHT:
		cancel()
	elif e.button_index==MOUSE_BUTTON_LEFT:
		if open:
			choose(g,sector(e.position))
		else:
			var hit=g.hud.hit(e.position)
			if pending==ATTACK:
				var enemy=int(hit.get_slice("/",1)) if hit.begins_with("attack/") else g.raid.pick(e.position)
				if enemy>=g.raid.first_foe and g.raid.unit(enemy).health>0:
					g.raid.command(enemy)
					cancel()
			elif not hit:
				g.raid.team.issue(g.raid.team.DEFEND,g.ground_point(e.position))
				cancel()
	return true

func draw(h):
	var g=h.game
	var r=g.raid
	if pending>=0:
		h.panel(Rect2(473,187,494,43),h.INK,h.GOLD)
		h.text_at(HINTS[pending]+"    •    Esc to cancel",475,215,490,21,h.LIGHT)
		if pending==DEFEND and not h.hit(g.cursor):
			h.circle_world(g.ground_point(g.cursor),300,h.GOLD,1.6)
	if not open: return
	h.draw_rect(Rect2(0,0,1440,900),Color("080d0a58"))
	var selected=sector(g.cursor)
	h.draw_circle(CENTER,OUTER+5,h.INK)
	h.draw_arc(CENTER,OUTER+4,0,TAU,128,h.EDGE,2,true)
	for i in LABELS.size():
		var mid=-PI/2+i*STEP
		var vertices=PackedVector2Array()
		for j in 17:
			vertices.append(CENTER+Vector2.from_angle(mid+(j/16.0-0.5)*STEP*0.98)*OUTER)
		for j in range(16,-1,-1):
			vertices.append(CENTER+Vector2.from_angle(mid+(j/16.0-0.5)*STEP*0.98)*INNER)
		var hot=selected==i
		h.draw_colored_polygon(vertices,Color("624729") if hot else Color("192820"))
		vertices.append(vertices[0])
		h.draw_polyline(vertices,h.LIGHT if hot else h.EDGE,1.4,true)
		var at=CENTER+Vector2.from_angle(mid)*155
		h.text_at(LABELS[i],at.x-70,at.y+6,140,19,h.LIGHT if hot else h.IVORY)
	h.draw_arc(CENTER,INNER-4,0,TAU,80,h.GOLD,1.3,true)
	h.text_at("Orders",CENTER.x-82,CENTER.y-8,164,21,h.GOLD,h.DISPLAY)
	var who=r.title(g.selected[0]) if g.selected.size()==1 else "%d selected"%g.selected.size()
	h.text_at(who,CENTER.x-80,CENTER.y+21,160,20,h.IVORY)
	h.panel(Rect2(456,152,528,44))
	var hint=HINTS[selected] if selected>=0 else "Choose an order    •    Esc to cancel"
	h.text_at(hint,458,181,524,21,h.LIGHT)

func roster(h):
	var g=h.game
	var t=g.raid.team
	h.button("orders",Rect2(26,219,298,40),"Orders   [Hold Tab]",open,16)
	for i in range(1,g.members.size()):
		var y=265+(i-1)*37
		var active=i in g.selected
		var row=Rect2(26,y,298,34)
		h.panel(row,Color("27332c") if active else h.INK,h.GOLD if active else h.EDGE)
		h.areas["recipient/"+str(i)]=Rect2(26,y,151,34)
		h.text_at("%d    %s"%[i+1,g.TITLES[i]],38,y+23,132,19,h.LIGHT if active else h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
		h.button("battle_role/"+str(i),Rect2(177,y,147,34),t.NAMES[t.role(i)]+"  ›",false,14)
