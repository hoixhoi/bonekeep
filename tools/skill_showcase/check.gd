extends SceneTree
## Run with --headless --audio-driver Dummy in an isolated XDG profile.
const Stage = preload("res://tools/skill_showcase/stage.gd")
const Reel = preload("res://tools/skill_showcase/record.gd")
const DT := 1.0 / Reel.FPS
var stage := Stage.new()
var original: Node
var preview: Node
var played: Array[String] = []
var checks := 0
var failed := false


func _initialize() -> void:
	call_deferred("run")


func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		if not failed: printerr("FAIL: ", label)
		failed = true


func combat(b: Node) -> Array:
	# Compare the complete fighter dictionaries, including positions, timers,
	# charges and resources, as well as in-flight shots and battle outcomes.
	return [b.clock, b.battle_time, b.camera_x, b.state, b.heroes, b.enemies,
		b.projectiles, b.stats, b.response_stats, b.response_feedback,
		b.presentation.hitstop_left, b.reaction_animations, b.road.phase, b.coins, b.gems]


func setup(index: int) -> void:
	played.clear()
	for b in [original, preview]:
		stage.setup(b, index)
	verify(preview.cues.is_empty() and preview.sound.moving.is_empty()
		and preview.sound.pending.is_empty() and not preview.response_fx.skills
		and not preview.sound.voices.any(func(v): return v.playing), "reset leaves no live effects")


func run_take(index: int, speed: int) -> void:
	setup(index)
	var paused := false
	for frame in Reel.LENGTH:
		for b in [original, preview]:
			stage.drive(b, index, frame)
			b.speed = speed
			b._process(DT / speed)
		verify(combat(preview) == combat(original), "divergence in take %d at %d" % [index, frame])
		if index == Stage.POWER_SLASH and frame == Stage.INPUT_FRAMES[index] + 9:
			var cleave: bool = preview.effects.any(func(e): return e.kind == "cleave")
			verify(cleave == root.get_node("Progress").reduce_motion
				and preview.cues.has("slash_hit") and preview.cues.has("slash_splash"),
				"both hits on the release tick with the original cleave only in Reduce Motion")
		if not paused and not preview.cues.is_empty():
			paused = true
			var before: Dictionary = preview.cues.duplicate(true)
			preview.paused = true
			preview._process(DT)
			verify(preview.sound.frozen and preview.cues == before
				and combat(preview) == combat(original), "pause freezes combat, visuals and sound")
			preview.paused = false
	verify(played == Reel.EXPECTED[index] and preview.cues.is_empty()
		and not preview.sound.frozen, "cue order and expiry for take %d" % index)
	if index == 2: verify(preview.heroes[1].hp > 0, "Hymn revives Dragoon")
	if index == 3: verify(preview.response_stats.disrupt == 1, "successful interruption")
	if index == Stage.POWER_SLASH:
		var foes: Array = preview.enemies
		verify(foes[0].max_hp - foes[0].hp == 95 and foes[1].max_hp - foes[1].hp == 40,
			"Power Slash applies a single primary hit and one splash")


func slash_cases() -> void:
	var index := Stage.POWER_SLASH
	for test in ["cancel", "miss", "inside", "outside", "retarget", "evade", "dodge", "shield"]:
		setup(index)
		for b in [original, preview]:
			for frame in Stage.INPUT_FRAMES[index]: b._process(DT)
			stage.drive(b, index, Stage.INPUT_FRAMES[index])
			b._process(DT)
			var warrior: Dictionary = b.heroes[0]
			var first: Dictionary = b.enemies[0]
			var second: Dictionary = b.enemies[1]
			match test:
				"cancel": warrior.hp = 0
				"miss": first.pos.x += 60
				"inside": second.pos = first.pos + Vector2(149,0)
				"outside": second.pos = first.pos + Vector2(150,0)
				"retarget":
					first.hp = 0
					second.pos = warrior.pos + Vector2(112,0)
				"evade": second.evade = 1.0
				"dodge": first.evade = 1.0
				"shield": first.shield = 200
			for frame in 10: b._process(DT)
		var expected := ["slash_draw"]
		if test not in ["cancel", "miss", "dodge"]: expected.append("slash_hit")
		if test in ["inside", "dodge", "shield"]: expected.append("slash_splash")
		verify(combat(preview) == combat(original) and played == expected
			and not preview.sound.moving.has("slash_draw"), "Power Slash " + test)
		if test == "dodge":
			verify(preview.cues.has("slash_splash") and not preview.cues.has("slash_hit"),
				"splash still lands when only the main target dodges")
		if test == "retarget":
			verify(preview.cues.has("slash_hit") and preview.cues.slash_hit.at ==
				preview.enemies[1].pos-Vector2(0,60), "sweep lands on the replacement target")


func edge_cases() -> void:
	setup(1)
	for b in [original, preview]:
		for frame in Stage.INPUT_FRAMES[1]: b._process(DT)
		stage.drive(b, 1, Stage.INPUT_FRAMES[1])
		b._process(DT)
		b.heroes[Stage.CASTERS[1]].hp = 0
		b._process(DT)
	verify(combat(preview) == combat(original) and played == ["vault_lift"]
		and preview.cues.is_empty() and preview.sound.moving.is_empty(),
		"cancelled Sky Vault stops the moving sound and never signals a hit")

	setup(3)
	for b in [original, preview]:
		var enemy: Dictionary = b.enemies[0]
		enemy.anim = enemy.windup - 0.04
		b.heroes[Stage.CASTERS[3]].shield = 999
		stage.drive(b, 3, Stage.INPUT_FRAMES[3])
		b._process(0.2)
	verify(combat(preview) == combat(original) and played == ["suppress"]
		and preview.response_stats.disrupt == 0, "late shot never signals an interruption")

	setup(0)
	for b in [original, preview]:
		for frame in Stage.INPUT_FRAMES[0]: b._process(DT)
		stage.drive(b, 0, Stage.INPUT_FRAMES[0])
		verify(b.use_skill(Stage.CASTERS[2], Stage.SLOTS[2]), "simultaneous Hymn accepted")
		b.speed = 2
		var start: float = b.clock
		b._process(0.25)
		verify(is_equal_approx(b.clock - start, 0.5), "simulation advances at double speed")
	verify(combat(preview) == combat(original)
		and preview.cues.has("fire_flight") and preview.cues.has("hymn"), "overlapping casts at double speed")
	setup(0)
	verify(not preview.use_skill(Stage.CASTERS[3], Stage.SLOTS[3]), "no interrupt target")
	preview._process(DT)
	verify(played.is_empty(), "rejected skill stays silent")


func lifecycle_cases() -> void:
	# During boss defeat the controller stops advancing living cast poses.
	setup(0)
	for b in [original,preview]:
		for frame in Stage.INPUT_FRAMES[0]: b._process(DT)
		stage.drive(b,0,Stage.INPUT_FRAMES[0])
		b._process(DT)
		b.state = "finishing"
		for frame in 30: b._process(DT)
	verify(combat(preview) == combat(original) and played == ["fire_charge"]
		and preview.cues.is_empty() and preview.sound.moving.is_empty(),
		"a frozen cast pose cannot restart its audio after a boss falls")

	# The charge lock is shorter than the protection window.
	setup(Stage.POWER_SLASH)
	for b in [original,preview]:
		verify(b.use_skill(0,1), "first Guard accepted")
		for frame in 22: b._process(DT)
		verify(b.use_skill(0,1), "same hero can refresh Guard")
	verify(played == ["skill_1","skill_1"] and combat(preview) == combat(original)
		and preview.bursts.filter(func(e): return e.id == 1 and e.age < 0.85).size() == 1,
		"consecutive guards leave only the refreshed shield")

	setup(Stage.POWER_SLASH)
	for b in [original,preview]:
		b.presentation.hitstop_left = 0.07
		verify(b.use_skill(0,1), "guard buffered during a Perfect")
	verify(played.is_empty(), "buffered response does not emit on input")
	for b in [original,preview]:
		for frame in 5: b._process(DT)
	verify(combat(preview) == combat(original) and played == ["skill_1"],
		"buffered response emits once on acceptance")

	setup(Stage.POWER_SLASH)
	verify(preview.use_skill(3,1), "multi-target projectile cast")
	for frame in 13: preview._process(DT)
	verify(not preview.flights.is_empty() and played == ["launch_7"], "one launch for multiple arrows")
	for enemy in preview.enemies: enemy.hp = 0
	preview._process(DT)
	verify(preview.flights.is_empty() and preview.sound.moving.is_empty()
		and played == ["launch_7"], "cleared wave retires flights without a false impact")


func run() -> void:
	var progress := root.get_node("Progress")
	progress.save_path = "user://showcase_check.cfg"
	original = load("res://scripts/reaction_battle.gd").new()
	preview = load("res://tools/skill_showcase/preview_battle.gd").new()
	for b in [original, preview]:
		b.campaign_mode = true
		root.add_child(b)
		b.set_process(false)
	preview.played.connect(func(kind: String, _at: Vector2): played.append(kind))
	verify(preview.sound.samples.size() == preview.sound.CUES.size(), "all audio loaded")
	for reduced in [true, false]:
		progress.reduce_motion = reduced
		for speed in [1, 2]:
			for index in Stage.STAGES.size():
				run_take(index, speed)
	slash_cases()
	edge_cases()
	lifecycle_cases()
	print("SKILL_SHOWCASE_CHECK: ", "FAIL" if failed else "PASS", " (", checks, " assertions)")
	quit(1 if failed else 0)
