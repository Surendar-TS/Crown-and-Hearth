extends RefCounted
## Owned counts include equipped pieces. The rack holds only unassigned items.
const NAMES=["Arming sword","War axe","Short blade","Hunting bow","Buckler","Gambeson","Mail shirt"]
const STATS=["20 damage   •   1.55 s","24 damage   •   1.85 s","16 damage   •   1.18 s","27 damage   •   8 arrows","Brace blocks 50%","15% protection","30% protection"]
const COST=[[3,2],[2,2],[1,1],[3,0],[2,1],[2,0],[3,4]]
const DAMAGE=[20,24,16,27]
const PERIOD=[1.55,1.85,1.18,2.05]
const REACH=[113,107,96,750]
const BOW=3
const SHIELD=4
const QUIVER=8
const KNIFE_RANGE=145
const LEGACY=[0,2,0,1]
var rack=[0,0,0,1,0,1,0]
var kits=[]
var spoils=[]
var who=0
var note=""
var game

func setup(g,legacy=false):
	game=g
	kits.clear()
	for i in g.founders:
		var primary=LEGACY[i]
		var k={"weapon":primary,"armour":-1,"shield":true,"bag":[0,0,0,0,1,0,0]}
		k.bag[primary]=1
		if not legacy and i==3:
			k.weapon=BOW
			k.bag[BOW]=1
			k.shield=false
		if not legacy and i==2:
			k.armour=6
			k.bag[6]=1
		kits.append(k)
		refresh(i)

func refresh(i):
	var m=game.members[i]
	var k=kits[i]
	m.outfit(k.weapon,k.armour,k.shield)
	m.refresh_gear()
	m.animate(0)

func equipped(k,id):
	return k.weapon==id or k.armour==id or (id==SHIELD and k.shield)

func damage(id):
	var pattern=1 if id==BOW else 0
	return DAMAGE[id]+(4 if game.village.upgrades[pattern] else 0)

func kit(i):
	if i>=game.raid.first_guest: return game.service.KITS[i-game.raid.first_guest]
	return kits[i] if i<kits.size() else game.military.soldier(i)

func personal_damage(i,id):
	if i>=game.raid.first_guest: return DAMAGE[id]
	if i>=kits.size(): return damage(id)+game.military.bonus(i)
	return damage(id)+game.career.damage_bonus(i,id==BOW)

func cost_for(id):
	return game.career.recipe(who,COST[id])

func quiver(i):
	if i>=kits.size(): return QUIVER
	return QUIVER+(2 if game.career.Stories.perk(game.career.records[i])=="quiver" else 0)

func reduction(i):
	var armour=kit(i).armour
	var protection={-1:0, 5:15, 6:30}[armour]
	if i<game.raid.first_guest and game.village.upgrades[2] and armour>=5: protection+=8
	if i<kits.size() and game.career.Stories.perk(game.career.records[i])=="guard": protection+=5
	return protection

func order(op,id):
	if game.raid.active or id<0 or id>=NAMES.size(): return false
	var k=kits[who]
	var w=game.work
	note=""
	match op:
		"craft":
			var cost=cost_for(id)
			if w.stock[0]<cost[0] or w.stock[1]<cost[1]:
				note="Deliver more supplies to the stockpile."
				return false
			for j in 2:
				w.stock[j]-=cost[j]
				w.spent[j]+=cost[j]
			w.rack.set_stock(w.stock)
			rack[id]+=1
			game.career.learn(who,game.career.SMITH,15)
			note=game.TITLES[who]+" crafted "+NAMES[id].to_lower()+" for the rack."
		"wear":
			if id==SHIELD and k.weapon==BOW:
				note="Switch to a melee weapon to use a buckler."
				return false
			if equipped(k,id): return false
			if not k.bag[id]:
				if not rack[id]:
					note="Craft this item or return one to the rack."
					return false
				k.bag[id]+=1
				rack[id]-=1
			if id<SHIELD:
				k.weapon=id
				k.shield=id!=BOW and k.bag[SHIELD]>0
			elif id==SHIELD: k.shield=true
			else: k.armour=id
			note=game.TITLES[who]+" equipped the "+NAMES[id].to_lower()+"."
		"store":
			if k.bag[id]<=0: return false
			if k.bag[id]==1 and equipped(k,id):
				if id<SHIELD:
					note="Equip another weapon first."
					return false
				if id==SHIELD: k.shield=false
				else: k.armour=-1
			k.bag[id]-=1
			rack[id]+=1
			note=NAMES[id]+" returned to the rack."
		_: return false
	if op!="craft": refresh(who)
	return true

func reward(id):
	spoils.append(id)
	rack[id]+=1

func capture():
	return {"kits":kits,"rack":rack,"spoils":spoils}

func restore(data):
	kits=data.kits.duplicate(true)
	rack=data.rack.duplicate()
	spoils=data.spoils.duplicate()
	for i in kits.size(): refresh(i)
