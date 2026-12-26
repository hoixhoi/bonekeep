extends "res://scripts/battle.gd"
## Shared reaction combat. The original trial remains an isolated regression fixture.
@export var campaign_mode := false
var guard_provider := -1
var evade_provider := -1
var wolf_fx_owner := -1
var resolving_damage_scale := 1.0
var resolving_campaign_threat := false
var wound_damage := false
const Rules = preload("res://scripts/reaction_rules.gd")
const Motion = preload("res://scripts/reaction_motion.gd")
const ResponseEffects3D = preload("res://scripts/reaction_effects_3d.gd")
const ResponseEffects2D = preload("res://scripts/reaction_effects_2d.gd")
const BossPresentation = preload("res://scripts/boss_presentation.gd")
const WolfMotion = preload("res://scripts/wolf_motion.gd")
const WolfEffects3D = preload("res://scripts/wolf_effects_3d.gd")
const BossEffects = preload("res://scripts/boss_effects.gd")
var presentation := BossPresentation.new()
var wolf_fx := WolfEffects3D.new()
var boss_effects := BossEffects.new()
var boss_vfx_hint: Dictionary = {}
var boss_vfx_warning: Dictionary = {}
var buffered_skills: Dictionary = {}
var drawing_world := false
var logical_camera := 0.0
var stepping_combat := false
var response_fx: Node
var response_particles := ResponseEffects2D.new()
var guard_left := 0.0
var guard_age := 0.0
var evade_left := 0.0
var evade_age := 0.0
var threat_gap := 0.0
var threat_serial := 0
var response_stats := {"guard":0,"disrupt":0,"evade":0,"heal":0,"perfect":0,"missed":0}
var threat_history: Array[String] = []
var response_feedback := ""
var response_detail := ""
var response_feedback_left := 0.0
var response_feedback_serial := 0
var reaction_animations: Dictionary = {}

func reset_game() -> void:
	super.reset_game()
	if not campaign_mode:
		max_waves = 3
		road.configure(0,3)
		road.length = 1400.0
		road.markers.assign([280.0,650.0,1020.0])
		heroes.clear()
		hero_max_hp.clear(); hero_max_mp.clear(); hero_damage.clear(); hero_levels.clear()
		for i in range(4):
			hero_max_hp.append(HERO_MAX_HP[i]); hero_max_mp.append(HERO_MAX_MP[i])
			hero_damage.append(HERO_DAMAGE[i]); hero_levels.append(HERO_LEVELS[i])
			var h: Dictionary = Fighter.make(i,HERO_NAMES[i].to_lower(),true,FORMATION[i],HERO_MAX_HP[i],HERO_DAMAGE[i],REACH[i],MOVE[i],HERO_RATE[i],ACTOR_HEIGHT[i])
			h.merge({"hero_index":i,"mp":HERO_MAX_MP[i],"charges":2,"recharge":0.0,"response_lock":0.0,"pose_time":0.0,"pose":"","recent_loss":0,"recent_time":0.0,"wound":0.0,"wound_tick":1.0},true)
			heroes.append(h)
	for h in heroes:
		h.merge({"charges":2,"recharge":0.0,"response_lock":0.0,"pose_time":0.0,"pose":"","recent_loss":0,"recent_time":0.0,"wound":0.0,"wound_tick":1.0},true)
	guard_provider=-1; evade_provider=-1; wolf_fx_owner=-1
	resolving_damage_scale=1.0
	resolving_campaign_threat=false; wound_damage=false
	guard_left=0; evade_left=0; threat_gap=0; threat_serial=0
	threat_history.clear()
	reaction_animations.clear()
	presentation.clear()
	boss_effects.clear()
	boss_vfx_hint.clear(); boss_vfx_warning.clear()
	presentation.reduced_motion=Progress.reduce_motion
	buffered_skills.clear()
	stepping_combat=false
	response_particles.clear()
	wolf_fx.clear()
	if not is_instance_valid(response_fx):
		response_fx=ResponseEffects3D.new()
		response_fx.name="ResponseEffects3D"
		add_child(response_fx)
	else: response_fx.clear()
	wolf_fx.setup(response_fx)
	response_feedback=""; response_detail=""; response_feedback_left=0; response_feedback_serial=0
	for k in response_stats: response_stats[k]=0
	auto_mode=Progress.auto_enabled if campaign_mode else false
	speed=Progress.default_speed if campaign_mode else 1
	notice_time=0

func _process(delta: float) -> void:
	if paused: return
	presentation.reduced_motion=Progress.reduce_motion
	var held := presentation.blocks_simulation()
	presentation.tick(minf(delta,0.25),Progress.reduce_motion)
	if held:
		# Hold whole frames: no catch-up burst or changes to the combat timestep.
		_sync_boss_effects()
		queue_redraw()
		return
	if not buffered_skills.is_empty():
		var pending := buffered_skills.duplicate()
		buffered_skills.clear()
		for hero in pending: use_skill(hero,pending[hero],false)
	stepping_combat=true
	var before_clock := clock
	super._process(delta)
	stepping_combat=false
	boss_effects.tick(clock-before_clock)
	_sync_boss_effects()
	if state in ["won","lost"]:
		buffered_skills.clear()
		presentation.hitstop_left=0.0
		wolf_fx.cancel()
		wolf_fx.awakening.clear()

func _notice(_value: String, _duration: float = 1.0, _priority: bool = false) -> void:
	# Keep unrelated skill/road announcements out of the reaction prompt area.
	notice_time=0

func _response_success(action: String, perfect: bool, detail: String) -> void:
	response_feedback=("PERFECT " if perfect else "")+action.to_upper()+" SUCCESS"
	response_detail=detail
	response_feedback_left=1.3
	response_feedback_serial+=1
	if perfect:
		presentation.reduced_motion=Progress.reduce_motion
		presentation.perfect()
	queue_redraw()

func _response_role(hero: int) -> int:
	return Rules.RESPONSES[heroes[hero].hero_index]

func _response_slot(hero: int) -> int:
	return Rules.RESPONSE_SLOT[heroes[hero].hero_index]

func _response_name(hero: int) -> String:
	var identity: int = heroes[hero].hero_index
	return SKILL_NAMES[identity * 2 + _response_slot(hero)] if identity >= 8 else Rules.NAMES[_response_role(hero)]

func _response_hero(role: int) -> int:
	var fallback := -1
	for i in range(heroes.size()):
		if _response_role(i)!=role or heroes[i].hp<=0: continue
		if can_cast(i,_response_slot(i)): return i
		if fallback<0: fallback=i
	return fallback

func _reply_hero(e: Dictionary) -> int:
	var active_move: Dictionary=Rules.MOVES[e.move_key]
	if evade_left>0 and active_move.dodgeable and evade_provider>=0: return evade_provider
	if guard_left>0 and active_move.blockable and guard_provider>=0: return guard_provider
	var role: int={"slam":0,"howl":1,"pounce":3,"rend":0}[e.move_key]
	var hero := _response_hero(role)
	if hero>=0 and can_cast(hero,_response_slot(hero)): return hero
	var move: Dictionary=Rules.MOVES[e.move_key]
	for alternative in [3,0]:
		if (alternative==3 and not move.dodgeable) or (alternative==0 and not move.blockable): continue
		var candidate := _response_hero(alternative)
		if candidate>=0 and can_cast(candidate,_response_slot(candidate)): return candidate
	return hero

func _display_slot(hero: int, skill_slot: int) -> int:
	return 1 if skill_slot==_response_slot(hero) else 0

func _logical_slot(hero: int, display_slot: int) -> int:
	return _response_slot(hero) if display_slot==1 else 1-_response_slot(hero)

func _skill_rect(hero: int, slot: int) -> Rect2:
	return super._skill_rect(hero,_display_slot(hero,slot))

func _reaction_animation(u: Dictionary) -> Dictionary:
	return reaction_animations.get(u.id,{})

func _start_reaction_animation(u: Dictionary, kind: String, duration: float) -> void:
	# This is a temporary combat recoil, not the HP-zero down/dead state.
	if kind in ["disrupt", "failed"]:
		# Begin at the currently displayed foot, including any previous recoil.
		u.pos+=_reaction_foot(u)-_screen(u.pos)
	reaction_animations[u.id]={"kind":kind,"elapsed":0.0,"duration":duration}
	if kind=="evade" and u.hp>0:
		response_particles.sidestep(u.id,_reaction_foot(u)+Vector2(camera_x,0),u.height)
		_sample_sidestep(u)
	# A successful party sidestep must not cancel an ally's paid cast or stun them.
	if u.hp>0 and kind!="evade":
		u.skill=-1; u.released=true
		u.stun=maxf(u.stun,duration)
		if u.hero:
			u.pose_time=0.0; u.pose=""
		Fighter.state(u,"stun")

func _tick_reaction_animations(dt: float) -> void:
	for id in reaction_animations.keys():
		var u: Dictionary=_find_unit(id)
		if u.is_empty():
			reaction_animations.erase(id)
			continue
		var animation: Dictionary=reaction_animations[id]
		animation.elapsed=minf(animation.duration,animation.elapsed+dt)
		if animation.kind in ["disrupt", "failed"]:
			# Apply only the new part of the retreat to the real combat position.
			# Recovery never reverses this displacement or restores the old anchor.
			var retreat: float=_reaction_step(u)*_smooth_reaction(animation.elapsed/0.16)
			var previous_retreat: float=float(animation.get("retreat_applied",0.0))
			var retreat_position: Vector2=u.pos
			retreat_position.x+=retreat-previous_retreat
			u.pos=retreat_position
			animation.retreat_applied=retreat
			# Keep the visible landing point and actual position together at edges.
			if retreat!=previous_retreat:
				u.pos+=_reaction_foot(u)-_screen(u.pos)
			if animation.elapsed>=0.16 and not animation.get("landed_fx",false):
				_emit_landing(u)
				animation.landed_fx=true
		if animation.kind=="evade":
			if u.hp>0: _sample_sidestep(u)
			else: response_particles.cancel_sidestep(u.id)
		# Dead actors retain their actual landing position until revival/removal.
		if animation.elapsed>=animation.duration and u.hp>0:
			if animation.kind in ["disrupt", "failed", "revive"]:
				u.pos+=_reaction_foot(u)-_screen(u.pos)
			reaction_animations.erase(id)
	# Ordinary HP-zero falls also land once. Response falls already emitted above.
	for u in heroes+enemies:
		if u.hp<=0 and u.dead_time>=0.20 and not u.get("death_landing_fx",false):
			if _reaction_animation(u).get("kind","") not in ["failed","disrupt"]:
				_emit_landing(u)

func _emit_landing(u: Dictionary) -> void:
	response_particles.landing(_reaction_foot(u)+Vector2(camera_x,0),u.height,_sprite_rect(u).size.x)
	if u.hp<=0: u.death_landing_fx=true

func _sample_sidestep(u: Dictionary) -> void:
	response_particles.reduced_motion=Progress.reduce_motion
	var data := Fighter.sprite(u.get("skin",u.kind),_reaction_frame(u))
	var motion := Motion.sample(u,_reaction_animation(u),Progress.reduce_motion)
	response_particles.sample_actor(u.id,_reaction_foot(u)+Vector2(camera_x,0),data,u.height,motion)

func _smooth_reaction(value: float) -> float:
	var t: float=clampf(value,0,1)
	return t*t*(3.0-2.0*t)

func _reaction_step(u: Dictionary) -> float:
	return clampf(u.height*0.29,34.0,48.0)*Rules.RETREAT_DISTANCE_SCALE*(-1.0 if u.hero else 1.0)

func _reaction_offset(u: Dictionary) -> Vector2:
	var animation: Dictionary=_reaction_animation(u)
	if animation.is_empty(): return Vector2.ZERO
	var elapsed: float=animation.elapsed
	var duration: float=animation.duration
	var step: float=_reaction_step(u)
	match animation.kind:
		"disrupt", "failed", "revive":
			# Landing/standing positions are already in u.pos; never return them.
			return Vector2.ZERO
		"evade":
			var amount: float=_smooth_reaction(elapsed/0.14)
			if elapsed>0.30:
				amount=1.0-_smooth_reaction((elapsed-0.30)/maxf(0.01,duration-0.30))
			return Vector2(step*amount,0)
		"guard", "evade_recoil":
			return Vector2(6.0*sin(clampf(elapsed/0.14,0,1)*PI),0)
	return Vector2.ZERO

func _reaction_foot(u: Dictionary) -> Vector2:
	var anchor: Vector2=_screen(u.pos)
	var foot: Vector2=anchor+_reaction_offset(u)
	if not u.hero and u.state=="special" and not u.released:
		var wind: float=minf(1,u.anim/maxf(0.01,u.windup-u.hold))
		foot.x+=wind*(24 if u.move_key=="pounce" else 10)
		if u.move_key=="howl": foot.y-=wind*18
	# Fallen poses are wider than standing sprites (especially Cleric's legacy pose).
	# Keep an on-screen reacting actor visible. Knockdown ticks commit this
	# bounded foot to the combat position so standing up cannot reveal an old anchor.
	if (u.hp<=0 or not _reaction_animation(u).is_empty()) and anchor.x>=0 and anchor.x<=864:
		var actor: Dictionary=Fighter.atlas[u.get("skin",u.kind)]
		var reference: Dictionary=actor.get("visibility_reference",{})
		var left: float
		var right: float
		if reference.is_empty():
			var data: Dictionary=Fighter.sprite(u.get("skin",u.kind),_reaction_frame(u))
			var scale_factor: float=u.height/data.base_height
			left=data.pivot.x*scale_factor
			right=(data.region.size.x-data.pivot.x)*scale_factor
		else:
			# This clamp can change u.pos. Keep its original pose cadence and extents
			# independent of repaired crops and newly authored display frames.
			var extents: Array=reference.extents[_reaction_frame(u,reference.poses)]
			var scale_factor: float=u.height/float(reference.base_height)
			# Match the original Vector2/Rect2 single-precision component rounding
			# before scalar arithmetic, including fractional authored foot pivots.
			var original_pivot: float=Vector2(float(extents[0]),0).x
			var original_width: float=Vector2(float(extents[0])+float(extents[1]),0).x
			left=original_pivot*scale_factor
			right=(original_width-original_pivot)*scale_factor
		foot.x=clampf(foot.x,8.0+left,856.0-right)
	return foot

func _separate(units: Array[Dictionary], dt: float) -> void:
	# Nearby allies cannot slide a fallen or rising actor away from its landing.
	var movable: Array[Dictionary]=[]
	for u in units:
		if _reaction_animation(u).get("kind","") in ["disrupt", "failed", "revive"]:
			continue
		movable.append(u)
	super._separate(movable,dt)

func _combat_hint() -> Dictionary:
	if state != "battle" or presentation.cutscene_locked(): return {}
	var enemy := _active_threat()
	var hint: Dictionary
	var role := 2
	var hero: int
	if enemy.is_empty():
		var target := _healing_target()
		if target.is_empty() or (target.hp > 0 and target.recent_time <= 0): return {}
		hero = _response_hero(role) if campaign_mode else role
		var title := "ALLY DOWN • REVIVE" if target.hp <= 0 else "INJURED • RECOVERY WINDOW"
		hint = {"title": title, "caption": title, "remaining": target.recent_time, "duration": 3.2,
			"now": true, "recovery": true, "timed": target.hp > 0}
	else:
		role = {"slam": 0, "howl": 1, "pounce": 3, "rend": 0}[enemy.move_key]
		hero = _reply_hero(enemy) if campaign_mode else role
		if hero >= 0: role = _response_role(hero)
		var move_name: String = {"slam": "SLAM", "howl": "CAST" if enemy.kind == "necromancer" else "HOWL",
			"pounce": "POUNCE", "rend": "REND"}[enemy.move_key]
		if campaign_mode and enemy.boss and stage_id > 0:
			var data: Dictionary = RoadStage.BOSSES[stage_id]
			move_name = data.get("enraged_move", data.move) if enemy.enraged else data.move
		var enemy_name: String = RoadStage.BOSSES[stage_id].name if enemy.boss else str(enemy.kind).capitalize()
		var remaining: float = maxf(0.0, enemy.windup - enemy.anim)
		var window: float = {0: 0.75, 1: 0.9, 3: 0.55}[role]
		var attack := move_name if enemy.boss else "%s • %s" % [enemy_name, move_name]
		hint = {"title": "%s • %s IN %.1fs" % [enemy_name, move_name, remaining],
			"caption": "%s • %.1fs" % [attack, remaining], "remaining": remaining, "duration": enemy.windup,
			"now": remaining <= window, "recovery": false, "timed": true}

	hint.hero = hero
	hint.role = role
	hint.available = false
	hint.highlight = false
	if hero < 0:
		if practice_run:
			hint.detail = "Winter skills use MP and cooldowns"
			hint.phase = "INCOMING"
			hint.actor_action = hint.caption
			if hint.recovery:
				hint.phase = "INJURED" if hint.timed else "ALLY DOWN"
				hint.actor_action = "Bard • Healing Hymn" if heroes[2].hp > 0 else "Bard is down"
			hint.caption = hint.detail
			hint.instruction = hint.phase + " • " + hint.actor_action
		else:
			hint.phase = "UNAVAILABLE"
			hint.actor_action = Rules.NAMES[role]
			hint.instruction = hint.actor_action + " unavailable"
			hint.detail = "No living hero with this response"
		return hint

	var h: Dictionary = heroes[hero]
	var action := _response_name(hero)
	hint.actor_action = HERO_NAMES[h.hero_index] + " • " + action
	var casting: bool = role in [1,2] and h.state == "cast" and not h.released and h.skill == h.hero_index * 2 + _response_slot(hero)
	var active: bool = casting or (role == 0 and guard_left > 0) or (role == 3 and evade_left > 0)
	var late: bool = role == 1 and hint.remaining <= 0.16
	hint.available = can_cast(hero, _response_slot(hero))
	hint.highlight = hint.available and not active and not late
	if active:
		hint.phase = "ACTIVE"
		hint.instruction = hint.actor_action + " ACTIVE"
		hint.detail = "Wait for the response to resolve"
	elif h.hp <= 0:
		hint.phase = "DOWN"
		hint.instruction = HERO_NAMES[h.hero_index] + " • DOWN"
		hint.detail = action + " unavailable"
	elif h.charges <= 0:
		hint.phase = "RECHARGING"
		hint.instruction = action + " • RECHARGING"
		hint.detail = "Ready in %.1fs" % h.recharge
	elif late:
		hint.phase = "TOO LATE"
		hint.instruction = "Impact imminent"
		hint.detail = "Disrupt needs time to reach the enemy"
	elif not hint.available:
		hint.phase = "NOT READY"
		hint.instruction = action + " • NOT READY"
		hint.detail = "Wait for the hero to be ready"
	else:
		hint.phase = "NOW" if hint.now else "PREPARE"
		hint.instruction = hint.actor_action + (" NOW" if hint.now else " — PREPARE")
		hint.detail = "Key %d • press the right response skill" % (hero * 2 + 2) if hint.now else "Wait for NOW, then press the highlighted skill"
	return hint

func _skill_value(_skill: int, amount: int) -> int:
	return super._skill_value(_skill,amount) if campaign_mode else amount

func _spawn_encounter() -> void:
	if campaign_mode:
		super._spawn_encounter()
		for e in enemies:
			e.merge({"special_cd":2.0+float(e.id%3)*0.6,"move_key":Rules.ENEMY_MOVES.get(e.kind,"slam"),"cycle":0,"vulnerable":0.0,"threat_id":-1},true)
		threat_gap=0.7
		return
	enemies.clear(); wave=road.next_encounter; stats.encounters+=1
	var kind: String = ["skeleton","necromancer","wolf"][wave-1]
	var reach: float = 300.0 if kind=="necromancer" else 100.0
	var e: Dictionary = Fighter.make(next_enemy_id,kind,false,Vector2(camera_x+910,730),[470,440,490][wave-1],13,reach,80,2.5,[145.0,178.0,143.0][wave-1])
	e.merge({"special_cd":0.8,"move_key":["slam","howl","pounce"][wave-1],"cycle":0,"vulnerable":0.0,"threat_id":-1},true)
	enemies.append(e); next_enemy_id+=1; wave_max_hp=e.max_hp
	threat_gap=0.7

func _spawn_boss() -> void:
	super._spawn_boss()
	if not campaign_mode: boss.merge({"hp":4200,"max_hp":4200,"damage":18,"special_cd":1.1,"cycle":0,"move_key":"slam","vulnerable":0.0,"threat_id":-1,"rate":2.8},true)
	if campaign_mode: boss.merge({"cycle":0,"move_key":Rules.BOSS_MOVES[stage_id],"vulnerable":0.0,"threat_id":-1},true)
	wave_max_hp=boss.max_hp
	threat_gap=1.2
	presentation.begin("intro",boss.id)

func _target(u: Dictionary, range_limit: float = INF) -> Dictionary:
	var choices: Array[Dictionary] = enemies if u.hero else heroes
	var current := _find_unit(u.target)
	if not current.is_empty() and current.hp>0 and current.hero!=u.hero and u.pos.distance_to(current.pos)<=minf(range_limit,u.reach):
		return current
	var nearest: Dictionary = {}
	var best := range_limit
	for t in choices:
		if t.hp<=0: continue
		var distance: float = u.pos.distance_to(t.pos)
		if distance<=best: nearest=t; best=distance
	return nearest

func _active_threat() -> Dictionary:
	for e in enemies:
		if e.hp>0 and e.state=="special" and not e.released: return e
	return {}

func _interrupt_target(h: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var time := INF
	for e in enemies:
		if e.hp<=0 or e.state!="special" or e.released or not Rules.MOVES[e.move_key].interruptible: continue
		if h.pos.distance_to(e.pos)>600: continue
		var left: float = e.windup-e.anim
		if left<time: best=e; time=left
	return best

func _healing_target() -> Dictionary:
	for h in heroes:
		if h.hp<=0: return h
	var best: Dictionary = {}
	for h in heroes:
		if h.hp<h.max_hp and (best.is_empty() or float(h.hp)/h.max_hp<float(best.hp)/best.max_hp): best=h
	return best

func can_cast(hero: int, slot: int) -> bool:
	if hero<0 or hero>3 or slot<0 or slot>1: return false
	if presentation.cutscene_locked() and not stepping_combat: return false
	if _response_role(hero)<0 or slot!=_response_slot(hero): return super.can_cast(hero,slot)
	var h: Dictionary = heroes[hero]
	if state!="battle" or paused or h.hp<=0 or h.stun>0 or h.charges<1 or h.response_lock>0: return false
	if h.state=="revive": return false
	if _response_role(hero)==1: return not _interrupt_target(h).is_empty()
	if _response_role(hero)==2: return not _healing_target().is_empty()
	return true

func use_skill(hero: int, slot: int, feedback: bool = true) -> bool:
	if hero<0 or hero>3 or slot<0 or slot>1: return false
	if paused or (presentation.cutscene_locked() and not stepping_combat): return false
	if presentation.stopped() and not stepping_combat:
		# One pending press per hero, revalidated after the 70 ms freeze.
		if feedback and state=="battle":
			buffered_skills[hero]=slot
			return true
		return false
	if _response_role(hero)<0 or slot!=_response_slot(hero): return super.use_skill(hero,slot,feedback)
	if not can_cast(hero,slot): return false
	var h: Dictionary = heroes[hero]
	h.charges-=1; h.response_lock=0.7
	if h.recharge<=0: h.recharge=Rules.CHARGE_TIME[_response_role(hero)]
	h.skill=-1; h.released=true; Fighter.state(h,"idle")
	match _response_role(hero):
		0:
			guard_left=0.85; guard_age=0; guard_provider=hero
			h.pose="guard"; h.pose_time=0.85
			if h.hero_index == 13:
				_fx("chi_guard",h.pos,h.pos+Vector2(30,-65),HERO_COLORS[13],0.85)
		1:
			var target := _interrupt_target(h)
			Fighter.attack(h,target.id,h.hero_index*2+slot)
			h.windup=0.16; h.duration=0.5
			h.pose="disrupt"; h.pose_time=0.5
		2:
			var target := _healing_target()
			Fighter.attack(h,target.id,h.hero_index*2+slot)
			h.windup=0.18; h.duration=0.55
			h.pose="heal"; h.pose_time=0.55
		3:
			evade_left=0.65; evade_age=0; evade_provider=hero
			h.pose="evade"; h.pose_time=0.65
			if h.hero_index == 12:
				_fx("aegis_wing",h.pos,h.pos+Vector2(0,-70),HERO_COLORS[12],0.65)
			if h.hero_index == 11:
				_fx("fang", h.pos, h.pos + Vector2(115,-20), Color("#6cddff"), 0.65)
	queue_redraw()
	return true

func _sniper_muzzle(h: Dictionary) -> Vector2:
	var sprite := Fighter.sprite("sniper", Fighter.atlas.sniper.poses.attack_impact)
	# Suppress Fire starts at the right edge, 40% down the revised impact pose.
	var tip: Vector2 = (sprite.region.size * Vector2(0.99, 0.40) - sprite.pivot) * h.height / sprite.base_height
	var motion := _actor_motion(h)
	var world_foot := _reaction_foot(h) + Vector2(camera_x, 0)
	return Transform2D(motion.angle, motion.scale, 0.0, world_foot) * tip

func _release_skill(h: Dictionary, id: int) -> void:
	if Rules.RESPONSES[h.hero_index] < 0:
		# Healing Hymn rises from the same actual fallen feet as the shared Recover path.
		var fallen := {}
		if id == 36:
			for ally in heroes:
				if ally.hp<=0: fallen[ally.id]=_reaction_foot(ally)+Vector2(camera_x,0)
		super._release_skill(h,id)
		for ally in heroes:
			if fallen.has(ally.id) and ally.hp>0:
				ally.pos=fallen[ally.id]
				ally.death_landing_fx=false
				reaction_animations[ally.id]={"kind":"revive","elapsed":0.0,"duration":0.65}
		return
	var role: int=Rules.RESPONSES[h.hero_index]
	var response: bool=id==h.hero_index*2+Rules.RESPONSE_SLOT[h.hero_index]
	if response and role==1:
		var target := _find_unit(h.target)
		if target.is_empty() or target.hp<=0: return
		var cast_point: Vector2=_reaction_foot(target)+Vector2(camera_x-25,-target.height*0.67)
		if h.hero_index == 15:
			_fx("suppress_fire", _sniper_muzzle(h), cast_point, HERO_COLORS[15], 0.20)
		else:
			var staff_tip: Vector2=_reaction_foot(h)+Vector2(camera_x+h.height*0.78,-h.height*0.60)
			_fx("thunder",staff_tip,cast_point,Color("#88dfff"),0.18)
		if target.state=="special" and not target.released and Rules.MOVES[target.move_key].interruptible:
			var perfect: bool = target.windup-target.anim<=0.6
			response_stats.disrupt+=1
			_break_threat(target,perfect)
			if h.hero_index == 15:
				_fx("cast_break", cast_point, cast_point, Color("#cc84ff"), 0.34)
			else:
				response_fx.spawn("disrupt",cast_point,-1,perfect)
			_sync_response_fx(0.0)
			_response_success("Disrupt",perfect,"Attack cancelled • enemy exposed" if perfect else "Attack cancelled")
		_hurt(target,_skill_value(id,45),Color("#88dfff"))
		if h.hero_index in [9,21]:
			# Blizzard and Undertow briefly root nearby enemies on release.
			for e in enemies:
				if e.hp > 0 and e.pos.distance_to(target.pos) < 165:
					e.root = maxf(e.root, 0.5 if e.boss else 1.4)
					_fx("ice_burst", e.pos, e.pos + Vector2(0,-65), Color("#8ae5ff"), 0.7)
		return
	if response and role==2:
		var target := _find_unit(h.target)
		if target.is_empty() or target.hp>=target.max_hp: target=_healing_target()
		if target.is_empty(): return
		var down: bool = target.hp<=0
		var fallen_offset: Vector2=_reaction_foot(target)-_screen(target.pos) if down else Vector2.ZERO
		var bonus := roundi(float(target.recent_loss)*0.65) if target.recent_time>0 else 0
		var cleared_wound: bool = bonus>0 and target.wound>0
		var amount: int = mini(target.max_hp-target.hp,_skill_value(id,220 if h.hero_index == 22 else 135)+bonus)
		target.hp+=amount
		if bonus>0:
			response_stats.heal+=1
			target.wound=0
		target.recent_loss=0; target.recent_time=0
		if down:
			target.dead_time=0; target.stun=0; target.skill=-1
			target.death_landing_fx=false
			# Adopt the visible body's position and stand up there without returning.
			target.pos+=fallen_offset
			reaction_animations[target.id]={"kind":"revive","elapsed":0.0,"duration":0.65}
			Fighter.state(target,"revive")
		_float(target.pos+Vector2(0,-100),"+%d"%amount,Color("#9aff80"))
		if amount>0:
			response_fx.spawn("revive" if down else "recover",_reaction_foot(target)+Vector2(camera_x,0),target.id,false,target.height)
			_sync_response_fx(0.0)
			_response_success("Revive" if down else "Recover",false,"+%d HP%s" % [amount," • wound cleared" if cleared_wound else ""])
		if h.hero_index == 14:
			target.elixir_ticks = 4
			target.elixir_tick = 1.0
			target.elixir_amount = _skill_value(id,22)
			_fx("elixir",target.pos,target.pos+Vector2(0,-65),HERO_COLORS[14],0.9)
		if h.hero_index in [10,22]:
			target.shield = mini(_skill_value(id, 160), target.shield + _skill_value(id, 55))
			_fx("holy_light", target.pos, target.pos + Vector2(0,-70), Color("#ffdf80"), 0.9)
		return
	super._release_skill(h,id)

func _break_threat(e: Dictionary, perfect: bool, reaction: String = "disrupt") -> void:
	if WolfMotion.matches(e) and reaction=="disrupt" and (not campaign_mode or e.id==wolf_fx_owner):
		wolf_fx.cancel(); wolf_fx_owner=-1
	# Capture the displayed windup foot before released=true removes anticipation.
	var visible_foot: Vector2=_reaction_foot(e)+Vector2(camera_x,0)
	e.released=true; e.skill=-1; e.timer=1.0
	if reaction=="disrupt": e.pos=visible_foot
	e.stun=Rules.PERFECT_STUN if perfect else Rules.RESPONSE_STUN
	e.vulnerable=2.4 if perfect else 0.0
	_start_reaction_animation(e,reaction,e.stun)
	threat_gap=1.6
	if perfect: response_stats.perfect+=1
	# Success effects are supplied by Guard/Disrupt or the attack's vacated miss point.

func _begin_threat(e: Dictionary, key: String) -> void:
	var move: Dictionary=Rules.MOVES[key]
	var target := _target(e)
	if target.is_empty(): return
	threat_serial+=1
	e.move_key=key; e.threat_id=threat_serial
	if WolfMotion.matches(e): wolf_fx_owner=e.id
	Fighter.attack(e,target.id,-1,true)
	e.windup=move.windup*(0.87 if e.enraged else 1.0)
	e.duration=e.windup+move.recovery*(0.75 if e.enraged else 1.0)
	e.special_cd=9.5 if campaign_mode and e.boss and stage_id>0 else (4.2 if e.enraged else 5.8)
	e.hold=move.hold
	threat_history.append(key)
	if e.boss: stats.boss_specials+=1

func _resolve_threat(e: Dictionary) -> void:
	var move: Dictionary=Rules.MOVES[e.move_key]
	var guarded: bool = guard_left>0 and move.blockable
	var dodged: bool = evade_left>0 and move.dodgeable
	if WolfMotion.matches(e):
		wolf_fx.release(e.move_key,_wolf_visual_foot(e),e.height,guarded or dodged)
	var perfect := false
	var scale_damage := 1.0
	if dodged:
		response_stats.evade+=1; perfect=evade_age<=0.38
		evade_left=0; scale_damage=0
	elif guarded:
		response_stats.guard+=1; perfect=guard_age<=0.34
		guard_left=0; scale_damage=0 if perfect else 0.25
	else:
		response_stats.missed+=1
		if guard_left>0: scale_damage=0.75 # Wrong response still has modest general protection.
	var targets: Array[Dictionary] = []
	if e.move_key in ["howl","pounce"]:
		for h in heroes:
			if h.hp>0: targets.append(h)
	else:
		var t := _find_unit(e.target)
		if t.is_empty() or t.hp<=0: t=_target(e)
		if not t.is_empty(): targets.append(t)
	if campaign_mode and e.boss and stage_id>0:
		_resolve_campaign_boss(e,scale_damage,guarded or dodged)
	for target in targets:
		var base_damage: float=move.damage
		if campaign_mode: base_damage=float(e.damage)*float(move.damage)/82.0*1.8
		var damage := roundi(base_damage*scale_damage*(1.12 if e.enraged else 1.0))
		var before: int=target.hp
		if damage>0 and not (campaign_mode and e.boss and stage_id>0): _hurt(target,damage,Color("#f5a789"))
		var actual: int=before-target.hp
		if actual>0:
			target.recent_loss=actual; target.recent_time=3.2
			if e.move_key=="rend": target.wound=5.0; target.wound_tick=1.0
			if not dodged and not guarded:
				_start_reaction_animation(target,"failed",Rules.HERO_KNOCKDOWN_TIME)
		if not guarded and not dodged:
			_fx("cleave" if e.move_key in ["slam","rend"] else "impact",e.pos+Vector2(-30,-70),target.pos+Vector2(0,-65),Color("#f9c086"),0.45)
	if dodged:
		# One attack-empty cue, rather than a hit flash on every unharmed ally.
		var missed_target := _find_unit(e.target)
		if missed_target.is_empty() and not targets.is_empty(): missed_target=targets[0]
		if not missed_target.is_empty():
			var miss_point: Vector2=_reaction_foot(missed_target)+Vector2(camera_x,-missed_target.height*0.46)
			response_particles.miss(miss_point,-1.0 if e.pos.x>missed_target.pos.x else 1.0)
		_break_threat(e,perfect,"evade_recoil")
		for h in heroes:
			if h.hp>0: _start_reaction_animation(h,"evade",Rules.HERO_EVADE_TIME)
		_response_success("Sidestep",perfect,"Damage avoided • enemy exposed" if perfect else "Damage avoided")
		if evade_provider >= 0 and heroes[evade_provider].hero_index == 11 and heroes[evade_provider].hp > 0 and e.hp > 0:
			_launch(heroes[evade_provider], e, _skill_value(23, 95), "fang", Color("#71ddff"), 23)
	elif guarded:
		_break_threat(e,perfect,"guard")
		if guard_provider>=0: heroes[guard_provider].guard_impact=0.26
		for target in targets:
			response_fx.spawn("guard",_guard_anchor(target),target.id,perfect,target.height,e.boss and boss_effects.enabled)
		if perfect and e.boss and boss_effects.enabled and not targets.is_empty():
			var recipient: Dictionary=targets[0]
			response_particles.perfect_guard(e.id,e.threat_id,_guard_anchor(recipient)+Vector2(17,0),_reaction_foot(recipient)+Vector2(camera_x,0))
		_sync_response_fx(0.0)
		_response_success("Guard",perfect,"Damage stopped • enemy exposed" if perfect else "Damage reduced by 75%")
	threat_gap=1.3
	if e.boss:
		presentation.impulse(3.5 if guarded or dodged else 6.0,0.25)

func _resolve_campaign_boss(e: Dictionary, scale_damage: float, protected: bool = false) -> void:
	# Keep each campaign Boss's original payload, including ranged shots and wards.
	# Protection is captured when a projectile launches, so it survives flight time.
	var status: Array[Vector2]=[]
	for h in heroes: status.append(Vector2(h.root,h.stun))
	resolving_damage_scale=scale_damage
	resolving_campaign_threat=not protected
	super._boss_special(e)
	resolving_damage_scale=1.0
	resolving_campaign_threat=false
	# The legacy payload counts releases; reaction stats already count windups.
	stats.boss_specials-=1
	if protected:
		for i in range(heroes.size()):
			heroes[i].root=status[i].x; heroes[i].stun=status[i].y

func _launch(owner: Dictionary, target: Dictionary, damage: int, kind: String, color: Color, skill: int = -1) -> void:
	if not owner.hero and target.hero:
		damage=roundi(damage*resolving_damage_scale)
	super._launch(owner,target,damage,kind,color,skill)
	if campaign_mode and resolving_campaign_threat: projectiles.back().reaction_threat=true

func _projectile_hit(shot: Dictionary, target: Dictionary) -> void:
	resolving_campaign_threat=shot.get("reaction_threat",false)
	super._projectile_hit(shot,target)
	resolving_campaign_threat=false

func _release_action(u: Dictionary) -> void:
	if not u.hero and u.state=="special":
		if u.hp>0: _resolve_threat(u)
		return
	super._release_action(u)

func _hurt(u: Dictionary, damage: int, color: Color) -> void:
	if u.hero: damage=roundi(damage*resolving_damage_scale)
	var before_hp: int=u.hp
	var alive: bool=u.hp>0
	if not u.hero and u.get("vulnerable",0)>0: damage=roundi(damage*1.3)
	super._hurt(u,damage,color)
	if campaign_mode and u.hero and before_hp>u.hp and not wound_damage:
		u.recent_loss=before_hp-u.hp; u.recent_time=3.2
		if resolving_campaign_threat: _start_reaction_animation(u,"failed",Rules.HERO_KNOCKDOWN_TIME)
	if WolfMotion.matches(u) and alive and u.hp<=0 and (not campaign_mode or u.id==wolf_fx_owner):
		wolf_fx.cancel(); wolf_fx_owner=-1
	if u.boss and alive and u.hp<=0:
		wolf_fx.awakening.clear()
		presentation.begin("defeat",u.id)
		buffered_skills.clear()
		boss_effects.clear(); boss_vfx_warning.clear()
		response_fx.clear_warning()
		response_particles.clear_boss_guard()

func _float(pos: Vector2, value: String, color: Color) -> void:
	if value in ["BLOCK","DODGE"]: return
	super._float(pos,value,color)

func _fx(kind: String, start: Vector2, end: Vector2, color: Color, duration: float=0.6) -> void:
	if kind=="slash": return # The actor-local release trail replaces the old basic slash.
	super._fx(kind,start,end,color,duration)

func _guard_anchor(u: Dictionary) -> Vector2:
	return _reaction_foot(u)+Vector2(camera_x+38,-u.height*0.52)

func _effect_foot(ally: Dictionary) -> Vector2:
	return _reaction_foot(ally)

func _sync_response_fx(dt: float) -> void:
	if not is_instance_valid(response_fx): return
	_sync_wolf_fx(dt)
	var anchors: Dictionary={}
	for h in heroes:
		if h.hp>0: anchors[h.id]={"guard":_guard_anchor(h),"foot":_reaction_foot(h)+Vector2(camera_x,0)}
	response_fx.reduced_motion=Progress.reduce_motion
	response_fx.tick(dt,camera_x,anchors)

func _wolf_visual_foot(u: Dictionary) -> Vector2:
	var motion := _actor_motion(u)
	return _reaction_foot(u)+motion.get("offset",Vector2.ZERO)+Vector2(0,-float(motion.lift))

func _sync_wolf_fx(dt: float) -> void:
	wolf_fx.tick(dt)
	var wolf: Dictionary={}
	if state in ["battle","finishing"]:
		var threat := _active_threat()
		if not threat.is_empty() and WolfMotion.matches(threat): wolf=threat
		if wolf.is_empty() and wolf_fx.release_age>=0:
			var owner := _find_unit(wolf_fx_owner)
			if not owner.is_empty() and owner.hp>0: wolf=owner
		for e in enemies:
			if wolf.is_empty() and WolfMotion.matches(e) and e.hp>0:
				wolf=e
				break
	if not wolf.is_empty(): wolf_fx_owner=wolf.id
	wolf_fx.sync(wolf,Vector2.ZERO if wolf.is_empty() else _wolf_visual_foot(wolf),Progress.reduce_motion)

func _sync_boss_effects() -> void:
	# Called before world drawing, while camera_x is still the logical camera.
	# One hint snapshot drives warning geometry, response button and prompt.
	boss_vfx_hint=_combat_hint()
	boss_vfx_warning={}
	var active: bool=state=="battle" and not boss.is_empty() and boss.hp>0
	if active and boss_effects.enabled and not presentation.cutscene_locked() and boss.state=="special" and not boss.released and boss.move_key in ["slam","rend"]:
		var remaining: float=maxf(0,boss.windup-boss.anim)
		boss_vfx_warning={"boss_id":boss.id,"threat_id":boss.threat_id,"move":boss.move_key,
			"anchor":_reaction_foot(boss)+Vector2(camera_x,0),"remaining":remaining,"duration":boss.windup,
			"progress":clampf(boss.anim/maxf(0.01,boss.windup),0,1),"now":boss_vfx_hint.get("now",false),
			"highlight":boss_vfx_hint.get("highlight",false),"available":boss_vfx_hint.get("available",false)}
		boss_vfx_warning.energy=BossEffects.warning_energy(boss_vfx_warning,Progress.reduce_motion)
	var world_foot := Vector2.ZERO if boss.is_empty() else _reaction_foot(boss)+Vector2(camera_x,0)
	boss_effects.sync(boss,world_foot,boss_vfx_warning,presentation.shot,active,Progress.reduce_motion)
	# Awakening has its own persistent layer: attack cancellation does not extinguish
	# enrage. The cinematic clock drives the burst while combat is safely held.
	_sync_wolf_awakening()
	if not active or not boss_effects.enabled:
		response_particles.clear_boss_guard()
	if is_instance_valid(response_fx): response_fx.sync_warning(boss_vfx_warning,camera_x,Progress.reduce_motion)

func _sync_wolf_awakening() -> void:
	var active: bool=state=="battle" and not boss.is_empty() and boss.hp>0
	var foot := Vector2.ZERO if boss.is_empty() else _reaction_foot(boss)
	wolf_fx.awakening.sync(boss,foot,presentation.shot,clock,active,Progress.reduce_motion)

func _tick_reactions(dt: float) -> void:
	guard_left=maxf(0,guard_left-dt); guard_age+=dt
	evade_left=maxf(0,evade_left-dt); evade_age+=dt
	threat_gap=maxf(0,threat_gap-dt)
	for h in heroes:
		h.guard_impact=maxf(0,float(h.get("guard_impact",0))-dt)
		h.response_lock=maxf(0,h.response_lock-dt)
		h.pose_time=maxf(0,h.pose_time-dt)
		h.recent_time=maxf(0,h.recent_time-dt)
		if h.recent_time<=0: h.recent_loss=0
		if Rules.RESPONSES[h.hero_index]>=0 and h.charges<2:
			h.recharge-=dt
			if h.recharge<=0:
				h.charges+=1
				h.recharge=Rules.CHARGE_TIME[Rules.RESPONSES[h.hero_index]] if h.charges<2 else 0.0
		if h.wound>0 and h.hp>0:
			h.wound=maxf(0,h.wound-dt); h.wound_tick-=dt
			if h.wound_tick<=0:
				h.wound_tick+=1.0
				wound_damage=true
				_hurt(h,7,Color("#d992ab"))
				wound_damage=false
	for e in enemies: e.vulnerable=maxf(0,e.get("vulnerable",0)-dt)

func _try_enemy_special(u: Dictionary, distance: float, dt: float) -> bool:
	u.special_cd-=dt
	if u.boss and u.hp<u.max_hp*0.4 and not u.enraged:
		u.enraged=true; u.rate*=0.82 if campaign_mode else 0.85
		presentation.begin("enrage",u.id)
	if u.special_cd<=0 and distance<(580 if campaign_mode and u.boss else 470) and _active_threat().is_empty() and threat_gap<=0:
		var key: String=u.move_key
		if u.boss:
			if not campaign_mode or stage_id==0:
				key=Rules.CYCLE[u.cycle%Rules.CYCLE.size()]; u.cycle+=1
		_begin_threat(u,key)
		return true
	return false

func _trial_auto_cast() -> void:
	# Only reacts after a visible windup. Every fourth threat is deliberately missed.
	var e := _active_threat()
	if not e.is_empty() and e.threat_id%4!=0 and e.anim>0.45:
		var left: float=e.windup-e.anim
		if e.move_key=="howl" and left<0.65 and left>0.2: use_skill(1,1,false)
		elif e.move_key in ["slam","rend"] and left<0.5: use_skill(0,1,false)
		elif e.move_key=="pounce" and left<0.46: use_skill(3,0,false)
	var h := _healing_target()
	if not h.is_empty() and (h.hp<=0 or float(h.hp)/h.max_hp<0.68): use_skill(2,0,false)
	if road.phase=="travel": return
	for pair in [[0,0],[1,0],[3,1]]:
		if use_skill(pair[0],pair[1],false): return
	if _party_hp()<_party_max()*0.75: use_skill(2,1,false)

func _auto_cast() -> void:
	if not campaign_mode:
		_trial_auto_cast()
		return
	# Only reacts to visible windups; every fourth threat is deliberately missed.
	var e := _active_threat()
	if not e.is_empty() and e.threat_id%4!=0 and e.anim>0.45:
		var hero := _reply_hero(e)
		if hero>=0:
			var role := _response_role(hero)
			var left: float=e.windup-e.anim
			if (role==1 and left<0.65 and left>0.2) or (role==0 and left<0.5) or (role==3 and left<0.46):
				use_skill(hero,_response_slot(hero),false)
	var target := _healing_target()
	var healer := _response_hero(2)
	if healer>=0 and not target.is_empty() and (target.hp<=0 or float(target.hp)/target.max_hp<0.68):
		use_skill(healer,_response_slot(healer),false)
	if _auto_frost_cast(): return
	if road.phase=="travel": return
	for hero in range(heroes.size()):
		if _response_role(hero) < 0: continue
		# Cleric's remaining skill is a shield, useful when the party is injured.
		if heroes[hero].hero_index==2 and _party_hp()>=_party_max()*0.75: continue
		if heroes[hero].hero_index in [10,22] and _party_hp()>=_party_max()*0.82: continue
		if use_skill(hero,1-_response_slot(hero),false): return

func _toggle_pause() -> void:
	if campaign_mode and state=="ready":
		paused=not paused
		queue_redraw()
	else: super._toggle_pause()

func _input(event: InputEvent) -> void:
	# Arena taps are ignored; only the existing controls and skill buttons accept input.
	if event is InputEventKey and event.pressed and not event.echo and event.keycode>=KEY_1 and event.keycode<=KEY_8:
		var key: int=event.keycode-KEY_1
		var hero: int=key/2
		use_skill(hero,_logical_slot(hero,key%2))
		selected_id=-1
		queue_redraw()
		return
	if event is InputEventMouseButton or event is InputEventScreenTouch:
		var p: Vector2=event.position
		if not paused and p.y>=88 and p.y<1064: return
	super._input(event)
	selected_id=-1

func _step(dt: float) -> void:
	clock += dt
	_sync_response_fx(dt)
	response_particles.reduced_motion=Progress.reduce_motion
	response_particles.tick(dt)
	# Presentation time stays readable at x2; the same pause gate freezes it.
	response_feedback_left=maxf(0,response_feedback_left-dt/float(speed))
	notice_time = maxf(0,notice_time - dt)
	notice_priority = maxf(0,notice_priority - dt)
	for collection in [effects,floaties]:
		for i in range(collection.size()-1,-1,-1):
			collection[i]["life"] -= dt
			if collection[i]["life"] <= 0: collection.remove_at(i)
	if state in ["battle","finishing","lost"]:
		_tick_reaction_animations(dt)
	if state == "finishing":
		finishing += dt
		for u in enemies: Fighter.tick(u,dt)
		if finishing >= 1.15:
			state = "won"
			reaction_animations.clear()
			road.boss_defeated = true
			road.phase = "cleared"
			for h in heroes:
				if h["hp"] > 0: Fighter.state(h,"victory")
			_save_progress()
			_finish_run(true)
		return
	if state != "battle":
		return
	battle_time += dt
	_tick_reactions(dt)
	var route_step := 0.0
	if road.phase == "travel":
		var before_distance: float = road.distance
		var event: String = road.step(dt,TRAVEL_SPEED)
		route_step = maxf(0,road.distance-before_distance)
		if event == "encounter": _spawn_encounter()
		elif event == "boss": _spawn_boss()
	_update_camera(dt)
	for h in heroes:
		if h["hp"] > 0:
			h["mp"] = minf(hero_max_mp[h["id"]],h["mp"] + 5.0*dt)
	for h in heroes:
		if h.get("valor_time",0.0)>0: h.valor_time=maxf(0,h.valor_time-dt)
	for u in heroes + enemies:
		if Fighter.tick(u,dt):
			_release_action(u)
		_tick_acid(u,dt)
		_tick_elixir(u,dt)
		if u["hero"] and u["hp"] > 0 and u["regen_time"] > 0:
			u["regen_time"] = maxf(0,u["regen_time"]-dt)
			u["regen_tick"] -= dt
			if u["regen_tick"] <= 0:
				u["regen_tick"] = 1.0
				u["hp"] = mini(u["max_hp"],u["hp"]+u.get("regen_amount",14))
		if u["hp"] <= 0 or Fighter.busy(u) or not _reaction_animation(u).is_empty() or (u["hero"] and u.get("pose_time",0)>0):
			continue
		if u["hero"] and road.phase == "travel":
			_travel_hero(u,route_step,dt)
			continue
		var target := _target(u)
		if target.is_empty():
			Fighter.state(u,"idle")
			continue
		var distance: float = u["pos"].distance_to(target["pos"])
		if not u["hero"] and _try_enemy_special(u,distance,dt): continue
		if distance > _reach(u,target):
			var direction: Vector2 = (u["pos"]-target["pos"]).normalized()
			_move(u,target["pos"] + direction * (_reach(u,target)-6),dt)
		else:
			Fighter.state(u,"idle")
			if u["timer"] <= 0:
				Fighter.attack(u,target["id"])
	_separate(heroes,dt)
	_separate(enemies,dt)
	_tick_projectiles(dt)
	if not boss.is_empty() and boss["hp"] <= 0:
		state = "finishing"
		projectiles.clear()
		return
	if _party_hp() <= 0:
		state = "lost"
		projectiles.clear()
		_save_progress()
		_finish_run(false)
		return
	if road.phase == "encounter" and _enemy_hp() <= 0:
		road.finish_encounter()
		selected_id = -1
		projectiles.clear()
		for i in range(4):
			if heroes[i]["hp"] > 0:
				heroes[i]["hp"] = mini(hero_max_hp[i],heroes[i]["hp"] + roundi(hero_max_hp[i]*0.12))
				heroes[i]["mp"] = minf(hero_max_mp[i],heroes[i]["mp"]+20)
				Fighter.state(heroes[i],"idle")
		_notice("ROAD CLEAR • KEEP MOVING",1.8)
		_save_progress()
	if auto_mode:
		auto_timer -= dt
		if auto_timer <= 0:
			_auto_cast()
			auto_timer = 0.25

func _draw_cards() -> void:
	for i in range(4):
		var x := 7.0 + i * 214.0
		var h: Dictionary = heroes[i]
		_frame(Rect2(x, 1064, 208, 328), GOLD)
		draw_rect(Rect2(x + 8, 1083, 88, 138), Color("#122642"))
		var portrait: Dictionary = Fighter.portrait(h["kind"])
		draw_texture_rect_region(portrait["texture"],Rect2(x + 9,1084,85,136),portrait["region"],Color.WHITE if h["hp"] > 0 else Color(0.4,0.4,0.5))
		_text(HERO_NAMES[h["hero_index"]], Vector2(x + 107, 1101), 14 if h.hero_index in [9,11,14,17,21,22,23] else (18 if h.hero_index >= 8 else 20), GOLD)
		_text("Lv. %d" % hero_levels[i], Vector2(x + 109, 1139), 20, PALE)
		_bar(Rect2(x + 108, 1150, 89, 18), h["hp"], hero_max_hp[i], Color("#51df3d"), true)
		_text("HP", Vector2(x + 108, 1194), 17, Color("#b3e8f9"))
		_text("%d/%d" % [h["hp"], hero_max_hp[i]], Vector2(x + 135, 1194), 13 if hero_max_hp[i] >= 1000 else 16, PALE)
		_text("MP", Vector2(x + 108, 1217), 17, Color("#6addff"))
		_text("%d/%d" % [floori(h["mp"]), hero_max_mp[i]], Vector2(x + 135, 1217), 16, PALE)
		for slot in range(2):
			var id: int = h["hero_index"] * 2 + slot
			if _response_role(i)>=0 and slot==_response_slot(i):
				_draw_response_card(i,slot)
				continue
			var rect := _skill_rect(i, slot)
			_draw_skill_icon(id,rect)
			if h["hp"] <= 0:
				draw_rect(rect, Color(0, 0.02, 0.07, 0.73))
				_center("DOWN", Rect2(rect.position + Vector2(0, 28), Vector2(89, 35)), 22, PALE)
			elif h["cd"][slot] > 0:
				var fraction: float = h["cd"][slot] / COOLDOWN[id]
				draw_rect(Rect2(rect.position, Vector2(rect.size.x, rect.size.y * fraction)), Color(0.005, 0.015, 0.04, 0.76))
				_center(str(ceili(h["cd"][slot])), Rect2(rect.position + Vector2(0, 24), Vector2(89, 43)), 32, PALE)
			elif h["mp"] < COST[id]:
				draw_rect(rect, Color(0.01, 0.02, 0.08, 0.65))
				_center("LOW MP", Rect2(rect.position + Vector2(0, 28), Vector2(89, 35)), 18, Color("#83ddff"))
			draw_rect(Rect2(rect.end - Vector2(40, 21), Vector2(38, 19)), Color(0.01, 0.04, 0.12, 0.9))
			_center(str(int(COST[id])), Rect2(rect.end - Vector2(40, 24), Vector2(37, 22)), 17, Color("#7de9ff"))
			_center(SKILL_LINES[id][0], Rect2(rect.position.x - 2, 1336, 94, 28), 18 if h.hero_index >= 8 else 20, PALE)
			_center(SKILL_LINES[id][1], Rect2(rect.position.x - 2, 1362, 94, 24), 18 if h.hero_index >= 8 else 21, PALE)

func _response_icon(hero: int, role: int) -> Texture2D:
	if hero >= 0 and heroes[hero].hero_index >= 8:
		return Ui.SKILLS[heroes[hero].hero_index * 2 + _response_slot(hero)]
	return Ui.RESPONSES[role]

func _draw_response_glyph(hero: int, role: int, rect: Rect2, guard_cue: bool, tint := Color.WHITE) -> void:
	if role != 0 or not guard_cue:
		draw_texture_rect(_response_icon(hero, role), rect, false, tint)
		return
	# A single shield silhouette identifies Guard in both the warning and the right skill.
	var center := rect.get_center()
	var factor := Vector2.ONE * minf(rect.size.x, rect.size.y) / 100.0
	var shield := PackedVector2Array([Vector2(0,-47),Vector2(19,-35),Vector2(41,-30),
		Vector2(39,4),Vector2(32,21),Vector2(17,37),Vector2(0,49),
		Vector2(-17,37),Vector2(-32,21),Vector2(-39,4),Vector2(-41,-30),Vector2(-19,-35)])
	draw_set_transform(center, 0, factor)
	draw_colored_polygon(shield, Color("#ffe29a"))
	draw_set_transform(center, 0, factor * 0.83)
	draw_colored_polygon(shield, Color("#2b2630"))
	draw_set_transform(center, 0, factor * 0.69)
	draw_colored_polygon(shield, Color("#ffcf56"))
	draw_colored_polygon(PackedVector2Array([Vector2(0,-47),Vector2(19,-35),Vector2(41,-30),
		Vector2(39,4),Vector2(32,21),Vector2(17,37),Vector2(0,49)]), Color("#ae722d"))
	draw_set_transform(Vector2.ZERO)

func _draw_response_card(hero: int, slot: int) -> void:
	var h: Dictionary = heroes[hero]
	var r := _skill_rect(hero, slot)
	var role := _response_role(hero)
	var color: Color = HERO_COLORS[h.hero_index]
	var hint := boss_vfx_hint
	var suggested: bool = not paused and hint.get("hero", -1) == hero
	var selected: bool = suggested and hint.highlight
	var act_now: bool = selected and hint.now
	var trim := Color("#ffc447") if selected else color
	if selected:
		draw_rect(r.grow(2 if act_now else 1), trim, false, 5 if act_now else 2)
	_frame(r, trim, NAVY if selected else Color("#163048"))
	if act_now:
		draw_rect(Rect2(r.position + Vector2(5,3), Vector2(79,26)), trim)
		_hint_text("NOW", Rect2(r.position + Vector2(5,1), Vector2(79,27)), 24, NAVY, true)
		_draw_response_glyph(hero, role, Rect2(r.position + Vector2(22,30), Vector2(45,45)), true)
	elif selected:
		_draw_response_glyph(hero, role, Rect2(r.position + Vector2(13,8), Vector2(63,63)), true)
	else:
		_draw_response_glyph(hero, role, Rect2(r.position + Vector2(18,19), Vector2(53,53)), suggested and hint.phase == "ACTIVE")
		_center("RESPONSE", Rect2(r.position + Vector2(3,1), Vector2(83,18)), 12, trim)
	for i in range(2):
		var center := r.position + Vector2(31 + i * 26, 78)
		draw_circle(center, 6, trim if h.charges > i else Color("#192738"))
		draw_arc(center, 6, 0, TAU, 12, trim, 1.5)
	if h.charges < 2:
		var track := Rect2(r.position + Vector2(10,88), Vector2(69,3))
		draw_rect(track, Color("#425167"))
		var fraction: float = clampf(1.0 - h.recharge / Rules.CHARGE_TIME[role], 0.0, 1.0)
		draw_rect(Rect2(track.position, Vector2(track.size.x * fraction, track.size.y)), color)
	if h.hp <= 0 or h.charges <= 0:
		draw_rect(r, Color(0,0.02,0.07,0.6))
		_center("DOWN" if h.hp <= 0 else str(ceili(h.recharge)), Rect2(r.position + Vector2(0,20), Vector2(89,40)), 25, PALE)
	if h.hero_index >= 8:
		var lines: Array = SKILL_LINES[h.hero_index*2+slot]
		if h.hero_index >= Sunken.HERO_OFFSET:
			_hint_text(lines[0],Rect2(r.position.x-2,1331,94,22),17,PALE)
		else:
			_center(lines[0],Rect2(r.position.x-2,1331,94,22),17,PALE)
		if not lines[1].is_empty(): _center(lines[1],Rect2(r.position.x-2,1350,94,20),17,PALE)
		_center("%d / 2" % h.charges,Rect2(r.position.x,1370 if not lines[1].is_empty() else 1359,89,19),14,color)
	else:
		_center(_response_name(hero),Rect2(r.position.x-3,1336,96,28),21,PALE)
		_center("%d / 2" % h.charges,Rect2(r.position.x,1362,89,24),18,color)

func _hint_text(value: String, rect: Rect2, size: int, color: Color, bold: bool = false) -> void:
	var font := ThemeDB.fallback_font
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if width > rect.size.x - 4.0:
		size = maxi(1, floori(size * (rect.size.x - 4.0) / width))
	var baseline := Vector2(rect.position.x, rect.get_center().y + (font.get_ascent(size) - font.get_descent(size)) * 0.5)
	if bold:
		draw_string_outline(font, baseline, value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, 2, color)
	draw_string(font, baseline, value, HORIZONTAL_ALIGNMENT_CENTER, rect.size.x, size, color)

func _draw_warning_banner(hint: Dictionary) -> void:
	var act_now: bool = hint.phase == "NOW"
	var actionable: bool = hint.highlight
	var trim := Color("#ffc447") if actionable else Color("#a4b9ca")
	var text_color := NAVY if act_now else PALE
	var panel := Rect2(60,282,744,174)
	_frame(panel, trim, Color("#0b1727"))
	if act_now:
		draw_rect(Rect2(219,294,573,150), Color("#ffca51"))
	draw_line(Vector2(218,301), Vector2(218,437), trim, 2)
	var tile := Rect2(85,304,113,113)
	_frame(tile, trim, NAVY)
	var glyph_rect := tile.grow(-10)
	if practice_run and hint.hero < 0:
		var center := glyph_rect.get_center()
		if hint.recovery:
			draw_rect(Rect2(center - Vector2(32,10), Vector2(64,20)), Color("#a4ffba"))
			draw_rect(Rect2(center - Vector2(10,32), Vector2(20,64)), Color("#a4ffba"))
		else:
			draw_colored_polygon(PackedVector2Array([center + Vector2(0,-36),
				center + Vector2(39,31),center + Vector2(-39,31)]), GOLD)
			_hint_text("!", Rect2(center - Vector2(20,23), Vector2(40,52)), 38, NAVY, true)
	else:
		var tint := Color.WHITE if actionable or hint.phase == "ACTIVE" else Color("#a4afb8")
		_draw_response_glyph(hint.hero, hint.role, glyph_rect, actionable or hint.phase == "ACTIVE", tint)
	if actionable:
		_hint_text("KEY %d" % (hint.hero * 2 + 2), Rect2(85,418,113,26), 17, trim, true)
	var show_detail: bool = not actionable and hint.detail != hint.caption
	_hint_text(hint.phase, Rect2(228,295,552,52), 63 if actionable else 36, text_color, true)
	_hint_text(hint.actor_action, Rect2(228,347,552,34), 29, text_color, true)
	var caption_color := text_color if act_now else trim
	_hint_text(hint.caption, Rect2(228,383,552,28), 23, caption_color)
	if show_detail:
		_hint_text(hint.detail, Rect2(228,411,552,22), 18, PALE)
	if hint.timed:
		var fraction: float = clampf(hint.remaining / hint.duration, 0.0, 1.0)
		if not hint.recovery: fraction = 1.0 - fraction
		var track := Rect2(235,435 if show_detail else 422,537,7)
		draw_rect(track.grow(1), NAVY if act_now else trim)
		draw_rect(track, Color("#384451"))
		draw_rect(Rect2(track.position, Vector2(track.size.x * fraction, track.size.y)), Color("#ffdc84"))

func _draw_reaction_prompts() -> void:
	if paused or state not in ["battle","finishing"] or presentation.cutscene_locked(): return
	var hint := boss_vfx_hint
	if not hint.is_empty(): _draw_warning_banner(hint)
	if response_feedback_left <= 0: return
	var y := 461.0 if not hint.is_empty() else 282.0
	var success := Color("#a4ffba")
	var panel := Rect2(102,y,660,72)
	draw_rect(panel, Color("#092c25"))
	draw_rect(panel, success, false, 2)
	var center := Vector2(144,y+36)
	draw_circle(center, 20, success)
	draw_polyline(PackedVector2Array([center + Vector2(-10,0), center + Vector2(-3,7), center + Vector2(10,-8)]), NAVY, 4, true)
	_hint_text(response_feedback, Rect2(174,y+4,568,36), 28, success, true)
	_hint_text(response_detail, Rect2(174,y+40,568,26), 20, PALE)

func _reaction_frame(u: Dictionary, poses_override: Dictionary = {}) -> int:
	var poses: Dictionary=Fighter.atlas[u.get("skin",u.kind)].poses if poses_override.is_empty() else poses_override
	# Death always takes priority over temporary walking or stun animations.
	if u.hp<=0: return poses.falling if u.dead_time<0.20 else poses.down
	var awakening := _awakening_progress(u)
	if awakening>=0.0: return WolfMotion.awakening_frame(poses,awakening,Progress.reduce_motion)
	var animation: Dictionary=_reaction_animation(u)
	if not animation.is_empty():
		var elapsed: float=animation.elapsed
		var duration: float=animation.duration
		match animation.kind:
			"revive":
				return Fighter.frame(u,Progress.reduce_motion,poses)
			"disrupt", "failed":
				if elapsed<0.10: return poses.hurt
				if elapsed<0.18: return poses.falling
				if u.hp<=0 or elapsed<duration-0.22: return poses.down
				if elapsed<duration-0.08: return poses.hurt
				return poses.idle[0]
			"evade":
				return poses.walk[int(elapsed*12.0)%poses.walk.size()]
			"guard", "evade_recoil":
				return poses.hurt
	if u.hp<=0: return poses.down
	if u.hero and u.get("pose_time",0)>0:
		match u.pose:
			"guard": return poses.get("guard", poses.idle[0])
			"evade": return poses.get("evade", poses.walk[2%poses.walk.size()])
			"heal", "disrupt":
				if u.hero_index == 15:
					if not u.released: return poses.attack_windup
					return poses.attack_impact if u.anim<u.windup+0.16 else poses.recovery
				if not u.released: return poses.cast_windup
				return poses.cast_impact if u.anim<u.windup+0.16 else poses.recovery
	if not u.hero and u.state=="special":
		if WolfMotion.matches(u): return WolfMotion.frame(u,poses)
		if not u.boss:
			if u.released: return poses.special_impact if u.anim<u.windup+0.16 else poses.recovery
			if u.move_key=="pounce": return poses.walk[1%poses.walk.size()]
			return poses.cast_windup if u.move_key=="howl" else poses.special_windup
		if u.released: return poses.special_impact if u.anim<u.windup+0.16 else poses.recovery
		if u.move_key=="howl": return poses.cast_windup
		if u.move_key=="pounce": return poses.walk[1%poses.walk.size()]
		return poses.special_windup
	return Fighter.frame(u,Progress.reduce_motion,poses_override)

func _sprite_rect(u: Dictionary) -> Rect2:
	var d: Dictionary=Fighter.sprite(u.get("skin",u.kind),_reaction_frame(u))
	var scale_factor: float=u.height/d.base_height
	var foot: Vector2=_reaction_foot(u)
	var motion := _actor_motion(u)
	foot+=motion.get("offset",Vector2.ZERO)+Vector2(0,-float(motion.lift))
	var transform := Transform2D(float(motion.angle),motion.scale,0.0,foot)
	return transform*Rect2(-d.pivot*scale_factor,d.region.size*scale_factor)

func _draw_actor_sprite(u: Dictionary, data: Dictionary, foot: Vector2, tint: Color) -> void:
	var motion := _actor_motion(u)
	var scale_factor: float=u.height/data.base_height
	foot+=motion.get("offset",Vector2.ZERO)+Vector2(0,-float(motion.lift))
	draw_set_transform(foot,float(motion.angle),motion.scale)
	if WolfMotion.matches(u):
		if u.hp>0 and u.flash<=0:
			var heat := WolfMotion.charge(u)
			tint=tint.lerp(Color(1.22,1.03,0.91,tint.a),heat*0.8)
			if u.boss and wolf_fx.awakening.active:
				tint=tint.lerp(Color(1.24,0.79,0.70,tint.a),0.35 if _awakening_progress(u)>=0.0 else 0.19)
		WolfMotion.draw_body(self,data,u.height,tint,float(motion.get("bend",0.0)))
	else:
		Fighter.draw_sprite(self, data, Rect2(-data.pivot*scale_factor,data.region.size*scale_factor), tint)
	if u.boss and u.hp>0: boss_effects.draw_body(self,data,scale_factor,float(motion.get("bend",0.0)))
	draw_set_transform(Vector2.ZERO)

func _awakening_progress(u: Dictionary) -> float:
	var shot: Dictionary=presentation.shot
	if not wolf_fx.enabled or not u.boss or u.hp<=0 or not WolfMotion.matches(u): return -1.0
	if shot.is_empty() or shot.kind!="enrage" or shot.id!=u.id: return -1.0
	return clampf(float(shot.age)/float(shot.duration),0.0,1.0)

func _actor_motion(u: Dictionary) -> Dictionary:
	if FrostMotion.applies(u):
		var winter := _frost_motion(u)
		winter["lift"]=0.0
		return winter
	var awakening := _awakening_progress(u)
	if awakening>=0.0: return WolfMotion.awakening_sample(awakening,Progress.reduce_motion)
	if WolfMotion.matches(u): return WolfMotion.sample(u,_reaction_animation(u),Progress.reduce_motion)
	if u.boss: return BossPresentation.sample_motion(u,_reaction_animation(u),Progress.reduce_motion)
	return Motion.sample(u,_reaction_animation(u),Progress.reduce_motion)

func _draw_world() -> void:
	# The shared world/actors/FX draw sequence reads this temporary render camera.
	# _draw_top restores it before any HUD, input or subsequent simulation runs.
	logical_camera=camera_x
	drawing_world=true
	camera_x+=presentation.camera_offset()
	super._draw_world()

func _draw_top() -> void:
	if drawing_world:
		camera_x=logical_camera
		drawing_world=false
	super._draw_top()
	if not boss.is_empty() and boss.hp>0:
		boss_effects.draw_hud(self,Rect2(130,190,604,74))
		var threshold := 154.0+556.0*0.4
		draw_line(Vector2(threshold,233),Vector2(threshold,252),Color("#ffd18c"),2.0)
		if boss.enraged:
			draw_rect(Rect2(620,196,99,26),Color("#a22d3b") if boss_effects.enabled else Color("#642634"))
			_center("ENRAGED",Rect2(620,198,99,22),16,Color("#ffe2ba") if boss_effects.enabled else Color("#ffb398"))

func _draw_weapon_trail(u: Dictionary, foot: Vector2) -> void:
	# A short directional accent follows the existing release, never triggers a hit.
	if u.hp<=0 or u.boss or not u.released or u.state!="attack" or not _reaction_animation(u).is_empty(): return
	var elapsed: float=u.anim-u.windup
	if elapsed<0 or elapsed>0.16 or Progress.reduce_motion: return
	var direction := 1.0 if u.hero else -1.0
	var color := Color("#fff1c0") if u.hero else Color("#ebaa83")
	color.a=(1.0-elapsed/0.16)*0.65
	var center := foot+Vector2(direction*25,-u.height*0.56)
	var start := -1.3 if u.hero else PI-1.3
	draw_arc(center,46,start+elapsed*5,start+1.6+elapsed*5,18,Color(color, color.a*0.25),9)
	draw_arc(center,46,start+elapsed*5,start+1.6+elapsed*5,18,color,2)

func _draw_actors() -> void:
	# The rear rune sectors sit behind the sprites; the shield and near shards overlap.
	response_particles.reduced_motion=Progress.reduce_motion
	_sync_response_fx(0.0)
	_sync_wolf_awakening()
	response_fx.sync_warning(boss_vfx_warning,camera_x,Progress.reduce_motion)
	boss_effects.draw_pass(self,camera_x,false)
	response_fx.draw_pass(self,false)
	response_particles.draw_pass(self,camera_x,false)
	var units := heroes+enemies
	units.sort_custom(func(a,b): return a.pos.y<b.pos.y)
	for u in units:
		if not u.hero and u.hp<=0 and u.dead_time>1.3: continue
		var pos: Vector2=_reaction_foot(u)
		var data := Fighter.sprite(u.get("skin",u.kind),_reaction_frame(u))
		var tint := Color.WHITE
		if u.hp<=0: tint=Color(0.65,0.65,0.75,0.65 if u.hero else clampf(1.3-u.dead_time,0,1))
		elif u.flash>0: tint=Color(1.35,1.35,1.35)
		if FrostMotion.applies(u):
			var winter := _frost_motion(u)
			_shadow(pos+winter.ground_offset,(62.0 if u.boss else 39.0)*winter.shadow_scale)
			_draw_vault_trail(pos,winter)
		else:
			_shadow(pos,62 if u.boss else 39)
		_draw_actor_sprite(u,data,pos,tint)
		_draw_weapon_trail(u,pos)
		if u.hp>0 and u.shield>0: _draw_shield(pos+Vector2(0,-u.height*0.45),52,Color(1,0.85,0.4,0.5))
		if u.hero and guard_left>0 and u.hp>0:
			_draw_shield(pos+Vector2(35,-u.height*0.45),53,Color(0.75,0.88,1,0.8))
		if not u.hero and u.hp>0:
			if u.enraged and not (u.boss and boss_effects.enabled): draw_circle(pos+Vector2(0,-u.height*0.75),7,Color("#ff754f"))
			if u.state=="special" and not u.released:
				var wind: float=clampf(u.anim/maxf(0.01,u.windup-u.hold),0,1)
				var source := pos+Vector2(-25,-u.height*0.67)
				if u.move_key=="howl":
					draw_circle(source,12+wind*15,Color(0.5,0.72,1,0.2+wind*0.3))
					for j in range(5): draw_circle(source+Vector2.from_angle(j*TAU/5+clock*2)*(27-10*wind),3,Color("#b0d6ff"))
				elif u.move_key=="rend":
					for j in range(3): draw_line(source+Vector2(j*7,0),source+Vector2(j*7+6,23),Color(1,0.48,0.5,0.5+wind*0.5),3)
			if u.get("vulnerable",0)>0:
				# Weapon sparks and recoil, no floating response labels.
				for j in range(3): draw_line(pos+Vector2(-22+j*20,-u.height-8),pos+Vector2(-28+j*24,-u.height-20),GOLD,3)
		if u.hp>0 and u.get("valor_time",0.0)>0:
			_center("ATK +%d%%" % roundi(u.get("valor_bonus",0.25)*100),Rect2(pos.x-48,pos.y-u.height-48,96,24),15,GOLD)
		if u.hp>0 and u.get("root",0.0)>0:
			_center("ROOT",Rect2(pos.x-42,pos.y-u.height-50,84,26),17,Color("#acff76"))
		if u.hp>0 and not u.boss: _bar(Rect2(pos.x-35,pos.y-u.height-19,70,11),u.hp,u.max_hp,Color("#63e969") if u.hero else Color("#ed6170"))
	response_fx.draw_pass(self,true)
	response_particles.draw_pass(self,camera_x,true)
	boss_effects.draw_pass(self,camera_x,true)

func _draw() -> void:
	_sync_boss_effects()
	super._draw()
	_draw_boss_cinematic()
	_draw_reaction_prompts()
	if state=="ready" and not paused:
		_frame(Rect2(66,291,732,617),GOLD,Color(0.02,0.045,0.08,0.97))
		_center(Progress.STAGES[stage_id].name.to_upper() if campaign_mode else "REACTION TRIAL",Rect2(90,315,684,49),38,GOLD)
		_center((("Seafarers" if stage_id >= Sunken.STAGE_OFFSET else "Winter party") + " • fixed base stats • no rewards" if practice_run else "Your selected party • permanent upgrades apply") if campaign_mode else "Four original heroes • fixed test stats",Rect2(92,374,680,32),22,PALE)
		var winter_count := 0
		var lessons := ["Raised weapon: Warrior / Guard", "Gathering magic: Wizard / Disrupt", "Low crouch: Ranger / Sidestep", "After injury: Cleric / Recover"]
		if campaign_mode:
			for i in range(heroes.size()):
				var identity: int = heroes[i].hero_index
				if Rules.RESPONSES[identity] < 0:
					winter_count += 1
					lessons[i] = "%s • %s / %s • keys %d / %d" % [HERO_NAMES[identity], SKILL_NAMES[identity*2], SKILL_NAMES[identity*2+1], i*2+1, i*2+2]
				else:
					lessons[i] = "%s / %s • key %d" % [HERO_NAMES[identity], _response_name(i), i*2+2]
		for i in range(4):
			_hint_text(lessons[i], Rect2(92,446+i*60,680,37), 25, PALE)
		if winter_count == heroes.size():
			_center("Winter skills use MP and cooldowns", Rect2(92,706,680,35), 25, GOLD)
			_center("Watch the enemy attack countdown.", Rect2(92,754,680,33), 24, PALE)
			_center("Use either skill when its icon is ready.", Rect2(92,797,680,30), 21, PALE)
		else:
			_center("Winter skills use MP • responses use charges" if winter_count > 0 else "Responses always on the RIGHT • keys 2 / 4 / 6 / 8", Rect2(92,706,680,35), 23, GOLD)
			_center("Watch the warning. Prepare, then act on NOW.", Rect2(92,754,680,33), 24, PALE)
			_center("Successful responses show immediate feedback.", Rect2(92,797,680,30), 21, PALE)
		_center("Press START JOURNEY below.",Rect2(92,851,680,30),24,GOLD)

func _draw_boss_cinematic() -> void:
	if paused or presentation.shot.is_empty() or boss.is_empty() or state in ["won","lost"]: return
	var shot: Dictionary=presentation.shot
	var alpha: float=presentation.shot_alpha()
	var accent := Color("#efc784") if shot.kind!="enrage" else Color("#f2a187")
	var ink := Color("#0b1728")
	if shot.kind=="intro":
		draw_rect(Rect2(0,265,864,684),Color(0.02,0.03,0.07,0.50*alpha))
		var entrance := 0.0 if Progress.reduce_motion else 20.0*(1.0-smoothstep(0.0,1.0,clampf(shot.age/0.25,0,1)))
		var panel := Rect2(48+entrance,403,768,260)
		draw_rect(panel,Color(ink,0.97*alpha))
		draw_line(panel.position,panel.position+Vector2(panel.size.x,0),Color(accent,alpha),3.0)
		draw_line(panel.end-Vector2(panel.size.x,0),panel.end,Color(accent,alpha),3.0)
		_text(Progress.STAGES[stage_id].region if campaign_mode else "GUARDIAN OF GREENWOOD",Vector2(79+entrance,442),19,Color(accent,alpha))
		_text(RoadStage.BOSSES[stage_id].name if campaign_mode else "FENFANG",Vector2(77+entrance,503),28 if campaign_mode else 48,Color(PALE,alpha))
		_text("STAGE %02d BOSS" % (stage_id+1) if campaign_mode else "THE ALPHA",Vector2(80+entrance,542),25,Color(accent,alpha))
		_text("Read the windup. Break the assault.",Vector2(80+entrance,603),20,Color(PALE,alpha))
		var poses: Dictionary=Fighter.atlas[boss.get("skin",boss.kind)].poses
		var data: Dictionary=Fighter.sprite(boss.get("skin",boss.kind),poses.special_windup)
		var size_scale: float=197.0/data.base_height
		var foot := Vector2(639+entrance,618)
		draw_set_transform(foot,0,Vector2.ONE)
		draw_texture_rect_region(data.texture,Rect2(-data.pivot*size_scale,data.region.size*size_scale),data.region,Color(1,1,1,alpha))
		draw_set_transform(Vector2.ZERO)
	elif shot.kind=="enrage":
		draw_rect(Rect2(0,265,864,684),Color(0.16,0.035,0.025,0.16*alpha))
		_frame(Rect2(175,297,514,111),Color(accent,alpha),Color(ink,0.96*alpha))
		_center("BOSS AWAKENS" if campaign_mode else "THE ALPHA AWAKENS",Rect2(188,310,488,36),30,Color(accent,alpha))
		_center("Enraged • faster windups",Rect2(188,359,488,27),22,Color(PALE,alpha))
		var foot: Vector2=_reaction_foot(boss)-Vector2(presentation.camera_offset(),0)
		var radius := 84.0 if Progress.reduce_motion else lerpf(46.0,132.0,clampf(shot.age/shot.duration,0,1))
		draw_set_transform(foot+Vector2(0,-5),0,Vector2(1,0.24))
		draw_arc(Vector2.ZERO,radius,0,TAU,48,Color(accent,0.7*alpha),3.0)
		draw_set_transform(Vector2.ZERO)
	elif shot.kind=="defeat":
		# The original falling/down pose and landing particles remain fully visible.
		var show := clampf((shot.age-0.18)/0.15,0.0,1.0)*alpha
		draw_rect(Rect2(184,297,496,80),Color(ink,0.94*show))
		draw_line(Vector2(184,298),Vector2(680,298),Color(accent,show),2.0)
		_center("BOSS DEFEATED" if campaign_mode else "ALPHA DEFEATED",Rect2(198,317,468,42),31,Color(accent,show))

func _draw_result() -> void:
	_frame(Rect2(87,348,690,375),GOLD,Color(0.02,0.045,0.08,0.96))
	_center(("STAGE CLEARED" if campaign_mode else "TRIAL CLEARED") if state=="won" else "TRY THE TIMING AGAIN",Rect2(107,371,650,50),35,GOLD)
	_center("Guard %d   Disrupt %d   Evade %d" % [response_stats.guard,response_stats.disrupt,response_stats.evade],Rect2(103,450,658,34),25,PALE)
	_center("Recovery bonuses %d   Perfect openings %d" % [response_stats.heal,response_stats.perfect],Rect2(103,502,658,34),23,PALE)
	_center("Unanswered attacks: %d"%response_stats.missed,Rect2(103,552,658,34),24,PALE)
	_center(result_reward if state=="won" else "Watch the windup, then respond.",Rect2(103,608,658,34),20,GOLD)
	_center("★".repeat(run_stars)+"☆".repeat(3-run_stars) if campaign_mode and state=="won" else "Use the button below to return.",Rect2(103,665,658,28),26 if campaign_mode else 21,PALE)

func _save_progress() -> void:
	if practice_run: return
	if campaign_mode:
		super._save_progress()
		return
	Progress.coins=clampi(coins,0,999999)
	Progress.gems=clampi(gems,0,99999)
	Progress.save_progress()
