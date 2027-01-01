extends SubViewport
## A separate diorama so settlement growth never puts a new obstacle under
## a member of the travelling party. Render only when the town changes.
const Craft=preload("res://craft.gd")
const PLOTS=[Vector3(-400,0,-250),Vector3(3,0,-319),Vector3(414,0,-254),Vector3(-645,0,67),Vector3(624,0,65)]
var district
var last=[]

func _ready():
	size=Vector2i(1230,549)
	own_world_3d=true
	msaa_3d=Viewport.MSAA_2X
	var camera=Camera3D.new()
	add_child(camera)
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.size=945
	camera.far=6000
	camera.position=Vector3(410,1510,2430)
	camera.look_at(Vector3(0,84,0))
	var sky=Environment.new()
	sky.background_mode=Environment.BG_COLOR
	sky.background_color=Color("548489")
	sky.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	sky.ambient_light_color=Color("ffe9d4")
	sky.ambient_light_energy=0.52
	camera.environment=sky
	var sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-48,-40,0)
	sun.light_energy=0.96
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=4500
	add_child(sun)

func update_town(t,season,crown):
	var key=[t.well,t.market,t.families,t.roads,mini(4,t.stores),season,crown]
	if key==last: return
	last=key
	if district: district.queue_free()
	district=Craft.new()
	add_child(district)
	var b=district
	b.part("Riverbank")
	var turf=["7c9349","89964b","b68952","dadcd6"][season]
	b.box(0,-55,-692,3580,91,2370,"79634e")
	b.box(0,-9,-691,3570,16,2360,turf)
	for i in 68:
		b.box(b.rng.randf_range(-1190,1190),-66,b.rng.randf_range(520,1000),b.rng.randf_range(15,108),4,6,"91b9a8")
	b.box(0,-74,714,3600,11,1000,"477e81")
	b.box(0,0,10,1800,6,140,"c2a373")
	b.box(-64,0,255,145,6,483,"c2a373")
	for i in 58:
		var x=b.rng.randf_range(-1300,1300)
		var z=b.rng.randf_range(-1130,-585)
		if i%4==0:
			x=signf(x)*b.rng.randf_range(821,1050)
			z=b.rng.randf_range(-450,321)
		b.pivot(x,0,z)
		b.box(0,53,0,31,160,31,"664c30")
		for j in 3:
			var width=207-36*j
			b.shape([[50+64*j,width,width],[230+64*j,9,9]],"afc2b3" if season==3 else ["274e41","36604c","4c704a"][j],0.28)
	b.part("Common")
	for i in mini(4,t.stores):
		b.box(335+i*50,24,297,48,49,68,"d19d53")
		b.box(335+i*50,25,297,12,54,74,"774727")
	if t.well:
		b.shape([[0,160,160],[81,160,160]],"8a8170",0.3)
		b.box(0,82,0,121,3,121,"355b61",0.3)
		for side in [-1,1]:
			b.box(78*side,112,0,14,207,12,"67452c")
			b.box(0,221,50*side,217,18,118,"973c26",0.1,0,side*0.5)
	if t.roads:
		for i in 20: b.box(-64,4,65+i*24,177,11,23,"8b8073")
		for i in 12: b.box(-64,1,520+i*28,176,15,27,"805d36")
		for side in [-1,1]: b.box(-64+side*85,41,676,11,14,341,"543822")
	b.box(-250,170,179,12,373,12,"523323")
	b.box(-190,314,179,119,73,7,"992b26" if crown else "24665c")
	b.box(-190,314,185,40,40,5,"f1c36c",0.05,PI/4)
	b.part("")
	if t.market:
		var stall=Craft.new()
		b.add_child(stall)
		stall.market_stall()
		stall.part("")
		stall.position=Vector3(340,0,118)
	for i in t.families:
		var house=Craft.new()
		b.add_child(house)
		house.cottage()
		house.part("")
		house.position=PLOTS[i]
		house.rotation.y=-PLOTS[i].x/1750
	render_target_update_mode=SubViewport.UPDATE_ONCE
