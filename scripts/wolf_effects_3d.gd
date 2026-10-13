extends RefCounted
## Reference-inspired fire vortex. Geometry is cached once and the combat clock
## supplies every animated parameter; no particles, wall clock or extra viewports.
const FLAME = preload("res://scripts/shaders/wolf_flame.gdshader")
const RELEASE_DURATION := 0.62
const ORBIT_SECTIONS := 8
const EMBER_COUNT := 28
var enabled := true
var active := false
var phase := "off"
var phase_time := 0.0
var intensity := 0.0
var reduced_motion := false
var renderer: Node
var back: Node3D
var front: Node3D
var ground: Array[Dictionary] = []
var orbits: Array[Dictionary] = []
var embers: Array[MeshInstance3D] = []
var flame_materials: Array[ShaderMaterial] = []
var seal_material: ShaderMaterial
var ember_material: ShaderMaterial
var anchor := Vector2.ZERO
var actor_height := 161.0
var move_key := "slam"
var enraged := false
var release_age := -1.0
var release_guarded := false
var _mesh_total := 0

func setup(shared_renderer: Node) -> void:
	if renderer == shared_renderer and is_instance_valid(back): return
	if is_instance_valid(back): back.free()
	if is_instance_valid(front): front.free()
	ground.clear(); orbits.clear(); embers.clear(); flame_materials.clear()
	_mesh_total = 0
	renderer = shared_renderer
	back = Node3D.new(); back.name = "WolfFireBehind"
	front = Node3D.new(); front.name = "WolfFireInFront"
	renderer.back_world.add_child(back); renderer.front_world.add_child(front)
	seal_material = _material(1.0)
	ember_material = _material(2.0)
	_build_ground()
	_build_orbits()
	var spark_mesh := QuadMesh.new()
	spark_mesh.size = Vector2(8, 19)
	for i in range(EMBER_COUNT):
		embers.append(_mesh(back, spark_mesh, ember_material))
	clear()

func _material(style: float, seed: float = 0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = FLAME
	material.set_shader_parameter("style", style)
	material.set_shader_parameter("seed", seed)
	return material

func _mesh(parent: Node3D, geometry: Mesh, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = geometry
	node.material_override = material
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(node)
	_mesh_total += 1
	return node

func _ribbon(start: float, span: float, radius: float, width: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := maxi(3, ceili(span * 30.0))
	for segment in range(segments):
		for corner in [Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 0), Vector2(1, 1), Vector2(0, 1)]:
			var angle: float = start + span * (float(segment) + corner.x) / float(segments)
			var distance: float = radius + width * corner.y
			surface.set_uv(Vector2(angle / TAU, corner.y))
			surface.add_vertex(Vector3(cos(angle) * distance, sin(angle) * distance, 0))
	surface.generate_normals()
	return surface.commit()

func _build_ground() -> void:
	# Four concentric seals and a broken rune border lie on an actual tilted plane.
	for radius in [0.64, 0.82, 0.91, 1.02]:
		for half in range(2):
			var node := _mesh(back if half == 0 else front, _ribbon(float(half) * PI, PI, 164.0 * radius, 2.8), seal_material)
			ground.append({"node":node, "angle":0.0, "rune":false})
	for index in range(20):
		var angle := float(index) * TAU / 20.0
		var node := _mesh(back if index < 10 else front, _ribbon(angle + 0.035, 0.072, 173.0, 9.0), seal_material)
		ground.append({"node":node, "angle":angle, "rune":true})
	# Broken inner arcs complete the concentric summoning sigil.
	for index in range(6):
		var angle := float(index) * TAU / 6.0
		var node := _mesh(back if index < 3 else front, _ribbon(angle, 0.73, 143.0, 1.9), seal_material)
		ground.append({"node":node, "angle":angle, "rune":false})

func _build_orbits() -> void:
	for ring in range(3):
		var material := _material(0.0, float(ring) * 2.71)
		flame_materials.append(material)
		for section in range(ORBIT_SECTIONS):
			var angle := float(section) * TAU / float(ORBIT_SECTIONS)
			var radius: float = [164.0, 185.0, 148.0][ring]
			var width: float = [72.0, 55.0, 48.0][ring]
			var node := _mesh(back, _ribbon(angle, TAU / float(ORBIT_SECTIONS), radius, width), material)
			orbits.append({"node":node, "ring":ring, "angle":angle + PI / float(ORBIT_SECTIONS)})

func clear() -> void:
	cancel()
	phase_time = 0.0
	anchor = Vector2.ZERO

func cancel() -> void:
	release_age = -1.0
	active = false; phase = "off"; intensity = 0.0
	if is_instance_valid(back):
		back.visible = false; front.visible = false
	_update_renderer()

func sync(u: Dictionary, foot: Vector2, reduced: bool) -> void:
	reduced_motion = reduced
	if not enabled or u.is_empty() or u.get("skin", u.get("kind", "")) != "wolf" or bool(u.get("hero", false)) or float(u.get("hp", 0.0)) <= 0.0:
		cancel()
		return
	# During release the residue has an independent, short bounded lifetime.
	# The current boss snapshot still owns death/reset and live screen anchoring.
	anchor = foot
	actor_height = float(u.get("height", 161.0))
	enraged = bool(u.get("enraged", false))
	var winding: bool = u.get("state", "") == "special" and not bool(u.get("released", true))
	if winding:
		release_age = -1.0
		phase = "windup"
		phase_time = float(u.get("anim", 0.0))
		intensity = clampf(phase_time / maxf(0.01, float(u.get("windup", 1.0))), 0.0, 1.0)
		move_key = str(u.get("move_key", "slam"))
	elif release_age >= 0.0:
		phase = "release"
	else:
		cancel()
		return
	active = true
	_animate()

func release(move: String, foot: Vector2, height: float, guarded: bool = false) -> void:
	if not enabled or not is_instance_valid(back): return
	anchor = foot; actor_height = height; move_key = move
	release_guarded = guarded
	release_age = 0.0; phase = "release"; active = true; intensity = 1.0
	_animate()

func tick(dt: float) -> void:
	if not enabled:
		cancel()
		return
	if release_age < 0.0 or dt <= 0.0: return
	release_age += dt
	phase_time += dt
	if release_age >= RELEASE_DURATION:
		cancel()
	else:
		intensity = 1.0 - release_age / RELEASE_DURATION
		_animate()

func _place(node: MeshInstance3D, point: Vector3, front_side: bool) -> void:
	var parent: Node3D = front if front_side else back
	if node.get_parent() != parent:
		node.reparent(parent, false)
	node.position = point

func _animate() -> void:
	if not is_instance_valid(back): return
	back.visible = active; front.visible = active
	back.position = Vector3(anchor.x, -anchor.y, 0)
	front.position = back.position
	var size := clampf(actor_height / 161.0, 0.82, 1.30)
	var release_progress := maxf(0.0, release_age) / RELEASE_DURATION
	var fade := 1.0 - smoothstep(0.12, 1.0, release_progress) if phase == "release" else 1.0
	var strength := 0.76 + 0.24 * intensity
	var scale_up := (0.42 + 0.83 * smoothstep(0.0, 1.0, intensity)) if phase == "windup" else 1.25 + release_progress * (0.26 if release_guarded else 0.48)
	if enraged: scale_up *= 1.055
	var clock := 0.0 if reduced_motion else phase_time
	seal_material.set_shader_parameter("opacity", 0.88 if reduced_motion else fade)
	seal_material.set_shader_parameter("phase_time", clock)
	ember_material.set_shader_parameter("opacity", strength * fade)
	for material in flame_materials:
		material.set_shader_parameter("phase_time", clock)
		material.set_shader_parameter("opacity", strength * fade)
		material.set_shader_parameter("power", intensity * (1.0 if enraged else 0.65))
	var ground_scale := size * (1.0 if reduced_motion else 0.91 + 0.18 * intensity + release_progress * 0.30)
	for item in ground:
		var node: MeshInstance3D = item.node
		node.visible = true
		node.position = Vector3(0, 3, 0)
		node.rotation = Vector3(1.31, 0, 0)
		node.scale = Vector3.ONE * ground_scale
	# A slight rise during release lets the ring burst out from the wolf's body.
	var center := Vector3(-25.0 * (1.0 - intensity), actor_height * 0.61 + release_progress * 10.0, 0)
	for item in orbits:
		var node: MeshInstance3D = item.node
		node.visible = not reduced_motion
		if reduced_motion: continue
		var ring: int = item.ring
		var spin := clock * ([1.22, -0.94, 1.65][ring] as float)
		var tilt := Vector3([0.16, 0.62, -0.55][ring], [0.34, -0.34, 0.43][ring], spin + float(ring) * 1.12)
		if move_key == "pounce": tilt.y += 0.22
		if move_key == "howl": tilt.x -= 0.16
		var basis := Basis.from_euler(tilt)
		var depth := (basis * Vector3(cos(item.angle), sin(item.angle), 0)).z
		_place(node, center, depth >= 0.0)
		node.basis = basis.scaled(Vector3.ONE * size * scale_up)
	for index in range(embers.size()):
		var node := embers[index]
		node.visible = not reduced_motion
		if reduced_motion: continue
		var seed := float(index) * 2.399963
		var angle := seed + clock * (0.72 + float(index % 5) * 0.11)
		var lift := fposmod(clock * (0.31 + float(index % 3) * 0.06) + float(index) * 0.173, 1.0)
		var radius := (155.0 + 25.0 * sin(seed * 2.3)) * size * scale_up
		var point := Vector3(cos(angle) * radius, actor_height * (0.05 + lift * 1.9), sin(angle) * 74.0)
		_place(node, point, point.z >= 0.0)
		node.rotation = Vector3(0, 0, -angle * 0.25)
		var spark_size := (0.75 + float(index % 4) * 0.23) * sin(lift * PI)
		node.scale = Vector3.ONE * maxf(0.06, spark_size)
	_update_renderer()

func _update_renderer() -> void:
	if not is_instance_valid(renderer): return
	renderer.external_active = active
	if is_instance_valid(renderer.back_view):
		var update := SubViewport.UPDATE_ALWAYS if active or not renderer.events.is_empty() else SubViewport.UPDATE_DISABLED
		renderer.back_view.render_target_update_mode = update
		renderer.front_view.render_target_update_mode = update

func mesh_count() -> int:
	return _mesh_total
