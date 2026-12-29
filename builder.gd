extends Node3D
## Batches flat-shaded, chamfered forms into one mesh per named module.
## Units are centimetres. Faces look towards +Z.

var vertices := PackedVector3Array()
var shades := PackedColorArray()
var normals := PackedVector3Array()
var module_name := ""
var material := StandardMaterial3D.new()
var rng := RandomNumberGenerator.new()
var pose := Transform3D.IDENTITY

func _init():
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.roughness = 0.91

func part(title: String):
	if vertices.size():
		var arrays = []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = vertices
		arrays[Mesh.ARRAY_NORMAL] = normals
		arrays[Mesh.ARRAY_COLOR] = shades
		var instance = MeshInstance3D.new()
		instance.name = module_name
		instance.mesh = ArrayMesh.new()
		instance.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		instance.mesh.surface_set_material(0, material)
		add_child(instance)
		vertices.clear()
		shades.clear()
		normals.clear()
	pose = Transform3D.IDENTITY
	module_name = title
	rng.seed = title.hash()

func tri(a:Vector3,b:Vector3,c:Vector3,col:Color):
	var n = (c-a).cross(b-a).normalized()
	for pt in [a,b,c]:
		vertices.append(pt)
		normals.append(n)
		shades.append(col)

# Rows are height, width, depth, optional centre X, Z.
func shape(rows, color, bevel = 0.17, variation = 0.025):
	var prev = []
	var col = Color(color)
	for row in rows:
		var w = row[1]*0.5
		var d = row[2]*0.5
		var o = Vector3(row[3] if row.size()>3 else 0,row[0],row[4] if row.size()>4 else 0)
		var b = min(w,d)*bevel*2
		var ring = []
		for p in [[w-b,d],[-w+b,d],[-w,d-b],[-w,-d+b],[-w+b,-d],[w-b,-d],[w,-d+b],[w,d-b]]:
			ring.append(pose*(o+Vector3(p[0],0,p[1])))
		for i in 8:
			var j = (i+1)%8
			if not prev.is_empty():
				var tint = col.darkened(rng.randf_range(0,variation))
				tri(prev[i],prev[j],ring[i],tint)
				tri(prev[j],ring[j],ring[i],tint.darkened(rng.randf()*variation))
			else:
				tri(pose*o,ring[j],ring[i],col)
			if row == rows.back():
				tri(pose*o,ring[i],ring[j],col)
		prev = ring

func box(x,y,z,w,h,d,c,b=0.07,angle=0.0,tilt=0.0,yaw=0.0):
	var old = pose
	pose = pose * Transform3D(Basis.from_euler(Vector3(tilt,yaw,angle)),Vector3(x,y,z))
	shape([[-h/2.0,w,d],[h/2.0,w,d]],c,b)
	pose = old

func pivot(x,y,z,angle=0.0,tilt=0.0,yaw=0.0):
	pose = Transform3D(Basis.from_euler(Vector3(tilt,yaw,angle)),Vector3(x,y,z))
