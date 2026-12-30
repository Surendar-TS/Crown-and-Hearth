extends "res://builder.gd"
## One batch per uniform and weapon. Vertex alpha identifies articulated parts.
## Animation follows the simulation clock, including tactical pause.
const CLOTH=["24656a","943d30"]
const TRIM=["f0c46f","ffad80"]
var batches=[]
var last_tick=-1
var lens=0.0
var camera_transform=Transform3D.IDENTITY

func setup(field):
	if DisplayServer.get_name()=="headless": return
	meadow()
	for variant_id in 4:
		var side=variant_id%2
		for bow in [false,true]:
			var batch=MultiMeshInstance3D.new()
			var mm=MultiMesh.new()
			mm.transform_format=MultiMesh.TRANSFORM_3D
			mm.use_colors=true
			mm.use_custom_data=true
			mm.mesh=uniform(side,bow) if variant_id<2 else distant(side,bow)
			mm.instance_count=field.size_side
			batch.multimesh=mm
			if variant_id>=2: batch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			add_child(batch)
			batches.append(mm)

func refresh(field):
	if not batches: return
	var cam=field.game.cam
	if last_tick==field.ticks and cam.size==lens and cam.transform==camera_transform: return
	lens=cam.size
	camera_transform=cam.transform
	var half=Vector2(lens*0.8+140,lens*0.5+160)
	var local=camera_transform.affine_inverse()
	last_tick=field.ticks
	var used=[0,0,0,0,0,0,0,0]
	for i in range(field.raid.first_guest,field.actors.size()):
		var m=field.actors[i]
		if m.health<=0: continue
		var f=field.raid.states[i]
		var id=int(i>=field.size_side)*2+int(m.weapon_id==3)
		var p=Vector3(m.point.x,0,m.point.y)
		var at=local*p
		if absf(at.x)>half.x or absf(at.y)>half.y: continue
		if lens>2200 or at.x*at.x+at.y*at.y>730*730: id+=4
		var batch=batches[id]
		var basis=Basis(Vector3.UP,m.angle)
		batch.set_instance_transform(used[id],Transform3D(basis,p))
		batch.set_instance_color(used[id],Color.WHITE)
		var step=sin(m.gait)*minf(1,m.speed/100) if m.point.distance_squared_to(field.actors[0].point)<1600*1600 else 0.0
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

func uniform(side,bow):
	part("Uniform")
	var cloth=CLOTH[side]
	var trim=TRIM[side]
	shape([[67,53,36],[101,42,29],[132,55,35],[142,39,27]],cloth)
	box(0,96,0,48,9,34,"452f21",0.17)
	box(0,96,18,12,7,3,trim)
	box(0,124,-18,46,32,6,cloth)
	box(0,134,-22,41,5,3,trim)
	shape([[139,18,18],[148,29,25,0,3],[165,29,25,0,3]],"bc8960")
	box(0,155,16,22,4,3,"48352a")
	shape([[153,36,34],[169,33,31],[180,17,16]],"72777a",0.28)
	box(0,161,0,41,5,39,"a6a59b",0.28)
	box(0,153,19,4,16,4,"93948d")
	for side_x in [-1,1]:
		box(26*side_x,129,0,19,20,34,"636768",0.24)
		var first=vertices.size()
		box(12*side_x,57,0,20,53,22,"42372f",0.17)
		box(12*side_x,23,0,20,40,22,"563724",0.15)
		box(12*side_x,7,6,21,14,33,"39281e")
		mark(first,0.1 if side_x<0 else 0.3)
	var first=vertices.size()
	box(-31,109,6,15,39,18,cloth,0.15,0,-0.38)
	box(-31,98,26,15,16,38,"5b3924")
	if bow:
		box(-31,109,48,5,76,5,"bc8952")
		for d in [-1,1]: box(-31,109+d*56,39,5,42,5,"bc8952",0.1,0,-0.47*d)
		box(-31,109,29,2,145,2,"eee2c1")
	else:
		box(-31,99,38,55,72,11,"574331",0.26)
		box(-31,99,45,49,66,5,cloth,0.26)
		box(-31,99,49,9,60,3,trim)
		box(-31,99,52,19,19,6,"909494",0.2,PI/4)
	mark(first,0.7)
	first=vertices.size()
	box(31,109,5,15,39,18,cloth,0.15,0,-0.38)
	box(31,99,25,15,16,38,"573824")
	box(31,100,42,14,15,15,"bf8b63")
	if not bow:
		box(31,114,46,24,5,7,trim)
		box(31,143,56,8,62,5,"ccd1ca",0.12,0,0.31)
	mark(first,0.5)
	return finish_mesh()

# At command zoom a helmet spans 6–13 pixels. Use plain faces in place
# of bevels and model contact shade instead of a second shadow pass.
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

func distant(side,bow):
	part("Ranks")
	var cloth=CLOTH[side]
	var trim=TRIM[side]
	block(0,106,0,55,72,35,cloth)
	block(0,96,0,56,9,37,"503623")
	block(0,130,-19,46,7,4,trim)
	block(0,151,3,28,21,26,"af8057")
	block(0,167,0,36,22,34,"7f8281")
	block(0,160,0,43,5,40,"bdbbac")
	for k in [-1,1]:
		var leg=vertices.size()
		block(13*k,36,0,19,72,24,"433328")
		mark(leg,0.1 if k<0 else 0.3)
	var arm=vertices.size()
	block(-29,105,15,15,42,42,cloth)
	if bow: block(-32,108,42,6,120,7,"cc9757")
	else:
		block(-31,100,40,53,67,12,cloth)
		block(-31,100,48,10,62,4,trim)
	mark(arm,0.7)
	arm=vertices.size()
	block(30,108,15,15,43,42,cloth)
	if not bow: block(31,132,40,9,79,7,"dedbca")
	mark(arm,0.5)
	var a=Vector3(-32,0,-17)
	var b=Vector3(31,0,-20)
	var c=Vector3(45,0,26)
	var d=Vector3(-22,0,30)
	tri(a,b,c,Color("333423"))
	tri(a,c,d,Color("333423"))
	return finish_mesh()

func finish_mesh():
	part("")
	var model=get_child(get_child_count()-1)
	var mesh=model.mesh
	var shader_material=ShaderMaterial.new()
	shader_material.shader=preload("res://field_troops.gdshader")
	mesh.surface_set_material(0,shader_material)
	model.free()
	return mesh

func meadow():
	part("BriarMeadow")
	for x in range(-39,39):
		for z in range(-39,39):
			var p=Vector3(x*230,-2,z*230)
			var c=Color("64673b").lerp(Color("39492e"),0.45+0.18*sin(x*0.8+z*0.5)+rng.randf_range(-0.12,0.12))
			var a=Vector3.RIGHT*230
			var b=Vector3.BACK*230
			tri(p,p+a,p+b,c)
			tri(p+a,p+a+b,p+b,c.darkened(0.025))
	for i in 3800:
		var p=Vector3(rng.randf_range(-4200,4200),0,rng.randf_range(-4200,4200))
		var d=Vector3(8,0,4)*rng.randf_range(0.5,2.0)
		tri(p-d,p+d,p+Vector3(-3,13,3),Color("8b884a") if i%3 else Color("454623"))
	for j in 4:
		for n in range(-16,17):
			var at=Vector3(n*200,0,3180).rotated(Vector3.UP,j*PI/2)
			box(at.x,49,at.z,13,98,13,"59422d")
			box(at.x,81,at.z,15,8,15,"e5c784")
			at+=at.normalized()*rng.randf_range(300,1000)
			pivot(at.x,0,at.z)
			box(0,100,0,36,200,36,"593f29")
			var h=rng.randf_range(260,470)
			shape([[85,260,260],[h,10,10]],"2c4232",0.28)
			shape([[h*0.54,210,210],[h+94,7,7]],"334e38",0.28)
			pose=Transform3D.IDENTITY
	part("")
