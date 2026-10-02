extends RefCounted
## Stage 1 presentation only. These samples never alter combat positions or timing.

static func smooth_weight(value: float) -> float:
	var t := clampf(value,0.0,1.0)
	return t*t*(3.0-2.0*t)

static func sample(u: Dictionary, reaction: Dictionary, reduced: bool) -> Dictionary:
	var result := {"angle":0.0,"scale":Vector2.ONE,"lift":0.0}
	if reduced or u.get("boss",false): return result
	var direction := 1.0 if u.hero else -1.0
	var lean := 0.0
	var squash := 0.0
	if u.hp<=0: return result
	if not reaction.is_empty():
		var t: float=reaction.elapsed
		var duration: float=reaction.duration
		match reaction.kind:
			"failed", "disrupt":
				if t<0.14:
					lean=-0.10*sin(PI*t/0.14)
				elif t>duration-0.22:
					# Plant the feet before lifting the torso. No return-to-anchor tween.
					squash=0.13*(1.0-smooth_weight((t-duration+0.22)/0.22))
			"revive": squash=0.12*(1.0-smooth_weight(t/duration))
			"evade":
				lean=-0.10*sin(PI*clampf(t/duration,0,1))
				squash=0.07*sin(PI*clampf(t/duration,0,1))
			"guard", "evade_recoil":
				lean=-0.08*(1.0-smooth_weight(t/0.18))
				squash=0.07*(1.0-smooth_weight(t/0.24))
	elif u.hero and u.get("pose_time",0)>0:
		match u.pose:
			"guard":
				var set_weight := smooth_weight((0.85-float(u.pose_time))/0.12)
				var impact: float=u.get("guard_impact",0.0)/0.26
				lean=0.055*set_weight-0.10*impact
				squash=0.045*set_weight+0.055*impact
			"evade": lean=-0.055; squash=0.05
			"heal", "disrupt":
				var anticipation := smooth_weight(float(u.anim)/maxf(0.01,u.windup))
				var release := smooth_weight((float(u.anim)-float(u.windup))/maxf(0.01,float(u.duration)-float(u.windup)))
				lean=(-0.045*anticipation if not u.released else 0.075*(1.0-release))
				squash=(0.035*anticipation if not u.released else -0.025*(1.0-release))
	elif u.state in ["attack","cast","special"]:
		var anticipation := smooth_weight(float(u.anim)/maxf(0.01,float(u.windup)-float(u.get("hold",0.0))))
		if not u.released:
			lean=-0.065*anticipation
			squash=0.065*anticipation if u.get("move_key","")=="pounce" else 0.025*anticipation
		else:
			var recovery := smooth_weight((float(u.anim)-float(u.windup))/maxf(0.01,float(u.duration)-float(u.windup)))
			lean=0.10*(1.0-recovery)
			squash=-0.025*(1.0-recovery)
	elif u.hurt>0:
		lean=-0.06*clampf(float(u.hurt)/0.2,0,1)
	elif u.state=="walk":
		# Existing walk frames carry the stride; only add a small weight transfer.
		lean=0.016*sin(float(u.anim)*TAU*4.25)
		squash=0.012*absf(sin(float(u.anim)*TAU*4.25))
	result.angle=lean*direction
	result.scale=Vector2(1.0+squash*0.35,1.0-squash)
	return result
