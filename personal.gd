extends RefCounted
## Direct control belongs to roster slot zero. Save actions already in motion,
## never the physical keys or mouse buttons held on this computer.
const SAVE=["stamina","regen_wait","aim","dash","dash_time","heavy","bash"]
const CHARGE=0.52
const DASH_TIME=0.21
const DODGE_COST=26
const BLOCK_COST=12
var raid
var game
var stamina=100.0
var regen_wait=0.0
var aim=Vector2.UP
var dash=Vector2.ZERO
var dash_time=0.0
var heavy=false
var bash=false
var keys={}
var charging=false
var charge=0.0

func _init(battle):
	raid=battle
	game=raid.game

func release_inputs():
	keys.clear()
	charging=false
	charge=0.0
	raid.states[0].guard=false

func direction():
	var v=Vector2(int(keys.has(KEY_D))-int(keys.has(KEY_A)),int(keys.has(KEY_S))-int(keys.has(KEY_W)))
	return v.normalized().rotated(-game.orbit)

func point_weapon():
	var origin=raid.unit(0).point
	var target=raid.pick(game.cursor)
	# Aim at chest height, snapping to a hovered silhouette at any zoom.
	var at=game.ground_point(game.cursor,90)
	if target>=raid.first_foe: at=raid.unit(target).point
	if at.distance_squared_to(origin)>1: aim=origin.direction_to(at)
	raid.unit(0).rotation.y=atan2(aim.x,aim.y)

func spend(cost):
	if stamina<cost:
		game.tell("Catch your breath")
		return false
	stamina-=cost
	regen_wait=0.55
	return true

func can_draw():
	return raid.is_archer(0) and raid.states[0].ammo>0 and raid.nearest(raid.unit(0).point,raid.first_foe,raid.states.size(),raid.Gear.KNIFE_RANGE)<0

func key(event):
	var code=event.keycode
	if code not in [KEY_W,KEY_A,KEY_S,KEY_D,KEY_SHIFT,KEY_Q,KEY_E,KEY_SPACE]: return false
	if not event.pressed:
		keys.erase(code)
		return true
	if game.paused or raid.unit(0).health<=0: return true
	keys[code]=true
	var f=raid.states[0]
	if dash_time>0 or f.wind>0: return true
	match code:
		KEY_SPACE:
			if not spend(DODGE_COST): return true
			dash=direction()
			if dash==Vector2.ZERO: dash=-aim
			dash_time=DASH_TIME
			raid.clear_order(0)
			charging=false
		KEY_Q:
			if f.cool<=0:
				point_weapon()
				attack(true)
		KEY_E:
			if raid.duel: return true
			var patient=-1
			var distance=94.0
			for i in range(1,raid.aid_limit):
				var ally=raid.unit(i)
				if ally.health<=0 and not raid.team.claimed(i) and raid.in_range(raid.unit(0).point,ally.point,distance):
					patient=i
					distance=raid.unit(0).point.distance_to(ally.point)
			if patient<0: game.tell("Stand beside a fallen companion")
			else:
				charging=false
				raid.clear_order(0)
				f.aid=patient
	return true

func mouse(event):
	var f=raid.states[0]
	if game.paused or raid.unit(0).health<=0: return
	if event.button_index==MOUSE_BUTTON_RIGHT:
		f.guard=false
		if event.pressed and f.wind<=0 and dash_time<=0:
			charging=false
			if not raid.unit(0).shield_on: game.tell("Equip a buckler to block")
			elif stamina>=BLOCK_COST:
				raid.clear_order(0)
				point_weapon()
				f.guard=true
		return
	if event.button_index!=MOUSE_BUTTON_LEFT: return
	if event.pressed:
		if f.cool>0 or f.guard or dash_time>0: return
		raid.clear_order(0)
		charging=true
		charge=0.0
		f.ranged=can_draw()
	elif charging:
		point_weapon()
		attack(false)

func attack(is_bash):
	var f=raid.states[0]
	charging=false
	var ranged=not is_bash and f.ranged
	var strong=not ranged and not is_bash and charge>=CHARGE
	if not spend(20 if is_bash else (29 if strong else 13)): return
	raid.clear_order(0)
	heavy=strong
	bash=is_bash
	f.ranged=ranged
	f.wind=0.19 if bash else maxf(0.06,raid.wind_time(0)-charge)
	f.cool=0.95 if bash else raid.attack_period(0)*(1.15 if heavy else 1.0)

func target_in_arc(reach,minimum):
	var src=raid.unit(0).point
	var best=-1
	var ids=game.field.nearby(src,reach+28) if game.field.active else range(raid.first_foe,raid.states.size())
	for i in ids:
		if i<raid.first_foe: continue
		var m=raid.unit(i)
		if m.health<=0 or not raid.in_range(src,m.point,reach): continue
		var score=aim.dot(src.direction_to(m.point))
		if score>minimum:
			best=i
			minimum=score
	return best

func impact():
	var f=raid.states[0]
	f.follow=0.31
	if f.ranged:
		raid.fire_arrow(0,target_in_arc(raid.reach(0),0.993),aim)
		return
	var victim=target_in_arc(105 if bash else raid.reach(0)+9,0.53)
	if victim<0: return
	var foe=raid.states[victim]
	if bash:
		raid.clear_order(victim)
		foe.stun=0.7
	var amount=6 if bash else roundi(raid.power(0)*(1.8 if heavy else 1.0))
	raid.damage(victim,amount,raid.unit(0).point.lerp(raid.unit(victim).point,0.57))
	game.career.hit(0,victim,false)

func blocks(source):
	if source==null or aim.dot(raid.unit(0).point.direction_to(source))<0.15: return false
	if stamina<BLOCK_COST: return false
	spend(BLOCK_COST)
	if stamina<BLOCK_COST: raid.states[0].guard=false
	return true

func move(delta,dt):
	var m=raid.unit(0)
	for step in [delta,Vector2(delta.x,0),Vector2(0,delta.y)]:
		if step.is_zero_approx(): continue
		var p=m.point+step
		if not game.nav.clear_at(p) or not game.nav.visible_line(m.point,p): continue
		var clear=true
		var ids=game.field.nearby(p,86) if game.field.active else range(1,raid.states.size())
		for i in ids:
			if i==0: continue
			var other=raid.unit(i)
			if other.health<=0 or (raid.duel and i<raid.first_foe): continue
			if p.distance_to(other.point)<minf(58,m.point.distance_to(other.point)):
				clear=false
				break
		if clear:
			m.point=p
			m.speed=step.length()/dt
			break

func tick(dt):
	var f=raid.states[0]
	var m=raid.unit(0)
	regen_wait=maxf(0,regen_wait-dt)
	if dash_time>0:
		move(dash*590*minf(dt,dash_time)*m.condition(),dt)
		dash_time=maxf(0,dash_time-dt)
		return
	var v=direction()
	if f.aid>=0:
		if v!=Vector2.ZERO or raid.unit(f.aid).health>0: raid.clear_order(0)
		else:
			raid.tend(0,dt)
			return
	if f.wind>0:
		f.wind=maxf(0,f.wind-dt)
		if f.wind==0: impact()
	elif not game.rotating and not game.orders.open and game.orders.pending<0 and game.hud.hit(game.cursor)=="": point_weapon()
	if not charging and f.wind==0 and f.follow==0: f.ranged=can_draw()
	if charging: charge=minf(raid.wind_time(0) if f.ranged else CHARGE,charge+dt)
	var slow=charging or f.guard or f.wind>0
	var sprint=not slow and v!=Vector2.ZERO and keys.has(KEY_SHIFT) and stamina>0
	if sprint:
		stamina=maxf(0,stamina-dt*22)
		regen_wait=0.55
		if stamina==0: keys.erase(KEY_SHIFT)
	elif not slow and regen_wait==0:
		stamina=minf(100,stamina+dt*23)
	if v!=Vector2.ZERO:
		move(v*(325 if sprint else (105 if slow else 205))*m.condition()*dt,dt)

func pose():
	var f=raid.states[0]
	if not charging and dash_time<=0 and not (bash and (f.wind>0 or f.follow>0)): return f
	# Show the drawn bow or raised blade without scheduling an impact.
	var preview=f.duplicate()
	if charging:
		var wind=raid.wind_time(0)
		preview.wind=maxf(0.001,wind-charge if f.ranged else wind*(1.0-0.62*charge/CHARGE))
	elif dash_time>0:
		preview.dodge=sin(PI*dash_time/DASH_TIME)
	else:
		preview.bash=true
	return preview
