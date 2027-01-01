extends "res://tests/chronicle.gd"
## Use the eve of a birthday as a boundary fixture. No simulation shortcuts
## are used in chronicle.gd's shorter adult-apprentice campaign.
func test():
	start()
	play(2,"credit")
	play(1,"adopt")
	assert(c.home.child==0 and c.deeds[0].debt==15)
	g.clock=(6*c.Home.DAYS_PER_YEAR-1)*24*g.life.HOUR
	g.step(0.125)
	assert(c.Home.age(c)==17)
	c.home.care=5
	play(6,"heir3 review retire")
	assert(not c.court.heir and c.court.generation==1)
	play(6,"morning heir3")
	assert(c.Home.age(c)==18 and c.court.heir==3)
	reload_game()
	play(6,"review retire")
	assert(g.TITLES[0]=="Elin" and c.home.child<0 and c.deeds[0].debt>0)
	assert(not c.court.heir and c.court.previous=="Edwin")
	reload_game()
	play(4,"relief")
	play(1,"visit morning visit court morning visit morning visit marry")
	assert(c.home.spouse==0)
	play(6,"heir1 review retire")
	assert(g.TITLES[0]=="Orla" and c.court.generation==3)
	assert(g.career.records[0].skills[g.career.FORAGE]>=24)
	reload_game()
	print("PASS birthdays, minimum age, ward, spouse, three generations, inherited mortgage and saves")
	quit()
