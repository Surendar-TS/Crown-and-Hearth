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
# Clearance for the wheels, moving striker and a fighter's shoulders.
const HALF_WIDTH=120.0
const HALF_LENGTH=205.0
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

func ram_center():
	return Vector2(RAM_X,direction()*ram)

func inside_ram(p):
	var d=p-ram_center()
	return gate and absf(d.x)<HALF_WIDTH and absf(d.y)<HALF_LENGTH

# The moving ram parts the escort gradually over the last metre of approach.
# Also recover fighters inside the frame in pre-1.8.1 saves on the next tick.
func clear_path(a):
	for m in a.actors:
		if m.health<=0: continue
		var ahead=ram-direction()*m.point.y
		if ahead<=-HALF_LENGTH or ahead>=HALF_LENGTH+100: continue
		var width=HALF_WIDTH*clampf((HALF_LENGTH+100-ahead)/100,0,1)
		if absf(m.point.x-RAM_X)<width:
			m.point.x=RAM_X+(-width if m.point.x<RAM_X else width)

# Route via the corners of the moving frame. Points sharing an outside
# edge can travel directly. Use the rear for a crossing at the closed gate.
func around_ram(p,dest):
	var center=ram_center()
	var a=p-center
	var b=dest-center
	if inside_ram(dest):
		b.x=-HALF_WIDTH if a.x<0 else HALF_WIDTH
		dest=center+b
	var ax=signf(a.x) if absf(a.x)>=HALF_WIDTH else 0.0
	var az=signf(a.y) if absf(a.y)>=HALF_LENGTH else 0.0
	var bx=signf(b.x) if absf(b.x)>=HALF_WIDTH else 0.0
	var bz=signf(b.y) if absf(b.y)>=HALF_LENGTH else 0.0
	if ax*bx>0 or az*bz>0: return dest
	if ax and bz: return center+Vector2(ax*(HALF_WIDTH+12),bz*(HALF_LENGTH+12))
	if az and bx: return center+Vector2(bx*(HALF_WIDTH+12),az*(HALF_LENGTH+12))
	if ax:
		var end=direction()
		if ram>WALL+HALF_LENGTH+12 and (a.y+b.y)*end<0: end=-end
		return center+Vector2(ax*(HALF_WIDTH+12),end*(HALF_LENGTH+12))
	var edge=-1 if a.x+b.x<0 else 1
	return center+Vector2(edge*(HALF_WIDTH+12),az*(HALF_LENGTH+12))

func route(p,dest):
	if gate and p.y*direction()>0 and dest.y*direction()>0:
		return around_ram(p,dest)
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
	if gate:
		if wing==2: return Vector2(0,side*940)
		if wing==3: return Vector2(450,side*490)
		# Leave the centre for the ram. The front rank has up to four files.
		if guard: return Vector2([-185,185][wing],side*300)
		return Vector2([-395,155][wing],side*230)
	return standard()+Vector2(lane,0)

func escorted(a):
	var center=ram_center()
	for i in a.nearby(center,ESCORT):
		var m=a.actors[i]
		if int(i>=a.size_side)==defender() or m.health<=0: continue
		if m.point.distance_to(center)<=ESCORT: return true
	return false

func tick(a):
	if gate:
		var escort=escorted(a)
		var moving=ram>STOP
		if moving and escort: ram=move_toward(ram,STOP,SPEED*a.STEP)
		clear_path(a)
		if moving or not escort: return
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
