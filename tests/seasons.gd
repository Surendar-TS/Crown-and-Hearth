extends "res://tests/settlement.gd"

func date(day,hour=9):
	g.clock=(day*24+hour-9)*life.HOUR
	advance(0.1)
	assert(g.market.visit==day and g.seasons.season==floori(day/2.0)%4)

func test():
	scene=load("res://workshop.tscn").instantiate()
	root.add_child(scene)
	bind_game()
	g.saves.prefix="user://test_seasons_%s_"%Time.get_ticks_usec()
	g.action("gait")
	var m=g.market
	var p=g.production
	assert(m.goods.size()==18 and m.orders==[0,0,0])
	assert(m.contract(2)[1]==10 and m.price(10,false)==3)
	# Bulk purchases are all or nothing, including the trader’s purse.
	var total=m.silver+m.funds
	m.action("buy",10,true)
	assert(p.goods[0]==5 and m.goods[10]==1 and m.silver==2)
	m.action("buy",10,true)
	assert(p.goods[0]==5 and m.silver==2 and m.funds+m.silver==total)
	assert(m.trade(16,true).contains("silver") and w.refined[0]==0)
	m.action("sign",2)
	roundtrip()
	m=g.market
	p=g.production
	assert(m.orders[2]==1 and m.goods[10]==1 and p.goods[0]==5)
	w.stock=[20,10]
	for i in 2:
		w.preview(5+i)
		assert(w.place([Vector2(1025,500),Vector2(625,125)][i]))
		g.halt()
		w.complete(w.sites[i])
	g.roster([0])
	life.assign(g.members[0],p.PRODUCER)
	p.orders[2]=1
	advance(0.2)
	assert(m.available(10)==3 and m.owned(10)==5)
	m.action("sell",10,true)
	m.action("deliver",2)
	assert(m.orders[2]==1 and m.silver==2 and m.owned(10)==5)
	g.halt()
	m.action("deliver",2)
	m.action("deliver",2)
	assert(m.silver==21 and p.goods[0]==1 and m.orders[2]==2)
	p.orders[2]=0
	date(1)
	assert(m.orders[2]==0 and m.contract(2)[1]==16)
	for id in [16,17]:
		m.action("buy",id)
		assert(w.refined[id-16]==1)
		m.action("sell",id)
		assert(w.refined[id-16]==0)
	m.action("sign",2)
	date(1,18)
	assert(m.orders[2]==3)
	date(3,22)
	life.assign(g.members[0],p.PRODUCER)
	p.orders[0]=1
	advance(14)
	assert(w.sites[0].harvest_size==6 and w.sites[0].due-g.clock<=5*life.HOUR)
	var deadline=w.sites[0].due
	date(4,1)
	assert(deadline==w.sites[0].due and w.sites[0].crop==0)
	roundtrip()
	p=g.production
	assert(g.seasons.season==2 and w.sites[0].harvest_size==6)
	g.clock=deadline
	advance(6)
	assert(p.goods[0]==7 and w.sites[0].crop==-1)
	p.orders[1]=1
	advance(7)
	assert(w.sites[0].harvest_size==5)
	# Ripe autumn crops are safe through frost, new orders wait.
	p.orders[0]=1
	p.orders[1]=1
	date(6)
	advance(10)
	assert(p.goods[1]==5 and p.orders.slice(0,2)==[1,1] and p.active().is_empty())
	assert(p.hours(p.FARM,1,1)==0 and p.hours(p.FARM,2,1)==7)
	var farm=w.sites[0]
	farm.done=false
	w.complete(farm)
	advance(8)
	assert(farm.crop==1 and farm.harvest_size==3 and p.orders[0]==1)
	date(7)
	advance(10)
	assert(p.goods[1]==8 and p.orders[0]==1)
	date(8)
	advance(8)
	assert(farm.crop==0 and farm.harvest_size==4 and p.orders[0]==0)
	var data=g.saves.capture(g)
	data.sites[0].harvest_size=5
	assert(not g.saves.valid_camp(data))
	data.market.goods[10]=-1
	assert(not g.market.valid(data.market))
	DirAccess.remove_absolute(g.saves.path(0))
	print("PASS eight-day calendar, saved seasonal harvest, winter gates, spring restart, bulk trade, reservations and daily orders")
	quit()
