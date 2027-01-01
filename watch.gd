extends RefCounted
## A floor plan in seven columns. The lantern lights adjacent squares on
## either side of the porter's step. Crates block movement, alcoves hide.
const PATH=[10,11,12,19,26,25,24,17]
const CRATES=[2,15,18,22,23,30,33]
const HIDES=[7,16,20,31]
const DOOR=28
const BOOK=4
const PIN=13

static func initial():
	return {"pos":-1,"beat":0,"scouted":false,"key":false,"evidence":false,
		"marked":false,"seen":false,"fine":0,"closed":false,"cases":0}

static func midnight(c):
	var w=c.watch
	if w.pos>=0: c.log_event("The watch cleared the storehouse at midnight.")
	w.pos=-1
	if not w.marked: w.seen=false
	w.beat=0
	w.scouted=false
	w.key=false
	w.closed=false
	w.evidence=false

static func near(a,b):
	return absi(a%7-b%7)+absi(floori(a/7.0)-floori(b/7.0))<=1

static func lit(pos,beat):
	return pos not in HIDES and near(pos,PATH[beat%PATH.size()])

static func options(c):
	var w=c.watch
	if w.marked:
		c.offer("restore","Return the pin","Clear the charge. A witness costs you 1 support.")
		c.offer("fence","Sell to Sid","Gain 14 silver. A witness can identify you.")
		c.offer("hear","Attend hearing","Surrender the pin. A confession costs 6 silver." if w.seen else "The owner accepts the pin without a fine.")
	elif w.fine:
		c.offer("pay","Pay the clerk","Clear the outstanding charge.",0,w.fine)
		c.offer("labour","Work it off","Repair the towpath for 6 silver of credit.",2)
	elif w.closed:
		c.offer("done","Watch ended","Another consignment arrives tomorrow.",0,0,"Come back tomorrow")
	elif w.pos<0:
		if w.evidence: c.offer("report","Inform the reeve","Expose missing sacks. Earn 10 silver and refill Odo’s stall.",1)
		if not w.scouted:
			c.offer("scout","Watch the porter","Learn his route and find the side window.",1)
		else:
			if not w.key: c.offer("lift","Lift the key","Reach the east alcove. The porter might recognise you.",0.5)
			c.offer("enter","Use the window","Slip into the west yard after 18:00.",0,0,"Wait until evening" if c.game.life.hour()<18 else "")
			if w.key: c.offer("side","Use the key","Unlock the east door after 18:00.",0,0,"Wait until evening" if c.game.life.hour()<18 else "")
	else:
		if w.pos==PIN: c.offer("take","Take the pin","Leave at once. Sell here or carry it to Kit in Alderwick.")
		if w.pos==BOOK and not w.evidence: c.offer("copy","Copy the ledger","Take proof to the reeve. Keep the pin where it is.")
		c.offer("hide","Stay still","Wait one beat. Lit squares leave a witness.",1.0/6)
		c.offer("leave","Slip outside","Keep your notes. The watch changes at midnight.")
		for i in 35:
			if i!=w.pos and near(i,w.pos) and i not in CRATES:
				c.offer("step"+str(i),"","",1.0/6)

static func sell(c,price):
	var w=c.watch
	if not w.marked: return ""
	c.game.market.silver+=price
	w.marked=false
	w.closed=true
	w.fine=18 if w.seen else 0
	w.seen=false
	c.favour(-2 if w.fine else -1)
	return "Sold the pin for %d silver. "%price+("Witness named you. Fine due: 18." if w.fine else "No witnesses.")

static func resolve(c,op):
	var w=c.watch
	match op:
		"scout":
			w.scouted=true
			return "The porter turns at the east wall. Enter from 18:00."
		"lift":
			w.key=true
			if c.lane().now()%2: w.seen=true
			return "The porter saw your face." if w.seen else "You pocketed the key unseen."
		"enter","side":
			w.pos=20 if op=="side" else DOOR
		"copy":
			w.evidence=true
			return "Keep the pin in place. Slip outside and report before midnight."
		"leave": w.pos=-1
		"report":
			w.evidence=false
			w.closed=true
			w.seen=false
			w.cases+=1
			c.game.market.silver+=10
			c.lane().grain=mini(8,c.lane().grain+2)
			c.favour(1)
			return "The reeve released the hoard. Earned 10 silver."
		"take":
			w.pos=-1
			w.marked=true
			w.evidence=false
			return "A marked silver pin. Kit pays 22 at the weaver’s house."
		"restore","hear":
			w.marked=false
			w.closed=true
			w.fine=6 if op=="hear" and w.seen else 0
			if w.seen and op=="restore": c.favour(-1)
			w.seen=false
			return "The clerk set a fine of 6." if w.fine else "The owner has her pin back. Case closed."
		"fence": return sell(c,14)
		"pay","labour":
			w.fine=0 if op=="pay" else w.fine-6
			return "The charge is settled." if not w.fine else "%d silver still due."%w.fine
		_:
			if op!="hide": w.pos=int(op.substr(4))
			w.beat=(w.beat+1)%PATH.size()
			if lit(w.pos,w.beat) and not w.seen:
				w.seen=true
				return "Lantern light! The porter can identify you."
	return ""

static func valid(w,check):
	if not check.call(w,{"pos":[-1,34],"beat":[0,7],"scouted":true,"key":true,"evidence":true,
		"marked":true,"seen":true,"fine":[0,18],"closed":true,"cases":[0,99999999]}): return false
	if w.pos in CRATES or w.fine%6 or (w.key and not w.scouted): return false
	if w.pos>=0 and (not w.scouted or w.marked or w.fine or w.closed): return false
	return not (w.marked and (w.fine or w.closed or w.evidence))
