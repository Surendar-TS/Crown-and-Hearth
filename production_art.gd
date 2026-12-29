extends "res://craft.gd"
## New workshops share the footprint, preview and staged construction rules.
const P=preload("res://production.gd")
const CROPS=["Seedlings","Wheat","Vegetables"]

func structure(kind):
	part("Base")
	if kind==P.FARM: field()
	elif kind==P.MILL: windmill()
	elif kind==P.TANNERY: tannery()
	else: cottage_workshop(kind==P.BAKERY)
	part("")
	var lamp=OmniLight3D.new()
	lamp.name="Lamp"
	lamp.light_color=Color("ffac64")
	lamp.position=Vector3(60,94,108)
	lamp.omni_range=246
	lamp.light_energy=0 if kind in [P.FARM,P.TANNERY] else 1.6
	add_child(lamp)
	phase(0)

func phase(progress):
	super.phase(progress)
	if has_node("Sails"): get_node("Sails").visible=progress>=1

func improve(kind,tier):
	for j in range(2,tier+1):
		if has_node("Tier"+str(j)): continue
		part("Tier"+str(j))
		var x=(1 if j==3 else -1)*[129,83,113,113,112][kind-P.FARM]
		var z=[101,87,104,104,91][kind-P.FARM]
		var y=94 if kind in [P.FARM,P.TANNERY] else 158
		box(x,y/2,z,6,y,6,BEAM)
		box(x,y,z,11,12,11,GOLD,0.25)
		box(x,y-24,z+5,26,37,4,"23554c" if j==2 else "9b442e")
		box(x,y-24,z+8,13,13,3,"e9c374",0.04,PI/4)
		part("")

func field():
	box(0,3,0,287,9,224,"654830")
	for j in 6:
		box(-108+43*j,9,0,35,10,183,"825539",0.2)
	part("Frame")
	for x in [-135,135]:
		for z in [-103,0,103]:
			box(x,32,z,10,65,10,OAK)
			box(x,66,z,11,4,11,PALE)
		for h in [21,48]: box(x,h,0,7,10,216,"956638")
	part("Finish")
	for z in [-104,104]:
		for i in [-1,1]:
			box(i*35,31,z,9,61,9,BEAM)
			for h in [21,48]: box(i*85,h,z,100,10,7,PALE)
	for i in 3: box(0,10,91+i*9,58,5,8,OAK)
	for stage in 3:
		part(CROPS[stage])
		for i in 6:
			for j in 8:
				var x=-108+43*i+rng.randf_range(-3,3)
				var z=-78+22*j+rng.randf_range(-3,3)
				if stage==1:
					for k in [-1,0,1]:
						var y=rng.randf_range(49,80)
						box(x+7*k,12+y/2,z,3,y,4,"c6a142",0.1,k*-0.06)
						box(x+9*k,12+y,z,8,23,9,"efc552" if j%2 else "dca642",0.25,k*-0.19)
				else:
					for k in [-1,1]:
						box(x+5*k,21,z,8,20,10,"64803d",0.3,-k*0.74)
					if stage==2:
						box(x,27,z,23,23,21,"8aaa49",0.28,0,0,0.45)
						box(x,36,z,16,11,16,"bdca6b",0.3)
		part("")
		get_node(CROPS[stage]).hide()

var field_index=-1

func field_stage(crop,ripe):
	var index=-1 if crop<0 else (crop+1 if ripe else 0)
	if index==field_index: return
	field_index=index
	for i in CROPS.size(): get_node(CROPS[i]).visible=i==index

func windmill():
	shape([[0,240,230],[33,229,214]],STONE,0.3)
	part("Frame")
	shape([[32,212,202],[299,138,138]],"d5bd90",0.3)
	for y in [37,139,261,296]:
		var d=225-y*0.24
		shape([[y,d,d],[y+11,d,d]],OAK,0.3)
	for i in 8:
		pivot(0,0,0,0,0,i*PI/4)
		box(0,165,88,10,268,10,BEAM,0.08,0,-0.12)
	pose=Transform3D.IDENTITY
	part("Finish")
	shape([[298,194,194],[322,170,170],[387,24,24]],"833e30",0.3)
	box(0,391,0,17,26,17,GOLD,0.2)
	box(0,78,101,62,109,10,BEAM)
	for x in [-20,-10,0,10,20]: box(x,77,108,9,103,6,PALE)
	for y in [45,107]: box(0,y,113,57,7,4,IRON)
	for side in [-1,1]:
		box(side*86,200,0,10,56,36,BEAM)
		box(side*92,201,0,4,44,24,"e9ac52")
	box(0,246,91,32,32,65,BEAM,0.3)
	part("Sails")
	for i in 4:
		pivot(0,0,0,i*PI/2)
		box(0,91,0,9,190,10,BEAM)
		box(20,119,-2,37,125,4,"f0d496")
		box(39,116,0,4,133,6,PALE)
		for j in 6: box(21,56+25*j,1,44,5,6,OAK)
	pose=Transform3D.IDENTITY
	box(0,0,6,38,38,20,OAK,0.3)
	box(0,0,18,19,19,7,GOLD,0.3)
	part("")
	get_node("Sails").position=Vector3(0,246,121)

func cottage_workshop(oven):
	box(0,8,0,268,20,222,STONE)
	for i in 9: box(-120+i*30,21,96,28,16,23,"918879")
	part("Frame")
	for x in [-110,110]:
		for z in [-79,79]: box(x,94,z,15,163,14,BEAM)
		box(x,171,0,17,17,198,OAK)
	for z in [-80,80]:
		box(0,167,z,252,16,14,BEAM)
		for side in [-1,1]: box(side*61,209,z,155,12,12,OAK,0.05,-side*0.57)
	part("Finish")
	box(0,93,0,220,142,153,"d6ad75" if oven else "835534")
	shape([[169,222,157],[246,9,157]],"986d45",0.03)
	for side in [-1,1]:
		for row in 6:
			var hue=["a25036","8d382a"] if oven else ["354f45","496457"]
			for j in 8:
				box(side*(12+row*23),248-row*15,-97+j*28,33,12,29,hue[(row+j)%2],0.05,-side*0.54)
		for z in [-111,111]: box(side*67,211,z,165,10,11,BEAM,0.04,-side*0.57)
		for h in [57,129]: box(side*111,h,0,9,10,165,OAK)
	box(0,255,0,21,16,232,BEAM)
	box(-48,81,80,65,111,9,BEAM)
	for j in 5: box(-68+10*j,82,87,9,102,6,OAK)
	box(-29,81,93,8,8,9,GOLD)
	box(54,107,80,78,58,11,BEAM)
	for x in [33,54,75]: box(x,106,87,16,44,4,"ffc772")
	box(54,60,96,97,9,46,PALE)
	for x in [13,95]: box(x,37,109,9,45,10,OAK)
	if oven:
		for j in 9: box(71,186+j*15,-39,40,14,45,"884534" if j%2 else "af6743")
		box(71,317,-39,52,13,54,STONE)
		box(71,325,-39,30,4,33,"312a22")
		for i in 7: box(7+i*15,144,99,15,6,51,"923926" if i%2 else "ebc983",0.05,0,0.25)
		for x in [25,54,83]:
			box(x,72,103,26,16,21,"d8943e",0.3)
			for j in [-5,4]: box(x+j,80,103,3,3,15,"ffdd8a",0,0,0,0.48)
	else:
		for i in [-1,1]:
			box(i*20,205,91,7,53,8,"e6cb98",0.14,-i*0.78)
			for j in 3: box(i*(22+j*11),217+j*7,91,5,23,6,"eedab1",0.16,i*0.18)
		box(0,189,92,23,26,13,"b9966c",0.28)
		for x in [34,76]: box(x,73,102,30,19,22,"885037",0.25)

func tannery():
	box(0,5,0,256,13,197,"664b33")
	for j in 10: box(-116+j*26,14,0,24,8,190,OAK if j%2 else PALE)
	part("Frame")
	for x in [-115,0,115]: box(x,105,-58,12,191,14,BEAM)
	for y in [40,178]: box(0,y,-58,252,12,12,OAK)
	part("Finish")
	for side in [-1,1]:
		var x=side*58
		for dx in [-33,33]: box(x+dx,115,-57,4,126,5,"d8b87d")
		var hue="a56436" if side==1 else "be9669"
		box(x,107,-50,74,100,6,hue,0.14)
		for dx in [-30,30]: box(x+dx,108,-50,21,123,5,hue,0.12,dx*0.005)
		for j in 3:
			var w=78+j*5
			shape([[20+j*19,w,w,x,41],[38+j*19,w+4,w+4,x,41]],OAK,0.3)
		for y in [34,69]: shape([[y,94,94,x,41],[y+6,94,94,x,41]],IRON,0.3)
		shape([[76,77,77,x,41],[79,77,77,x,41]],"49716a" if side==1 else "894425",0.3)
