extends SceneTree
## Actual campaign-scene Compatibility PNG fixtures. This tool does not record video.
## Uses an isolated user directory; the final result goes through the menu reward handler.
const OUTPUT := "res://previews/v24"
const PARTY := [7, 4, 6, 5]
var game: Node
var b: Node
var p: Node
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

func stage(id: int) -> void:
	if is_instance_valid(game):
		game.queue_free()
		await process_frame
	p.party.assign(PARTY)
	game = load("res://scenes/game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	verify(game.start_stage(id), "normal stage route accepts stage %d" % (id + 1))
	b = game.battle
	b.set_process(false)
	verify(b.campaign_mode and b.stage_id == id, "normal stage route uses campaign battle")
	verify(b.heroes.map(func(hero): return hero.hero_index) == PARTY, "saved reordered party reaches combat")

func hold_units() -> void:
	for unit in b.heroes + b.enemies:
		unit.timer = 999
		unit.move_speed = 0
		if not unit.hero: unit.special_cd = 999
	b.threat_gap = 999

func boss_fixture(id: int, show_intro: bool = false) -> void:
	await stage(id)
	b.start_battle()
	b.camera_x = b.road.length
	b.road.distance = b.road.length
	b.road.next_encounter = b.max_waves
	b.road.cleared = b.max_waves
	b.road.boss_spawned = true
	b.road.phase = "boss"
	b.wave = b.max_waves
	b._spawn_boss()
	for i in range(b.heroes.size()):
		b.heroes[i].pos = Vector2(b.camera_x, 0) + b.FORMATION[i] + Vector2(80, 0)
	b.boss.pos = Vector2(b.camera_x + 650, 775)
	hold_units()
	b.presentation.tick(0.35 if show_intro else 2.0, false)
	b._sync_boss_effects()

func capture(label: String, fixture: Dictionary = {}) -> void:
	var camera: float = b.camera_x
	var positions: Array[Vector2] = []
	var ids: Array[int] = []
	for unit in b.heroes + b.enemies:
		positions.append(unit.pos)
		ids.append(unit.id)
	b.queue_redraw()
	for frame in range(4):
		await process_frame
		await RenderingServer.frame_post_draw
	var stable: bool = b.camera_x == camera and not b.drawing_world
	var units: Array = b.heroes + b.enemies
	stable = stable and positions.size() == units.size()
	for i in range(mini(positions.size(), units.size())):
		stable = stable and units[i].id == ids[i] and positions[i] == units[i].pos
	verify(stable, label + " rendering restores original camera and unit positions")
	var png: Image = root.get_texture().get_image()
	var result := png.save_png(OUTPUT.path_join(label + ".png"))
	verify(result == OK and png.get_size() == Vector2i(864, 1536), label + " PNG saves at native canvas size")
	results.append({"name": label, "stage": b.stage_id + 1, "state": b.state,
		"party": p.party.duplicate(), "enemies": b.enemies.map(func(enemy): return enemy.get("skin", enemy.kind)),
		"png_result": result, "width": png.get_width(), "height": png.get_height(),
		"render_preserves_camera_and_positions": stable, "fixture": fixture})
	print("CAPTURE ", label, " png=", result, " world_restore=", stable)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT))
	p = root.get_node("Progress")
	p.save_path = "user://campaign_reactions_v24_stills.cfg"
	p.coins = 1284
	p.gems = 36
	p.hero_ranks.fill(0)
	p.skill_ranks.fill(0)
	p.stars.fill(3)
	p.stars[11] = 0
	p.auto_enabled = false
	p.default_speed = 1
	p.reduce_motion = false
	p.show_damage = true

	await stage(6)
	await capture("stage07_reordered_party_briefing", {"purpose": "normal-stage briefing and all four new heroes in saved order"})

	await stage(1)
	b.start_battle()
	b.camera_x = b.road.markers[0]
	b.road.distance = b.camera_x
	b.road.phase = "encounter"
	b.road.next_encounter = 1
	b._spawn_encounter()
	for i in range(b.heroes.size()): b.heroes[i].pos += Vector2(b.camera_x, 0)
	for i in range(b.enemies.size()):
		b.enemies[i].pos = Vector2(b.camera_x + [560, 680, 600, 740][i], [665, 730, 840, 865][i])
	hold_units()
	verify(b.enemies.size() == 4, "Stage 2 capture retains its mixed four-enemy wave")
	await capture("stage02_mixed_encounter", {"purpose": "source campaign wave with goblin, skeletons and slime"})

	await boss_fixture(6)
	b._begin_threat(b.boss, "slam")
	b.boss.anim = b.boss.windup - 0.5
	verify(b._combat_hint().instruction.contains("Paladin") and b._combat_hint().now, "reordered Paladin supplies Guard NOW")
	await capture("stage07_shardbreaker_guard_warning", {"purpose": "cavern boss identity, original stage payload, right-side Guard NOW"})

	b.boss.anim = b.boss.windup - 0.15
	verify(b.use_skill(1, b._response_slot(1)), "Paladin can activate Guard")
	advance(0.17)
	verify(b.response_stats.guard == 1 and b.response_stats.perfect == 1, "actual Shardbreaker release produces Perfect Guard")
	await capture("stage07_shardbreaker_perfect_guard", {"purpose": "actual response result and shared Perfect Guard effects", "guard": b.response_stats.guard, "perfect": b.response_stats.perfect})

	await boss_fixture(11, true)
	verify(b.boss.skin == "crystal_regent" and b.presentation.shot.kind == "intro", "Regent fixture uses its native sprite and intro")
	await capture("stage12_crystal_regent_intro", {"purpose": "final campaign boss name, region and original Crystal Regent skin"})

	b.presentation.tick(2.0, false)
	b.boss.hp = floori(b.boss.max_hp * 0.39)
	b._try_enemy_special(b.boss, 200, 0.0)
	b.presentation.tick(0.32, false)
	b._sync_boss_effects()
	verify(b.boss.enraged and b.presentation.shot.kind == "enrage", "real below-40-percent trigger starts Regent awakening")
	await capture("stage12_crystal_regent_enraged", {"purpose": "final boss retains enrage threshold, cinematic and HUD state", "hp_fraction": float(b.boss.hp) / b.boss.max_hp})

	b.presentation.tick(2.0, false)
	b._hurt(b.boss, 999999, Color.WHITE)
	advance(1.6)
	verify(b.state == "won" and b.run_stars == 3 and p.stars[11] == 3, "actual final-boss defeat awards and persists three stars through menu")
	verify(b.result_reward.contains("1500 coins") and b.result_reward.contains("24 gems"), "normal first-clear reward appears on result")
	await capture("stage12_three_star_result", {"purpose": "real victory transition, star calculation and normal first-clear handler", "stars": b.run_stars, "reward": b.result_reward})

	var file := FileAccess.open(OUTPUT.path_join("capture_results.json"), FileAccess.WRITE)
	verify(file != null, "capture result file opens")
	if file != null:
		file.store_string(JSON.stringify({"passed": not failed, "engine": Engine.get_version_info(),
			"renderer": "gl_compatibility", "capture_type": "deterministic actual-render fixtures; not full-playthrough captures",
			"captures": results}, "\t") + "\n")
		file.close()
	game.queue_free()
	await process_frame
	quit(1 if failed else 0)
