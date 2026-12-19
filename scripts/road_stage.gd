extends RefCounted
## Travel distance is frozen during encounters. Boss arrival is not victory.
const Frost = preload("res://scripts/frostfall_data.gd")
const Sunken = preload("res://scripts/sunken_reach_data.gd")
const Inferno = preload("res://scripts/inferno_content.gd")
const SkyContent = preload("res://scripts/sky_ruins_content.gd")
const LENGTHS = [1600.0, 1900.0, 2300.0, 2650.0, 3000.0, 3450.0, 2800.0, 3100.0, 3500.0, 3750.0, 4000.0, 4400.0] + Inferno.LENGTHS + SkyContent.LENGTHS + Frost.LENGTHS + Sunken.LENGTHS
const BOSSES = [
	{"kind":"wolf","name":"Fenfang, the Alpha","move":"SAVAGE POUNCE","hp":1050,"damage":30,"height":161.0,"reach":100.0,"rate":2.5,"tint":Color(1.12,0.88,0.83)},
	{"kind":"skeleton","name":"The Fallen Captain","move":"BONE CLEAVE","hp":1400,"damage":35,"height":190.0,"reach":102.0,"rate":2.6,"tint":Color(1.12,1.05,0.77)},
	{"kind":"orc","name":"Gorath, the Warlord","move":"EARTHSHATTER","hp":2100,"damage":42,"height":212.0,"reach":112.0,"rate":2.8,"tint":Color(1.1,0.85,0.8)},
	{"kind":"slime","name":"The Azure Sovereign","move":"ACID RAIN","hp":2500,"damage":39,"height":163.0,"reach":285.0,"rate":2.5,"tint":Color(0.8,1.05,1.2)},
	{"kind":"necromancer","name":"Morthis, Soul Binder","move":"SOUL VOLLEY","hp":3000,"damage":45,"height":197.0,"reach":345.0,"rate":2.6,"tint":Color(1.1,0.8,1.15)},
	{"kind":"bone_king","name":"The Bone King","move":"ROYAL JUDGEMENT","hp":4100,"damage":54,"height":234.0,"reach":135.0,"rate":2.6,"tint":Color.WHITE},
	{"kind":"golem","skin":"shardbreaker","name":"Shardbreaker","move":"CRYSTAL SHOCKWAVE","hp":4200,"damage":53,"height":234.0,"reach":133.0,"rate":2.7,"tint":Color.WHITE},
	{"kind":"mushroom","skin":"spore_matriarch","name":"The Spore Matriarch","move":"SPORE BLOOM","hp":4500,"damage":51,"height":215.0,"reach":295.0,"rate":2.6,"tint":Color(1.15,0.95,1.2)},
	{"kind":"wraith","skin":"drowned_oracle","name":"The Drowned Oracle","move":"TIDAL REQUIEM","hp":5100,"damage":58,"height":237.0,"reach":330.0,"rate":2.7,"tint":Color(0.9,1.1,1.15)},
	{"kind":"bat","skin":"echo_queen","name":"Nyx, the Echo Queen","move":"SONIC DIVE","hp":5400,"damage":56,"height":193.0,"reach":110.0,"rate":2.0,"tint":Color(1.2,0.85,1.2)},
	{"kind":"wraith","skin":"lantern_warden","name":"The Lantern Warden","move":"SOUL TETHER","hp":5900,"damage":61,"height":231.0,"reach":345.0,"rate":2.5,"tint":Color(0.8,1.22,1.0)},
	{"kind":"golem","skin":"crystal_regent","name":"The Crystal Regent","move":"PRISM BURST","enraged_move":"CRYSTAL COLLAPSE","hp":6800,"damage":65,"height":241.0,"reach":140.0,"rate":2.5,"tint":Color(1.18,0.85,1.2)}
] + Inferno.BOSSES + SkyContent.BOSSES + Frost.BOSSES + Sunken.BOSSES
var stage_id := 0
var distance := 0.0
var length := 1600.0
var markers: Array[float] = []
var next_encounter := 0
var cleared := 0
var phase := "travel"
var boss_spawned := false
var boss_defeated := false
var recovery := 0.0

func configure(id: int, count: int) -> void:
	stage_id = id
	length = LENGTHS[id]
	distance = 0
	markers.clear()
	for i in range(count):
		markers.append(length * (i + 1) / (count + 1))
	next_encounter = 0
	cleared = 0
	phase = "travel"
	boss_spawned = false
	boss_defeated = false
	recovery = 0

func step(dt: float, walking_speed: float) -> String:
	if phase != "travel":
		return ""
	recovery = maxf(0, recovery - dt)
	if recovery > 0:
		return ""
	var stop := markers[next_encounter] if next_encounter < markers.size() else length
	distance = minf(stop, distance + walking_speed * dt)
	if distance >= stop:
		if next_encounter < markers.size():
			next_encounter += 1
			phase = "encounter"
			return "encounter"
		elif not boss_spawned:
			boss_spawned = true
			phase = "boss"
			return "boss"
	return ""

func finish_encounter() -> void:
	cleared += 1
	phase = "travel"
	recovery = 1.1

func fraction() -> float:
	return clampf(distance / length, 0, 1)
