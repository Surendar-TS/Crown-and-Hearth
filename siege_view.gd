extends "res://builder.gd"
## Static stonework and separate movable leaves, timber frame and striking beam.
## As in the field renderer the simulation is the only animation clock.
const STONE=["887e6c","786e5e","928878","847c70","9d9280"]
const OAK=["874628","9c5831","844527","a56539"]
const IRON="3c4141"
const BRASS="e7b969"
var cloth
var ram
var beam
var gate
var debris
var cutaway=ShaderMaterial.new()
var blockers=[]
var screened=PackedVector3Array()

func build(s):
	cloth="217477" if s.defending else "9e382b"
	part("Curtain")
	for side in [-1,1]:
		for i in 10:
			var x=side*(760+i*320)
			masonry(x,320,160,5)
			box(x,246,0,320,24,177,"b1a58c")
			for dx in [-120,40]:
				box(x+dx,292,0,82,74,156,"998f79")
				box(x+dx,331,0,90,11,165,"b9ad92")
			if i%2==0:
				box(x,114,0,93,236,212,"766e61")
				box(x,233,0,99,26,218,"a5987c")
		tower(side*450)
	part("RoyalStandard")
	var z=s.standard().y
	box(0,11,z,66,22,66,"69604d")
	box(0,170,z,10,336,10,"56361f")
	box(0,340,z,23,23,23,BRASS,0.1,PI/4)
	box(59,267,z,115,87,6,cloth)
	box(59,267,z,37,37,9,BRASS,0.05,PI/4)
	for y in [226,308]: box(59,y,z,115,6,8,BRASS)
	part("OakGate")
	for side in [-1,1]:
		for i in 9:
			var x=side*(17+i*33)
			var height=266-i*3
			box(x,height*0.5,0,32,height,42,OAK[i%4])
			box(x,height,0,33,11,48,"c8894d")
		for face in [-1,1]:
			box(side*148,136,face*26,310,21,10,"5a301c",0.05,side*-0.52)
			for y in [47,133,212]:
				box(side*150,y,face*33,286,19,10,IRON)
				for x in [28,105,190,270]:
					box(side*x,y,face*41,9,9,7,BRASS,0.25)
			box(side*32,127,face*43,24,43,9,"65553e")
			box(side*32,125,face*52,15,16,12,BRASS,0.25)
	part("Splinters")
	for side in [-1,1]:
		for i in 19:
			box(side*rng.randf_range(233,310),rng.randf_range(5,25),rng.randf_range(-107,107),
				14,18,rng.randf_range(38,116),OAK[i%4],0.04,0,rng.randf_range(-0.3,0.3),rng.randf_range(-1,1))
	part("Ram")
	for side in [-1,1]:
		box(side*52,57,0,15,17,223,"68361d")
		for axle in [-73,73]:
			box(side*52,100,axle,14,111,15,"955529")
			box(side*52,103,axle*0.62,11,121,12,"c68249",0.06,0,signi(axle)*0.52)
			box(side*68,34,axle,19,68,68,IRON,0.29)
			box(side*78,34,axle,5,55,55,"955529",0.29)
			box(side*82,34,axle,11,21,21,BRASS,0.29)
			box(0,149,axle,127,13,13,"794222")
		for i in 10:
			box(side*39,155,i*24-108,85,11,23,OAK[i%4],0.04,-side*0.38)
		for z0 in [-101,0,101]:
			box(side*39,163,z0,87,6,13,IRON,0.04,-side*0.38)
	box(0,174,0,14,14,250,"dda75a")
	part("Striker")
	box(0,96,0,41,42,302,"6a391d",0.24)
	box(0,96,-155,57,57,50,"626467",0.26)
	for z0 in [-175,-134,-58,58,134]:
		box(0,96,z0,60 if z0<=-134 else 49,60 if z0<=-134 else 49,11,IRON,0.25)
	part("")
	cutaway.shader=preload("res://siege_cutaway.gdshader")
	for module in ["Curtain","OakGate","RoyalStandard","Ram","Striker"]:
		get_node(module).material_override=cutaway
	# The two towers extend above the curtain, leaving the breach clear.
	for side in [-1,1]:
		blockers.append(AABB(Vector3(side*450-173,0,-135),Vector3(346,540,270)))
		blockers.append(AABB(Vector3(600 if side>0 else -3800,0,-109),Vector3(3200,337,218)))
	ram=get_node("Ram")
	beam=get_node("Striker")
	gate=get_node("OakGate")
	debris=get_node("Splinters")
	if s.defending:
		ram.rotation.y=PI
		beam.rotation.y=PI
	refresh(s)

func masonry(x,w,d,rows):
	for row in rows:
		var cols=3+row%2
		var width=float(w)/cols
		for j in cols:
			box(x-w*0.5+width*(j+0.5),row*47+21,0,width-1,46,d+rng.randf_range(-4,4),STONE[rng.randi()%5],0.045)

func tower(x):
	masonry(x,300,222,9)
	box(x,27,0,321,58,238,"726c60")
	for h in [65,240,403]: box(x,h,0,312,18,236,"aca086")
	box(x,427,0,334,36,261,"8e836f")
	box(x,449,0,346,14,270,"b7ab92")
	for side in [-1,1]:
		for dx in [-126,0,126]:
			box(x+dx,493,side*97,75,78,70,"a19581")
			box(x+dx,534,side*97,81,10,76,"bdb29c")
		box(x+side*128,492,0,69,78,63,"998c76")
		for dx in [-86,86]:
			box(x+dx,311,side*114,14,74,8,"322e26")
			box(x+dx,322,side*114,37,12,8,"322e26")
		var z=side*127
		box(x,371,z,148,11,14,BRASS)
		box(x,293,z,95,148,8,cloth)
		box(x,220,z,67,67,8,cloth,0.03,PI/4)
		box(x,286,z,52,52,10,BRASS,0.04,PI/4)
		box(x,286,z,28,28,12,cloth,0.04,PI/4)
		for dx in [-45,45]: box(x+dx,295,z,5,149,10,BRASS)

func refresh(s):
	gate.visible=s.gate>0
	debris.visible=not gate.visible
	ram.visible=gate.visible
	beam.visible=gate.visible
	if not gate.visible: return
	ram.position=Vector3(s.RAM_X,0,s.direction()*s.ram)
	var pull=0.0
	if s.ram==s.STOP:
		pull=sin(PI*pow(s.swing/s.PERIOD,3))*52
		if s.gate<s.strength(): pull-=16*maxf(0,1-s.swing*6)
	beam.position=ram.position+Vector3(0,0,s.direction()*pull)
	gate.position.z=-s.direction()*maxf(0,-pull)*0.5

# A chest-height ray rejects unobstructed fighters before the shader runs.
# Keep the closed gate intact over enemies waiting on the opposite side.
func reveal(field,local):
	var cam=field.game.cam
	var back=cam.global_basis.z
	screened.clear()
	var bounds=blockers.duplicate()
	if gate.visible:
		bounds.append(gate.transform*gate.get_aabb())
		bounds.append(ram.transform*ram.get_aabb())
	bounds.append(get_node("RoyalStandard").get_aabb())
	for i in field.actors.size():
		var m=field.actors[i]
		if m.health<=0 or (gate.visible and i>=field.size_side): continue
		var chest=Vector3(m.point.x,90,m.point.y)
		var at=local*chest
		if absf(at.x)>cam.size*0.8+100 or absf(at.y)>cam.size*0.5+140: continue
		for box in bounds:
			if box.intersects_segment(chest,chest+back*850)!=null:
				screened.append(at)
				break
	cutaway.set_shader_parameter("count",screened.size())
	if screened.size():
		cutaway.set_shader_parameter("fighters",screened)
		cutaway.set_shader_parameter("half_height",80*cam.global_basis.y.y)
