extends RefCounted
## Fenfang's awakening uses the existing cinematic and combat clocks. Every
## curved flame, lava branch, rock and sweep is built once in the shared worlds.
const FIRE = preload("res://scripts/shaders/wolf_awakening.gdshader")
const ENRAGE_TIME := 0.85
const PLUME_COUNT := 16
const CRACK_COUNT := 10
const ROCK_COUNT := 10
const EMBER_COUNT := 18
const SWEEP_COUNT := 12
var enabled := true
var active := false
var burst := -1.0
var phase_time := 0.0
var reduced_motion := false
var back: Node3D
var front: Node3D
var materials: Array[ShaderMaterial] = []
var plumes: Array[Dictionary] = []
var cracks: Array[MeshInstance3D] = []
var rocks: Array[MeshInstance3D] = []
var embers: Array[MeshInstance3D] = []
var sweeps: Array[Dictionary] = []
var glow: Array[MeshInstance3D] = []
var _owner: WeakRef
var _actor_id := -1
var _simulation_origin := 0.0
var _mesh_total := 0

func setup(owner: RefCounted) -> void:
	if is_instance_valid(back): back.free()
	if is_instance_valid(front): front.free()
	_owner=weakref(owner)
	materials.clear(); plumes.clear(); cracks.clear(); rocks.clear()
	embers.clear(); sweeps.clear(); glow.clear(); _mesh_total=0
	back=Node3D.new(); back.name="WolfAwakeningBehind"
	front=Node3D.new(); front.name="WolfAwakeningInFront"
	owner.renderer.back_world.add_child(back)
	owner.renderer.front_world.add_child(front)
	var plume_geometry := _plume()
	for i in range(PLUME_COUNT):
		plumes.append({"node":_mesh(back if i<10 else front,plume_geometry,_material(0.0,i*1.731)),"index":i})
	var crack_material := _material(1.0)
	for i in range(CRACK_COUNT):
		var angle := (float(i)+0.31)*TAU/float(CRACK_COUNT)
		cracks.append(_mesh(front if sin(angle)>0.0 else back,_branching_crack(angle,i),crack_material))
	var rock_material := _material(2.0)
	for i in range(ROCK_COUNT): rocks.append(_mesh(back,_rock(i),rock_material))
	var ember_material := _material(3.0)
	var ember_geometry := QuadMesh.new(); ember_geometry.size=Vector2(5,13)
	for i in range(EMBER_COUNT): embers.append(_mesh(back,ember_geometry,ember_material))
	for ring in range(2):
		var material := _material(4.0,ring*2.3)
		for section in range(6):
			var angle := float(section)*TAU/6.0
			var near := sin(angle+PI/6.0)<0.0
			sweeps.append({"node":_mesh(front if near else back,_sweep(angle,ring),material),"ring":ring})
	var glow_material := _material(5.0)
	for half in range(2): glow.append(_mesh(front if half==0 else back,_floor_glow(half),glow_material))
	clear()

func _material(style: float, seed: float=0.0) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader=FIRE
	material.set_shader_parameter("style",style)
	material.set_shader_parameter("seed",seed)
	materials.append(material)
	return material

func _mesh(parent: Node3D, geometry: Mesh, material: Material) -> MeshInstance3D:
	var owner: RefCounted=_owner.get_ref()
	_mesh_total+=1
	return owner._mesh(parent,geometry,material)

func _plume() -> ArrayMesh:
	var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Three bowed sheets twist around a shared spine; the silhouette remains
	# rounded as the tongues lean away from the wolf's neck and back.
	for plane in range(3):
		for row in range(16):
			for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
				var lift: float=(float(row)+corner.y)/16.0
				var angle := float(plane)*PI/3.0+lift*0.42
				var width: float=(corner.x-0.5)*70.0*pow(1.0-lift,0.48)
				var bend := sin(lift*PI*0.85)*16.0+lift*lift*19.0
				surface.set_uv(Vector2(corner.x,lift))
				surface.add_vertex(Vector3(cos(angle)*width+bend,lift*100.0,sin(angle)*width+sin(lift*PI)*10.0))
	surface.generate_normals()
	return surface.commit()

func _floor_point(angle: float, radius: float, side: float=0.0) -> Vector3:
	var x := cos(angle)*radius-sin(angle)*side
	var depth := sin(angle)*radius+cos(angle)*side
	return Vector3(x,3.0-depth*0.26,depth*0.64)

func _add_crack_strip(surface: SurfaceTool, points: Array[Vector3], width: float) -> void:
	for i in range(points.size()-1):
		for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
			var index: int=i+int(corner.x)
			var along := float(index)/float(points.size()-1)
			var tangent := (points[mini(index+1,points.size()-1)]-points[maxi(index-1,0)]).normalized()
			var side := Vector3(-tangent.z,-tangent.x*0.26,tangent.x*0.64).normalized()
			var taper := 0.30+0.70*(1.0-along)
			surface.set_uv(Vector2(along,corner.y))
			surface.add_vertex(points[index]+side*(corner.y-0.5)*width*taper)

func _branching_crack(angle: float, index: int) -> ArrayMesh:
	var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points: Array[Vector3]=[]
	for i in range(8):
		var radius := 18.0+float(i)*(28.0+float(index%3)*3.0)
		points.append(_floor_point(angle,radius,sin(float(i)*2.51+index)*11.0))
	_add_crack_strip(surface,points,28.0)
	for branch in range(2):
		var joint := 3+branch*2
		var branch_points: Array[Vector3]=[points[joint]]
		var side := -1.0 if (index+branch)%2==0 else 1.0
		for i in range(1,4):
			branch_points.append(points[joint]+_floor_point(angle+side*0.66,float(i)*22.0,sin(i*2.8)*5.0)-Vector3(0,3,0))
		_add_crack_strip(surface,branch_points,17.0)
	surface.generate_normals()
	return surface.commit()

func _rock(index: int) -> ArrayMesh:
	var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Uneven low-poly closed stone, with hard normals and a dark molten rim.
	var sides := 5
	var top := Vector3(0.3,1.0,0.12)
	var bottom := Vector3(-0.15,-0.75,-0.1)
	for i in range(sides):
		var a := float(i)*TAU/float(sides)
		var b := float(i+1)*TAU/float(sides)
		var p := Vector3(cos(a),sin(a*2.0+index)*0.18,sin(a))* (0.82+float((i+index)%3)*0.12)
		var q := Vector3(cos(b),sin(b*2.0+index)*0.18,sin(b))* (0.82+float((i+index+1)%3)*0.12)
		for vertices in [[top,p,q],[bottom,q,p]]:
			for vertex in range(3):
				surface.set_uv([Vector2(0.5,1),Vector2(0,0),Vector2(1,0)][vertex])
				surface.add_vertex(vertices[vertex])
	surface.generate_normals()
	return surface.commit()

func _sweep(start: float, ring: int) -> ArrayMesh:
	var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for section in range(16):
		for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,0),Vector2(1,1),Vector2(0,1)]:
			var angle: float=start+(float(section)+corner.x)*TAU/96.0
			var radius: float=186.0+ring*26.0+corner.y*78.0
			surface.set_uv(Vector2(angle/TAU,corner.y))
			surface.add_vertex(Vector3(cos(angle)*radius,sin(angle)*radius*0.34,-sin(angle)*radius*0.70))
	surface.generate_normals()
	return surface.commit()

func _floor_glow(half: int) -> ArrayMesh:
	var surface := SurfaceTool.new(); surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for section in range(24):
		var a := float(half)*PI+float(section)*PI/24.0
		for point in [Vector2.ZERO,Vector2(cos(a),sin(a)),Vector2(cos(a+PI/24.0),sin(a+PI/24.0))]:
			surface.set_uv(point*0.5+Vector2.ONE*0.5)
			surface.add_vertex(Vector3(point.x*246.0,1.0-point.y*64.0,point.y*157.0))
	surface.generate_normals()
	return surface.commit()

func clear() -> void:
	active=false; burst=-1.0; phase_time=0.0
	_actor_id=-1; _simulation_origin=0.0
	if is_instance_valid(back): back.visible=false
	if is_instance_valid(front): front.visible=false
	_update_renderer()

func _update_renderer() -> void:
	if _owner==null: return
	var owner: RefCounted=_owner.get_ref()
	if owner!=null: owner._update_renderer()

func sync(actor: Dictionary, screen_foot: Vector2, shot: Dictionary, simulation_age: float, active_battle: bool, reduced: bool) -> void:
	var owner: RefCounted=_owner.get_ref() if _owner!=null else null
	if owner==null or not is_instance_valid(back): return
	if not enabled or not owner.enabled or not active_battle or actor.is_empty() or float(actor.get("hp",0.0))<=0.0 or not bool(actor.get("boss",false)) or bool(actor.get("hero",false)) or actor.get("skin",actor.get("kind",""))!="wolf" or not bool(actor.get("enraged",false)):
		clear()
		return
	var id: int=int(actor.get("id",-1))
	if _actor_id!=id:
		_actor_id=id
		_simulation_origin=simulation_age
	active=true; reduced_motion=reduced
	burst=clampf(float(shot.age)/maxf(0.001,float(shot.duration)),0.0,1.0) if not shot.is_empty() and shot.get("kind","")=="enrage" and int(shot.get("id",-2))==id else -1.0
	phase_time=float(shot.age) if burst>=0.0 else ENRAGE_TIME+maxf(0.0,simulation_age-_simulation_origin)
	if reduced: phase_time=0.0
	back.visible=true; front.visible=true
	back.position=Vector3(screen_foot.x,-screen_foot.y,0); front.position=back.position
	_animate(clampf(float(actor.get("height",161.0))/161.0,0.82,1.30))
	_update_renderer()

func _place(node: MeshInstance3D, point: Vector3) -> void:
	var parent: Node3D=front if point.z>=0.0 else back
	if node.get_parent()!=parent: node.reparent(parent,false)
	node.position=point

func _animate(size: float) -> void:
	var cinematic := burst>=0.0 and not reduced_motion
	var charge := smoothstep(0.0,0.56,burst) if cinematic else 0.0
	var settle := 1.0-smoothstep(0.76,1.0,burst) if cinematic else 0.0
	var surge := charge*settle
	var power := 0.36+0.64*surge
	var opacity := 0.78+0.22*surge
	if reduced_motion: opacity=0.62; power=0.36
	for material in materials:
		material.set_shader_parameter("phase_time",phase_time)
		material.set_shader_parameter("opacity",opacity)
		material.set_shader_parameter("power",power)
	var spread := 0.90 if reduced_motion else 0.94+0.20*surge
	for node in cracks:
		node.visible=true; node.position=Vector3.ZERO; node.rotation=Vector3.ZERO
		node.scale=Vector3.ONE*size*spread
	for node in glow:
		node.visible=true; node.position=Vector3.ZERO; node.rotation=Vector3.ZERO
		node.scale=Vector3.ONE*size*spread
	for item in plumes:
		var node: MeshInstance3D=item.node
		var i: int=item.index
		node.visible=not reduced_motion
		if reduced_motion: continue
		var mane := i<10
		var slot := float(i) if mane else float(i-10)
		var x := (-124.0+slot*28.0)*(1.0+surge*0.08) if mane else -116.0+slot*45.0
		var height := (1.96+0.25*sin(slot*1.87)) if mane else (0.40+0.12*sin(slot*1.71))
		height*=1.0+surge*(0.82 if mane else 0.48)
		node.position=Vector3(x*size,(8.0+sin(slot*1.4)*6.0)*size,(-44.0 if mane else 46.0)*size)
		node.rotation=Vector3(0,slot*0.36,(-0.08-slot*0.012) if mane else 0.08*sin(slot))
		var breathe := 1.0+sin(phase_time*5.4+slot*1.93)*0.075
		var width := size*(0.84+surge*0.22)*(1.0 if mane else 0.58)
		node.scale=Vector3(width,minf(3.60,height*size*breathe),width)
	for i in range(rocks.size()):
		var node := rocks[i]
		node.visible=not reduced_motion
		if reduced_motion: continue
		var seed := float(i)*2.399963
		var orbit := seed+phase_time*0.35
		var radius := (117.0+float(i%3)*25.0)*size*spread
		var rise := 12.0+float(i%4)*15.0+surge*58.0
		var point := Vector3(cos(orbit)*radius,(rise+sin(phase_time*2.4+seed)*8.0)*size,sin(orbit)*56.0*size)
		# Near stones remain below the chest; high fragments stay behind the wolf.
		if point.z>0.0: point.y*=0.46
		_place(node,point)
		node.rotation=Vector3(seed+phase_time*0.65,phase_time*0.45,seed*0.7)
		node.scale=Vector3(1.0,1.25,0.88)*size*(4.0+float(i%3)*1.7)*(1.0+surge*0.28)
	for i in range(embers.size()):
		var node := embers[i]
		node.visible=not reduced_motion
		if reduced_motion: continue
		var seed := float(i)*2.399963
		var lift := fposmod(phase_time*(0.33+float(i%3)*0.05)+float(i)*0.137,1.0)
		var angle := seed+phase_time*0.50
		var point := Vector3(cos(angle)*(105.0+float(i%4)*16.0)*size,(15.0+lift*(184.0+surge*85.0))*size,sin(angle)*66.0)
		# Sparse near sparks frame the flanks and do not cross the wolf's face.
		if point.z>0.0 and absf(point.x)<80.0*size: point.z=-point.z
		_place(node,point)
		node.rotation=Vector3(0,0,-angle*0.23)
		node.scale=Vector3.ONE*maxf(0.05,sin(lift*PI))*(0.65+surge*0.30)*size
	var sweep_amount := smoothstep(0.54,0.68,burst)*(1.0-smoothstep(0.86,1.0,burst)) if cinematic else 0.0
	for item in sweeps:
		var node: MeshInstance3D=item.node
		var ring: int=item.ring
		node.visible=sweep_amount>0.001
		node.position=Vector3(0,(84.0+ring*46.0)*size,0)
		node.rotation=Vector3.ZERO
		node.scale=Vector3.ONE*size*(0.79+0.23*smoothstep(0.54,1.0,burst))
		var material: ShaderMaterial=node.material_override
		material.set_shader_parameter("opacity",sweep_amount*0.93)

func mesh_count() -> int:
	return _mesh_total
