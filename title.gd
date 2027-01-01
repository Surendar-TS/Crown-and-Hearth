extends RefCounted
## The title shares the creator's actual character, environment and camera.
var visible=false
var started=false
var page=""
var elapsed=0.0
var choice=0
var actions=[]
var slot=-1
var error=""

var draft=""

static func valid_name(value):
	if not value is String or not value or value.length()>12 or value.strip_edges()!=value: return false
	for ch in value:
		if ch.to_upper()==ch.to_lower() and ch not in [" ","-","'"]: return false
	return value.to_upper()!=value.to_lower()

func open(ui):
	if ui.company_mode: ui.apply("company")
	ui.apply("view/0")
	ui.stage.actor.rotation.y=-0.32
	ui.regions.clear()
	ui.hover=""
	ui.stage.company.saves.inspect()
	visible=true
	reset()

func reset():
	page=""
	slot=-1
	choice=0
	error=""
	actions.clear()

func enter(ui):
	visible=false
	ui.regions.clear()
	ui.hover=""
	ui.apply("company")
	started=true

func activate(ui,action):
	var g=ui.stage.company
	var s=g.saves
	match action:
		"origins":
			page="origins"
		"name":
			draft=""
			page="name"
		"accept":
			if not valid_name(draft.strip_edges()): return
			g.TITLES[0]=draft.strip_edges()
			page="origins"
		"solo","room","mill":
			if started: return
			var hero=g.TITLES[0]
			ui.stage.new_company(ui.style,1,s.prefix)
			ui.stage.company.TITLES[0]=hero
			enter(ui)
			if action!="solo": ui.stage.company.village.lane.start(action)
		"tour":
			g.hud.camp_ui.guided=true
			enter(ui)
		"play": enter(ui)
		"edit":
			visible=false
			ui.tab=0
			ui.regions.clear()
			ui.hover=""
		"load","quit","new":
			if action=="quit" and not started:
				ui.get_tree().quit()
				return
			page=action
		"back": reset()
		"confirm":
			if page=="quit": ui.get_tree().quit()
			elif page=="new": ui.get_tree().reload_current_scene()
			elif page=="replace": load_slot(ui,slot)
		_:
			if action.begins_with("slot/"):
				slot=int(action.get_slice("/",1))
				if started: page="replace"
				else: load_slot(ui,slot)
	choice=0
	actions.clear()
	ui.queue_redraw()

func load_slot(ui,i):
	var g=ui.stage.company
	var data=g.saves.read_slot(i)
	if data and data.nodes.size()==g.work.resources.size():
		enter(ui)
		ui.stage.load_settlement(data,g.saves.prefix)
	else:
		reset()
		error="This save could not be opened."

func input(ui,e):
	if e is InputEventKey and e.pressed and not e.echo:
		if page=="name":
			match e.keycode:
				KEY_ESCAPE: activate(ui,"origins")
				KEY_ENTER,KEY_KP_ENTER: activate(ui,"accept")
				KEY_BACKSPACE: draft=draft.left(-1)
				_:
					if e.unicode>=32 and draft.length()<12: draft+=String.chr(e.unicode)
			return
		if e.keycode==KEY_ESCAPE:
			if page: activate(ui,"back")
			elif started: activate(ui,"play")
		elif actions:
			if e.keycode in [KEY_UP,KEY_DOWN,KEY_TAB]:
				choice=posmod(choice+(-1 if e.keycode==KEY_UP else 1),actions.size())
				ui.hover=""
			elif e.keycode in [KEY_ENTER,KEY_KP_ENTER,KEY_SPACE]: activate(ui,actions[choice])
	if e is InputEventMouseMotion:
		ui.hover=ui.at_point(e.position)
		ui.mouse_default_cursor_shape=Control.CURSOR_POINTING_HAND if ui.hover else Control.CURSOR_ARROW
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT:
		var hit=ui.at_point(e.position)
		if hit: activate(ui,hit)

func option(ui,id,label,y,primary=false):
	var r=Rect2(910,y,420,55)
	var over=ui.region(id,r)
	var focus=over or (not ui.hover and choice==actions.size())
	actions.append(id)
	var fill=ui.BRIGHT if primary and focus else (ui.GOLD if primary else (Color("275952") if focus else ui.FIELD))
	ui.frame(r,fill,ui.GOLD if focus or primary else Color("425455"))
	var ink=ui.PANEL if primary else ui.IVORY
	if focus: ui.diamond(934,y+28,5,ink)
	ui.label(label,947,y+35,350,21 if id.begins_with("slot/") else 23,ink,ui.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	if focus: ui.arrow(1304,y+27,1,ink)

func draw(ui):
	actions.clear()
	for i in 22:
		var x=fmod(i*173.4+25*sin(elapsed*0.7+i),791)
		var y=795-fmod(i*57+elapsed*(6+i%6),575)
		ui.draw_circle(Vector2(x,y),1+i%2,Color(1,0.8,0.39,0.28+0.22*sin(i+elapsed)))
	ui.draw_rect(Rect2(803,0,637,900),Color("0d1b20f5"))
	ui.line(812,0,812,900,ui.EDGE)
	ui.line(820,0,820,900,Color("3e4c47"))
	ui.symbol("crest",1120,105,ui.GOLD,1.5)
	for side in [-1,1]:
		ui.line(1120+side*65,105,1120+side*191,105,ui.EDGE)
		ui.diamond(1120+side*65,105,4,ui.GOLD)
	ui.label("Crown & Hearth",833,238,574,51,ui.IVORY,ui.DISPLAY)
	ui.label("A   L I F E   O F   Y O U R   O W N",844,283,552,17,ui.GOLD,ui.DISPLAY)
	if not page:
		ui.label("Two towns and a river   ·   Northgate to Alderwick",838,334,564,22,ui.MUTED)
		if started:
			option(ui,"play","Resume in Alderwick" if ui.stage.company.village.river.away else "Resume camp",369,true)
			option(ui,"new","New game",436)
		else:
			option(ui,"origins","Choose a name & starting life",352,true)
			option(ui,"solo","Start alone   ·   Tent & safe passage",412)
			option(ui,"play","Free play   ·   Four travellers",472)
			option(ui,"tour","Guided first day   ·   Combat",532)
		var y=503 if started else 592
		option(ui,"edit","Customise "+ui.stage.company.TITLES[0],y)
		option(ui,"load","Load settlement",y+60)
		option(ui,"quit","Quit",y+120)
	elif page=="origins":
		ui.label("One traveller   ·   Safe passage",838,334,564,22,ui.MUTED)
		option(ui,"name","Name   ·   "+ui.stage.company.TITLES[0]+"   ·   Change",370)
		option(ui,"solo","Briarwood tent   ·   32 silver",437)
		option(ui,"room","3 Mill Lane   ·   Key & 27 silver",504)
		option(ui,"mill","Mill shift   ·   Earn your first 12",571)
		option(ui,"back","Return to title",660)
	elif page=="name":
		ui.label("Type a name   ·   Up to 12 letters",838,380,564,22,ui.MUTED)
		ui.label(draft+"│",838,457,564,32,ui.IVORY)
		if valid_name(draft.strip_edges()): option(ui,"accept","Keep this name",510,true)
		option(ui,"origins","Cancel",577)
	elif page=="load":
		ui.label("Choose a settlement",850,352,540,24,ui.IVORY,ui.DISPLAY)
		var s=ui.stage.company.saves
		for i in 3:
			var y=396+i*73
			if s.labels[i] in ["Empty","Unreadable"]:
				ui.label("Slot %d   ·   %s"%[i+1,s.labels[i]],910,y+36,420,22,ui.MUTED)
			else: option(ui,"slot/"+str(i),str(i+1)+"   "+s.labels[i],y)
		option(ui,"back","Return",635)
	else:
		var prompt={"quit":"Leave the game?","new":"Start a fresh camp?","replace":"Load slot %d?"%(slot+1)}
		ui.label(prompt[page],850,401,540,26,ui.IVORY,ui.DISPLAY)
		ui.label("Unsaved progress will be lost.",856,449,528,22,ui.MUTED)
		option(ui,"back","Go back",510,true)
		option(ui,"confirm","Continue",581)
	ui.label(error if error else "↑  ↓   Select       ·       Enter   Confirm",858,790,524,18,ui.MUTED)
	ui.label(("F8   Sound off" if ui.stage.feedback and ui.stage.feedback.muted else "F8   Sound on")+"       ·       F11   Fullscreen",858,809,524,18,ui.MUTED)
	ui.label("DEMO     /     "+ProjectSettings.get_setting("application/config/version"),860,847,520,14,ui.GOLD,ui.DISPLAY)
