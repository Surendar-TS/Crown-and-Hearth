extends Node3D
@export var opening=false
var feedback
const Figure = preload("res://figure.gd")
var actor = Figure.new()
var cam = Camera3D.new()
var ui = preload("res://interface.gd").new()
var sky:Environment
var suns=[]
var aim = Vector3.ZERO
var ground = preload("res://ground.gd").new()
var group = Node3D.new()
const Studies = preload("res://studies.gd")

func _ready():
	add_child(company)
	company.hide()
	add_child(ground)
	add_child(group)
	group.hide()
	add_child(actor)
	add_child(ui)
	ui.size=Vector2(1440,900)
	ui.changed.connect(func(): actor.build(ui.style))
	actor.build(ui.style)
	actor.rotation.y = -0.32
	add_child(cam)
	cam.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera_mode(0)
	cam.far = 1500
	
	var world = WorldEnvironment.new()
	var env = Environment.new()
	sky=env
	world.environment = env
	env.background_mode = Environment.BG_CANVAS
	env.background_canvas_max_layer = -1
	var layer = CanvasLayer.new()
	layer.layer = -1
	add_child(layer)
	var back = Sprite2D.new()
	back.centered = false
	back.texture = load("res://valley.png")
	layer.add_child(back)
	env.background_color = Color("4c5856")
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color("dfeaff")
	env.ambient_light_energy = 0.44
	add_child(world)
	sun(Vector3(-0.55,0.78,0.58),"ffe0bd",0.65,true)
	sun(Vector3(0.52,0.44,-0.85),"ffd59c",0.74,false)
	ui.apply("company")
	if opening:
		if DisplayServer.get_name()!="headless":
			feedback=preload("res://feedback.gd").new()
			add_child(feedback)
		ui.title.started=false
		ui.title.open(ui)

func sun(direction,col,power,shadow):
	var light = DirectionalLight3D.new()
	add_child(light)
	suns.append(light)
	light.position = direction*100
	light.look_at(Vector3.ZERO)
	light.light_color=Color(col)
	light.light_energy=power
	light.shadow_enabled=shadow
	light.directional_shadow_max_distance=3550 if ui.company_mode else 1850
	light.directional_shadow_mode=DirectionalLight3D.SHADOW_ORTHOGONAL

func camera_mode(mode):
	aim = Vector3(0,[81,151,83][mode],0)
	cam.position = aim+Vector3(0,0,560).rotated(Vector3.LEFT,[0.145,0.06,0.88][mode])
	cam.look_at(aim)
	cam.size=[268,106,540][mode]
	cam.h_offset=cam.size*0.307

func zoom_by(multiplier):
	cam.size=clamp(cam.size*multiplier,86,670)
	cam.h_offset=cam.size*0.307
	aim.y = clampf(81.0+(268-cam.size)*0.43,81,156)
	cam.position = aim+cam.global_basis.z*560

func presets(on):
	actor.visible = not on
	ground.visible = not on
	group.visible = on
	if on:
		if not group.get_child_count():
			for i in 4:
				var figure=Figure.new()
				group.add_child(figure)
				figure.build(Studies.look(i))
				figure.rotation.y=[0.34,0.22,-0.24,-0.37][i]
				figure.position.x=(i-1.5)*114
				var rock=preload("res://ground.gd").new()
				group.add_child(rock)
				rock.position.x=figure.position.x
				rock.scale=Vector3(0.69,0.69,0.85)
				rock.rotation.y=i*PI
		cam.size=300
		cam.h_offset=0
		aim=Vector3(0,83,0)
		cam.position=aim+Vector3(0,74,560)
		cam.look_at(aim)
	else:
		camera_mode(ui.view)

var company = preload("res://company.gd").new()

func show_company(on):
	for light in get_children():
		if light is DirectionalLight3D:
			light.directional_shadow_max_distance=3550 if on else 1850
	ground.visible=not on
	actor.visible=not on
	if on:
		company.begin(cam,ui.style)
	else:
		company.leave()
		lighting(12.0)
		camera_mode(ui.view)
		cam.far=1500

func lighting(hour):
	var day=smoothstep(5.0,8.0,hour)*(1-smoothstep(17.0,20.0,hour))
	var dusk=4*day*(1-day)
	sky.ambient_light_color=Color("8cabed").lerp(Color("dfeaff"),day)
	sky.ambient_light_energy=lerpf(0.30,0.44,day)
	suns[0].light_energy=lerpf(0.27,0.65,day)
	suns[0].light_color=Color("719de9").lerp(Color("ffe0bd"),day).lerp(Color("ff9961"),dusk)
	suns[1].light_energy=lerpf(0.23,0.74,day)
	suns[1].light_color=Color("a4caff").lerp(Color("ffd59c"),day).lerp(Color("ff9560"),dusk)
	suns[0].position=Vector3(-55,78-48*dusk,58).rotated(Vector3.UP,sin((hour-12)*TAU/24)*1.25)
	suns[0].look_at(Vector3.ZERO)

func new_company(style,founders,prefix):
	company.leave()
	company.queue_free()
	company=preload("res://company.gd").new()
	add_child(company)
	company.begin(cam,style,founders)
	company.saves.prefix=prefix

func load_settlement(data,prefix):
	new_company(data.style,data.get("founders",4),prefix)
	company.saves.restore(company,data)
	ui.style=data.style.duplicate()
	actor.build(ui.style)
	lighting(company.life.hour())
	company.tell("Settlement loaded")
