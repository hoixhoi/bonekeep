extends SceneTree
## Real Compatibility-renderer PNGs and same-scene timing observations.
var b: Node
var output := "res://previews/v21"
var results: Array[Dictionary]=[]
var failed := false
func _initialize() -> void: call_deferred("run")
func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))
func setup() -> void:
	b.reset_game(); b.boss_effects.enabled=true; b.start_battle()
	b.camera_x=1400; b.road.distance=1400; b.road.phase="boss"; b.road.next_encounter=3; b.road.cleared=3; b.wave=3
	b._spawn_boss(); b.presentation.tick(2,false)
	for h in b.heroes: h.pos+=Vector2(1570,0); h.timer=999; h.move_speed=0
	b.boss.pos=Vector2(2070,718); b.boss.timer=999; b.boss.move_speed=0; b.boss.special_cd=999
func threat(left: float) -> void:
	b._begin_threat(b.boss,"slam"); b.boss.anim=b.boss.windup-left; b.boss.target=0
func capture(label: String) -> void:
	var camera: float=b.camera_x
	var positions: Array[Vector2]=[]
	for u in b.heroes+b.enemies: positions.append(u.pos)
	b.queue_redraw()
	for i in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	var stable: bool=b.camera_x==camera and not b.drawing_world
	for i in range(positions.size()): stable=stable and positions[i]==(b.heroes+b.enemies)[i].pos
	var result:=root.get_texture().get_image().save_png(output.path_join(label+".png"))
	failed=failed or result!=OK or not stable
	results.append({"name":label,"png_result":result,"render_preserves_camera_and_positions":stable,
		"clock":b.clock,"warning":not b.boss_vfx_warning.is_empty(),"enraged":b.boss_effects.enraged,"burst":b.boss_effects.burst,
		"response_3d_events":b.response_fx.events.size(),"response_2d_events":b.response_particles.events.size()})
	print("CAPTURE ",label," png=",result," world_restore=",stable)
func timing(enabled: bool) -> Dictionary:
	b.boss_effects.enabled=enabled
	b.queue_redraw()
	for i in range(6):
		await process_frame; await RenderingServer.frame_post_draw
	var samples: Array[float]=[]
	for i in range(30):
		var begin := Time.get_ticks_usec()
		b.queue_redraw(); await process_frame; await RenderingServer.frame_post_draw
		samples.append((Time.get_ticks_usec()-begin)/1000.0)
	samples.sort()
	return {"v21_enabled":enabled,"samples":samples.size(),"median_frame_ms":samples[15],"p95_frame_ms":samples[28],
		"viewport_count":b.response_fx.get_child_count(),"world_nodes":b.response_fx.front_world.get_child_count()+b.response_fx.back_world.get_child_count(),
		"response_3d_events":b.response_fx.events.size(),"response_2d_events":b.response_particles.events.size(),"crack_cache":b.boss_effects.crack_textures.size()}
func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var p: Node=root.get_node("Progress"); p.save_path="user://v21_stills.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	setup(); threat(1.0); await capture("warning_prepare")
	b.boss.anim=b.boss.windup-0.5; await capture("warning_now")
	b.heroes[0].charges=0; await capture("guard_unavailable")
	b.paused=true; await capture("warning_paused"); b.paused=false
	setup(); threat(0.15); b.use_skill(0,1); advance(0.17); await capture("perfect_guard_contact")
	advance(0.18); await capture("perfect_guard_shockwave")
	setup(); b.boss.hp=1600; b.boss.special_cd=0; b.threat_gap=0
	advance(0.3); await capture("enrage_awakening")
	advance(0.7); await capture("enrage_persistent")
	b._hurt(b.boss,99999,Color.WHITE); advance(0.4); await capture("boss_death_clear")
	p.reduce_motion=true
	setup(); threat(0.5); await capture("reduced_motion_warning")
	setup(); threat(0.15); b.use_skill(0,1); advance(0.17); await capture("reduced_motion_perfect")
	setup(); b.boss.hp=1600; b.boss.special_cd=0; b.threat_gap=0; advance(0.3); await capture("reduced_motion_enrage")
	p.reduce_motion=false
	setup(); threat(0.5)
	var profiles: Array[Dictionary]=[]
	profiles.append(await timing(false)); profiles.append(await timing(true))
	setup(); b.boss.enraged=true; b.boss.hp=1600
	profiles.append(await timing(false)); profiles.append(await timing(true))
	var file:=FileAccess.open(output.path_join("capture_results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"engine":Engine.get_version_info(),"captures":results,"desktop_frame_observations":profiles},"\t")+"\n"); file.close()
	b.queue_free(); await process_frame
	quit(1 if failed else 0)
