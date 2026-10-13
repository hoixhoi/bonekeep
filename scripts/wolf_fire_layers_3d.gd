extends RefCounted
## Curved, crossed flame columns add depth to the shared wolf fire renderer.
## All geometry is cached; combat samples supply every animation parameter.
const VOLUME = preload("res://scripts/shaders/wolf_fire_volume.gdshader")
const PLUME_COUNT := 16
const CROWN_COUNT := 8
var plumes: Array[Dictionary] = []
var crown: Array[Dictionary] = []
var glow: Array[MeshInstance3D] = []
var materials: Array[ShaderMaterial] = []

func setup(owner: RefCounted) -> void:
	plumes.clear(); crown.clear(); glow.clear(); materials.clear()
	var flame_geometry := _plume()
	for index in range(PLUME_COUNT):
		var material := _material(0.0, float(index) * 1.731)
		var angle := float(index) * TAU / 10.0 + 0.19
		plumes.append({"node":owner._mesh(owner.back, flame_geometry, material),
			"index":index, "angle":angle, "inner":index >= 10})
	var crown_material := _material(1.0, 2.43)
	for index in range(CROWN_COUNT):
		var angle := float(index) * TAU / float(CROWN_COUNT)
		var mid := angle + PI / float(CROWN_COUNT)
		var parent: Node3D = owner.front if sin(mid) > 0.0 else owner.back
		crown.append({"node":owner._mesh(parent, _crown_segment(angle), crown_material), "angle":mid})
	var glow_material := _material(2.0)
	for half in range(2):
		var parent: Node3D = owner.back if half == 0 else owner.front
		glow.append(owner._mesh(parent, _ground_glow(half), glow_material))

func _material(style: float, seed: float = 0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = VOLUME
	material.set_shader_parameter("style", style)
	material.set_shader_parameter("seed", seed)
	materials.append(material)
	return material

func _plume() -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Three curved sheets share an axis, producing a rounded flame from either
	# side of the actor. Narrow tips and a bowed spine give the volume its shape.
	for plane in range(3):
		var twist := float(plane) * PI / 3.0
		for row in range(14):
			for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
				var lift: float = (float(row) + corner.y) / 14.0
				var taper := pow(maxf(0.0, 1.0 - lift), 0.48)
				var width: float = (corner.x - 0.5) * 64.0 * taper
				var bend := sin(lift * PI * 1.15) * 8.0 + lift * lift * 11.0
				var point := Vector3(cos(twist) * width + bend, lift * 100.0,
					sin(twist) * width + sin(lift * PI) * 7.0)
				surface.set_uv(Vector2(corner.x, lift))
				surface.add_vertex(point)
	surface.generate_normals()
	return surface.commit()

func _crown_segment(start: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# A curved upright wall carries little tongues along the floor, below the
	# wolf's chest. Gaps between arcs keep it from reading as a solid cylinder.
	for segment in range(10):
		for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var along: float = (float(segment) + corner.x) / 10.0
			var angle := start + 0.035 + along * (TAU / float(CROWN_COUNT) - 0.07)
			var radius: float = 150.0 + corner.y * 5.0
			surface.set_uv(Vector2(angle / TAU, corner.y))
			surface.add_vertex(Vector3(cos(angle) * radius,
				-sin(angle) * 26.0 + corner.y * 43.0, sin(angle) * radius * 0.46))
	surface.generate_normals()
	return surface.commit()

func _ground_glow(half: int) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for section in range(32):
		var start := float(half) * PI + float(section) * PI / 32.0
		for corner in [Vector2.ZERO, Vector2(cos(start), sin(start)), Vector2(cos(start + PI / 32.0), sin(start + PI / 32.0))]:
			surface.set_uv(corner * 0.5 + Vector2.ONE * 0.5)
			surface.add_vertex(Vector3(corner.x * 205.0, corner.y * 205.0, 0))
	surface.generate_normals()
	return surface.commit()

func animate(owner: RefCounted, size: float, fade: float) -> void:
	var visible: bool = not owner.reduced_motion
	var clock: float = 0.0 if owner.reduced_motion else owner.phase_time
	var power: float = owner.intensity
	var release: float = maxf(0.0, owner.release_age) / owner.RELEASE_DURATION
	var charge := smoothstep(0.0, 1.0, power)
	var rise: float = 0.37 + charge * 0.63 if owner.phase == "windup" else 1.0 - release * 0.3
	var spread := 0.83 + charge * 0.19 + release * 0.34
	var strength := (0.57 + charge * 0.26) * fade
	for material in materials:
		material.set_shader_parameter("phase_time", clock)
		material.set_shader_parameter("opacity", strength)
		material.set_shader_parameter("power", power * (1.0 if owner.enraged else 0.72))
	for item in plumes:
		var node: MeshInstance3D = item.node
		node.visible = visible
		if not visible: continue
		var index: int = item.index
		var angle: float = item.angle + sin(clock * 0.9 + float(index) * 0.73) * 0.055
		var radius := (137.0 + 12.0 * sin(float(index) * 2.71)) * size * spread
		var depth := sin(angle)
		var point := Vector3(cos(angle) * radius, -depth * 24.0 * size + 3.0, depth * 66.0 * size)
		var height := (0.62 if depth > 0.0 else 2.30) * rise * size
		var width := size * (0.73 + float(index % 3) * 0.17)
		if depth > 0.0: width *= 0.70
		if item.inner:
			# Shoulder/haunch fire stays behind the silhouette; front tongues stay
			# near the feet so the reaction pose and facing remain readable.
			var slot := float(index - 10)
			point = Vector3((-100.0 + slot * 38.0) * size * spread,
				(5.0 + sin(slot * 1.7) * 9.0) * size, -46.0 * size)
			height = (2.12 + 0.25 * sin(slot * 1.9)) * rise * size
			width *= 0.94
		if owner.move_key == "howl": height *= 1.18
		if owner.move_key == "pounce":
			height *= 0.82
			point.x += 16.0 * charge * size
		if owner.enraged: height *= 1.11
		var parent: Node3D = owner.front if point.z >= 0.0 else owner.back
		if node.get_parent() != parent: node.reparent(parent, false)
		node.position = point
		node.rotation = Vector3(0.06 * sin(angle), angle * 0.45, -cos(angle) * 0.14)
		var breathe := 1.0 + sin(clock * 5.4 + float(index) * 1.93) * 0.08
		node.scale = Vector3(width, height * breathe, width)
	for item in crown:
		var node: MeshInstance3D = item.node
		node.visible = visible
		node.position = Vector3(0, 0, 0)
		node.scale = Vector3(size * spread, size * (0.58 + rise * 0.42), size * spread)
	for node in glow:
		node.visible = visible
		node.position = Vector3(0, 1, 0)
		node.rotation = Vector3(1.31, 0, 0)
		node.scale = Vector3.ONE * size * (0.86 + charge * 0.13 + release * 0.24)
