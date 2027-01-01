extends Node3D
## The field is a temporary map. Campaign actors keep their raid IDs.
## The rest of the line has stable indices even before the reserves arrive.
const SIZES=[20,50,100,250,500]
const LINES=["West","East","Bows","Reserve"]
const CAPTAINS=["Oswin","Rowan","Ida","Godric","Baldwin","Rafe","Agnes","Torsten"]
enum { ADVANCE, HOLD, FOLLOW, CHARGE, FLANK, WALL, SCREEN, RETREAT, FREE }
const ORDERS=["Advance","Hold","Follow","Charge","Flank","Shield wall","Guard bows","Fall back","Independent"]
enum { WAITING, FIGHTING, ROUTED, BROKEN, SURRENDERED }
const EDGE=3150.0
const STEP=0.05
const LIMIT=120
const CELL=160.0
const SAVE=["size_side","general","delegated","selected","home","camera","elapsed","fraction","ticks","tally","lines","arrival","rally_at"]
const ACTOR=["point","health","angle","gait","speed"]
const Siege=preload("res://siege.gd")
const View=preload("res://field_view.gd")
const Check=preload("res://field_save.gd")

class Trooper:
	var point:Vector2
	var health=0.0
	var angle=0.0
	var gait=0.0
	var speed=0.0
	var line:int
	var offset:Vector2
	var weapon_id:int
	var shield_on:bool

var game
var raid
var active=false
var summons_open=false
var siege_open=false
var provisions=1
var siege
var siege_report=""
var size_side=20
var general=2
var delegated=false
var selected=0
var home=[]
var camera={}
var elapsed=0.0
var fraction=0.0
var ticks=0
var lines=[]
var arrival=[-1.0,-1.0]
var rally_at=0.0
var actors=[]
var grid={}
var view
var tally=[0,0]

func candidates():
	var ids=range(1,game.members.size())
	var paid=game.military.ready(game.market.day())
	for n in paid.size():
		if game.military.soldiers[paid[n]].veteran: ids.append(game.members.size()+n)
	return ids

func officer():
	if general<game.members.size(): return game.TITLES[general]
	var id=game.military.ready(game.market.day())[general-game.members.size()]
	return game.military.NAMES[id]

func doctrine():
	if officer()=="Aldric": return "Defensive"
	if officer() in ["Hugo","Elsbeth"]: return "Escort"
	return "Aggressive"

func line_name(id):
	if siege and id==siege.relief(): return "Relief"
	return "Levy" if game.fealty.serving and id==0 else LINES[id%4]

func commands(id):
	if id<0 or id>=4: return false
	if siege and id==siege.relief(): return false
	if game.fealty.serving: return game.fealty.entrusted(id)
	return not delegated

func action(op,id):
	if not active:
		if game.work.panel!="field" or not game.service.available(): return
		if op in ["summons","independent","sieges"]:
			if summons_open==(op=="summons") and siege_open==(op=="sieges"): return
			summons_open=op=="summons"
			siege_open=op=="sieges"
			size_side=game.fealty.muster if summons_open and game.fealty.muster else 20
			return
		if siege_open:
			if op=="provisions" and id in [1,2]: provisions=id
			if op in ["assault","defend"] and game.life.meals>=provisions:
				siege=Siege.new()
				siege.defending=op=="defend"
				siege.meals=provisions
				siege.gate=siege.strength()
				game.life.meals-=provisions
				delegated=false
				raid.begin(false,true)
			return
		if op=="size":
			if summons_open and game.fealty.muster: return
			if id>=0 and id<4: size_side=SIZES[id]
			return
		if summons_open:
			game.fealty.action(game,op)
			return
		match op:
			"general":
				var choices=candidates()
				if choices: general=choices[(choices.find(general)+1)%choices.size()]
			"lead","delegate":
				if op=="delegate" and not general: return
				delegated=op=="delegate"
				raid.begin(false,true)
		return
	match op:
		"select":
			if id>=0 and id<4: selected=id
		"handover":
			if game.fealty.serving or not general: return
			if not delegated and actors[general].health<=0:
				game.tell(officer()+" is wounded")
				return
			delegated=not delegated
			game.tell((officer() if delegated else game.TITLES[0])+" takes command")
		"order":
			if not commands(selected) or id<0 or id>=ORDERS.size(): return
			var line=lines[selected]
			if line.phase!=FIGHTING: return
			line.order=id
			if id==HOLD or id==WALL:
				# The anchor leads the front rank. Keep the centre of the
				# surviving slots in place when the ranks close up.
				var offsets=Vector2.ZERO
				var live=0
				for i in range(line.start,line.start+line.count):
					if actors[i].health>0:
						offsets+=actors[i].offset
						live+=1
				line.anchor=bound(line.center-offsets*(0.82 if id==WALL else 1.0)/maxi(1,live))
			objective(selected)
			game.tell(line_name(selected)+"   •   "+ORDERS[id])
		"call":
			if commands(3): summon(0)
		"rally":
			if not commands(selected) or elapsed<rally_at or actors[0].health<=0: return
			var line=lines[selected]
			if line.phase!=FIGHTING: return
			line.spirit=minf(40,line.spirit+25)
			rally_at=elapsed+12
			game.tell(line_name(selected)+" rallied")

func enter(saved=null):
	active=true
	raid.marks.clear()
	if saved:
		game.saves.apply_values(self,saved.duplicate(true),SAVE)
		if saved.has("siege"):
			siege=Siege.new()
			game.saves.apply_values(siege,saved.siege,Siege.SAVE)
	else:
		camera=game.saves.values(game,["focus","distance","pitch","orbit"])
		home=game.members.map(func(m): return m.point)
		elapsed=0.0
		fraction=0.0
		ticks=0
		rally_at=0.0
		selected=0
		arrival=[-1.0,-1.0]
		if siege: arrival[siege.defender()]=float(Siege.RELIEF)
	actors=game.members+game.military.actors
	for i in actors.size():
		var m=actors[i]
		if not saved:
			m.point=Vector2(((i+1)>>1)*101*(1 if i%2 else -1),720 if i==0 else 590)
			if siege:
				m.point.y=810 if i==0 else 690
				if not siege.defending and m.point.x<0: m.point.x-=155
			m.rotation.y=PI
		m.arm(game.gear.kit(i).weapon,false)
		if not saved:
			var state=raid.make_state()
			state.ammo=game.gear.quiver(i)
			state.ranged=raid.is_archer(i)
			raid.states.append(state)
	var oath=game.fealty
	var levy=oath.MUSTERS[size_side] if oath.serving else 0
	var sizes=Check.counts(size_side-actors.size(),levy)+Check.counts(size_side)
	for id in sizes.size(): deploy(id,sizes[id],saved)
	if oath.serving and not saved:
		if oath.favour>=2: lines[0].spirit=10.0
		if oath.defending(): lines[0].order=WALL
	for node in [game.road,game.market,game.trail,game.village]: node.hide()
	game.nav=self
	game.cam.far=15000
	view=View.new()
	add_child(view)
	view.setup(self)
	rebuild()
	if not saved:
		# Frame the deployed wings around Edwin within the two side panels.
		var reach=0.0
		for m in actors:
			if m.health>0: reach=maxf(reach,absf(m.point.x))
		game.distance=clampf((reach+100)*2.4,1180,4600)
		if siege: game.distance=2650
		game.pitch=0.94
		game.orbit=0.0
		game.center_at(actors[0].point)
		update_counts()
		if oath.serving or siege:
			for id in lines.size():
				if lines[id].phase==FIGHTING: objective(id)
	view.refresh(self)

func deploy(id,count,saved):
	var sign_y=1 if id<4 else -1
	var wing=id%4
	var cols=ceili(sqrt(count*2.2))
	var step_x=93
	var x=0.0
	if wing<2: x=(cols*step_x*0.5+60)*(-1 if wing==0 else 1)
	if siege and wing==0 and sign_y==siege.direction(): x-=155
	var anchor=Vector2(x,sign_y*[790,790,1590,2410][wing])
	if siege and wing<2: anchor.y=sign_y*490
	if not saved:
		lines.append({"start":actors.size(),"count":count,"anchor":anchor,"center":anchor,
			"phase":WAITING if wing==3 else FIGHTING,"order":ADVANCE,"intent":ADVANCE,
			"alive":0,"morale":100,"spirit":0.0,"goal":anchor})
	for j in count:
		var m=Trooper.new()
		m.line=id
		m.weapon_id=3 if wing==2 else 0
		m.shield_on=wing!=2
		m.offset=Vector2((j%cols-(cols-1)*0.5)*step_x,sign_y*floori(float(j)/cols)*94)
		if saved:
			game.saves.apply_values(m,saved.troops[actors.size()-raid.first_guest],ACTOR)
		else:
			m.point=anchor+m.offset
			m.angle=PI if id<4 else 0
			m.health=0 if wing==3 else 100
			var f=raid.make_state()
			f.ranged=wing==2
			raid.states.append(f)
		actors.append(m)

func capture():
	var data=game.saves.values(self,SAVE)
	if siege: data.siege=game.saves.values(siege,Siege.SAVE)
	data.troops=[]
	for i in range(raid.first_guest,actors.size()):
		data.troops.append(game.saves.values(actors[i],ACTOR))
	return data

# The camera and formation anchors can cross masonry. Feet and shots cannot.
func bound(p:Vector2):
	return p.clamp(-Vector2.ONE*EDGE,Vector2.ONE*EDGE)

func clear_at(p):
	return p==bound(p) and (not siege or (Siege.clear(p,siege.gate) and not siege.inside_ram(p)))

func visible_line(a,b):
	return not siege or siege.visible_line(a,b)

func free_slot(p,slots):
	p=bound(p)
	if siege and not Siege.clear(p,siege.gate): p.y=Siege.WALL*(1 if p.y>=0 else -1)
	if siege and siege.inside_ram(p):
		p.x=Siege.RAM_X+(-Siege.HALF_WIDTH if p.x<Siege.RAM_X else Siege.HALF_WIDTH)
	for j in 16:
		var q=bound(p+Vector2.from_angle(j*2.4)*sqrt(j)*106)
		if clear_at(q) and not slots.any(func(s):return s.distance_to(q)<85): return q
	return p

func rebuild():
	grid.clear()
	for i in actors.size():
		var m=actors[i]
		if m.health<=0: continue
		var cell=Vector2i((m.point/CELL).floor())
		if not grid.has(cell): grid[cell]=[]
		grid[cell].append(i)

func nearby(p:Vector2,radius:float):
	var result=[]
	var lo=Vector2i(((p-Vector2.ONE*radius)/CELL).floor())
	var hi=Vector2i(((p+Vector2.ONE*radius)/CELL).floor())
	for y in range(lo.y,hi.y+1):
		for x in range(lo.x,hi.x+1):
			var cell=grid.get(Vector2i(x,y))
			if cell: result.append_array(cell)
	return result

func nearest(p,first,last,limit):
	var best=-1
	var d=limit*limit
	var ids=nearby(p,limit+28) if limit<900 else range(first,last)
	for i in ids:
		if i<first or i>=last or actors[i].health<=0: continue
		var dist=p.distance_squared_to(actors[i].point)
		if dist<d and (limit==INF or visible_line(p,actors[i].point)):
			best=i
			d=dist
	return best

func summon(side):
	if arrival[side]>=0: return
	arrival[side]=elapsed+4.0
	if side==0: game.tell("The reserve will arrive in four seconds")

func reinforce(side):
	var line=lines[side*4+3]
	line.phase=FIGHTING
	for i in range(line.start,line.start+line.count): actors[i].health=100
	for i in range(side*4,side*4+3): lines[i].spirit+=12
	if siege and side==siege.defender():
		game.tell(siege.captain()+"’s relief force has arrived")
		return
	game.tell("Reinforcements!" if side==0 else "Enemy reserves have arrived")

func update_counts():
	tally=[0,0]
	for id in lines.size():
		var line=lines[id]
		if line.phase!=FIGHTING: continue
		var sum=Vector2.ZERO
		line.alive=0
		for i in range(line.start,line.start+line.count):
			if actors[i].health>0:
				sum+=actors[i].point
				line.alive+=1
		if line.alive: line.center=sum/line.alive
		tally[int(id>=4)]+=line.alive
	for i in raid.first_guest:
		if actors[i].health>0: tally[0]+=1

func surrounded(id):
	# Test both avenues of escape when morale breaks. A distant line on the
	# other side of the map cannot force a surrender.
	var center=lines[id].center
	var north=false
	var south=false
	for i in nearby(center,440):
		if (i<size_side)==(id<4) or actors[i].health<=0: continue
		var diff=actors[i].point-center
		if diff.length_squared()>400*400: continue
		if diff.y< -50: north=true
		if diff.y>50: south=true
		if north and south: return true
	return false

func command_tick():
	if delegated and actors[general].health<=0:
		delegated=false
		game.tell(officer()+" fell   •   you resume command")
	for side in 2:
		if lines[side*4+3].phase!=WAITING: continue
		if arrival[side]<0 and (side or not commands(3)) and (elapsed>=12 or tally[side]<size_side*0.65): summon(side)
		if arrival[side]>=0 and elapsed>=arrival[side]: reinforce(side)
	update_counts()
	for id in lines.size():
		var line=lines[id]
		if line.phase!=FIGHTING: continue
		var leader=actors[line.start]
		var morale=100.0-136*(1.0-float(line.alive)/line.count)+line.spirit
		if leader.health<=0: morale-=16
		if id<4 and (not siege or id!=siege.relief()) and (not game.fealty.serving or commands(id)):
			var chief=actors[general if delegated else 0]
			if chief.health<=0: morale-=10
			elif chief.point.distance_to(line.center)<470: morale+=9
			if minf(game.members[0].satiety,game.members[0].energy)<20: morale-=8
		line.spirit=move_toward(line.spirit,0,0.08)
		line.morale=clampi(roundi(morale-maxf(0,elapsed-45)*0.35),0,100)
		if not line.alive or not line.morale:
			line.phase=BROKEN
			if line.alive:
				line.phase=SURRENDERED if surrounded(id) else ROUTED
				var fate=" surrendered" if line.phase==SURRENDERED else " routed"
				game.tell(("Enemy " if id>=4 else "")+line_name(id)+fate)
			for i in range(line.start,line.start+line.count): actors[i].health=0
			tally[int(id>=4)]-=line.alive
	for id in lines.size():
		if lines[id].phase==FIGHTING: objective(id)
	for side in 2:
		if tally[side]==0 and lines[side*4+3].phase==WAITING: summon(side)

func objective(id):
	var line=lines[id]
	if siege and (not commands(id) or line.order in [ADVANCE,FREE]):
		line.intent=ADVANCE if siege.gate or id%4==2 else CHARGE
		line.goal=siege.goal(id)
		return
	var enemy=4 if id<4 else 0
	var target=actors[0].point
	var best=INF
	for j in range(enemy,enemy+4):
		if lines[j].phase!=FIGHTING: continue
		var d=line.center.distance_squared_to(lines[j].center)
		if d<best:
			best=d
			target=lines[j].center
	if best==INF and enemy==0:
		var survivor=nearest(line.center,0,raid.first_guest,INF)
		if survivor>=0: target=actors[survivor].point
	var wing=id%4
	var sign_y=1 if id<4 else -1
	var flank=-1 if wing==0 else 1
	var order=line.order
	var automatic=not commands(id)
	if automatic or order==FREE:
		order=ADVANCE
		var plan=doctrine() if id<4 and delegated else "Aggressive"
		if game.fealty.serving and automatic:
			# Harland holds his ground. The red host counters earlier.
			if id<4 and game.fealty.defending(): plan="Defensive"
			elif id>=4 and not game.fealty.defending(): plan="Counterattack"
		if wing<2 and plan=="Counterattack": order=WALL if elapsed<4 else CHARGE
		elif wing<2 and plan=="Defensive" and elapsed<8: order=WALL
		elif wing==1 and plan=="Escort" and elapsed<10: order=SCREEN
		elif wing==1 and elapsed<8: order=FLANK
		elif wing!=2 and elapsed>8: order=CHARGE
	line.intent=order
	var goal=target
	match order:
		HOLD,WALL: goal=line.anchor
		FOLLOW: goal=actors[0].point+Vector2(flank*310,180)
		RETREAT: goal=Vector2(line.anchor.x,sign_y*2320)
		SCREEN:
			var bows=lines[2+id-wing]
			if bows.phase==FIGHTING: goal=bows.center+bows.center.direction_to(target)*260
		FLANK:
			if (line.center.y-target.y)*sign_y>180:
				goal=Vector2(target.x+flank*680,target.y)
	if wing==2 and order==ADVANCE and line.center.distance_to(target)<530:
		for i in range(line.start,line.start+line.count):
			if actors[i].health>0 and raid.states[i].ammo>0:
				goal=line.anchor
				break
	line.goal=bound(goal)

func tick(dt):
	elapsed+=dt
	fraction+=dt
	while fraction>=STEP:
		fraction-=STEP
		if ticks%4==0: command_tick()
		rebuild()
		if siege: siege.tick(self)
		for id in lines.size():
			var line=lines[id]
			if line.phase!=FIGHTING: continue
			line.anchor=line.anchor.move_toward(line.goal,STEP*(210 if line.intent==CHARGE else 150))
			for i in range(line.start,line.start+line.count):
				if actors[i].health>0: advance(i,line)
		ticks+=1

func check_end():
	if siege: siege.check_end(self)
	elif not tally[1] and lines[7].phase!=WAITING: raid.finish(true)
	elif not tally[0] and lines[3].phase!=WAITING: raid.finish(false)
	elif elapsed>=LIMIT:
		update_counts()
		raid.finish(tally[0]>tally[1])

func advance(i,line):
	var m=actors[i]
	var f=raid.states[i]
	f.cool=maxf(0,f.cool-STEP)
	f.follow=maxf(0,f.follow-STEP)
	f.hit=maxf(0,f.hit-STEP)
	m.speed=0
	if f.get("stun",0)>0:
		f.stun-=STEP
		return
	if f.wind>0:
		f.wind=maxf(0,f.wind-STEP)
		if f.wind==0:
			f.follow=0.31
			raid.strike(i,f.victim)
		return
	var wall=line.intent==WALL
	var fixed=wall or line.intent==HOLD
	var bow=m.weapon_id==3 and f.ammo>0
	var slot=line.anchor+m.offset*(0.82 if wall else 1.0)
	var close=m.point.distance_squared_to(actors[0].point)<650*650
	var radius=750 if bow else (128 if fixed or line.intent==RETREAT else (420 if line.intent==CHARGE else 225))
	if close or (ticks+i)%4==0 or (f.target>=0 and actors[f.target].health<=0):
		var friendly=i<size_side
		f.target=nearest(m.point,size_side if friendly else 0,actors.size() if friendly else size_side,radius)
	f.guard=wall
	var dest=slot
	if f.target>=0:
		var p=actors[f.target].point
		var dist=m.point.distance_to(p)
		f.ranged=bow and dist>raid.Gear.KNIFE_RANGE
		if dist<=raid.reach(i) and visible_line(m.point,p):
			m.angle=atan2(p.x-m.point.x,p.y-m.point.y)
			if f.cool<=0:
				f.wind=raid.wind_time(i)
				f.victim=f.target
				f.cool=raid.attack_period(i)
			return
		if not fixed and line.intent!=RETREAT: dest=p
	move(i,dest,STEP,225 if line.intent==CHARGE else 178)

func move(i,dest,dt,speed):
	var m=actors[i]
	var p:Vector2=m.point
	if siege: dest=siege.route(p,dest)
	var delta=(dest-p).limit_length(speed*dt)
	var push=Vector2.ZERO
	var neighbours=nearby(p,95)
	for j in neighbours:
		if i==j or actors[j].health<=0: continue
		var diff=p-actors[j].point
		var d=diff.length()
		if d<78: push+=diff.normalized()*(78-d)
	delta=(delta+push*minf(1,dt*14)).limit_length(speed*dt)
	if siege:
		# Keep a file from squeezing through a stationary rank. Retain the
		# tangential step so a blocked fighter can slide along the line.
		for j in neighbours:
			if i==j or actors[j].health<=0: continue
			var away=p-actors[j].point
			var gap=away.length()
			if gap>0 and gap<90:
				var normal=away/gap
				delta+=normal*maxf(0,minf(0,72-gap)-delta.dot(normal))
	if delta.length_squared()<0.01: return
	if siege and (not visible_line(p,p+delta) or siege.inside_ram(p+delta)):
		# Slide along the face of the wall or the side of the opening.
		if clear_at(p+Vector2(delta.x,0)) and visible_line(p,p+Vector2(delta.x,0)): delta.y=0
		else: delta.x=0
		if not clear_at(p+delta) or not visible_line(p,p+delta): return
	m.point=bound(p+delta)
	m.speed=delta.length()/dt
	if i<raid.first_guest: raid.face(m,dest,dt)
	else:
		m.gait+=delta.length()*0.055
		m.angle=lerp_angle(m.angle,atan2(delta.x,delta.y),0.5)

func report(side):
	var captured=0
	var scattered=0
	var standing=0
	for id in range(side*4,side*4+4):
		var line=lines[id]
		if line.phase==WAITING: standing+=line.count
		elif line.phase==ROUTED: scattered+=line.alive
		elif line.phase==SURRENDERED: captured+=line.alive
		for i in range(line.start,line.start+line.count):
			if actors[i].health>0: standing+=1
	if side==0:
		for i in raid.first_guest:
			if actors[i].health>0: standing+=1
	var wounded=size_side-standing-scattered-captured
	return "%s  •  %d safe  •  %d down  •  %d scattered  •  %d held"%["Enemy" if side else "Allies",standing,wounded,scattered,captured]

func leave(won,reason):
	raid.result="Meadow won" if won else ("Company retreated" if reason=="withdraw" else "Meadow lost")
	if siege:
		if siege.defending: raid.result="Thornwatch held" if won else "Thornwatch fell"
		else: raid.result="Thornwatch taken" if won else "Assault repelled"
		if reason=="withdraw": raid.result="Company retreated"
		siege_report=siege.summary(self)
		siege=null
	raid.report=report(0)
	raid.skirmish.summary=report(1)
	raid.skirmish.reset()
	game.career.log_event(0,raid.result+"   •   "+raid.report)
	if game.fealty.serving: game.fealty.settle(game,won,reason)
	for i in home.size(): game.members[i].point=home[i]
	for node in [game.road,game.market,game.trail,game.village]: node.show()
	game.nav=game.road.nav
	game.cam.far=5500
	game.saves.apply_values(game,camera,camera.keys())
	active=false
	view.hide()
	view.queue_free()
	view=null
	grid.clear()
	actors.clear()
	lines.clear()
	home.clear()
	game.frame()
