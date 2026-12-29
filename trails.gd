extends RefCounted
## Grid coordinates are centred on the world origin. Walkable cells already
## include a shoulder's clearance around collision volumes.
const CELL=25
const EDGE=76
const LIMIT=EDGE*CELL
const NORTH=-7700
var grid=AStarGrid2D.new()
var solids=[]
var blocked={}
var extent=Rect2i(-EDGE,NORTH/CELL,2*EDGE+1,EDGE-NORTH/CELL+1)

func _init():
	grid.region=extent
	grid.cell_size=Vector2.ONE*CELL
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.update()

func obstacle(x,z,w,d):
	var r=Rect2(x-0.5*w,z-0.5*d,w,d)
	solids.append(r)
	mark_cells(r,1)

func remove_obstacle(r):
	if r not in solids: return
	solids.erase(r)
	mark_cells(r,-1)

# Clearance margins can overlap, even for disjoint building footprints.
func mark_cells(r,delta):
	var low=cell(r.position-Vector2.ONE*33)
	var high=cell(r.end+Vector2.ONE*33)
	for i in range(low.x,high.x+1):
		for j in range(low.y,high.y+1):
			var c=Vector2i(i,j)
			var n=blocked.get(c,0)+delta
			grid.set_point_solid(c,n>0)
			if n>0: blocked[c]=n
			else: blocked.erase(c)

func cell(pt:Vector2)->Vector2i:
	return Vector2i((bound(pt)/CELL).round())

func bound(p:Vector2)->Vector2:
	return p.clamp(Vector2(-LIMIT,NORTH),Vector2(LIMIT,LIMIT))

func clear_at(p:Vector2)->bool:
	return bound(p)==p and not blocked.has(cell(p))

func free_slot(pos:Vector2,reserved:Array)->Vector2:
	var origin=cell(pos)
	for r in range(2*EDGE+1):
		var best=Vector2.INF
		var score=INF
		for x in range(-r,r+1):
			for y in range(-r,r+1):
				if maxi(absi(x),absi(y))!=r: continue
				var id=origin+Vector2i(x,y)
				if not extent.has_point(id) or blocked.has(id): continue
				var at=Vector2(id)*CELL
				var cost=at.distance_squared_to(pos)
				if cost>=score: continue
				var fits=true
				for other in reserved:
					if at.distance_squared_to(other)<88*88:
						fits=false
						break
				if fits:
					best=at
					score=cost
		if best!=Vector2.INF: return best
	return Vector2.INF

# Traverse every grid boundary touched, including both sides of exact
# corner crossings. Sampling every few cm can miss a thin slice of a cell.
func visible_line(a:Vector2,b:Vector2)->bool:
	var c=cell(a)
	var end=cell(b)
	var delta=b-a
	var step=Vector2i(delta.sign())
	var edge=(Vector2(c)+Vector2(step)*0.5)*CELL
	var tx=(edge.x-a.x)/delta.x if c.x!=end.x else INF
	var ty=(edge.y-a.y)/delta.y if c.y!=end.y else INF
	var dx=absf(CELL/delta.x) if delta.x!=0 else INF
	var dy=absf(CELL/delta.y) if delta.y!=0 else INF
	while c!=end:
		if absf(tx-ty)<0.00001:
			if blocked.has(c+Vector2i(step.x,0)) or blocked.has(c+Vector2i(0,step.y)): return false
		if tx<=ty:
			c.x+=step.x
			tx=tx+dx if c.x!=end.x else INF
		else:
			c.y+=step.y
			ty=ty+dy if c.y!=end.y else INF
		if blocked.has(c): return false
	return true

func path(a:Vector2,b:Vector2)->Array[Vector2]:
	var result:Array[Vector2]=[]
	var raw=grid.get_point_path(cell(a),cell(b))
	var i=0
	var source=a
	while i<raw.size():
		var j=raw.size()-1
		while j>i and not visible_line(source,raw[j]):
			j-=1
		source=raw[j]
		result.append(source)
		i=j+1
	return result

# A companion briefly waiting in a passage is a temporary obstacle, not
# a permanent terrain edit. Restore the shared grid before the next query.
func detour(a:Vector2,b:Vector2,others):
	var mask=[]
	for p in others:
		for i in range(-3,4):
			for j in range(-3,4):
				var c=cell(p)+Vector2i(i,j)
				if c==cell(a) or c==cell(b) or not extent.has_point(c) or blocked.has(c): continue
				if (Vector2(c)*CELL).distance_to(p)<66.0:
					mask.append(c)
					blocked[c]=true
					grid.set_point_solid(c,true)
	var result=path(a,b)
	for c in mask:
		blocked.erase(c)
		grid.set_point_solid(c,false)
	return result
