extends RefCounted
## Projectile movement and target lifetime are independent from attack animation.
static func make(owner: Dictionary, target: Dictionary, damage: int, kind: String, color: Color, skill: int = -1) -> Dictionary:
	var pos: Vector2 = owner["pos"] + Vector2(35 if owner["hero"] else -35, -owner["height"] * 0.58)
	return {"owner":owner["id"],"hero":owner["hero"],"target":target["id"],"pos":pos,"previous":pos,
		"damage":damage,"kind":kind,"color":color,"skill":skill,"life":4.0,"speed":1000.0 if kind == "piercing" else (720.0 if kind == "pellet" else (320.0 if kind in ["grenade","acid_flask"] else (560.0 if kind in ["arrow","sky_spear","storm"] else 430.0))),
		"aim":target["pos"] + Vector2(0,-target["height"] * 0.48)}

static func step(shot: Dictionary, target: Dictionary, dt: float) -> bool:
	shot["life"] -= dt
	shot["previous"] = shot["pos"]
	if not target.is_empty() and target["hp"] > 0:
		shot["aim"] = target["pos"] + Vector2(0,-target["height"] * 0.48)
	var pos: Vector2 = shot["pos"]
	var aim: Vector2 = shot["aim"]
	var arrived: bool = pos.distance_to(aim) <= shot["speed"] * dt + 5
	shot["pos"] = pos.move_toward(aim, shot["speed"] * dt)
	return arrived
