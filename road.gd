extends "res://builder.gd"
## Model and navigation footprints share the same layout.
var nav=preload("res://trails.gd").new()
var trees=[]
var blocks=[]
var fire
const CAMP=Vector2(1075,150)
const RADIUS=310.0
func _ready():
	part("OldRoad")
	for x in range(-46,46):
		for z in range(-94,46):
			var ground=Color("44482f").lerp(Color("2e3d2a"),rng.randf())
			var u=x*88
			var v=z*88
			tri(Vector3(u,-1,v),Vector3(u+88,-1,v),Vector3(u,-1,v+88),ground)
			tri(Vector3(u+88,-1,v),Vector3(u+88,-1,v+88),Vector3(u,-1,v+88),ground.darkened(0.04))
	var previous=[]
	for j in range(-189,95):
		var across=[]
		var bend=sin(j*0.29)*29
		for d in [-248,-207,-145,-116,-81,0,82,118,144,209,248]:
			var spread = 19 if abs(d)>155 else 7
			across.append(Vector3(bend+d+rng.randf_range(-spread,spread),0,j*44+rng.randf_range(-8,8)))
		if previous:
			for i in 10:
				var base = ["645436","795d41","684b34","6d5136","7c6241"]
				var c=Color(base[mini(i,9-i)]).darkened(0.12+rng.randf()*0.095)
				tri(previous[i],previous[i+1],across[i],c)
				tri(previous[i+1],across[i+1],across[i],c.darkened(rng.randf()*0.05))
		previous=across
	for i in 5300:
		var x=rng.randf_range(-2250,2250)
		var z=rng.randf_range(-2250,2250)
		var verge = abs(x-29*sin(z/150))>rng.randf_range(185,276)
		var size = rng.randf_range(1.5,7.0)*(2.1 if verge else 1.0)
		if i%6==0:
			box(x,0.1,z,size*1.4,size*0.58,size,["615944","544b3c","796d53"][i%5%3],0.22,0,0,rng.randf_range(-1,1))
		else:
			var p=Vector3(x,0.22,z)
			var t=Vector3(size,0,0)
			var f=Vector3(0,0,size*0.55)
			var c = Color("383b22") if verge else Color("59452f")
			if i%11==0: c=Color("9a713f")
			tri(p-t,p-f,p+t,c)
			tri(p+t,p+f,p-t,c)
		if not verge: continue
		for b in 8:
			var root=Vector3(x+rng.randf_range(-11,11),0,z+rng.randf_range(-9,9))
			var tip=root+Vector3(rng.randf_range(-8,8),rng.randf_range(6,23),rng.randf_range(-7,7))
			var w=Vector3(1.7,0,0.7).rotated(Vector3.UP,rng.randf()*PI)
			var c=Color(["88743c","69632e","444b27","55512b","a58546"][b%5]).darkened(rng.randf()*0.27)
			tri(root-w,root+w,tip,c)
			tri(root+w,root-w,tip,c)
	part("Heather")
	for i in 245:
		var x=rng.randf_range(280,1910)*(-1 if i%2 else 1)
		var z=rng.randf_range(-1900,1900)
		for j in 4:
			var h=rng.randf_range(13,32)
			var bx=x+rng.randf_range(-26,26)
			var bz=z+rng.randf_range(-22,22)
			var leaf=Vector3(bx,h,bz)
			tri(Vector3(bx-2,0,bz),leaf,Vector3(bx+2,0,bz),Color("617039"))
			var tint=Color(["b7a5ab","cdaa57","a49b75"][i%3])
			tri(leaf+Vector3(-4,0,-3),leaf+Vector3(5,0,0),leaf+Vector3(0,4,5),tint)
	part("Fence")
	for i in range(-9,10):
		var z=i*145.0
		if i==0: continue
		box(354,45,z,17,103,17,"47301f",0.1,rng.randf_range(-0.04,0.04))
		box(354,97,z,16,2,16,"8b6a43")
		if i!=-1 and i!=9:
			for y in [31,76]:
				box(347,y,z+72,9,12,147,"61442d",0.14,0,rng.randf_range(-0.04,0.04))
				box(342,y,z+6,2,5,5,"373535")
	nav.obstacle(350,-725,26,1180)
	nav.obstacle(350,725,26,1180)
	# Two gate banners lead towards the camp.
	for k in [-1,1]:
		var z=k*146
		box(351,129,z,7,125,7,"462d21")
		box(351,191,z,10,10,10,"be9249",0.25)
		box(350,170,z+k*35,6,6,80,"604333")
		box(349,137,z+k*40,4,61,52,"802a21")
		box(349,109,z+k*40,5,4,52,"d29849")
		box(349,140,z+k*40,5,19,19,"edbb64",0.04,PI/4)
	part("Camp")
	camp()
	part("Outcrops")
	for item in [[-485,292,118],[-607,317,88],[-925,-810,128],[-1030,-766,85],[706,-539,137],[1500,526,123],[1604,468,69],[-1030,880,150],[970,1020,109],[-490,-1050,98],[-698,1243,137],[1190,-1050,130]]:
		var x=item[0]
		var z=item[1]
		var w=item[2]
		part("Rock"+str(blocks.size()))
		var c=Color("565950").lightened(rng.randf()*0.12)
		shape([[-3,w,w,x,z],[w*0.45,w*0.88,w*0.92,x,z],[w*0.65,w*0.60,w*0.65,x+8,z]],c,0.21,0.14)
		nav.obstacle(x,z,w,w)
		blocks.append(Vector2(x,z))
	# Smaller clumps near the road, heavy woods at the boundary.
	var seeded=[Vector2(-488,-206),Vector2(-716,-106),Vector2(-569,-524),Vector2(-935,559),Vector2(649,615),Vector2(577,-730),Vector2(1258,-377)]
	var grove=RandomNumberGenerator.new()
	grove.seed=34131
	for i in range(350):
		var x=grove.randf_range(-2380,2380)
		var z=grove.randf_range(-2390,2390)
		if absf(x)<360 or (x>0 and x<1610 and (absf(z)<540 or (x>799 and z<852 and z>0))): continue
		if x>0 and x<780 and absf(z)<1350: continue
		if absf(x)<945 and absf(z)<1150: continue
		var p=Vector2(x,z)
		var too_close=false
		for existing in seeded:
			if p.distance_to(existing)<(213 if maxf(absf(x),absf(z))<1840 else 125):
				too_close=true
				break
		if not too_close: seeded.append(p)
	for i in seeded.size():
		var p=seeded[i]
		var scale_factor=grove.randf_range(0.75,1.21)
		part("Stump"+str(i))
		pivot(p.x,0,p.y)
		shape([[-7,70,65],[19,48,49],[68,41,41]],"3c2b20",0.28)
		for j in 4:
			var a=j*TAU/4
			box(25*sin(a),6,25*cos(a),14,13,45,"413021",0.2,0,0.16,a)
		part("Trunk"+str(i))
		pivot(p.x,0,p.y)
		shape([[63,41,41],[170,28,28]],"40291b",0.24)
		part("Pine"+str(i))
		pivot(p.x,0,p.y)
		var hue=Color(["263727","1d3027","3d4928","21372e","43452a"][i%5])
		if i%8==1: hue=Color("794522")
		shape([[145,28,28],[289*scale_factor,16,14]],"3d2c1f",0.27)
		for j in 4:
			var y=(124+j*65)*scale_factor
			var w=(227-j*31)*scale_factor
			var tint=hue.lightened(0.026*j)
			shape([[y-16,w*0.59,w*0.59],[y,w,w],[y+120*scale_factor,w*0.12,w*0.12]],tint,0.27,0.19)
		# Individual boughs break up the regular tiers of the canopy.
		for l in 9:
			var a=l*2.4
			var rad=(92-4*l)*scale_factor
			var y=(132+18*l)*scale_factor
			var bx=rad*cos(a)
			var bz=rad*sin(a)
			shape([[y-25,rad*0.68,rad*0.68,bx,bz],[y-9,rad*0.85,rad*0.85,bx,bz],[y+100,7,7,bx*0.27,bz*0.27]],hue.lightened(l*0.012),0.29,0.18)
		trees.append(p)
		if absf(p.x)<1975 and p.y<1975: nav.obstacle(p.x,p.y,54,54)
	part("")
	for i in trees.size():
		var crown=get_node("Pine"+str(i))
		crown.set_meta("pin",trees[i])

func camp():
	# Canvas lean-to, cut logs, supply chests, fire circle.
	pivot(1060,0,-260)
	for side in [-1,1]:
		box(side*71,94,0,232,9,274,"ae8a59",0.05,-side*0.895)
		box(side*80,94,-122,245,11,13,"5a3526",0.06,-side*0.89)
		box(side*77,94,120,242,13,14,"573524",0.06,-side*0.89)
		box(side*64,92,0,218,7,245,"76553d",0.05,-side*0.895)
	box(0,180,0,15,15,311,"503725")
	box(0,88,-121,13,175,13,"37251f")
	box(0,15,0,191,23,184,"493320")
	box(0,26,0,85,11,165,"834030")
	nav.obstacle(1060,-260,312,281)
	pivot(0,0,0)
	nav.obstacle(774,-192,142,102)
	for p in [Vector2(703,-252),Vector2(1290,-176)]:
		box(p.x,32,p.y,79,65,67,"724321")
		for k in [-1,1]:
			box(p.x+k*28,34,p.y,9,69,70,"352e27")
		box(p.x,36,p.y+36,13,14,5,"a67843")
		nav.obstacle(p.x,p.y,82,70)
	pivot(1450,0,133)
	for i in 13:
		var x=54*sin(TAU*i/13)
		var z=54*cos(TAU*i/13)
		box(x,10,z,26,20,28,"58544b",0.27,0,0,TAU*i/13)
	for i in 6:
		box(0,15+i*4,0,88,12,13,"3e271c",0.23,0,0,i*0.8)
	nav.obstacle(1450,133,116,116)
	for side in [-1,1]: box(side*47,67,0,7,144,8,"49311f",0.13,side*0.16)
	box(0,127,0,117,8,8,"673e22")
	box(0,113,0,4,24,4,"373437")
	for side in [-1,1]: box(side*12,94,0,3,34,3,"2c2b29",0.1,side*0.78)
	shape([[58,32,32],[69,53,53],[83,47,47],[86,53,53]],"373637",0.28)
	box(0,87,0,45,3,45,"cc7233",0.29)
	part("Flames")
	pivot(1450,0,133)
	for i in 9:
		var x=rng.randf_range(-23,23)
		var z=rng.randf_range(-23,23)
		shape([[22,21,21,x,z],[rng.randf_range(50,99),2,2,x+8,z]],"ff9826" if i%2 else "ffde61",0.21)
	part("Standard")
	fire=get_node("Flames")
	var glow=material.duplicate()
	glow.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	fire.material_override=glow
	var light=OmniLight3D.new()
	light.light_color=Color("ff7828")
	light.position=Vector3(1450,108,133)
	light.omni_range=418
	light.omni_attenuation=0.18
	light.light_energy=3.5
	add_child(light)
