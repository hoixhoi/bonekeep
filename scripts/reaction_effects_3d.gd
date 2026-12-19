extends Node
## Genuine 3D meshes, rendered into two transparent textures around the 2D actors.
## No autonomous process: the battle's simulation clock controls pause and x2.
const SIZE := Vector2i(864,960)
const MAX_EVENTS := 4
const GOLD := Color("#ffd879")
const BLUE := Color("#72dfff")
const VIOLET := Color("#b18bff")
const MINT := Color("#a3efbb")
var back_view: SubViewport
var front_view: SubViewport
var back_world: Node3D
var front_world: Node3D
var events: Array[Dictionary]=[]
var reduced_motion := false
# Shared by the cached wolf effects; both layers still use these two viewports.
var external_active := false
# The wolf and skill meshes can be active independently in the same layers.
var skills := false
var warning: Dictionary = {}
var warning_meshes: Dictionary = {}
var hex_mesh: ArrayMesh

func _ready() -> void:
	back_view=_viewport("BehindActors")
	front_view=_viewport("InFrontOfActors")
	back_world=back_view.get_node("World")
	front_world=front_view.get_node("World")

func _viewport(label: String) -> SubViewport:
	var view := SubViewport.new()
	view.name=label
	view.size=SIZE
	view.transparent_bg=true
	view.own_world_3d=true
	view.render_target_update_mode=SubViewport.UPDATE_DISABLED
	view.msaa_3d=Viewport.MSAA_2X
	add_child(view)
	var world := Node3D.new()
	world.name="World"
	view.add_child(world)
	var camera := Camera3D.new()
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.keep_aspect=Camera3D.KEEP_HEIGHT
	camera.size=float(SIZE.y)
	camera.position=Vector3(SIZE.x*0.5,-SIZE.y*0.5,600)
	camera.near=1.0; camera.far=1000.0
	world.add_child(camera)
	camera.current=true
	var environment := WorldEnvironment.new()
	environment.environment=Environment.new()
	environment.environment.background_mode=Environment.BG_CLEAR_COLOR
	environment.environment.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	environment.environment.ambient_light_color=Color("#becbff")
	environment.environment.ambient_light_energy=0.7
	world.add_child(environment)
	var light := DirectionalLight3D.new()
	light.rotation_degrees=Vector3(-30,-35,0)
	light.light_energy=1.3
	world.add_child(light)
	return view

func clear() -> void:
	for event in events:
		event.back.free(); event.front.free()
	events.clear()
	clear_warning()
	if is_instance_valid(back_view) and not external_active and not skills:
		back_view.render_target_update_mode=SubViewport.UPDATE_DISABLED
		front_view.render_target_update_mode=SubViewport.UPDATE_DISABLED

func clear_warning() -> void:
	if not warning.is_empty():
		warning.back.free(); warning.front.free()
		warning.clear()
	_update_viewports()

func _update_viewports() -> void:
	if not is_instance_valid(back_view): return
	# Pixel-art telegraphs need only half resolution, with no multisampling.
	# Restore full quality whenever response events or wolf fire share these views.
	var warning_only := events.is_empty() and not warning.is_empty() and not external_active and not skills
	var size := SIZE/2 if warning_only else SIZE
	var msaa := Viewport.MSAA_DISABLED if warning_only else Viewport.MSAA_2X
	for view in [back_view,front_view]:
		if view.size!=size: view.size=size
		if view.msaa_3d!=msaa: view.msaa_3d=msaa
	var mode := SubViewport.UPDATE_DISABLED if events.is_empty() and warning.is_empty() and not external_active and not skills else SubViewport.UPDATE_ALWAYS
	back_view.render_target_update_mode=mode
	front_view.render_target_update_mode=mode

func _warning_mesh(front: bool, glow: bool) -> ArrayMesh:
	var key := "%s:%s" % [front,glow]
	if warning_meshes.has(key): return warning_meshes[key]
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	# Perspective rings and short raised rails, split around the actors.
	var start := PI if front else 0.0
	var thickness := 7.0 if glow else 2.4
	for radius in [132.0,100.0,65.0]:
		for i in range(32):
			var points: Array[Vector3]=[]
			for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var angle: float=start+(i+corner.x)*PI/32.0
				var r: float=radius+lerpf(-thickness,thickness,corner.y)
				points.append(Vector3(cos(angle)*r,sin(angle)*r*0.25,0))
			for index in [0,1,2,0,2,3]: surface.add_vertex(points[index])
	if not glow:
		for i in range(9):
			var angle := start+(i+0.5)*PI/9.0
			var base := Vector3(cos(angle)*132,sin(angle)*33,0)
			var points := [base+Vector3(-1.1,0,0),base+Vector3(1.1,0,0),base+Vector3(1.1,24,0),base+Vector3(-1.1,24,0)]
			for index in [0,1,2,0,2,3]: surface.add_vertex(points[index])
	surface.generate_normals()
	var mesh := surface.commit()
	warning_meshes[key]=mesh
	return mesh

func sync_warning(state: Dictionary, camera_x: float, reduced: bool) -> void:
	if state.is_empty():
		clear_warning()
		return
	if warning.is_empty():
		var back := Node3D.new(); var front := Node3D.new()
		back_world.add_child(back); front_world.add_child(front)
		warning={"back":back,"front":front,"state":{},"meshes":[]}
		for near in [false,true]:
			var parent: Node3D=front if near else back
			warning.meshes.append(_mesh(parent,_warning_mesh(near,true),Color("#ff492c"),0.17))
			warning.meshes.append(_mesh(parent,_warning_mesh(near,false),Color("#ffad4a"),0.8))
	warning.state=state
	var point: Vector2=state.anchor-Vector2(camera_x,0)
	warning.back.position=Vector3(point.x,-point.y,0)
	warning.front.position=Vector3(point.x,-point.y,0)
	var energy: float=state.energy
	for i in range(warning.meshes.size()):
		var node: MeshInstance3D=warning.meshes[i]
		var material: StandardMaterial3D=node.material_override
		material.albedo_color=Color("#ff492c" if i%2==0 else "#ffad48",energy*(0.32 if i%2==0 else 0.98))
	# Progress changes brightness; the footprint never suggests a changing hitbox.
	_update_viewports()

func _shield_hex_mesh() -> ArrayMesh:
	if hex_mesh!=null: return hex_mesh
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for column in range(-2,3):
		for row in range(-4,5):
			var center := Vector2(column*13.5,row*15.6+(7.8 if absi(column)%2 else 0.0))
			for i in range(6):
				var a := center+Vector2.from_angle(i*TAU/6.0)*9.0
				var b := center+Vector2.from_angle((i+1)*TAU/6.0)*9.0
				if Vector2(a.x/34.0,a.y/66.0).length()>0.94 or Vector2(b.x/34.0,b.y/66.0).length()>0.94: continue
				var normal := (b-a).orthogonal().normalized()*0.55
				var points: Array[Vector3]=[]
				for p in [a-normal,a+normal,b+normal,b-normal]:
					var radius: float=Vector2(p.x/34.0,p.y/66.0).length_squared()
					points.append(Vector3(p.x,p.y,29.0-28.0*radius))
				for index in [0,1,2,0,2,3]: surface.add_vertex(points[index])
	surface.generate_normals()
	hex_mesh=surface.commit()
	return hex_mesh

func _material(color: Color, alpha: float=1.0, lit: bool=false) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color=Color(color,alpha)
	material.transparency=BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode=BaseMaterial3D.CULL_DISABLED
	material.shading_mode=BaseMaterial3D.SHADING_MODE_PER_PIXEL if lit else BaseMaterial3D.SHADING_MODE_UNSHADED
	material.roughness=0.32
	if lit:
		material.rim_enabled=true
		material.rim=0.8
		material.rim_tint=0.65
	return material

func _mesh(parent: Node3D, mesh: Mesh, color: Color, alpha: float=1.0, lit: bool=false) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh=mesh
	node.material_override=_material(color,alpha,lit)
	node.set_meta("base_alpha",alpha)
	parent.add_child(node)
	return node

func _ring(parent: Node3D, radius: float, thickness: float, color: Color, alpha: float=1.0) -> MeshInstance3D:
	var torus := TorusMesh.new()
	torus.inner_radius=radius-thickness
	torus.outer_radius=radius+thickness
	torus.rings=40; torus.ring_segments=8
	var node := _mesh(parent,torus,color,alpha)
	node.rotation.x=PI*0.5
	return node

func _shield_mesh() -> ArrayMesh:
	# A convex lens, not a billboard. The rim is 28 world units behind its centre.
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	for band in range(5):
		for segment in range(32):
			var points: Array[Vector3]=[]
			for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var radius: float=(float(band)+corner.x)/5.0
				var angle: float=(float(segment)+corner.y)*TAU/32.0
				points.append(Vector3(34*radius*cos(angle),66*radius*sin(angle),28*(1-radius*radius)))
			for index in [0,1,2,0,2,3]: surface.add_vertex(points[index])
	surface.generate_normals()
	return surface.commit()

func _arc_mesh(start: float, length: float, radius: float) -> ArrayMesh:
	var surface := SurfaceTool.new()
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	var segments := maxi(5,ceili(length*radius/6.0))
	for i in range(segments):
		var a := start+length*float(i)/float(segments)
		var b := start+length*float(i+1)/float(segments)
		var points := [Vector3(cos(a)*(radius-2),sin(a)*(radius-2),-1.5),Vector3(cos(a)*(radius+2),sin(a)*(radius+2),1.5),Vector3(cos(b)*(radius+2),sin(b)*(radius+2),1.5),Vector3(cos(b)*(radius-2),sin(b)*(radius-2),-1.5)]
		for index in [0,1,2,0,2,3]: surface.add_vertex(points[index])
	surface.generate_normals()
	return surface.commit()

func spawn(kind: String, world_anchor: Vector2, follow_id: int=-1, perfect: bool=false, actor_height: float=145.0, enhanced: bool=false) -> void:
	if not is_instance_valid(front_view) or kind not in ["guard","disrupt","recover","revive"]: return
	if events.size()>=MAX_EVENTS:
		var oldest: Dictionary=events.pop_front()
		oldest.back.free(); oldest.front.free()
	var back := Node3D.new()
	var front := Node3D.new()
	back_world.add_child(back); front_world.add_child(front)
	var event := {"kind":kind,"anchor":world_anchor,"follow_id":follow_id,"age":0.0,
		"duration":{"guard":0.62,"disrupt":0.72,"recover":0.85,"revive":1.05}[kind],
		"back":back,"front":front,"pieces":[],"perfect":perfect,"height":actor_height,"enhanced":enhanced and perfect}
	if kind in ["recover","revive"]:
		_build_recovery(event)
	elif kind=="guard":
		var shell := _mesh(front,_shield_mesh(),GOLD,0.46 if event.enhanced else 0.34,true)
		shell.rotation.y=-0.25
		if event.enhanced:
			var hex := _mesh(front,_shield_hex_mesh(),Color("#fff0aa"),0.92)
			hex.rotation.y=shell.rotation.y
			event.hex=hex
			var glow := _ring(front,50,4.5,GOLD,0.22)
			glow.scale=Vector3(0.71,1,1.375)
		var rim := _ring(front,48,2.4 if event.enhanced else 1.6,GOLD)
		rim.scale=Vector3(0.71,1,1.375)
		var halo := _ring(back,49,2.1,Color("#ca913a"))
		halo.scale=Vector3(0.80,1,1.45)
		var pulse := _ring(front,16,1.7,Color("#fff5c5"))
		pulse.position=Vector3(8,0,33)
		event.pulse=pulse
		for i in range(5):
			var diamond := PrismMesh.new()
			diamond.size=Vector3(3,10,3)
			var spark := _mesh(front,diamond,GOLD)
			event.pieces.append({"node":spark,"direction":Vector3(cos(-1.0+i*0.5),sin(-1.0+i*0.5),0.5),"spin":float(i)})
	else:
		var pulse := _ring(front,24,2.2,BLUE)
		pulse.rotation=Vector3(0.65,0.25,0.2)
		event.pulse=pulse
		# Twelve separate, tilted mesh sectors crack apart around the actual cast point.
		for i in range(12):
			var angle := float(i)*TAU/12.0
			var piece := _mesh(back if i<6 else front,_arc_mesh(angle,TAU/15.0,47),VIOLET if i%2 else BLUE)
			piece.rotation=Vector3(0.95,-0.35,0)
			event.pieces.append({"node":piece,"direction":Vector3(cos(angle),sin(angle),sin(angle)*0.5),"spin":-1.0 if i%2 else 1.0})
		var core := SphereMesh.new()
		core.radius=7; core.height=14; core.radial_segments=12; core.rings=6
		event.core=_mesh(front,core,Color("#e5f9ff"))
	events.append(event)
	_update_viewports()
	_animate(event)

func _build_recovery(event: Dictionary) -> void:
	var revival: bool=event.kind=="revive"
	var color: Color=GOLD if revival else MINT
	var radius := 58.0 if revival else 50.0
	# Ground seal split into rear/front halves so it wraps around the actor's feet.
	for half in range(2):
		var parent: Node3D=event.back if half==0 else event.front
		var outer := _mesh(parent,_arc_mesh(half*PI,PI,radius),color,0.8)
		outer.rotation.x=1.24
		var inner := _mesh(parent,_arc_mesh(half*PI,PI,radius-9),MINT,0.42)
		inner.rotation.x=1.24
		for i in range(4):
			var angle := half*PI+(float(i)+0.5)*PI/4.0
			var rune := _mesh(parent,_arc_mesh(angle-0.05,0.10,radius+6),color,0.75)
			rune.rotation.x=1.24
	var rise := _ring(event.back,39,1.2,color)
	rise.rotation.x=0.34
	event.rise=rise
	event.orbs=[]
	for i in range(6):
		var sphere := SphereMesh.new()
		sphere.radius=3.1; sphere.height=6.2; sphere.radial_segments=8; sphere.rings=4
		var mote := _mesh(event.front,sphere,Color("#fff4c9") if revival else Color("#dbffe3"),0.85)
		event.orbs.append({"node":mote,"phase":float(i)*TAU/6.0})
	if revival:
		# A restrained vertical glimmer distinguishes revival without covering the sprite.
		var prism := PrismMesh.new()
		prism.size=Vector3(9,26,6)
		var crest := _mesh(event.back,prism,Color("#fff2bf"),0.7)
		event.crest=crest

func _animate_recovery(event: Dictionary, t: float) -> void:
	var revival: bool=event.kind=="revive"
	var rise: MeshInstance3D=event.rise
	rise.position.y=event.height*(0.36 if reduced_motion else lerpf(0.08,0.68,t))
	rise.scale=Vector3.ONE*(1.0 if reduced_motion else 0.9+0.15*sin(t*PI))
	for orb in event.orbs:
		var angle: float=orb.phase+(0.0 if reduced_motion else t*2.8)
		var radius := 43.0 if not revival else 49.0
		var point := Vector3(cos(angle)*radius,event.height*(0.30+t*0.35)+sin(orb.phase*2)*16,sin(angle)*18)
		if reduced_motion: point.y=event.height*0.45+sin(orb.phase*2)*16
		var desired_parent: Node3D=event.front if point.z>=0 else event.back
		var node: MeshInstance3D=orb.node
		if node.get_parent()!=desired_parent:
			node.get_parent().remove_child(node)
			desired_parent.add_child(node)
		node.position=point
	if event.has("crest"):
		event.crest.position=Vector3(0,event.height*(0.68 if reduced_motion else 0.46+t*0.30),0)

func _fade(node: Node, alpha: float) -> void:
	if node is MeshInstance3D:
		var material: StandardMaterial3D=node.material_override
		var color := material.albedo_color
		color.a=float(node.get_meta("base_alpha",1.0))*alpha
		material.albedo_color=color
	for child in node.get_children(): _fade(child,alpha)

func _animate(event: Dictionary) -> void:
	var t: float=event.age/event.duration
	var fade := clampf((1.0-t)/0.35,0,1)
	_fade(event.back,fade); _fade(event.front,fade)
	var appear := 1.0 if reduced_motion and event.enhanced else 0.78+0.22*clampf(t/0.12,0,1)
	event.back.scale=Vector3.ONE*appear; event.front.scale=Vector3.ONE*appear
	if event.kind in ["recover","revive"]:
		_animate_recovery(event,t)
		return
	var pulse: MeshInstance3D=event.pulse
	pulse.scale=Vector3.ONE*(1.0+(0.5 if reduced_motion else 1.7)*t)
	if reduced_motion and event.enhanced: pulse.scale=Vector3.ONE
	if event.has("core"):
		event.core.scale=Vector3.ONE*maxf(0.01,1.0-t*3.0)
	for piece in event.pieces:
		piece.node.visible=not (reduced_motion and event.enhanced)
		var distance := (10.0 if reduced_motion else 44.0)*maxf(0,t-0.12)
		piece.node.position=piece.direction*distance
		if event.kind=="guard": piece.node.position+=Vector3(17,0,32)
		elif not reduced_motion: piece.node.rotation.z=piece.spin*t*0.7

func tick(dt: float, camera_x: float, actor_anchors: Dictionary) -> void:
	for i in range(events.size()-1,-1,-1):
		var event: Dictionary=events[i]
		event.age+=dt
		if event.age>=event.duration:
			event.back.free(); event.front.free(); events.remove_at(i)
			continue
		if event.follow_id>=0:
			# A dead/removed recipient must not carry a lingering successful-heal halo.
			if not actor_anchors.has(event.follow_id):
				event.back.free(); event.front.free(); events.remove_at(i)
				continue
			var anchors: Dictionary=actor_anchors[event.follow_id]
			event.anchor=anchors.guard if event.kind=="guard" else anchors.foot
		var point: Vector2=event.anchor-Vector2(camera_x,0)
		event.back.position=Vector3(point.x,-point.y,0)
		event.front.position=Vector3(point.x,-point.y,0)
		_animate(event)
	_update_viewports()

func draw_pass(canvas: CanvasItem, front: bool) -> void:
	if events.is_empty() and warning.is_empty() and not external_active and not skills: return
	var view: SubViewport=front_view if front else back_view
	canvas.draw_texture_rect(view.get_texture(),Rect2(Vector2.ZERO,Vector2(SIZE)),false)
