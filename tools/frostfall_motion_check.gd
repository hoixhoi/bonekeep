extends SceneTree
## Pure winter motion, transformed hit bounds and Sky Vault's existing release timing.
const Motion = preload("res://scripts/frostfall_motion.gd")
const Fighter = preload("res://scripts/fighter.gd")
const STATES = ["idle","walk","attack","cast","special","stun","down","dead","revive","victory"]
var checks := 0
var failed := false
var sampling_complete := false
var battle_complete := false
var simulation_complete := false

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",label)

func actor(kind: String) -> Dictionary:
	return Fighter.make(7,kind,kind in Motion.KINDS.slice(0,4),Vector2(310,718),1000,30,100,120,1.4,150)

func near_rect(a: Rect2, b: Rect2) -> bool:
	return a.position.is_equal_approx(b.position) and a.size.is_equal_approx(b.size)

func check_sampling() -> void:
	var identity := Motion.sample(actor("dragoon"),0,true)
	for kind in Fighter.atlas:
		var unit := actor(kind)
		var winter := Motion.applies(unit)
		for state in STATES:
			unit["state"] = state
			var unchanged := true
			var bounded := true
			var reduced := true
			var legacy := true
			for frame in range(32):
				unit["anim"] = frame*0.047
				unit["released"] = unit["anim"] >= unit["windup"]
				unit["hurt"] = 0.19 if frame%5 == 0 else 0.0
				var before := unit.duplicate(true)
				var motion := Motion.sample(unit,frame*0.183,false,Fighter.atlas[kind]["poses"]["walk"].size())
				var transform := Motion.transform(unit["pos"],motion)
				unchanged = unchanged and unit == before
				bounded = bounded and absf(motion["angle"]) <= 0.0851 and motion["offset"].length() <= 42.001
				bounded = bounded and motion["scale"].x >= 0.95 and motion["scale"].x <= 1.06 and motion["scale"].y >= 0.94 and motion["scale"].y <= 1.06
				bounded = bounded and motion["shadow_scale"] >= 0.7599 and motion["shadow_scale"] <= 1.0 and transform.is_finite()
				reduced = reduced and Motion.sample(unit,frame,true) == identity
				legacy = legacy and (winter or motion == identity)
			verify(unchanged,"render sampling preserves every combat field %s/%s" % [kind,state])
			verify(bounded and reduced and legacy,"bounded motion, reduced motion and legacy identity %s/%s" % [kind,state])
	var grounded := actor("bard")
	for frame in range(30):
		var motion := Motion.sample(grounded,frame*0.1,false)
		verify((Motion.transform(grounded["pos"],motion)*Vector2.ZERO).is_equal_approx(grounded["pos"]),"idle breathing keeps planted foot %d" % frame)
	grounded["state"] = "walk"
	for count in [2,4]:
		grounded["anim"] = 0.083
		var start := Motion.sample(grounded,2.3,false,count)
		grounded["anim"] += count/Motion.WALK_FPS
		var end := Motion.sample(grounded,2.3,false,count)
		verify(is_equal_approx(start["angle"],end["angle"]) and start["offset"].is_equal_approx(end["offset"]) and start["scale"].is_equal_approx(end["scale"]),"walk motion repeats with catalog %d-frame cadence" % count)
	for kind in ["dragoon","frost_king"]:
		var unit := actor(kind)
		Fighter.attack(unit,100)
		unit["anim"] = unit["windup"]-0.001
		var windup := Motion.sample(unit,0,false)
		unit["released"] = true
		unit["anim"] = unit["windup"]+0.001
		var impact := Motion.sample(unit,0,false)
		unit["anim"] = unit["duration"]
		var recovery := Motion.sample(unit,0,false)
		verify(windup["angle"]*impact["angle"] < 0 and absf(recovery["angle"]) < 0.001,"anticipation, release and recovery read distinctly %s" % kind)
	for kind in ["ice_wraith","frost_drake"]:
		var unit := actor(kind)
		verify(Motion.sample(unit,0,false)["offset"].y < -2,"aerial idle lifts sprite above its grounded shadow %s" % kind)
		unit["state"] = "dead"
		verify(Motion.sample(unit,0,false)["offset"] == Vector2.ZERO,"fallen aerial creature rests on road %s" % kind)
	var skin := actor("golem")
	skin["skin"] = "frost_king"
	verify(Motion.applies(skin) and Motion.sample(skin,0,false) != identity,"boss visual skin selects winter motion")
	sampling_complete = true

func check_battle() -> void:
	var progress := root.get_node("Progress")
	var previous_reduced: bool = progress.reduce_motion
	progress.reduce_motion = false
	var battle: Node = load("res://scripts/battle.gd").new()
	battle.practice_run = true
	battle.camera_x = 120.0
	battle.clock = 2.7
	var unit := actor("dragoon")
	unit["hero_index"] = 16
	var target := actor("snow_yeti")
	target["id"] = 100
	target["pos"] = Vector2(600,760)
	battle.heroes.append(unit)
	battle.enemies.append(target)
	for kind in Motion.KINDS:
		unit["kind"] = kind
		unit["hero"] = kind in Motion.KINDS.slice(0,4)
		for state in STATES:
			unit["state"] = state
			unit["anim"] = 0.14
			var before := unit.duplicate(true)
			var data := Fighter.sprite(kind,Fighter.frame(unit))
			var factor: float = unit["height"]/data["base_height"]
			var local := Rect2(-data["pivot"]*factor,data["region"].size*factor)
			var transform := Motion.transform(battle._screen(unit["pos"]),battle._frost_motion(unit))
			var bounds: Rect2 = battle._sprite_rect(unit)
			var corners := [local.position,Vector2(local.end.x,local.position.y),local.end,Vector2(local.position.x,local.end.y)]
			var encloses := true
			for corner in corners: encloses = encloses and bounds.grow(0.01).has_point(transform*corner)
			verify(encloses and near_rect(bounds,transform*local) and unit == before,"selection bounds follow transformed sprite without gameplay edits %s/%s" % [kind,state])
	unit["kind"] = "warrior"
	unit["state"] = "idle"
	var original := Fighter.sprite("warrior",Fighter.frame(unit))
	var scale_factor: float = unit["height"]/original["base_height"]
	verify(near_rect(battle._sprite_rect(unit),Rect2(battle._screen(unit["pos"])-original["pivot"]*scale_factor,original["region"].size*scale_factor)),"legacy sprite bounds remain unchanged")
	unit["kind"] = "dragoon"
	unit["hero"] = true
	Fighter.attack(unit,target["id"],33)
	var start: Vector2 = unit["pos"]
	var target_hp: int = target["hp"]
	var landed := Vector2(target["pos"].x-118,target["pos"].y)
	verify(not Fighter.tick(unit,0.16),"Sky Vault has no early release")
	var before := unit.duplicate(true)
	var motion: Dictionary = battle._frost_motion(unit)
	var poses: Dictionary = Fighter.atlas.dragoon.poses
	verify(Fighter.frame(unit)==poses.attack_impact and Fighter.frame(unit,false,poses)==poses.cast_windup,"Sky Vault levels the rendered spear while preserving the original combat bounds pose")
	verify(not battle.effects.any(func(fx): return fx.kind=="vault_impact"),"airborne trail precedes the impact cue")
	verify(unit == before and unit["pos"] == start and target["hp"] == target_hp,"airborne rendering changes neither position nor damage")
	verify(motion["ground_offset"].is_equal_approx((landed-start)*0.5) and is_equal_approx(motion["offset"].y-motion["ground_offset"].y,-42),"Sky Vault visibly travels toward landing at the top of a 42px arc")
	verify(motion["shadow_scale"] < 0.8,"vault shadow contracts while airborne")
	verify(battle._hymn_foot(unit).is_equal_approx(battle._screen(start)+motion.ground_offset),"Hymn tracks the projected ground position of an airborne recipient")
	progress.reduce_motion = true
	verify(battle._frost_motion(unit)["offset"] == Vector2.ZERO,"reduced motion suppresses the vault travel and lift")
	verify(battle._hymn_foot(unit)==battle._screen(start),"reduced motion keeps the healing mark with the stationary recipient")
	progress.reduce_motion = false
	unit["anim"] = unit["windup"]-0.00001
	var final_air: Dictionary = battle._frost_motion(unit)
	verify((start+final_air["offset"]).distance_to(landed) < 0.01,"visual vault meets the actual landing continuously at release")
	verify(Fighter.tick(unit,0.00001),"original windup still emits the release once")
	battle._release_action(unit)
	verify(unit["pos"] == landed and target["hp"] == target_hp-245 and unit["evade"] == 1.6,"release owns the unchanged landing, damage and evade duration")
	verify(battle.effects.any(func(fx): return fx.kind=="vault_impact" and fx.b==target.pos+Vector2(0,-65)),"Sky Vault impact marks the struck target at release")
	verify(battle._frost_motion(unit)["offset"] == Vector2.ZERO and not Fighter.tick(unit,0.01),"post-release motion rests on actual feet without a second release")
	unit.anim = unit.windup + 0.18
	verify(Fighter.frame(unit) == poses.attack_impact, "Sky Vault holds the leveled spear through the impact pose")
	unit.anim = unit.windup + 0.21
	verify(Fighter.frame(unit) == poses.recovery, "Sky Vault moves directly from impact to recovery")
	# The render preview follows the same living-target fallback used by release.
	unit["pos"] = start
	Fighter.attack(unit,target["id"],33)
	unit["anim"] = 0.16
	target["hp"] = 0
	verify(battle._frost_motion(unit)["ground_offset"] == Vector2.ZERO,"missing living target degrades to an in-place arc")
	var replacement := actor("ice_slime")
	replacement["id"] = 101
	replacement["pos"] = Vector2(550,700)
	battle.enemies.append(replacement)
	verify(battle._frost_motion(unit)["ground_offset"].is_equal_approx((Vector2(432,700)-start)*0.5),"dead vault target uses the same replacement as release")
	unit["target"] = 999
	verify(battle._frost_motion(unit)["ground_offset"].is_equal_approx((Vector2(432,700)-start)*0.5),"removed vault target uses a living replacement safely")
	verify(battle.camera_x == 120.0 and battle.clock == 2.7,"render helpers do not advance camera or simulation time")
	battle.free()
	progress.reduce_motion = previous_reduced
	battle_complete = true

func check_simulation() -> void:
	var progress := root.get_node("Progress")
	var previous_reduced: bool = progress.reduce_motion
	var battles: Array[Node] = []
	for reduced in [false,true]:
		progress.reduce_motion = reduced
		var battle: Node = load("res://scripts/battle.gd").new()
		battle.stage_id = 27
		battle.practice_run = true
		battle.reset_game()
		battle.start_battle()
		battle.auto_mode = false
		battle.road.phase = "encounter"
		battle.road.next_encounter = 1
		battle._spawn_encounter()
		for i in range(battle.enemies.size()):
			battle.enemies[i]["pos"] = Vector2(545+i*40,650+i*35)
			battle.enemies[i]["hp"] = 20000
			battle.enemies[i]["max_hp"] = 20000
		verify(battle.use_skill(0,1,false),"simulation begins with a real Sky Vault %s" % reduced)
		verify(battle.use_skill(1,1,false),"simulation also exercises a real rune cast %s" % reduced)
		battles.append(battle)
	var matching := true
	var observed_motion := false
	var paused_motion := true
	var initial_hp: int = battles[0]._enemy_hp()
	for frame in range(180):
		var normal_motion: Dictionary
		for i in range(battles.size()):
			var battle: Node = battles[i]
			progress.reduce_motion = i == 1
			battle.speed = 2 if frame >= 90 else 1
			battle.paused = frame >= 50 and frame < 60
			var before: Dictionary = battle._frost_motion(battle.heroes[0])
			battle._process(1.0/60.0)
			for unit in battle.heroes+battle.enemies: battle._sprite_rect(unit)
			var after: Dictionary = battle._frost_motion(battle.heroes[0])
			if battle.paused: paused_motion = paused_motion and before == after
			if i == 0: normal_motion = after
			else: observed_motion = observed_motion or normal_motion != after
		matching = matching and battles[0].heroes == battles[1].heroes and battles[0].enemies == battles[1].enemies
		matching = matching and battles[0].projectiles == battles[1].projectiles and battles[0].stats == battles[1].stats
		matching = matching and battles[0].camera_x == battles[1].camera_x and battles[0].clock == battles[1].clock
	verify(observed_motion,"normal and reduced rendering visibly differ during a real fight")
	verify(matching and battles[0]._enemy_hp() < initial_hp,"normal and reduced rendering produce identical combat, positions, projectiles and camera at every step")
	verify(paused_motion,"pause freezes the sampled pose and vault travel")
	verify(is_equal_approx(battles[0].clock,260.0/60.0),"render motion follows the existing pause and x2 simulation clock")
	for battle in battles: battle.free()
	progress.reduce_motion = previous_reduced
	simulation_complete = true

func run() -> void:
	check_sampling()
	check_battle()
	check_simulation()
	verify(sampling_complete and battle_complete and simulation_complete,"all motion and battle checks reached completion")
	print("FROSTFALL_MOTION_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
