extends "res://builder.gd"
## The North Road is outside the settlement resource list. Keep every route
## between the road and the three clearings free of random obstacles.
const OAK="613820"
const BRASS="d59b4c"

func woodland(g):
	part("Moor")
	for i in 3150:
		var x=rng.randf_range(-2090,2090)
		var z=rng.randf_range(-6150,-2250)
		if absf(x)<210:
			box(x,1,z,10,2,6,"796042",0.2)
			continue
		for j in 5:
			var a=Vector3(x+rng.randf_range(-15,15),0,z+rng.randf_range(-13,13))
			var b=a+Vector3(4,0,2)
			var t=a+Vector3(rng.randf_range(-6,14),rng.randf_range(10,28),8)
			var c=Color(["95803e","70632d","50582a","855231","646731"][i%5])
			tri(a,b,t,c)
			tri(b,a,t,c)
		if i%8==1:
			box(x,16,z,8,6,9,"c18d4e",0.2)
	var grove=RandomNumberGenerator.new()
	grove.seed=62810
	var trees=[]
	for i in 460:
		var x=grove.randf_range(-2340,2340)
		var z=grove.randf_range(-6410,-2510)
		var p=Vector2(x,z)
		if absf(x)<390 and z> -6030: continue
		if absf(x)<1630 and (absf(z+3150)<460 or absf(z+4600)<460 or absf(z+5470)<320): continue
		if p.distance_to(Vector2(-960,-3930))<380: continue
		if trees.any(func(q):return q.distance_to(p)<185): continue
		trees.append(p)
		# Consume the same height rolls so trees south of the gate stay put.
		if z< -5860:
			if i%7!=0: grove.randf_range(0.8,1.25)
			continue
		if absf(x)<1970 and z> -5860: g.nav.obstacle(x,z,54,54)
		pivot(x,0,z)
		if i%7==0:
			shape([[-2,86,98],[54,65,75],[92,42,41,5,12]],"666659",0.28,0.18)
			continue
		shape([[-4,54,48],[190,28,28]],OAK,0.25)
		part("Spruce"+str(i))
		pivot(x,0,z)
		var h=grove.randf_range(0.8,1.25)
		var color=Color(["243527","414429","845126","273a31","1c3029","303e21"][i%6])
		for j in 4:
			var y=(119+j*64)*h
			var w=(238-j*33)*h
			shape([[y-22,w*0.68,w*0.68],[y,w,w],[y+140*h,11,12]],color.lightened(0.025*j),0.27,0.2)
		part("Forest"+str(i))
		g.canopies.append(get_node("Spruce"+str(i)))
	part("Northgate")
	for side in [-1,1]:
		pivot(side*315,0,-5500)
		g.nav.obstacle(side*315,-5500,182,185)
		for j in 5:
			shape([[j*44,184,184], [j*44+42,180,180]],"706b5c" if j%2 else "645e54",0.2,0.17)
		for x in [-1,1]:
			for z in [-1,1]:
				box(64*x,280,64*z,18,159,18,OAK)
		shape([[344,254,254],[362,260,260],[476,26,26]],"29433f",0.06,0.18)
		box(0,483,0,18,28,18,BRASS)
		box(0,202,99,69,138,6,"256456")
		box(0,210,104,32,32,4,BRASS,0.1,PI/4)
		brazier(0,223,0)
	pivot(0,0,-5500)
	box(0,328,0,530,28,44,OAK)
	for x in range(-180,181,60):
		box(x,291,0,46,58,5,"27564e")
		box(x,257,0,33,33,5,"27564e",0.05,PI/4)
		box(x,290,5,18,18,3,BRASS,0.05,PI/4)
	part("")

func brazier(x,y,z):
	for j in 11:
		var a=j*TAU/11
		box(x+52*cos(a),y+10,z+52*sin(a),29,22,27,"605953",0.22,0,0,-a)
	for i in 5: box(x,y+18+4*i,z,91,12,12,"39261f",0.16,0,0,i*0.83)
	for i in 9:
		var a=x+rng.randf_range(-24,24)
		var b=z+rng.randf_range(-24,24)
		shape([[y+31,24,25,a,b],[y+rng.randf_range(60,108),3,2,a+9,b]],"ffab31" if i%2 else "ffe686",0.15)

func light_at(pos):
	var lamp=OmniLight3D.new()
	lamp.position=pos
	lamp.light_color=Color("ff9e42")
	lamp.omni_attenuation=0.24
	lamp.omni_range=405
	lamp.light_energy=3.4
	add_child(lamp)

func hideout(id):
	part("Hideout")
	var canvas="963f29" if id==0 else "574261"
	for s in [-1,1]:
		box(s*81,105,0,258,10,289,canvas,0.04,-s*0.885)
		for z in [-133,112]:
			box(s*81,109,z,264,12,14,"c4925b",0.06,-s*0.885)
			box(s*81,103,z+10,265,12,10,OAK,0.06,-s*0.885)
		box(s*141,23,0,19,50,312,OAK)
		box(s*82,99,109,187,6,9,BRASS,0.08,-s*0.885)
	box(0,205,0,18,16,325,OAK)
	box(0,103,122,12,207,14,OAK)
	box(0,8,0,244,16,238,"53321f")
	box(67,22,36,83,11,167,"91683c")
	box(-228,156,103,11,316,12,OAK)
	box(-228,303,103,137,9,8,OAK)
	box(-228,228,103,107,145,6,canvas)
	box(-228,151,103,77,77,6,canvas,0.05,PI/4)
	for s in [-1,1]:
		box(-228,223,108,10,93,5,"f5ce85",0.09,0.65*s)
	box(-228,271,107,21,21,5,BRASS,0.05,PI/4)
	for n in 18:
		var x=-304+36*n
		var h=rng.randf_range(110,153)
		shape([[0,33,32,x,-197],[h,33,32,x,-197],[h+34,3,4,x,-197]],"563421" if n%2 else "71472c")
	box(0,79,-174,657,16,17,"39251c")
	brazier(252,0,72)
	light_at(Vector3(252,93,72))
	part("")

func coffer():
	part("Base")
	box(0,27,0,103,51,66,"89532b")
	for y in [8,51]: box(0,y,0,110,9,72,"402820")
	for x in [-39,39]: box(x,29,0,10,54,74,BRASS)
	box(0,47,38,21,21,5,BRASS)
	box(0,47,42,5,9,3,"271e1a")
	part("Lid")
	box(0,9,35,108,18,70,"89532b")
	for x in [-39,39]: box(x,9,35,11,20,73,BRASS)
	part("Coins")
	for i in 40:
		box(rng.randf_range(-42,42),rng.randf_range(55,61),rng.randf_range(-26,26),13,6,13,"ffc659",0.28)
	part("")
	get_node("Lid").position=Vector3(0,55,-35)
	opened(false)

func opened(value):
	get_node("Lid").rotation.x=1.96 if value else 0.0
	get_node("Coins").visible=value
