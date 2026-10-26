extends SceneTree
## Capture or compare gameplay evidence across a display-only asset update.
## Run with -- --output=/tmp/result.json [--baseline=/tmp/baseline.json].
const Fighter = preload("res://scripts/fighter.gd")
var records: Dictionary = {}
var checks := 0
var failed := false

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",message)

func vector(value: Vector2) -> Array:
	return [value.x,value.y]

func actor(kind: String, x: float) -> Dictionary:
	var hero: bool = Fighter.atlas[kind].category == "heroes"
	var unit := Fighter.make(0 if hero else 100,kind,hero,Vector2(x,710),1000,31,100,50,1,180 if hero else 240)
	unit.merge({"hold":0.0,"move_key":"slam","pose":"","pose_time":0.0,"hero_index":0 if hero else -1})
	unit.boss = Fighter.atlas[kind].category == "bosses"
	if unit.boss:
		unit.skin = kind
		unit.kind = "skeleton"
	return unit

func install(battle: Node, unit: Dictionary) -> void:
	battle.heroes.clear()
	battle.enemies.clear()
	battle.reaction_animations.clear()
	if unit.hero: battle.heroes.append(unit)
	else: battle.enemies.append(unit)

func capture_edges(battle: Node) -> void:
	var result := {}
	for kind in Fighter.atlas:
		var samples := []
		for x in [4.0,35.0,432.0,829.0,860.0]:
			for reaction in ["failed","disrupt","revive","evade","guard","evade_recoil"]:
				var unit := actor(kind,x)
				install(battle,unit)
				unit.state = "revive" if reaction == "revive" else "stun"
				for elapsed in [0.0,0.09,0.10,0.159,0.16,0.179,0.18,0.25,0.5,0.79,0.92,0.999,1.0]:
					unit.anim = elapsed
					battle.reaction_animations[unit.id] = {"kind":reaction,"elapsed":elapsed,"duration":1.0}
					var before: Dictionary = unit.duplicate(true)
					samples.append(vector(battle._reaction_foot(unit)))
					battle._sprite_rect(unit)
					verify(unit == before,"render sampling is pure: %s/%s" % [kind,reaction])
			for reaction in ["failed","disrupt","revive"]:
				var unit := actor(kind,x)
				install(battle,unit)
				battle._start_reaction_animation(unit,reaction,1.0)
				for step in range(65):
					Fighter.tick(unit,1.0/60.0)
					battle._tick_reaction_animations(1.0/60.0)
					samples.append([vector(unit.pos),vector(battle._reaction_foot(unit)),unit.hp])
			var dead := actor(kind,x)
			install(battle,dead)
			dead.hp = 0
			for age in [0.0,0.19,0.20,0.5,1.0]:
				dead.dead_time = age
				samples.append(vector(battle._reaction_foot(dead)))
		result[kind] = samples
	records["edge_reactions"] = result

func capture_releases() -> void:
	var result := {}
	for kind in Fighter.atlas:
		var samples := []
		for action in ["attack","cast","special"]:
			var unit := actor(kind,432)
			Fighter.attack(unit,123,9 if action == "cast" else -1,action == "special")
			var target_hp := 1000
			var releases := []
			for step in range(120):
				if Fighter.tick(unit,1.0/60.0):
					target_hp -= unit.damage
					releases.append(step)
				samples.append([action,step,unit.state,unit.released,target_hp,unit.anim,unit.timer])
			verify(releases.size() == 1,"exactly one action release: %s/%s" % [kind,action])
		result[kind] = samples
	records["release_events"] = result

func combat_state(battle: Node) -> Dictionary:
	var units := []
	for unit in battle.heroes+battle.enemies:
		units.append([unit.id,unit.kind,vector(unit.pos),unit.hp,unit.state,unit.released,unit.skill,unit.anim,unit.mp,unit.cd])
	return {"units":units,"camera":battle.camera_x,"clock":battle.clock,"state":battle.state,"stats":battle.stats.duplicate(true),"responses":battle.response_stats.duplicate(true)}

func capture_selection(progress: Node) -> void:
	var battle: Node = load("res://scripts/battle.gd").new()
	battle.camera_x = 120.0
	battle.clock = 2.7
	var result := {}
	var previous_reduced: bool = progress.reduce_motion
	for kind in Fighter.atlas:
		var samples := []
		for reduced in [false,true]:
			progress.reduce_motion = reduced
			for position_height in [Vector2(12,140),Vector2(432,220),Vector2(850,360)]:
				var unit := actor(kind,position_height.x+120)
				unit.height = position_height.y
				for state in ["idle","walk","attack","cast","special","stun","down","dead","revive","victory"]:
					unit.state = state
					unit.hp = 0 if state in ["down","dead"] else 1000
					unit.skill = 9 if state == "cast" else -1
					unit.windup = 1.1 if state == "special" else 0.32
					for age in [0.0,0.19,0.20,0.32,0.52,0.8,1.6]:
						unit.anim = age
						unit.released = age >= unit.windup
						var before: Dictionary = unit.duplicate(true)
						var rect: Rect2 = battle._selection_rect(unit) if battle.has_method("_selection_rect") else battle._sprite_rect(unit)
						samples.append([vector(rect.position),vector(rect.size)])
						verify(unit == before,"target bounds preserve actor: "+kind)
		result[kind] = samples
	progress.reduce_motion = previous_reduced
	battle.free()
	records["legacy_click_bounds"] = result

func capture_campaign(progress: Node) -> void:
	var result := {}
	for stage in [0,6,12,18,24,27,29]:
		var first: int = 4*mini(stage/6,4)
		progress.party.assign([first,first+1,first+2,first+3])
		var battle: Node = load("res://scenes/campaign_battle.tscn").instantiate()
		battle.stage_id = stage
		battle.practice_run = true
		root.add_child(battle)
		battle.set_process(false)
		battle.reset_game()
		battle.start_battle()
		battle.auto_mode = true
		battle.road.phase = "encounter"
		battle.road.next_encounter = 1
		battle._spawn_encounter()
		for i in range(battle.enemies.size()):
			battle.enemies[i].pos = Vector2(500+i*45,650+i*30)
		var samples := []
		for step in range(360):
			battle.paused = step >= 60 and step < 75
			battle.speed = 2 if step >= 180 else 1
			battle._process(1.0/60.0)
			for unit in battle.heroes+battle.enemies: battle._sprite_rect(unit)
			samples.append(combat_state(battle))
		result[str(stage)] = samples
		battle.free()
	records["campaign"] = result

func run() -> void:
	seed(1983)
	var progress := root.get_node("Progress")
	progress.save_path = "user://display_parity.cfg"
	progress.save_progress()
	var initial_save := FileAccess.get_file_as_bytes(progress.save_path)
	var battle: Node = load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(battle)
	battle.set_process(false)
	battle.presentation.enabled = false
	battle.camera_x = 0
	capture_edges(battle)
	capture_releases()
	capture_selection(progress)
	verify(FileAccess.get_file_as_bytes(progress.save_path) == initial_save,"render and reaction fixtures preserve save bytes")
	records["initial_save"] = initial_save.hex_encode()
	battle.free()
	capture_campaign(progress)
	progress.save_progress()
	records["final_save"] = FileAccess.get_file_as_bytes(progress.save_path).hex_encode()
	var output := "/tmp/bonekeep-display-parity.json"
	var baseline := ""
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): output = argument.trim_prefix("--output=")
		if argument.begins_with("--baseline="): baseline = argument.trim_prefix("--baseline=")
	# Full precision preserves the raw engine floats for exact comparisons.
	var serialized := JSON.stringify(records,"",true,true)
	var file := FileAccess.open(output,FileAccess.WRITE)
	verify(file != null,"output opens")
	if file != null:
		file.store_string(serialized+"\n")
		file.close()
	if not baseline.is_empty():
		verify(FileAccess.file_exists(baseline),"baseline exists")
		if FileAccess.file_exists(baseline):
			var expected_text := FileAccess.get_file_as_string(baseline)
			verify(serialized+"\n" == expected_text,"unchanged serialized baseline bytes")
			var expected = JSON.parse_string(expected_text)
			var actual = JSON.parse_string(serialized)
			for section in records:
				verify(actual[section] == expected.get(section),"unchanged baseline: "+section)
	print("DISPLAY_PARITY_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
