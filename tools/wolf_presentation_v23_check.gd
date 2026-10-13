extends SceneTree
## Live combat integration checks. Uses an isolated profile, never a player save.
const Fighter=preload("res://scripts/fighter.gd")
var b: Node
var count := 0
var failed := false

func _initialize() -> void: call_deferred("run")
func verify(ok: bool, label: String) -> void:
	count+=1
	if not ok: failed=true; printerr("FAIL: ",label)
func frames(n: int) -> void:
	for i in range(n): b._process(1.0/60.0)
func setup(key: String="slam", remaining: float=0.8, boss_wolf: bool=true) -> Dictionary:
	b.reset_game(); b.presentation.enabled=true; b.wolf_fx.enabled=true; b.start_battle()
	if boss_wolf:
		b.road.phase="boss"; b._spawn_boss(); b.presentation.tick(2.0,false)
	else:
		b.road.phase="encounter"; b.road.next_encounter=3; b._spawn_encounter()
	for h in b.heroes: h.timer=999; h.move_speed=0
	var e: Dictionary=b.boss if boss_wolf else b.enemies[0]
	e.pos=Vector2(600,770); e.timer=999; e.move_speed=0; e.special_cd=999
	if not key.is_empty():
		b._begin_threat(e,key); e.anim=e.windup-remaining; e.target=0
	b._sync_wolf_fx(0.0)
	return e
func descendants(node: Node, kind: String="") -> int:
	var result := 1 if kind.is_empty() or node.is_class(kind) else 0
	for child in node.get_children(): result+=descendants(child,kind)
	return result
func render_budget(size: Vector2i, msaa: int, update: int) -> bool:
	for view in [b.response_fx.back_view,b.response_fx.front_view]:
		if view.size!=size or view.msaa_3d!=msaa or view.render_target_update_mode!=update: return false
	return true
func fire_state(node: Node, state: Dictionary, visible_only: bool=false) -> Dictionary:
	# Compare actual rendered geometry and explicit shader clocks, including new
	# layers. Instance IDs remain stable when depth sorting reparents a mesh.
	if node is MeshInstance3D and (not visible_only or node.is_visible_in_tree()):
		var values: Array=[node.get_parent().get_instance_id(),node.global_transform,node.visible]
		var material: Material=node.material_override
		if material is ShaderMaterial:
			for uniform in ["phase_time","opacity","power"]:
				values.append(material.get_shader_parameter(uniform))
		state[node.get_instance_id()]=values
	for child in node.get_children(): fire_state(child,state,visible_only)
	return state
func fire_snapshot(visible_only: bool=false) -> Dictionary:
	var state: Dictionary={}
	fire_state(b.wolf_fx.back,state,visible_only); fire_state(b.wolf_fx.front,state,visible_only)
	return state
func visible_release_kinds() -> Array:
	var kinds: Array=[]
	for item in b.wolf_fx.release_nodes:
		if item.node.is_visible_in_tree() and not item.kind in kinds: kinds.append(item.kind)
	kinds.sort()
	return kinds
func added_flames_visible() -> int:
	var visible_count:=0
	for item in b.wolf_fx.layers.plumes+b.wolf_fx.layers.crown+b.wolf_fx.release_nodes:
		if item.node.is_visible_in_tree(): visible_count+=1
	for node in b.wolf_fx.layers.glow:
		if node.is_visible_in_tree(): visible_count+=1
	return visible_count
func added_geometry_snapshot(release_only: bool=false) -> Dictionary:
	var state: Dictionary={}
	var items: Array=b.wolf_fx.release_nodes if release_only else b.wolf_fx.layers.plumes+b.wolf_fx.layers.crown
	for item in items:
		if item.node.is_visible_in_tree(): state[item.node.get_instance_id()]=item.node.global_transform
	return state
func snapshot() -> Dictionary:
	var units: Array=[]
	for u in b.heroes+b.enemies:
		units.append({"hp":u.hp,"pos":u.pos,"state":u.state,"anim":u.anim,"stun":u.stun,
			"mp":u.mp,"cd":u.cd.duplicate(),"charges":u.get("charges",0),"released":u.released})
	return {"units":units,"camera":b.camera_x,"clock":b.clock,"responses":b.response_stats.duplicate(),
		"history":b.threat_history.duplicate(),"state":b.state}
func outcome(key: String, enabled: bool, response: bool=false) -> Dictionary:
	setup(key,0.5 if response and key=="howl" else 0.12)
	b.wolf_fx.enabled=enabled; b._sync_wolf_fx(0.0)
	if response:
		if key in ["slam","rend"]: b.use_skill(0,1)
		elif key=="howl": b.use_skill(1,1)
		else: b.use_skill(3,0)
	frames(90)
	return snapshot()

func run() -> void:
	var p: Node=root.get_node("Progress")
	p.save_path="user://wolf_presentation_v23_check.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	var e:=setup()
	verify(b.wolf_fx.active and b.wolf_fx.phase=="windup","Fenfang special starts the fire charge before release")
	verify(descendants(b.response_fx,"SubViewport")==2,"wolf VFX reuse the existing two response viewports")
	verify(b.wolf_fx.mesh_count()>0,"wolf presentation contains real cached 3D geometry")
	verify(added_flames_visible()>0,"charging the wolf displays the added fire layers")
	verify(visible_release_kinds().is_empty(),"attack bursts remain hidden until the real release event")
	var initial_meshes: int=b.wolf_fx.mesh_count()
	verify(initial_meshes<=256,"all wolf fire and awakening layers fit the bounded 256-mesh presentation budget")
	var initial_nodes: int=descendants(b.response_fx)
	var phase_time: float=b.wolf_fx.phase_time
	var clock: float=b.clock
	var position: Vector2=e.pos
	var frozen_fire:=fire_snapshot()
	b.paused=true; frames(20); b._sync_wolf_fx(0.0)
	verify(b.wolf_fx.phase_time==phase_time and b.clock==clock and e.pos==position,"pause freezes charge, simulation and logical wolf position")
	verify(fire_snapshot()==frozen_fire,"pause freezes every charge mesh transform and explicit fire shader parameter")
	b.paused=false; b.speed=2; frames(3); b._sync_wolf_fx(0.0)
	verify(absf(b.wolf_fx.phase_time-phase_time-0.1)<0.001,"charge uses the same double-speed clock as its attack")
	verify(absf(b.clock-clock-0.1)<0.001,"wolf presentation does not change x2 combat speed")

	for key in ["slam","howl","pounce","rend"]:
		e=setup(key,0.12)
		var before:=snapshot()
		var phases: Array=[]
		for progress in [0.0,0.35,0.7,0.95]:
			e.anim=e.windup*progress
			var unchanged: Dictionary=e.duplicate(true)
			var motion: Dictionary=b._actor_motion(e)
			var pose: int=b._reaction_frame(e)
			phases.append([motion,pose])
			verify(e==unchanged,"sampling %s at %.2f cannot move or modify the combat unit"%[key,progress])
			verify(pose>=0 and pose<Fighter.atlas.wolf.frames.size(),"%s anticipation selects an existing wolf sprite"%key)
		verify(phases[0]!=phases[3],"%s develops a visible anticipation over its real windup"%key)
		verify(e.pos==before.units.back().pos and b.camera_x==before.camera,"%s visual anticipation leaves world position and camera intact"%key)
		e.anim=e.windup-0.05; b._sync_wolf_fx(0.0); frames(4)
		verify(e.released and b.wolf_fx.active and b.wolf_fx.phase=="release","%s release starts its bounded fire burst at the real damage event"%key)
		var expected_kinds: Array={"slam":["cinder","shockwave"],"howl":["howl"],"pounce":["pounce"],"rend":["cinder","rend"]}[key]
		verify(visible_release_kinds()==expected_kinds,"%s actual damage event selects only its own fire burst"%key)
		var burst_start:=added_geometry_snapshot(true)
		var layer_start:=added_geometry_snapshot()
		frames(12); b._sync_wolf_fx(0.0)
		verify(b.wolf_fx.active and added_geometry_snapshot(true)!=burst_start,"%s distinct release geometry develops while its attack residue is alive"%key)
		verify(added_geometry_snapshot()!=layer_start,"%s added fire plumes keep rising through release"%key)
		frames(120); b._sync_wolf_fx(0.0)
		verify(not b.wolf_fx.active,"%s fire expires after recovery"%key)
		verify(added_flames_visible()==0,"%s expired fire hides all added geometry"%key)
		verify(b.wolf_fx.mesh_count()==initial_meshes,"%s reuses its mesh allocation"%key)

	e=setup("pounce",0.6,false)
	verify(b.wolf_fx.active,"regular wave-three wolf receives the same fire presentation")
	e.kind="skeleton"; b._sync_wolf_fx(0.0)
	verify(not b.wolf_fx.active,"non-wolf enemies cannot retain the wolf charge")
	e=setup("howl",0.6); e.skin="skeleton"; b._sync_wolf_fx(0.0)
	verify(not b.wolf_fx.active,"visual skin determines wolf presentation independently of Boss AI")
	e=setup("howl",0.6); e.kind="necromancer"; e.skin="wolf"; b._sync_wolf_fx(0.0)
	verify(b.wolf_fx.active,"a wolf visual skin receives fire even when its AI kind differs")

	e=setup("slam",0.05); frames(4)
	phase_time=b.wolf_fx.phase_time; clock=b.clock
	var release_strength: float=b.wolf_fx.intensity
	frozen_fire=fire_snapshot()
	b.paused=true; frames(12); b._sync_wolf_fx(0.0)
	verify(b.wolf_fx.phase_time==phase_time and b.wolf_fx.intensity==release_strength and b.clock==clock,"pause freezes the independent release residue")
	verify(fire_snapshot()==frozen_fire,"pause freezes expanding release geometry and shader parameters")
	b.paused=false; b.speed=2; frames(3); b._sync_wolf_fx(0.0)
	verify(absf(b.wolf_fx.phase_time-phase_time-0.1)<0.001 and b.wolf_fx.intensity<release_strength,"release residue expires using the same double-speed clock as combat")

	e=setup("slam",0.2); var hp: int=b._party_hp()
	b.use_skill(0,1); frames(13)
	verify(b.response_stats.perfect==1 and b.presentation.stopped() and b._party_hp()==hp,"Perfect still negates damage and starts the normal whole-frame hold")
	phase_time=b.wolf_fx.phase_time; clock=b.clock; position=e.pos
	var intensity: float=b.wolf_fx.intensity
	frozen_fire=fire_snapshot()
	frames(2); b._sync_wolf_fx(0.0)
	verify(b.wolf_fx.phase_time==phase_time and b.wolf_fx.intensity==intensity and b.clock==clock and e.pos==position,"Perfect hold freezes the wolf fire and combat together")
	verify(fire_snapshot()==frozen_fire,"Perfect hold freezes every fire mesh and shader while the guarded burst remains visible")
	frames(10)
	verify(b.clock>clock,"combat resumes normally after the Perfect hold")

	e=setup("howl",0.6); b.use_skill(1,1); frames(22); b._sync_wolf_fx(0.0)
	verify(b.response_stats.disrupt==1 and not b.wolf_fx.active,"successful Disrupt cancels the charge at the actual skill release")
	frames(100)
	verify(not b.wolf_fx.active,"interrupted charge never produces a delayed release burst")
	e=setup("slam",0.6); b._hurt(e,99999,Color.WHITE); b._sync_wolf_fx(0.0)
	verify(e.hp==0 and not b.wolf_fx.active,"wolf death clears charge geometry immediately")
	e=setup("slam",0.6); b.reset_game()
	verify(not b.wolf_fx.active,"restart clears wolf presentation state")
	verify(b.response_fx.front_view.render_target_update_mode==SubViewport.UPDATE_DISABLED,"restart suspends unused shared 3D rendering")

	p.reduce_motion=true
	e=setup("howl",0.45)
	var calm: Dictionary=b._actor_motion(e)
	verify(calm.angle==0 and calm.scale==Vector2.ONE and calm.get("lift",0)==0 and calm.get("offset",Vector2.ZERO)==Vector2.ZERO,"Reduce Motion keeps wolf body transforms neutral")
	verify(b.wolf_fx.active,"Reduce Motion retains a readable static ground warning")
	verify(added_flames_visible()==0,"Reduce Motion hides the added plumes, fire crown, glow and attack bursts during charge")
	frozen_fire=fire_snapshot(true); e.anim+=0.1; b._sync_wolf_fx(0.0)
	verify(fire_snapshot(true)==frozen_fire,"Reduce Motion keeps the visible warning geometry and shader parameters static during charge")
	e.anim-=0.1; b._sync_wolf_fx(0.0)
	b.use_skill(1,1); frames(25)
	verify(b.response_stats.disrupt==1 and not b.presentation.stopped() and not b.wolf_fx.active,"Reduce Motion preserves interrupt gameplay and cleanup")
	for key in ["slam","howl","pounce","rend"]:
		e=setup(key,0.05); frames(4)
		verify(e.released and b.wolf_fx.active and added_flames_visible()==0,"Reduce Motion preserves %s release with all added flames hidden"%key)
	p.reduce_motion=false

	e=setup("slam",0.6)
	for i in range(40):
		e.stun=0; b.reaction_animations.clear(); b._begin_threat(e,["slam","howl","pounce","rend"][i%4])
		e.anim=e.windup-0.1; b._sync_wolf_fx(0.0)
		b.wolf_fx.release(e.move_key,b._reaction_foot(e),e.height)
		b.wolf_fx.tick(0.2); b.wolf_fx.cancel()
	verify(b.wolf_fx.mesh_count()==initial_meshes and descendants(b.response_fx)==initial_nodes,"repeated attacks and cancellation cannot grow the 3D scene")
	verify(added_flames_visible()==0,"repeated cancellation clears every added fire layer")
	verify(descendants(b.response_fx,"SubViewport")==2,"repeated attacks never allocate additional render targets")
	b.wolf_fx.cancel(); b.response_fx.tick(0.0,b.camera_x,{})
	verify(not b.wolf_fx.active and b.response_fx.front_view.render_target_update_mode==SubViewport.UPDATE_DISABLED,"cancelled fire leaves idle viewports suspended")

	e=setup("slam",0.6); b._sync_boss_effects()
	verify(b.wolf_fx.active and not b.response_fx.warning.is_empty() and descendants(b.response_fx,"SubViewport")==2,"wolf fire and the Boss warning coexist in the same two viewports")
	verify(render_budget(Vector2i(864,960),Viewport.MSAA_2X,SubViewport.UPDATE_ALWAYS),"combined warning and wolf fire retain full resolution and 2X MSAA in both layers")
	var warning_node: Node=b.response_fx.warning.front
	b.wolf_fx.cancel()
	verify(not b.wolf_fx.active and b.response_fx.warning.front==warning_node,"cancelling wolf fire preserves the live Boss warning")
	verify(render_budget(Vector2i(432,480),Viewport.MSAA_DISABLED,SubViewport.UPDATE_ALWAYS),"warning-only rendering returns both viewports to its half-resolution budget")
	b.response_fx.clear_warning()
	verify(render_budget(Vector2i(864,960),Viewport.MSAA_2X,SubViewport.UPDATE_DISABLED),"clearing the final warning suspends both empty viewports")
	b._sync_wolf_fx(0.0)
	verify(b.wolf_fx.active and render_budget(Vector2i(864,960),Viewport.MSAA_2X,SubViewport.UPDATE_ALWAYS),"wolf fire alone restores full rendering in both layers")
	b._sync_boss_effects(); b.response_fx.spawn("recover",Vector2(300,700)); b.response_fx.clear()
	verify(b.response_fx.events.is_empty() and b.response_fx.warning.is_empty() and b.wolf_fx.active and render_budget(Vector2i(864,960),Viewport.MSAA_2X,SubViewport.UPDATE_ALWAYS),"clearing response events and warning leaves active wolf fire rendering")
	b.wolf_fx.cancel()
	verify(render_budget(Vector2i(864,960),Viewport.MSAA_2X,SubViewport.UPDATE_DISABLED),"cancelling the final fire suspends both shared viewports")

	for key in ["slam","howl","pounce","rend"]:
		for response in [false,true]:
			var baseline:=outcome(key,false,response)
			var visual:=outcome(key,true,response)
			verify(visual==baseline,"fire enabled/disabled preserves %s %s damage, responses, charges, timing and positions"%[key,"response" if response else "unanswered"])
	b.queue_free(); await process_frame
	print("WOLF PRESENTATION V23 CHECK: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)
