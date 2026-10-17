extends RefCounted
## Shared Boss presentation clock. Never owns damage, positions, RNG or reward logic.
const INTRO_TIME := 1.25
const ENRAGE_TIME := 0.85
const DEFEAT_TIME := 0.95
const PERFECT_STOP := 0.07
const MAX_SHAKE := 6.0
var enabled := true
var reduced_motion := false
var shot: Dictionary = {}
var hitstop_left := 0.0
var shake_age := 0.0
var shake_duration := 0.0
var shake_strength := 0.0
var seen: Dictionary = {}

func clear() -> void:
	shot.clear(); seen.clear()
	hitstop_left=0.0; shake_age=0.0; shake_duration=0.0; shake_strength=0.0

func begin(kind: String, id: int) -> void:
	if not enabled or kind not in ["intro","enrage","defeat"]: return
	var key := "%s:%d" % [kind,id]
	if seen.has(key): return
	seen[key]=true
	# Death supersedes every earlier presentation; repeated hits cannot restart it.
	if not shot.is_empty() and shot.kind=="defeat": return
	shot={"kind":kind,"id":id,"age":0.0,"duration":{"intro":INTRO_TIME,"enrage":ENRAGE_TIME,"defeat":DEFEAT_TIME}[kind]}
	hitstop_left=0.0
	if kind=="enrage": impulse(3.0,0.26)
	elif kind=="defeat": impulse(4.5,0.3)

func cutscene_locked() -> bool:
	return enabled and not shot.is_empty() and shot.kind in ["intro","enrage"]

func stopped() -> bool:
	return enabled and not reduced_motion and hitstop_left>0.0

func blocks_simulation() -> bool:
	return cutscene_locked() or stopped()

func perfect() -> void:
	if not enabled or reduced_motion or cutscene_locked(): return
	hitstop_left=maxf(hitstop_left,PERFECT_STOP)
	impulse(2.5,0.19)

func impulse(strength: float, duration: float) -> void:
	if not enabled or reduced_motion: return
	var current := shake_strength*maxf(0.0,1.0-shake_age/maxf(shake_duration,0.001))
	shake_strength=clampf(maxf(strength,current),0.0,MAX_SHAKE)
	shake_duration=clampf(duration,0.05,0.35)
	shake_age=0.0

func tick(real_dt: float, reduced: bool) -> void:
	reduced_motion=reduced
	if not enabled:
		clear()
		return
	if reduced:
		hitstop_left=0.0; shake_strength=0.0
	else:
		hitstop_left=maxf(0.0,hitstop_left-real_dt)
		shake_age=minf(shake_duration,shake_age+real_dt)
	if not shot.is_empty():
		shot.age+=real_dt
		if shot.age>=shot.duration: shot.clear()

func camera_offset() -> float:
	if not enabled or reduced_motion or shake_duration<=0 or shake_age>=shake_duration: return 0.0
	var fade := pow(1.0-shake_age/shake_duration,2.0)
	return shake_strength*fade*(0.7*cos(shake_age*92.0)+0.3*cos(shake_age*151.0))

func shot_alpha() -> float:
	if shot.is_empty(): return 0.0
	return minf(1.0,minf((shot.age+0.04)/0.14,(shot.duration-shot.age)/0.18))

static func sample_motion(u: Dictionary, reaction: Dictionary, reduced: bool) -> Dictionary:
	var result := {"angle":0.0,"scale":Vector2.ONE,"lift":0.0}
	if reduced: return result
	var lean := 0.0
	var compression := 0.0
	if u.hp<=0:
		compression=0.035*sin(clampf(float(u.dead_time)/0.32,0.0,1.0)*PI)
	elif not reaction.is_empty():
		if reaction.kind in ["guard","evade_recoil"]:
			lean=-0.065*(1.0-clampf(float(reaction.elapsed)/0.22,0.0,1.0))
	elif u.state=="special":
		var wind := smoothstep(0.0,1.0,clampf(float(u.anim)/maxf(0.01,float(u.windup)-float(u.hold)),0.0,1.0))
		if not u.released:
			match u.move_key:
				"slam": lean=-0.055*wind; compression=0.04*wind
				"howl": lean=0.045*wind; compression=-0.035*wind
				"pounce": lean=-0.035*wind; compression=0.10*wind
				"rend": lean=0.055*wind; compression=0.025*wind
		else:
			var settle := 1.0-smoothstep(0.0,1.0,clampf((float(u.anim)-float(u.windup))/0.3,0.0,1.0))
			lean=0.075*settle; compression=-0.035*settle
	elif u.state=="walk":
		lean=0.014*sin(float(u.anim)*TAU*4.25)
	result.angle=-lean # Boss faces left; feet remain the transform origin.
	result.scale=Vector2(1.0+compression*0.25,1.0-compression)
	return result
