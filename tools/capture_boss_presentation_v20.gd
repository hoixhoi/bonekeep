extends SceneTree
## Real renderer stills only, with the live v20 clock and isolated profile.
var b: Node
var output := "res://previews/v20"
var results: Array[Dictionary]=[]
var failed := false
func _initialize() -> void: call_deferred("run")
func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))
func setup() -> void:
	b.reset_game(); b.start_battle()
	b.camera_x=1400; b.road.distance=1400; b.road.phase="boss"; b.road.next_encounter=3; b.road.cleared=3; b.wave=3
	b._spawn_boss()
	for h in b.heroes:
		h.pos+=Vector2(1570,0); h.timer=999; h.move_speed=0
	b.boss.pos=Vector2(2070,718); b.boss.timer=999; b.boss.move_speed=0; b.boss.special_cd=999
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
	results.append({"name":label,"png_result":result,"render_preserves_camera_and_positions":stable,"clock":b.clock,"shot":b.presentation.shot.duplicate(),"shake":b.presentation.camera_offset()})
	print("CAPTURE ",label," png=",result," world_restore=",stable)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var p: Node=root.get_node("Progress"); p.save_path="user://v20_stills.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	setup(); b.boss.pos=Vector2(2440,745); advance(0.35); await capture("boss_arrival")
	b.paused=true; await capture("arrival_paused"); b.paused=false
	setup(); b.presentation.tick(2,false); b.boss.hp=1600; b.boss.special_cd=0; b.threat_gap=0
	advance(0.3); await capture("boss_enrage")
	for key in ["slam","howl","pounce","rend"]:
		setup(); b.presentation.tick(2,false); b.boss.enraged=true
		b._begin_threat(b.boss,key); b.boss.anim=b.boss.windup-0.5
		await capture("boss_windup_"+key)
	setup(); b.presentation.tick(2,false)
	b._begin_threat(b.boss,"slam"); b.boss.anim=b.boss.windup-0.15; b.boss.target=0
	b.use_skill(0,1); advance(0.17); await capture("perfect_guard_hold")
	setup(); b.presentation.tick(2,false); b._hurt(b.boss,99999,Color.WHITE)
	advance(0.42); await capture("boss_defeated")
	advance(0.95); await capture("stage_result")
	p.reduce_motion=true; setup(); b.boss.pos=Vector2(2440,745); advance(0.35); await capture("reduced_motion_arrival")
	b.boss.pos=Vector2(2070,718)
	b.presentation.tick(2,true); b.boss.hp=1600; b.boss.special_cd=0; b.threat_gap=0
	advance(0.3); await capture("reduced_motion_enrage")
	var file:=FileAccess.open(output.path_join("capture_results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"captures":results},"\t")+"\n"); file.close()
	b.queue_free(); await process_frame
	quit(1 if failed else 0)
