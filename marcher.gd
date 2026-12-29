extends Node3D
## Runtime skin for the modular workshop mesh. Local +Z is forward.
const Figure=preload("res://figure.gd")
const HIP=86.0
const LEG=76.0
const WALK=144.0
const RUN=325.0
var rig=Skeleton3D.new()
var bind=Skin.new()
var rest=[]
var gait=0.0
var breath=0.0
var blend=0.0
var sprint=0.0
var speed=0.0
var waiting=0.0
var squeezing=0.0
var repath_delay=0.0
var check_at=0.0
var checkpoint=Vector2.INF
var health=100
var role=0
var next_job=0.0
var satiety=85.0
var energy=90.0

func pace():
	return (RUN if running else WALK)*condition()

var targets:Array[Vector2]=[]
var route:Array[Vector2]=[]
var running=false
var point:Vector2:
	get: return Vector2(position.x,position.z)
	set(p): position=Vector3(p.x,0,p.y)

func joint(title,parent,at):
	var index=rig.get_bone_count()
	rig.add_bone(title)
	var local=at
	if parent>=0:
		rig.set_bone_parent(index,parent)
		local-=rest[parent]
	rig.set_bone_rest(index,Transform3D(Basis.IDENTITY,local))
	rest.append(at)
	bind.add_bind(index,Transform3D(Basis.IDENTITY,-at))

func setup(style,idx):
	breath=idx*1.721
	gait=fposmod(idx*0.27,1.0)
	rig.name="Skeleton3D"
	add_child(rig)
	joint("Hips",-1,Vector3(0,HIP,0))
	joint("Spine",0,Vector3(0,98,0))
	joint("Head",1,Vector3(0,148,0))
	for side in [-1,1]:
		var tag="L" if side<0 else "R"
		var root=rig.get_bone_count()
		joint("Thigh"+tag,0,Vector3(side*10,HIP,0))
		joint("Shin"+tag,root,Vector3(side*11,48,0))
		joint("Foot"+tag,root+1,Vector3(side*11,10,0))
		joint("Arm"+tag,1,Vector3(side*23,132,0))
		joint("Elbow"+tag,root+3,Vector3(side*26,101,0))
	rig.reset_bone_poses()
	var source=Figure.new()
	source.build(style)
	for module in source.get_children():
		skin_module(module)
	source.free()
	init_gear()
	animate(0.0)

func skin_module(module):
	var data=module.mesh.surface_get_arrays(0)
	var title=String(module.name)
	var joints=PackedInt32Array()
	var weights=PackedFloat32Array()
	var first=3 if title.ends_with("L") else 8
	for v in data[Mesh.ARRAY_VERTEX]:
		var a=0
		var b=0
		var mix=0.0
		match title:
			"LegL","LegR":
				a=first if v.y>27 else first+1
				b=a+1
				mix=1.0-smoothstep(42,54,v.y) if v.y>27 else 1.0-smoothstep(11,21,v.y)
			"SleeveL","SleeveR":
				a=first+3
				b=first+4
				mix=1.0-smoothstep(95,107,v.y)
			"Face","Whiskers","Hair","Headwear":
				a=2
			"Mantle","Baldric":
				a=1
			"Coat":
				if v.y<86:
					b=(3 if v.x<0 else 8)+(1 if v.y<44 else 0)
					mix=(1.0-smoothstep(70,86,v.y))*clampf(absf(v.x)/12.0,0.20,0.79)
				else:
					b=1
					mix=smoothstep(93,110,v.y)
		joints.append(a)
		joints.append(b)
		joints.append(0)
		joints.append(0)
		weights.append(1.0-mix)
		weights.append(mix)
		weights.append(0.0)
		weights.append(0.0)
	data[Mesh.ARRAY_BONES]=joints
	data[Mesh.ARRAY_WEIGHTS]=weights
	var part=MeshInstance3D.new()
	part.name=title
	part.mesh=ArrayMesh.new()
	part.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	part.mesh.surface_set_material(0,module.mesh.surface_get_material(0))
	rig.add_child(part)
	part.skeleton=NodePath("..")
	part.skin=bind
	part.custom_aabb=AABB(Vector3(-72,-12,-97),Vector3(144,228,194))

func animate(dt):
	breath+=dt*2.25
	blend=move_toward(blend,clampf(speed/100.0,0,1),dt*7)
	sprint=move_toward(sprint,clampf((speed-WALK)/(RUN-WALK),0,1),dt*5)
	var stride=lerpf(148,214,sprint)
	gait=fposmod(gait+dt*speed/stride,1.0)
	var phase=gait*TAU
	var sway=sin(phase)*blend
	var bob=blend*(-4.8+3.5*cos(phase*2.0)+sprint*(2.5*cos(phase*2.0)-1.0))
	equipment.rotation.x=0.26
	basket.position.y=90+bob
	rig.set_bone_pose_position(0,Vector3(-1.8*sway,HIP+bob,0))
	rig.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(0.011*sin(breath)+blend*(0.05+sprint*0.15),0.085*blend*cos(phase),0.027*sway)))
	rig.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-0.11*blend*sprint,0.06*sin(breath*0.58)-0.06*blend*cos(phase),-0.02*sway)))
	for side in 2:
		var t=fposmod(gait+side*0.5,1.0)
		var root=3+side*5
		# Plant a foot for the support phase. Solve the thigh and knee angles
		# for a planted ankle and a raised, swinging ankle on the way back.
		var stance=lerpf(0.50,0.34,sprint)
		var u=clampf((t-stance)/(1.0-stance),0,1)
		var lift=sin(PI*u)
		var reach=stride*stance*0.5
		var z=reach*(1-2*t/stance if t<stance else 2*smoothstep(0,1,u)-1)
		z*=blend
		var down=LEG+bob-lift*(12+13*sprint)*blend
		var bend=acos(clampf(Vector2(z,down).length()/LEG,0,1))
		var upper=atan2(z,down)+bend
		rig.set_bone_pose_rotation(root,Quaternion(Vector3.LEFT,upper))
		rig.set_bone_pose_rotation(root+1,Quaternion(Vector3.RIGHT,2*bend))
		rig.set_bone_pose_rotation(root+2,Quaternion(Vector3.RIGHT,upper-2*bend+lift*blend*0.28))
		var arm=cos(TAU*t)*blend*(0.36+0.26*sprint)
		rig.set_bone_pose_rotation(root+3,Quaternion(Vector3.RIGHT,arm+0.055+0.24*sprint+0.017*sin(breath)))
		rig.set_bone_pose_rotation(root+4,Quaternion(Vector3.LEFT,0.11+blend*(0.10+0.61*sprint)))
	work_pose()

# jobs mirrors the movement queue. A null entry is a plain move order.
var jobs=[]
var current=null
var elapsed=0.0
var goods=[0,0]
var tool=-1
var auto_haul=true
var equipment
var basket

func init_gear():
	var joint_node=BoneAttachment3D.new()
	rig.add_child(joint_node)
	joint_node.bone_idx=7
	equipment=preload("res://craft.gd").new()
	joint_node.add_child(equipment)
	equipment.position=Vector3(-2,-31,4)
	equipment.tools()
	basket=preload("res://craft.gd").new()
	add_child(basket)
	basket.position=Vector3(0,90,-32)
	basket.pack()
	refresh_gear()

func refresh_gear():
	var sleeping=current!=null and current.kind==6
	show_kit(sleeping)
	rig.visible=not sleeping or current.label=="Cot"
	rig.transform=Transform3D.IDENTITY
	basket.visible=load_count()>0 and not sleeping and not armed
	for i in 4:
		basket.get_node("Log"+str(i)).visible=i<goods[0]
		basket.get_node("Ore"+str(i)).visible=i>=goods[0] and i<load_count()
	var using_tool=tool
	if current!=null:
		using_tool=current.kind
		if using_tool in [7,8]: using_tool=0 if using_tool==7 else 2
	equipment.visible=not armed and using_tool>=0 and using_tool<3
	for i in 3:
		equipment.get_child(i).visible=using_tool==i

func load_count():
	return goods[0]+goods[1]

func work_pose():
	if current==null: return
	var kind=current.kind
	if kind==6:
		if current.label=="Cot":
			rig.global_transform=current.mesh.global_transform*Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(0,53,84))
		return
	var f=fmod(elapsed,1.0)
	var hit=smoothstep(0.0,0.52,f)-smoothstep(0.52,0.78,f)
	var dip=1.0-hit
	var low=kind not in [0,3]
	rig.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3((0.37 if low else 0.17)*dip,0.25*hit-0.15,0.04*hit)))
	rig.set_bone_pose_rotation(2,Quaternion(Vector3.RIGHT,0.16))
	rig.set_bone_pose_rotation(6,Quaternion(Vector3.LEFT,0.72+hit*1.13))
	rig.set_bone_pose_rotation(7,Quaternion(Vector3.LEFT,0.32+0.38*hit))
	rig.set_bone_pose_rotation(11,Quaternion(Vector3.LEFT,0.37+0.31*hit))
	rig.set_bone_pose_rotation(12,Quaternion(Vector3.LEFT,0.52))
	# The handle lies across the palm, perpendicular to the forearm.
	equipment.rotation.x=1.55

var blade
var buckler
var armed=false

func condition():
	return (0.8 if minf(energy,satiety)<20 else 1.0)*(0.8 if health<50 else 1.0)

const Craft=preload("res://craft.gd")
var weapon_id=-1
var shield_on=false
var offhand
var chest
var vest
var bow
var shaft
var quiver
var stowed
var back_shield
var using_bow=false

func attachment(bone):
	var node=BoneAttachment3D.new()
	rig.add_child(node)
	node.bone_idx=bone
	return node

func outfit(kind,protection,shield,hostile=false):
	if chest==null:
		chest=attachment(1)
		offhand=attachment(12)
		buckler=Craft.new()
		offhand.add_child(buckler)
		buckler.position=Vector3(3,-31,2)
		buckler.rotation=Vector3(1.12,0.20,0)
		buckler.shield(hostile)
	for piece in [vest,blade,bow,shaft,quiver,stowed,back_shield]:
		if is_instance_valid(piece):
			piece.hide()
			piece.queue_free()
	bow=null
	shaft=null
	vest=null
	quiver=null
	back_shield=null
	weapon_id=kind
	shield_on=shield and kind!=3
	if protection>=5:
		vest=Craft.new()
		chest.add_child(vest)
		vest.armour(protection)
		vest.position.y=-2
	blade=Craft.new()
	equipment.get_parent().add_child(blade)
	blade.position=equipment.position
	blade.weapon(2 if kind==3 else kind)
	var back=-28 if rig.has_node("Mantle") else -18
	stowed=Craft.new()
	chest.add_child(stowed)
	if kind==3:
		bow=Craft.new()
		offhand.add_child(bow)
		bow.longbow()
		bow.position=Vector3(0,-31,0)
		bow.rotation.x=PI/2
		shaft=Craft.new()
		bow.add_child(shaft)
		shaft.arrow()
		quiver=Craft.new()
		chest.add_child(quiver)
		quiver.quiver()
		quiver.position=Vector3(-10,9,back)
		quiver.rotation.z=0.32
		stowed.longbow()
		stowed.position=Vector3(12,7,back-2)
		stowed.rotation=Vector3(0,0.5,-0.52)
	else:
		stowed.weapon(kind)
		stowed.position=Vector3(-21,32,back-1)
		stowed.basis=Basis(Vector3.BACK,0.59)*Basis(Vector3.RIGHT,PI/2)
		if shield_on and not hostile:
			back_shield=Craft.new()
			chest.add_child(back_shield)
			back_shield.shield(false)
			back_shield.position=Vector3(0,11,back-8)
			back_shield.rotation.y=PI
			back_shield.scale=Vector3.ONE*0.85
	if rig.has_node("Sidearm"): rig.get_node("Sidearm").hide()
	refresh_gear()

func arm(kind,enemy):
	if weapon_id!=kind: outfit(kind,-1,kind!=3,enemy)
	armed=true
	using_bow=kind==3
	refresh_gear()

func show_kit(sleeping):
	if not stowed: return
	stowed.visible=not sleeping and not armed and not load_count()
	if back_shield: back_shield.visible=stowed.visible
	if quiver:
		quiver.visible=not sleeping and (armed or not load_count())
		bow.visible=armed and using_bow
	blade.visible=armed and not using_bow
	buckler.visible=armed and shield_on

func disarm():
	armed=false
	rig.transform=Transform3D.IDENTITY
	refresh_gear()
	animate(0)

func bow_pose(f,wind_time):
	var draw=1.0-f.wind/wind_time if f.wind>0 else 0.0
	var pull=smoothstep(0,0.83,draw)
	var recoil=f.follow/0.31
	var ready=0.36+0.64*maxf(pull,recoil)
	rig.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(0.03,-0.46*ready,0)))
	rig.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(0,0.46*ready,0)))
	rig.set_bone_pose_rotation(11,Quaternion.from_euler(Vector3(-0.54-ready*0.91,0.24*ready,0.08)))
	rig.set_bone_pose_rotation(12,Quaternion(Vector3.LEFT,0.12))
	bow.rotation=Vector3(0.66+ready*0.91,0.17,-0.15)
	bow.draw_string_to(22*pull)
	shaft.visible=f.wind>0
	var nock=Vector3(-22*pull*0.26,0,-23-22*pull)
	shaft.scale.z=1.23
	shaft.rotation.y=atan2(-3-nock.x,-nock.z)
	shaft.position=nock+shaft.basis.z*62
	# Fit the drawing arm to the string in spine space. The elbow moves
	# outward as the hand approaches the anchor point at the cheek.
	var grip=rig.get_bone_global_pose(1).affine_inverse()*rig.get_bone_global_pose(12)*bow.transform
	var upper=rig.get_bone_rest(7).origin
	var delta=grip*nock-rig.get_bone_rest(6).origin
	var axis=delta.normalized()
	var pole=Vector3(-1,-0.76+pull*0.55,0.47)
	var bend=(pole-axis*axis.dot(pole)).normalized()
	var half=minf(30.95,delta.length()*0.5)
	var elbow=axis*half+bend*sqrt(31*31-half*half)
	var turn=Quaternion(upper.normalized(),elbow.normalized())
	rig.set_bone_pose_rotation(6,turn)
	rig.set_bone_pose_rotation(7,Quaternion(Vector3.DOWN,turn.inverse()*(delta-elbow).normalized()))

func battle_pose(f,wind_time):
	if health<=0:
		rig.transform=Transform3D(Basis(Vector3.RIGHT,-PI/2),Vector3(0,19,75))
		blade.hide()
		buckler.hide()
		if bow: bow.hide()
		return
	using_bow=weapon_id==3 and f.get("ranged",true)
	show_kit(false)
	if quiver:
		for i in 8: quiver.get_child(i+1).visible=i<f.get("ammo",8)
	if f.has("dodge"):
		rig.set_bone_pose_rotation(1,Quaternion(Vector3.RIGHT,0.1+0.55*f.dodge))
		rig.set_bone_pose_rotation(2,Quaternion(Vector3.RIGHT,-0.3*f.dodge))
		return
	if using_bow:
		bow_pose(f,wind_time)
		return
	var swing=1.0-f.wind/wind_time if f.wind>0 else 0.0
	var coil=smoothstep(0.0,0.62,swing)-smoothstep(0.62,1.0,swing)
	var follow=smoothstep(0.7,1.0,swing)
	if f.follow>0:
		follow=smoothstep(0,0.31,f.follow)
	if f.get("bash",false):
		var thrust=follow if f.follow>0 else 1.0-f.wind/0.19
		rig.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(0.12+0.22*thrust,-0.58*thrust,0)))
		rig.set_bone_pose_rotation(11,Quaternion(Vector3.LEFT,0.8+0.64*thrust))
		rig.set_bone_pose_rotation(12,Quaternion(Vector3.LEFT,0.85-0.7*thrust))
		return
	var recoil=sin(PI*f.hit/0.22)
	var aid=0.8 if f.tending>0 else 0.0
	var block=1.0 if f.guard else 0.0
	var turn=-0.41*coil+0.55*follow
	var lean=0.1+0.21*follow+aid-0.31*recoil
	rig.set_bone_pose_rotation(1,Quaternion.from_euler(Vector3(lean,turn,0.04*coil)))
	rig.set_bone_pose_rotation(2,Quaternion.from_euler(Vector3(-0.5*lean,-turn,0)))
	rig.set_bone_pose_rotation(6,Quaternion.from_euler(Vector3(-0.56-1.38*coil-0.84*follow,0,-0.24-0.4*coil)))
	rig.set_bone_pose_rotation(7,Quaternion(Vector3.LEFT,0.42+0.58*coil-0.32*follow))
	rig.set_bone_pose_rotation(11,Quaternion.from_euler(Vector3(-0.57-0.25*block,-0.19,0.17)))
	rig.set_bone_pose_rotation(12,Quaternion(Vector3.LEFT,0.58+0.25*block))
	blade.rotation=Vector3(0.22+1.44*follow+0.15*coil,0.12,0.1)
