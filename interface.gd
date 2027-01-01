extends Control
const Figure = preload("res://figure.gd")
const DISPLAY = preload("res://fonts/cinzel.ttf")
const TEXT = preload("res://fonts/eb-garamond.ttf")
const GOLD = Color("dbb677")
const BRIGHT = Color("ffe5a9")
const IVORY = Color("f5ebd6")
const MUTED = Color("b4c4b8")
const EDGE = Color("67705c")
const PANEL = Color("142328")
const FIELD = Color("253a3c")
const TABS = ["Body","Hair","Attire","Gear"]
const ROWS = [["build","face","mark","skin","eyes"],["cut","beard","brow","hair"],["garb","cape","boots","cloth","dye"],["hat","belt","weapon","hands"]]
const NAMES = {"build":"Build","face":"Face shape","mark":"Distinguishing marks","skin":"Skin tone","eyes":"Eye colour","cut":"Hairstyle","brow":"Eyebrows","hair":"Hair colour","beard":"Facial hair","garb":"Clothing","cape":"Cloak","cloth":"Tunic colour","dye":"Cloak & cap colour","boots":"Footwear","hat":"Headwear","belt":"Belt","weapon":"Sidearm","hands":"Hands"}
const PATH = "user://character.json"
var style = Figure.DEFAULT.duplicate()
const Studies=preload("res://studies.gd")
var title=preload("res://title.gd").new()
var gallery=false
var company_mode=false
var tab = 0
var view = 0
var hover = ""
var regions = {}
var holding = false
var notice = ""
var timer = 0.0
var stage
signal changed

func _ready():
	stage = get_parent()
	load_look()
	queue_redraw()

func load_look():
	if not FileAccess.file_exists(PATH):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	if data is Dictionary:
		for key in style:
			if data.get(key) is float and data[key]>=0 and data[key]<options(key).size():
				style[key]=int(data[key])

func options(key):
	return Figure.PALETTES[key] if key in Figure.PALETTES else Figure.CHOICES[key]

func region(action, rect):
	regions[action]=rect
	return hover==action

func at_point(p):
	for action in regions:
		if regions[action].has_point(p):
			return action
	return ""

func say(message):
	notice = message
	timer = 2.2

func _process(delta):
	if title.visible:
		title.elapsed+=delta
		queue_redraw()
	if timer>0:
		timer-=delta
		if timer<=0:
			notice=""
			queue_redraw()

func apply(action):
	var fields = action.split("/")
	var key = fields[0]
	var step = int(fields[1]) if fields.size()>1 else 0
	notice=""
	match key:
		"menu": title.open(self)
		"company":
			holding=false
			company_mode = not company_mode
			stage.show_company(company_mode)
			if company_mode: title.started=true
		"gallery","pick":
			gallery = not gallery
			if key=="pick":
				style=Studies.look(step)
				stage.actor.rotation.y=-0.32
				changed.emit()
			stage.presets(gallery)
		"tab":
			tab=step
		"view":
			view=step
			stage.camera_mode(view)
		"spin":
			stage.actor.rotation.y += step*PI/8
		"random":
			for k in style:
				style[k]=randi_range(0,options(k).size()-1)
		"reset":
			style=Figure.DEFAULT.duplicate()
			stage.actor.rotation.y=-0.32
			stage.camera_mode(view)
		"save":
			var file = FileAccess.open(PATH,FileAccess.WRITE)
			if file:
				file.store_string(JSON.stringify(style,"  "))
				file.close()
				say("Default look saved for new camps")
			else:
				say("Could not save character")
		_:
			if key in Figure.PALETTES:
				style[key]=step
			else:
				style[key]=posmod(style[key]+step,options(key).size())
			if key=="cut" and style.hat!=0:
				style.hat=0
				say("Headwear removed to show hair")
			if key=="dye" and style.cape==0 and style.hat!=1:
				style.cape=1
	if key in style or key in ["random","reset"]:
		changed.emit()
	queue_redraw()

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_F11:
			var window=get_window()
			window.mode=Window.MODE_WINDOWED if window.mode==Window.MODE_FULLSCREEN else Window.MODE_FULLSCREEN
			return
		if e.keycode==KEY_F8 and stage.feedback:
			stage.feedback.toggle()
			if company_mode: stage.company.tell("Sound off" if stage.feedback.muted else "Sound on")
			return
	if e is InputEventMouseButton and e.pressed and e.button_index==MOUSE_BUTTON_LEFT and stage.feedback:
		var hit=stage.company.hud.hit(e.position) if company_mode else at_point(e.position)
		if hit and not hit.ends_with("-bg"): stage.feedback.click()
	if title.visible:
		title.input(self,e)
		return
	if company_mode:
		stage.company.input_event(e)
		return
	if e is InputEventKey and e.pressed and not e.echo and not gallery and e.keycode in [KEY_C,KEY_ESCAPE]:
		if title.started: apply("company")
		else: title.open(self)
		return
	if e is InputEventKey and e.pressed:
		if e.keycode==KEY_P or (gallery and e.keycode==KEY_ESCAPE):
			apply("gallery")
			return
		if gallery:
			if e.keycode>=KEY_1 and e.keycode<=KEY_4:
				apply("pick/"+str(e.keycode-KEY_1))
			return
		match e.keycode:
			KEY_LEFT: apply("spin/-1")
			KEY_RIGHT: apply("spin/1")
			KEY_1,KEY_2,KEY_3: apply("view/"+str(e.keycode-KEY_1))
			KEY_R: apply("random")
			KEY_S: apply("save")
	if e is InputEventMouseMotion:
		if holding:
			stage.actor.rotation.y += e.relative.x*0.011
		var hit = at_point(e.position)
		if hit!=hover:
			hover=hit
			queue_redraw()
		mouse_default_cursor_shape = CURSOR_POINTING_HAND if hit!="" else (CURSOR_DRAG if e.position.x<870 else CURSOR_ARROW)
	if e is InputEventMouseButton:
		if e.button_index==MOUSE_BUTTON_LEFT:
			holding=false
			if e.pressed:
				var hit = at_point(e.position)
				if hit!="":
					apply(hit)
				elif not gallery and e.position.x<867:
					holding=true
		elif not gallery and e.pressed and e.position.x<867 and e.button_index in [4,5]:
			stage.zoom_by(0.9 if e.button_index==4 else 1.11)

func label(t,x,y,w,pt,col=IVORY,font=TEXT,align=HORIZONTAL_ALIGNMENT_CENTER):
	draw_string(font,Vector2(x,y),str(t),align,w,pt,col)

func path(points,c,w=1.6):
	draw_polyline(PackedVector2Array(points),c,w,true)

func diamond(x,y,r,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),c)

func line(x,y,x2,y2,c,w=1.0):
	draw_line(Vector2(x,y),Vector2(x2,y2),c,w,true)

func frame(r,fill,border):
	draw_rect(r,fill)
	draw_rect(r,border,false,1)

func split(y):
	for k in [-1,1]:
		line(1130+k*23,y,1130+k*213,y,EDGE)
		diamond(1130+k*17,y,2.8,GOLD)
	diamond(1130,y,7,GOLD)
	diamond(1130,y,5,PANEL)
	diamond(1130,y,2.6,GOLD)

func symbol(id,x,y,c,sc=1.0):
	draw_set_transform(Vector2(x,y),0,Vector2.ONE*sc)
	var paths=[]
	match id:
		"Body":
			paths=[[-5,-3,-6,-9,-3,-13,3,-13,6,-9,5,-3,2,1,-2,1,-5,-3],[-4,0,-4,4,-11,7,-13,12,13,12,11,7,4,4,4,0],[-7,6,0,10,7,6]]
		"Hair":
			paths=[[-12,11,-10,-4,-7,-11,0,-14,7,-11,10,-4,12,11,6,8],[0,-13,-1,-8,-7,-3,-6,4,-3,8,0,10,3,8,6,4,7,-3,1,-8],[-6,5,-5,10,-9,13],[5,6,6,12,10,14]]
		"Attire":
			paths=[[-5,-12,-10,-10,-15,-2,-9,2,-6,-3,-8,12,8,12,6,-3,9,2,15,-2,10,-10,5,-12,0,-6,-5,-12],[-7,5,7,5],[-2,3,2,3,2,7,-2,7,-2,3]]
		"Gear":
			paths=[[-11,9,-11,-3,-9,-9,-4,-13,4,-13,9,-9,11,-3,11,9,5,13,5,3,10,0,10,-3,-10,-3,-10,0,-5,3,-5,13,-11,9],[0,-13,0,7]]
		"dice":
			paths=[[-12,-6,0,-13,12,-6,12,7,0,14,-12,7,-12,-6,0,1,12,-6],[0,1,0,14]]
			for pt in [Vector2(0,-6),Vector2(-6,4),Vector2(4,8),Vector2(8,2)]:
				draw_circle(pt,1.75,c)
		"reset":
			draw_arc(Vector2.ZERO,10,-2.7,2.51,32,c,2,true)
			paths=[[-10,-11,-10,-3,-2,-4]]
		"portrait":
			draw_arc(Vector2(0,-4),6,0,TAU,32,c,1.9,true)
			paths=[[-11,11,-9,6,-4,3],[11,11,9,6,4,3]]
		"full":
			draw_circle(Vector2(0,-11),3.2,c)
			paths=[[-8,3,-5,-5,5,-5,8,3],[-4,-4,-3,3,-5,13],[4,-4,3,3,5,13],[-3,3,3,3]]
		"field":
			paths=[[-14,-4,0,-11,14,-4,0,3,-14,-4],[-14,1,0,8,14,1],[-14,6,0,13,14,6]]
		"crest":
			paths=[[-21,-22,0,-27,21,-22,20,2,16,13,0,27,-16,13,-20,2,-21,-22],[-12,-9,-7,-4,0,-14,7,-4,12,-9,9,1,-9,1,-12,-9],[-8,5,8,5]]
			diamond(0,12,3.7,c)
		"save":
			paths=[[-10,-12,6,-12,11,-7,11,12,-10,12,-10,-12],[-5,-11,-5,-4,5,-4,5,-11],[-6,11,-6,2,6,2,6,11]]
		"rotate":
			draw_arc(Vector2.ZERO,10,-2.38,2.61,28,c,1.7,true)
			paths=[[-8,-13,-8,-6,-1,-6]]
	for coords in paths:
		var pts=[]
		for i in range(0,coords.size(),2):
			pts.append(Vector2(coords[i],coords[i+1]))
		path(pts,c,1.8)
	draw_set_transform(Vector2.ZERO)

func arrow(x,y,k,c):
	path([Vector2(x-4*k,y-7),Vector2(x+3*k,y),Vector2(x-4*k,y+7)],c,2.0)

func row(key,y):
	var idx=style[key]
	var data=options(key)
	label(NAMES[key],919,y,320,16,GOLD,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	if key in Figure.PALETTES:
		for i in data.size():
			var r = Rect2(919+i*62,y+14,50,43)
			var hot=region(key+"/"+str(i),r.grow(4))
			var col=Color(data[i])
			frame(r,col,col.lightened(0.15))
			draw_rect(Rect2(r.position.x,y+53,50,4),col.darkened(0.22))
			if i==idx or hot:
				draw_rect(r.grow(3),BRIGHT if i==idx else GOLD,false,2)
			if i==idx:
				diamond(r.get_center().x,y+57,5,PANEL)
				diamond(r.get_center().x,y+57,3.5,BRIGHT)
	else:
		label("%02d   /   %02d"%[idx+1,data.size()],1230,y,110,17,MUTED,TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
		frame(Rect2(919,y+12,422,48),FIELD,Color("514f40"))
		for k in [-1,1]:
			var x = 1130+185*k
			var r=Rect2(x-25,y+13,50,46)
			var hot=region(key+"/"+str(k),r)
			if hot: draw_rect(r,Color("39372a"))
			line(x-k*25,y+24,x-k*25,y+48,EDGE)
			arrow(x,y+36,k,BRIGHT if hot else GOLD)
		label(data[idx],974,y+44,312,24)

func _draw():
	regions.clear()
	if title.visible:
		title.draw(self)
		return
	if company_mode:
		return
	symbol("crest",65,60,GOLD)
	label("Crown & Hearth",104,69,400,29,IVORY,DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	if gallery:
		draw_gallery()
		return
	var company_button=Rect2(518,38,166,46)
	var active=region("company" if title.started else "menu",company_button)
	frame(company_button,Color("121b1be6"),GOLD if active else EDGE)
	symbol("field",544,61,GOLD,0.78)
	label("To camp   [C]" if title.started else "Main menu",552,68,127,16,BRIGHT if active else GOLD,DISPLAY)
	var presets_button=Rect2(698,38,146,46)
	var presets_hot=region("gallery",presets_button)
	frame(presets_button,Color("121b1be6"),GOLD if presets_hot else EDGE)
	label("Presets",699,68,114,18,BRIGHT if presets_hot else GOLD,DISPLAY)
	arrow(819,61,1,GOLD)
	# Recessed copper frame with cut-in corner ornaments.
	frame(Rect2(875,38,510,824),Color("0c1111f9"),EDGE)
	frame(Rect2(882,45,496,810),PANEL,Color("4c4738"))
	for x in [882,1378]:
		for y in [45,855]:
			var k=1 if x==882 else -1
			var d=1 if y==45 else -1
			line(x,y+d*24,x+k*24,y,GOLD)
			line(x,y+d*42,x,y,GOLD)
			line(x,y,x+k*42,y,GOLD)
			diamond(x+k*7,y+d*7,4,GOLD)
	label(stage.company.TITLES[0],880,89,500,29,IVORY,DISPLAY)
	label("Appearance only   ·   Equip fighting gear in the armoury",898,118,464,18,MUTED)
	split(134)
	for i in 4:
		var r=Rect2(919+i*107,156,101,77)
		var hot=region("tab/"+str(i),r)
		var x=r.get_center().x
		var c=BRIGHT if i==tab else (GOLD if hot else MUTED)
		if hot or tab==i:
			frame(r,Color("215954"),EDGE)
			line(x-49,232,x+49,232,GOLD,2)
			diamond(x,232,4,GOLD)
		symbol(TABS[i],x,181,c,0.98)
		label(TABS[i],x-50,219,100,17,c,DISPLAY)
	line(919,246,1341,246,Color("383b32"))
	var keys=ROWS[tab]
	for i in keys.size():
		row(keys[i],279+i*(96 if keys.size()==5 else 119))
	if keys.size()==4:
		var msg="Choosing a hairstyle removes headwear." if tab==1 else "Headwear covers the top of your hairstyle."
		label(msg,908,727,444,19,MUTED)
	split(750)
	var r=Rect2(919,776,55,54)
	var hot=region("reset",r)
	frame(r,FIELD,GOLD if hot else EDGE)
	symbol("reset",946,803,BRIGHT if hot else GOLD)
	r=Rect2(986,776,143,54)
	hot=region("random",r)
	frame(r,FIELD,GOLD if hot else EDGE)
	symbol("dice",1011,803,BRIGHT if hot else GOLD,0.84)
	label("Randomize",1030,810,91,19,IVORY)
	r=Rect2(1141,776,200,54)
	hot=region("save",r)
	frame(r,BRIGHT if hot else GOLD,BRIGHT)
	draw_rect(r.grow(-4),Color("91713f"),false,1)
	label("Save default look",1141,810,200,20,PANEL)
	for i in 3:
		r=Rect2(47,612+i*61,52,52)
		hot=region("view/"+str(i),r)
		frame(r,Color("29271ef5") if view==i else Color("0d1414da"),GOLD if hot or view==i else EDGE)
		symbol(["full","portrait","field"][i],73,r.get_center().y,BRIGHT if hot or view==i else MUTED,0.95)
	if view==1 or stage.cam.size<240:
		frame(Rect2(275,819,332,50),Color("0d1414e6"),EDGE)
	for k in [-1,1]:
		r=Rect2(441+139*k-25,821,50,46)
		hot=region("spin/"+str(k),r)
		arrow(r.get_center().x,844,k,BRIGHT if hot else GOLD)
	label("Drag to rotate",336,851,210,23,IVORY)
	for k in [-1,1]:
		line(441+92*k,844,441+114*k,844,EDGE)
		diamond(441+92*k,844,3,GOLD)
	var hint={"reset":"Reset appearance","view/0":"Full body","view/1":"Portrait","view/2":"Overhead"}.get(hover,"")
	if hint!="":
		var target=regions[hover]
		var bx=target.end.x+10 if hover!="reset" else target.position.x-190
		frame(Rect2(bx,target.position.y+6,176,40),PANEL,EDGE)
		label(hint,bx,target.position.y+33,176,19)
	if notice!="":
		frame(Rect2(286,740,322,47),PANEL,GOLD)
		label(notice,286,771,322,21,BRIGHT)

func draw_gallery():
	var r=Rect2(1200,38,188,46)
	var active=region("gallery",r)
	frame(r,FIELD,GOLD if active else EDGE)
	arrow(1224,61,-1,GOLD)
	label("Back to editor",1230,67,150,15,BRIGHT if active else GOLD,DISPLAY)
	label("Choose a Preset",440,76,560,36,IVORY,DISPLAY)
	line(530,105,699,105,EDGE)
	line(741,105,910,105,EDGE)
	diamond(720,105,6,GOLD)
	for i in 4:
		var x=720+(i-1.5)*342
		active=region("pick/"+str(i),Rect2(x-164,130,328,710))
		frame(Rect2(x-132,789,264,58),FIELD if active else PANEL,GOLD if active else EDGE)
		label(Studies.TITLES[i],x-132,826,264,23,BRIGHT if active else GOLD,DISPLAY)
		diamond(x,789,5,BRIGHT if active else GOLD)
		if i<3: line(x+171,167,x+171,664,Color("f6d9913d"))
