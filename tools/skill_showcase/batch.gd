extends RefCounted
## One unshaded triangle batch on each side of the characters. Screen coordinates
## here use Y down, and positive Z points towards the orthographic camera.
var mesh := ArrayMesh.new()
var ink := StandardMaterial3D.new()
var vertices := PackedVector3Array()
var colors := PackedColorArray()
var indices := PackedInt32Array()

func _init(world: Node3D) -> void:
	ink.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	ink.vertex_color_use_as_albedo = true
	ink.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	ink.cull_mode = BaseMaterial3D.CULL_DISABLED
	ink.no_depth_test = true
	var surface := MeshInstance3D.new()
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	surface.mesh = mesh
	surface.material_override = ink
	surface.scale = Vector3(1, -1, 1)
	world.add_child(surface)

func submit() -> void:
	mesh.clear_surfaces()
	if vertices.is_empty(): return
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	vertices = PackedVector3Array()
	colors = PackedColorArray()
	indices = PackedInt32Array()

func tri(p: Vector3, q: Vector3, r: Vector3, a: Color, b: Color, c: Color) -> void:
	var i := vertices.size()
	vertices.append(p)
	vertices.append(q)
	vertices.append(r)
	colors.append(a)
	colors.append(b)
	colors.append(c)
	indices.append(i)
	indices.append(i+1)
	indices.append(i+2)

func quad(p: Vector3, q: Vector3, r: Vector3, s: Vector3, a: Color, b: Color, c: Color, d: Color) -> void:
	var i := vertices.size()
	tri(p, q, r, a, b, c)
	vertices.append(s)
	colors.append(d)
	indices.append(i)
	indices.append(i+2)
	indices.append(i+3)

func line(p: Vector3, q: Vector3, width: float, end_width: float, a: Color, b: Color) -> void:
	var up := Vector3(p.y-q.y, q.x-p.x, 0).normalized() * 0.5
	quad(p-up*width, p+up*width, q+up*end_width, q-up*end_width, a, a, b, b)

func glow(center: Vector3, radius: float, tint: Color, aspect: float = 1.0) -> void:
	if tint.a < 0.005: return
	var rim := Color(tint, 0)
	var prev := center + Vector3.RIGHT*radius
	for i in range(1, 21):
		var a := TAU*i/20.0
		var point := center + Vector3(cos(a), sin(a)*aspect, 0)*radius
		tri(center, prev, point, tint, rim, rim)
		prev = point

func star(center: Vector3, radius: float, tint: Color, angle: float = 0.0) -> void:
	for i in range(4):
		var a := angle + i*PI/2.0
		var v := Vector3(cos(a), sin(a), 0)
		var n := Vector3(-v.y, v.x, 0)*radius*0.15
		tri(center+n, center+v*radius, center-n, tint, Color(tint,tint.a*0.35), tint)

## Solid spinning double pyramid. Lit facets keep small shards readable over snow.
func shard(base: Vector3, tip: Vector3, radius: float, tint: Color, spin: float) -> void:
	var axis := tip.direction_to(base)
	var right := axis.cross(Vector3.BACK).normalized()
	var up := axis.cross(right)
	var ring := base.lerp(tip, 0.25)
	var last := ring + radius*(right*cos(spin) + up*sin(spin))
	for i in range(1, 6):
		var a := spin + i*TAU/5.0
		var pt := ring + radius*(right*cos(a) + up*sin(a))
		var light := 0.5+0.5*cos(a-spin*0.35)
		var edge := tint.darkened(0.7).lerp(tint, light)
		var peak := tint.lerp(Color(Color.WHITE,tint.a), 0.6+0.4*light)
		tri(last, pt, tip, edge, edge, peak)
		tri(last, base, pt, edge, tint.darkened(0.7), edge)
		last = pt
