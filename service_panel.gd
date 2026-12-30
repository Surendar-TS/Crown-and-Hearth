extends RefCounted
## Harland's blue pennant identifies his household and the ordered position.
const BLUE=Color("99d1f6")
const CLOTH=Color("284971")

func shield(h,p):
	var outline=PackedVector2Array([p+Vector2(-30,-32),p+Vector2(30,-32),p+Vector2(28,8),p+Vector2(18,25),p+Vector2(0,37),p+Vector2(-18,25),p+Vector2(-28,8),p+Vector2(-30,-32)])
	h.draw_colored_polygon(outline,CLOTH)
	h.draw_polyline(outline,h.GOLD,2.0,true)
	h.line(p+Vector2(-26,-6),p+Vector2(26,-6),h.GOLD,6)
	h.line(p+Vector2(0,-31),p+Vector2(0,33),h.GOLD,6)
	h.jewel(p+Vector2(0,-6),12,h.LIGHT)
	h.jewel(p+Vector2(0,-6),7,CLOTH)

func draw(h):
	var g=h.game
	var s=g.service
	h.draw_rect(Rect2(0,0,1440,900),Color("060c0aba"))
	h.panel(Rect2(191,104,1058,692),Color("101915"),h.GOLD)
	h.draw_rect(Rect2(200,113,1040,674),h.EDGE,false,1)
	shield(h,Vector2(273,184))
	h.text_at("Mercenary service",338,180,726,36,h.LIGHT,h.DISPLAY)
	h.text_at("Lord Harland    •    Briarwood Pass",337,217,730,25,h.IVORY)
	h.button("close",Rect2(1163,137,48,44),"×",false,22)
	h.line(Vector2(233,243),Vector2(1207,243))
	h.text_at("Trust   %d / %d"%[s.trust,s.MAX_TRUST],245,282,165,20,h.GOLD,h.DISPLAY)
	for i in s.MAX_TRUST: h.jewel(Vector2(424+i*28,275),9,h.LIGHT if i<s.trust else h.EDGE)
	h.text_at("%d commissions fulfilled"%s.fulfilled,568,283,328,23,h.IVORY)
	h.coin(Vector2(956,274))
	h.text_at("%d silver earned"%s.earnings,976,283,207,23,h.IVORY)
	h.text_at("Stand inside the marked circle for 2.5 seconds without leaving, then defeat the warband.",222,341,996,24,h.LIGHT)
	h.text_at("Your companions may join either contract. Harland keeps the spoils.",222,375,996,22,h.FADED)
	for role in [s.SOLDIER,s.CAPTAIN]:
		var x=233+(role-1)*495
		var captain=role==s.CAPTAIN
		var enabled=not captain or s.can_captain()
		h.panel(Rect2(x,408,479,240),Color("162326") if captain else Color("1e261f"))
		h.text_at(s.ROLES[role],x,451,479,26,h.LIGHT,h.DISPLAY)
		h.text_at("Hold the %s standard"%s.flank(role),x,486,479,23,h.IVORY)
		var detail="Your hired soldiers stay in camp."
		if captain:
			detail="%d paid soldiers ready"%g.military.ready(g.market.day()).size()
			if s.trust>=s.COMMAND_TRUST: detail+="   •   Reed Guard assigned"
		h.text_at(detail,x,523,479,21,h.FADED)
		if enabled:
			h.button("sign_service/"+str(role),Rect2(x+41,556,397,58),"Serve as %s   ·   %d silver"%[s.ROLES[role],s.PAY[role]],true,17)
		else:
			h.button("military",Rect2(x+41,555,397,46),"Muster soldiers   [F2]",false,16)
			h.text_at("Requires a paid unit or 2 trust   •   20 silver",x,627,479,19,h.GOLD)
	h.text_at("At 2 trust, captains command Harland’s two Reed Guards even without a company.",215,695,1010,22,BLUE)
	h.text_at("Fulfil the order and win for pay and +1 trust. Miss it, lose or retreat for no pay and −1 trust.",215,741,1010,21,h.FADED)

func standard(h):
	var g=h.game
	var s=g.service
	if s.held>=s.HOLD_TIME: return
	var p=g.project(s.post,5)
	var tip=g.project(s.post,112)
	h.circle_world(s.post,s.RADIUS,h.LIGHT if s.held>0 else BLUE,3)
	h.line(p,tip,h.INK,5)
	h.line(p,tip,h.GOLD,2)
	var flag=PackedVector2Array([tip,tip+Vector2(42,12),tip+Vector2(0,25),tip])
	h.draw_colored_polygon(flag,CLOTH)
	h.draw_polyline(flag,BLUE,1.5,true)
	h.jewel(tip+Vector2(11,12),5,h.LIGHT)
	h.jewel(tip,4,h.GOLD)

func objective(h):
	var s=h.game.service
	var done=s.held>=s.HOLD_TIME
	h.text_at("Lord Harland",79,64,228,23,h.LIGHT,h.DISPLAY,HORIZONTAL_ALIGNMENT_LEFT)
	h.text_at("Serving as "+s.ROLES[s.role],43,96,263,21,BLUE,h.TEXT,HORIZONTAL_ALIGNMENT_LEFT)
	var label="Break the warband" if done else "Hold "+s.flank(s.role)+" standard"
	h.text_at(label,344,54,224,19,h.LIGHT)
	h.text_at("Position held" if done else "%.1f / %.1f seconds"%[s.held,s.HOLD_TIME],344,81,224,20,BLUE)
	h.meter(363,91,186,100*s.held/s.HOLD_TIME,BLUE)
	var up=int(s.actors[1].health>0)+int(s.actors[2].health>0)
	var command=s.entrusted()
	h.panel(Rect2(1229,226,184,232 if command else 106),h.INK,BLUE)
	h.text_at("Reed Guard",1231,257,180,18,BLUE,h.DISPLAY)
	h.text_at("%d / 2 standing"%up,1231,284,180,20,h.IVORY)
	h.text_at("Your command" if command else "Under Harland",1231,313,180,19,h.GOLD)
	if command:
		for n in 3:
			h.button("detachment/"+str(n),Rect2(1241,326+n*42,160,36),h.game.military.ORDERS[n],s.order==n,14)
