extends RefCounted
## Northgate's long-running stories share the existing clock, purse and roster.
## Only accounts are persistent. Rebuild the possible choices at click time.
const Watch=preload("res://watch.gd")
const Home=preload("res://household.gd")
const Council=preload("res://council.gd")
const SAVE=["watch","home","deeds","town","court","journal"]
const TABS=["Night watch","Household","Deeds","Stonebrook","Service","Court","Crown"]
var game
var watch=Watch.initial()
var home=Home.initial()
var deeds=[Home.deed(),Home.deed(),Home.deed(),Home.deed()]
var town=Council.hamlet()
var court=Council.initial()
var journal=[]
var tab=0
var person=0
var lot=0
var confirm=false
var note=""
var rows=[]

func lane():
	return game.village.lane

func day():
	return game.market.day()

func log_event(s):
	journal.push_front("Day %d    ·    %s"%[day()+1,s])
	if journal.size()>8: journal.pop_back()
	game.career.log_event(0,s)

func favour(n):
	town.support=clampi(town.support+n,0,10)

func new_day():
	if day()==0: return
	Watch.midnight(self)
	Home.midnight(self)
	Council.midnight(self)

func offer(op,label,detail,hours=0,cost=0,reason=""):
	if not reason and cost>game.market.silver: reason="Short of silver"
	if not reason and hours and game.life.hour()+hours>=24-0.0000001: reason="Too late today"
	rows.append({"id":op,"label":label,"detail":detail,"hours":hours,"cost":cost,"reason":reason})

func choices():
	rows=[]
	match tab:
		0: Watch.options(self)
		1: Home.family_options(self)
		2: Home.property_options(self)
		_: Council.options(self)
	return rows

func action(op,i=0):
	note=""
	var certain=confirm
	confirm=false
	match op:
		"tab":
			if i>=0 and i<TABS.size(): tab=i
			return
		"person":
			if i in [0,1]: person=i
			return
		"lot":
			if i>=0 and i<4: lot=i
			return
	if not lane().present(): note="Take the North Road to Northgate first."
	elif game.trail.escorting or game.raid.active: note="Finish the encounter first."
	elif lane().trading: note="Close the Mill Lane counter first."
	if note: return
	if op in ["wait","morning","evening"]:
		var at=9+game.clock/game.life.HOUR+1
		if op=="morning": at=lane().morning()+24
		if op=="evening": at=lane().morning()+9
		if not lane().advance_to(at): note="Interrupted on the road."
		return
	confirm=certain
	var available=choices()
	confirm=false
	for row in available:
		if row.id!=op: continue
		if row.reason:
			note=row.reason+". "+row.detail
			return
		# Keep six ten-minute steps exactly on the hour without rounding
		# away a partial minute brought in from real-time play.
		var at=9+game.clock/game.life.HOUR+row.hours
		if absf(roundf(at)-at)<0.0000001: at=roundf(at)
		if row.hours and not lane().advance_to(at):
			note="Work interrupted. No fee taken."
			return
		if game.market.silver<row.cost or not lane().present():
			note="Circumstances changed. No fee taken."
			return
		game.market.silver-=row.cost
		match tab:
			0: note=Watch.resolve(self,op)
			1,2: note=Home.resolve(self,op)
			_: note=Council.resolve(self,op)
		if note and not confirm: log_event(note)
		return

# Integer bounds and booleans are deliberately distinct in Variant saves.
static func fields(data,spec):
	if not data is Dictionary or not data.has_all(spec.keys()): return false
	for key in spec:
		var bounds=spec[key]
		if bounds is bool:
			if not data[key] is bool: return false
		elif not data[key] is int or data[key]<bounds[0] or data[key]>bounds[1]: return false
	return true

static func valid(data,today):
	if not today is int or not data is Dictionary or not data.has_all(SAVE): return false
	if not data.journal is Array or data.journal.size()>8: return false
	for line in data.journal:
		if not line is String or line.length()>200: return false
	var check=fields
	return Watch.valid(data.watch,check) and Home.valid(data,check) and Council.valid(data,today,check)
