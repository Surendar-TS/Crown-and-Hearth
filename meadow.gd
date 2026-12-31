extends "res://builder.gd"
## Visual scenery only. The entire playable square stays open and level.
const BLADES=["878044","707537","485128","5c632b","a58546"]
const BLOOMS=["d0abc1","edbc54","f4e8be"]
const EARTH=["504930","695237","795c3c","63472f","785c40","645338","584930"]

# Only immutable geometry is reused. The scene nodes belong to each battle.
static var scenery=[]

func build(edge):
	if not scenery:
		generate(edge)
		for child in get_children(): scenery.append(child.mesh)
	else:
		for mesh in scenery:
			var instance=MeshInstance3D.new()
			instance.mesh=mesh
			add_child(instance)
	get_child(0).cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func generate(edge):
	part("Pasture")
	var previous=[]
	for z in range(-37,38):
		var row=[]
		for x in range(-37,38):
			var p=Vector3(ground_axis(x),-2,ground_axis(z))
			if previous and row:
				var i=row.size()
				var light=0.48+0.19*sin(p.x/327+p.z/190)+0.16*cos(p.z/352-p.x/204)
				var c=Color("334329").lerp(Color("53552d"),light+rng.randf_range(-0.18,0.18))
				tri(previous[i-1],previous[i],row.back(),c)
				tri(previous[i],p,row.back(),c.darkened(rng.randf_range(-0.06,0.06)))
			row.append(p)
		previous=row
	track()
	part("")
	# Separate chunks let the renderer cull ground cover outside the close view.
	for x in range(-4,4):
		for z in range(-4,4):
			part("Herbs_%d_%d"%[x,z])
			herbs(x*900,z*900)
	for side in 4:
		part("Hedgerow"+str(side))
		border(edge,side*PI/2)
	part("")

# The distant apron only comes into view at the widest, shallowest angles.
func ground_axis(i):
	return i*126+signi(i)*maxi(0,absi(i)-32)*1400+rng.randf_range(-41,41)

func bend(z):
	return 0.35*z+155*sin(z/445.0)-215

func track():
	var previous=[]
	for j in range(-120,121):
		var row=[]
		var z=j*48.0
		var width=0.93+0.18*sin(j*0.26)
		for x in [-146,-108,-72,-46,28,53,89,131]:
			var spread=21 if abs(x)>115 else 8
			var p=Vector3(bend(z)+width*x+rng.randf_range(-spread,spread),-0.8,z+rng.randf_range(-9,9))
			if previous and row:
				var i=row.size()
				var c=Color(EARTH[i-1]).darkened(rng.randf_range(0.02,0.16))
				tri(previous[i-1],previous[i],row.back(),c)
				tri(previous[i],p,row.back(),c.darkened(rng.randf()*0.09))
			row.append(p)
		previous=row

func herbs(x,z):
	for i in 64:
		var p=Vector3(x+rng.randf()*900,0,z+rng.randf()*900)
		var verge=absf(p.x-bend(p.z))>rng.randf_range(95,155)
		var w=rng.randf_range(4,14) if verge else rng.randf_range(2,7)
		var a=Vector3(w,0,w*0.24)
		var b=Vector3(-w*0.23,0,w*0.65)
		var soil=Color("424326") if verge else Color("503c27")
		tri(p-a,p-b,p+a,soil)
		tri(p+a,p+b,p-a,soil)
		if i%6==0:
			# Low fieldstones sunk into the turf.
			var tip=p+Vector3(1,w*0.46,1)
			var stone=Color(["7b715a","62584b","90836b"][rng.randi_range(0,2)])
			var ring=[a,b,-a,-b,a]
			for k in 4: tri(p+ring[k],p+ring[k+1],tip,stone)
		elif verge:
			for j in (3 if i%3==0 else 1):
				var root=p+Vector3(rng.randf_range(-32,32),0,rng.randf_range(-28,28)) if j else p
				for k in 6:
					var foot=root+Vector3(rng.randf_range(-9,9),0,rng.randf_range(-8,8))
					var tip=foot+Vector3(rng.randf_range(-7,10),rng.randf_range(7,22),rng.randf_range(-7,7))
					var blade=Vector3(2,0,0).rotated(Vector3.UP,rng.randf()*PI)
					var c=Color(BLADES[k%5]).darkened(rng.randf()*0.22)
					tri(foot-blade,foot+blade,tip,c)
					tri(foot+blade,foot-blade,tip,c)
					if i%7==0 and k<2:
						tri(tip-Vector3(4,0,3),tip+Vector3(5,1,-1),tip+Vector3(0,2,5),Color(BLOOMS[i%3]))

func border(edge,angle):
	pose=Transform3D(Basis(Vector3.UP,angle),Vector3.ZERO)
	for n in range(-18,19):
		if abs(n)<2: continue
		var x=n*170
		var z=edge+100
		box(x,46,z,16,98,16,"513322",0.13,rng.randf_range(-0.05,0.05))
		box(x,96,z,17,4,17,"96714a")
		if n!=-2 and n!=18 and rng.randf()>0.11:
			for y in [32,73]: box(x+85,y,z,174,12,11,"69472d",0.1,rng.randf_range(-0.035,0.035))
	for i in 70:
		var at=Vector3(rng.randf_range(-4260,4260),0,edge+rng.randf_range(340,1420)).rotated(Vector3.UP,angle)
		pivot(at.x,0,at.z,0,0,rng.randf()*PI)
		var h=rng.randf_range(260,510)
		var w=h*0.64
		var c=Color(["2c4232","374930","45532e","54522a"][i%4])
		shape([[-4,52,52],[h*0.62,29,29]],"503520")
		for j in 3:
			shape([[h*(0.21+j*0.22),w,w],[h*(0.78+j*0.18),9,9]],c.lightened(j*0.03),0.29,0.11)
			w*=0.78
