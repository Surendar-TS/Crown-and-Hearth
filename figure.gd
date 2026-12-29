extends "res://builder.gd"

const BRASS = "b28a49"
const LIGHT = "dcb56c"
const IRON = "636e78"
const EDGE = "aab2b3"
const LEATHER = "633722"
const BOOT = "462920"
const HIDE = "885033"
const INK = "261c1a"
const PALETTES = {
	"skin":["ffdbb6","eeb284","cd8b63","b17250","925737","673c30","482a24"],
	"eyes":["372622","875534","ac8137","627341","518785","5775a0","859299"],
	"hair":["2b2120","513122","764027","7c3824","c28b47","9b9184","e3d9c2"],
	"cloth":["475058","556945","345456","384b69","84352d","896035","d2b68a"],
	"dye":["2e343b","454c32","28605b","354c72","772c24","bc7633","bba387"]
}
const CHOICES = {
	"build":["Lean","Sturdy","Broad"],
	"face":["Angular","Square","Soft","Weathered"],
	"mark":["None","Brow scar","Freckles","Cheek scar"],
	"cut":["Swept","Cropped","Shoulder length","Braided","Shaved"],
	"beard":["Clean shaven","Stubble","Short beard","Full beard","Moustache"],
	"brow":["Straight","Stern","Arched"],
	"garb":["Wool tunic","Padded gambeson","Mail shirt","Kirtle"],
	"cape":["None","Shoulder cloak","Long cloak"],
	"boots":["Turnshoes","Wrapped boots","High boots"],
	"hat":["Bareheaded","Wool cap","Nasal helm","Kettle helm"],
	"belt":["Plain belt","Belt pouch","Pouch & baldric"],
	"weapon":["None","Dagger","Arming sword","Hand axe"],
	"hands":["Bare hands","Wrist guards","Leather gloves"]
}
const DEFAULT = {"build":1,"face":0,"mark":1,"skin":1,"eyes":3,"cut":0,"beard":2,"brow":1,"hair":1,"garb":0,"cape":1,"cloth":2,"dye":4,"boots":2,"hat":0,"belt":2,"weapon":2,"hands":1}
var s: Dictionary
var skin: Color
var hair: Color
var cloth: Color
var dye: Color
var breadth: float

func paint(key):
	return Color(PALETTES[key][s[key]])

func build(style):
	for child in get_children():
		remove_child(child)
		child.queue_free()
	s = style.duplicate()
	skin = paint("skin").darkened(0.09)
	hair = paint("hair")
	cloth = paint("cloth")
	dye = paint("dye")
	breadth = [0.88,1.0,1.12][s.build]
	legs()
	doublet()
	accessories()
	head()
	part("")
	for node in get_children():
		fit_module(node)

# Fit the modular pattern pieces around the ankle, hip and neck.
# Bake the new shape into the vertices for identical proportions in GLB files.
func fit_module(node:MeshInstance3D):
	var data=node.mesh.surface_get_arrays(0)
	var points:PackedVector3Array=data[Mesh.ARRAY_VERTEX]
	var wide = breadth if node.name in ["Coat","Belt","Mantle","Baldric"] else 1.0
	var head_part = node.name in ["Face","Hair","Whiskers","Headwear"]
	for i in points.size():
		var pt=points[i]
		if head_part:
			pt=Vector3(pt.x*0.69,148.5+(pt.y-137.0)*0.72,pt.z*0.70)
		else:
			pt.x*=0.79*wide
			pt.z*=0.84
			if node.name in ["SleeveL","SleeveR"]:
				pt.y=131.0+(pt.y-120.0)*1.13
			elif pt.y<84.0:
				pt.y*=1.10
			else:
				pt.y=92.4+(pt.y-84.0)*1.06
		points[i]=pt
	var directions:PackedVector3Array=data[Mesh.ARRAY_NORMAL]
	for i in range(0,points.size(),3):
		var n=(points[i+2]-points[i]).cross(points[i+1]-points[i]).normalized()
		for j in 3:
			directions[i+j]=n
	data[Mesh.ARRAY_VERTEX]=points
	data[Mesh.ARRAY_NORMAL]=directions
	node.mesh.clear_surfaces()
	node.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	node.mesh.surface_set_material(0,material)

func legs():
	for sign_x in [-1,1]:
		var k = sign_x
		part("LegL" if k<0 else "LegR")
		pivot(k*14,0,k*3,0,0,k*0.14)
		shape([[26,15,15],[40,17,18],[44,19,19],[48,18,17],[67,21,22,-k*3],[83,19,20,-k*4]],"463b32",0.21,0.08)
		box(0,42,0,18,3,19,"53453a",0.22,0.08*k)
		var h = [13,33,38][s.boots]
		shape([[5,17,21],[14,16,17],[h+3,20,20]],BOOT,0.19)
		shape([[1.6,19,32,0,5],[7,19,32,0,5],[9,18,29,0,4],[14,16,18]],LEATHER,0.17)
		box(0,1.3,5,19.6,2.6,33,"291c19",0.16)
		for j in 8:
			var tint=Color(LEATHER).lerp(Color("907553"),rng.randf_range(0.13,0.55))
			box(rng.randf_range(-5.9,5.9),rng.randf_range(3.1,6.2),21.03,rng.randf_range(0.6,2.6),rng.randf_range(0.4,1.3),0.12,tint)
		box(0,12,0,18,3.2,21,BOOT,0.18,-0.07*k)
		if s.boots == 1:
			for i in 7:
				box(0,16+i*3.25,0,19+i*0.35,4,19+i*0.35,["958269","74634f"][i%2],0.2,k*(0.09 if i%2==0 else -0.1))
		else:
			box(0,h+2,0,22,6,22,LEATHER,0.15,k*0.04)
			box(0,h+4.5,0,22.4,1.5,22.4,HIDE,0.16)
			if h>20:
				for y in [19,30]:
					box(0,y,0,20.5,3,20.5,HIDE,0.17,k*0.09)
					box(k*7,y,8.2,3.3,3.2,1.3,BRASS,0.06,0,0,k*0.64)

func doublet():
	part("Coat")
	var mail = s.garb == 2
	var top = Color(IRON) if mail else cloth
	var hem = 23 if s.garb==3 else (57 if mail else 62)
	var width = 68 if s.garb==3 else 51
	shape([[hem,width,35],[80,44,29],[86,40,27],[94,41,28],[113,49,32],[126,53,32],[131,45,27],[134,23,20]],top,0.17,0.08)
	shape([[hem-1,width+1,36],[hem+3,width,36]],top.darkened(0.38),0.17)
	shape([[hem+3,width,35.8],[hem+4,width,35.8]],cloth.lightened(0.32),0.17)
	# Interrupted stitching and rubbed colour on the lower hem.
	for stitch in 11:
		var sx = (stitch-5)*width*0.058
		box(sx,hem+1.4,18.07,width*0.036,0.71,0.34,top.lightened(0.15),0.1,0.045)
	for i in range(-3,4):
		var x=i*4.8
		if s.garb==1:
			box(x,108,14.9,1.3,33,2.7,top.darkened(0.24))
		if mail:
			for j in 12:
				box(x+1.3*(j%2),96+j*2.35,15.5,3.4,1.1,1.7,EDGE if (i+j)%3 else "3b4750")
		if s.garb==3:
			shape([[hem+4,4,3,x*1.45,16.7],[79,2,1,x,14]],top.darkened(0.15))
	if mail:
		box(0,110,16.7,16,36,1.7,cloth)
		box(0,70,17.2,16,25,2.4,cloth)
	shape([[126,30,25],[136,27,24]],cloth.darkened(0.28))
	box(0,119,16.1,5.5,19,1.1,cloth.darkened(0.42))
	for i in 3:
		box(0,114+i*4,17.2,7,1,1,"b99c72",0.04,0.25)
	box(0,137,0,16,15,15,skin.darkened(0.18),0.19)
	for k in [-1,1]:
		part("SleeveL" if k<0 else "SleeveR")
		pivot(k*(30*breadth+maxf(0,1-breadth)*10),120,0,k*0.105,-0.042)
		shape([[-48,13,14],[-32,16,17],[-27,18,19],[-21,17,18],[-11,20,22],[3,20,23],[5 if s.cape else 9,13,18]],top,0.2,0.08)
		box(0,-21,0,19,4,21,top.darkened(0.14),0.17,k*0.12)
		if mail:
			for i in 6:
				box(0,-17+i*3.4,0,21,1.0,23,EDGE if i%2 else "3f4956",0.21)
		if s.hands:
			shape([[-47,15,16],[-31,19,20]],LEATHER,0.2)
			for j in [-46,-34]:
				box(0,j,0,17 if j==-46 else 20,3,18 if j==-46 else 21,HIDE,0.16)
				box(0,j,9.4 if j==-46 else 11,2.2,2.2,1.2,BRASS)
		else:
			box(0,-45,0,16,5,17,cloth.darkened(0.32),0.16)
		var palm = Color(BOOT) if s.hands==2 else skin
		shape([[-61,10,12,0,2],[-58,13,15,0,2],[-50,13,15,0,1],[-46,11,12]],palm,0.18)
		box(-k*5,-54,7,5,8,6,palm.darkened(0.12),0.15,-k*0.27)
		for i in 3:
			box(k*6.5,-57,5-i*3.4,0.35,5,0.55,palm.darkened(0.28))

func accessories():
	part("Baldric")
	if s.belt==2:
		for k in [-1,1]:
			box(0,109,k*16.3,8,53,3.4,BOOT,0.08,0.57)
			box(0,109,k*17.5,6,53,2,HIDE,0.07,0.57)
		box(4,103,19.3,10,7,2,BRASS,0.04,0.57)
		box(4,103,20.4,7,4,1,BOOT,0.04,0.57)
		for i in 3:
			box(9+i*2.2,95-i*3.4,19,1.4,1.4,1,BRASS)
	part("Belt")
	box(0,86,0,46,10,33,BOOT,0.15)
	box(0,86,0,47,7,34,LEATHER,0.15)
	box(0,86,18.5,12,9,3,BRASS)
	box(0,86,20,8,5,1.5,INK)
	box(3,86,21,7,1.3,1, LIGHT)
	for k in [-1,1]:
		box(k*10,86,17.4,2,11,2,HIDE)
	if s.belt:
		pivot(19,79,15,0.08,0,0.38)
		box(0,0,0,16,16,9,BOOT,0.17)
		box(0,1,1,15,14,9,LEATHER,0.18)
		box(0,4,4,16,8,5,HIDE,0.12)
		box(0,0,7,4,7,2,BOOT)
		box(0,0,8,2.6,2.6,1.5,BRASS)
	part("Mantle")
	if s.cape:
		var end = 83 if s.cape==1 else 34
		shape([[end,72,9,0,-25],[113,68,10,0,-20],[129,59,13,0,-14],[136,31,12,0,-9]],dye.darkened(0.15),0.18)
		for i in range(-3,4):
			shape([[end+abs(i)*1.5,9,5,i*10,-29],[113,8,5,i*9,-24],[130,5,4,i*7,-19]],dye.darkened(0.08*(i%2+1)),0.3)
		shape([[116,89,42],[122,86,43],[132,64,38],[138,33,29]],dye.darkened(0.26),0.22)
		shape([[118,89,44],[123,86,45],[133,64,40],[138,36,31]],dye,0.21,0.09)
		for k in [-1,1]:
			box(k*13,124,20+k*1.2,34,8,6,dye.darkened(0.12 if k<0 else 0.03),0.14,-k*0.22)
		shape([[127,49,40],[135,47,37],[140,39,33]],dye.darkened(0.15),0.24)
		box(-12,121,23.7,12,12,3,BOOT,0.28)
		box(-12,121,26,11,11,2,BRASS,0.28)
		box(-12,121,27,7,7,1,LEATHER,0.28)
		box(-12,121,28,4.6,4.6,1,LIGHT,0.08,PI/4)
	part("Sidearm")
	if s.weapon:
		pivot(-22*breadth,83,22,-0.19,0.48)
		var length = [0,25,65,37][s.weapon]
		if s.weapon<3:
			box(0,-length*0.5,0,7,length,5,BOOT,0.2)
			box(0,-length*0.5,2.4,3.7,length,1,HIDE)
			for y in [-length,-4]:
				box(0,y,0,8,4,6,BRASS,0.18)
			box(0,0,0,22 if s.weapon==2 else 15,3.5,6,EDGE,0.17)
			box(0,9,0,4.6,16,4.6,INK,0.2)
			for i in 4:
				box(0,4+i*3,0,5,1.7,5,HIDE,0.16,0.12)
			box(0,18,0,7,6,7,BRASS,0.27)
		else:
			box(0,-10,0,5,48,5,HIDE,0.18)
			box(0,7,0,9,9,11,IRON,0.1)
			box(0,6,9,6,11,12,IRON,0.08,0,0.16)
			box(0,5,16,4,15,4,EDGE,0.04,0,0.16)

func head():
	part("Face")
	var jaw = [30,37,26,33][s.face]
	var c = skin
	shape([[136,jaw-4,28,0,2],[140,jaw,32,0,1],[150,39,36],[167,39,36],[174,35,33],[177,26,26]],c,0.147)
	for k in [-1,1]:
		if s.cut!=2:
			box(k*19.7,152,0,5,10,7,c,0.24)
			box(k*20,152,3.5,2.8,5,1,c.darkened(0.23))
		var x = k*(9 if s.face==2 else 8)
		box(x,155,18,8,6,1.1,c.darkened(0.32))
		box(x,155,18.6,7.3,4.9,1.1,"f2ddc3")
		box(x-k*0.4,155,19.3,4.8,5.5,1,paint("eyes").darkened(0.18))
		box(x-k*0.45,155.3,19.9,2.9,4.7,0.7,"241c1c")
		box(x-1.15,156.8,20.4,1.35,1.35,0.6,"fff2cc")
		box(x,158,19.4,8.2,1.2,1,"492820")
		var slope = [0.0,0.15,-0.15][s.brow]*k
		box(x,160.6,18.5,10,2.7 if s.face!=2 else 1.9,2.7,hair.darkened(0.16),0.07,slope)
		box(x+k*2,150.6,18,6,2,0.6,c.lerp(Color("b24733"),0.24))
		if s.face==3:
			box(x,151.8,18.4,6,0.8,0.7,c.darkened(0.26),0.07,k*0.1)
		if s.mark==2:
			for i in 5:
				box(k*(6+i*1.6),149.5+rng.randf()*2.1,18.5,0.9,1,0.5,c.darkened(0.33))
	if s.mark==1:
		for i in 3:
			box(11-i,164-i*2,20,1.35,2.2,0.8,c.darkened(0.13))
		box(6,151,18.5,1.3,4,0.6,c.darkened(0.27),0.03,-0.35)
	if s.mark==3:
		box(-9,149,18.7,1.25,7,0.75,c.darkened(0.38),0.04,0.63)
	shape([[147,6,4,0,19],[149,6,6,0,19.5],[156,3.6,3,0,18]],c.darkened(0.06))
	box(0,144,17.3,9,1.5,1.8,c.lerp(Color("6b2921"),0.55))
	part("Whiskers")
	if s.beard in [1,2,3]:
		var bottom = [0,135,131,122][s.beard]
		var h = hair if s.beard!=1 else hair.lerp(c,0.43)
		shape([[bottom,19,17,0,10],[bottom+4,31,25,0,7],[144,37,28,0,5]],h,0.21)
		for k in [-1,1]:
			box(k*14,146,13,8,11,11,h,0.16,-k*0.12,0,k*0.51)
			box(k*18,150,9,4,12,8,h)
		if s.beard>1:
			for i in range(-3,4):
				var low = bottom+abs(i)*(2 if s.beard==3 else 1)
				var high = 142+abs(i)
				box(i*4.25,(low+high)/2.0,19-abs(i)*0.66,4.55,high-low,5,h.lightened(rng.randf_range(0,0.08)),0.12,i*0.025)
	if s.beard>=2:
		for k in [-1,1]:
			box(k*5,145,20,11,4,5,hair.darkened(0.15),0.09,-k*0.2)
			box(k*10,142.8,19.9,4,6,4,hair.darkened(0.12))
	part("Hair")
	if s.cut!=4:
		var long_hair = s.cut in [2,3]
		box(0,154,-13,41,24,15,hair,0.15)
		for k in [-1,1]:
			box(k*18,161,0,6,11,27 if s.hat else 31,hair,0.1)
			box(k*18,158,11,5,11,8,hair.darkened(0.13))
			if long_hair:
				box(k*19,148,-8,8,32,20,hair,0.13,k*0.07)
				if s.cut==2:
					box(k*20,149,10,6,33,13,hair,0.16,k*0.08)
		if s.cut==3:
			for i in 8:
				box((-1 if i%2 else 1)*1.4,156-i*5,-22-i*0.7,9-i*0.35,8,8,hair if i!=6 else BRASS,0.22,(-1 if i%2 else 1)*0.43)
		if s.hat:
			box(0,163,0,39,5,36,hair,0.21)
		if not s.hat:
			var short = s.cut==1
			shape([[164,42,39],[173,44,41],[178 if not short else 175,36,34]],hair,0.16)
			for i in range(-3,4):
				var h = [166,164,167,168,165,162,160][i+3] if s.cut==0 else 165+int(rng.randf()*3)
				var y = (178 if short else 183)-abs(i)
				var tint = hair.lightened(rng.randf_range(0,0.105))
				box(i*5.5,(y+h)*0.5,13-abs(i)*0.69,6.35,y-h,16,tint,0.11,0.18 if not short else 0)
				box(i*5.5,y-5,-3,6.2,10,23,tint,0.14)
	if s.hat:
		part("Headwear")
		if s.hat==1:
			shape([[162,45,43],[175,46,44],[183,39,40,-2],[188,24,30,-6]],dye,0.22)
			box(0,166,0,48,9.6,46,dye.darkened(0.22),0.21)
		else:
			shape([[162,49,46],[172,48,46],[182,37,35],[189,12,11]],IRON,0.26,0.12)
			box(0,164,0,49,5,47,EDGE,0.25)
			if s.hat==3:
				shape([[160,66,64],[162,66,64],[169,46,45]],IRON,0.29)
				box(0,160,0,67,2,65,EDGE,0.3)
			else:
				box(0,157,24,5.1,20,3,EDGE)
				for k in [-1,1]:
					box(k*21,153,0,5,20,26,IRON)
					for i in 3:
						box(k*(5+i*4),164,23.7,2,2,1.7,BRASS)
