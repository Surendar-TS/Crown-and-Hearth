extends RefCounted
## Derive dates from the same midnight used by the travelling market.
const SPRING=0
const SUMMER=1
const AUTUMN=2
const WINTER=3
const DAYS=2
const NAMES=["Spring","Summer","Autumn","Winter"]
const TINT=[Color("a0ce8a"),Color("f3cc64"),Color("ee9960"),Color("add9ed")]
const YIELDS=[[4,3],[6,3],[4,5],[0,3]]
const HOURS=[[7,5],[5,5],[7,4],[0,8]]
var game
var landscape=ShaderMaterial.new()
var roofs=ShaderMaterial.new()
var season=-1

func setup(g):
	game=g
	landscape.shader=preload("res://seasons.gdshader")
	roofs.shader=landscape.shader
	roofs.set_shader_parameter("building",true)
	for mesh in [g.road.get_node("OldRoad"),g.road.get_node("Heather"),g.trail.woodland.get_node("Moor")]+g.canopies:
		mesh.material_override=landscape
	update()

func update(announce=false):
	var current=at(game.market.day())
	if current==season: return
	season=current
	landscape.set_shader_parameter("season",season)
	roofs.set_shader_parameter("season",season)
	if announce and not game.raid.active:
		game.tell(["Spring • Wheat sowing resumes","Summer • Six wheat per plot","Autumn • Five vegetables per plot","Winter • Vegetables need a tier II farm"][season])

static func at(day):
	return floori(float(day)/DAYS)%NAMES.size()

static func can_sow(s,crop,tier):
	return s!=WINTER or (crop==1 and tier>=2)

static func growth(s,crop,tier):
	if not can_sow(s,crop,tier): return 0
	return HOURS[s][crop]+1-tier

func today():
	var day=game.market.day()
	return "%s   •   %d / %d"%[NAMES[season],1+day%DAYS,DAYS]
