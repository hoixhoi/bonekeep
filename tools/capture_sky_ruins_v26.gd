extends SceneTree
## Controlled Compatibility PNG fixtures through the actual campaign. No video.
const OUTPUT := "res://previews/v26"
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

func advance(seconds: float) -> void:
	for frame in range(ceili(seconds * 60)):
		b._process(minf(1.0 / 60.0, seconds - frame / 60.0))

func capture(label: String, purpose: String) -> void:
	var camera: float = b.camera_x if is_instance_valid(b) else 0.0
	var positions: Array = (b.heroes + b.enemies).map(func(u): return u.pos) if is_instance_valid(b) else []
	menu.queue_redraw()
	if is_instance_valid(b): b.queue_redraw()
	for frame in range(4):
		# Font atlases can grow on the first draw of a fitted label. Rebuild the
		# frozen canvas on subsequent frames before reading its final pixels.
		menu.queue_redraw()
		if is_instance_valid(b): b.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
	var stable := true
	var health_valid := true
	if is_instance_valid(b):
		stable = b.camera_x == camera and not b.drawing_world and (b.heroes + b.enemies).map(func(u): return u.pos) == positions
		health_valid = b._enemy_hp() >= 0 and b._enemy_hp() <= b.wave_max_hp and b.wave_max_hp == b.enemies.reduce(func(total, e): return total + e.max_hp, 0)
	verify(stable, label + " draw preserves combat coordinates")
	verify(health_valid, label + " enemy HUD total matches the fixture roster")
	var picture := root.get_texture().get_image()
	var result := picture.save_png(OUTPUT.path_join(label + ".png"))
	verify(result == OK and picture.get_size() == Vector2i(864,1536), label + " saves native PNG")
	results.append({"name":label, "purpose":purpose, "stage":b.stage_id + 1 if is_instance_valid(b) else -1,
		"png_result":result, "preserves_coordinates":stable, "valid_enemy_health":health_valid})
	print("CAPTURE ", label, " result=", result, " stable=", stable)

func freeze() -> void:
	for u in b.heroes + b.enemies:
		u.timer = 999
		u.move_speed = 0
		if not u.hero: u.special_cd = 999
	b.threat_gap = 999

func stage(id: int) -> void:
	if is_instance_valid(b):
		menu._return_from_battle()
		b = null
		await process_frame
	verify(menu.start_stage(id), "normal campaign opens stage %d" % (id + 1))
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
		b.heroes[i].pos = Vector2(b.camera_x,0) + [Vector2(235,620),Vector2(120,710),Vector2(100,835),Vector2(235,935)][i]
	for i in range(b.enemies.size()):
		b.enemies[i].pos = Vector2(b.camera_x + [600,720,590,735,640,760][i], [640,735,865,875,790,680][i])
	freeze()

func boss_stage(id: int) -> void:
	await stage(id)
	b.enemies.clear()
	b.road.phase = "boss"
	b.road.distance = b.road.length
	b.road.cleared = b.max_waves
	b.road.next_encounter = b.max_waves
	b.road.boss_spawned = true
	b._spawn_boss()
	b.boss.pos = Vector2(b.camera_x + 640,775)
	b.presentation.tick(2.0,false)
	freeze()

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	p = root.get_node("Progress")
	p.save_path = "user://sky_ruins_v26_stills.cfg"
	p.party.assign([12,13,14,15])
	p.hero_ranks.fill(0)
	p.skill_ranks.fill(0)
	p.stars.fill(3)
	p.coins = 5320
	p.gems = 173
	p.auto_enabled = false
	p.default_speed = 1
	p.show_damage = true
	p.reduce_motion = false
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	menu.show_page("stages")
	menu.stage_page = 3
	await capture("sky_campaign", "all six Sky route cards and fourth regional tab")
	menu.show_page("heroes")
	menu.hero_page = 3
	menu.selected_hero = 14
	await capture("sky_heroes", "four Sky heroes with Alchemist training and both ability names")
	menu.party_modal = true
	menu.party_page = 1
	await capture("sky_party_picker", "all eight Inferno and Sky candidates on the second party page")
	menu.party_modal = false
	for id in range(18,24):
		await stage(id)
		await capture("stage%02d_encounter" % (id + 1), "authored environment with actual first-wave roster and new party portraits")
	await stage(23)
	for i in range(4):
		b.heroes[i].pos = Vector2(b.camera_x,0) + [Vector2(280,600),Vector2(320,710),Vector2(160,815),Vector2(220,930)][i]
	for i in range(b.enemies.size()):
		b.enemies[i].pos = Vector2(b.camera_x,0) + [Vector2(460,710),Vector2(650,740),Vector2(650,870)][i]
		b.enemies[i].hp = 5000
		b.enemies[i].max_hp = 5000
	b.wave_max_hp = b.enemies.reduce(func(total, e): return total + e.max_hp, 0)
	for i in range(4): verify(b.use_skill(i,0), "hero %d accepts its real ordinary skill" % (12 + i))
	advance(0.45)
	verify(b.stats.projectiles_fired >= 3, "ordinary skill fixture launches actual spear, flask and rifle projectiles")
	await capture("sky_party_skills", "actual simultaneous skill releases: Sky Pierce, Meteor Fist, Acid Flask and Piercing Shot")
	b.paused = true
	var clock: float = b.clock
	advance(0.5)
	verify(b.clock == clock, "pause freezes the actual new skills")
	await capture("sky_paused", "paused battle while new hero skills are active")
	b.paused = false
	b.speed = 2
	advance(0.15)
	await capture("sky_double_speed", "double-speed control with actual new skill impacts")
	await boss_stage(18)
	b._begin_threat(b.boss,"slam")
	b.boss.anim = b.boss.windup - 0.12
	verify(b.use_skill(1,1), "Monk uses Chi Guard against the gargoyle boss")
	advance(0.18)
	verify(b.response_stats.guard == 1, "real gargoyle release resolves Chi Guard")
	await capture("sky_chi_guard", "actual Perfect Chi Guard against Skyfall Crush")
	await boss_stage(19)
	b._begin_threat(b.boss,"pounce")
	b.boss.anim = b.boss.windup - 0.12
	verify(b.use_skill(0,1), "Valkyrie uses Aegis Wing against the harpy boss")
	advance(0.18)
	verify(b.response_stats.evade == 1, "real harpy release resolves Aegis Wing")
	await capture("sky_aegis_wing", "actual Aegis Wing success and party dodge movement")
	await stage(20)
	b.heroes[1].hp = 0
	b.heroes[1].state = "down"
	b.heroes[1].pos.x = b.camera_x + 90
	verify(b.use_skill(2,1), "Alchemist uses Elixir Mist on the fallen Monk")
	advance(0.25)
	verify(b.heroes[1].hp > 0 and b.heroes[1].state == "revive", "real Elixir Mist release revives Monk")
	await capture("sky_elixir_revive", "actual Elixir Mist revival at the fallen ally's location")
	await boss_stage(23)
	b._begin_threat(b.boss,"howl")
	b.boss.anim = b.boss.windup - 0.45
	b._sync_boss_effects()
	await capture("storm_dragon_warning", "final lightning dragon with its authored interruptible Thunderbolt Volley warning")
	verify(b.use_skill(3,1), "Sniper uses Suppress Fire against the dragon")
	advance(0.2)
	verify(b.response_stats.disrupt == 1, "real Suppress Fire cancels the dragon's windup")
	await capture("sky_suppress_fire", "actual Sniper interrupt and Perfect success feedback")
	b.presentation.tick(2.0,false)
	b.boss.hp = floori(b.boss.max_hp * 0.39)
	b._try_enemy_special(b.boss,200,0.0)
	b.presentation.tick(0.3,false)
	b._sync_boss_effects()
	verify(b.boss.enraged, "final dragon uses the real forty-percent enrage trigger")
	await capture("storm_dragon_enraged", "actual final boss enrage trigger and cinematic")
	p.reduce_motion = true
	b.presentation.tick(2.0,true)
	b._sync_boss_effects()
	await capture("sky_reduce_motion", "readable static new content with Reduce Motion enabled")
	p.reduce_motion = false
	p.stars[23] = 0
	b.presentation.tick(2.0,false)
	b._hurt(b.boss,999999,Color.WHITE)
	advance(2.0)
	verify(b.state == "won" and p.stars[23] > 0 and b.result_reward.contains("4800 coins"), "final dragon defeat uses the real first-clear reward handler")
	await capture("sky_victory", "real final boss defeat, stars and first-clear campaign rewards")
	var report := FileAccess.open(OUTPUT.path_join("capture_results.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed":not failed, "engine":Engine.get_version_info(),
		"type":"controlled Compatibility PNG fixtures; no gameplay video", "captures":results},"\t") + "\n")
	report.close()
	menu.queue_free()
	await process_frame
	quit(1 if failed else 0)
