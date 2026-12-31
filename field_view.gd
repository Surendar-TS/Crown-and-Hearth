extends "res://builder.gd"
## One batch per uniform and weapon. Vertex alpha identifies articulated parts.
## Animation follows the simulation clock, including tactical pause.
const CLOTH=[["24656a","327875","205862"],["943d30","ad5038","89323a"]]
const SKIN=["b97a54","e2a676","955b40"]
const STEEL=["76818a","555f65","8b8c81"]
const BOOT=["563724","402923","6c402a"]
const STYLES=3
enum { CLOSE, MID, FAR }
# Mesh resources are immutable and shared across encounters and reloads.
static var uniforms=[]
const TRIM=["f0c46f","ffad80"]
var fort
var batches=[]
var last_tick=-1
var lens=0.0
var camera_transform=Transform3D.IDENTITY

func setup(field):
	if DisplayServer.get_name()=="headless": return
	var meadow=preload("res://meadow.gd").new()
	add_child(meadow)
	meadow.build(field.EDGE)
	if field.siege:
		fort=preload("res://siege_view.gd").new()
		add_child(fort)
		fort.build(field.siege)
	if not uniforms:
		for detail in [CLOSE,MID,FAR]:
			for style in STYLES:
				for side in 2:
					for bow in [false,true]:
						uniforms.append(uniform(side,bow,style,detail))
	for mesh in uniforms:
		var batch=MultiMeshInstance3D.new()
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.use_colors=true
		mm.use_custom_data=true
		mm.mesh=mesh
		mm.instance_count=field.size_side
		# A previously empty batch needs valid bounds on its first visible frame.
		var extent=field.EDGE+180
		mm.custom_aabb=AABB(Vector3(-extent,-50,-extent),Vector3(extent*2,320,extent*2))
		mm.visible_instance_count=0
		batch.multimesh=mm
		add_child(batch)
		batches.append(mm)

# An orthographic lens gives equal-sized figures across the whole screen.
# Stagger the two transitions by persistent roster index, independent of orbit.
func batch_id(i,side,bow,size_cm):
	var seed_id=hash(i)
	var height_px=180.0*900/size_cm
	var shift=(seed_id%101)*0.01
	var detail=CLOSE if height_px>75+shift*23 else (MID if height_px>40+shift*16 else FAR)
	return (detail*STYLES+seed_id%STYLES)*4+side*2+int(bow)

func refresh(field):
	if not batches: return
	var cam=field.game.cam
	if last_tick==field.ticks and cam.size==lens and cam.transform==camera_transform: return
	lens=cam.size
	camera_transform=cam.transform
	var half=Vector2(lens*0.8+260,lens*0.5+260)
	var local=camera_transform.affine_inverse()
	last_tick=field.ticks
	if fort:
		fort.refresh(field.siege)
		fort.reveal(field,local)
	var used=PackedInt32Array()
	used.resize(batches.size())
	for i in range(field.raid.first_guest,field.actors.size()):
		var m=field.actors[i]
		if m.health<=0: continue
		var f=field.raid.states[i]
		var p=Vector3(m.point.x,0,m.point.y)
		var at=local*p
		if absf(at.x)>half.x or absf(at.y)>half.y: continue
		var id=batch_id(i,int(i>=field.size_side),m.weapon_id==3,lens)
		var batch=batches[id]
		var basis=Basis(Vector3.UP,m.angle)
		batch.set_instance_transform(used[id],Transform3D(basis,p))
		batch.set_instance_color(used[id],Color.WHITE)
		var step=sin(m.gait)*minf(1,m.speed/100)
		var swing=0.0
		if f.wind>0: swing=-0.95*(1-f.wind/field.raid.wind_time(i))
		elif f.follow>0: swing=1.05*sin(PI*f.follow/0.31)
		batch.set_instance_custom_data(used[id],Color(0.5+0.5*step,0.5+swing*0.4,f.hit*4,int(f.guard)))
		used[id]+=1
	for id in batches.size(): batches[id].visible_instance_count=used[id]

func mark(first,mask):
	for i in range(first,shades.size()):
		var c=shades[i]
		c.a=mask
		shades[i]=c

func block(x,y,z,w,h,d,color):
	var a=Vector3(x-w/2.0,y-h/2.0,z-d/2.0)
	var u=Vector3.RIGHT*w
	var v=Vector3.UP*h
	var t=Vector3.BACK*d
	var b=a+u+v+t
	for pair in [[u,v],[v,t],[t,u]]:
		var r=pair[0]
		var s=pair[1]
		tri(a,a+r,a+s,Color(color))
		tri(a+r,a+r+s,a+s,Color(color))
		tri(b,b-s,b-r,Color(color))
		tri(b-r,b-s,b-r-s,Color(color))

func finish_mesh():
	part("")
	var model=get_child(get_child_count()-1)
	var mesh=model.mesh
	var shader_material=ShaderMaterial.new()
	shader_material.shader=preload("res://field_troops.gdshader")
	mesh.surface_set_material(0,shader_material)
	model.free()
	return mesh

func uniform(side,bow,style,detail):
	part("Uniform")
	var cloth=CLOTH[side][style]
	var trim=TRIM[side]
	var boot=BOOT[style]
	var steel=STEEL[style]
	var skin=SKIN[style]
	var width=[52,48,56][style]
	if detail==FAR:
		block(0,105,0,width,74,35,cloth)
		block(0,96,0,width+1,9,37,"503623")
		block(0,130,-19,44,7,4,trim)
		block(0,151,3,28,23,26,skin)
		block(0,169,0,35,24,33,steel)
		block(0,161,0,47 if style==1 else 38,5,40,"c2bba7")
	else:
		shape([[67,width,38],[99,width-8,30],[130,width,36],[141,39,27]],cloth)
		shape([[90,width,37],[100,width-2,35]],"462b1e")
		block(0,96,18,12,7,4,trim)
		# Scalloped shoulder mantle, clasp and hem visible from behind.
		shape([[114,width+5,42],[135,width+10,44],[145,32,30]],Color(cloth).lightened(0.1))
		block(0,116,-21,width-10,4,3,trim)
		shape([[140,19,19],[148,29,25,0,3],[165,29,25,0,3]],skin)
		shape([[155,36,34],[170,33,31],[181,13,12]],steel,0.28)
		var brim=[38,49,39][style]
		shape([[158,brim,brim],[163,brim-4,brim-4]],"bdb8aa",0.28)
		if style==1 and not bow:
			shape([[78,48,10,0,-26],[128,41,12,0,-20]],Color(cloth).darkened(0.23))
			block(0,82,-31,43,4,2,trim)
		if detail==CLOSE:
			for k in [-1,1]:
				box(k*25,130,0,18,17,33,steel if style!=1 else cloth,0.25)
				block(k*7,155,16,6,3,2,"35251f")
				block(k*15,151,1,4,16,18,steel)
			if style==0: block(0,153,19,4,18,4,"989b99")
			if style==2: box(0,173,0,5,17,32,"c19759",0.2)
			if style!=1: shape([[138,14,10,0,11],[148,29,18,0,9]],"50301d")
			box(16,94,-17,17,15,10,boot,0.22)
			block(16,95,-23,4,4,2,trim)
			if style!=1: box(-8,117,-22,7,52,4,"714630",0.1,-0.48)
			box(0,134,22,10,10,4,trim,0.19,PI/4)
			shape([[68,width+1,39],[72,width,39]],Color(cloth).lightened(0.2))
	if bow:
		box(13,119,-25,15,54,15,"684329",0.25,-0.25)
		for j in 3:
			block(14+j*4,149+j*3,-25,3,25,3,"e6ca97")
	for k in [-1,1]:
		var leg=vertices.size()
		if detail==CLOSE:
			shape([[35,17,18,13*k],[62,22,24,11*k],[81,18,19,10*k]],"493d34")
			box(13*k,25,0,19,39,21,boot,0.22)
			box(13*k,42,0,22,7,23,"835538",0.19)
			if style==2:
				for y in [20,30]: block(13*k,y,0,20,3,22,"9b7350")
			box(13*k,9,6,21,15,34,boot,0.22)
			box(13*k,3,6,22,5,35,"35231c",0.2)
		else:
			block(k*12,38,0,19,74,22,boot)
			if detail==MID: block(k*12,9,6,21,17,33,"37241b")
		mark(leg,0.1 if k<0 else 0.3)
		var arm=vertices.size()
		if detail==FAR: block(k*30,110,14,15,43,42,cloth)
		else:
			box(k*31,112,5,16,40,19,cloth,0.19,0,-0.38)
			block(k*31,99,25,15,16,38,boot)
			block(k*31,100,41,14,15,15,skin)
		if k<0:
			if bow:
				block(-31,109,48,5,76,5,"bc8952")
				for d in [-1,1]: box(-31,109+d*56,39,5,42,5,"bc8952",0.1,0,-0.47*d)
				if detail!=FAR: block(-31,109,29,2,145,2,"eee2c1")
			else: shield(style,detail,cloth,trim)
		elif not bow:
			var length=[59,68,52][style]
			block(31,111,44,24,5,7,trim)
			if detail==FAR: block(31,110+length*0.5,49,8,length,5,"dedbca")
			else:
				pivot(31,112,45,0,0.30)
				shape([[0,9,5],[length-9,8,5],[length,1,1]],"c1ced3",0.31)
				pose=Transform3D.IDENTITY
				block(31,89,40,8,7,8,trim)
		mark(arm,0.7 if k<0 else 0.5)
	return finish_mesh()

func shield(style,detail,cloth,trim):
	var h=[69,56,76][style]
	if detail==FAR:
		block(-31,100,40,54,h,12,cloth)
		block(-31,100,48,10,h-5,4,trim)
		return
	var bevel=[0.13,0.30,0.20][style]
	pivot(-31,100,40,0,PI/2)
	shape([[-6,56,h],[5,56,h]],"775638",bevel)
	shape([[5,50,h-6],[7,50,h-6]],cloth,bevel)
	pose=Transform3D.IDENTITY
	block(-31,100,49,9,h-9,3,trim)
	if style==0: block(-31,104,49,44,8,3,trim)
	if detail==CLOSE:
		box(-31,100,53,18,18,8,"adb0a6",0.23,PI/4)
		block(-31,100,58,6,6,3,trim)
