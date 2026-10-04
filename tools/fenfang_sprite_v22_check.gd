extends SceneTree
## Fenfang atlas playback and effects lifecycle, using the real Stage 1 controller.
const Fighter = preload("res://scripts/fighter.gd")
const Effects = preload("res://scripts/fenfang_effects.gd")
var b: Node
var count := 0
var failed := false

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, label: String) -> void:
	count += 1
	if not ok:
		failed = true
		printerr("FAIL: ", label)

func frames(n: int) -> void:
	for i in range(n):
		b._process(1.0 / 60.0)

func setup() -> Dictionary:
	b.reset_game()
	b.start_battle()
	b.auto_mode = false
	b.road.phase = "boss"
	b._spawn_boss()
	b.presentation.tick(2.0, false)
	for h in b.heroes:
		h.timer = 999
		h.move_speed = 0
	b.boss.pos = Vector2(520, 718)
	b.boss.timer = 999
	b.boss.move_speed = 0
	b.boss.special_cd = 999
	return b.boss

func atlas_checks() -> void:
	verify(Fighter.atlas.has("fenfang"), "Fenfang has its own production actor")
	if not Fighter.atlas.has("fenfang"):
		return
	var data: Dictionary = Fighter.atlas.fenfang
	verify(data.layout == "sequence" and data.category == "bosses", "Fenfang opts into sequence playback as boss artwork")
	verify(data.frames.size() == 20 and data.pivots.size() == 20, "five complete four-frame Fenfang actions")
	verify(Fighter.atlas.wolf.layout == "legacy10" and Fighter.atlas.wolf.frames.size() == 10, "ordinary wolves retain the original atlas")
	var u := Fighter.make(0, "wolf", false, Vector2.ZERO, 100, 10, 100, 50, 1, 161)
	u.skin = "fenfang"
	for action in ["idle", "walk", "attack", "cast", "down"]:
		var sequence: Array = data.animations[action]
		verify(sequence.size() == 4, action + " contains four authored frames")
		verify(Fighter.sequence_frame(u, action, -0.5) == sequence[0], action + " clamps negative time to its first frame")
		verify(Fighter.sequence_frame(u, action, 2.0) == sequence[-1], action + " clamps overshoot to its final frame")
		for i in range(4):
			verify(Fighter.sequence_frame(u, action, (float(i) + 0.5) / 4.0) == sequence[i], action + " reaches authored frame %d" % i)
		var hashes := {}
		for index in sequence:
			var sprite := Fighter.sprite("fenfang", index)
			var bounds := Rect2(Vector2.ZERO, sprite.texture.get_size())
			verify(bounds.encloses(sprite.region), action + " source frame remains inside its texture")
			verify(sprite.base_height > 0 and sprite.pivot.is_finite(), action + " ground anchor and scale are finite")
			var image: Image = sprite.texture.get_image()
			var crop := image.get_region(Rect2i(sprite.region))
			verify(not crop.is_invisible(), action + " source frame contains visible artwork")
			hashes[hash(crop.get_data())] = true
		verify(hashes.size() == 4, action + " frames have distinct pixel content")
	Fighter.state(u, "idle")
	var idle: Array = data.animations.idle
	for i in range(4):
		u.anim = (float(i) + 0.1) / 6.0
		verify(Fighter.frame(u) == idle[i], "idle cycles through frame %d at six fps" % i)
		u.anim = float(i) * 0.2
		verify(Fighter.frame(u, true) == idle[0], "Reduce Motion holds the first idle frame")
	Fighter.state(u, "walk")
	var walk: Array = data.animations.walk
	for i in range(4):
		u.anim = (float(i) + 0.1) / 8.5
		verify(Fighter.frame(u) == walk[i], "walk keeps the original 8.5 fps cadence")
	for special in [false, true]:
		var original := Fighter.make(1, "wolf", false, Vector2.ZERO, 100, 10, 100, 50, 1, 161)
		Fighter.attack(original, 2, -1, special)
		Fighter.attack(u, 2, -1, special)
		verify(u.windup == original.windup and u.duration == original.duration, "new sprite keeps attack/recovery duration for special=%s" % special)
		var releases := 0
		var timing_preserved := true
		for i in range(120):
			var release: bool = Fighter.tick(u, 1.0 / 60.0)
			var old_release: bool = Fighter.tick(original, 1.0 / 60.0)
			if release:
				releases += 1
			timing_preserved = timing_preserved and release == old_release and u.state == original.state
		verify(timing_preserved, "new animation retains original release/state timing for special=%s" % special)
		verify(releases == 1, "one damage release per attack for special=%s" % special)
	Fighter.attack(u, 2)
	u.anim = 0.0
	verify(Fighter.frame(u) == data.animations.attack[0], "attack begins at its windup frame")
	Fighter.tick(u, u.windup)
	verify(Fighter.frame(u) == data.animations.attack[2], "damage release selects the first impact frame")
	u.anim = u.duration - 0.001
	verify(Fighter.frame(u) == data.animations.attack[3], "final attack recovery frame is reachable")
	u.hp = 0
	u.state = "dead"
	u.anim = 1.0
	u.dead_time = 1.0
	verify(Fighter.frame(u) == data.animations.down[-1], "real death holds the final authored down frame")

func battle_checks() -> void:
	var e := setup()
	verify(e.kind == "wolf" and e.skin == "fenfang", "Stage 1 uses Fenfang artwork with existing wolf AI")
	verify(e.max_hp == 4200 and e.damage == 18 and e.rate == 2.8, "Fenfang retains Stage 1 combat stats")
	b.reset_game()
	b.start_battle()
	b.road.phase = "encounter"
	b.road.next_encounter = 3
	b._spawn_encounter()
	verify(b.enemies[0].get("skin", b.enemies[0].kind) == "wolf", "ordinary Stage 1 wolves keep the original visual skin")
	for key in ["slam", "howl", "pounce", "rend"]:
		e = setup()
		b._begin_threat(e, key)
		e.anim = e.windup * 0.25
		var before := e.duplicate(true)
		var warning := Effects.warning_state(e, false)
		verify(not warning.is_empty() and warning.move == key, key + " warning follows an actual live threat")
		verify(e == before, key + " warning sample cannot mutate combat")
		verify(Effects.warning_state(e, true).phase == 0.0, key + " Reduce Motion freezes warning decoration")
		e.released = true
		verify(Effects.warning_state(e, false).is_empty(), key + " warning disappears after release")
	e = setup()
	b._begin_threat(e, "slam")
	e.anim = e.windup - 0.15
	e.target = 0
	var hp: int = b._party_hp()
	b.use_skill(0, 1)
	for i in range(12):
		if not b.fenfang_fx.events.is_empty():
			break
		frames(1)
	verify(b.response_stats.guard == 1 and b._party_hp() == hp, "actual Perfect Guard still blocks all damage")
	verify(b.fenfang_fx.events.size() == 1 and b.presentation.stopped(), "actual Perfect Guard creates one gold impact event and the existing hold")
	if not b.fenfang_fx.events.is_empty():
		var age: float = b.fenfang_fx.events[0].age
		var clock: float = b.clock
		frames(2)
		verify(b.fenfang_fx.events[0].age == age and b.clock == clock, "Perfect hold freezes impact age and combat together")
		b.paused = true
		frames(30)
		verify(b.fenfang_fx.events[0].age == age, "pause freezes Fenfang impact effects")
		b.paused = false
		frames(60)
		verify(b.fenfang_fx.events.is_empty(), "gold impact expires after its simulation lifetime")
	e = setup()
	b._begin_threat(e, "slam")
	e.anim = e.windup - 0.60
	e.target = 0
	b.use_skill(0, 1)
	frames(40)
	verify(b.response_stats.guard == 1 and b.fenfang_fx.events.is_empty(), "ordinary Guard keeps its original feedback without a Perfect impact")
	var fx := Effects.new()
	var other := e.duplicate(true)
	other.kind = "skeleton"
	other.skin = "skeleton"
	fx.guard_impact(other, Vector2.ZERO, Vector2.ZERO)
	verify(fx.events.is_empty(), "other bosses cannot spawn Fenfang gold impact")
	for i in range(5):
		fx.guard_impact(e, Vector2(i, 0), Vector2.ZERO)
	verify(fx.events.size() == Effects.MAX_EVENTS, "impact event count is bounded")
	fx.tick(Effects.GUARD_TIME)
	verify(fx.events.is_empty(), "expired capped effects are removed")
	fx.guard_impact(e, Vector2.ZERO, Vector2.ZERO)
	fx.clear()
	verify(fx.events.is_empty(), "effect reset releases retained events")
	b.reset_game()
	verify(b.fenfang_fx.events.is_empty(), "battle reset clears all Fenfang impact state")

func boundary_samples(skin: String, screen_x: float, reaction: String) -> Array[Dictionary]:
	var e := setup()
	b.presentation.enabled = false
	e.skin = skin
	e.pos = Vector2(b.camera_x + screen_x, 718)
	if reaction == "death":
		b._hurt(e, 99999, Color.WHITE)
	else:
		b._begin_threat(e, "howl" if reaction == "disrupt" else "slam")
		e.anim = e.windup - 0.25
		b._break_threat(e, true, reaction)
	var samples: Array[Dictionary] = []
	# Sample recoil, landing, the final down pose and standing after recovery.
	for frame_index in range(91):
		if frame_index in [0, 1, 6, 12, 20, 72, 90]:
			samples.append({"frame": frame_index, "position": e.pos,
				"foot": b._reaction_foot(e)})
		frames(1)
	return samples

func boundary_checks() -> void:
	# At these edges, atlas bounds feed back into actual knockdown positions.
	# Repainting the boss must preserve the original wolf's combat envelope.
	for screen_x in [650.0, 750.0]:
		for reaction in ["disrupt", "guard", "death"]:
			var original := boundary_samples("wolf", screen_x, reaction)
			var repaint := boundary_samples("fenfang", screen_x, reaction)
			for i in range(original.size()):
				var label := "%s at edge %.0f, frame %d" % [reaction, screen_x, original[i].frame]
				verify(original[i].position.distance_to(repaint[i].position) < 0.001,
					label + " keeps the original logical position")
				verify(original[i].foot.distance_to(repaint[i].foot) < 0.001,
					label + " keeps the original displayed foot anchor")

func run() -> void:
	var p: Node = root.get_node("Progress")
	p.save_path = "user://fenfang_sprite_v22_check.cfg"
	p.reduce_motion = false
	atlas_checks()
	b = load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(b)
	b.set_process(false)
	battle_checks()
	boundary_checks()
	b.queue_free()
	await process_frame
	print("FENFANG SPRITE V22 CHECK: ", "FAIL" if failed else "PASS", " (", count, " assertions)")
	quit(1 if failed else 0)
