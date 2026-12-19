extends SceneTree
## One encounter per logical skill. Use roster.py to isolate the save profile.
## The same fixture feeds the gameplay parity test, Movie Maker and PNG review.
const BASE := "res://scripts/reaction_battle.gd"
const LIVE := "res://scripts/skill_reaction_battle.gd"
const CARD := "res://tools/skill_showcase/roster_card.gd"
const FPS := 24
const LENGTH := 54
const CAST := 7
const DT := 1.0 / FPS
const REGIONS := [3, 11, 14, 20, 27]
const AIRBORNE := [7, 12, 14, 18, 24, 28, 30, 38]
const APPROVED := {
	0: ["slash_draw", "slash_hit", "slash_splash"], 2: ["fire_charge", "fire_flight", "fire_hit"],
	31: ["suppress", "break"], 33: ["vault_lift", "vault_hit"],
	36: ["hymn", "chime", "chime", "chime", "chime"],
}
var ids := range(40)
var check := false
var stills := ""
var pending := ""
var battle: Node
var cues: Array[String] = []
var frame := 0
var impact := -1
var failed := false


func _initialize() -> void:
	call_deferred("_start")


func _start() -> void:
	var progress := root.get_node("Progress")
	progress.save_path = "user://roster_review.cfg"
	progress.reduce_motion = false
	for arg in OS.get_cmdline_user_args():
		if arg == "--check": check = true
		if arg.begins_with("--ids="):
			ids.clear()
			for value in arg.trim_prefix("--ids=").split(","):
				if not value.is_valid_int() or int(value) not in range(40):
					push_error("Invalid skill ID: " + value)
					quit(1)
					return
				ids.append(int(value))
		if arg.begins_with("--stills="):
			stills = arg.trim_prefix("--stills=")
			DirAccess.make_dir_recursive_absolute(stills)
	battle = _controller(LIVE if check else CARD)
	battle.played.connect(_cue)
	if check:
		var original := _controller(BASE)
		for reduced in [false, true]:
			progress.reduce_motion = reduced
			for speed in [1, 2]:
				for id in ids: _compare(original, id, speed)
		battle.sound.clear()
		print("ROSTER_CHECK ", "FAIL" if failed else "PASS", " skills=", ids.size(),
			" modes=4 ticks=", ids.size() * LENGTH * 4)
		quit(1 if failed else 0)


func _controller(path: String) -> Node:
	var node: Node = load(path).new()
	node.campaign_mode = true
	root.add_child(node)
	node.set_process(false)
	node.set_process_input(false)
	return node


func _setup(b: Node, id: int, speed := 1) -> void:
	var region := id / 8
	var first := region * 4
	var caster := id / 2 % 4
	root.get_node("Progress").party.assign([first, first + 1, first + 2, first + 3])
	b.stage_id = REGIONS[region]
	b.practice_run = false
	b.reset_game()
	b.practice_run = true
	b.start_battle()
	b.auto_mode = false
	b.speed = speed
	b.road.phase = "encounter"
	b.road.next_encounter = 1
	b.road.distance = b.road.markers[0]
	b.camera_x = b.road.distance
	b._spawn_encounter()
	var origin := Vector2(b.camera_x, 0)
	var response: bool = b._response_slot(caster) == id % 2
	var role: int = b._response_role(caster) if response else -1
	var melee := id in [0, 8, 10, 16, 26, 32]
	var support := role == 2 or id in [5, 20, 36, 37]
	var hero_x := 378 if melee or role in [0, 3] else (325 if support else 247)
	var enemy_x := 498 if melee else (726 if support else 577)
	var positions := [Vector2(hero_x, 713), Vector2(111, 608), Vector2(104, 875), Vector2(337, 882)]
	if support: positions[3] = Vector2(470, 854)
	for i in 4:
		var h: Dictionary = b.heroes[(caster + i) % 4]
		h.pos = origin + positions[i]
		h.anim = i * 0.18
		h.timer = 10.0
		h.move_speed = 0.0
		if id in [8, 20, 36]: h.hp -= 167
	var ally: Dictionary = b.heroes[(caster + 3) % 4]
	if id in [21, 36]:
		ally.hp = 0
		ally.state = "down"
		ally.dead_time = 1.0
		ally.death_landing_fx = true
	elif role == 2:
		ally.hp -= 220
		ally.recent_loss = 100
		ally.recent_time = 3.2
	var offsets := [Vector2.ZERO]
	if id in [0, 2, 8, 16, 19, 26, 28, 32, 34, 35, 39]:
		offsets.append(Vector2(90, -96))
	elif id in [7, 14, 38]:
		offsets.append_array([Vector2(117, -106), Vector2(117, 126)])
	elif id == 30:
		offsets.append(Vector2(151, -40))
	b.enemies.resize(offsets.size())
	b.wave_max_hp = 0
	for i in offsets.size():
		var enemy: Dictionary = b.enemies[i]
		enemy.pos = origin + Vector2(enemy_x, 713) + offsets[i]
		enemy.timer = 10.0
		enemy.special_cd = 10.0
		enemy.move_speed = 0.0
		b.wave_max_hp += enemy.max_hp
	if role in [0, 1, 3]:
		# Stage PREPARE close enough to the strike for a genuine successful response.
		var foe: Dictionary = b.enemies[0]
		b._begin_threat(foe, ["slam", "howl", "", "pounce"][role])
		foe.anim = foe.windup - CAST * DT - (0.64 if role == 1 else 0.32)


func _tick(b: Node, id: int, tick: int) -> void:
	if tick == CAST:
		var caster := id / 2 % 4
		if not b.use_skill(caster, id % 2): _fail("Cast rejected", id)
		b.heroes[caster].timer = 10.0
	if tick == LENGTH - 10:
		for u in b.heroes + b.enemies: u.move_speed = 40.0
	b._process(DT / b.speed)


func _fail(reason: String, id: int) -> void:
	if not failed: push_error("%s for skill %d at frame %d" % [reason, id, frame])
	failed = true


func _cue(kind: String, _screen: Vector2) -> void:
	cues.append(kind)
	if impact < 0 and (kind.begins_with("skill_") or kind in ["fire_hit", "slash_hit", "vault_hit", "break", "hymn"]):
		impact = frame % LENGTH
	if not check: print("CUE ", frame, " ", kind)


func _validate(id: int) -> void:
	var expected: Array = APPROVED.get(id, ["skill_%d" % id])
	if id in AIRBORNE:
		expected = ["launch_%d" % id]
		for i in (3 if id in [7, 14, 38] else 1): expected.append("skill_%d" % id)
	if cues != expected: _fail("Expected %s, heard %s" % [expected, cues], id)
	var caster := id / 2 % 4
	var role: int = battle._response_role(caster)
	if role >= 0 and battle._response_slot(caster) == id % 2 and id != 21:
		var result: String = ["guard", "disrupt", "heal", "evade"][role]
		if battle.response_stats[result] != 1: _fail("Failed response", id)
	if id in [21, 36] and battle.heroes[(caster + 3) % 4].hp <= 0: _fail("Failed revival", id)


func _state(b: Node) -> Array:
	return [b.state, b.clock, b.battle_time, b.camera_x, b.heroes, b.enemies, b.projectiles,
		b.road.phase, b.road.distance, b.stats, b.response_stats, b.response_feedback, b.guard_left,
		b.evade_left, b.presentation.hitstop_left, b.reaction_animations, b.coins, b.gems]


func _check_mesh(id: int) -> void:
	battle._sync_skill_meshes()
	if root.get_node("Progress").reduce_motion:
		if battle.response_fx.skills or battle.art != null: _fail("Unexpected mesh in Reduce Motion", id)
		return
	var art = battle.art
	if art == null or not battle.response_fx.skills:
		_fail("Missing mesh", id)
	elif art.front.mesh.get_surface_count() + art.back.mesh.get_surface_count() == 0 and not art.core.visible:
		_fail("Empty skill geometry", id)


func _compare(original: Node, id: int, speed: int) -> void:
	cues.clear()
	impact = -1
	_setup(original, id, speed)
	_setup(battle, id, speed)
	if battle.art != null or battle.response_fx.skills or battle.response_fx.front_world.get_child_count() != 5 \
			or battle.response_fx.back_world.get_child_count() != 5:
		_fail("Skill geometry survived restart", id)
	if not (battle.bursts.is_empty() and battle.flights.is_empty() and battle.cues.is_empty()
			and battle.sound.moving.is_empty() and battle.sound.echoes.is_empty()):
		_fail("Residual effects after reset", id)
	var paused := false
	for tick in LENGTH:
		frame = tick
		_tick(original, id, tick)
		_tick(battle, id, tick)
		# Exercise the same mesh upload as a graphical frame, including both
		# travel and impact for each of the moving skills.
		if tick == impact + 4 and impact >= 0: _check_mesh(id)
		if not paused and not battle.flights.is_empty(): _check_mesh(id)
		if not paused and not cues.is_empty():
			paused = true
			battle.paused = true
			var visuals := [battle.cues, battle.bursts, battle.flights].duplicate(true)
			battle._process(DT)
			if not battle.sound.frozen or visuals != [battle.cues, battle.bursts, battle.flights]:
				_fail("Pause did not hold effects", id)
			battle.paused = false
		if _state(original) != _state(battle): _fail("Combat diverged at speed %d" % speed, id)
	_validate(id)


func _process(_delta: float) -> bool:
	if check or not is_instance_valid(battle): return false
	if not pending.is_empty():
		if root.get_texture().get_image().save_png(pending) != OK: _fail("PNG write", ids[frame / LENGTH])
		pending = ""
	while frame < LENGTH * ids.size():
		var id: int = ids[frame / LENGTH]
		var tick := frame % LENGTH
		if tick == 0:
			cues.clear()
			impact = -1
			_setup(battle, id)
			battle.featured = id
			print("CHAPTER ", frame, " ", id, " ", battle.chapter_title())
		battle.tick = tick
		_tick(battle, id, tick)
		if tick == LENGTH - 1:
			_validate(id)
			# The last fade gives the mixer a frame to retire any long echo
			# before the next chapter or the off-line recorder exits.
			battle.sound.clear()
		frame += 1
		if stills.is_empty(): return false
		var delay := 4 if id in [0, 31, 33] else (10 if id in [5, 20, 36, 37] else 6)
		if impact >= 0 and tick == impact + delay:
			pending = stills.path_join("%02d.png" % id)
			return false
	print("ROSTER ", "FAIL" if failed else "PASS", " frames=", frame)
	quit(1 if failed else 0)
	return true
