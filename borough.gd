extends "res://builder.gd"
## Timber frames, bell gable, stone hearth and a paved market square.
const BEAM="432a21"
const PINE="8a5732"
const BRASS="d2a553"
const SLATE="364f55"
const RED="913d2c"
const CREAM="e1ba7a"
const STONE="716962"
var lamps=[]
var hearth
var smoke=[]
var chimneys=[]
var nav

func build(g):
	nav=g.nav
	part("Highlands")
	for j in range(-112,-93):
		for i in range(-46,46):
			var x=i*88
			var z=j*88
			var c=Color("3e462e").darkened(rng.randf()*0.21)
			tri(Vector3(x,-1,z),Vector3(x+88,-1,z),Vector3(x,-1,z+88),c)
			tri(Vector3(x+88,-1,z),Vector3(x+88,-1,z+88),Vector3(x,-1,z+88),c.darkened(0.05))
	for i in 160:
		var p=Vector2(rng.randf_range(-2600,2600),rng.randf_range(-8690,-5950))
		if absf(p.x)<1590 and p.y> -7960: continue
		var h=rng.randf_range(0.6,1.2)
		if absf(p.x)<1960 and p.y> -7760: nav.obstacle(p.x,p.y,54,54)
		pivot(p.x,0,p.y)
		shape([[0,53,53],[180,27,27]],BEAM,0.25)
		for j in 3:
			var y=(107+j*81)*h
			var w=(265-j*48)*h
			shape([[y-10,w,w],[y+200*h,20,20]],["233933","414725","35412b"][i%3],0.24,0.19)
	part("Setts")
	# Staggered stone courses with a worn edge where the road widens.
	for j in 51:
		var z=-7720+j*38
		var span=29 if z< -6180 else maxi(6,29-2*(j-40))
		for i in range(-span,span+1):
			if absi(i)>span-3 and rng.randf()<0.45: continue
			var x=52*i+26*(j%2)
			var tint=Color(["72685a","827564","6f665a","887b67","695e50"][rng.randi_range(0,4)])
			if i%10==0: tint=tint.lightened(0.08)
			var c=tint.darkened(rng.randf()*0.14)
			var a=Vector3(x,1.3,z)
			tri(a,a+Vector3(50,0,0),a+Vector3(1,0,36),c)
			tri(a+Vector3(50,0,0),a+Vector3(50,0,36),a+Vector3(1,0,36),c.darkened(0.025))
	part("Guildhall")
	house(0,-7460,SLATE,"d1af80",true)
	pivot(0,0,-7460)
	for i in [-1,1]:
		box(i*74,463,0,16,150,18,BEAM)
		box(i*74,463,70,16,150,18,BEAM)
	shape([[521,225,217,0,31],[540,220,218,0,31],[661,23,23,0,31]],SLATE,0.06)
	box(0,674,31,12,94,12,BRASS)
	box(52,708,31,100,45,5,"286459")
	box(52,709,34,23,23,4,BRASS,0.07,PI/4)
	shape([[439,81,83,0,32],[450,79,77,0,32],[466,52,52,0,32],[497,49,49,0,32],[506,15,15,0,32]],BRASS,0.25)
	box(0,512,31,10,43,9,BEAM)
	part("RowanInn")
	house(-545,-7030,RED,"d3a36b")
	pivot(-545,0,-7030)
	for s in [-1,1]:
		barrel(183*s,217)
		nav.obstacle(-545+183*s,-6813,61,62)
	box(-90,239,226,12,13,166,BEAM)
	box(-90,177,276,11,89,90,"26524a")
	for side in [-1,1]:
		box(-90+side*7,181,276,4,41,38,BRASS)
		box(-90+side*8,204,276,4,8,48,"fff0c5")
	part("Forge")
	house(560,-7030,"484751","ab7c55")
	pivot(417,0,-6800)
	shape([[0,163,112],[77,163,112],[88,156,102]],"575351",0.09)
	for j in range(-2,3): box(j*31,81,51,29,21,14,"8a6851")
	for i in 11:
		var x=rng.randf_range(-58,58)
		shape([[85,28,21,x,2],[rng.randf_range(117,156),4,4,x+10,2]],"ffc247" if i%2 else "ef6626")
	nav.obstacle(417,-6800,162,114)
	hearth=glow(Vector3(420,153,-6760),410)
	pivot(682,0,-6770)
	shape([[0,76,72],[52,62,59]],PINE,0.23)
	shape([[52,84,53],[62,58,42],[79,44,38],[95,91,46]],"393947",0.12)
	box(0,99,0,114,10,49,"737480")
	box(9,112,0,11,10,86,PINE,0.1,0,0,0.58)
	box(31,115,31,52,24,26,"3c4146",0.15,0,0,0.58)
	nav.obstacle(682,-6770,90,70)
	part("Cottages")
	for side in [-1,1]:
		house(side*1180,-7160,"805333","bc8754")
		house(side*1180,-6510,SLATE if side==1 else "895038","d4ac7a")
	part("Fountain")
	pivot(-356,0,-6460)
	for row in 3:
		for j in 12:
			var a=(j+0.5*(row%2))*TAU/12.0
			box(87*sin(a),13+24*row,87*cos(a),44,23,27,"90816a" if row==2 else STONE,0.13,0,0,a)
	shape([[43,159,159],[49,159,159]],"285359",0.29)
	for side in [-1,1]:
		box(side*89,132,0,13,191,16,BEAM)
		box(0,243,side*49,244,12,132,SLATE,0.06,0,side*0.62)
	box(0,282,0,248,14,13,BEAM)
	box(0,192,0,208,11,12,PINE)
	box(-19,153,0,4,87,4,"b08458")
	shape([[79,42,42,-19,0],[112,54,54,-19,0]],PINE)
	nav.obstacle(-356,-6460,204,201)
	part("GreenMarket")
	var stall=preload("res://craft.gd").new()
	add_child(stall)
	stall.market_stall()
	stall.part("")
	stall.position=Vector3(510,0,-6400)
	nav.obstacle(510,-6400,285,213)
	pivot(510,0,-6400)
	for s in [-1,1]:
		barrel(s*182,28)
		nav.obstacle(510+s*182,-6372,63,63)
	part("Festival")
	for side in [-1,1]:
		pivot(side*735,0,-6050)
		box(0,155,0,14,316,14,BEAM)
		box(0,303,0,26,26,26,BRASS)
		box(0,232,0,34,53,34,"ffba54")
		for y in [202,260]: box(0,y,0,48,10,48,BEAM)
		glow(Vector3(side*735,240,-6012),401)
		nav.obstacle(side*735,-6050,23,23)
	for j in 24:
		var x=-704+j*61.25
		var y=245+53*pow(x/735,2)
		pivot(x,y,-6050,0.14*x/735)
		box(0,0,0,65,4,4,BEAM)
		var color=["236356","cd9147","923c2d","eec687"][j%4]
		box(0,-18,0,43,34,4,color)
		box(0,-35,0,30,30,4,color,0.04,PI/4)
		box(0,-21,3,13,13,3,CREAM,0.05,PI/4)
	part("")
	for i in chimneys.size():
		for j in 3:
			part("Wisp%d_%d"%[i,j])
			shape([[-12,36,36],[3,53,53],[22,31,31]],"aca698",0.24)
			part("")
			smoke.append(get_node("Wisp%d_%d"%[i,j]))

func house(x,z,tiles,plaster,hall=false):
	nav.obstacle(x,z,436,345)
	pivot(x,0,z)
	box(0,29,0,442,55,342,STONE)
	box(0,149,0,411,199,321,plaster)
	for s in [-1,1]:
		for y in [55,233]: box(0,y,161*s,435,18,18,BEAM)
		for xx in [-202,-70,70,202]: box(xx,144,161*s,17,205,17,BEAM)
		for k in range(-2,3):
			box(s*132,135+k*15,174,72,14,8,"efb35c" if k%2 else "fecc80")
		for yy in [91,131,177]: box(s*132,yy,181,85,8,9,BEAM)
		box(s*132,134,182,8,91,10,BEAM)
		box(s*207,142,0,15,190,15,BEAM)
		box(s*207,142,90,15,236,15,BEAM,0.09,0,0.66)
		box(s*207,142,-90,15,236,15,BEAM,0.09,0,-0.66)
		for y in [55,229]: box(s*210,y,0,19,17,342,BEAM)
		for i in 5:
			var tint=Color(tiles).lightened(i*0.012)
			box(s*(205-i*45),251+34*i,0,71,19,406,tint,0.045,-s*0.65)
		for zz in [-194,194]: box(s*115,319,zz,302,16,16,BEAM,0.06,-s*0.65)
	for j in 9:
		box(0,244+j*17,0,396-j*42,18,329,plaster)
	box(0,405,0,28,26,430,BEAM)
	box(0,316,169,17,155,13,BEAM)
	for s in [-1,1]: box(s*55,288,170,13,150,13,BEAM,0.06,-s*0.76)
	for j in 7: box(-48+j*16,97,167,15,163,18,PINE if j%2 else "77482c")
	for y in [48,161]: box(0,y,178,113,11,7,BEAM)
	box(37,102,183,11,11,10,BRASS)
	box(0,14,187,149,25,46,STONE)
	for s in [-1,1]:
		box(s*71,111,189,17,32,17,"ffb545")
		for y in [92,129]: box(s*71,y,189,22,7,22,BEAM)
	if not hall:
		box(138,345,-75,72,218,66,STONE)
		box(138,453,-75,89,21,80,"524740")
		if absf(x)<900: chimneys.append(Vector3(x+138,464,z-75))
	glow(Vector3(x,138,z+253),355)

func barrel(x,z):
	shape([[0,56,56,x,z],[39,70,70,x,z],[82,55,55,x,z]],"8c542f",0.27)
	for y in [14,63]: box(x,y,z,65,8,65,"454344",0.25)

func glow(at,radius):
	var light=OmniLight3D.new()
	light.light_color=Color("ff9c45")
	light.omni_attenuation=0.22
	light.omni_range=radius
	light.position=at
	add_child(light)
	lamps.append(light)
	return light

func update_lamps(time,hour):
	for lamp in lamps: lamp.light_energy=2.4 if hour<6 or hour>=18 else 0.25
	hearth.light_energy=3.1+sin(time*17)*0.5
	for i in smoke.size():
		var age=fposmod(time/4.0+i/3.0,1.0)
		smoke[i].position=chimneys[floori(i/3.0)]+Vector3(age*91,age*156,0)
		smoke[i].scale=Vector3.ONE*(1.0-age)*0.79
