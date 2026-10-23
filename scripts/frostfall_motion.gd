extends RefCounted
## Pure, foot-anchored presentation for the Frostfall cast. Never advances combat.
const KINDS = ["dragoon", "rune_witch", "bard", "trapper", "snow_yeti", "ice_wraith", "frost_drake", "snow_wolf", "ice_slime", "frost_king"]
const WALK_FPS = 8.5
const VAULT_HEIGHT = 42.0

static func applies(unit: Dictionary) -> bool:
	return unit.get("skin",unit.get("kind","")) in KINDS

static func sample(unit: Dictionary, clock: float, reduced: bool, walk_frames: int = 4) -> Dictionary:
	var motion := {"offset":Vector2.ZERO, "ground_offset":Vector2.ZERO, "angle":0.0,
		"scale":Vector2.ONE, "shadow_scale":1.0, "vault_progress":0.0}
	if reduced or not applies(unit): return motion
	var kind: String = unit.get("skin",unit["kind"])
	var state: String = unit["state"]
	var elapsed: float = unit["anim"]
	var direction := 1.0 if unit["hero"] else -1.0
	var heavy := kind in ["snow_yeti","frost_king"]
	var floating := kind in ["ice_wraith","frost_drake"]
	var slime := kind == "ice_slime"
	var phase := clock * (1.55 if heavy else 2.15) + float(unit["id"]) * 1.37
	var scale := Vector2.ONE
	var angle := 0.0
	var lift := 0.0
	# The authored falling/down poses carry the silhouette; only soften the settle.
	if state in ["down","dead"]:
		var settle := sin(PI * clampf(elapsed / 0.30,0,1))
		scale = Vector2(1.0+0.025*settle,1.0-0.035*settle)
	elif state == "revive":
		var rise := 1.0-smoothstep(0.18,0.65,elapsed)
		scale = Vector2(1.0+0.018*rise,1.0-0.035*rise)
	elif state == "stun":
		angle = -direction * 0.018
		scale = Vector2(1.008,0.988)
	else:
		# Breathing scales around the foot pivot, so standing feet stay on the road.
		var breath := sin(phase) * (0.018 if slime else 0.005)
		scale = Vector2(1.0-breath*0.45,1.0+breath)
		if floating:
			lift = (7.0 if kind == "ice_wraith" else 5.0) + sin(phase)*2.8
			angle = sin(phase*0.7)*0.009
		if state == "walk":
			# Match Fighter.frame's catalog walk cycle, including older two-pose sheets.
			var stride := elapsed * TAU * WALK_FPS / maxi(2,walk_frames)
			var step := absf(sin(stride))
			angle += sin(stride) * (0.010 if heavy else 0.016)
			if floating:
				lift += sin(stride)*1.5
				scale.y += sin(stride)*0.009
			elif slime:
				lift = step*5.0
				scale += Vector2(-0.025,0.035)*sin(stride*2.0)
			else:
				lift = step*(0.9 if heavy else 1.7)
				scale += Vector2(0.004,-0.008)*cos(stride*2.0)
		elif state in ["attack","cast","special"]:
			var windup: float = maxf(0.01,unit["windup"])
			var duration: float = maxf(windup+0.01,unit["duration"])
			var casting: bool = state == "cast" and unit["skill"] >= 0
			var weight := 0.75 if casting else (1.15 if heavy else 1.0)
			if not unit["released"]:
				var anticipation := smoothstep(0,windup,elapsed)
				angle += -direction * 0.028 * anticipation * weight
				scale += Vector2(0.012,-0.018)*anticipation
			else:
				var recovery := 1.0-smoothstep(windup,duration,elapsed)
				angle += direction * 0.055 * recovery * weight
				scale += Vector2(-0.009,0.012)*recovery
			if kind == "dragoon" and unit["skill"] == 17:
				if not unit["released"]:
					var travel := smoothstep(0,windup,elapsed)
					motion["vault_progress"] = travel
					lift = VAULT_HEIGHT*sin(PI*travel)
					angle = direction*0.035*sin(PI*travel)
				else:
					var land := 1.0-smoothstep(windup,windup+0.18,elapsed)
					scale += Vector2(0.018,-0.035)*land
		# Brief restrained recoil augments the actual hurt pose without moving combat feet.
		if unit.get("hurt",0.0) > 0:
			var recoil := clampf(unit["hurt"]/0.19,0,1)
			angle -= direction*0.038*recoil
			scale += Vector2(0.009,-0.014)*recoil
	motion["angle"] = clampf(angle,-0.085,0.085)
	motion["scale"] = Vector2(clampf(scale.x,0.95,1.06),clampf(scale.y,0.94,1.06))
	motion["offset"] = Vector2(0,-lift)
	motion["shadow_scale"] = 1.0-clampf(lift/VAULT_HEIGHT,0,1)*0.24
	return motion

static func transform(foot: Vector2, motion: Dictionary) -> Transform2D:
	return Transform2D(motion["angle"],motion["scale"],0.0,foot+motion["offset"])
