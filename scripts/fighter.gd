extends RefCounted
## Per-character action timing. Attack events happen once at the release frame.
const Atlas = preload("res://scripts/animation_data.gd")
const Ui = preload("res://scripts/ui_assets.gd")
const MAP_PATH = "res://assets/catalog.json"
const SHEETS = Atlas.SHEETS
static var atlas: Dictionary = Atlas.DATA

static func make(id: int, kind: String, hero: bool, pos: Vector2, hp: int, attack: int, reach: float, move_speed: float, rate: float, height: float) -> Dictionary:
	return {"id":id, "kind":kind, "hero":hero, "pos":pos, "hp":hp, "max_hp":hp,
		"damage":attack, "reach":reach, "move_speed":move_speed, "rate":rate, "height":height,
		"state":"idle", "anim":0.0, "timer":0.3, "flash":0.0, "stun":0.0, "dead_time":0.0,
		"shield":0, "mp":0.0, "cd":[0.0,0.0], "target":-1, "skill":-1, "released":false,
		"windup":0.32, "duration":0.7, "boss":false, "special_cd":6.0, "enraged":false,
		"hero_index":-1, "rewarded":false, "attack":0.0, "hurt":0.0,
		"root":0.0, "evade":0.0, "regen_time":0.0, "regen_tick":0.0,
		"follow_time":0.0, "follow_target":-1, "follow_damage":0}

static func state(unit: Dictionary, value: String) -> void:
	if unit["state"] != value:
		unit["state"] = value
		unit["anim"] = 0.0

static func attack(unit: Dictionary, target: int, skill: int = -1, special: bool = false) -> void:
	unit["target"] = target
	unit["skill"] = skill
	unit["released"] = false
	unit["anim"] = 0.0
	unit["state"] = "special" if special else ("cast" if skill >= 0 or unit["reach"] > 160 else "attack")
	unit["windup"] = 1.1 if special else (0.38 if unit["reach"] > 160 else 0.32)
	unit["duration"] = 1.55 if special else 0.72
	unit["timer"] = unit["rate"]

static func tick(unit: Dictionary, dt: float) -> bool:
	unit["anim"] += dt
	unit["flash"] = maxf(0, unit["flash"] - dt)
	unit["hurt"] = maxf(0, unit["hurt"] - dt)
	unit["root"] = maxf(0, unit["root"] - dt)
	unit["evade"] = maxf(0, unit["evade"] - dt)
	unit["follow_time"] = maxf(0, unit["follow_time"] - dt)
	unit["timer"] = maxf(0, unit["timer"] - dt)
	for slot in range(2):
		unit["cd"][slot] = maxf(0, unit["cd"][slot] - dt)
	if unit["hp"] <= 0:
		state(unit, "down" if unit["hero"] else "dead")
		unit["dead_time"] += dt
		return false
	if unit["state"] == "revive":
		if unit["anim"] >= 0.65:
			state(unit,"idle")
		return false
	if unit["stun"] > 0:
		unit["stun"] = maxf(0, unit["stun"] - dt)
		state(unit,"stun")
		return false
	if unit["state"] == "stun":
		state(unit,"idle")
	if unit["state"] in ["attack", "cast", "special"]:
		if not unit["released"] and unit["anim"] >= unit["windup"]:
			unit["released"] = true
			return true
		if unit["anim"] >= unit["duration"]:
			state(unit,"idle")
	return false

static func busy(unit: Dictionary) -> bool:
	return unit["state"] in ["attack", "cast", "special", "revive", "stun", "down", "dead", "victory"]

static func sequence_frame(unit: Dictionary, action: String, phase: float) -> int:
	# Authored visual sequences sample simulation time without owning any events.
	var data: Dictionary = atlas[unit.get("skin",unit["kind"])]
	var sequence: Array = data.get("animations",{}).get(action,[])
	if sequence.is_empty(): return data["poses"]["idle"][0]
	return sequence[clampi(int(clampf(phase,0.0,1.0)*sequence.size()),0,sequence.size()-1)]

static func frame(unit: Dictionary, reduced_idle: bool = false) -> int:
	# Boss AI kind and visual skin are independent; use the skin's pose map.
	var data: Dictionary = atlas[unit.get("skin",unit["kind"])]
	var poses: Dictionary = data["poses"]
	if data.has("animations"):
		match unit["state"]:
			"down", "dead": return sequence_frame(unit,"down",float(unit["dead_time"])/0.32)
			"attack", "cast", "special":
				var magic: bool = unit["state"] == "cast" and unit["skill"] >= 0 and unit["skill"] not in [8,10,14]
				var phase: float = 0.5*clampf(float(unit["anim"])/maxf(0.001,float(unit["windup"])),0.0,1.0)
				if unit["released"]:
					phase=0.5+0.5*clampf((float(unit["anim"])-float(unit["windup"]))/maxf(0.001,float(unit["duration"])-float(unit["windup"])),0.0,1.0)
				return sequence_frame(unit,"cast" if magic else "attack",phase)
			"walk":
				return poses["walk"][int(unit["anim"]*8.5)%poses["walk"].size()]
			"stun": return poses["hurt"]
			"victory": return poses["victory"]
			"revive": return poses["idle"][0]
		if unit["hurt"]>0: return poses["hurt"]
		return poses["idle"][0 if reduced_idle else int(unit["anim"]*6.0)%poses["idle"].size()]
	match unit["state"]:
		"down", "dead": return poses["falling"] if unit["anim"] < 0.20 else poses["down"]
		"revive": return poses["down"] if unit["anim"] < 0.18 else (poses["falling"] if unit["anim"] < 0.40 else poses["idle"][0])
		"victory": return poses["victory"]
		"stun": return poses["hurt"]
		"attack", "cast", "special":
			var special: bool = unit["state"] == "special"
			# v10 marks ranged basic attacks as cast. They still use attack poses;
			# damage/projectile timing remains controlled by the release event.
			var magic: bool = unit["state"] == "cast" and unit["skill"] >= 0 and unit["skill"] not in [8,10,14]
			if not unit["released"]:
				return poses["special_windup"] if special else poses["cast_windup" if magic else "attack_windup"]
			if unit["anim"] < unit["windup"] + 0.20:
				return poses["special_impact"] if special else poses["cast_impact" if magic else "attack_impact"]
			return poses["recovery"]
	if unit["hurt"] > 0: return poses["hurt"]
	if unit["state"] == "walk":
		return poses["walk"][int(unit["anim"] * 8.5) % poses["walk"].size()]
	return poses["idle"][0 if reduced_idle else int(unit["anim"] * 2.0) % poses["idle"].size()]

static func sprite(kind: String, frame_index: int) -> Dictionary:
	var data: Dictionary = atlas[kind]
	var index := clampi(frame_index, 0, data["frames"].size()-1)
	var box: Array = data["frames"][index]
	var pivot: Array = data["pivots"][index]
	return {"pivot":Vector2(pivot[0],pivot[1]),"texture":SHEETS[data["sheet"]],"region":Rect2(box[0],box[1],box[2],box[3]),"base_height":float(data["base_height"])}

static func portrait(kind: String) -> Dictionary:
	var texture: Texture2D = Ui.PORTRAITS[kind]
	return {"texture":texture,"region":Rect2(Vector2.ZERO,texture.get_size())}
