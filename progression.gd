extends RefCounted
## Career data lives beside the roster, never on a replaceable character rig.
## The first four IDs and the three hire IDs are stable across saved games.
const Stories=preload("res://stories.gd")
const NAMES=["Edwin","Elsbeth","Aldric","Hugo","Rowan","Ansel","Sigrid"]
const SKILLS=["Melee","Archery","First aid","Forestry","Mining","Building","Foraging","Cooking","Smithing"]
const ATTRS=["Strength","Finesse","Resolve"]
const MELEE=0
const BOW=1
const AID=2
const WOOD=3
const STONE=4
const BUILD=5
const FORAGE=6
const COOK=7
const SMITH=8
const THRESHOLDS=[0,20,40,80,130,200]
const MAX_LEVEL=10
const STEP=40
const LOG_SIZE=12
const BASE=[[3,2,4],[2,4,3],[4,2,3],[2,4,3],[2,4,3],[4,2,3],[3,2,4]]
const ORIGIN=["Millwright’s son","Hedgerow healer","Garrison veteran","Keeper’s apprentice","Woodland scout","Quarry foreman","Northgate guard"]
const TRAITS=["Resourceful","Eagle-eyed","Steadfast","Patient","Sure-footed","Industrious","Protector"]
const KNACK=[BUILD,FORAGE,MELEE,BOW,WOOD,STONE,AID]
const LIVES=[
	["You rebuilt the mill sluice after the thaw took the old one.","You still mark every beam with your father’s carpenter’s cross."],
	["Elsbeth learned the woodland paths gathering herbs for her aunt.","She knows where the first berries ripen after a late frost."],
	["Aldric held a river crossing for three winters on a soldier’s pay.","He left the garrison with a dented shield and a dislike of tolls."],
	["Hugo kept watch over the estate orchards as a boy.","A keeper taught him to wait for the wind to fall before loosing."],
	["Rowan cut winter trails for the foresters of Wick.","She joined the company to see what lies beyond the high pines."],
	["Ansel set the wedges for Northgate’s first stone watchtower.","He can hear a fault in granite before the second blow."],
	["Sigrid spent two winters carrying the wounded through the gate.","She took the southern road to look for the patrol that saved her."]]
const FOCUS=["+3 melee damage","+3 arrow damage","+15 health on revival","+20% chopping speed","+20% mining speed","+20% building speed","+20% foraging speed","+1 meal per batch","Save 1 extra timber, minimum 1"]
const PRACTICE=["Land a melee hit","Hit a target with an arrow","Revive a fallen ally","Chop timber","Mine stone","Contribute to building","Gather berries","Finish a batch of porridge","Craft gear in the armoury"]
var game
var records=[]
var who=0
var page=0
var pending=-1
var answer=-1
var note=""
var notice=""
var notice_until=0.0

func setup(g):
	game=g
	for i in g.founders: join_member(i)

static func new_record(id):
	return {"id":id,"story":Stories.LOCKED,"skills":[0,0,0,0,0,0,0,0,0],"spent":[0,0,0],"focus":[-1,-1],
		"morale":65,"loyalty":55,"paid":-1,"work":0.0,"wins":0,"downs":0,"log":[]}

func join_member(id):
	records.append(new_record(id))
	log_event(records.size()-1,"Joined the company" if id>=4 else "Founded the company at Briarwood")

func log_event(i,message):
	var logbook=records[i].log
	logbook.push_front([game.life.stamp(),message])
	if logbook.size()>LOG_SIZE: logbook.pop_back()

static func total(p):
	var n=0
	for amount in p.skills: n+=amount
	return n

static func level(p):
	return mini(MAX_LEVEL,1+floori(total(p)/float(STEP)))

static func points(p):
	return level(p)-1-p.spent[0]-p.spent[1]-p.spent[2]

static func rank_of(p,s):
	for j in range(THRESHOLDS.size()-1,0,-1):
		if p.skills[s]>=THRESHOLDS[j]: return j
	return 0

static func stat(p,a):
	return BASE[p.id][a]+p.spent[a]

func update_spirit(i,mood,bond):
	var p=records[i]
	p.morale=clampi(p.morale+mood,0,100)
	p.loyalty=clampi(p.loyalty+bond,0,100)

func hourly():
	for i in records.size():
		var p=records[i]
		var m=game.members[i]
		var need=int(m.satiety<25)+int(m.energy<25)+int(m.health<50)
		var resting=m.current!=null and m.current.kind==6
		var delta=5 if resting else (1 if not need else -maxi(1,5*need-stat(p,2)))
		update_spirit(i,delta,0)
		if p.morale>=80: update_spirit(i,0,1)
		elif p.morale<35: update_spirit(i,0,-2)

		if p.story==Stories.LOCKED and not game.raid.active and Stories.eligible(self,p):
			p.story=Stories.READY
			notice=game.TITLES[i]+" has a story to tell    •    Records   [P]"
			notice_until=game.clock+4.0

func learn(i,s,base):
	var p=records[i]
	var old_level=level(p)
	var old_rank=rank_of(p,s)
	var aptitude=[0,1,2,0,0,0,1,1,1][s]
	var gain=base+int(stat(p,aptitude)>=4)+(2 if KNACK[p.id]==s else 0)
	if p.loyalty>=70: gain+=1
	elif p.loyalty<30: gain-=1
	p.skills[s]=mini(THRESHOLDS.back(),p.skills[s]+gain)
	var rank=rank_of(p,s)
	var message=""
	if old_rank<rank:
		message="%s reached rank %d"%[SKILLS[s],rank]
		log_event(i,message)
		update_spirit(i,3,1)
	if level(p)>old_level:
		message="Reached level %d"%level(p)
		log_event(i,message)
	if message:
		notice=game.TITLES[i]+"    •    "+message+"    [P]"
		notice_until=game.clock+4.0

func contribution(i,seconds):
	# Credit only the actual change to site progress. Keep fractional work
	# across orders and loads, including unfinished multi-builder jobs.
	var p=records[i]
	p.work+=seconds
	while p.work>=0.999999:
		p.work=maxf(0,p.work-1.0)
		learn(i,BUILD,5)

func work_rate(i,s):
	var p=records[i]
	var aptitude=stat(p,0 if s in [WOOD,STONE,BUILD] else 1)
	var spirit=0.1 if p.morale>=80 else (-0.15 if p.morale<35 else 0.0)
	var specialist=0.2 if p.focus[1]==s and s!=COOK else 0.0
	var story=0.15 if s>=WOOD and s<=COOK and Stories.perk(p)==Stories.WORK[s-WOOD] else 0.0
	return 1.0+0.02*aptitude+0.06*rank_of(p,s)+spirit+specialist+story

func recipe(i,base):
	var p=records[i]
	var rank=rank_of(p,SMITH)
	var wood=base[0]
	var stone=base[1]
	if (rank>=1 and wood>=3) or (rank>=5 and wood>=2): wood-=1
	if rank>=3 and stone>=2: stone-=1
	if p.focus[1]==SMITH: wood=maxi(1,wood-1)
	return [wood,stone]

func damage_bonus(i,ranged):
	var p=records[i]
	var s=BOW if ranged else MELEE
	var story=2 if Stories.perk(p)==("bow" if ranged else "melee") else 0
	return p.spent[1 if ranged else 0]+(3 if p.focus[0]==s else 0)+story

func recovery(i,ranged):
	var p=records[i]
	return 1.0-0.02*rank_of(p,BOW if ranged else MELEE)

func aid_time(i):
	var p=records[i]
	return 3.0-0.2*rank_of(p,AID)-0.1*p.spent[2]-(0.4 if Stories.perk(p)=="aid" else 0.0)

func aid_health(i):
	var p=records[i]
	return (50 if p.focus[0]==AID else 35)+(10 if Stories.perk(p)=="heal" else 0)

func hit(i,j,ranged):
	if j<game.raid.first_foe: return
	if i>=records.size(): game.military.hit(i)
	elif i>=0:
		learn(i,BOW if ranged else MELEE,9 if ranged else 6)

func rescue(i,j):
	learn(i,AID,18)
	update_spirit(i,6,2)
	log_event(i,"Brought "+game.raid.title(j)+" back to their feet")
	if j<records.size():
		update_spirit(j,8,4)
		log_event(j,"Was rescued by "+game.TITLES[i])

func aftermath(won):
	var field=game.trail.battle
	var place=game.trail.TITLES[field] if field>=0 else "Briarwood Pass"
	if game.field.active: place="Thornwatch Gate" if game.field.siege else "Briar Meadow"
	for i in records.size():
		if game.raid.duel and i!=0: continue
		var down=game.members[i].health<=0
		if won: records[i].wins+=1
		update_spirit(i,(8 if won else -12)-(8 if down else 0),2 if won else -3)
		log_event(i,("Victory at " if won else "Retreated from ")+place+("   •   Fell wounded" if down else ""))

func show_member(i):
	who=i
	game.hud.book.offset=0
	answer=-1
	pending=-1
	note=""
	game.hud.show_outfit(i)

func action(op,id):
	if game.work.panel!="records" or game.raid.active: return
	var p=records[who]
	note=""
	if op!="train": pending=-1
	if op!="answer": answer=-1
	match op:
		"member": show_member(id)
		"page": page=id
		"answer":
			if page!=Stories.PAGE or p.story!=Stories.READY or id not in [0,1]: return
			if answer!=id:
				answer=id
				note="Confirm this choice to make it permanent, or choose the other reply."
				return
			answer=-1
			p.story=id
			var tale=Stories.TALES[p.id]
			log_event(who,tale.title+"   •   "+tale.choices[id][0])
			notice=""
		"log": game.hud.book.offset=1-game.hud.book.offset
		"study":
			if rank_of(p,id)<2:
				note="Reach rank 2 by practice to specialise in "+SKILLS[id]+"."
				return
			var slot=0 if id<3 else 1
			if p.focus[slot]==id: return
			p.focus[slot]=id
			note=SKILLS[id]+"    •    "+FOCUS[id]
			log_event(who,"Specialised in "+SKILLS[id])
		"train":
			if points(p)<1 or p.spent[id]>=4: return
			if pending!=id:
				pending=id
				note="Confirm to spend one permanent point on "+ATTRS[id]+"."
				return
			pending=-1
			p.spent[id]+=1
			note=ATTRS[id]+" increased to "+str(stat(p,id))+"."
			log_event(who,note)
		"bonus":
			if p.paid==game.market.day(): return
			if game.market.silver<5:
				note="You need 5 silver for a bonus."
				return
			if p.morale==100 and p.loyalty==100:
				note="Already at full morale and loyalty."
				return
			game.market.silver-=5
			p.paid=game.market.day()
			update_spirit(who,12,6)
			note="Bonus paid    •    Up to 12 morale and 6 loyalty gained."
			log_event(who,"Received a company bonus of 5 silver")

static func valid(data,hires,version=12,founders=4):
	if not data is Array or data.size()!=founders+hires.size(): return false
	for i in data.size():
		var p=data[i]
		if not p is Dictionary or not p.has_all(["id","skills","spent","focus","morale","loyalty","paid","work","wins","downs","log"]): return false
		if version>=12:
			if not p.get("story") is int or p.story<Stories.LOCKED or p.story>1: return false
		if p.id!=(i if i<founders else 4+hires[i-founders]): return false
		if not p.skills is Array or p.skills.size()!=SKILLS.size(): return false
		if not p.spent is Array or p.spent.size()!=3 or not p.focus is Array or p.focus.size()!=2: return false
		for n in p.skills:
			if not n is int or n<0 or n>THRESHOLDS.back(): return false
		for n in p.spent:
			if not n is int or n<0 or n>4: return false
		if points(p)<0: return false
		for slot in 2:
			var s=p.focus[slot]
			if not s is int: return false
			if s==-1: continue
			if s<0 or s>=SKILLS.size() or (s<3)!=(slot==0) or rank_of(p,s)<2: return false
		for n in [p.morale,p.loyalty]:
			if not n is int or n<0 or n>100: return false
		if not p.work is float or not is_finite(p.work) or p.work<0 or p.work>=1: return false
		if not p.paid is int or not p.wins is int or not p.downs is int: return false
		if p.paid< -1 or p.wins<0 or p.downs<0: return false
		if not p.log is Array or p.log.size()>LOG_SIZE: return false
		for row in p.log:
			if not row is Array or row.size()!=2 or not row[0] is String or not row[1] is String: return false
	return true
