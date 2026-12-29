extends "res://tests/raid.gd"

func key(code,pressed=true):
	var event=InputEventKey.new()
	event.keycode=code
	event.pressed=pressed
	g.input_event(event)

func mouse(pressed,button=MOUSE_BUTTON_LEFT):
	var event=InputEventMouseButton.new()
	event.button_index=button
	event.pressed=pressed
	event.position=g.project(r.foes[0].point,90)
	g.input_event(event)

func duel(distance):
	r.begin(true)
	assert(g.paused and r.foes.size()==1 and g.selected.is_empty())
	r.unit(0).point=Vector2.ZERO
	r.foes[0].point=Vector2.UP*distance
	g.orbit=0
	g.center_at(Vector2.ZERO)
	key(KEY_P)
	assert(not g.paused)
	g.cursor=g.project(r.foes[0].point,90)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://personal_test_%s_"%Time.get_ticks_usec()
	var gear=g.gear.rack.duplicate()
	duel(100)
	var foe=r.first_foe
	advance(2)
	assert(r.states[foe].wind>0 and r.states[0].wind==0)
	mouse(true,MOUSE_BUTTON_RIGHT)
	advance(28)
	assert(r.unit(0).health==89 and r.player.stamina==88)
	mouse(false,MOUSE_BUTTON_RIGHT)
	mouse(true)
	mouse(false)
	advance(5)
	assert(r.states[0].wind>0 and r.foes[0].health==126)
	reload_game()
	advance(22)
	assert(r.foes[0].health==106 and g.career.records[0].skills[0]>0)
	assert(g.career.records[1].skills[0]==0)
	advance(49)
	assert(r.states[foe].wind>0)
	g.cursor=g.project(r.foes[0].point,90)
	advance(1)
	key(KEY_SPACE)
	advance(6)
	reload_game()
	advance(21)
	assert(r.unit(0).health==89 and r.unit(0).point.y>110)
	assert(g.focus==r.unit(0).point)
	key(KEY_W)
	advance(28)
	key(KEY_W,false)
	mouse(true)
	advance(33)
	mouse(false)
	advance(5)
	assert(r.foes[0].health==70 and r.player.heavy)
	r.states[0].cool=0
	r.player.stamina=100.0
	r.states[foe].wind=0.35
	key(KEY_Q)
	advance(13)
	assert(r.states[foe].wind==0 and r.states[foe].stun>0)
	r.player.stamina=0.0
	key(KEY_SPACE)
	assert(r.player.dash_time==0)
	advance(45)
	assert(r.player.stamina>0)
	r.damage(foe,200,Vector2.ZERO)
	advance(1)
	assert(r.result=="Duel won" and g.gear.rack==gear and not g.gear.spoils)
	assert(g.career.records[0].wins==1 and g.career.records[1].wins==0)
	assert(g.members[0].health==89)
	assert(g.gear.order("wear",3))
	duel(400)
	mouse(true)
	advance(50)
	mouse(false)
	advance(4)
	assert(r.shots.size()==1 and r.states[0].ammo==7)
	reload_game()
	advance(22)
	assert(not r.shots and r.foes[0].health==99)
	assert(g.career.records[0].skills[1]>0)
	var meals=g.life.meals
	r.damage(0,200,Vector2.ZERO)
	advance(1)
	assert(r.result=="Duel lost" and g.members[0].health==20 and g.life.meals==meals)
	g.members[0].health=100
	r.begin()
	key(KEY_P)
	r.command(5)
	assert(r.states[0].lock==-1 and r.states[1].lock==5)
	g.members[1].point=g.members[0].point+Vector2.RIGHT*80
	r.damage(1,200,Vector2.ZERO)
	key(KEY_E)
	advance(181)
	assert(g.members[1].health==35 and r.states[0].aid==-1)
	r.finish(false)
	assert(g.selected==[0,1,2,3] and g.paused)
	key(KEY_SPACE)
	assert(not g.paused)
	# Play a complete duel at normal speed with no forced damage.
	assert(g.gear.order("wear",0))
	r.begin(true)
	key(KEY_P)
	for frame in 1200:
		g.cursor=g.project(r.foes[0].point,90)
		var f=r.states[0]
		if r.states[foe].wind>0:
			if not f.guard and f.wind<=0: mouse(true,MOUSE_BUTTON_RIGHT)
		else:
			if f.guard: mouse(false,MOUSE_BUTTON_RIGHT)
			if f.cool<=0 and r.in_range(r.unit(0).point,r.foes[0].point,r.reach(0)+9):
				mouse(true)
				mouse(false)
		g._physics_process(1.0/60)
		if not r.active: break
	assert(r.result=="Duel won" and r.unit(0).health>0)
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS personal melee, charge, guard, dodge, stamina, bash, duel, bow, saves, companion orders and aid")
	quit()
