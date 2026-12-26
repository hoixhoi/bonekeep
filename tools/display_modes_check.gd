extends SceneTree
## Actual campaign rendering for pause, speed, reduced motion and regional skins.
## Requires Compatibility graphics; use -- --output=/tmp/display-modes.
const Fighter = preload("res://scripts/fighter.gd")
const Road = preload("res://scripts/road_stage.gd")
var checks := 0
var failed := false

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",message)

func logical_state(battle: Node) -> String:
	return var_to_str([battle.heroes,battle.enemies,battle.clock,battle.camera_x,battle.projectiles,battle.stats,battle.response_stats])

func capture(battle: Node, path: String) -> Image:
	var before := logical_state(battle)
	battle.queue_redraw()
	for frame in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	verify(logical_state(battle) == before,"drawing preserves logical state: "+path.get_file())
	var picture := root.get_texture().get_image()
	verify(picture != null and picture.get_size() == Vector2i(864,1536),"native portrait readback: "+path.get_file())
	if picture != null: verify(picture.save_png(path) == OK,"screenshot saved: "+path.get_file())
	return picture

func run() -> void:
	seed(1983)
	root.size = Vector2i(864,1536)
	var output := "/tmp/bonekeep-display-modes"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): output = argument.trim_prefix("--output=")
	verify(DirAccess.make_dir_recursive_absolute(output) == OK,"output directory exists")
	var progress := root.get_node("Progress")
	progress.save_path = "user://display_modes.cfg"
	progress.reduce_motion = false
	progress.save_progress()
	var initial_save := FileAccess.get_file_as_bytes(progress.save_path)
	var report := []
	var overview := Image.create(864,1920,false,Image.FORMAT_RGBA8)
	overview.fill(Color("#101d31"))
	var row := 0
	for stage in [0,6,17,23,29]:
		var first: int = 4*mini(stage/6,4)
		progress.party.assign([first,first+1,first+2,first+3])
		progress.reduce_motion = false
		var battle: Node = load("res://scenes/campaign_battle.tscn").instantiate()
		battle.stage_id = stage
		root.add_child(battle)
		battle.set_process(false)
		battle.presentation.enabled = false
		battle.auto_mode = false
		battle.speed = 1
		battle.start_battle()
		battle.road.phase = "boss"
		battle._spawn_boss()
		battle.presentation.clear()
		battle.camera_x = 0.0
		for index in range(battle.heroes.size()):
			var hero: Dictionary = battle.heroes[index]
			hero.pos = Vector2(155+index*72,[755,675,820,725][index])
			hero.timer = 999.0
			hero.move_speed = 0.0
			hero.anim = 0.75
		battle.boss.pos = Vector2(650,775)
		battle.boss.timer = 999.0
		battle.boss.move_speed = 0.0
		battle.boss.special_cd = 999.0
		Fighter.attack(battle.boss,battle.heroes[0].id,-1,true)
		battle.boss.anim = 0.2
		battle.boss.threat_id = 1
		battle.boss.hold = 0.0
		battle._sync_wolf_fx(0.0)
		battle._sync_boss_effects()
		var skin: String = battle.boss.get("skin",battle.boss.kind)
		var expected_skin: String = Road.BOSSES[stage].get("skin",Road.BOSSES[stage].kind)
		verify(skin == expected_skin,"regional boss skin is selected: "+skin)
		verify(Fighter.sprite(skin,battle._reaction_frame(battle.boss)).texture == Fighter.SHEETS[Fighter.atlas[skin].sheet],"boss uses its own imported atlas: "+skin)
		var prefix := "%02d_%s" % [stage+1,skin]
		var normal: Image = await capture(battle,output.path_join(prefix+"_normal.png"))
		battle.paused = true
		var paused_before: Image = await capture(battle,output.path_join(prefix+"_paused_before.png"))
		var pause_state := logical_state(battle)
		battle._process(0.25)
		verify(logical_state(battle) == pause_state,"pause preserves clocks, positions, damage and releases: "+skin)
		var paused_after: Image = await capture(battle,output.path_join(prefix+"_paused_after.png"))
		var pause_pixels_equal := paused_before.get_data() == paused_after.get_data()
		verify(pause_pixels_equal,"pause preserves rendered pixels: "+skin)
		battle.paused = false
		battle.speed = 2
		var before_clock: float = battle.clock
		battle._process(0.05)
		var elapsed: float = battle.clock-before_clock
		verify(is_equal_approx(elapsed,0.1),"x2 advances the unchanged clock by twice delta: "+skin)
		verify(not battle.boss.released,"pre-impact x2 screenshot does not release early: "+skin)
		var double_speed: Image = await capture(battle,output.path_join(prefix+"_x2.png"))
		progress.reduce_motion = true
		var before_reduced := logical_state(battle)
		battle._sync_wolf_fx(0.0)
		battle._sync_boss_effects()
		verify(logical_state(battle) == before_reduced,"Reduce Motion effect synchronization preserves combat state: "+skin)
		for hero in battle.heroes:
			verify(Fighter.frame(hero,true) == Fighter.atlas[hero.kind].poses.idle[0],"Reduce Motion fixes idle at first pose: "+hero.kind)
		var reduced: Image = await capture(battle,output.path_join(prefix+"_reduced_motion.png"))
		verify(FileAccess.get_file_as_bytes(progress.save_path) == initial_save,"graphical mode review preserves save bytes: "+skin)
		var pictures := [normal,paused_after,double_speed,reduced]
		for column in range(pictures.size()):
			var thumbnail: Image = pictures[column].duplicate()
			thumbnail.resize(216,384,Image.INTERPOLATE_NEAREST)
			overview.blit_rect(thumbnail,Rect2i(0,0,216,384),Vector2i(column*216,row*384))
		report.append({"stage":stage+1,"skin":skin,"logical_kind":battle.boss.kind,"boss_height":battle.boss.height,"heroes":battle.heroes.map(func(hero): return hero.kind),"pause_pixels_identical":pause_pixels_equal,"x2_elapsed":elapsed,"captures":[prefix+"_normal.png",prefix+"_paused_before.png",prefix+"_paused_after.png",prefix+"_x2.png",prefix+"_reduced_motion.png"]})
		print("MODES ",prefix,": normal, pause, x2, Reduce Motion")
		battle.free()
		row += 1
	verify(overview.save_png(output.path_join("all_modes.png")) == OK,"mode overview saved")
	var file := FileAccess.open(output.path_join("results.json"),FileAccess.WRITE)
	verify(file != null,"result file opens")
	if file != null:
		file.store_string(JSON.stringify({"passed":not failed,"renderer":RenderingServer.get_video_adapter_name(),"checks":checks,"overview_columns":["normal","paused","x2","Reduce Motion"],"cases":report},"\t")+"\n")
		file.close()
	print("DISPLAY_MODES_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
