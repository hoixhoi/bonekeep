extends SceneTree
## PNG-only renderer evidence for v19. Isolated profile; no gameplay video.
var b: Node
var output := "res://previews/v19"
var records: Array[Dictionary]=[]
var failed := false
func _initialize() -> void: call_deferred("run")
func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))
func setup(key: String="") -> void:
	b.reset_game(); b.start_battle()
	b.camera_x=280; b.road.distance=280; b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.pos+=Vector2(350,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(905,718); e.timer=999; e.move_speed=0; e.special_cd=999
	if key=="howl": e.kind="necromancer"; e.height=178
	if key=="pounce": e.kind="wolf"; e.height=143
	if not key.is_empty():
		b._begin_threat(e,key); e.anim=e.windup-(0.5 if key=="howl" else 0.1); e.target=0
func capture(label: String) -> void:
	b.queue_redraw()
	for i in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	var result:=root.get_texture().get_image().save_png(output.path_join(label+".png"))
	failed=failed or result!=OK
	records.append({"name":label,"png_result":result,"clock":b.clock,"effects_3d":b.response_fx.events.size(),"effects_2d":b.response_particles.events.size()})
	print("CAPTURE ",label,": ",result)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	var p=root.get_node("Progress"); p.save_path="user://v19_stills.cfg"; p.reduce_motion=false
	b=load("res://scenes/reaction_test.tscn").instantiate(); root.add_child(b); b.set_process(false)
	setup("pounce"); b.use_skill(3,0); advance(0.25); await capture("sidestep_wind_whiff")
	setup(); b.heroes[0].hp=100; b.use_skill(2,0); advance(0.46); await capture("recover_seal")
	setup(); b.heroes[0].hp=1; b._hurt(b.heroes[0],20,Color.WHITE); advance(0.3)
	b.use_skill(2,0); advance(0.43); await capture("revive_rising")
	advance(0.35); await capture("revive_standing")
	setup("slam"); advance(0.34); await capture("failed_landing_dust")
	setup("howl"); b.use_skill(1,1); advance(0.41); await capture("disrupt_monster_landing")
	setup(); b.heroes[0].hp=100; b.use_skill(2,0); advance(0.25)
	var e: Dictionary=b.enemies[0]; b._begin_threat(e,"pounce"); e.anim=e.windup-0.05; e.target=0
	b.use_skill(3,0); advance(0.2); await capture("recover_and_sidestep")
	p.reduce_motion=true; setup(); b.heroes[0].hp=100; b.use_skill(2,0); advance(0.4); await capture("reduce_motion_recover")
	var file=FileAccess.open(output.path_join("capture_results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"captures":records},"\t")+"\n"); file.close()
	b.queue_free(); await process_frame
	quit(1 if failed else 0)
