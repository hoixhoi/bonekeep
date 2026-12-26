extends Node
## Persistent campaign and upgrades shared by the menus and battle scene.
signal changed

const Inferno = preload("res://scripts/inferno_content.gd")
const SkyContent = preload("res://scripts/sky_ruins_content.gd")
const Frost = preload("res://scripts/frostfall_data.gd")
const Sunken = preload("res://scripts/sunken_reach_data.gd")
const HERO_COUNT = 24
const SKILL_COUNT = HERO_COUNT * 2

const BASE_HP = [452, 320, 310, 336, 562, 428, 466, 396] + Inferno.HERO_HP + SkyContent.HERO_HP + Frost.HP + Sunken.HP
const BASE_MP = [100, 160, 140, 120, 100, 120, 140, 120] + Inferno.HERO_MP + SkyContent.HERO_MP + Frost.MP + Sunken.MP
const BASE_ATTACK = [28, 23, 13, 21, 33, 25, 22, 30] + Inferno.HERO_ATTACK + SkyContent.HERO_ATTACK + Frost.ATTACK + Sunken.ATTACK
const BASE_LEVEL = [18, 18, 17, 18, 20, 19, 19, 18] + Inferno.HERO_LEVEL + SkyContent.HERO_LEVEL + Frost.LEVEL + Sunken.LEVEL
const MAX_RANK = 20
const MAX_SKILL_RANK = 5
const RELEASE_VERSION = "30.0.0"
const STAGES = [
	{"name": "Greenwood Trail", "region": "GREENWOOD", "description": "Follow the woodland road and face Fenfang, the Alpha.", "level": 17, "waves": 3, "hp": 0.95, "damage": 0.75, "roster": [2, 5, 3], "coins": 120, "gems": 3, "tint": Color(0.9, 1.0, 0.9)},
	{"name": "Ruined Outpost", "region": "THE BORDERLANDS", "description": "Reclaim the outpost from its skeletal guards.", "level": 18, "waves": 2, "hp": 1.05, "damage": 0.85, "roster": [1, 2, 4, 6, 7], "coins": 170, "gems": 4, "tint": Color(1.0, 0.93, 0.85)},
	{"name": "Windridge Pass", "region": "THE HIGH ROAD", "description": "Hold the pass against the gathered horde.", "level": 20, "waves": 3, "hp": 1.0, "damage": 1.0, "roster": [0, 1, 2, 3, 4, 5, 6, 7], "coins": 230, "gems": 5, "tint": Color.WHITE},
	{"name": "Moonlit Bridge", "region": "SILVERFALL", "description": "Break the ambush beneath the pale moon.", "level": 22, "waves": 3, "hp": 1.55, "damage": 1.12, "roster": [0, 2, 3, 4, 5], "coins": 300, "gems": 6, "tint": Color(0.78, 0.88, 1.0)},
	{"name": "Blackthorn Keep", "region": "THE FORBIDDEN MARCH", "description": "Silence the necromancer's war council.", "level": 24, "waves": 3, "hp": 1.9, "damage": 1.28, "roster": [0, 1, 2, 3, 4, 5], "coins": 390, "gems": 8, "tint": Color(0.95, 0.79, 1.0)},
	{"name": "The Last Stand", "region": "THE CASTLE GATES", "description": "Face the Bone King and end the siege.", "level": 26, "waves": 4, "hp": 2.35, "damage": 1.42, "roster": [0, 1, 2, 3, 4, 5, 6, 7], "coins": 520, "gems": 10, "tint": Color(1.0, 0.81, 0.82)},
	{"name": "Crystal Caverns", "region": "BENEATH THE KEEP", "description": "Follow the glow into the shattered caves.", "level": 27, "waves": 3, "hp": 1.55, "damage": 1.12, "roster": [8, 9, 9, 10, 11], "coins": 630, "gems": 12, "tint": Color.WHITE},
	{"name": "Fungal Depths", "region": "THE VIOLET GROTTO", "description": "Cross the blooming grotto before its spores spread.", "level": 28, "waves": 3, "hp": 1.8, "damage": 1.24, "roster": [10, 9, 10, 11, 10], "coins": 750, "gems": 14, "tint": Color(0.94, 0.86, 1.0)},
	{"name": "Sunken Sanctum", "region": "THE FORGOTTEN TEMPLE", "description": "Face the spirit haunting the drowned halls.", "level": 30, "waves": 4, "hp": 2.0, "damage": 1.35, "roster": [11, 8, 9, 11, 10, 8], "coins": 900, "gems": 16, "tint": Color(0.82, 1.0, 1.0)},
	{"name": "Echoing Chasm", "region": "THE SHATTERED BRIDGE", "description": "Cross the abyss and silence the wings below.", "level": 31, "waves": 4, "hp": 2.15, "damage": 1.40, "roster": [9, 9, 11, 8, 9], "coins": 1050, "gems": 18, "tint": Color(0.87, 0.88, 1.0)},
	{"name": "Lantern Ruins", "region": "THE LOST SHRINE", "description": "Follow the lanterns to their spectral keeper.", "level": 32, "waves": 4, "hp": 2.30, "damage": 1.46, "roster": [11, 8, 10, 11, 9, 8], "coins": 1200, "gems": 20, "tint": Color(0.90, 1.0, 0.98)},
	{"name": "Crystal Heart", "region": "THE PRISM THRONE", "description": "Shatter the Regent and free the cavern's heart.", "level": 34, "waves": 5, "hp": 2.45, "damage": 1.52, "roster": [8, 11, 10, 9, 8, 11], "coins": 1500, "gems": 24, "tint": Color(1.0, 0.9, 1.0)}
] + Inferno.STAGES + SkyContent.STAGES + Frost.STAGES + Sunken.STAGES

# Deliberate encounter compositions give each cavern route a different rhythm.
const CAVE_ENCOUNTERS = [
	[[9,9,8], [8,10,9,9], [8,11,10,9,8]],
	[[10,9,10], [10,10,9,11], [10,11,10,9,10]],
	[[11,9,11], [8,11,9,11], [11,8,10,11,9], [8,11,8,9,11,10]],
	[[9,9,9,9], [9,11,9,9,11], [8,9,9,11,9], [9,11,9,8,9,11]],
	[[11,8,9], [8,11,10,11], [11,11,8,10,9], [8,11,8,11,10,9]],
	[[8,9,10], [11,10,9,8], [8,8,11,9,10], [11,10,8,11,9,10], [8,11,8,10,9,11]]
]

var save_path := "user://small_heroes.cfg"
var coins := 1284
var gems := 36
var hero_ranks: Array[int] = _validated_list([], BASE_HP.size(), MAX_RANK)
var skill_ranks: Array[int] = _validated_list([], BASE_HP.size() * 2, MAX_SKILL_RANK)
var stars: Array[int] = _validated_list([], STAGES.size(), 3)
var party: Array[int] = [0, 1, 2, 3]
var auto_enabled := false
var default_speed := 1
var show_damage := true
var reduce_motion := false
var skill_sound := true
var music_enabled := true
var effects_enabled := true
var last_save_error := OK


func _ready() -> void:
	load_progress()


func load_progress() -> void:
	var config := ConfigFile.new()
	var migrated := false
	if config.load(save_path) != OK:
		# v4 used a different application name and therefore a different user folder.
		# Never overwrite a current v5/v6 save, and never migrate into test saves.
		var legacy := OS.get_user_data_dir().get_base_dir().path_join("Small Heroes - Windridge Pass").path_join("small_heroes.cfg")
		if save_path != "user://small_heroes.cfg" or config.load(legacy) != OK:
			return
		migrated = true
	# The original currency-only save is upgraded without discarding its wallet.
	coins = clampi(int(config.get_value("progress", "coins", 1284)), 0, 999999)
	gems = clampi(int(config.get_value("progress", "gems", 36)), 0, 99999)
	var saved_heroes: Variant = config.get_value("heroes", "ranks", [])
	var saved_skills: Variant = config.get_value("heroes", "skills", [])
	var saved_stars: Variant = config.get_value("campaign", "stars", [])
	var saved_party: Variant = config.get_value("heroes", "party", [])
	# The two published Frostfall-only releases reused the Inferno/Sky slots.
	# Their release stamp identifies those IDs; all other saves keep v26 semantics.
	var saved_release := str(config.get_value("progress", "release", ""))
	if int(config.get_value("progress", "schema", 0)) == 4 and saved_release in ["27.0.0", "27.1.0"]:
		saved_heroes = _relocate_frostfall(saved_heroes,8,Frost.HERO_OFFSET,4,BASE_HP.size(),MAX_RANK)
		saved_skills = _relocate_frostfall(saved_skills,16,Frost.SKILL_OFFSET,8,BASE_HP.size()*2,MAX_SKILL_RANK)
		saved_stars = _relocate_frostfall(saved_stars,12,Frost.STAGE_OFFSET,6,STAGES.size(),3)
		if saved_party is Array:
			saved_party = saved_party.duplicate()
			for i in range(saved_party.size()):
				var hero := int(saved_party[i])
				saved_party[i] = Frost.HERO_OFFSET+hero-8 if hero >= 8 and hero < 12 else (hero if hero >= 0 and hero < 8 else -1)
	hero_ranks = _validated_list(saved_heroes,BASE_HP.size(),MAX_RANK)
	skill_ranks = _validated_list(saved_skills,BASE_HP.size()*2,MAX_SKILL_RANK)
	stars = _validated_list(saved_stars,STAGES.size(),3)
	party = _validated_party(saved_party)
	auto_enabled = bool(config.get_value("options", "auto", false))
	default_speed = clampi(int(config.get_value("options", "speed", 1)), 1, 2)
	show_damage = bool(config.get_value("options", "damage_numbers", true))
	reduce_motion = bool(config.get_value("options", "reduce_motion", false))
	skill_sound = bool(config.get_value("options", "skill_sound", true))
	# Respect a player's previous mute choice until they set these independently.
	music_enabled = bool(config.get_value("options", "music", skill_sound))
	effects_enabled = bool(config.get_value("options", "effects", skill_sound))
	if migrated:
		save_progress()
	changed.emit()


func _relocate_frostfall(value: Variant, old_offset: int, new_offset: int, count: int, length: int, maximum: int) -> Array[int]:
	var result := _validated_list([],length,maximum)
	if value is Array:
		for i in range(mini(old_offset,value.size())):
			result[i] = clampi(int(value[i]),0,maximum)
		for i in range(count):
			if old_offset+i < value.size():
				result[new_offset+i] = clampi(int(value[old_offset+i]),0,maximum)
	return result


func _validated_list(value: Variant, length: int, maximum: int) -> Array[int]:
	var result: Array[int] = []
	for i in range(length):
		result.append(clampi(int(value[i]), 0, maximum) if value is Array and i < value.size() else 0)
	return result

func _validated_party(value: Variant) -> Array[int]:
	var chosen: Array[int] = []
	if value is Array:
		for item in value:
			var id := int(item)
			if id >= 0 and id < BASE_HP.size() and id not in chosen:
				chosen.append(id)
			if chosen.size() == 4: break
	for id in range(BASE_HP.size()):
		if chosen.size() == 4: break
		if id not in chosen: chosen.append(id)
	return chosen

func choose_hero(slot: int, hero: int) -> bool:
	if slot < 0 or slot >= 4 or hero < 0 or hero >= BASE_HP.size(): return false
	var other := party.find(hero)
	if other == slot: return true
	if other >= 0: party[other] = party[slot]
	party[slot] = hero
	save_progress()
	return true


func save_progress() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "schema", 4)
	config.set_value("progress", "release", RELEASE_VERSION)
	config.set_value("progress", "coins", coins)
	config.set_value("progress", "gems", gems)
	config.set_value("heroes", "ranks", hero_ranks)
	config.set_value("heroes", "skills", skill_ranks)
	config.set_value("heroes", "party", party)
	config.set_value("campaign", "stars", stars)
	config.set_value("options", "auto", auto_enabled)
	config.set_value("options", "speed", default_speed)
	config.set_value("options", "damage_numbers", show_damage)
	config.set_value("options", "reduce_motion", reduce_motion)
	config.set_value("options", "skill_sound", skill_sound)
	config.set_value("options", "music", music_enabled)
	config.set_value("options", "effects", effects_enabled)
	var temporary := save_path + ".tmp"
	last_save_error = config.save(temporary)
	if last_save_error == OK:
		last_save_error = DirAccess.rename_absolute(ProjectSettings.globalize_path(temporary), ProjectSettings.globalize_path(save_path))
	changed.emit()


func hero_level(hero: int) -> int:
	return BASE_LEVEL[hero] + hero_ranks[hero]


func hero_hp(hero: int, extra: int = 0) -> int:
	return roundi(BASE_HP[hero] * (1.0 + (hero_ranks[hero] + extra) * 0.08))


func hero_mp(hero: int, extra: int = 0) -> float:
	return float(BASE_MP[hero] + (hero_ranks[hero] + extra) * 3)


func hero_attack(hero: int, extra: int = 0) -> int:
	return roundi(BASE_ATTACK[hero] * (1.0 + (hero_ranks[hero] + extra) * 0.09))


func skill_power(skill: int, extra_rank: int = 0) -> float:
	return 1.0 + hero_ranks[skill / 2] * 0.05 + (skill_ranks[skill] + extra_rank) * 0.2


func hero_cost(hero: int) -> int:
	return 180 + hero_ranks[hero] * 90


func skill_cost(skill: int) -> int:
	return 6 + skill_ranks[skill] * 4


func upgrade_hero(hero: int) -> bool:
	if hero < 0 or hero >= BASE_HP.size() or hero_ranks[hero] >= MAX_RANK or coins < hero_cost(hero):
		return false
	coins -= hero_cost(hero)
	hero_ranks[hero] += 1
	save_progress()
	return true


func upgrade_skill(skill: int) -> bool:
	if skill < 0 or skill >= BASE_HP.size() * 2 or skill_ranks[skill] >= MAX_SKILL_RANK or gems < skill_cost(skill):
		return false
	gems -= skill_cost(skill)
	skill_ranks[skill] += 1
	save_progress()
	return true


func is_unlocked(stage: int) -> bool:
	if stage < 0 or stage >= STAGES.size():
		return false
	for i in range(stage):
		if stars[i] == 0:
			return false
	return true


func next_stage() -> int:
	for i in range(STAGES.size()):
		if stars[i] == 0:
			return i
	return STAGES.size() - 1


func total_stars() -> int:
	var total := 0
	for value in stars:
		total += value
	return total


func cleared_stages() -> int:
	var total := 0
	for value in stars:
		if value > 0:
			total += 1
	return total


func party_level() -> float:
	var total := 0.0
	for i in party:
		total += hero_level(i)
	return total / 4.0


func complete_stage(stage: int, earned_stars: int) -> Dictionary:
	if not is_unlocked(stage):
		return {}
	var previous := stars[stage]
	var first := previous == 0
	var best := maxi(previous, clampi(earned_stars, 1, 3))
	var coin_reward: int = STAGES[stage]["coins"] if first else roundi(STAGES[stage]["coins"] / 3.0)
	var gem_reward: int = STAGES[stage]["gems"] if first else maxi(0, best - previous)
	stars[stage] = best
	coins = mini(999999, coins + coin_reward)
	gems = mini(99999, gems + gem_reward)
	save_progress()
	return {"first_clear": first, "coins": coin_reward, "gems": gem_reward, "stars": earned_stars, "best": best}
