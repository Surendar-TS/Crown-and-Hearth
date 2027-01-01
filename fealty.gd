extends RefCounted
## Harland's summons alternate. Only resolving or refusing one moves the
## campaign on. A pending muster can coexist with unrelated encounters.
const MUSTERS={20:4,50:12,100:28,250:72}
const MEALS={20:1,50:2,100:4,250:10}
const SAVE=["sworn","muster","serving","answered","victories","refused","favour","report"]
var sworn=false
var muster=0
var serving=false
var answered=0
var victories=0
var refused=0
var favour=0
var report=""

func defending():
	return (answered+refused)%2==1

func summons():
	return "Defence" if defending() else "Attack"

func entrusted(line):
	return line==0 or (line==2 and defending())

func orders():
	if defending(): return "Hold the west with your levy and my archers. I will guard the east."
	return "Advance on the west with your levy. My east wing will turn their flank."

func action(g,op):
	var a=g.field
	if not a.summons_open or g.work.panel!="field" or not g.service.available(): return
	if not sworn:
		if op=="swear":
			sworn=true
			g.career.log_event(0,"Swore service to Lord Harland")
		return
	match op:
		"release":
			sworn=false
			muster=0
			g.career.log_event(0,"Released from Harland’s service")
		"refuse":
			var before=favour
			favour=maxi(0,favour-1)
			g.career.log_event(0,summons()+" refused   •   Favour %d → %d"%[before,favour])
			muster=0
			refused+=1
		"muster":
			if MUSTERS.has(a.size_side): muster=a.size_side
		"disband": muster=0
		"answer":
			if not muster or muster!=a.size_side or g.life.meals<MEALS[muster]: return
			g.life.meals-=MEALS[muster]
			serving=true
			a.delegated=false
			g.raid.begin(false,true)

func supply():
	report=summons()+" answered with aid. The levy is free to go home."
	muster=0
	answered+=1

func settle(g,won,reason):
	var a=g.field
	var levy=a.lines[0]
	var safe=0
	for i in range(levy.start,levy.start+levy.count):
		if a.actors[i].health>0: safe+=1
	var before=favour
	if won:
		victories+=1
		favour=mini(5,favour+1)
	elif reason=="withdraw":
		favour=maxi(0,favour-1)
	report="%s   •   Levy safe %d/%d   •   Favour %d → %d"%[summons(),safe,levy.count,before,favour]
	g.career.log_event(0,report)
	answered+=1
	serving=false
	muster=0

static func valid(data):
	var f=data.get("fealty")
	if not f is Dictionary or not f.has_all(SAVE): return false
	if not f.sworn is bool or not f.serving is bool or not f.report is String: return false
	for key in ["muster","answered","victories","refused","favour"]:
		if not f[key] is int or f[key]<0: return false
	if f.victories>f.answered or f.favour>mini(5,f.victories): return false
	if f.muster and (not f.sworn or not MUSTERS.has(f.muster)): return false
	if not f.serving: return true
	var field=data.battle.get("field")
	return f.muster!=0 and field is Dictionary and field.get("size_side")==f.muster and field.get("delegated")==false
