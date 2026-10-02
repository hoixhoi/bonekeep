extends SceneTree
var b: Node
var output_dir := "res://previews"
func _initialize() -> void: call_deferred("run")
func capture(name: String) -> void:
 b.queue_redraw()
 await process_frame
 await RenderingServer.frame_post_draw
 var error=root.get_texture().get_image().save_png(output_dir.path_join(name+".png"))
 print("CAPTURE ",name," result=",error)
func advance(seconds: float) -> void:
 for i in range(ceili(seconds*60)): b._process(1.0/60.0)
func setup() -> void:
 b.reset_game();b.start_battle();b.road.distance=280;b.camera_x=280;b.road.phase="encounter";b.road.next_encounter=1;b._spawn_encounter()
 for h in b.heroes:
  h.pos+=Vector2(280,0);h.timer=999;h.move_speed=0
 b.enemies[0].pos=Vector2(855,718);b.enemies[0].timer=999;b.enemies[0].special_cd=999;b.enemies[0].move_speed=0
func run() -> void:
 var args=OS.get_cmdline_user_args()
 if not args.is_empty():output_dir=args[0]
 DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(output_dir))
 var p=root.get_node("Progress");p.save_path="user://capture_reaction.cfg"
 b=load("res://scenes/reaction_test.tscn").instantiate();root.add_child(b);b.set_process(false)
 await capture("v11_briefing")
 setup()
 b._begin_threat(b.enemies[0],"slam");b.enemies[0].anim=0.2
 await capture("v11_warning_prepare")
 b.enemies[0].anim=b.enemies[0].windup-0.2
 await capture("v11_warning_now")
 b.use_skill(0,1);advance(0.3)
 await capture("v11_success_guard")
 setup()
 b.enemies[0].kind="necromancer";b.enemies[0].height=173
 b._begin_threat(b.enemies[0],"howl");b.enemies[0].anim=b.enemies[0].windup-0.7
 await capture("v11_warning_cast")
 b.road.phase="boss";b._spawn_boss();b.boss.pos=Vector2(875,746);b.boss.enraged=true
 b._begin_threat(b.boss,"pounce");b.boss.anim=b.boss.windup-0.3
 await capture("v11_warning_boss")
 setup();b.heroes[0].hp=150
 b._begin_threat(b.enemies[0],"rend");b.enemies[0].anim=b.enemies[0].windup-0.1;b.enemies[0].target=0
 advance(0.2)
 await capture("v11_recover_warning")
 b.use_skill(2,0);advance(0.3)
 await capture("v11_success_recover")
 setup();b.heroes[0].hp=250;b.heroes[0].recent_time=3;b.heroes[0].recent_loss=90
 b.enemies[0].kind="necromancer";b.enemies[0].height=173
 b._begin_threat(b.enemies[0],"howl");b.enemies[0].anim=b.enemies[0].windup-1.3
 b.use_skill(2,0);advance(0.3)
 await capture("v11_warning_and_success")
 quit()
