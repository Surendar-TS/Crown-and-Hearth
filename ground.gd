extends "res://builder.gd"

func _ready():
	part("Outcrop")
	shape([[-24,134,98],[-12,155,118],[-5,149,115],[0,135,108]],"484337",0.32,0.2)
	for i in 23:
		var a = i*TAU/23
		var x = 64*cos(a)
		var z = 48*sin(a)
		var y = rng.randf_range(-4,0.3)
		pivot(x,y,z,0,rng.randf_range(-0.08,0.09),-a-PI/2)
		shape([[-22,20,18],[-11,26,30],[-3,22,25],[1,19,18]],["42443e","393c38","484a41","505045"][i%4],0.19,0.16)
		for j in 4:
			var m = rng.randf_range(1,5)
			box(rng.randf_range(-9,9),1.35,rng.randf_range(-10,5),m*1.7,m*0.7,m,["5c5a48","343630","69634b"][j%3],0.26,0,0,m)
		if z<20 or abs(x)>37:
			for j in 28:
				var u = rng.randf_range(-10,10)
				var v = rng.randf_range(-11,6)
				var blade = rng.randf_range(4,16)
				var tip = Vector3(u+rng.randf_range(-6,6),blade,v+rng.randf_range(-3,3))
				var col = Color(["968045","655e32","8c7847","554e2e","454726"][j%5])
				var l = pose*Vector3(u-0.9,0,v)
				var r = pose*Vector3(u+0.9,0,v)
				tri(l,r,pose*tip,col)
				tri(r,l,pose*tip,col)
	part("")
