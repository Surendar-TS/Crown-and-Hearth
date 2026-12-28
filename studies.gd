extends RefCounted
const Figure = preload("res://figure.gd")
const TITLES = ["Wayfarer","Weaver","Man-at-arms","Forester"]
const STYLES = [
	{},
	{"build":0,"face":2,"mark":2,"brow":2,"garb":3,"cut":2,"hair":3,"skin":0,"boots":0,"cloth":3,"dye":5,"cape":0,"weapon":0,"belt":1,"beard":0,"hands":0,"eyes":5},
	{"build":2,"face":1,"mark":0,"brow":0,"cut":1,"hat":2,"garb":2,"skin":4,"hair":0,"cloth":4,"cape":2,"dye":3,"boots":1,"weapon":2,"beard":1,"belt":1,"hands":2,"eyes":1},
	{"build":1,"face":3,"mark":3,"brow":0,"hair":5,"garb":1,"cape":1,"dye":1,"cut":3,"hat":1,"skin":2,"cloth":5,"weapon":3,"beard":3,"belt":2,"hands":1}
]
static func look(index):
	return Figure.DEFAULT.merged(STYLES[index],true)
