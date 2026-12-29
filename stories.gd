extends RefCounted
## One story per stable career ID. Store the choice, derive its effect at use time.
const LOCKED=-2
const READY=-1
const PAGE=2

const TALES=[
	{
		"title":"The millwright’s mark",
		"task":"Reach rank 1 in Forestry or Building",
		"lines":[
			"Edwin turns a length of pine in his hands. A little cross marks the end.",
			"“Father taught me two ways to read a beam. At the stump, you look for",
			"the split. At the mill, you look for the joint. Which do we need here?”"],
		"choices":[
			["Read the grain","wood","His axe finds the seam on the first swing."],
			["Cut a true joint","build","The next frame fits without a single wedge."]]
	},
	{
		"title":"Aunt Nell’s kettle",
		"task":"Reach rank 1 in Foraging or Cooking",
		"lines":[
			"Elsbeth lifts a small copper pot out of her pack. The handle is still warm.",
			"“Aunt Nell boiled her dressings in this. It’s just the size for a second",
			"pot of oats, though. Where shall I put it?”"],
		"choices":[
			["Beside the fire","cook","Two pots steam side by side at the watchfire."],
			["With the bandages","heal","Clean linen waits in the bottom of her pack."]]
	},
	{
		"title":"The dented shield",
		"task":"Win a battle with the company",
		"lines":[
			"Aldric taps the rim of his shield. “That dent cost a man his front teeth.",
			"Mine, as it happens.” He grins and shows you the gap.",
			"“I’ve time for a drill before supper. Shall I hold the line or break it?”"],
		"choices":[
			["Hold the line","guard","He learns to turn a blow with half a step."],
			["Break the line","melee","His sword follows close behind the shield."]]
	},
	{
		"title":"The keeper’s goose",
		"task":"Reach rank 1 in Archery",
		"lines":[
			"Hugo unties a bundle of grey feathers. “Our old goose chased me half a",
			"mile for these. The keeper said I could fletch a few fine shafts or a",
			"good many plain ones. I’ve been saving them for a day like this.”"],
		"choices":[
			["Trim them fine","bow","The new flights keep his arrows straight."],
			["Fill the quiver","quiver","Two spare shafts ride under the leather flap."]]
	},
	{
		"title":"The way through Wick",
		"task":"Finish an escort leg or reach rank 1 in Forestry",
		"lines":[
			"Rowan sketches two paths in the dirt. “At Wick we cut a straight track",
			"for the sledges. Come spring, I’d take the long way home and fill my",
			"apron with berries. Which way shall I go tomorrow?”"],
		"choices":[
			["Take the straight track","wood","She cuts a clean path between the pines."],
			["Follow the hedges","forage","She marks the richest thickets with twine."]]
	},
	{
		"title":"The singing stone",
		"task":"Reach rank 1 in Mining",
		"lines":[
			"Ansel holds a chip of granite to your ear and strikes it with a nail.",
			"“Hear that? A clear note means it’ll bear a tower. A dull one tells me",
			"where to drive a wedge. I could put either trick to work.”"],
		"choices":[
			["Find the fault","stone","A row of wedges parts the rock like a book."],
			["Choose the footing","build","He picks out the sound stones by ear."]]
	},
	{
		"title":"Through the gate",
		"task":"Revive an ally or win a battle after joining",
		"lines":[
			"Sigrid unfolds a strip of blue cloth. “One of the gate patrol gave me",
			"this to tie up my arm. Then she stood over me till the cart came.”",
			"She runs a thumb over the frayed edge. “Whose place shall I take?”"],
		"choices":[
			["Carry the wounded","aid","She can fasten a sling with one hand."],
			["Stand guard","guard","She takes the exposed side of the road."]]
	}]
const EFFECTS={
	"wood":"+15% base chopping speed", "build":"+15% base building speed",
	"cook":"+15% base cooking speed", "heal":"+10 HP restored when reviving allies",
	"guard":"+5 percentage points of protection", "melee":"+2 melee damage",
	"bow":"+2 arrow damage", "quiver":"+2 arrows at the start of each battle",
	"forage":"+15% base foraging speed", "stone":"+15% base mining speed",
	"aid":"Revive allies 0.4 seconds faster"}
const WORK=["wood","stone","build","forage","cook"]

static func perk(p):
	return TALES[p.id].choices[p.story][1] if p.story>=0 else ""

static func eligible(c,p):
	match p.id:
		0: return c.rank_of(p,c.WOOD)>0 or c.rank_of(p,c.BUILD)>0
		1: return c.rank_of(p,c.FORAGE)>0 or c.rank_of(p,c.COOK)>0
		2: return p.wins>0
		3: return c.rank_of(p,c.BOW)>0
		4: return c.game.trail.legs>0 or c.rank_of(p,c.WOOD)>0
		5: return c.rank_of(p,c.STONE)>0
		6: return p.skills[c.AID]>0 or p.wins>0
	return false
