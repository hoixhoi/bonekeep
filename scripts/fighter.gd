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

static func frame(unit: Dictionary, reduced_idle: bool = false, poses_override: Dictionary = {}) -> int:
	# Boss AI kind and visual skin are independent; use the skin's pose map.
	var data: Dictionary = atlas[unit.get("skin",unit["kind"])]
	var poses: Dictionary = data["poses"] if poses_override.is_empty() else poses_override
	match unit["state"]:
		"down", "dead": return poses["falling"] if unit["anim"] < 0.20 else poses["down"]
		"revive": return poses["down"] if unit["anim"] < 0.18 else (poses["falling"] if unit["anim"] < 0.40 else poses["idle"][0])
		"victory": return poses["victory"]
		"stun": return poses["hurt"]
		"attack", "cast", "special":
			var special: bool = unit["state"] == "special"
			var before_recovery: bool = unit["anim"] < unit["windup"] + 0.20
			# The vault levels the spear in flight. Retain original frames for combat bounds.
			if poses_override.is_empty() and unit["skill"] == 33 and unit["state"] == "cast":
				if unit["anim"] >= unit["windup"]*0.25 and before_recovery:
					return poses["attack_impact"]
			# v10 marks ranged basic attacks as cast. They still use attack poses;
			# damage/projectile timing remains controlled by the release event.
			var magic: bool = unit["state"] == "cast" and unit["skill"] >= 0 and unit["skill"] not in [8,10,14,16,22,24,26,30,31,32,38,40,46]
			if not unit["released"]:
				return poses["special_windup"] if special else poses["cast_windup" if magic else "attack_windup"]
			if before_recovery:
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
	var result := {"pivot":Vector2(pivot[0],pivot[1]),"texture":SHEETS[data["sheet"]],"region":Rect2(box[0],box[1],box[2],box[3]),"base_height":float(data["base_height"])}
	if data.has("impact_tip") and index == data.poses.attack_impact:
		var tip: Array = data.impact_tip
		result.impact_tip = Rect2(tip[0],tip[1],tip[2],tip[3])
	return result

static func draw_sprite(canvas: CanvasItem, sprite_data: Dictionary, rect: Rect2, tint: Color = Color.WHITE) -> void:
	var region: Rect2 = sprite_data.region
	canvas.draw_texture_rect_region(sprite_data.texture, rect, region, tint)
	# The overlapping columns of the seafarers' atlas need a second crop for
	# the weapon tip or spell trail, using exactly the same scale and origin.
	if sprite_data.has("impact_tip"):
		var tip: Rect2 = sprite_data.impact_tip
		var factor := rect.size / region.size
		var pos := rect.position + (tip.position - region.position) * factor
		canvas.draw_texture_rect_region(sprite_data.texture, Rect2(pos, tip.size * factor), tip, tint)

static func portrait(kind: String) -> Dictionary:
	var texture: Texture2D = Ui.PORTRAITS[kind]
	return {"texture":texture,"region":Rect2(Vector2.ZERO,texture.get_size())}
