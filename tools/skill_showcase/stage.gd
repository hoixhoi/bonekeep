extends RefCounted
## Fixed 30 fps setups. Only the approach, party condition, and input timing
## are staged. The battle controls the cast, projectile, damage, and recovery.
const POWER_SLASH := 4
# Sniper goes first so the interrupt prompt stays on her throughout release.
const PARTY := [15, 16, 18, 1]
const CASTERS := [3, 1, 2, 0, 0]
const STAGES := [3, 27, 11, 20, 3]
const INPUT_FRAMES := [30, 40, 34, 40, 36]
const SLOTS := [0, 1, 0, 1, 0]
const OPENINGS := [
	[Vector2(290, 871), Vector2(115, 873), Vector2(92, 606), Vector2(197, 704)],
	[Vector2(305, 873), Vector2(232, 715), Vector2(110, 875), Vector2(90, 612)],
	[Vector2(153, 810), Vector2(477, 810), Vector2(293, 700), Vector2(132, 611)],
	[Vector2(213, 707), Vector2(285, 873), Vector2(112, 873), Vector2(96, 615)],
	[Vector2(338, 725), Vector2(87, 612), Vector2(94, 872), Vector2(287, 887)],
]
const ENEMY_FEET := [Vector2(674, 693), Vector2(674, 709), Vector2(743, 686), Vector2(607, 708), Vector2(535, 725)]


func setup(b: Node, index: int) -> void:
	var progress := b.get_node("/root/Progress")
	progress.party.assign([0, 1, 2, 3] if index == POWER_SLASH else PARTY)
	b.stage_id = STAGES[index]
	b.campaign_mode = true
	# Load the selected party, then use practice rules to keep it reward-free.
	b.practice_run = false
	b.reset_game()
	b.practice_run = true
	b.start_battle()
	b.auto_mode = false
	b.speed = 1
	b.road.phase = "encounter"
	b.road.next_encounter = 1
	b.road.distance = b.road.markers[0]
	b.camera_x = b.road.distance
	b._spawn_encounter()
	# Keep a second member of the ambush in range for Power Slash.
	b.enemies.resize(2 if index == POWER_SLASH else 1)
	var origin := Vector2(b.camera_x, 0)
	b.wave_max_hp = 0
	for i in b.enemies.size():
		var enemy: Dictionary = b.enemies[i]
		b.wave_max_hp += enemy.max_hp
		enemy.pos = origin + ENEMY_FEET[index] + Vector2(83, -70)*i
		enemy.special_cd = 10.0
		enemy.move_speed = 32.0 if i == 0 else 0.0
		enemy.timer = 10.0
	for h in b.heroes:
		h.pos = origin + OPENINGS[index][h.id]
		h.move_speed = 33.0 if h.id == CASTERS[index] else 12.0
		h.timer = 10.0
		h.anim = 0.19 * h.id
	if index == 2:
		for ally in b.heroes:
			ally.hp -= 245
		var fallen: Dictionary = b.heroes[1]
		fallen.hp = 0
		fallen.state = "down"
		fallen.dead_time = 1.0
		fallen.death_landing_fx = true
	elif index == 3:
		# Leave Sniper as the only charged interrupt so NOW points to her card.
		b.heroes[3].charges = 0
		b.heroes[3].recharge = 7.0
		b._begin_threat(b.enemies[0], "howl")
		b.enemies[0].anim = 0.36


func drive(b: Node, index: int, frame: int) -> void:
	if frame == INPUT_FRAMES[index]:
		for unit in b.heroes + b.enemies:
			unit.move_speed = 0.0
		if not b.use_skill(CASTERS[index], SLOTS[index]):
			push_error("Showcase cast failed in scene %d" % index)
		b.heroes[CASTERS[index]].timer = 10.0
	elif frame == 109:
		for unit in b.heroes + b.enemies:
			unit.move_speed = 32.0
			unit.timer = 10.0
