extends RefCounted
## The four prints show the same valley at different times of year.
var h
const PALETTES=[
	["8ebcbe","557e74","87ab53","477b4b","264e3d","efb6b4"],
	["e9b568","9b8550","d4ad45","988031","3a5435","ffe199"],
	["cf9063","895d46","c47537","954628","482f2b","efae41"],
	["8faabc","557787","dce7e7","99b9ca","264357","f5f7ef"]]

func poly(points,col):
	h.draw_colored_polygon(PackedVector2Array(points),col)

func landscape(x,y,s):
	var p=PALETTES[s].map(func(c):return Color(c))
	h.draw_set_transform(Vector2(x,y))
	h.draw_rect(Rect2(0,0,261,141),p[0])
	h.draw_circle(Vector2(188,40),28,Color("fff1c4") if s!=3 else Color("edf3ff"))
	for j in 4:
		var a=12+56*j
		var b=24+(j%2)*19
		h.line(Vector2(a,b),Vector2(a+47,b),Color("ffffff55"),2)
	poly([[0,68],[44,34],[93,68],[145,27],[222,73],[261,49],[261,120],[0,120]].map(func(v):return Vector2(v[0],v[1])),p[1])
	poly([Vector2(112,53),Vector2(145,27),Vector2(181,49),Vector2(151,42),Vector2(140,48),Vector2(137,41)],p[5])
	poly([Vector2(0,101),Vector2(71,85),Vector2(175,65),Vector2(261,80),Vector2(261,141),Vector2(0,141)],p[2])
	for j in 3:
		var a=125+j*12
		poly([Vector2(a,92),Vector2(204+j*20,134),Vector2(186+j*22,134)],p[3].lerp(p[2],0.45))
	# Windmill against the ridge.
	poly([Vector2(78,91),Vector2(86,51),Vector2(100,51),Vector2(108,91)],Color("f4dbad"))
	poly([Vector2(78,54),Vector2(93,39),Vector2(107,54)],Color("81372a"))
	h.draw_rect(Rect2(90,78,7,13),p[4])
	for i in 4:
		var center=Vector2(93,60)
		var axis=Vector2.UP.rotated(i*PI/2+0.34+s*0.36)
		h.line(center,center+axis*30,p[4],2)
		h.line(center+axis*11+axis.orthogonal()*3,center+axis*29+axis.orthogonal()*3,Color("fff4cf"),5)
	h.jewel(Vector2(93,60),4,p[4])
	poly([Vector2(0,77),Vector2(72,91),Vector2(147,119),Vector2(261,98),Vector2(261,141),Vector2(0,141)],p[3])
	for pair in [[24,56],[51,35],[211,47],[235,69]]:
		var a=pair[0]
		var height=pair[1]
		h.draw_rect(Rect2(a-2,90,4,27),p[4])
		for k in 3:
			var b=103-k*height*0.22
			var width=height*(0.32-0.04*k)
			poly([Vector2(a-width,b),Vector2(a,b-height*0.57),Vector2(a+width,b)],p[4] if s!=3 or k!=2 else p[5])
	for j in 23:
		h.jewel(Vector2(7+j*11,118+(j*13)%20),1.5+j%3,p[5])
	h.draw_set_transform(Vector2.ZERO)

func draw(hud):
	h=hud
	var g=h.game
	var m=g.market
	var cal=g.seasons
	var day=m.day()
	var year=floori(float(day)/m.DEMAND.size())+1
	h.draw_rect(Rect2(0,0,1440,900),Color("030905bc"))
	h.panel(Rect2(121,74,1198,752),Color("101c19"),h.GOLD)
	h.text_at("Farmer’s almanac",162,139,596,34,h.LIGHT,h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	h.text_at("Year %d     •     %s     •     %s"%[year,cal.today(),g.life.stamp()],695,134,492,22,h.IVORY)
	h.button("close",Rect2(1229,99,50,46),"X")
	h.line(Vector2(165,161),Vector2(1275,161),h.EDGE)
	h.text_at("Each season lasts two days. Crops keep the yield and growing time set when planting finishes.",155,200,1130,22,h.FADED)
	for s in 4:
		var x=164+282*s
		var current=cal.season==s
		var tint=cal.TINT[s]
		h.panel(Rect2(x,227,265,419),Color("263a2d") if current else Color("192925"),tint if current else Color("425248"))
		landscape(x+2,229,s)
		h.text_at(cal.NAMES[s],x,409,265,24,tint,h.DISPLAY)
		h.line(Vector2(x+20,427),Vector2(x+245,427),tint.darkened(0.45))
		for row in 2:
			var y=459+row*37
			h.production_panel.icon(h,row,x+35,y-6)
			var label="%d %s"%[cal.YIELDS[s][row],g.production.ITEMS[row].to_lower()]
			var duration="%d h"%cal.HOURS[s][row]
			if s==cal.WINTER:
				label=["Wheat rests","3 veg at tier II"][row]
				duration="" if row==0 else "%d h"%cal.growth(s,row,2)
			h.text_at(label,x+58,y,137,20,h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
			h.text_at(duration,x+194,y,50,20,h.LIGHT,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
		h.line(Vector2(x+20,519),Vector2(x+245,519),Color("495947"))
		h.text_at("In demand",x,549,265,16,h.GOLD,h.DISPLAY)
		for j in 2:
			var index=cal.DAYS*s+j
			var selected=day%m.DEMAND.size()==index
			var y=583+j*35
			if selected: h.jewel(Vector2(x+13,y-6),4,h.LIGHT)
			h.text_at("Today" if selected else "Day "+str(j+1),x+25,y,69,19,h.LIGHT if selected else h.FADED,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
			h.text_at(m.label(m.demand(index)[1]),x+96,y,145,20,h.IVORY,h.TEXT,HORIZONTAL_ALIGNMENT_RIGHT)
	h.text_at("Each upgrade cuts an hour. Tier II unlocks winter vegetables. Winter wheat orders wait for spring.",151,683,1138,21,h.FADED)
	h.text_at("The travelling merchant pays 1 extra silver per unit in demand and offers a bulk contract.",151,714,1138,21,h.FADED)
	h.button("production",Rect2(393,748,307,48),"Production   [Y]",false,17)
	h.button("market/3",Rect2(740,748,307,48),"Trade goods   [M]",true,17)
