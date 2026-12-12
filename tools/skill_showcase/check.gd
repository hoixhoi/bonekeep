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
	edge_cases()
	print("SKILL_SHOWCASE_CHECK: ", "FAIL" if failed else "PASS", " (", checks, " assertions)")
	quit(1 if failed else 0)
