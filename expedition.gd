extends Node3D
## Persistent exploration and two merchant runs. A patrol hands its actual
## positions to Raid on contact. Only that band is removed after a victory.
const Art=preload("res://northland.gd")
const CAMPS=[Vector2(-1110,-3190),Vector2(1110,-4640)]
const CHESTS=[Vector2(-1390,-2890),Vector2(1390,-4340),Vector2(-960,-3930)]
const TITLES=["Fox Hollow","Crow Hill","Lost strongbox"]
const TOLLS=[34,26]
const PAY=[17,24,12]
const GATE=Vector2(0,-5480)
const START=Vector2(0,-1350)
const ORIGIN=Vector2(-3600,-10000)
const SIZE=Vector2i(144,170)
const STEP=50
const SAVE=["charted","cleared","opened","legs","escorting","cart_z","battle","follow","risk","seen"]
var game
var woodland
var charted=[false,false,false]
var cleared=[false,false]
var opened=[false,false,false]
var legs=0
var escorting=false
var passage=false
var cart_z=START.y
var battle=-1
var follow=false
var seen=PackedByteArray()
var fog
var mist=FastNoiseLite.new()
var image
var last_cells=[]
var cart
var merchant
var chests=[]
var camps=[]
var bands=[]
var risk=false
var courier_speed=0.0

func setup(g):
	game=g
	woodland=Art.new()
	add_child(woodland)
	woodland.woodland(g)
	for i in 2:
		var p=CAMPS[i]
		var camp=Art.new()
		add_child(camp)
		camp.position=Vector3(p.x,0,p.y)
		camp.hideout(i)
		camps.append(camp)
		g.nav.obstacle(p.x,p.y,309,291)
		g.nav.obstacle(p.x,p.y-197,642,34)
		g.nav.obstacle(p.x+252,p.y+72,103,102)
		g.nav.obstacle(p.x-228,p.y+103,14,14)
		var kinds=g.raid.Skirmish.lineup(0,false,false,i)
		var band=[]
		for j in 3:
			var b=g.raid.make_bandit(j,kinds[j])
			add_child(b)
			band.append(b)
		bands.append(band)
	chart_fog()
	for p in CHESTS:
		var chest=Art.new()
		add_child(chest)
		chest.position=Vector3(p.x,0,p.y)
		chest.coffer()
		chests.append(chest)
		g.nav.obstacle(p.x,p.y,103,66)
	cart=preload("res://craft.gd").new()
	add_child(cart)
	cart.wagon()
	merchant=g.Marcher.new()
	add_child(merchant)
	merchant.setup(g.Studies.Figure.DEFAULT.merged({"cloth":2,"hat":1,"garb":3,"beard":2,"hair":5,"weapon":0,"dye":2},true),0)
	refresh()

func chart_fog():
	mist.seed=234
	mist.frequency=0.084
	image=Image.create(SIZE.x,SIZE.y,false,Image.FORMAT_RGBA8)
	seen.resize(SIZE.x*SIZE.y)
	for y in SIZE.y:
		for x in SIZE.x:
			var i=y*SIZE.x+x
			# The southern pass is known even on an imported save.
			var z=ORIGIN.y+y*STEP
			var alpha=clampf((-1720-z+60*sin(0.41*x))/310.0,0,1)
			seen[i]=roundi(255*alpha)
			paint(x,y)
	fog=ImageTexture.create_from_image(image)

func paint(x,y):
	var blend=0.42+0.62*mist.get_noise_2d(x,y)
	var c=Color("101b21").lerp(Color("334440"),blend)
	c.a=seen[y*SIZE.x+x]/255.0
	image.set_pixel(x,y,c)

func explore():
	var changed=false
	for i in game.members.size():
		var m=game.members[i]
		if last_cells.size()<=i: last_cells.append(Vector2i(-1,-1))
		if m.point.y> -800 or m.health<=0: continue
		var cell=Vector2i(((m.point-ORIGIN)/STEP).floor())
		if cell==last_cells[i]: continue
		last_cells[i]=cell
		if uncover(cell): changed=true
	if changed: fog.update(image)

func uncover(cell):
	var changed=false
	for y in range(cell.y-19,cell.y+20):
		for x in range(cell.x-19,cell.x+20):
			if y<0 or y>=SIZE.y: continue
			var k=y*SIZE.x+x
			if seen[k]==0: continue
			var d=cell.distance_to(Vector2i(x,y))
			var a=roundi(255*clampf((d-14.4+0.52*sin(x+y*0.71))/4,0,1))
			if a<seen[k]:
				seen[k]=a
				paint(x,y)
				changed=true
	return changed

func close_to(p,r):
	for m in game.members:
		if m.health>0 and p.distance_squared_to(m.point)<=r*r: return true
	return false

func departure():
	return START if legs==0 else GATE

func cart_point():
	return Vector2(-125,cart_z)

func destination():
	return GATE if legs==0 else START

func where(id):
	if id==7: return game.village.SQUARE
	if passage and id in [0,1] and not cleared[id]:
		return CAMPS[id].move_toward(Vector2(0,CAMPS[id].y),470)
	if id<3: return CHESTS[id]
	return [GATE,game.Road.CAMP,cart_point() if escorting else departure(),destination()][id-3]

func action(op,id):
	if game.raid.active: return
	match op:
		"passage":
			if escorting or (passage and not game.service.available()): return
			passage=not passage
		"scout":
			game.work.panel=""
			follow=false
			game.center_at(where(id))
		"track":
			follow=not follow
			if follow: game.action("focus")
		"escort":
			if passage: return
			if not escorting:
				if legs>=2: return
				escorting=true
				cart_z=START.y if legs==0 else GATE.y
				position_cart(0)
			march(6)
		"march": march(id)

func march(id):
	game.work.panel=""
	game.action("all")
	game.raid.debrief=false
	for m in game.members: m.role=0
	var guarding=id==6
	follow=true
	game.orbit=-0.23
	game.pitch=0.88
	game.distance=1270
	if guarding:
		game.run=false
		game.form=0
	# Approach on the east side of the cart. If the company has already
	# passed the merchant, rendezvous before continuing to the endpoint.
	if guarding and not close_to(cart_point(),380):
		game.order(Vector2(68,cart_z))
		game.order(Vector2(68,destination().y),true)
	else: game.order(Vector2(68,destination().y) if guarding else where(id))
	game.action("focus")
	game.tell("Space to move" if game.paused else ("Guard the cart" if guarding else "Company on the march"))

func position_cart(dt):
	merchant.visible=escorting
	cart.visible=escorting
	if not escorting: return
	var dir=-1 if legs==0 else 1
	var p=cart_point()
	merchant.point=p+Vector2(0,147*dir)
	merchant.rotation.y=PI if dir<0 else 0
	cart.position=Vector3(p.x,0,p.y)
	cart.rotation.y=merchant.rotation.y
	merchant.speed=courier_speed
	merchant.animate(dt)

func drive(dt):
	if not escorting: return
	var before=cart_z
	var dir=-1 if legs==0 else 1
	var lead=-INF
	for m in game.members:
		if m.health>0 and m.point.distance_to(cart_point())<385:
			lead=maxf(lead,dir*(m.point.y-cart_z))
	if lead> -55:
		cart_z=move_toward(cart_z,destination().y,minf(164*dt,lead+55))
	courier_speed=absf(before-cart_z)/dt
	if cart_z==destination().y:
		game.market.silver+=TOLLS[legs]
		game.tell("Escort complete    +%d silver"%TOLLS[legs])
		game.hint_time=4
		legs+=1
		escorting=false
	position_cart(dt)

func patrol(i,dt):
	# Out and back between the tents and the roadside ambush.
	var dir=1 if i==0 else -1
	var center=CAMPS[i]+Vector2(dir*(575+335*cos(game.clock*0.26+i)),303)
	var spotted=false
	var contact=false
	for j in 3:
		var b=bands[i][j]
		var p=center+Vector2(dir*[0,-100,15][j],[0,58,-111][j])
		var delta=p-b.point
		b.speed=minf(93,delta.length()/dt) if dt>0 else 0
		b.point=p
		b.rotation.y=PI*0.5*signf(-dir*sin(game.clock*0.26+i))
		if close_to(p,710): spotted=true
		if close_to(p,455): contact=true
	for b in bands[i]:
		b.visible=spotted
		if spotted: b.animate(dt)
	return contact

func refresh():
	for i in 3:
		chests[i].visible=charted[i]
		chests[i].opened(opened[i])
		if i==2: continue
		camps[i].visible=charted[i]
		if cleared[i] or battle==i:
			for b in bands[i]: b.hide()
		else: patrol(i,0)
	position_cart(0)

func tick(dt):
	explore()
	if game.raid.active or game.raid.debrief: return
	drive(dt)
	for i in 3:
		if not charted[i] and (close_to(CHESTS[i],665) or (i<2 and close_to(CAMPS[i],680))):
			charted[i]=true
			if i<2: camps[i].show()
			chests[i].show()
			game.tell("Discovered    •    "+TITLES[i])
		if i<2 and not cleared[i]:
			var contact=patrol(i,dt)
			if not passage and (contact or close_to(CAMPS[i],467) or close_to(CHESTS[i],230)):
				engage(i)
				return
			continue
		if not opened[i] and close_to(CHESTS[i],175):
			opened[i]=true
			chests[i].opened(true)
			game.market.silver+=PAY[i]
			game.life.meals+=2
			game.tell("Recovered    +%d silver    +2 meals"%PAY[i])
			game.hint_time=4
	if follow:
		if game.selected: game.center_at(game.centroid(game.selected))
		if not game.members.any(func(m):return m.targets): follow=false

func engage(i):
	battle=i
	risk=escorting and close_to(cart_point(),785)
	follow=false
	for b in bands[i]: b.hide()
	# Reveal the fight even when the company approached behind the tents.
	if uncover(Vector2i(((bands[i][0].point-ORIGIN)/STEP).floor())): fog.update(image)
	courier_speed=0
	position_cart(0)
	game.raid.begin()
	game.tell("Ambush    •    P to fight")

func at_risk():
	return battle>=0 and risk

func resolve(won):
	var r=game.raid
	if won:
		cleared[battle]=true
		charted[battle]=true
		camps[battle].show()
		chests[battle].show()
		if uncover(Vector2i(((CAMPS[battle]-ORIGIN)/STEP).floor())): fog.update(image)
		r.result=TITLES[battle]+" secured"
		r.report="Approach the marked chest to claim the cache"
	else:
		r.result="Escort lost" if escorting else "Forced retreat"
		r.report="Regrouped at the watchfire    •    Rest before trying again"
		escorting=false
		position_cart(0)
		var slots=[]
		for m in game.members:
			m.point=game.nav.free_slot(game.Road.CAMP,slots)
			slots.append(m.point)
		game.center_at(game.Road.CAMP)
	battle=-1
	refresh()

func capture():
	var data=game.saves.values(self,SAVE)
	data.passage=passage
	return data

func restore(data):
	# The v0.9 fog bitmap ended at the same southern edge.
	if data.seen.size()<seen.size():
		data=data.duplicate()
		data.seen=seen.slice(0,seen.size()-data.seen.size())+data.seen
	passage=data.get("passage",false)
	game.saves.apply_values(self,data,SAVE)
	for y in SIZE.y:
		for x in SIZE.x: paint(x,y)
	fog.update(image)
	refresh()
