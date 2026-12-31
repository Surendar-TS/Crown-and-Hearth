extends RefCounted
## Thornwatch uses the field roster. Side zero always starts in the south.
## The gate, ram and standard share a single axis, mirrored for defence.
const LIMIT=60
const RELIEF=20
const WALL=135.0
const GAP=270.0
const START=875.0
const STOP=225.0
const SPEED=125.0
const PERIOD=2.0
const RADIUS=285.0
const HOLD=4.0
const ESCORT=430.0
const RAM_X=-120
const GATE_HP=[100,150]
const RAM_DAMAGE=[20,30]
const SAVE=["defending","meals","gate","ram","swing","held"]
var defending=false
var meals=1
var gate=100
var ram=START
var swing=0.0
var held=0.0

func defender():
	return 0 if defending else 1

func relief():
	return defender()*4+3

func captain():
	return "Harland" if defending else "Torsten"

func direction():
	return -1 if defending else 1

func standard():
	return Vector2(0,-direction()*575)

func strength():
	return GATE_HP[meals-1 if defending else 0]

func damage():
	return RAM_DAMAGE[0 if defending else meals-1]

func title():
	return "Thornwatch   ·   "+("Defence" if defending else "Assault")

func objective():
	if gate: return "Guard the gate" if defending else "Escort the ram"
	return "Hold the standard" if defending else "Take the standard"

# Both ends of the segment clipped to the wall must fit through the gap.
# Checking only the endpoints of a move would allow diagonal corner cuts.
static func clear(p,closed):
	return absf(p.y)>=WALL or (not closed and absf(p.x)<=GAP)

func visible_line(a:Vector2,b:Vector2):
	if minf(a.y,b.y)>=WALL or maxf(a.y,b.y)<=-WALL: return true
	if gate: return false
	if a.y==b.y: return clear(a,gate) and clear(b,gate)
	for z in [-WALL,WALL]:
		var t=clampf((z-a.y)/(b.y-a.y),0,1)
		if absf(lerpf(a.x,b.x,t))>GAP: return false
	return true

func route(p,dest):
	if visible_line(p,dest): return dest
	# Keep a lane for each file while threading both corners of the breach.
	var lane=clampf(dest.x,-GAP+45,GAP-45)
	if absf(p.y)<WALL: return Vector2(lane,signf(dest.y)*(WALL+50))
	var side=signf(p.y)
	if gate or absf(p.x)>GAP: return Vector2(lane,side*(WALL+45))
	return Vector2(lane,-side*(WALL+45))

func goal(id):
	var wing=id%4
	var guard=int(id>=4)==defender()
	var side=1 if id<4 else -1
	var lane=[-118,118,0,0][wing]
	if wing==2 and gate: return Vector2(0,side*(810 if guard else 420))
	if gate: return Vector2(lane,side*(300 if guard else 215))
	return standard()+Vector2(lane,0)

func escorted(a):
	var center=Vector2(RAM_X,direction()*ram)
	for i in a.nearby(center,ESCORT):
		var m=a.actors[i]
		if int(i>=a.size_side)==defender() or m.health<=0: continue
		if m.point.distance_to(center)<=ESCORT: return true
	return false

func tick(a):
	if gate:
		if not escorted(a): return
		if ram>STOP:
			ram=move_toward(ram,STOP,SPEED*a.STEP)
			return
		swing+=a.STEP
		if swing>=PERIOD:
			swing-=PERIOD
			gate=maxi(0,gate-damage())
			if not gate: a.game.tell("Gate breached   •   "+objective())
		return
	var lead=0
	for i in a.nearby(standard(),RADIUS):
		var m=a.actors[i]
		if m.health>0 and m.point.distance_to(standard())<=RADIUS:
			lead+=1 if int(i>=a.size_side)!=defender() else -1
	held=snappedf(held+a.STEP,a.STEP) if lead>0 else 0.0

func check_end(a):
	var assault=1-defender()
	if held>=HOLD: a.raid.finish(not defending)
	elif a.elapsed>=LIMIT or (not a.tally[assault] and a.lines[assault*4+3].phase!=a.WAITING):
		a.raid.finish(defending)

func summary(a):
	var state="Gate breached" if not gate else "Gate %d/%d"%[gate,strength()]
	var reinforcements="arrived" if a.lines[relief()].phase!=a.WAITING else "en route"
	return "%s   •   %d %s spent   •   %s %s"%[state,meals,"meal" if meals==1 else "meals",captain(),reinforcements]

static func valid(data):
	var a=data.battle.field
	var s=a.siege
	if data.version<23 or data.fealty.serving or a.size_side!=20 or a.elapsed>=LIMIT: return false
	if not s is Dictionary or not s.has_all(SAVE) or not s.defending is bool: return false
	if not s.meals is int or s.meals not in [1,2] or not s.gate is int: return false
	for k in ["ram","swing","held"]:
		if not s[k] is float or not is_finite(s[k]): return false
	var hp=GATE_HP[s.meals-1 if s.defending else 0]
	var hit=RAM_DAMAGE[0 if s.defending else s.meals-1]
	if s.gate<0 or s.gate>hp or (s.gate and (hp-s.gate)%hit): return false
	if s.ram<STOP or s.ram>START or s.swing<0 or s.swing>=PERIOD: return false
	if s.ram>STOP and (s.gate!=hp or s.swing): return false
	if s.held<0 or s.held>=HOLD or (s.gate and s.held): return false
	# Escort gaps may delay a strike, but cannot make it arrive earlier.
	var strikes=ceili(float(hp-s.gate)/hit)
	var minimum=(START-s.ram)/SPEED+PERIOD*strikes+s.swing+s.held
	if minimum>a.elapsed+0.001: return false
	var side=0 if s.defending else 1
	var waiting=a.lines[side*4+3].phase==0
	if a.arrival[1-side]>a.elapsed+4: return false
	if a.arrival[side]!=RELIEF or (waiting and a.elapsed>RELIEF+0.25) or (not waiting and a.elapsed<RELIEF): return false
	for m in data.units+data.military.actors+a.troops:
		if not clear(m.point,s.gate): return false
	return true
