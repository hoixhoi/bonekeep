extends SceneTree
## Deterministic still captures, not a gameplay video. Render with OpenGL compatibility.
var b: Node
var output_dir := "res://previews/v13"
var failed := false

func _initialize() -> void: call_deferred("run")

func capture(name: String) -> void:
	b.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var error=root.get_texture().get_image().save_png(output_dir.path_join(name+".png"))
	failed=failed or error!=OK
	print("CAPTURE ",name," result=",error)

func advance(seconds: float) -> void:
	for i in range(ceili(seconds*60)):
		b._process(minf(1.0/60.0,seconds-i/60.0))

func setup(key: String="slam", left: float=0.2) -> Dictionary:
	b.reset_game(); b.start_battle()
	b.road.distance=280; b.camera_x=280
	b.road.phase="encounter"; b.road.next_encounter=1; b._spawn_encounter()
	for h in b.heroes:
		h.pos+=Vector2(280,0); h.timer=999; h.move_speed=0
	var e: Dictionary=b.enemies[0]
	e.pos=Vector2(855,718); e.timer=999; e.move_speed=0; e.special_cd=999
	if key=="howl": e.kind="necromancer"; e.height=178
	if key=="pounce": e.kind="wolf"; e.height=143
	b._begin_threat(e,key); e.anim=e.windup-left; e.target=0
	return e

func run() -> void:
	var args=OS.get_cmdline_user_args()
	if not args.is_empty(): output_dir=args[0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
	var p=root.get_node("Progress"); p.save_path="user://capture_response_animations.cfg"
	b=load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(b); b.set_process(false)
	await capture("v13_briefing")
	setup("slam",1.5); await capture("v13_prepare_right_buttons")
	setup(); await capture("v13_now_right_guard")
	b.use_skill(0,1); advance(0.23); await capture("v13_guard_stun")
	advance(1.5); await capture("v13_guard_recovered")
	setup("howl",0.5); await capture("v13_disrupt_before")
	b.use_skill(1,1); advance(0.18); await capture("v13_disrupt_hit")
	advance(0.23); await capture("v13_disrupt_down")
	advance(0.84); await capture("v13_disrupt_standing_up")
	advance(0.4); await capture("v13_disrupt_recovered")
	setup("pounce",0.05); await capture("v13_evade_before")
	b.use_skill(3,0); advance(0.28); await capture("v13_evade_step_back")
	advance(0.5); await capture("v13_evade_return")
	setup("slam",0.05); await capture("v13_fail_before")
	advance(0.08); await capture("v13_fail_hit")
	advance(0.22); await capture("v13_fail_down")
	advance(0.34); await capture("v13_fail_standing_up")
	advance(0.2); await capture("v13_fail_recovered")
	setup("howl",0.05); b.use_skill(3,0); advance(0.3)
	await capture("v13_wrong_response_party_down")
	var edge: Dictionary=setup("howl",0.5)
	edge.pos=Vector2(1050,718); b.heroes[1].pos=Vector2(490,637)
	b.use_skill(1,1); advance(0.4); await capture("v13_right_edge_disrupt")
	setup("pounce",0.05); b.heroes[0].hp=100
	b.use_skill(2,0); b.use_skill(3,0); advance(0.3)
	await capture("v13_evade_preserves_recover")
	setup("slam",0.05); b.heroes[0].hp=1; advance(0.3)
	await capture("v13_fatal_fail_body")
	b.use_skill(2,0); advance(0.18); await capture("v13_revive_body_position")
	advance(0.25); await capture("v13_revive_return")
	advance(0.5); await capture("v13_revive_complete")
	var e: Dictionary=setup("slam",0.05)
	b.use_skill(0,1); advance(0.08); b._hurt(e,9999,Color.WHITE); advance(0.3)
	await capture("v13_death_during_stun")
	setup("pounce",0.05); b.use_skill(3,0); advance(0.08)
	b._hurt(b.heroes[0],9999,Color.WHITE); advance(0.3)
	await capture("v13_death_during_evade")
	setup(); b.road.phase="boss"; b._spawn_boss()
	b.boss.pos=Vector2(875,746); b.boss.timer=999; b.boss.move_speed=0; b.boss.special_cd=999
	b._begin_threat(b.boss,"howl"); b.boss.anim=b.boss.windup-0.5
	b.use_skill(1,1); advance(0.4); await capture("v13_boss_disrupt_down")
	advance(1.4); await capture("v13_boss_disrupt_recovered")
	setup("pounce",0.05); b.use_skill(3,0); advance(0.2); b.paused=true
	await capture("v13_pause_during_evade")
	setup("howl",0.5); b.speed=2; b.use_skill(1,1); advance(0.2)
	await capture("v13_x2_disrupt")
	b.queue_free()
	quit(1 if failed else 0)
