extends "res://builder.gd"
## Props share the flat-shaded palette of the character workshop.
const OAK = "69442c"
const BEAM = "422c21"
const PALE = "b6824d"
const IRON = "4c5052"
const STONE = "777369"
const GOLD = "d0984b"

func tools():
	for i in 3:
		part(["Axe","Pick","Hammer"][i])
		var length=[64,74,48][i]
		var tip=length-13
		box(0,0,tip*0.5-6,5,5,length,OAK,0.2)
		box(0,0,tip-7,6.5,6.5,9,IRON,0.18)
		box(0,0,-9,6,6,8,PALE,0.12)
		if i==0:
			box(0,-4,tip,8,25,13,IRON,0.14)
			box(0,-14,tip-2,6,11,21,"777c81",0.13,0,-0.2)
			box(0,-21,tip-2,4,6,25,"d0cfc1",0.15,0,-0.2)
		elif i==1:
			box(0,0,tip,10,20,12,IRON,0.18)
			for k in [-1,1]:
				box(0,k*15,tip-2,7,17,8,"75797b",0.12,0,-k*0.27)
				box(0,k*27,tip-7,4,12,5,"bdc4bc",0.14,0,-k*0.56)
		else:
			box(0,0,tip,14,30,16,"505355")
			box(0,-14,tip,16,6,18,"92938e")
	part("")

func pack():
	part("Basket")
	shape([[0,26,15],[27,33,20]],OAK,0.14)
	for j in 6:
		box(0,4+j*4.4,0,28+j*1.22,2.8,17+j,PALE if j%2 else "966640",0.15)
	for k in [-1,1]: box(k*9,14,-10,3,30,3,BEAM)
	for i in 4:
		part("Log"+str(i))
		var x=(i%2)*10-5
		var z=-5+floori(i/2.0)*10
		var y=33+(i%3)*5
		box(x,y,z,9,30,9,"6c4024",0.28,0.08 if x<0 else -0.08)
		box(x*1.24,y+15,z,8,1,8,"dbad6a",0.28)
		part("Ore"+str(i))
		box(x,28+floori(i/2.0)*7,z*0.45,16,13,15,"979593" if i%2 else STONE,0.25,0.34)
	part("")

func depot():
	part("Rack")
	for x in [-60,60]:
		box(x,35,0,9,76,11,BEAM)
		box(x,74,0,12,4,14,PALE)
	box(0,9,0,132,13,79,OAK)
	box(0,62,-27,120,9,9,OAK)
	box(0,113,-41,8,150,9,BEAM)
	box(0,183,-41,85,7,9,PALE)
	box(0,151,-41,64,57,4,"365650")
	box(0,124,-41,65,4,6,GOLD)
	for side in [-1,1]:
		box(0,151,-41+side*3,23,23,3,GOLD,0.06,PI/4)
		box(0,151,-41+side*5,14,14,2,BEAM,0.06,PI/4)
	for i in 8:
		part("Timber"+str(i))
		var z=-27+i%3*24
		var y=26+floori(i/3.0)*20
		box(-31,y,z,61,21,21,OAK,0.28)
		for k in [-1,1]:
			box(-31+k*31,y,z,2,17,17,"c7975c",0.28)
		part("Stone"+str(i))
		box(13+26*(i%2),27+floori(i/4.0)*25,-17+(floori(i/2.0)%2)*32,25,27,30,STONE if i%2 else "969184",0.15,0,0,0.06)
	part("")
	set_stock([0,0])

func set_stock(counts):
	for i in 8:
		get_node("Timber"+str(i)).visible=i<counts[0]
		get_node("Stone"+str(i)).visible=i<counts[1]

func structure(kind):
	if kind==4: market_stall()
	elif kind==2: cottage()
	elif kind==3: cot()
	elif kind==1:
		part("Base")
		shape([[-2,65,65],[14,62,62],[31,45,45]],STONE,0.24)
		part("Frame")
		box(0,107,0,15,167,15,OAK,0.16)
		box(0,168,16,11,12,70,BEAM)
		box(0,148,18,9,62,8,OAK,0.09,0,0.68)
		for h in [44,159,185]:
			box(0,h,0,18,7,18,IRON,0.13)
		part("Finish")
		box(0,151,41,4,29,4,IRON)
		box(0,119,41,23,34,23,"ffb446",0.14)
		for y in [100,138]:
			box(0,y,41,31,6,31,BEAM)
		for x in [-11,11]:
			for z in [30,52]: box(x,119,z,3,36,3,IRON)
	else:
		storehouse()
	part("")
	var glow=OmniLight3D.new()
	glow.name="Lamp"
	glow.light_color=Color("ff9e45")
	glow.position=Vector3(0,115,51) if kind==1 else Vector3(58,106,116)
	glow.omni_range=345
	glow.omni_attenuation=0.18
	glow.light_energy=2.4
	if kind==2: glow.position=Vector3(80,112,146)
	if kind==3: glow.light_energy=0
	add_child(glow)
	phase(0)

func phase(t):
	get_node("Frame").visible=t>=0.28
	get_node("Finish").visible=t>=1
	get_node("Lamp").visible=t>=1

func storehouse():
	part("Base")
	box(0,6,0,290,18,211,"514943")
	for k in [-1,1]:
		for j in 8:
			box(-126+j*36,17,k*100,35,28,23,STONE if j%3 else "625d52",0.09)
		for j in 4:
			box(k*132,16,-68+j*44,25,27,43,STONE)
	for j in 3:
		box(-46,4+j*7,135-j*14,91,10,18,OAK)
	part("Frame")
	for k in [-1,1]:
		for x in [-130,-86,-7,120]:
			box(x,102,k*88,14,165,15,BEAM)
		box(0,176,k*88,285,16,20,OAK)
		box(k*126,176,0,19,16,205,OAK)
		for z in [-94,0,94]:
			box(0,179,z,258,10,12,BEAM)
			box(k*68,222,z,170,12,10,OAK,0.05,-k*0.58)
	part("Finish")
	box(0,97,0,251,148,164,"b18b5c")
	for k in [-1,1]:
		for z in [-80,80]:
			box(k*94,132,z,111,12,18,OAK,0.06,k*0.82)
		for z in [-58,0,58]:
			box(k*127,96,z,9,142,12,BEAM)
		for h in [42,141]:
			box(k*126,h,0,12,14,177,OAK)
		box(k*126,92,0,12,65,53,BEAM)
		for j in [-1,1]: box(k*132,94,j*10,4,39,14,"e9a449")
		for j in 6:
			box(0,182+j*14,k*80,249-j*41,15,9,"785138")
		# Overlapping courses of split shingles, with a deep eave.
		for row in 7:
			for col in 10:
				var tile=["74362b","824633","8c4935","653023"][(col+row*3+col*row)%4]
				box(k*(10+row*23),273-row*14,-115+col*25.5+row%2*4,32,9,26,tile,0.04,-k*0.49)
		for z in [-130,133]:
			box(k*79,226,z,198,12,12,BEAM,0.07,-k*0.55)
		box(k*153,182,0,13,13,271,BEAM)
	box(0,279,0,21,15,279,BEAM,0.18)
	for j in 6: box(-74+j*11,86,86,10.5,124,10,OAK)
	for h in [43,131]: box(-46,h,94,68,9,6,BEAM)
	box(-25,81,102,9,9,9,GOLD,0.24)
	box(58,102,90,86,70,12,BEAM)
	for i in 4:
		for j in 2: box(31+i*18,89+j*27,98,14,22,4,"efb762")
	box(58,66,98,98,7,24,OAK)
	box(58,143,101,105,7,36,BEAM,0.05,0,0.24)
	for x in [51,98]:
		box(x,50,121,41,41,39,OAK)
		for y in [34,66]: box(x,y,121,43,5,42,PALE)
		box(x,49,141,45,6,4,PALE,0.04,0.69)

func cot():
	part("Base")
	for x in [-39,39]:
		for z in [-91,91]: box(x,14,z,10,31,10,OAK)
	part("Frame")
	box(0,23,0,92,13,200,BEAM)
	box(0,42,-96,93,44,10,OAK)
	part("Finish")
	box(0,35,0,85,15,185,"d1b993",0.15)
	box(0,46,-66,63,12,36,"eed7b6",0.18)
	box(0,41,28,89,11,134,"41605c")
	for z in [-31,-25,82]: box(0,42,z,90,12,3,"ce9e58")
	box(0,46,63,89,9,33,"784539")

func berries():
	part("Foliage")
	for j in 7:
		var x=28*cos(j*2.4)
		var z=25*sin(j*2.4)
		var h=37+j%3*11
		shape([[0,18,19,x,z],[h*0.55,47,39,x,z],[h,20,14,x+7,z]],["385334","516537","778449"][j%3],0.25)
	part("Fruit")
	for j in 7:
		for k in 3:
			box(30*cos(j*2.4)+k*6,37+j%3*11+k%2*4,27*sin(j*2.4),8,9,8,"d64131" if k%2 else "942a36",0.29)
	part("")

func cottage():
	part("Base")
	box(0,7,0,319,21,255,"534c43")
	for side in [-1,1]:
		for i in 9:
			box(-140+i*35,21,side*118,34,28,26,STONE if i%2 else "948c79")
		for j in 6: box(side*148,21,-90+j*36,22,28,35,STONE)
	box(-52,9,143,95,17,36,STONE)
	part("Frame")
	for side in [-1,1]:
		for x in [-147,-91,-10,143]:
			box(x,109,side*116,14,170,15,BEAM)
		box(side*147,110,0,13,165,15,BEAM)
		box(0,189,side*117,325,17,19,OAK)
		box(side*145,189,0,18,17,245,OAK)
		for z in [-124,0,124]: box(side*83,232,z,204,14,12,BEAM,0.05,-side*0.61)
	part("Finish")
	box(0,108,0,290,145,221,"d4b588")
	shape([[187,292,220],[290,7,220]],"b6936b",0.01)
	for side in [-1,1]:
		for x in [-116,106]:
			box(x,155,side*115,92,11,13,OAK,0.05,sign(x)*0.86)
		box(0,238,side*114,16,104,11,OAK)
		for z in [-60,60]:
			box(side*147,108,z,12,76,55,BEAM)
			for dz in [-10,10]: box(side*155,108,z+dz,4,58,15,"ffc26b")
			box(side*155,107,z,7,6,51,OAK)
		# Stepped thatch with a bound ridge and carved bargeboards.
		for row in 6:
			for col in 13:
				var hue=["b07b40","c59150","aa7038","bb8545"][(row+col*3+col*row)%4]
				box(side*(18+row*29),308-row*21,-136+col*22.5,53,27,24,hue,0.09,-side*0.62)
		for z in [-151,151]:
			box(side*85,264,z,247,12,12,BEAM,0.06,-side*0.62)
			box(side*13,326,z,53,10,10,PALE,0.08,side*0.78)
	box(0,324,0,25,19,302,OAK,0.23)
	for j in 6: box(-81+j*12,102,116,11,143,9,"75492f")
	for y in [57,152]: box(-51,y,123,69,9,6,BEAM)
	box(-28,101,126,9,9,6,GOLD,0.28)
	box(68,109,116,93,81,13,BEAM)
	for j in 4:
		for k in 2: box(38+j*20,94+k*31,124,16,26,5,"ffd078")
	box(68,67,128,107,8,23,OAK)
	for x in [9,126]:
		box(x,107,119,22,73,8,"35534e")
		for y in [82,132]: box(x,y,125,23,6,5,"58726a")
	for j in 7: box(97,234+j*17,-55,43,16,48,"70685d" if j%2 else "897e6a")
	box(97,345,-55,53,12,56,"52483d")
	box(97,352,-55,30,3,35,"272521")

func weapon(kind):
	part("Blade")
	box(0,0,0,4,5,30,"513426",0.23)
	box(0,0,-16,7,7,6,GOLD,0.24)
	if kind==1:
		box(0,0,25,4,5,63,OAK,0.21)
		box(0,0,49,9,19,12,IRON,0.16)
		box(0,-12,49,7,15,19,"84919a",0.17)
		box(0,-20,49,4,5,25,"d2dbdf",0.21)
	else:
		var length=68 if kind==0 else 43
		box(0,0,11,26,4,5,GOLD,0.17)
		box(0,0,14,9,5,7,IRON)
		pivot(0,0,16,0,PI/2)
		shape([[0,7,3],[length-11,5,2],[length,0.25,0.3]],"dbe4ee",0.4)
		box(0,length*0.38,0,2,length*0.74,3.2,"8096aa")
	part("")

func shield(hostile):
	part("Buckler")
	var field="972f26" if hostile else "245254"
	for k in 9:
		var x=k-4
		var h=sqrt(1.0-x*x/21.0)*64
		box(x*7,0,1,7,h,6,field if k%2 else Color(field).lightened(0.06))
	for j in 16:
		var a=TAU*j/16
		box(32*cos(a),32*sin(a),1,4,14,8,"a9926c",0.14,a)
		box(27*cos(a),27*sin(a),5,3,3,2,GOLD,0.2)
	for sign_x in [-1,1]:
		box(0,0,5,5,53,2,"efc98d",0.1,sign_x*0.77 if hostile else sign_x*PI/2)
	if not hostile: box(0,0,5,5,55,2,"efc98d")
	box(0,0,8,21,21,8,"443c32",0.28)
	box(0,0,13,15,15,7,"95a5a8",0.29)
	part("")

# The grip is at the origin, with the arrow travelling along local +Z.
func longbow():
	part("Limbs")
	box(0,0,0,4,28,5,BEAM,0.25)
	for side in [-1,1]:
		for i in 4:
			box(0,side*(3+i*3),0,5,1.6,6,"b06c35",0.21)
		box(0,side*14,0,5,4,6,GOLD,0.2)
		box(0,side*28,-2,3.5,29,5,"b47942",0.22,0,-side*0.15)
		box(0,side*49,-8,3.1,20,4.7,"995728",0.24,0,-side*0.48)
		box(0,side*63,-17,2.8,17,4,PALE,0.24,0,-side*0.72)
		box(0,side*70,-23,3,6,3,"dbbc83",0.2,0,-side*0.35)
		part("String"+str(side))
		box(0,0,0,0.86,70,0.86,"f8dfa6")
		part("Tip"+str(side))
	part("")
	draw_string_to(0)

func draw_string_to(pull):
	for side in [-1,1]:
		var strand=get_node("String"+str(side))
		var end=Vector3(0,70*side,-23)
		var center=Vector3(-pull*0.26,0,-23-pull)
		strand.position=(end+center)*0.5
		strand.basis=Basis(Quaternion(Vector3.UP,(end-center).normalized()*side))
		strand.scale.y=end.distance_to(center)/70

func arrow():
	part("Shaft")
	box(0,0,-31,1.7,1.7,64,"f0bd66",0.22)
	box(0,0,-5,3,3,8,"54463a")
	for a in [0,PI/2]:
		box(0,0,-55,1,6,14,"f0e7c9",0.12,a)
	pivot(0,0,-4,0,PI/2)
	shape([[0,6,5],[9,0.1,0.1]],"e2ecf0",0.22)
	part("")

func quiver():
	part("Case")
	shape([[-28,13,12],[24,16,15]],"643d28",0.26)
	for h in [-23,9,22]:
		box(0,h,0,17,4,16,PALE if h!=9 else BEAM,0.28)
	for i in 8:
		part("Arrow"+str(i))
		var x=5*cos(i*2.4)
		var z=5*sin(i*2.4)
		var h=39+i%3*4
		box(x,32,z,1.5,23+i%3*4,1.5,PALE)
		box(x,h,z,4,10,1.8,"e6ceb0",0.1,0,0,i*0.6)
	part("")

func armour(id):
	part("Vest")
	var mail=id==6
	shape([[0,40,32],[15,46,35],[33,51,36],[39,35,31]],"596674" if mail else "894828",0.19)
	for side in [-1,1]:
		for row in 6:
			if mail:
				for col in 6:
					var x=(col-2.5)*5.1+row%2*1.8
					box(x,4+row*4.5,side*(16.7+row*0.35),4.5,2.4,2.3,"939da4" if (row+col)%3 else "747d88",0.25)
			else:
				box((row-2.5)*5.5,15,side*16.6,4,25,3,"b26a36",0.25,0,side*0.057)
		for i in 3:
			box(side*(21+i*2),37-i*5,0,20,8,33,["84929d","526571","3b474f"][i] if mail else OAK,0.25,-side*0.16)
		box(side*19,31,17,6,13,5,BEAM)
		box(side*19,30,20,4,4,2,GOLD,0.15)
	box(0,15,18,4,28,3,BEAM)
	for h in [5,13,21]: box(0,h,20,8,2,2,GOLD)
	box(0,0,0,42,5,34,BEAM,0.16)
	box(0,0,18,10,6,3,GOLD,0.1)
	part("")

func produce(x,y,z):
	box(x,y,z,53,22,43,OAK)
	for side in [-1,1]:
		for row in 2:
			box(x,y+row*10,z+side*22,58,6,3,PALE)
		for dz in [-20,20]: box(x+side*26,y+4,z+dz,5,29,5,BEAM)
	for j in 12:
		var tint=["ae3927","da622e","af3026"] if x<0 else ["8d9938","d7af45","9ba849"]
		box(x-18+j%4*12,y+15+j%3*2,z-13+floori(j/4.0)*13,12,13,13,tint[j%3],0.28,j*0.32)

func market_stall():
	part("Base")
	for j in 11: box(-130+j*26,7,0,25,16,190,OAK if j%3 else PALE)
	for x in [-131,131]:
		for z in [-83,80]: box(x,16,z,29,31,28,STONE)
	part("Frame")
	for x in [-131,131]:
		for z in [-83,80]: box(x,144,z,12,270,12,BEAM)
		for side in [-1,1]: box(x,291,side*45,11,14,105,OAK,0.08,0,side*0.44)
		box(x,263,0,12,14,192,BEAM)
	for z in [-87,87]: box(0,267,z,288,15,14,OAK)
	box(0,311,0,300,14,14,OAK)
	part("Finish")
	for j in 11:
		var x=(j-5)*27
		var hue="226259" if j%2 else "e7c780"
		for side in [-1,1]:
			box(x,296,side*46,28,8,107,hue,0.05,0,side*0.44)
			box(x,262,side*94,27,26,6,hue)
			box(x,249,side*94,20,8,6,GOLD)
	box(0,320,0,308,9,13,BEAM)
	for x in [-130,130]:
		for sign_z in [-1,1]: box(x,217,sign_z*55,10,100,10,OAK,0.09,0,-sign_z*0.59)
		for z in [-68,-28,12,52]: box(x,51,z,8,73,38,OAK)
	for j in 14: box(-117+j*18,53,71,17,75,38,OAK if j%2 else "875533")
	box(0,90,73,267,12,57,PALE)
	box(0,52,94,90,68,5,"26544d")
	box(0,53,98,31,31,5,GOLD,0.12,PI/4)
	box(0,53,102,17,17,4,BEAM,0.12,PI/4)
	for x in [-91,91]: produce(x,107,76)
	for x in [-47,38,48]:
		for i in 4: box(x,98+3*i,78,13,3,13,"c9c8b6",0.29)
	for side in [-1,1]:
		var x=side*107
		box(x,218,87,3,92,4,IRON)
		box(x,164,87,15,22,15,"ffc16b")
		for y in [151,177]: box(x,y,87,22,5,22,BEAM)
	for j in 4:
		box(-86+j*56,59,-73,52,85,38,BEAM)
		for h in [28,68,104]: box(-86+j*56,h,-73,55,7,42,PALE)
		box(-86+j*56,91,-51,40,16,3,["38485c","9e432b","58784e","c2823b"][j])

func wagon():
	part("Cart")
	box(0,48,0,110,13,142,OAK)
	box(0,38,0,161,9,12,BEAM)
	for side in [-1,1]:
		for h in [61,76,91]: box(side*54,h,0,7,13,140,OAK if h!=76 else PALE)
		for z in [-61,60]: box(side*54,72,z,9,69,10,BEAM)
		box(side*34,59,107,7,8,181,BEAM,0.12,0,-0.13)
		for j in 14:
			var a=TAU*j/14
			box(side*69,39+35*cos(a),35*sin(a),10,7,17,BEAM,0.1,0,a)
			if j%2==0: box(side*69,39,0,5,68,5,PALE,0.08,0,a)
		box(side*71,39,0,21,16,16,IRON,0.27)
	for j in 3: box(0,61+15*j,-69,110,13,7,OAK)
	for x in [-26,26]: produce(x,77,36)
	for j in 4:
		box(0,70+j*13,-31,95,14,52,["355552","bda376","9e4126","c1974f"][j])
	for x in [-31,31]: box(x,93,-31,7,65,53,BEAM)
	box(-52,151,-54,6,163,6,BEAM)
	box(-52,229,-54,82,6,8,PALE)
	box(-52,194,-54,58,65,4,"286050")
	for side in [-1,1]: box(-52,194,-54+side*3,25,25,3,GOLD,0.1,PI/4)
	part("")

# Give each successive improvement its own mesh so it survives later upgrades.
func improve(kind,tier):
	if kind==1:
		get_node("Lamp").omni_range=345+155*(tier-1)
	for level in range(2,tier+1):
		var key="Tier"+str(level)
		if has_node(key): continue
		part(key)
		var side=-1 if level==2 else 1
		if kind==3:
			for x in [-39,39]:
				box(x,52,side*91,10,46,10,OAK)
				box(x,76,side*91,14,10,14,GOLD,0.28)
			box(0,52,side*85,89,6,11,"b6864a")
		elif kind==1:
			box(side*15,169,0,37,8,8,IRON)
			box(side*28,149,0,5,35,4,BEAM)
			box(side*28,119,0,18,27,20,"ffc86c",0.2)
			for y in [103,135]: box(side*28,y,0,21,6,23,GOLD)
		else:
			var y={0:282,2:327,4:321}[kind]
			var x=side*111 if kind==4 else 0
			var z=0 if kind==4 else side*91
			box(x,y+38,z,6,99,6,BEAM)
			box(x,y+90,z,11,13,11,GOLD,0.3)
			for j in 4:
				box(x+side*(10+j*14),y+62-j*2,z+sin(j*1.5)*4,15,36-j*5,5,"236159" if level==2 else "9d412d")
			box(x+side*16,y+61,z+2,12,12,8,"f7d17c",0.05,PI/4)
		part("")
