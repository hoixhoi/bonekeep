extends SceneTree
## Campaign integration: source encounters, roster identity, controls, and persistence.
## Full-stage Auto runs are smoke checks with permanent upgrades, not balance claims.
const Rules = preload("res://scripts/reaction_rules.gd")
const ROLES = [0, 1, 2, 3, 0, 3, 2, 1]
const RESPONSE_SLOTS = [1, 1, 0, 0, 1, 1, 1, 1]
const SAVE = "user://campaign_reactions_v24_check.cfg"
var p: Node
var b: Node
var checks := 0
var failed := false

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ", label)

func defaults() -> void:
	p.coins = 1284
	p.gems = 36
	p.hero_ranks.fill(0)
	p.skill_ranks.fill(0)
	p.stars.fill(0)
	p.party.assign([0, 1, 2, 3])
	p.auto_enabled = false
	p.default_speed = 1
	p.show_damage = true
	p.reduce_motion = false

func make_campaign(stage: int = 0) -> Node:
	var fight = load("res://scenes/campaign_battle.tscn").instantiate()
	fight.stage_id = stage
	root.add_child(fight)
	fight.set_process(false)
	return fight

func key(code: int) -> void:
	var event := InputEventKey.new()
	event.pressed = true
	event.keycode = code
	b._input(event)

func tap(fight: Node, point: Vector2) -> void:
	var event := InputEventScreenTouch.new()
	event.pressed = true
	event.position = point
	fight._input(event)

func advance(seconds: float) -> void:
	for frame in range(ceili(seconds * 60)):
		b._process(minf(1.0 / 60.0, seconds - frame / 60.0))

func arena() -> Dictionary:
	b.reset_game()
	b.presentation.enabled = false
	b.start_battle()
	b.auto_mode = false
	b.speed = 1
	b.road.phase = "encounter"
	b.road.next_encounter = 1
	b._spawn_encounter()
	for hero in b.heroes:
		hero.pos = Vector2(300, 700)
		hero.timer = 999
		hero.move_speed = 0
		hero.damage = 0
	for enemy in b.enemies:
		enemy.pos = Vector2(380, 700)
		enemy.timer = 999
		enemy.move_speed = 0
		enemy.special_cd = 999
	b.threat_gap = 999
	return b.enemies[0]

func threat(move: String, remaining: float = 0.4) -> Dictionary:
	var enemy: Dictionary = b.enemies[0]
	b._begin_threat(enemy, move)
	enemy.anim = enemy.windup - remaining
	return enemy

func check_sources() -> void:
	var source = load("res://scenes/main.tscn").instantiate()
	root.add_child(source)
	source.set_process(false)
	for stage in range(p.STAGES.size()):
		b.stage_id = stage
		b.reset_game()
		source.stage_id = stage
		source.reset_game()
		verify(b.max_waves == p.STAGES[stage].waves and b.road.markers == source.road.markers and b.road.length == source.road.length,
			"stage %d preserves route length, every wave, and encounter markers" % (stage + 1))
		for wave in range(1, b.max_waves + 1):
			b.road.next_encounter = wave
			source.road.next_encounter = wave
			b._spawn_encounter()
			source._spawn_encounter()
			verify(b.wave == wave and b.enemies.size() == source.enemies.size() and b.wave_max_hp == source.wave_max_hp,
				"stage %d wave %d preserves enemy count and total HP" % [stage + 1, wave])
			var matches: bool = b.enemies.size() == source.enemies.size()
			for i in range(mini(b.enemies.size(), source.enemies.size())):
				for field in ["kind", "max_hp", "damage", "reach", "move_speed", "rate", "height"]:
					matches = matches and b.enemies[i][field] == source.enemies[i][field]
				matches = matches and b.enemies[i].has("move_key") and b.enemies[i].has("vulnerable")
			verify(matches, "stage %d wave %d keeps source roster/stats and initializes reactions" % [stage + 1, wave])
		b._spawn_boss()
		source._spawn_boss()
		var matches: bool = b.wave_max_hp == source.wave_max_hp
		for field in ["kind", "skin", "max_hp", "damage", "reach", "rate", "height", "tint"]:
			matches = matches and b.boss[field] == source.boss[field]
		verify(matches and b.boss.has("cycle") and b.boss.has("vulnerable"),
			"stage %d preserves its own boss identity/stats with response state" % (stage + 1))
	source.queue_free()

func boss_arena(stage: int, enraged: bool = false) -> Dictionary:
	b.stage_id = stage
	b.reset_game()
	b.presentation.enabled = false
	b.start_battle()
	b.auto_mode = false
	b.speed = 1
	b.road.phase = "boss"
	b._spawn_boss()
	for i in range(4):
		var hero: Dictionary = b.heroes[i]
		hero.pos = [Vector2(440, 700), Vector2(260, 650), Vector2(90, 820), Vector2(720, 780)][i]
		hero.timer = 999
		hero.move_speed = 0
		hero.damage = 0
	b.boss.pos = Vector2(500, 700)
	b.boss.timer = 999
	b.boss.move_speed = 0
	b.boss.special_cd = 999
	b.boss.enraged = enraged
	b.threat_gap = 999
	b._begin_threat(b.boss, Rules.BOSS_MOVES[stage])
	return b.boss

func check_boss_payloads() -> void:
	p.party.assign([0, 1, 2, 3])
	var source = load("res://scenes/main.tscn").instantiate()
	root.add_child(source)
	source.set_process(false)
	for stage in range(1, p.STAGES.size()):
		for enraged in [false, true]:
			var enemy := boss_arena(stage, enraged)
			source.stage_id = stage
			source.reset_game()
			source.start_battle()
			source.road.phase = "boss"
			source._spawn_boss()
			source.boss.pos = enemy.pos
			source.boss.target = enemy.target
			source.boss.enraged = enraged
			for i in range(4): source.heroes[i].pos = b.heroes[i].pos
			source._boss_special(source.boss)
			b._resolve_threat(enemy)
			var matches: bool = b.boss.shield == source.boss.shield and b.boss.pos == source.boss.pos
			for i in range(4):
				matches = matches and b.heroes[i].hp == source.heroes[i].hp and b.heroes[i].root == source.heroes[i].root
			verify(matches, "stage %d %s unanswered boss retains original immediate damage, roots, movement, and ward" % [stage + 1, "enraged" if enraged else "normal"])
			matches = b.projectiles.size() == source.projectiles.size()
			for i in range(mini(b.projectiles.size(), source.projectiles.size())):
				for field in ["damage", "kind", "target", "pos"]:
					matches = matches and b.projectiles[i][field] == source.projectiles[i][field]
			verify(matches, "stage %d %s unanswered boss retains every original projectile target and value" % [stage + 1, "enraged" if enraged else "normal"])
	# Shardbreaker combines a front-line hit with ranged rear shards. Mitigation
	# must be captured at launch, before Guard expires and the projectile arrives.
	for perfect in [false, true]:
		var enemy := boss_arena(6)
		var hp_before: Array = []
		for hero in b.heroes: hp_before.append(hero.hp)
		verify(b.use_skill(0, 1), "Shardbreaker accepts a real Guard response")
		b.guard_age = 0.1 if perfect else 0.5
		b._resolve_threat(enemy)
		var scale := 0.0 if perfect else 0.25
		var matches := true
		for i in range(4):
			var damage: int = roundi(roundi(enemy.damage * 1.45) * scale) if b.heroes[i].pos.distance_to(Vector2(500, 700)) < 205 else 0
			matches = matches and b.heroes[i].hp == hp_before[i] - damage
		verify(matches and b.response_stats.guard == 1, "Shardbreaker %s Guard scales direct damage through the original payload" % ("Perfect" if perfect else "early"))
		matches = not b.projectiles.is_empty()
		for shot in b.projectiles:
			matches = matches and shot.damage == roundi(roundi(enemy.damage * 0.7) * scale)
		verify(matches, "Shardbreaker %s Guard captures mitigation in every rear shard" % ("Perfect" if perfect else "early"))
		b.guard_left = 0
		var before_flight: int = b._party_hp()
		for i in range(180): b._tick_projectiles(1.0 / 60.0)
		verify(b.projectiles.is_empty() and (b._party_hp() == before_flight if perfect else b._party_hp() < before_flight),
			"Shardbreaker %s protected shards keep their captured damage after Guard ends" % ("Perfect" if perfect else "early"))
	var spore := boss_arena(7)
	spore.anim = spore.windup - 0.5
	verify(b.use_skill(1, 1), "Spore Matriarch telegraph accepts real Disrupt")
	advance(0.25)
	var unrooted := true
	for hero in b.heroes: unrooted = unrooted and hero.root == 0
	verify(b.response_stats.disrupt == 1 and spore.released and spore.stun > 0 and b.projectiles.is_empty() and unrooted,
		"Disrupt cancels Spore Matriarch before either roots or projectile release")
	var warden := boss_arena(10)
	b._resolve_threat(warden)
	verify(warden.shield == 180 and b.projectiles.size() == 2
		and b.projectiles[0].target == b.projectiles[1].target
		and b.projectiles[0].damage == roundi(warden.damage * 0.75),
		"Lantern Warden retains its ward and two shots at the weakest ally")
	for enraged in [false, true]:
		var regent := boss_arena(11, enraged)
		b._resolve_threat(regent)
		var matches: bool = regent.shield == (0 if enraged else 180) and b.projectiles.size() == 4
		for shot in b.projectiles:
			matches = matches and shot.damage == roundi(regent.damage * (1.2 if enraged else 0.9))
		verify(matches, "Crystal Regent %s retains barrage values and corresponding ward behavior" % ("enraged" if enraged else "normal"))
	source.queue_free()

func check_projectile_recovery() -> void:
	p.party.assign([0, 1, 2, 3])
	var spore := boss_arena(7)
	b.heroes[0].hp = 200
	verify(b.use_skill(0, 1), "wrong Guard can be attempted against Spore Matriarch")
	b._resolve_threat(spore)
	var rooted := true
	var shots_tagged: bool = b.projectiles.size() == 4
	var damage := roundi(roundi(spore.damage * 0.9) * 0.75)
	for hero in b.heroes: rooted = rooted and hero.root == 1.25
	for shot in b.projectiles:
		shots_tagged = shots_tagged and shot.damage == damage and shot.get("reaction_threat", false)
	verify(rooted and shots_tagged and b.response_stats.guard == 0 and b.response_stats.missed == 1,
		"wrong Guard reduces Spore damage modestly while retaining roots and unanswered threat metadata")
	verify(b.heroes[0].hp == 200 and b.heroes[0].recent_loss == 0,
		"projectile release records no recovery credit before an actual hit")
	for frame in range(180): b._tick_projectiles(1.0 / 60.0)
	var victim: Dictionary = b.heroes[0]
	verify(b.projectiles.is_empty() and victim.hp == 200 - damage
		and victim.recent_loss == damage and victim.recent_time == 3.2
		and b._reaction_animation(victim).get("kind", "") == "failed",
		"actual boss projectile impact records recovery loss and failed-response knockdown")
	victim.wound = 2
	victim.wound_tick = 0
	b._tick_reactions(0.1)
	verify(victim.hp == 200 - damage - 7 and victim.recent_loss == damage,
		"wound tick cannot replace the actual projectile damage in the recovery window")
	advance(0.8)
	# Keep the next wound tick outside the cast so the released heal is measurable.
	victim.wound_tick = 1.0
	var before_heal: int = victim.hp
	var recent_loss: int = victim.recent_loss
	verify(b.use_skill(2, 0), "Recover can be cast after the projectile knockdown resolves")
	advance(0.25)
	verify(victim.hp == before_heal + b._skill_value(4, 135) + roundi(recent_loss * 0.65)
		and victim.recent_loss == 0 and victim.wound == 0 and b.response_stats.heal == 1,
		"Recover uses the real boss projectile loss bonus and clears the wound")

func check_multiwolf_vfx() -> void:
	p.party.assign([0, 1, 2, 3])
	p.reduce_motion = false
	for event in ["death", "disrupt"]:
		b.stage_id = 0
		arena()
		var wolf: Dictionary = {}
		for enemy in b.enemies:
			if enemy.kind == "wolf": wolf = enemy
		var other: Dictionary = wolf.duplicate(true)
		other.id = b.next_enemy_id
		b.next_enemy_id += 1
		other.pos = Vector2(680, 780)
		b.enemies.insert(0, other)
		wolf.pos = Vector2(480, 700)
		b._begin_threat(wolf, "pounce")
		wolf.anim = wolf.windup * 0.5
		b._sync_wolf_fx(0)
		verify(b.wolf_fx.active and b.wolf_fx_owner == wolf.id
			and b.wolf_fx.anchor == b._wolf_visual_foot(wolf),
			"multiple wolves bind charging fire to the threatening wolf before unrelated " + event)
		# Fighter's release event sets released=true before dispatching the action.
		wolf.released = true
		b._release_action(wolf)
		b._sync_wolf_fx(0)
		if event == "death":
			b._hurt(other, other.hp + 1, Color.WHITE)
		else:
			b._break_threat(other, false)
		b._sync_wolf_fx(0.3)
		verify(b.wolf_fx.active and b.wolf_fx_owner == wolf.id
			and is_equal_approx(b.wolf_fx.release_age, 0.3)
			and b.wolf_fx.anchor == b._wolf_visual_foot(wolf),
			"unrelated wolf " + event + " preserves the owner's release fire and anchor")
		b._sync_wolf_fx(0.33)
		verify(b.wolf_fx.release_age < 0, "owned wolf release expires at its normal duration after unrelated " + event)
	b.reset_game()
	verify(b.wolf_fx_owner == -1 and not b.wolf_fx.active, "reset clears multiwolf ownership and fire")

func check_roster_and_controls() -> void:
	p.hero_ranks.assign(p._validated_list([1, 2, 3, 4, 5, 6, 7, 8], p.BASE_HP.size(), p.MAX_RANK))
	for i in range(16):
		p.skill_ranks[i] = i % 3
	for party in [[3, 0, 2, 1], [7, 4, 6, 5]]:
		p.party.assign(party)
		b.reset_game()
		for slot in range(4):
			b.reset_game()
			var identity: int = party[slot]
			var hero: Dictionary = b.heroes[slot]
			var response: int = RESPONSE_SLOTS[identity]
			verify(hero.hero_index == identity and hero.kind == b.HERO_NAMES[identity].to_lower()
				and hero.max_hp == p.hero_hp(identity) and hero.damage == p.hero_attack(identity)
				and b.hero_max_mp[slot] == p.hero_mp(identity) and b.hero_levels[slot] == p.hero_level(identity),
				"reordered %s uses its saved identity and permanent stats" % b.HERO_NAMES[identity])
			verify(b._response_role(slot) == ROLES[identity] and b._response_hero(ROLES[identity]) == slot,
				"reordered %s provides its own response role" % b.HERO_NAMES[identity])
			verify(b._display_slot(slot, response) == 1 and b._logical_slot(slot, 1) == response
				and b._skill_rect(slot, response).position.x > b._skill_rect(slot, 1 - response).position.x,
				"%s response remains on the right" % b.HERO_NAMES[identity])
			for input in ["key", "touch"]:
				arena()
				if ROLES[identity] == 1:
					threat("howl", 0.5)
				elif ROLES[identity] == 2:
					b.heroes[(slot + 1) % 4].hp = 1
				b.heroes[slot].mp = 0
				if input == "key":
					key(KEY_2 + slot * 2)
				else:
					tap(b, b._skill_rect(slot, response).get_center())
				verify(b.heroes[slot].charges == 1 and b.heroes[slot].mp == 0,
					"%s right %s input spends a charge without MP" % [b.HERO_NAMES[identity], input])
			# Every displayed left skill still uses the hero's original MP/cooldown ID.
			arena()
			var ordinary := 1 - response
			var skill := identity * 2 + ordinary
			var mp_before: float = b.heroes[slot].mp
			key(KEY_1 + slot * 2)
			verify(b.heroes[slot].charges == 2 and is_equal_approx(b.heroes[slot].mp, mp_before - b.COST[skill])
				and b.heroes[slot].cd[ordinary] > 0,
				"%s left key retains original skill MP and cooldown" % b.HERO_NAMES[identity])
			verify(b._skill_value(skill, 100) == roundi(100 * p.skill_power(skill)),
				"%s ordinary skill scales from its saved upgrade ID" % b.HERO_NAMES[identity])
		verify(p.party == party, "combat never rewrites the reordered saved party")
	# Check released values as well as the shared multiplier helper.
	p.party.assign([0, 1, 2, 3])
	arena()
	var target: Dictionary = b.enemies[0]
	var before: int = target.hp
	b.heroes[0].target = target.id
	b._release_skill(b.heroes[0], 0)
	verify(before - target.hp == b._skill_value(0, 95), "released Power Slash applies its upgraded offensive value")
	arena()
	b.heroes[1].target = b.enemies[0].id
	b._release_skill(b.heroes[1], 2)
	verify(not b.projectiles.is_empty() and b.projectiles.back().damage == b._skill_value(2, 110),
		"released Fireball keeps upgraded projectile damage")
	for healer in [2, 6]:
		p.party.assign([0, 1, healer, 3])
		arena()
		b.heroes[0].hp = 1
		var slot: int = RESPONSE_SLOTS[healer]
		verify(b.use_skill(2, slot), "%s can start Recover through its own logical skill" % b.HERO_NAMES[healer])
		advance(0.25)
		verify(b.heroes[0].hp == 1 + b._skill_value(healer * 2 + slot, 135),
			"%s released Recover applies permanent healing upgrades" % b.HERO_NAMES[healer])
	# Resolve the second quartet's responses; spending a charge alone does not
	# prove that Gunner/Rogue use the new role instead of their original attack.
	p.party.assign([7, 4, 6, 5])
	arena()
	var enemy := threat("slam", 0.2)
	var hp_before: int = b._party_hp()
	b.use_skill(1, 1)
	advance(0.3)
	verify(b._party_hp() == hp_before and b.response_stats.guard == 1 and enemy.vulnerable > 0,
		"Paladin Guard resolves a real Perfect block and enemy opening")
	arena()
	enemy = threat("howl", 0.45)
	hp_before = b._party_hp()
	b.use_skill(0, 1)
	advance(0.55)
	verify(b._party_hp() == hp_before and b.response_stats.disrupt == 1 and enemy.stun > 0,
		"Gunner Disrupt releases as cancellation rather than its former Grenade")
	arena()
	threat("pounce", 0.2)
	hp_before = b._party_hp()
	b.use_skill(3, 1)
	advance(0.3)
	verify(b._party_hp() == hp_before and b.response_stats.evade == 1,
		"Rogue Sidestep resolves party evasion rather than its former Shadow Step")
	arena()
	b.heroes[0].hp = 0
	b.use_skill(2, 1)
	advance(0.25)
	verify(b.heroes[0].hp > 0 and b.heroes[0].state == "revive",
		"Druid Recover revives a down ally through its own response ID")

func check_role_availability() -> void:
	# Repeated roles choose another living/ready provider rather than party slot zero.
	p.party.assign([4, 0, 6, 2])
	arena()
	b.heroes[0].charges = 0
	verify(b._response_hero(0) == 1, "ready Warrior replaces recharging Paladin for Guard")
	b.heroes[0].charges = 2
	b.heroes[0].hp = 0
	verify(b._response_hero(0) == 1, "living Guard provider replaces a down first provider")
	b.heroes[1].hp = 0
	verify(b._response_hero(0) == -1, "all down providers produce no response hero")
	# No Guard or Disrupt: Howl must remain a safe, unavailable prompt.
	p.party.assign([3, 5, 2, 6])
	arena()
	threat("howl", 0.4)
	var hint: Dictionary = b._combat_hint()
	verify(b._response_hero(1) == -1 and hint.get("hero", -2) == -1
		and not hint.get("available", true) and not hint.get("highlight", true)
		and hint.phase == "UNAVAILABLE" and hint.role == 1 and not str(hint.detail).is_empty()
		and b._response_icon(hint.hero, hint.role) == b.Ui.RESPONSES[1],
		"missing Disrupt gives an explanatory unavailable prompt without invalid indexing")
	var charges: Array = []
	for hero in b.heroes: charges.append(hero.charges)
	b._auto_cast()
	var unchanged := true
	for i in range(4): unchanged = unchanged and b.heroes[i].charges == charges[i]
	verify(unchanged, "Auto safely skips an absent Howl response")
	p.party.assign([7, 0, 2, 3])
	arena()
	b.heroes[0].hp = 0
	threat("howl", 0.4)
	hint = b._combat_hint()
	verify(b._response_hero(1) == -1 and not hint.get("available", true) and not hint.get("highlight", true),
		"down Gunner leaves Disrupt unavailable without selecting an unrelated hero")
	b._auto_cast()
	verify(b.heroes[0].charges == 2, "Auto never spends a down response provider's charge")
	p.party.assign([0, 1, 3, 4])
	arena()
	b.heroes[0].hp = 1
	b.heroes[0].recent_loss = 50
	b.heroes[0].recent_time = 3
	hint = b._combat_hint()
	verify(b._response_hero(2) == -1 and hint.get("hero", -2) == -1
		and not hint.get("available", true) and not hint.get("highlight", true),
		"missing Recover leaves injury feedback safe and explicitly unavailable")
	b._auto_cast()
	verify(b.heroes[0].hp == 1, "Auto does not substitute an unrelated hero for missing Recover")
	# A themed interrupt can occupy any slot; use that hero's skill art.
	p.party.assign([16, 17, 15, 19])
	arena()
	threat("howl", 0.5)
	hint = b._combat_hint()
	verify(hint.hero == 2 and hint.phase == "NOW" and b._response_icon(hint.hero, hint.role) == b.Ui.SKILLS[31],
		"reordered Sniper uses the Suppress Fire icon for the interrupt cue")
	# Every role resolves the reordered provider, including the second roster quartet.
	p.party.assign([7, 4, 6, 5])
	for role in [0, 1, 3]:
		arena()
		var move: String = {0:"slam", 1:"howl", 3:"pounce"}[role]
		var enemy := threat(move, 0.4)
		enemy.threat_id = 1
		var provider: int = p.party.find([4, 7, 6, 5][role])
		b._auto_cast()
		verify(b.heroes[provider].charges == 1, "Auto uses reordered %s provider" % Rules.NAMES[role])

func check_reset_and_trial() -> void:
	p.party.assign([7, 6, 5, 4])
	p.auto_enabled = true
	p.default_speed = 2
	p.show_damage = false
	p.reduce_motion = true
	b.stage_id = 7
	b.reset_game()
	verify(b.state == "ready" and b.auto_mode and b.speed == 2, "normal stage starts at briefing with saved Auto and speed")
	b.auto_mode = false
	b.speed = 1
	b.guard_left = 0.7
	b.response_stats.guard = 5
	b.buffered_skills[0] = 1
	b.threat_history.append("howl")
	b.road.phase = "encounter"
	b.state = "lost"
	verify(b._route_status() == "PARTY DEFEATED", "a lost battle takes priority over the current road phase")
	b._primary_action()
	verify(b.stage_id == 7 and b.state == "ready" and b.road.phase == "travel" and b.road.distance == 0
		and b.enemies.is_empty() and b.auto_mode and b.speed == 2,
		"unmanaged retry restores the same route, briefing, and saved options")
	verify(b.guard_left == 0 and b.response_stats.guard == 0 and b.buffered_skills.is_empty()
		and b.threat_history.is_empty() and b.heroes[0].charges == 2,
		"retry clears active responses, feedback statistics, buffered input, and charge debt")
	var trial = load("res://scenes/reaction_test.tscn").instantiate()
	root.add_child(trial)
	trial.set_process(false)
	verify(not trial.campaign_mode and trial.heroes[0].hero_index == 0 and trial.heroes[3].hero_index == 3
		and trial.heroes[0].max_hp == 452 and trial._skill_value(0, 100) == 100,
		"legacy trial remains an explicit fixed-roster, baseline fixture")
	verify(not trial.auto_mode and trial.speed == 1 and trial.road.length == 1400 and trial.max_waves == 3,
		"legacy trial keeps its fixed route and manual 1x defaults")
	verify(p.party == [7, 6, 5, 4] and p.auto_enabled and p.default_speed == 2
		and not p.show_damage and p.reduce_motion, "trial and retry preserve saved party/display options")
	trial.queue_free()

func simulate(fight: Node) -> void:
	fight.set_process(false)
	fight.start_battle()
	fight.auto_mode = true
	var elapsed := 0.0
	while fight.state in ["battle", "finishing"] and elapsed < 600:
		fight._process(0.1)
		elapsed += 0.1
	print("V24 AUTO STAGE ", fight.stage_id + 1, ": ", fight.state, " waves=", fight.road.cleared,
		" boss=", fight.road.boss_defeated, " seconds=", snapped(elapsed, 0.1))

func check_menu_campaign() -> void:
	defaults()
	p.hero_ranks.fill(p.MAX_RANK)
	p.skill_ranks.fill(p.MAX_SKILL_RANK)
	p.party.assign([4, 1, 6, 7])
	p.auto_enabled = true
	p.default_speed = 2
	p.show_damage = false
	p.reduce_motion = true
	var game = load("res://scenes/game.tscn").instantiate()
	root.add_child(game)
	game.set_process(false)
	verify(not game.start_stage(1) and game.battle == null, "locked normal stages cannot launch")
	verify(game.start_stage(0), "ready briefing can launch before any campaign progress")
	if game.battle != null:
		game.battle.set_process(false)
		tap(game.battle, Vector2(100, 1470))
		tap(game.battle, Vector2(770, 1470))
		tap(game.battle, Vector2(820, 40))
		game.battle._process(0.25)
		verify(game.battle.state == "ready" and game.battle.paused and game.battle.clock == 0
			and not game.battle.auto_mode and game.battle.speed == 1,
			"ready briefing supports control changes and a pause that freezes combat")
		tap(game.battle, Vector2(430, 650))
		verify(game.battle == null and game.screen == "home" and p.coins == 1284 and p.gems == 36
			and p.stars[0] == 0 and not p.auto_enabled and p.default_speed == 1,
			"paused briefing returns to camp and saves changed controls without rewards")
	await process_frame
	p.auto_enabled = true
	p.default_speed = 2
	var expected_gems: int = p.gems
	for stage in range(p.STAGES.size()):
		verify(game.start_stage(stage), "stage %d unlocks in campaign order" % (stage + 1))
		if game.battle == null:
			break
		var fight: Node = game.battle
		fight.set_process(false)
		verify(fight.campaign_mode and fight.get_script().resource_path.ends_with("reaction_battle.gd")
			and fight.state == "ready" and fight.managed_run and fight.stage_id == stage,
			"menu stage %d uses campaign responses and waits for the briefing" % (stage + 1))
		verify(fight.heroes[0].hero_index == 4 and fight.hero_max_hp[0] == p.hero_hp(4)
			and fight.auto_mode and fight.speed == 2,
			"menu stage %d loads roster, upgrades, and saved controls" % (stage + 1))
		simulate(fight)
		verify(fight.state == "won" and fight.road.boss_defeated and fight.road.cleared == p.STAGES[stage].waves,
			"upgraded Auto smoke clears every encounter and boss in stage %d" % (stage + 1))
		expected_gems += p.STAGES[stage].gems
		verify(p.stars[stage] > 0 and p.gems == expected_gems and not fight.result_reward.is_empty(),
			"stage %d victory applies first-clear reward through the menu" % (stage + 1))
		var coins_before: int = p.coins
		game._on_battle_finished(true, {"stage":stage, "stars":3})
		verify(p.coins == coins_before and p.gems == expected_gems, "stage %d duplicate result cannot award twice" % (stage + 1))
		tap(fight, Vector2(430, 1470))
		verify(game.battle == null and game.screen == "stages", "stage %d result returns to campaign" % (stage + 1))
		await process_frame
	verify(p.cleared_stages() == p.STAGES.size(), "all normal stages complete through the real menu lifecycle")
	var coins_before: int = p.coins
	var saved_stars: Array = p.stars.duplicate()
	verify(game.start_stage(11), "completed final stage can restart")
	if game.battle != null:
		game.battle.set_process(false)
		verify(game.battle.state == "ready" and game.battle.heroes[0].hero_index == 4,
			"replayed normal stage returns to briefing with the saved party")
		game.battle.start_battle()
		game.battle.coins += 25
		game.battle._toggle_pause()
		tap(game.battle, Vector2(430, 650))
		verify(game.battle == null and game.screen == "home" and p.coins == coins_before + 25
			and p.stars == saved_stars and p.gems == expected_gems,
			"retreat keeps earned coins without inventing another clear or gem reward")
	await process_frame
	coins_before = p.coins
	p.save_progress()
	verify(p.last_save_error == OK, "normal campaign writes its existing atomic save")
	defaults()
	p.load_progress()
	verify(p.coins == coins_before and p.gems == expected_gems and p.stars == saved_stars
		and p.party == [4, 1, 6, 7] and p.hero_ranks[4] == p.MAX_RANK
		and p.skill_ranks[13] == p.MAX_SKILL_RANK, "save reload retains campaign wallet, all clears, roster, and upgrades")
	verify(p.auto_enabled and p.default_speed == 2 and not p.show_damage and p.reduce_motion,
		"save reload retains control and display preferences")
	game.queue_free()

func run() -> void:
	p = root.get_node("Progress")
	p.save_path = SAVE
	defaults()
	verify(Rules.RESPONSES.slice(0,8) == ROLES and Rules.RESPONSE_SLOT.slice(0,8) == RESPONSE_SLOTS,
		"all eight hero identities have explicit response roles and logical slots")
	b = make_campaign()
	verify(b.campaign_mode, "normal campaign scene explicitly enables campaign mode")
	check_sources()
	check_boss_payloads()
	check_projectile_recovery()
	check_multiwolf_vfx()
	check_roster_and_controls()
	check_role_availability()
	check_reset_and_trial()
	b.queue_free()
	await process_frame
	await check_menu_campaign()
	await process_frame
	for suffix in ["", ".tmp"]:
		var path := ProjectSettings.globalize_path(SAVE + suffix)
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(path)
	await preload("res://tools/audio_test.gd").drain(self)
	print("CAMPAIGN REACTIONS V24: ", "FAIL" if failed else "PASS", " (", checks, " assertions)")
	quit(1 if failed else 0)
