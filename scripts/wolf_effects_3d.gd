extends RefCounted
## Reference-inspired fire vortex. Geometry is cached once and the combat clock
## supplies every animated parameter; no particles, wall clock or extra viewports.
const FLAME = preload("res://scripts/shaders/wolf_flame.gdshader")
const FireLayers = preload("res://scripts/wolf_fire_layers_3d.gd")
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
var layers := FireLayers.new()
var release_nodes: Array[Dictionary] = []
var release_materials: Array[ShaderMaterial] = []

func setup(shared_renderer: Node) -> void:
	if renderer == shared_renderer and is_instance_valid(back): return
	if is_instance_valid(back): back.free()
	if is_instance_valid(front): front.free()
	ground.clear(); orbits.clear(); embers.clear(); flame_materials.clear()
	release_nodes.clear(); release_materials.clear()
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
	layers.setup(self)
	_build_release()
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

func _stroke(points: Array[Vector3], width: float, cap_ends: bool=true) -> ArrayMesh:
	# A swept strip with real Z curvature. Shared edges keep the fire continuous.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in range(points.size()-1):
		for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
			var index: int=i+int(corner.x)
			var t := float(index)/float(points.size()-1)
			var tangent := (points[mini(index+1,points.size()-1)]-points[maxi(index-1,0)]).normalized()
			var side := Vector3(-tangent.y,tangent.x,0.3*sin(t*PI)).normalized()
			var taper := pow(sin(t*PI),0.65)*0.86+0.025 if cap_ends else 1.0
			surface.set_uv(Vector2(t,corner.y))
			surface.add_vertex(points[index]+side*(corner.y-0.5)*width*taper)
	surface.generate_normals()
	return surface.commit()

func _release_piece(kind: String, index: int, mesh: Mesh, material: Material, near: bool=false) -> void:
	var node := _mesh(front if near else back,mesh,material)
	node.visible=false
	release_nodes.append({"node":node,"kind":kind,"index":index})

func _build_release() -> void:
	var wave := _material(5.0,4.3)
	var streak := _material(3.0,1.7)
	var coal := _material(4.0,0.0)
	var helix := _material(6.0,2.1)
	release_materials.assign([wave,streak,coal,helix])
	for i in range(8):
		_release_piece("shockwave",i,_ribbon(i*TAU/8.0,TAU/8.0,92,52),wave,i>=4)
	var sphere := SphereMesh.new()
	sphere.radius=4.0; sphere.height=8.0; sphere.radial_segments=8; sphere.rings=4
	for i in range(6): _release_piece("cinder",i,sphere,coal)
	for i in range(4):
		var points: Array[Vector3]=[]
		for j in range(25):
			var t := float(j)/24.0
			points.append(Vector3(125.0-t*325.0,35.0+sin(t*PI)*55.0+i*28.0,sin(t*PI)*28.0))
		_release_piece("pounce",i,_stroke(points,18.0 if i%2==0 else 12.0),streak,i%2==0)
	for i in range(3):
		var points: Array[Vector3]=[]
		for j in range(25):
			var t := float(j)/24.0
			points.append(Vector3(-70.0+i*31.0-62.0*sin(t*PI),210.0-t*200.0,-5.0+24.0*sin(t*PI)))
		_release_piece("rend",i,_stroke(points,21.0),streak,true)
	for i in range(8):
		var points: Array[Vector3]=[]
		for j in range(17):
			var t := (float(i)+float(j)/16.0)/8.0
			var angle := t*TAU*1.5
			points.append(Vector3(cos(angle)*112.0,24.0+t*240.0,sin(angle)*75.0))
		_release_piece("howl",i,_stroke(points,36.0,false),helix)

func _animate_release(size: float, fade: float) -> void:
	var live := active and phase=="release" and not reduced_motion
	var t := clampf(maxf(release_age,0.0)/RELEASE_DURATION,0.0,1.0)
	var response_scale := 0.62 if release_guarded else 1.0
	for material in release_materials:
		material.set_shader_parameter("phase_time",phase_time)
		material.set_shader_parameter("opacity",fade*response_scale)
		material.set_shader_parameter("power",1.0)
	for item in release_nodes:
		var node: MeshInstance3D=item.node
		var kind: String=item.kind
		var index: int=item.index
		var selected := kind==move_key or (kind=="shockwave" and move_key=="slam") or (kind=="cinder" and move_key in ["slam","rend"])
		node.visible=live and selected
		if not node.visible: continue
		match kind:
			"shockwave":
				node.position=Vector3(0,5,0)
				node.rotation=Vector3(1.31,0,0)
				node.scale=Vector3.ONE*size*(0.65+2.1*sqrt(t))*response_scale
			"cinder":
				var angle := float(index)*TAU/6.0+0.31
				var distance := (24.0+t*220.0)*size*response_scale
				var y := (18.0+sin(t*PI)*(80.0+float(index%3)*35.0))*size
				var point := Vector3(cos(angle)*distance,y,sin(angle)*distance*0.35)
				_place(node,point,point.z>=0.0)
				node.rotation=Vector3(t*6.0+index,t*4.0,-t*3.0)
				node.scale=Vector3.ONE*size*(1.1+float(index%3)*0.3)*(1.0-t*0.5)
			"pounce":
				node.position=Vector3(-t*65.0*response_scale,5.0,float(index%2)*30.0-15.0)
				node.scale=Vector3(size*(0.55+sin(t*PI)*0.65),size,size)
			"rend":
				node.position=Vector3(-20.0-t*35.0,18.0-t*30.0,30.0)
				node.scale=Vector3.ONE*size*(0.8+0.24*sin(t*PI))
				node.rotation.z=-0.18+t*0.3
			"howl":
				var angle := (float(index)+0.5)/8.0*TAU*1.5
				var spin := t*2.2
				var depth := (Basis(Vector3.UP,spin)*Vector3(cos(angle)*112.0,0,sin(angle)*75.0)).z
				_place(node,Vector3(0,t*65.0,0),depth>=0.0)
				node.rotation=Vector3(0,spin,0)
				node.scale=Vector3(size*(1.0+t*0.2),size*(0.65+t*0.65),size)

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
	layers.animate(self,size,fade)
	_animate_release(size,fade)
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
