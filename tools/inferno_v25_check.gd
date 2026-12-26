extends SceneTree
## Real campaign integration, old-save migration and new ability release checks.
var p: Node
var b: Node
var checks := 0
var failed := false

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ", message)

func tap(node: Node, point: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = point
	node._input(event)

func advance(seconds: float) -> void:
	for frame in range(ceili(seconds * 60)):
		b._process(minf(1.0/60.0, seconds - frame/60.0))

func arena(stage: int = 12) -> Dictionary:
	b.stage_id = stage
	b.reset_game()
	b.presentation.enabled = false
	b.start_battle()
	b.auto_mode = false
	b.speed = 1
	b.road.phase = "encounter"
	b.road.next_encounter = 1
	b._spawn_encounter()
	for h in b.heroes:
		h.pos = Vector2(350,700)
		h.timer = 999
		h.move_speed = 0
		h.damage = 0
	for e in b.enemies:
		e.pos = Vector2(490,700)
		e.hp = 5000
		e.max_hp = 5000
		e.timer = 999
		e.move_speed = 0
		e.special_cd = 999
	b.threat_gap = 999
	return b.enemies[0]

func run() -> void:
	p = root.get_node("Progress")
	p.save_path = "user://inferno_v25_check.cfg"
	# A real v24 save has eight ranks, sixteen skills, twelve clears and schema 4.
	var old := ConfigFile.new()
	old.set_value("progress", "schema", 4)
	old.set_value("progress", "coins", 5320)
	old.set_value("progress", "gems", 173)
	old.set_value("heroes", "ranks", [1,2,3,4,5,6,7,8])
	old.set_value("heroes", "skills", [1,0,2,0,3,0,4,0,1,0,2,0,3,0,4,0])
	old.set_value("heroes", "party", [7,4,6,5])
	old.set_value("campaign", "stars", [3,2,1,3,2,1,3,2,1,3,2,1])
	old.set_value("options", "reduce_motion", true)
	verify(old.save(p.save_path) == OK, "v24 save fixture writes")
	p.load_progress()
	verify(p.hero_ranks == p._validated_list([1,2,3,4,5,6,7,8],p.BASE_HP.size(),p.MAX_RANK), "old hero upgrades survive with zero ranks for appended heroes")
	verify(p.skill_ranks == p._validated_list([1,0,2,0,3,0,4,0,1,0,2,0,3,0,4,0],p.BASE_HP.size()*2,p.MAX_SKILL_RANK), "old skills survive with zero ranks for appended skills")
	verify(p.stars == p._validated_list([3,2,1,3,2,1,3,2,1,3,2,1],p.STAGES.size(),3), "existing stars survive and appended stages start uncleared")
	verify(p.coins == 5320 and p.gems == 173 and p.party == [7,4,6,5] and p.reduce_motion, "migration retains wallet, party and options")
	verify(p.is_unlocked(12) and not p.is_unlocked(13) and p.next_stage() == 12, "completed v24 opens only Ashen Approach")
	for slot in range(4): verify(p.choose_hero(slot,8+slot), "new hero %d selectable" % (8+slot))
	verify(not p.choose_hero(0,p.BASE_HP.size()) and not p.upgrade_hero(p.BASE_HP.size()) and not p.upgrade_skill(p.BASE_HP.size()*2), "roster and skill bounds reject invalid IDs")
	p.save_progress()
	p.party.assign([0,1,2,3])
	p.load_progress()
	verify(p.party == [8,9,10,11], "new four-hero party persists through reload")
	verify(p.upgrade_hero(11) and p.upgrade_skill(23), "last hero and skill can be trained")
	p.hero_ranks.fill(0)
	p.skill_ranks.fill(0)
	p.reduce_motion = false
	p.auto_enabled = false
	p.default_speed = 1
	var menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	menu.show_page("heroes")
	verify(menu._visible_heroes().slice(8, 12) == [8, 9, 10, 11], "the roster includes all four Inferno training cards")
	for i in range(4):
		tap(menu, menu._hero_card_rect(8 + i).get_center())
		verify(menu.selected_hero == 8+i, "Inferno hero %d training card responds" % (8+i))
	tap(menu, menu.HERO_PARTY_RECT.get_center())
	verify(menu.party_modal, "party roster opens from Inferno hero training")
	tap(menu,menu._hero_card_rect(11).get_center())
	verify(p.party[0] == 11 and p.party[3] == 8, "new heroes swap without duplicates through picker")
	tap(menu,menu.PARTY_DONE.get_center())
	menu.show_page("stages")
	tap(menu,menu._region_tab_rect(2).get_center())
	verify(menu.stage_page == 2, "third campaign region responds by touch")
	tap(menu,menu._stage_rect(12).get_center())
	verify(menu.stage_modal and menu.selected_stage == 12 and not menu.start_stage(13), "new cards route correctly and locked stages stay locked")
	p.party.assign([8,9,10,11])
	verify(menu.start_stage(12), "new campaign starts through the normal menu")
	b = menu.battle
	b.set_process(false)
	verify(b.campaign_mode and b.heroes.map(func(h): return h.kind) == ["samurai","frost_mage","priest","beast_tamer"], "battle loads distinct new hero identities")
	for i in range(4):
		verify(b._response_role(i) == i and b._logical_slot(i,1) == 1 and b._skill_rect(i,1).position.x > b._skill_rect(i,0).position.x, "new hero %d has its right-side response" % (8+i))
	var e := arena()
	var mp: float = b.heroes[0].mp
	verify(b.use_skill(0,0) and not b.use_skill(0,0,false), "Blade Storm consumes MP and starts cooldown once")
	verify(b.heroes[0].mp == mp-28, "Blade Storm exact MP cost")
	advance(0.4)
	verify(e.hp < 5000 and b.enemies[1].hp < 5000, "Blade Storm damages multiple nearby enemies at release")
	e = arena()
	verify(b.use_skill(1,0), "Ice Lance can cast")
	e = b._find_unit(b.heroes[1].target)
	advance(1.1)
	verify(e.hp == 4820 and e.root > 0 and b.stats.projectile_hits == 1, "Ice Lance lands once for 180 damage and roots")
	e = arena()
	b._begin_threat(e,"howl")
	e.anim = e.windup-0.45
	verify(b.use_skill(1,1), "Blizzard accepts an interruptible windup")
	advance(0.2)
	verify(b.response_stats.disrupt == 1 and e.released and e.stun > 0 and e.root > 0, "Blizzard cancels the real attack and applies frost")
	arena()
	for h in b.heroes: h.hp -= 150
	var hp: int = b._party_hp()
	verify(b.use_skill(2,0), "Holy Light can cast")
	advance(0.45)
	verify(b._party_hp() == hp+420, "Holy Light heals all four living allies")
	arena()
	b.heroes[0].hp = 0
	b.heroes[0].state = "down"
	b.heroes[0].pos.x = 180
	verify(b.use_skill(2,1), "Sanctuary targets the fallen ally")
	advance(0.25)
	verify(b.heroes[0].hp > 0 and b.heroes[0].shield == 55 and b.heroes[0].state == "revive", "Sanctuary revives and shields at the landing position")
	e = arena()
	verify(b.use_skill(3,0), "Whip Lash can cast")
	e = b._find_unit(b.heroes[3].target)
	advance(0.45)
	verify(e.hp == 4870 and e.root > 0, "Whip Lash damages and roots on release")
	e = arena()
	b._begin_threat(e,"pounce")
	e.anim = e.windup-0.12
	hp = b._party_hp()
	verify(b.use_skill(3,1), "Summon Fang can respond to a pounce")
	advance(0.85)
	verify(b._party_hp() == hp and b.response_stats.evade == 1 and e.hp < 5000, "Summon Fang avoids damage and lands its spirit counter")
	e = arena()
	b._begin_threat(e,"slam")
	e.anim = e.windup-0.12
	hp = b._party_hp()
	verify(b.use_skill(0,1), "Guard Stance can respond to a slam")
	advance(0.25)
	verify(b._party_hp() == hp and b.response_stats.guard == 1, "Guard Stance prevents the timed slam")
	var clock: float = b.clock
	var charges: int = b.heroes[0].charges
	b.paused = true
	advance(0.8)
	verify(b.clock == clock and b.heroes[0].charges == charges and not b.use_skill(1,0), "pause freezes new hero combat and rejects input")
	b.paused = false
	menu._return_from_battle()
	await process_frame
	# Full journey smoke runs use obtainable permanent upgrades, not fixture kills.
	p.hero_ranks.fill(12)
	p.skill_ranks.fill(3)
	p.stars.fill(0)
	for stage in range(12): p.stars[stage] = 3
	p.party.assign([8,9,10,11])
	for stage in range(12,18):
		verify(menu.start_stage(stage), "stage %d unlocks in sequence" % (stage+1))
		b = menu.battle
		b.set_process(false)
		b.auto_mode = true
		b.start_battle()
		var elapsed := 0.0
		while b.state not in ["won","lost"] and elapsed < 600:
			b._process(0.1)
			elapsed += 0.1
		print("INFERNO STAGE ",stage+1,": ",b.state," in ",snapped(elapsed,0.1),"s; HP ",b._party_hp(),"; specials ",b.stats.boss_specials)
		verify(b.state == "won" and b.road.cleared == p.STAGES[stage].waves and b.road.boss_defeated, "stage %d completes every authored wave and boss" % (stage+1))
		verify(p.stars[stage] > 0 and b.stats.boss_specials > 0 and not b.result_reward.is_empty(), "stage %d executes boss attacks and normal rewards" % (stage+1))
		var coins: int = p.coins
		menu._on_battle_finished(true,{"stage":stage,"stars":3})
		verify(p.coins == coins, "stage %d duplicate result does not duplicate rewards" % (stage+1))
		menu._return_from_battle()
		await process_frame
	verify(p.cleared_stages() == 18 and p.next_stage() == 18, "completed Inferno campaign opens Sky Ruins")
	p.save_progress()
	p.load_progress()
	verify(p.stars.size() == p.STAGES.size() and p.stars[17] > 0 and p.party == [8,9,10,11], "completed Inferno progress survives reload")
	menu.queue_free()
	await process_frame
	await preload("res://tools/audio_test.gd").drain(self)
	print("INFERNO_V25_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
