extends SceneTree
## Deterministic Compatibility stills, with an isolated user profile. No video.
const OUTPUT := "res://previews/v25"
var p: Node
var menu: Node
var b: Node
var results: Array[Dictionary] = []
var failed := false

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		printerr("CAPTURE ASSERTION FAILED: ", label)

func capture(label: String, purpose: String) -> void:
	var camera: float = b.camera_x if is_instance_valid(b) else 0.0
	var positions: Array = (b.heroes+b.enemies).map(func(u): return u.pos) if is_instance_valid(b) else []
	menu.queue_redraw()
	if is_instance_valid(b): b.queue_redraw()
	for frame in range(4):
		await process_frame
		await RenderingServer.frame_post_draw
	var stable := true
	if is_instance_valid(b):
		stable = b.camera_x == camera and not b.drawing_world and (b.heroes+b.enemies).map(func(u): return u.pos) == positions
	verify(stable, label + " draw preserves combat coordinates")
	var picture := root.get_texture().get_image()
	var result := picture.save_png(OUTPUT.path_join(label+".png"))
	verify(result == OK and picture.get_size() == Vector2i(864,1536), label + " saves native PNG")
	results.append({"name":label,"purpose":purpose,"stage":b.stage_id+1 if is_instance_valid(b) else -1,"png_result":result,"preserves_coordinates":stable})
	print("CAPTURE ",label," result=",result," stable=",stable)

func stage(id: int) -> void:
	if is_instance_valid(b):
		menu._return_from_battle()
		b = null
		await process_frame
	verify(menu.start_stage(id), "normal campaign route accepts stage %d" % (id+1))
	b = menu.battle
	b.set_process(false)
	b.auto_mode = false
	b.start_battle()
	b.presentation.clear()
	b.camera_x = b.road.markers[0]
	b.road.distance = b.camera_x
	b.road.next_encounter = 1
	b.road.phase = "encounter"
	b._spawn_encounter()
	for i in range(4):
		b.heroes[i].pos = Vector2(b.camera_x,0) + [Vector2(235,620),Vector2(120,710),Vector2(100,835),Vector2(235,895)][i]
	for i in range(b.enemies.size()):
		b.enemies[i].pos = Vector2(b.camera_x+[600,720,590,735,640,760][i],[640,735,865,875,790,680][i])
	freeze()

func freeze() -> void:
	for u in b.heroes+b.enemies:
		u.timer = 999
		u.move_speed = 0
		if not u.hero: u.special_cd = 999
	b.threat_gap = 999

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	p = root.get_node("Progress")
	p.save_path = "user://inferno_v25_stills.cfg"
	p.party.assign([8,9,10,11])
	p.hero_ranks.fill(0)
	p.skill_ranks.fill(0)
	p.stars.fill(3)
	p.coins = 5320
	p.gems = 173
	p.auto_enabled = false
	p.default_speed = 1
	p.reduce_motion = false
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	menu.show_page("stages")
	menu.stage_page = 2
	await capture("inferno_campaign", "all six new campaign cards and the third region tab")
	menu.show_page("heroes")
	menu.hero_page = 2
	menu.selected_hero = 10
	await capture("inferno_heroes", "four new hero cards and Priest training with both ability names")
	for id in range(12,18):
		await stage(id)
		await capture("stage%02d_encounter" % (id+1), "authored new environment, new hero portraits and real first-wave roster")
	await stage(17)
	b.enemies.clear()
	b.road.phase = "boss"
	b.road.distance = b.road.length
	b.road.cleared = b.max_waves
	b.road.next_encounter = b.max_waves
	b.road.boss_spawned = true
	b._spawn_boss()
	b.boss.pos = Vector2(b.camera_x+640,775)
	b.presentation.tick(2.0,false)
	freeze()
	b._begin_threat(b.boss,"slam")
	b.boss.anim = b.boss.windup-0.4
	b._sync_boss_effects()
	await capture("inferno_tyrant_warning", "final boss native sprite, Bastion Breaker warning and Guard Stance response")
	b.boss.anim = b.boss.windup-0.12
	verify(b.use_skill(0,1), "Samurai activates actual Guard Stance")
	for frame in range(10): b._process(1.0/60.0)
	verify(b.response_stats.guard == 1, "real boss release resolves Guard Stance")
	b._fx("ice_burst",b.boss.pos,b.boss.pos+Vector2(0,-90),Color("#7bdeff"),0.7)
	b._fx("holy_light",b.heroes[2].pos,b.heroes[2].pos+Vector2(0,-70),Color("#ffdf80"),0.8)
	b._fx("fang",b.heroes[3].pos,b.heroes[3].pos+Vector2(120,-20),Color("#72ddff"),0.8)
	await capture("inferno_party_effects", "actual Guard result plus deterministic frost, holy light and spirit-wolf renderer fixtures")
	b.presentation.tick(2.0,false)
	b.boss.hp = floori(b.boss.max_hp*0.39)
	b._try_enemy_special(b.boss,200,0.0)
	b.presentation.tick(0.3,false)
	b._sync_boss_effects()
	verify(b.boss.enraged, "final boss uses actual 40 percent enrage")
	await capture("inferno_tyrant_enraged", "actual enrage trigger, final boss cinematic and native fire sprite")
	p.reduce_motion = true
	b.presentation.tick(2.0,true)
	b._sync_boss_effects()
	await capture("inferno_reduce_motion", "static scene and readable HUD with reduced motion enabled")
	p.reduce_motion = false
	p.stars[17] = 0
	b.presentation.tick(2.0,false)
	b._hurt(b.boss,999999,Color.WHITE)
	for frame in range(100): b._process(1.0/60.0)
	verify(b.state == "won" and p.stars[17] > 0 and b.result_reward.contains("2800 coins"), "final boss defeat uses real reward handler")
	await capture("inferno_victory", "real final boss defeat, stars and first-clear reward")
	var report := FileAccess.open(OUTPUT.path_join("capture_results.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed":not failed,"engine":Engine.get_version_info(),"type":"deterministic Compatibility PNG fixtures; no video","captures":results},"\t")+"\n")
	report.close()
	menu.queue_free()
	await process_frame
	quit(1 if failed else 0)
