extends SceneTree
## Real campaign journeys, v25-save migration, and actual Sky Ruins skill releases.
## Full journeys use obtainable permanent upgrades; they are not baseline balance claims.
const SAVE := "user://sky_ruins_v26_check.cfg"
const PARTY := [12, 13, 14, 15]
const ROLES := [3, 0, 2, 1]
const KINDS := ["valkyrie", "monk", "alchemist", "sniper"]
const RESPONSES := ["Aegis Wing", "Chi Guard", "Elixir Mist", "Suppress Fire"]
var p: Node
var b: Node
var menu: Node
var checks := 0
var failed := false

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ", label)

func tap(node: Node, point: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = point
	node._input(event)

func key(code: int) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	b._input(event)

func advance(seconds: float) -> void:
	for frame in range(ceili(seconds * 60)):
		b._process(minf(1.0 / 60.0, seconds - frame / 60.0))

func arena(stage: int = 18) -> Dictionary:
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
		h.pos = Vector2(350, 700)
		h.timer = 999
		h.move_speed = 0
		h.damage = 0
	for e in b.enemies:
		e.pos = Vector2(450, 700)
		e.hp = 5000
		e.max_hp = 5000
		e.timer = 999
		e.move_speed = 0
		e.special_cd = 999
	b.threat_gap = 999
	return b.enemies[0]

func migration() -> void:
	var ranks := [1,2,3,4,5,6,7,8,9,10,11,12]
	var skills := [1,0,2,0,3,0,4,0,1,0,2,0,3,0,4,0,3,1,2,3,4,5,2,1]
	var stars := [3,2,1,3,2,1,3,2,1,3,2,1,3,2,1,3,2,1]
	var old := ConfigFile.new()
	old.set_value("progress", "schema", 4)
	old.set_value("progress", "release", "25.0.0")
	old.set_value("progress", "coins", 5320)
	old.set_value("progress", "gems", 173)
	old.set_value("heroes", "ranks", ranks)
	old.set_value("heroes", "skills", skills)
	old.set_value("heroes", "party", [11,8,10,9])
	old.set_value("campaign", "stars", stars)
	old.set_value("options", "auto", true)
	old.set_value("options", "speed", 2)
	old.set_value("options", "damage_numbers", false)
	old.set_value("options", "reduce_motion", true)
	verify(old.save(SAVE) == OK, "real v25-format save fixture writes")
	p.load_progress()
	verify(p.hero_ranks == p._validated_list(ranks,p.BASE_HP.size(),p.MAX_RANK), "all twelve v25 ranks survive with appended zero defaults")
	verify(p.skill_ranks == p._validated_list(skills,p.BASE_HP.size()*2,p.MAX_SKILL_RANK), "all twenty-four v25 skills survive with appended zero defaults")
	verify(p.stars == p._validated_list(stars,p.STAGES.size(),3), "all eighteen v25 results survive with appended uncleared slots")
	verify(p.coins == 5320 and p.gems == 173 and p.party == [11,8,10,9], "migration preserves the wallet and reordered Inferno party")
	verify(p.auto_enabled and p.default_speed == 2 and not p.show_damage and p.reduce_motion, "migration preserves all player options")
	verify(p.is_unlocked(18) and not p.is_unlocked(19) and p.next_stage() == 18, "completed Inferno opens only Cloudstep Approach")
	for slot in range(4):
		verify(p.choose_hero(slot, PARTY[slot]), "new hero %d can join the saved party" % PARTY[slot])
	verify(not p.choose_hero(0,p.BASE_HP.size()) and not p.upgrade_hero(p.BASE_HP.size()) and not p.upgrade_skill(p.BASE_HP.size()*2), "expanded roster and skill bounds reject invalid IDs")
	verify(p._validated_party([15,15,-1,99]) == [15,0,1,2], "invalid or duplicate expanded party IDs repair safely")
	p.save_progress()
	p.party.assign([0,1,2,3])
	p.load_progress()
	verify(p.party == PARTY, "all four new hero IDs round-trip through the save")
	var saved := ConfigFile.new()
	verify(saved.load(SAVE) == OK and saved.get_value("progress", "schema") == 4, "migration retains schema 4")
	verify(p.upgrade_hero(15) and p.upgrade_skill(31), "last hero and last skill support permanent upgrades")
	p.stars.fill(0)
	verify(p.is_unlocked(0) and not p.is_unlocked(18), "fresh progression does not expose Sky Ruins early")
	p.stars.assign(p._validated_list(stars,p.STAGES.size(),3))
	p.hero_ranks.fill(0)
	p.skill_ranks.fill(0)
	p.auto_enabled = false
	p.default_speed = 1
	p.show_damage = true
	p.reduce_motion = false

func menus() -> void:
	menu.show_page("heroes")
	verify(menu._visible_heroes().slice(12, 16) == [12, 13, 14, 15], "the roster includes all four Sky training cards")
	for i in range(4):
		tap(menu, menu._hero_card_rect(12 + i).get_center())
		verify(menu.selected_hero == 12 + i, "Sky hero %d training card responds" % (12 + i))
	tap(menu, menu.HERO_PARTY_RECT.get_center())
	verify(menu.party_modal, "Sky training opens the party roster")
	tap(menu, menu._hero_card_rect(15).get_center())
	verify(p.party == [15,13,14,12], "Sniper swaps into the first slot without duplication")
	tap(menu, menu._hero_card_rect(8).get_center())
	verify(p.party[0] == 8, "Inferno heroes are available in the same roster")
	tap(menu, menu._hero_card_rect(0).get_center())
	verify(p.party[0] == 0, "the same picker also equips the Warrior")
	tap(menu, menu.PARTY_DONE.get_center())
	menu.show_page("stages")
	tap(menu, menu._region_tab_rect(3).get_center())
	verify(menu.stage_page == 3, "fourth campaign region opens by touch")
	tap(menu, menu._stage_rect(18).get_center())
	verify(menu.stage_modal and menu.selected_stage == 18 and not menu.start_stage(19), "Sky route cards preserve sequential locks")
	p.party.assign(PARTY)
	verify(menu.start_stage(18), "new campaign starts through the normal menu")
	b = menu.battle
	b.set_process(false)
	verify(b.campaign_mode and b.heroes.map(func(h): return h.kind) == KINDS, "campaign loads all four distinct Sky identities")
	for i in range(4):
		verify(b._response_role(i) == ROLES[i] and b._logical_slot(i,1) == 1 and b._skill_rect(i,1).position.x > b._skill_rect(i,0).position.x,
			"hero %d has its own right-hand response" % PARTY[i])
		verify(b._response_name(i) == RESPONSES[i], "hero %d displays its thematic response name" % PARTY[i])

func skills() -> void:
	# Every ordinary skill must pay once and wait for release/impact before damage.
	for slot in range(4):
		arena()
		var mp: float = b.heroes[slot].mp
		var hp: int = b.enemies.reduce(func(total, e): return total + e.hp, 0)
		verify(b.use_skill(slot,0) and not b.use_skill(slot,0,false), "%s cast starts once and rejects cooldown reuse" % KINDS[slot])
		var target: Dictionary = b._find_unit(b.heroes[slot].target)
		verify(b.heroes[slot].mp == mp - [28,24,30,32][slot] and b.enemies.reduce(func(total, e): return total + e.hp, 0) == hp,
			"%s pays MP without early damage" % KINDS[slot])
		advance(0.8)
		verify(target.hp == 5000 - [185,165,125,205][slot], "%s ordinary skill releases its exact primary damage" % KINDS[slot])
		if slot in [1,2]:
			var splash_ok := true
			for other in b.enemies:
				if other.id != target.id: splash_ok = splash_ok and other.hp == 5000 - (85 if slot == 1 else 70)
			verify(splash_ok, "%s hits nearby enemies for its authored splash damage" % KINDS[slot])
		if slot == 2:
			verify(target.acid_ticks == 3, "Acid Flask starts three bounded damage ticks at impact")
			advance(3.1)
			verify(target.hp == 4815 and target.acid_ticks == 0, "Acid Flask deals three twenty-damage ticks and stops")
			var settled: int = target.hp
			advance(1.1)
			verify(target.hp == settled, "expired acid cannot deal extra ticks")
	arena()
	b.enemies[1].pos = Vector2(600,700)
	b.enemies[2].pos = Vector2(600,830)
	verify(b.use_skill(3,0), "Piercing Shot can fire through an aligned target")
	advance(0.8)
	verify(b.enemies[0].hp == 4795 and b.enemies[1].hp == 4885 and b.enemies[2].hp == 5000,
		"Piercing Shot hits an enemy behind its target while sparing an off-axis enemy")
	p.skill_ranks[24] = 2
	arena()
	verify(b.use_skill(0,0), "upgraded Sky Pierce remains castable")
	var upgraded_target: Dictionary = b._find_unit(b.heroes[0].target)
	advance(0.8)
	verify(upgraded_target.hp == 4741, "Sky Pierce applies the saved forty-percent skill bonus at impact")
	p.skill_ranks[24] = 0
	arena()
	verify(b.use_skill(2,0), "Acid Flask can establish the refresh fixture through an actual cast")
	var acid_target: Dictionary = b._find_unit(b.heroes[2].target)
	advance(1.9)
	verify(acid_target.acid_ticks == 2, "one acid tick resolves before refreshing the effect")
	var acid_hp: int = acid_target.hp
	b._apply_acid(acid_target,28)
	verify(acid_target.acid_ticks == 3, "refresh replaces the remaining acid duration instead of stacking tick counts")
	advance(3.1)
	verify(acid_target.hp == acid_hp - 60 and acid_target.acid_ticks == 0, "refreshed acid owns exactly three further damage ticks")
	var e := arena()
	b._begin_threat(e,"pounce")
	e.anim = e.windup - 0.12
	var hp: int = b._party_hp()
	verify(b.use_skill(0,1), "Aegis Wing accepts a dodgeable threat")
	advance(0.3)
	verify(b._party_hp() == hp and b.response_stats.evade == 1, "Aegis Wing protects the whole party at the real threat release")
	e = arena()
	b._begin_threat(e,"slam")
	e.anim = e.windup - 0.12
	hp = b._party_hp()
	verify(b.use_skill(1,1), "Chi Guard accepts a blockable threat")
	advance(0.3)
	verify(b._party_hp() == hp and b.response_stats.guard == 1, "Chi Guard prevents the timed slam")
	e = arena()
	b._begin_threat(e,"howl")
	e.anim = e.windup - 0.45
	verify(b.use_skill(3,1), "Suppress Fire accepts an interruptible threat")
	verify(not b.effects.any(func(fx): return fx.kind in ["suppress_fire", "cast_break"]),
		"Suppress Fire waits for the rifle release before showing tracers or a broken cast")
	advance(0.2)
	verify(b.response_stats.disrupt == 1 and e.released and e.stun > 0, "Suppress Fire cancels the real windup on release")
	var bursts: Array = b.effects.filter(func(fx): return fx.kind == "suppress_fire")
	var breaks: Array = b.effects.filter(func(fx): return fx.kind == "cast_break")
	verify(bursts.size() == 1 and breaks.size() == 1 and bursts[0].b == breaks[0].a,
		"one rifle burst connects to the violet break at the interrupted cast point")
	e = arena()
	b._begin_threat(e,"howl")
	e.anim = e.windup - 0.04
	# A shield lets the rifle finish firing after the howl's damage resolves.
	b.heroes[3].shield = 999
	verify(b.use_skill(3,1), "Sniper can fire near the end of a cast")
	advance(0.20)
	verify(b.effects.any(func(fx): return fx.kind == "suppress_fire") and not b.effects.any(func(fx): return fx.kind == "cast_break")
		and b.response_stats.disrupt == 0, "late rifle fire shows tracers without a successful interrupt")
	e = arena()
	b._begin_threat(e,"slam")
	verify(not b.use_skill(3,1) and not b.effects.any(func(fx): return fx.kind in ["suppress_fire", "cast_break"]),
		"an uninterruptible attack cannot trigger either Sniper cue")
	arena()
	b.heroes[0].hp = 0
	b.heroes[0].state = "down"
	b.heroes[0].pos.x = 180
	verify(b.use_skill(2,1), "Elixir Mist targets a fallen ally")
	advance(0.25)
	verify(b.heroes[0].hp > 0 and b.heroes[0].state == "revive" and b.heroes[0].pos.x < 300,
		"Elixir Mist revives at the actual landing location")
	advance(4.1)
	verify(b.heroes[0].hp == 223 and b.heroes[0].elixir_ticks == 0, "Elixir Mist adds four twenty-two-HP regeneration ticks after its 135-HP revival")
	# An existing legacy regeneration effect must retain its amount and timer.
	p.party.assign([6,14,12,13])
	arena()
	b.heroes[0].hp -= 450
	b.heroes[0].regen_time = 4.1
	b.heroes[0].regen_tick = 1.0
	b.heroes[0].regen_amount = 14
	var before_regen: int = b.heroes[0].hp
	verify(b.use_skill(1,1), "mixed Alchemist can apply Elixir Mist to a regenerating Druid")
	advance(0.25)
	verify(b.heroes[0].regen_amount == 14 and b.heroes[0].elixir_amount == 22,
		"Elixir Mist preserves the earlier regeneration amount")
	advance(4.1)
	verify(b.heroes[0].hp == before_regen + 135 + 4 * 14 + 4 * 22,
		"legacy and Elixir regeneration each complete their own four ticks")
	p.party.assign(PARTY)
	arena()
	b.heroes[1].hp -= 400
	verify(b.use_skill(2,1), "Elixir Mist establishes a living-ally regeneration effect")
	advance(0.25)
	b._hurt(b.heroes[1],99999,Color.WHITE)
	advance(1.1)
	verify(b.heroes[1].hp == 0 and b.heroes[1].elixir_ticks == 0,
		"Elixir regeneration stops on death and cannot revive without a new response")
	arena()
	b.heroes[1].hp -= 250
	b.heroes[1].recent_loss = 200
	b.heroes[1].recent_time = 3.2
	b.heroes[1].wound = 4.0
	verify(b.use_skill(2,1), "Elixir Mist can respond to a wounded living ally")
	advance(0.25)
	verify(b.heroes[1].hp == b.heroes[1].max_hp and b.heroes[1].wound == 0 and b.response_stats.heal == 1,
		"Elixir Mist restores recent damage and clears the wound")
	var clock: float = b.clock
	var charges: int = b.heroes[1].charges
	b.paused = true
	advance(0.8)
	verify(b.clock == clock and b.heroes[1].charges == charges and not b.use_skill(0,0), "pause freezes new hero combat and rejects skills")
	b.paused = false
	# Reordered parties must use slot keys, not hero identity as the key index.
	p.party.assign([15,0,14,12])
	e = arena()
	verify(b.heroes.map(func(h): return h.hero_index) == [15,0,14,12], "mixed new and original heroes retain their saved order")
	for i in range(4):
		verify(b._response_role(i) == [1,0,2,3][i], "mixed party slot %d resolves its actual role" % i)
	b._begin_threat(e,"howl")
	e.anim = e.windup - 0.45
	key(KEY_2)
	verify(b.heroes[0].charges == 1 and b.heroes[3].charges == 2, "key 2 activates reordered Sniper, not a fixed hero")
	advance(0.2)
	verify(b.response_stats.disrupt == 1, "reordered keyboard response really cancels the threat")
	e = arena()
	b._begin_threat(e,"slam")
	e.anim = e.windup - 0.12
	tap(b, b._skill_rect(1,1).get_center())
	advance(0.3)
	verify(b.response_stats.guard == 1, "mixed original hero right response works through touch")
	arena()
	clock = b.clock
	key(KEY_F)
	advance(0.5)
	verify(b.speed == 2 and is_equal_approx(b.clock-clock,1.0), "double speed advances the new campaign's simulation clock")
	p.reduce_motion = true
	advance(0.1)
	verify(b.state == "battle", "reduced motion keeps mixed-party combat active")
	p.reduce_motion = false
	p.party.assign(PARTY)

func journeys() -> void:
	menu._return_from_battle()
	await process_frame
	p.hero_ranks.fill(12)
	p.skill_ranks.fill(3)
	p.stars.fill(0)
	for stage in range(18): p.stars[stage] = 3
	p.party.assign(PARTY)
	p.default_speed = 1
	for stage in range(18,24):
		var started: bool = menu.start_stage(stage)
		verify(started, "stage %d unlocks in sequence" % (stage + 1))
		if not started: break
		b = menu.battle
		b.set_process(false)
		b.auto_mode = true
		b.start_battle()
		var elapsed := 0.0
		while b.state not in ["won","lost"] and elapsed < 600:
			b._process(0.1)
			elapsed += 0.1
		print("SKY STAGE ", stage + 1, ": ", b.state, " in ", snapped(elapsed,0.1), "s; HP ", b._party_hp(), "; specials ", b.stats.boss_specials)
		verify(b.state == "won" and b.road.cleared == p.STAGES[stage].waves and b.road.boss_defeated,
			"stage %d completes every authored wave and boss" % (stage + 1))
		verify(p.stars[stage] > 0 and b.stats.boss_specials > 0 and not b.result_reward.is_empty(),
			"stage %d executes boss attacks and normal campaign rewards" % (stage + 1))
		var coins: int = p.coins
		menu._on_battle_finished(true,{"stage":stage,"stars":3})
		verify(p.coins == coins, "stage %d duplicate result cannot duplicate rewards" % (stage + 1))
		menu._return_from_battle()
		await process_frame
	verify(p.cleared_stages() == 24 and p.next_stage() == 24, "Sky completion opens the appended Frostfall region")
	p.save_progress()
	p.load_progress()
	verify(p.stars.size() == 36 and p.stars[23] > 0 and p.stars[24] == 0 and p.party == PARTY, "completed Sky progress survives reload")

func run() -> void:
	p = root.get_node("Progress")
	p.save_path = SAVE
	migration()
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	menus()
	skills()
	await journeys()
	menu.queue_free()
	await process_frame
	await preload("res://tools/audio_test.gd").drain(self)
	print("SKY_RUINS_V26_CHECK: ", "FAIL" if failed else "PASS", " (", checks, " assertions)")
	quit(1 if failed else 0)
