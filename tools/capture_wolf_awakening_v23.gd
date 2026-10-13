extends SceneTree
## Actual awakening threshold and Compatibility-renderer PNGs; no gameplay video.
var b: Node
var output := "res://previews/v23/awakening"
var results: Array[Dictionary]=[]
var failed := false
func _initialize() -> void: call_deferred("run")
func frames(n: int) -> void:
	for i in range(n): b._process(1.0/60.0)
func setup() -> Dictionary:
	b.reset_game(); b.presentation.enabled=true; b.wolf_fx.enabled=true
	b.wolf_fx.awakening.enabled=true; b.start_battle()
	b.camera_x=1400; b.road.distance=1400; b.road.next_encounter=3; b.road.cleared=3; b.wave=3
	b.road.phase="boss"; b._spawn_boss(); b.presentation.tick(2.0,false)
	for h in b.heroes:
		h.pos+=Vector2(1400,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.boss
	e.pos=Vector2(2000,770); e.timer=999; e.move_speed=0; e.special_cd=999
	e.state="idle"; e.anim=0; e.enraged=false; e.hp=ceili(e.max_hp*0.4)-1
	b._try_enemy_special(e,200,0.0); b._sync_boss_effects()
	return e
func capture(label: String, expected_active: bool=true) -> void:
	var camera: float=b.camera_x
	var positions: Array[Vector2]=[]
	for u in b.heroes+b.enemies: positions.append(u.pos)
	b.queue_redraw()
	for i in range(4):
		await process_frame
		await RenderingServer.frame_post_draw
	var stable: bool=b.camera_x==camera and not b.drawing_world
	for i in range(positions.size()): stable=stable and positions[i]==(b.heroes+b.enemies)[i].pos
	var anchor_stable := true
	if b.wolf_fx.awakening.active:
		var expected: Vector2=b._reaction_foot(b.boss)-Vector2(b.presentation.camera_offset(),0)
		var actual: Vector3=b.wolf_fx.awakening.back.position
		anchor_stable=Vector2(actual.x,-actual.y).is_equal_approx(expected)
	var result:=root.get_texture().get_image().save_png(output.path_join(label+".png"))
	var expected_state: bool=b.wolf_fx.awakening.active==expected_active and b.boss.enraged
	failed=failed or result!=OK or not stable or not expected_state or not anchor_stable
	results.append({"name":label,"png_result":result,"render_preserves_camera_and_positions":stable,
		"awakening_follows_render_camera":anchor_stable,
		"clock":b.clock,"enraged":b.boss.enraged,"awakening_active":b.wolf_fx.awakening.active,
		"awakening_burst":b.wolf_fx.awakening.burst,"awakening_phase_time":b.wolf_fx.awakening.phase_time,
		"wolf_meshes":b.wolf_fx.mesh_count(),"reduced_motion":root.get_node("Progress").reduce_motion,
		"expected_awakening_state":expected_state})
	print("CAPTURE ",label," png=",result," world_restore=",stable," render_anchor=",anchor_stable," awakening=",b.wolf_fx.awakening.burst)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var p: Node=root.get_node("Progress")
	p.save_path="user://wolf_awakening_v23_stills.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	var e:=setup(); frames(8); await capture("awakening_ignition")
	frames(16); await capture("awakening_roar")
	frames(19); await capture("awakening_outward_sweep")
	frames(23); await capture("awakened_persistent_aura")
	b._begin_threat(e,"slam"); e.anim=e.windup*0.8; b._sync_wolf_fx(0.0); b._sync_boss_effects()
	await capture("awakened_slam_warning")
	e=setup(); frames(24); b.paused=true; frames(20); await capture("paused_awakening")
	p.reduce_motion=true; e=setup(); frames(24); await capture("reduced_motion_awakening")
	p.reduce_motion=false; e=setup(); frames(24); b._hurt(e,99999,Color.WHITE); frames(10)
	await capture("defeat_clears_awakening",false)
	var file:=FileAccess.open(output.path_join("capture_results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"captures":results},"\t")+"\n"); file.close()
	b.queue_free(); await process_frame
	quit(1 if failed else 0)
