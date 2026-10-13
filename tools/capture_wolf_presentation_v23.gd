extends SceneTree
## Actual Compatibility-renderer PNG evidence; no gameplay recordings.
var b: Node
var output := "res://previews/v23"
var results: Array[Dictionary]=[]
var failed := false
func _initialize() -> void: call_deferred("run")
func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))
func setup(key: String="slam", progress: float=0.5, regular: bool=false) -> Dictionary:
	b.reset_game(); b.start_battle()
	b.camera_x=1400; b.road.distance=1400; b.road.next_encounter=3; b.road.cleared=3; b.wave=3
	if regular:
		b.road.phase="encounter"; b._spawn_encounter()
	else:
		b.road.phase="boss"; b._spawn_boss(); b.presentation.tick(2.0,false)
	for h in b.heroes:
		h.pos+=Vector2(1400,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0] if regular else b.boss
	e.pos=Vector2(2000,770); e.timer=999; e.move_speed=0; e.special_cd=999
	b._begin_threat(e,key); e.anim=e.windup*progress; e.target=0
	b._sync_wolf_fx(0.0)
	return e
func capture(label: String) -> void:
	var camera: float=b.camera_x
	var positions: Array[Vector2]=[]
	for u in b.heroes+b.enemies: positions.append(u.pos)
	b.queue_redraw()
	for i in range(4):
		await process_frame
		await RenderingServer.frame_post_draw
	var stable: bool=b.camera_x==camera and not b.drawing_world
	for i in range(positions.size()): stable=stable and positions[i]==(b.heroes+b.enemies)[i].pos
	var result:=root.get_texture().get_image().save_png(output.path_join(label+".png"))
	failed=failed or result!=OK or not stable
	results.append({"name":label,"png_result":result,"render_preserves_camera_and_positions":stable,
		"clock":b.clock,"wolf_phase":b.wolf_fx.phase,"wolf_phase_time":b.wolf_fx.phase_time,
		"wolf_active":b.wolf_fx.active,"wolf_intensity":b.wolf_fx.intensity,"wolf_meshes":b.wolf_fx.mesh_count()})
	print("CAPTURE ",label," png=",result," world_restore=",stable," wolf=",b.wolf_fx.phase)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var p: Node=root.get_node("Progress"); p.save_path="user://wolf_presentation_v23_stills.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	setup("slam",0.12); await capture("slam_charge_early")
	setup("slam",0.62); await capture("slam_charge_rising")
	setup("slam",0.94); await capture("slam_charge_peak")
	var e:=setup("slam",0.995); advance(0.08); await capture("slam_release")
	setup("slam",0.995); advance(0.25); await capture("slam_fire_shockwave")
	for key in ["howl","pounce","rend"]:
		setup(key,0.9); await capture(key+"_charge")
		setup(key,0.995); advance(0.1); await capture(key+"_release")
		setup(key,0.995); advance(0.25); await capture(key+"_fire_release_late")
	e=setup("howl",0.94); e.enraged=true; b._sync_wolf_fx(0.0); await capture("enraged_fire_plumes")
	setup("pounce",0.9,true); await capture("regular_wolf_charge")
	e=setup("howl",0.65); b.use_skill(1,1); advance(0.36); await capture("disrupt_cancels_fire")
	e=setup("slam",0.99); e.anim=e.windup-0.15; b.use_skill(0,1); advance(0.17); await capture("perfect_guard_fire")
	p.reduce_motion=true; setup("howl",0.9); await capture("reduced_motion_ground_warning")
	setup("slam",0.995); advance(0.25); await capture("reduced_motion_release_warning")
	p.reduce_motion=false; setup("slam",0.8); b.paused=true; await capture("paused_charge")
	var file:=FileAccess.open(output.path_join("capture_results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"captures":results},"\t")+"\n"); file.close()
	b.queue_free(); await process_frame
	quit(1 if failed else 0)
