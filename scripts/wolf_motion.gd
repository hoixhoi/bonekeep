extends RefCounted
## Render-only wolf choreography. All hits still belong to Fighter's release event.
const BossMotion = preload("res://scripts/boss_presentation.gd")
const ReactionMotion = preload("res://scripts/reaction_motion.gd")

static func matches(u: Dictionary) -> bool:
	return not u.get("hero",false) and u.get("skin",u.get("kind",""))=="wolf"

static func charge(u: Dictionary) -> float:
	if u.hp<=0 or u.state!="special" or u.released: return 0.0
	return clampf(float(u.anim)/maxf(float(u.windup),0.01),0.0,1.0)

static func frame(u: Dictionary, poses: Dictionary) -> int:
	var t := charge(u)
	if u.released:
		var after: float=u.anim-u.windup
		if after<0.18: return poses.special_impact
		if after<0.34: return poses.attack_windup
		return poses.idle[0]
	match u.move_key:
		"howl": return poses.victory if t>0.28 else poses.attack_windup
		"pounce": return poses.attack_windup if t>0.24 else poses.walk[1]
		"rend": return poses.idle[0] if t>0.65 else poses.attack_windup
		_: return poses.idle[0] if t>0.72 else poses.attack_windup

static func awakening_frame(poses: Dictionary, progress: float, reduced: bool) -> int:
	if reduced: return poses.idle[0]
	if progress<0.16: return poses.attack_windup
	if progress<0.72: return poses.victory
	return poses.attack_windup if progress<0.93 else poses.idle[0]

static func awakening_sample(progress: float, reduced: bool) -> Dictionary:
	var result := {"angle":0.0,"scale":Vector2.ONE,"lift":0.0,"offset":Vector2.ZERO,"bend":0.0}
	if reduced: return result
	# Compress, lift the neck to roar, then settle as the fire sweeps outward.
	# Only the existing cinematic clock is sampled; the planted foot never moves.
	var rise := smoothstep(0.08,0.37,progress)*(1.0-smoothstep(0.64,0.85,progress))
	var coil := (1.0-smoothstep(0.0,0.18,progress))*0.06
	var settle := sin(clampf((progress-0.72)/0.28,0.0,1.0)*PI)
	result.angle=-0.055*rise+0.025*settle
	result.scale=Vector2(1.0+coil*0.4+0.035*settle,1.0-coil+0.09*rise-0.035*settle)
	result.bend=-7.0*rise+2.5*settle
	return result

static func sample(u: Dictionary, reaction: Dictionary, reduced: bool) -> Dictionary:
	var result: Dictionary=BossMotion.sample_motion(u,reaction,reduced) if u.boss else ReactionMotion.sample(u,reaction,reduced)
	result.offset=Vector2.ZERO
	result.bend=0.0
	if reduced or u.hp<=0 or not reaction.is_empty(): return result
	var time: float=u.anim
	if u.state=="special":
		if not u.released:
			var t := charge(u)
			var wind := smoothstep(0.0,0.72,t)
			var coil := sin(wind*PI*0.5)
			var rise := smoothstep(0.70,1.0,t)
			match u.move_key:
				"howl":
					result.angle=-0.04*wind
					result.scale=Vector2(1.0-0.015*wind,1.0+0.035*wind)
					result.bend=-2.8*wind
				"pounce":
					result.angle=0.035*wind
					result.scale=Vector2(1.0+0.05*coil,1.0-0.105*coil)
					result.offset=Vector2(9.0*wind,0)
					result.bend=3.0*wind
				"rend":
					result.angle=-0.055*wind
					result.scale=Vector2(1.0+0.025*wind,1.0-0.035*wind)
					result.offset=Vector2(-5.0*rise,0)
					result.bend=-2.0*rise
				_:
					result.angle=0.045*coil-0.07*rise
					result.scale=Vector2(1.0+0.04*coil,1.0-0.085*coil+0.11*rise)
					result.offset=Vector2(6.0*coil-10.0*rise,0)
					result.bend=2.0*coil-5.0*rise
			# Chest tension is smooth and small enough to keep the planted paws stable.
			result.bend+=sin(time*9.0)*0.65*wind
		else:
			var after: float=maxf(0.0,time-float(u.windup))
			var thrust := 1.0-smoothstep(0.0,0.34,after)
			var leap := sin(clampf(after/0.34,0.0,1.0)*PI)
			result.angle=-0.045*thrust
			result.scale=Vector2(1.0+0.035*thrust,1.0-0.025*thrust)
			result.offset=Vector2(-18.0*thrust,0)
			result.lift=(13.0 if u.move_key=="pounce" else 3.0)*leap
	elif u.state=="idle":
		result.scale=Vector2(1.0,1.0+0.008*sin(time*3.2))
		result.bend=0.6*sin(time*3.2)
	return result

static func draw_body(canvas: CanvasItem, data: Dictionary, height: float, tint: Color, bend: float) -> void:
	var size_scale: float=height/data.base_height
	var size: Vector2=data.region.size*size_scale
	var origin: Vector2=-data.pivot*size_scale
	if absf(bend)<0.01:
		canvas.draw_texture_rect_region(data.texture,Rect2(origin,size),data.region,tint)
		return
	# A small shared-vertex lattice gives the neck/chest independent motion while
	# the lower edge stays planted. UVs always sample the original atlas rectangle.
	var texture_size: Vector2=data.texture.get_size()
	for row in range(4):
		for column in range(8):
			var points := PackedVector2Array()
			var uv := PackedVector2Array()
			for corner in [Vector2(0,0),Vector2(1,0),Vector2(1,1),Vector2(0,1)]:
				var p := Vector2((column+corner.x)/8.0,(row+corner.y)/4.0)
				var head := 1.0-smoothstep(0.25,0.68,p.x)
				var anchored := 1.0-smoothstep(0.45,1.0,p.y)
				points.append(origin+p*size+Vector2(-0.22,1.0)*bend*head*anchored)
				uv.append((data.region.position+p*data.region.size)/texture_size)
			canvas.draw_polygon(points,PackedColorArray([tint]),uv,data.texture)
