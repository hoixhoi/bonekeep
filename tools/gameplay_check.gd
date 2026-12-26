extends SceneTree
## Behavioral checks for walking, hit timing, ranged impacts, animation and bosses.
const Fighter = preload("res://scripts/fighter.gd")
var failed := false
var checks := 0
var game: Node
var p: Node
func _initialize() -> void: call_deferred("run")
func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",label)
func tap(pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = pos
	game._input(event)
func advance(seconds: float) -> void:
	var left := seconds
	while left > 0.0001:
		var dt := minf(left,0.05)
		game._process(dt)
		left -= dt
func fixture() -> void:
	game.reset_game()
	game.auto_mode = false
	game.speed = 1
	game.start_battle()
	game.road.phase = "encounter"
	game.road.next_encounter = 1
	game._spawn_encounter()
	for h in game.heroes:
		h["move_speed"] = 0.0
		h["timer"] = 9999.0
		h["pos"] = Vector2([500,250,350,260][h["id"]],[700,620,835,760][h["id"]])
	for i in range(game.enemies.size()):
		game.enemies[i]["hp"] = 1000
		game.enemies[i]["max_hp"] = 1000
		game.enemies[i]["pos"] = Vector2(600+i*90,700)
		game.enemies[i]["move_speed"] = 0.0
		game.enemies[i]["timer"] = 9999.0
	game.selected_id = game.enemies[0]["id"]
func run() -> void:
	p = root.get_node("Progress")
	p.save_path = "user://small_heroes_gameplay_check.cfg"
	p.coins = 1284
	p.gems = 36
	p.hero_ranks.assign(p._validated_list([0,0,0,0,0,0,0,0], p.BASE_HP.size(), p.MAX_RANK))
	p.skill_ranks.assign(p._validated_list([0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0], p.BASE_HP.size()*2, p.MAX_SKILL_RANK))
	p.party.assign([0,1,2,3])
	p.auto_enabled = false
	p.default_speed = 1
	game = load("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	await process_frame
	verify(game.heroes.size()==4 and game.enemies.is_empty(),"stage begins with the party, before enemies spawn")
	tap(Vector2(430,1470))
	verify(game.state=="battle","touch starts journey")
	var start: Vector2 = game.heroes[0]["pos"]
	advance(1.0)
	verify(game.heroes[0]["pos"].x>start.x and game.road.distance>0 and game.camera_x>0,"heroes and camera advance")
	var frame_a: int = Fighter.frame(game.heroes[0])
	advance(0.18)
	verify(Fighter.frame(game.heroes[0])!=frame_a,"walk animation advances to a different leg pose")
	while game.road.phase=="travel": advance(0.1)
	verify(game.enemies[0]["pos"].x-game.camera_x>864,"monsters spawn beyond the right edge")
	var enemy_x: float = game.enemies[0]["pos"].x
	var distance: float = game.road.distance
	verify(not game.use_skill(0,0,false),"melee skill cannot hit distant enemies")
	advance(0.4)
	verify(game.enemies[0]["pos"].x<enemy_x,"monsters walk left toward the party")
	verify(is_equal_approx(game.road.distance,distance),"route progress freezes during an encounter")
	verify(game.stats["melee_hits"]==0,"melee causes no damage before reaching the opponent")
	fixture()
	var target: Dictionary = game.enemies[0]
	var before_hp: int = target["hp"]
	var before_mp: float = game.heroes[1]["mp"]
	verify(game.use_skill(1,0),"wizard can cast at range")
	verify(game.heroes[1]["mp"]==before_mp-32 and not game.use_skill(1,0,false),"MP is charged once and cooldown blocks repeat")
	advance(0.25)
	verify(target["hp"]==before_hp and game.projectiles.is_empty(),"cast wind-up deals no instant damage")
	advance(0.2)
	verify(target["hp"]==before_hp and not game.projectiles.is_empty(),"release launches a travelling fireball")
	advance(0.9)
	verify(target["hp"]==before_hp-110 and game.stats["projectile_hits"]>0,"fireball damage occurs on impact")
	fixture()
	target = game.enemies[0]
	before_hp = target["hp"]
	verify(game.use_skill(0,1),"shield bash begins in melee range")
	advance(0.25)
	verify(target["hp"]==before_hp,"melee wind-up has no premature hit")
	advance(0.15)
	verify(target["hp"]==before_hp-52 and game.heroes[0]["shield"]==85 and target["stun"]>0,"strike frame damages, shields, and stuns")
	advance(0.4)
	verify(target["hp"]==before_hp-52,"one attack cannot apply its hit twice")
	fixture()
	target = game.enemies[0]
	before_hp = target["hp"]
	game.use_skill(0,0)
	target["pos"].x = 850
	advance(0.45)
	verify(target["hp"]==before_hp,"melee misses a target that leaves reach during wind-up")
	fixture()
	game.heroes[0]["hp"] = 0
	Fighter.state(game.heroes[0],"down")
	verify(Fighter.frame(game.heroes[0])==Fighter.atlas[game.heroes[0].kind].poses.falling,"fallen hero starts with falling pose")
	verify(game.use_skill(2,0),"cleric casts revival heal")
	advance(0.45)
	verify(game.heroes[0]["hp"]==85 and game.heroes[0]["state"]=="revive","heal revives and starts recovery animation")
	advance(0.7)
	verify(game.heroes[0]["state"]!="down" and game.heroes[0]["state"]!="revive","revived hero returns to action")
	for id in range(8):
		fixture()
		if id == 4:
			for h in game.heroes: h["hp"] -= 100
		verify(game.use_skill(id/2,id%2),"skill %d is usable with a valid target" % id)
		advance(0.45)
	fixture()
	game.heroes[1]["mp"] = 0
	verify(not game.use_skill(1,1,false),"insufficient MP blocks casting")
	var before_clock: float = game.clock
	var before_pos: Vector2 = game.heroes[0]["pos"]
	tap(Vector2(820,40))
	advance(0.5)
	verify(game.clock==before_clock and game.heroes[0]["pos"]==before_pos,"pause freezes simulation and animations")
	tap(Vector2(430,550))
	verify(not game.paused,"touch resumes")
	tap(Vector2(770,1460))
	before_clock = game.clock
	advance(0.1)
	verify(game.speed==2 and is_equal_approx(game.clock-before_clock,0.2),"2x accelerates the same simulation")
	# A dead target must never redirect an in-flight shot to a new enemy.
	fixture()
	target = game.enemies[0]
	game._launch(game.heroes[1],target,110,"fireball",Color.WHITE,2)
	target["hp"] = 0
	var other_hp: int = game.enemies[1]["hp"]
	for i in range(60): game._tick_projectiles(0.05)
	verify(game.projectiles.is_empty() and game.enemies[1]["hp"]==other_hp,"dead-target projectiles expire without ghost or splash hits")
	# Traverse the real route; reaching 100% must not itself win the stage.
	game.reset_game()
	game.auto_mode = true
	game.speed = 1
	game.start_battle()
	var elapsed := 0.0
	while game.road.phase!="boss" and game.state=="battle" and elapsed<240:
		advance(0.1)
		elapsed += 0.1
	verify(game.road.cleared==game.max_waves and game.road.boss_spawned,"all scheduled encounters lead to one boss")
	verify(is_equal_approx(game.road.fraction(),1.0) and game.state=="battle" and not game.road.boss_defeated,"arrival at 100% route is not victory")
	while game.state not in ["won","lost"] and elapsed<300:
		advance(0.1)
		elapsed += 0.1
	verify(game.state=="won" and game.road.boss_defeated and game.boss["hp"]==0,"boss death wins after its defeat animation")
	verify(game.stats["boss_specials"]>0,"boss performs a telegraphed special attack")
	verify(game.heroes[0]["state"]=="victory" and Fighter.frame(game.heroes[0])==9,"surviving heroes use their victory pose")
	verify(game.stats["melee_hits"]>0 and game.stats["projectile_hits"]>0,"real stage uses both melee and ranged damage")
	print("JOURNEY: ",snapped(elapsed,0.1),"s; ",game.stats)
	tap(Vector2(430,1470))
	verify(game.state=="ready" and game.road.distance==0 and game.boss.is_empty(),"restart resets route and boss")
	game.start_battle()
	for h in game.heroes: h["hp"]=0
	advance(0.1)
	verify(game.state=="lost" and not game.road.boss_defeated,"party defeat cannot award stage victory")
	# Atlas data is ready for every required actor and action.
	var atlas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Fighter.MAP_PATH))["actors"]
	var atlas_ok := atlas.size()==64
	for kind in atlas:
		atlas_ok = atlas_ok and atlas[kind]["frames"].size()=={"actions18":18,"actions5":5}[atlas[kind]["layout"]]
		for box in atlas[kind]["frames"]:
			atlas_ok = atlas_ok and box[2]>0 and box[3]>0
	verify(atlas_ok,"all sixty-four actor types have their declared authored poses")
	for suffix in ["", ".tmp"]:
		var path: String = ProjectSettings.globalize_path(p.save_path+suffix)
		if FileAccess.file_exists(path): DirAccess.remove_absolute(path)
	print("MOVEMENT_ANIMATION_COMBAT_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
