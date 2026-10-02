extends SceneTree
## Deterministic renderer inspection. PNG stills only; no video.
var b: Node
var output := "res://previews/v18"
func _initialize() -> void: call_deferred("run")
func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))
func setup(key: String) -> void:
	b.reset_game(); b.start_battle()
	b.camera_x=280; b.road.distance=280; b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.pos+=Vector2(280,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(835,718); e.timer=999; e.move_speed=0; e.special_cd=999
	if key=="howl": e.kind="necromancer"; e.height=178
	if key=="pounce": e.kind="wolf"; e.height=143
	b._begin_threat(e,key); e.anim=e.windup-(0.5 if key=="howl" else 0.1); e.target=0
func capture(label: String) -> void:
	b.queue_redraw()
	for i in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	var picture=root.get_texture().get_image()
	var result:=picture.save_png(output.path_join(label+".png"))
	print("CAPTURE ",label,": ",result)
	if result!=OK: quit(1)
func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output))
	root.get_node("Progress").save_path="user://v18_stills.cfg"
	b=load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(b); b.set_process(false)
	setup("slam"); b.use_skill(0,1); advance(0.23); await capture("guard_contact")
	setup("howl"); b.use_skill(1,1); advance(0.23); await capture("disrupt_shatter")
	advance(0.2); await capture("disrupt_landing")
	setup("slam"); advance(0.38); await capture("failed_landing")
	advance(0.44); await capture("standing_at_landing")
	setup("pounce"); b.use_skill(3,0); advance(0.28); await capture("party_sidestep")
	b.queue_free(); quit()
