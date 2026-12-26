extends "res://scripts/reaction_battle.gd"
## Presentation layer for campaign and practice. Combat is resolved by the
## parent. All transient positions here are world coordinates until drawing.
const Bursts = preload("res://scripts/skill_fx/bursts.gd")
const Hymn = preload("res://scripts/skill_fx/hymn.gd")
const Slash = preload("res://scripts/skill_fx/power_slash.gd")
const WINDUPS := {0:"slash_draw", 2:"fire_charge", 33:"vault_lift"}
const Sound = preload("res://scripts/skill_fx/sound.gd")
const Strikes = preload("res://scripts/skill_fx/strikes.gd")
const Responses = preload("res://scripts/skill_fx/responses.gd")
const Support = preload("res://scripts/skill_fx/support.gd")
const Flights = preload("res://scripts/skill_fx/flights.gd")
const MISSILES := [7,12,14,18,24,28,30,38]
const STRIKES := [8,10,16,22,26,32,34,35,39]
const DISRUPT := [3,15,19]
const GUARDS := [1,9,17,27]
const DODGES := [6,11,23,25]
const RECOVERY := [4,13,21,29]
const SUPPORT := [5,20,37]+RECOVERY

signal played(kind: String, at: Vector2)
signal sound_effect(kind: String)
signal boss_arrived
signal audio_paused(value: bool)
var warned_threat := -1
var art: Bursts
var sound: Sound
var cues: Dictionary = {}
var bursts: Array[Dictionary] = []
var flights: Array[Dictionary] = []
var collecting := false
var struck: Array[Dictionary] = []

func reset_game() -> void:
	if art != null:
		art.dispose()
		art = null
		response_fx.skills = false
	super.reset_game()
	if not is_instance_valid(sound):
		sound = Sound.new()
		add_child(sound)
	sound.clear()
	sound.muted = not Progress.skill_sound
	warned_threat = -1
	cues.clear()
	bursts.clear()
	flights.clear()
	struck.clear()
	collecting = false

func _cue(kind: String, at: Vector2) -> void:
	var screen := _screen(at)
	sound.cue(kind, screen)
	played.emit(kind, screen)

func _start(kind: String, at: Vector2, length: float, source := Vector2.ZERO) -> void:
	cues[kind] = {"age":0.0, "length":length, "at":at, "source":source}
	_cue(kind, at)

func _end(kind: String) -> void:
	sound.stop_motion(kind)
	cues.erase(kind)

# Coordinates on the two Warrior cast frames, projected with the sprite's
# own pivot, body motion and travel offset. Return screen-space blade ends.
func _blade(h: Dictionary, raised: bool) -> PackedVector2Array:
	var poses: Dictionary = Fighter.atlas.warrior.poses
	var sprite := Fighter.sprite("warrior",poses.cast_windup if raised else poses.cast_impact)
	var motion := _actor_motion(h)
	var foot: Vector2 = _reaction_foot(h)+motion.get("offset",Vector2.ZERO)-Vector2(0,motion.lift)
	var transform := Transform2D(motion.angle,motion.scale,0.0,foot)
	var blade := PackedVector2Array([Vector2(96,88),Vector2(65,48)] if raised else [Vector2(159,76),Vector2(238,68)])
	for i in blade.size():
		blade[i] = transform * ((blade[i]-sprite.pivot)*h.height/sprite.base_height)
	return blade

# Guard and Sidestep are immediate. Buffered presses also return true, but
# consume their charge only when the battle accepts the replayed input.
func use_skill(hero: int, slot: int, feedback: bool = true) -> bool:
	var charges: int = heroes[hero].charges if hero >= 0 and hero < heroes.size() else 0
	var first := effects.size()
	if not super.use_skill(hero,slot,feedback): return false
	var caster: Dictionary = heroes[hero]
	if caster.charges < charges and _response_role(hero) in [0,3]:
		var id: int = caster.hero_index*2+slot
		if id in [41,47]: _cue("skill_%d" % id,_chest(caster))
		# Skills without a cinematic renderer keep the parent controller's art.
		if id not in GUARDS and id not in DODGES: return true
		# A second Guard can be paid before the previous window expires.
		# Retire that shield even when the provider has not changed.
		for event in bursts:
			if event.id in GUARDS and id in GUARDS: event.age = maxf(event.age,0.85)
		_burst(id,_chest(caster),[],[caster])
		_replace_flat(first)
	return true

func _chest(u: Dictionary) -> Vector2:
	return _reaction_foot(u)+Vector2(camera_x,-u.height*0.52)

# Scope hit collection to a single release or a single projectile. This also
# handles shield absorption, retargeting, overkill and multiple hits on one foe.
func _hurt(u: Dictionary, damage: int, color: Color) -> void:
	var before: int = u.hp+u.shield
	super._hurt(u,damage,color)
	if collecting and not u.hero and u.hp+u.shield < before and not struck.has(u):
		struck.append(u)

func _replace_flat(first: int) -> void:
	# Only the current release's transient art, never warnings or status ticks.
	if not Progress.reduce_motion: effects.resize(first)

func _burst(id: int, source: Vector2, targets: Array[Vector2], allies: Array[Dictionary] = []) -> void:
	var at: Vector2 = targets[0] if not targets.is_empty() else source
	if allies.size() == 1: at = _chest(allies[0])
	# Buckshot can resolve three identical pellets in one simulation tick.
	for event in bursts:
		if event.age == 0.0 and event.id == id and event.at == at: return
	bursts.append({"id":id, "at":at, "age":0.0, "source":source, "targets":targets, "allies":allies})
	_cue("skill_%d" % id,at)

func _contacts() -> Array[Vector2]:
	var targets: Array[Vector2] = []
	for unit in struck: targets.append(_chest(unit))
	return targets

func _release_skill(h: Dictionary, id: int) -> void:
	var first := effects.size()
	var previous := projectiles.size()
	var health := []
	if id in RECOVERY:
		for ally in heroes: health.append(ally.hp)
	struck.clear()
	collecting = true
	super._release_skill(h,id)
	collecting = false
	# The seafarers retain their existing art. Anchor Shot sounds on launch,
	# Riptide on contact, and the other casts when the controller creates an effect.
	if id == 46 and projectiles.size() > previous:
		_cue("skill_46",projectiles[previous].pos)
	elif id in [40,43,44,45] and effects.size() > first:
		_cue("skill_%d" % id,_chest(h) if id == 44 else effects[first].b)
	elif id == 0:
		_slash(h,first)
	elif id in MISSILES:
		for i in range(previous,projectiles.size()):
			var shot := projectiles[i]
			var name_fx := "launch_%d" % id
			flights.append({"shot":shot, "source":shot.pos, "age":0.0, "index":i-previous, "cue":name_fx})
			if i == previous: _cue(name_fx,shot.pos)
	elif id in SUPPORT:
		var allies: Array[Dictionary] = []
		for ally in heroes:
			if ally.hp > 0 and (health.is_empty() or ally.hp > health[ally.id]):
				allies.append(ally)
		if not allies.is_empty():
			_burst(id,_chest(h),[],allies)
			_replace_flat(first)
	elif id in STRIKES or id in DISRUPT:
		var targets := _contacts()
		# The interrupt controller provides the live staff and casting anchors.
		var source := _chest(h)
		for i in range(first,effects.size()):
			var fx := effects[i]
			if fx.kind == "thunder":
				source = fx.a
				if targets.is_empty(): targets.append(fx.b)
				else: targets[0] = fx.b
			elif fx.kind == "ice_burst" and (struck.is_empty() or fx.a != struck[0].pos):
				targets.append(fx.b)
			elif fx.kind in ["snare","sigil"]:
				# An area cast centers on the selected enemy regardless of
				# the order in which the controller visited nearby recipients.
				for j in struck.size():
					if struck[j].pos == fx.b+Vector2(0,45):
						targets.push_front(targets.pop_at(j))
						break
		if not targets.is_empty():
			_burst(id,source,targets)
			_replace_flat(first)
	struck.clear()

func _slash(h: Dictionary, first: int) -> void:
	for i in range(first,effects.size()):
		if effects[i].kind != "cleave": continue
		var hit: Vector2 = effects[i].b
		var splashes: Array[Vector2] = []
		for enemy in struck:
			if hit.is_equal_approx(enemy.pos-Vector2(0,60)):
				var sword := _blade(h,false)
				_start("slash_hit",hit,2.0,sword[0]+Vector2(camera_x,0))
			else:
				splashes.append(enemy.pos-Vector2(0,enemy.height*0.5))
		_replace_flat(first)
		# A dodge by the main target does not cancel damage to nearby foes.
		if not splashes.is_empty():
			_start("slash_splash",splashes[0],2.0)
			cues.slash_splash.points = splashes
			for j in range(1,splashes.size()): _cue("slash_splash",splashes[j])
		break

func _projectile_hit(shot: Dictionary, target: Dictionary) -> void:
	var first := effects.size()
	struck.clear()
	collecting = shot.hero and (shot.skill in MISSILES or shot.skill == 2)
	super._projectile_hit(shot,target)
	collecting = false
	if shot.hero and shot.skill == 42:
		_cue("skill_42",_chest(target))
	elif shot.skill == -1:
		sound_effect.emit("hit")
	elif shot.hero and shot.skill == 2:
		_end("fire_flight")
		if not struck.is_empty(): _start("fire_hit",shot.aim,2.38)
	elif shot.hero and shot.skill in MISSILES and not struck.is_empty():
		for flight in flights:
			if is_same(shot,flight.shot):
				_burst(shot.skill,flight.source,_contacts())
				_replace_flat(first)
				break
	struck.clear()

func _launch(owner: Dictionary, target: Dictionary, damage: int, kind: String, color: Color, skill: int = -1) -> void:
	super._launch(owner,target,damage,kind,color,skill)
	if skill == -1 and (kind == "arrow" or owner.kind == "harpooner"):
		sound_effect.emit("bow")
	if owner.hero and skill == 23:
		# Counterattacks launch from the response resolver, after the dodge.
		var counter: Dictionary = projectiles.back()
		cues.fang = {"shot":counter, "age":0.0, "length":counter.life, "at":counter.pos}
	if owner.hero and skill == 2:
		var shot: Dictionary = projectiles.back()
		_end("fire_charge")
		_start("fire_flight",shot.pos,shot.life,shot.pos)
		cues.fire_flight.shot = shot

func _fx(kind: String, start: Vector2, end: Vector2, color: Color, duration: float = 0.6) -> void:
	super._fx(kind,start,end,color,duration)
	match kind:
		"slash":
			if not collecting: sound_effect.emit("strike")
		"enemy_hit": sound_effect.emit("hit")
		"vault_impact":
			_end("vault_lift")
			_start("vault_hit",end,2.15,end+Vector2(0,65))
		"healing_hymn":
			_start("hymn",start+Vector2(29,-94),2.45)
			cues.hymn.chimes = 0
		"suppress_fire":
			_start("suppress",start,0.69)
			cues.suppress.target = end
		"cast_break":
			_start("break",end,2.0)

# Track only actual casting states. A rejected or buffered input emits nothing.
func _track_windup() -> void:
	var active := []
	for h in heroes:
		if state != "battle": break
		if h.state != "cast" or h.released or h.hp <= 0 or h.skill not in WINDUPS: continue
		var name_fx: String = WINDUPS[h.skill]
		active.append(name_fx)
		if not cues.has(name_fx):
			var pos: Vector2 = h.pos
			if h.skill == 0: pos = _blade(h,true)[1]+Vector2(camera_x,0)
			if h.skill == 2: pos += Vector2(49,-h.height*0.70)
			_start(name_fx,pos,h.windup+0.1)
			cues[name_fx].hero = h
	for kind in WINDUPS.values():
		if cues.has(kind) and kind not in active: _end(kind)

func _retire_skills() -> void:
	for i in range(bursts.size()-1,-1,-1):
		var event := bursts[i]
		if event.id in GUARDS:
			if guard_left <= 0 or guard_provider != event.allies[0].id:
				event.age = maxf(0.85,event.age)
		elif event.id in DODGES:
			if evade_left <= 0 or evade_provider != event.allies[0].id:
				event.age = maxf(0.65,event.age)
		if event.age >= 1.65:
			if event.id == 23 and not cues.has("fang"): sound.stop_motion("fang")
			bursts.remove_at(i)
	for i in range(flights.size()-1,-1,-1):
		var track := flights[i]
		if not projectiles.has(track.shot):
			if track.index == 0: sound.stop_motion(track.cue)
			flights.remove_at(i)
		elif track.index == 0:
			sound.follow(track.cue,_screen(track.shot.pos))

func _draw_skills() -> void:
	for flight in flights:
		var shot: Dictionary = flight.shot
		Flights.flight(art.back,art.front,shot.skill,_screen(flight.source),_screen(shot.pos),
			_screen(shot.aim),flight.age,flight.index)
	for event in bursts:
		var id: int = event.id
		var source := _screen(event.source)
		var points: Array[Vector2] = []
		for point in event.targets: points.append(_screen(point))
		if id in MISSILES:
			Flights.impact(art.back,art.front,id,source,points,event.age)
		elif id in STRIKES:
			Strikes.render(art.back,art.front,id,source,points,event.age)
		elif id in SUPPORT:
			for ally in event.allies:
				if ally.hp > 0: points.append(_hymn_foot(ally))
			Support.render(art.back,art.front,id,source,points,event.age)
		else:
			if not event.allies.is_empty():
				var provider: Dictionary = event.allies[0]
				source = _screen(_chest(provider))
				points.append(source)
				for ally in heroes:
					if ally.hp > 0 and ally.id != provider.id: points.append(_screen(_chest(ally)))
			Responses.render(art.back,art.front,id,source,points,event.age)

func _step(dt: float) -> void:
	for kind in cues.keys():
		cues[kind].age += dt
		if cues[kind].age >= cues[kind].length: _end(kind)
	for event in bursts: event.age += dt
	for track in flights: track.age += dt
	super._step(dt)
	# Retire arrivals and consumed defenses before this frame is drawn.
	_retire_skills()
	_track_windup()
	for kind in ["fire_flight","fang"]:
		if not cues.has(kind): continue
		var shot: Dictionary = cues[kind].shot
		if projectiles.has(shot):
			cues[kind].at = shot.pos
			sound.follow(kind,_screen(shot.pos))
		else:
			_end(kind)
	if cues.has("slash_draw"):
		sound.follow("slash_draw",_blade(cues.slash_draw.hero,true)[1])
	if cues.has("vault_lift"):
		var h: Dictionary = cues.vault_lift.hero
		sound.follow("vault_lift",_screen(h.pos)+_frost_motion(h).offset)
	if cues.has("hymn"):
		var song: Dictionary = cues.hymn
		while song.chimes < heroes.size() and song.age >= 0.12+0.10*song.chimes:
			var ally: Dictionary = heroes[song.chimes]
			if ally.hp > 0: _cue("chime",_hymn_foot(ally)+Vector2(camera_x,0))
			song.chimes += 1

func _spawn_boss() -> void:
	super._spawn_boss()
	boss_arrived.emit()

func _response_success(action: String, perfect: bool, detail: String) -> void:
	super._response_success(action,perfect,detail)
	if perfect: sound_effect.emit("success")

func _process(delta: float) -> void:
	if paused != sound.frozen:
		sound.set_frozen(paused)
		audio_paused.emit(paused)
	super._process(delta)
	if not paused and warned_threat != threat_serial and boss_vfx_hint.get("phase") == "NOW" and not boss_vfx_hint.recovery:
		warned_threat = threat_serial
		sound_effect.emit("warning")

func _draw_world() -> void:
	super._draw_world()
	# Isolate the glow from busy terrain, without dimming the sprites or HUD.
	var shade := 0.0
	if not Progress.reduce_motion:
		if not flights.is_empty(): shade = 0.16
		for burst in bursts: shade = maxf(shade,0.24*(1.0-smoothstep(0.35,1.38,burst.age)))
		for kind in cues:
			var event: Dictionary = cues[kind]
			var amount := 1.0
			if kind in WINDUPS.values():
				amount = smoothstep(0.0,0.21,event.age)
			elif kind == "fang":
				amount = 0.75
			elif kind != "fire_flight":
				amount = smoothstep(0.0,0.72,event.length-event.age)
				if kind == "hymn": amount *= smoothstep(0,0.25,event.age)
			shade = maxf(shade,amount*0.32)
	if shade > 0:
		draw_rect(Rect2(0,180,864,769),Color(0.018,0.026,0.09,shade))

func _sync_skill_meshes() -> void:
	var active := not Progress.reduce_motion and (not cues.is_empty() or not bursts.is_empty() or not flights.is_empty())
	if not active and not response_fx.skills: return
	if art == null: art = Bursts.new(response_fx)
	response_fx.skills = active
	art.clear_flames()
	if response_fx.skills:
		_draw_skills()
		for kind in cues:
			var e: Dictionary = cues[kind]
			var pos := _screen(e.at)
			match kind:
				"slash_draw":
					Slash.charge(art.back,art.front,_blade(e.hero,true),e.hero.anim/e.hero.windup)
				"slash_hit":
					Slash.impact(art.back,art.front,_screen(e.source),pos,e.age)
				"slash_splash":
					for point in e.points: Slash.splash(art.back,art.front,_screen(point),e.age)
				"fire_charge","fire_flight":
					art.orb(pos,_screen(e.source),e.age,kind=="fire_charge")
				"fire_hit":
					art.explosion(pos,e.age)
				"fang":
					Responses.counter(art.back,pos,e.age)
				"vault_lift":
					var motion := _frost_motion(e.hero)
					art.vault(pos,motion.ground_offset,motion.vault_progress)
				"vault_hit":
					art.ice(pos,_screen(e.source),e.age)
				"hymn":
					var feet := []
					for ally in heroes:
						if ally.hp > 0: feet.append(_hymn_foot(ally))
					Hymn.render(art.back,art.front,pos,feet,e.age)
				"suppress":
					art.volley(pos,_screen(e.target),e.age)
				"break":
					art.shatter(pos,e.age)
	art.submit()

func _draw_actors() -> void:
	_sync_skill_meshes()
	super._draw_actors()

func _uses_projectile_mesh(shot: Dictionary) -> bool:
	return not Progress.reduce_motion and shot.hero and (shot.skill == 2 or shot.skill in MISSILES)

func _draw_healing_hymn(caster_id: int, elapsed: float, mint: Color) -> void:
	if not response_fx.skills: super._draw_healing_hymn(caster_id,elapsed,mint)

func _draw_vault_trail(foot: Vector2, motion: Dictionary) -> void:
	if not response_fx.skills: super._draw_vault_trail(foot,motion)
