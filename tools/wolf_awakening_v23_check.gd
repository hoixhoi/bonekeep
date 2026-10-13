extends SceneTree
## Actual 40% enrage events, separate presentation/combat clocks, and natural-run parity.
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
func setup(regular: bool=false) -> Dictionary:
	b.reset_game(); b.presentation.enabled=true; b.wolf_fx.enabled=true
	b.wolf_fx.awakening.enabled=true; b.boss_effects.enabled=true; b.start_battle()
	if regular:
		b.road.phase="encounter"; b.road.next_encounter=3; b._spawn_encounter()
	else:
		b.road.phase="boss"; b._spawn_boss(); b.presentation.tick(2.0,false)
	for h in b.heroes: h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0] if regular else b.boss
	e.pos=Vector2(600,770); e.timer=999; e.move_speed=0; e.special_cd=999
	e.state="idle"; e.anim=0; e.enraged=false
	b._sync_boss_effects(); b._sync_wolf_fx(0.0)
	return e
func awaken(e: Dictionary) -> void:
	# Use the gameplay threshold handler; never manufacture an enrage shot.
	e.hp=ceili(e.max_hp*0.4)-1
	b._try_enemy_special(e,200,0.0); b._sync_boss_effects()
func descendants(node: Node, kind: String="") -> int:
	var result := 1 if kind.is_empty() or node.is_class(kind) else 0
	for child in node.get_children(): result+=descendants(child,kind)
	return result
func geometry(node: Node, state: Dictionary, visible_only: bool=false) -> Dictionary:
	if node is MeshInstance3D and (not visible_only or node.is_visible_in_tree()):
		var values: Array=[node.get_parent().get_instance_id(),node.global_transform,node.visible]
		var material: Material=node.material_override
		if material is ShaderMaterial:
			for uniform in material.shader.get_shader_uniform_list():
				values.append(material.get_shader_parameter(uniform.name))
		state[node.get_instance_id()]=values
	for child in node.get_children(): geometry(child,state,visible_only)
	return state
func awakening_state(visible_only: bool=false) -> Dictionary:
	var result: Dictionary={}
	geometry(b.wolf_fx.awakening.back,result,visible_only)
	geometry(b.wolf_fx.awakening.front,result,visible_only)
	return result
func worlds_active() -> bool:
	for view in [b.response_fx.back_view,b.response_fx.front_view]:
		if view.render_target_update_mode!=SubViewport.UPDATE_ALWAYS or view.size!=Vector2i(864,960): return false
	return true
func quiet_worlds() -> bool:
	for view in [b.response_fx.back_view,b.response_fx.front_view]:
		if view.render_target_update_mode!=SubViewport.UPDATE_DISABLED: return false
	return true
func full_run(enabled: bool) -> Dictionary:
	b.reset_game(); b.presentation.enabled=true; b.wolf_fx.enabled=enabled
	b.wolf_fx.awakening.enabled=true; b.start_battle(); b.auto_mode=true
	var coins: int=b.coins
	var wall_frames := 0
	var reached_enrage := false
	var observed_awakening := false
	while b.state in ["battle","finishing"] and wall_frames<21600:
		b._process(1.0/60.0); wall_frames+=1
		if not b.boss.is_empty() and b.boss.enraged:
			reached_enrage=true
			observed_awakening=observed_awakening or b.wolf_fx.awakening.active
	var result: Dictionary={"state":b.state,"hp":b._party_hp(),"responses":b.response_stats.duplicate(),
		"threats":b.threat_history.duplicate(),"battle_seconds":b.battle_time,"stars":b.run_stars,
		"earned_coins":b.coins-coins,"wall_frames":wall_frames,"reached_enrage":reached_enrage}
	verify(observed_awakening==enabled,"natural run displays awakening exactly when wolf VFX are enabled")
	return result

func run() -> void:
	var p: Node=root.get_node("Progress")
	p.save_path="user://wolf_awakening_v23_check.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	var e:=setup()
	verify(not b.wolf_fx.awakening.active and awakening_state(true).is_empty(),"healthy Fenfang has no awakening geometry")
	e.hp=ceili(e.max_hp*0.4); b._try_enemy_special(e,200,0.0); b._sync_boss_effects()
	verify(not e.enraged and not b.wolf_fx.awakening.active,"the exact 40% boundary does not awaken early")
	var rate: float=e.rate
	awaken(e)
	verify(e.enraged and is_equal_approx(e.rate,rate*0.85),"crossing the real HP threshold retains the existing one-time enrage rate")
	verify(b.presentation.shot.kind=="enrage" and b.wolf_fx.awakening.active and b.wolf_fx.awakening.burst==0,"the actual enrage event starts the 3D ignition")
	verify(descendants(b.response_fx,"SubViewport")==2 and worlds_active(),"awakening alone reuses the two full-quality response viewports")
	var initial_meshes: int=b.wolf_fx.mesh_count()
	var initial_nodes: int=descendants(b.response_fx)
	verify(initial_meshes<=256 and b.wolf_fx.awakening.mesh_count()>0,"awakening uses cached real 3D geometry within the total 256-mesh limit")
	var clock: float=b.clock
	var aura_age: float=b.boss_effects.age
	var position: Vector2=e.pos
	var initial_actor: Dictionary=e.duplicate(true)
	var ignition:=awakening_state()
	var ignition_pose: int=b._reaction_frame(e)
	var ignition_motion: Dictionary=b._actor_motion(e)
	verify(e==initial_actor,"sampling the awakening pose cannot mutate the combat actor")
	frames(18)
	verify(b.clock==clock and b.boss_effects.age==aura_age and e.pos==position and e.anim==initial_actor.anim,"awakening holds combat, aura age and actor position for the existing cinematic")
	verify(absf(b.wolf_fx.awakening.phase_time-0.3)<0.001 and b.wolf_fx.awakening.burst>0.3,"ignition develops using the supplied real-time shot clock")
	verify(awakening_state()!=ignition and not awakening_state(true).is_empty(),"roar visibly develops its cached 3D geometry from ignition")
	verify(b._reaction_frame(e)!=ignition_pose or b._actor_motion(e)!=ignition_motion,"the threshold cinematic develops from crouch into the awakening roar")
	verify(b._reaction_frame(e)>=0 and b._reaction_frame(e)<Fighter.atlas.wolf.frames.size(),"awakening only selects poses from the existing wolf atlas")
	var frozen:=awakening_state()
	var burst: float=b.wolf_fx.awakening.burst
	var phase_time: float=b.wolf_fx.awakening.phase_time
	b.paused=true; frames(20); b._sync_boss_effects()
	verify(awakening_state()==frozen and b.wolf_fx.awakening.burst==burst and b.clock==clock,"pause freezes awakening meshes, shader parameters and the cutscene")
	b.paused=false; b.speed=2; frames(6)
	verify(absf(b.wolf_fx.awakening.phase_time-phase_time-0.1)<0.001 and absf(b.wolf_fx.awakening.burst-burst-0.1/0.85)<0.001,"x2 retains the existing real-time awakening duration")
	frames(18)
	verify(b.wolf_fx.awakening.burst>0.75 and awakening_state()!=frozen,"late awakening expands into the outward energy sweep")
	frames(12)
	verify(b.presentation.shot.is_empty() and b.wolf_fx.awakening.burst<0 and b.wolf_fx.awakening.active,"the one-time burst ends while the awakened aura persists")
	verify(b._awakening_progress(e)<0,"the cinematic pose ends when normal combat resumes")
	phase_time=b.wolf_fx.awakening.phase_time; aura_age=b.boss_effects.age; clock=b.clock
	frames(3)
	verify(absf(b.wolf_fx.awakening.phase_time-phase_time-0.1)<0.001 and absf(b.boss_effects.age-aura_age-0.1)<0.001 and absf(b.clock-clock-0.1)<0.001,"persistent aura follows the same x2 combat clock as the existing Boss effects")
	frozen=awakening_state(); b.paused=true; frames(10); b._sync_boss_effects()
	verify(awakening_state()==frozen,"pause also freezes every persistent aura mesh and shader")
	b.paused=false; b.presentation.begin("enrage",e.id); b._sync_boss_effects()
	verify(b.presentation.shot.is_empty() and b.wolf_fx.awakening.burst<0,"the same Boss cannot replay its awakening burst")
	var aura_nodes:=awakening_state().keys()
	b._begin_threat(e,"slam"); e.anim=e.windup-0.6; b._sync_wolf_fx(0.0); b._sync_boss_effects()
	verify(b.wolf_fx.active and b.wolf_fx.awakening.active and not b.response_fx.warning.is_empty() and worlds_active(),"awakened aura, attack fire and the Guard warning coexist")
	b.wolf_fx.cancel()
	verify(b.wolf_fx.awakening.active and worlds_active(),"cancelling a special's orange fire preserves the awakened aura")
	b.response_fx.clear()
	verify(b.wolf_fx.awakening.active and worlds_active(),"clearing response events and warnings leaves awakening rendering active")
	verify(awakening_state().keys()==aura_nodes,"coexisting effects reuse the same awakening mesh instances")
	b.speed=1; e.anim=e.windup-0.2; b._sync_wolf_fx(0.0); b._sync_boss_effects()
	var hp: int=b._party_hp(); b.use_skill(0,1); frames(13)
	verify(b.response_stats.perfect==1 and b._party_hp()==hp and b.presentation.stopped(),"awakened Slam retains the actual Perfect Guard result and hold")
	frozen=awakening_state(); phase_time=b.wolf_fx.awakening.phase_time; clock=b.clock
	frames(2); b._sync_boss_effects()
	verify(awakening_state()==frozen and b.wolf_fx.awakening.phase_time==phase_time and b.clock==clock,"Perfect hold freezes the awakened aura with the complete battle frame")

	p.reduce_motion=true; e=setup(); awaken(e); frames(12)
	verify(b.wolf_fx.awakening.active and awakening_state(true).size()==12,"Reduce Motion retains only static cracks and ground glow")
	var calm: Dictionary=b._actor_motion(e)
	verify(calm.angle==0 and calm.scale==Vector2.ONE and calm.get("lift",0)==0 and calm.get("offset",Vector2.ZERO)==Vector2.ZERO and calm.get("bend",0)==0,"Reduce Motion keeps the awakening body neutral")
	frozen=awakening_state(true); frames(12); b._sync_boss_effects()
	verify(awakening_state(true)==frozen,"Reduce Motion keeps all visible awakening geometry and shader uniforms static")
	frames(40); frozen=awakening_state(true); frames(12)
	verify(awakening_state(true)==frozen and b.wolf_fx.awakening.burst<0,"the reduced persistent aura also stays static after the cinematic")
	p.reduce_motion=false

	e=setup(true); awaken(e)
	verify(not e.enraged and not b.wolf_fx.awakening.active,"ordinary wolves do not gain a new gameplay awakening threshold")
	e.enraged=true; b._sync_boss_effects()
	verify(not b.wolf_fx.awakening.active,"ordinary attack wolves cannot acquire the Boss-only awakening aura")
	e=setup(); e.skin="skeleton"; awaken(e)
	verify(e.enraged and not b.wolf_fx.awakening.active,"non-wolf Boss skins do not display wolf awakening geometry")
	e=setup(); e.kind="necromancer"; e.skin="wolf"; awaken(e)
	verify(b.wolf_fx.awakening.active,"the Boss visual wolf skin determines awakening scope independently of AI kind")
	b.wolf_fx.enabled=false; b._sync_boss_effects()
	verify(not b.wolf_fx.awakening.active and awakening_state(true).is_empty(),"disabling wolf presentation clears its awakening geometry")
	e=setup(); awaken(e); b.wolf_fx.awakening.enabled=false; b._sync_boss_effects()
	verify(not b.wolf_fx.awakening.active,"the awakening layer can be disabled without affecting the existing enrage event")
	e=setup(); awaken(e); frames(20); b._hurt(e,99999,Color.WHITE)
	verify(e.hp==0 and not b.wolf_fx.awakening.active and awakening_state(true).is_empty(),"actual Boss death immediately clears awakening during the roar")
	verify(b.presentation.shot.kind=="defeat","death retains priority over the existing awakening cinematic")
	e=setup(); awaken(e); b.state="lost"; b._sync_boss_effects()
	verify(not b.wolf_fx.awakening.active and quiet_worlds(),"loss/results clear awakening and suspend empty shared viewports")
	for i in range(12):
		e=setup(); awaken(e); frames(2); b.reset_game()
	verify(not b.wolf_fx.awakening.active and awakening_state(true).is_empty() and quiet_worlds(),"restart clears awakening state and hides all cached geometry")
	verify(b.wolf_fx.mesh_count()==initial_meshes and descendants(b.response_fx)==initial_nodes,"repeated real awakening/reset events cannot grow the cached 3D scene")
	verify(descendants(b.response_fx,"SubViewport")==2,"repeated awakenings never allocate extra render targets")
	var baseline:=full_run(false)
	var enhanced:=full_run(true)
	print("AWAKENING NATURAL RUN: ",JSON.stringify(enhanced))
	verify(enhanced.reached_enrage and enhanced.state=="won","the natural Auto run reaches the real awakening threshold and wins")
	verify(enhanced==baseline,"awakening enabled/disabled preserves natural HP, cycle, timing, responses, stars and earned coins")
	verify(not b.wolf_fx.awakening.active,"natural stage completion leaves no persistent awakening")
	b.queue_free(); await process_frame
	print("WOLF AWAKENING V23 CHECK: ","FAIL" if failed else "PASS"," (",count," assertions)")
	quit(1 if failed else 0)
