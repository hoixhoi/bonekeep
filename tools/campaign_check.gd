extends SceneTree
## Real menu, battle, upgrade, and persistence checks. Uses an isolated save.
var failed := false
var checks := 0
var p: Node
const CHECK_SAVE = "user://small_heroes_campaign_check.cfg"
func _initialize() -> void:
	call_deferred("run")
func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ", label)
func tap(game: Node, pos: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = pos
	game._input(event)
func defaults() -> void:
	p.coins = 1284
	p.gems = 36
	p.hero_ranks.assign(p._validated_list([0, 0, 0, 0, 0, 0, 0, 0], p.BASE_HP.size(), p.MAX_RANK))
	p.skill_ranks.assign(p._validated_list([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], p.BASE_HP.size()*2, p.MAX_SKILL_RANK))
	p.stars.assign(p._validated_list([0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0], p.STAGES.size(), 3))
	p.party.assign([0, 1, 2, 3])
	p.auto_enabled = false
	p.default_speed = 1
	p.show_damage = true
	p.reduce_motion = false
func simulate(game: Node, limit: float = 360.0) -> void:
	var fight = game.battle
	fight.set_process(false)
	if fight.state == "ready": fight.start_battle()
	fight.auto_mode = true
	fight.speed = 1
	var elapsed := 0.0
	while fight.state not in ["won", "lost"] and elapsed < limit:
		fight._process(0.1)
		elapsed += 0.1
	print("STAGE ", fight.stage_id + 1, ": ", fight.state, " encounters=", fight.road.cleared, " boss=", fight.road.boss_defeated, " stars=", fight.run_stars, " seconds=", snapped(elapsed, 0.1))
func run() -> void:
	p = root.get_node("Progress")
	p.save_path = CHECK_SAVE
	defaults()
	var game = load("res://scenes/game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	await process_frame
	verify(game.screen == "home", "starts at camp")
	tap(game, game.CAMP_CONTINUE_RECT.get_center())
	verify(game.stage_modal and game.selected_stage == 0, "Camp Continue opens the next campaign stage")
	tap(game, Vector2(760, 290))
	p.stars.fill(3)
	tap(game, game.CAMP_CONTINUE_RECT.get_center())
	verify(game.stage_modal and game.selected_stage == p.STAGES.size() - 1, "Camp replay opens the final stage after campaign completion")
	tap(game, Vector2(20, 100))
	verify(game.screen == "home" and not game.stage_modal, "tapping the Camp backdrop dismisses stage detail")
	p.stars.fill(0)
	tap(game, game.CAMP_HEROES_RECT.get_center())
	verify(game.screen == "heroes" and game.battle == null, "Camp training opens Heroes")
	tap(game, game._nav_rect(0).get_center())
	tap(game, game.CAMP_STAGES_RECT.get_center())
	verify(game.screen == "stages" and game.battle == null, "Camp stage selection opens Campaign")
	for region in range(game.REGION_NAMES.size()):
		tap(game, game._region_tab_rect(region).get_center())
		verify(game.stage_page == region, "region tab opens page %d" % (region + 1))
		var last_stage: int = region * 6 + 5
		tap(game, game._stage_rect(last_stage).get_center())
		verify(game.stage_modal and game.selected_stage == last_stage, "last stage card matches region %d" % (region + 1))
		tap(game, Vector2(760, 290))
	tap(game, game._region_tab_rect(0).get_center())
	tap(game, game._stage_rect(1).get_center())
	verify(game.stage_modal and game.selected_stage == 1, "touch stage details")
	tap(game, Vector2(430, 1160))
	verify(game.battle == null and not game.start_stage(1), "locked stage cannot start")
	tap(game, Vector2(760, 290))
	verify(not game.stage_modal, "close stage detail")
	tap(game, game._nav_rect(2).get_center())
	verify(game.screen == "heroes", "touch hero tab")
	var coins_before: int = p.coins
	var hp_before: int = p.hero_hp(0)
	tap(game, game.HERO_LEVEL_RECT.get_center())
	verify(p.hero_ranks[0] == 1 and p.coins == coins_before - 180, "hero upgrade pays exact cost")
	verify(p.hero_hp(0) > hp_before and p.hero_attack(0) > 28, "hero upgrade increases stats")
	tap(game, game._hero_skill_rect(0).get_center())
	tap(game, game.HERO_SKILL_UPGRADE_RECT.get_center())
	verify(p.skill_ranks[0] == 1 and p.gems == 30, "skill upgrade pays exact cost")
	verify(is_equal_approx(p.skill_power(0), 1.25), "hero and skill bonuses combine")
	tap(game, game.HERO_SKILL_CLOSE_RECT.get_center())
	tap(game, game._hero_card_rect(1).get_center())
	verify(game.selected_hero == 1, "choose wizard")
	p.coins = 0
	verify(not p.upgrade_hero(1) and p.hero_ranks[1] == 0 and p.coins == 0, "unaffordable level does not mutate")
	p.gems = 0
	verify(not p.upgrade_skill(2) and p.skill_ranks[2] == 0, "unaffordable skill does not mutate")
	p.coins = 1104
	p.gems = 30
	tap(game, Vector2(740, 1470))
	verify(game.screen == "options", "touch options tab")
	for y in [285, 424, 563, 702]:
		tap(game, Vector2(735, y))
	verify(p.auto_enabled and p.default_speed == 2 and not p.show_damage and p.reduce_motion, "all preferences toggle")
	verify(p.skill_sound, "skill sound defaults on for existing saves")
	tap(game, Vector2(735, 800))
	verify(not p.skill_sound, "mute skill sounds")
	p.hero_ranks[3] = p.MAX_RANK
	p.skill_ranks[7] = p.MAX_SKILL_RANK
	verify(not p.upgrade_hero(3) and not p.upgrade_skill(7), "upgrade caps enforced")
	p.hero_ranks[3] = 0
	p.skill_ranks[7] = 0
	game.show_page("stages")
	tap(game, game._stage_rect(0).get_center())
	tap(game, Vector2(430, 1160))
	verify(game.screen == "battle" and game.battle.stage_id == 0, "launch first stage by touch")
	verify(game.battle.enemies.is_empty() and game.battle.max_waves == 3 and game.battle.road.phase == "travel", "campaign begins with travel before its encounters and boss")
	verify(game.battle.hero_max_hp[0] == p.hero_hp(0) and game.battle.hero_damage[0] == p.hero_attack(0), "campaign uses upgraded hero stats")
	verify(game.battle._skill_value(0, 100) == roundi(100*p.skill_power(0)), "campaign uses upgraded skill power")
	verify(game.battle.sound.muted, "campaign honors mute preference")
	verify(game.battle.auto_mode and game.battle.speed == 2, "campaign uses saved Auto and speed options")
	var gems_before: int = p.gems
	simulate(game)
	verify(game.battle.state == "won" and p.stars[0] > 0 and p.is_unlocked(1) and game.battle.road.boss_defeated, "boss victory earns stars and unlocks stage two")
	verify(p.gems == gems_before + 3, "first clear gem reward")
	coins_before = p.coins
	game._on_battle_finished(true, {"stage": 0, "stars": 3})
	verify(p.coins == coins_before, "duplicate result cannot double award")
	tap(game.battle, Vector2(430, 1470))
	verify(game.screen == "stages" and game.battle == null, "result returns to campaign")
	await process_frame
	verify(game.start_stage(1), "start newly unlocked stage")
	game.battle.set_process(false)
	game.battle.coins += 25
	coins_before = game.battle.coins
	tap(game.battle, Vector2(820, 40))
	tap(game.battle, Vector2(430, 650))
	verify(game.screen == "home" and p.coins == coins_before and p.stars[1] == 0, "retreat retains earned coins without clear")
	await process_frame
	p.stars[0] = 1
	gems_before = p.gems
	coins_before = p.coins
	var reward: Dictionary = p.complete_stage(0, 3)
	verify(not reward["first_clear"] and p.coins == coins_before + 40 and p.gems == gems_before + 2, "replay rewards new best stars")
	reward = p.complete_stage(0, 1)
	verify(p.stars[0] == 3 and reward["gems"] == 0, "lower replay preserves best and gives no duplicate gems")
	p.save_progress()
	verify(p.last_save_error == OK, "atomic save succeeds")
	coins_before = p.coins
	gems_before = p.gems
	defaults()
	p.load_progress()
	verify(p.coins == coins_before and p.gems == gems_before and p.hero_ranks[0] == 1 and p.skill_ranks[0] == 1 and p.stars[0] == 3, "save reload preserves wallet and progression")
	verify(not p.skill_sound, "mute survives reload")
	verify(p.auto_enabled and p.default_speed == 1 and not p.show_damage and p.reduce_motion, "save reload preserves battle and display options")
	# Later stages are achievable with the permanent upgrades they encourage.
	p.hero_ranks.assign(p._validated_list([8, 8, 8, 8, 8, 8, 8, 8], p.BASE_HP.size(), p.MAX_RANK))
	p.skill_ranks.assign(p._validated_list([2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2, 2], p.BASE_HP.size()*2, p.MAX_SKILL_RANK))
	for stage in range(1, 6):
		verify(game.start_stage(stage), "stage %d unlocked in sequence" % (stage + 1))
		simulate(game)
		verify(game.battle.state == "won", "upgraded party can clear stage %d" % (stage + 1))
		game._return_from_battle()
		await process_frame
	verify(p.cleared_stages() == 6 and p.next_stage() == 6, "completed Windridge opens Crystal Caverns")
	var legacy := ConfigFile.new()
	legacy.set_value("progress", "coins", 907)
	legacy.set_value("progress", "gems", 14)
	legacy.save(CHECK_SAVE)
	p.load_progress()
	verify(p.coins == 907 and p.gems == 14 and p.hero_ranks == p._validated_list([],p.BASE_HP.size(),p.MAX_RANK) and p.stars.size() == p.STAGES.size() and p.party == [0, 1, 2, 3], "legacy wallet migrates without losing currency")
	for suffix in ["", ".tmp"]:
		var path := ProjectSettings.globalize_path(CHECK_SAVE + suffix)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	game.queue_free()
	await preload("res://tools/audio_test.gd").drain(self)
	print("CAMPAIGN_CHECK: ", "FAIL" if failed else "PASS", " (", checks, " assertions)")
	quit(1 if failed else 0)
