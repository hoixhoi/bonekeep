extends "res://scripts/reaction_battle.gd"
## Capture-only subclass. No regular battle loads these effects or audio assets.
const Bursts = preload("res://tools/skill_showcase/bursts.gd")
const Hymn = preload("res://tools/skill_showcase/hymn.gd")
const Sound = preload("res://tools/skill_showcase/sound.gd")
const Stage = preload("res://tools/skill_showcase/stage.gd")

# The wolf and its awakening can each toggle external_active. Keep the skill
# request separate, sharing the two existing cameras and their quality rules.
class ShowcaseLayers extends ResponseEffects3D:
	var skills := false

	func _update_viewports() -> void:
		var other_fx := external_active
		external_active = other_fx or skills
		super._update_viewports()
		external_active = other_fx

	func draw_pass(canvas: CanvasItem, front: bool) -> void:
		var other_fx := external_active
		external_active = other_fx or skills
		super.draw_pass(canvas, front)
		external_active = other_fx

var art: Bursts
var sound: Sound
var cues: Dictionary = {}
var take := -1
var frame := 0
signal played(kind: String, at: Vector2)

func reset_game() -> void:
	if not is_instance_valid(response_fx):
		response_fx = ShowcaseLayers.new()
		add_child(response_fx)
		art = Bursts.new(response_fx)
		sound = Sound.new()
		add_child(sound)
	sound.clear()
	cues.clear()
	response_fx.skills = false
	art.clear_flames()
	art.submit()
	super.reset_game()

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

func _launch(owner: Dictionary, target: Dictionary, damage: int, kind: String, color: Color, skill: int = -1) -> void:
	super._launch(owner,target,damage,kind,color,skill)
	if owner.hero and skill == 2:
		var shot: Dictionary = projectiles.back()
		_end("fire_charge")
		_start("fire_flight",shot.pos,shot.life,shot.pos)
		cues.fire_flight.shot = shot

func _projectile_hit(shot: Dictionary, target: Dictionary) -> void:
	super._projectile_hit(shot,target)
	if shot.hero and shot.skill == 2:
		_end("fire_flight")
		_start("fire_hit",shot.aim,2.38)

func _fx(kind: String, start: Vector2, end: Vector2, color: Color, duration: float = 0.6) -> void:
	super._fx(kind,start,end,color,duration)
	match kind:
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
		if h.state != "cast" or h.released or h.hp <= 0 or h.skill not in [2,33]: continue
		var name_fx := "fire_charge" if h.skill == 2 else "vault_lift"
		active.append(name_fx)
		if not cues.has(name_fx):
			var pos: Vector2 = h.pos
			if h.skill == 2: pos += Vector2(49,-h.height*0.70)
			_start(name_fx,pos,h.windup+0.1)
			cues[name_fx].hero = h
	for kind in ["fire_charge","vault_lift"]:
		if cues.has(kind) and kind not in active: _end(kind)

func _step(dt: float) -> void:
	for kind in cues.keys():
		cues[kind].age += dt
		if cues[kind].age >= cues[kind].length: _end(kind)
	super._step(dt)
	_track_windup()
	if cues.has("fire_flight"):
		var shot: Dictionary = cues.fire_flight.shot
		if projectiles.has(shot):
			cues.fire_flight.at = shot.pos
			sound.follow("fire_flight",_screen(shot.pos))
		else:
			_end("fire_flight")
	if cues.has("vault_lift"):
		var h: Dictionary = cues.vault_lift.hero
		sound.follow("vault_lift",_screen(h.pos)+_frost_motion(h).offset)
	if cues.has("hymn"):
		var song: Dictionary = cues.hymn
		while song.chimes < heroes.size() and song.age >= 0.12+0.10*song.chimes:
			var ally: Dictionary = heroes[song.chimes]
			if ally.hp > 0: _cue("chime",_hymn_foot(ally)+Vector2(camera_x,0))
			song.chimes += 1

func _process(delta: float) -> void:
	sound.set_frozen(paused)
	super._process(delta)

func _draw_world() -> void:
	super._draw_world()
	# Isolate the glow from busy terrain, without dimming the sprites or HUD.
	var shade := 0.0
	if not Progress.reduce_motion:
		for kind in cues:
			var event: Dictionary = cues[kind]
			var amount := 1.0
			if kind in ["fire_charge","vault_lift"]:
				amount = smoothstep(0.0,0.21,event.age)
			elif kind != "fire_flight":
				amount = smoothstep(0.0,0.72,event.length-event.age)
				if kind == "hymn": amount *= smoothstep(0,0.25,event.age)
			shade = maxf(shade,amount*0.32)
	if shade > 0:
		draw_rect(Rect2(0,180,864,769),Color(0.018,0.026,0.09,shade))

func _draw_actors() -> void:
	response_fx.skills = not cues.is_empty() and not Progress.reduce_motion
	art.clear_flames()
	if response_fx.skills:
		for kind in cues:
			var e: Dictionary = cues[kind]
			var pos := _screen(e.at)
			match kind:
				"fire_charge","fire_flight":
					art.orb(pos,_screen(e.source),e.age,kind=="fire_charge")
				"fire_hit":
					art.explosion(pos,e.age)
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
	super._draw_actors()

func _draw_projectiles() -> void:
	# Keep the original 2D marker as a fallback for Reduce Motion.
	if response_fx.skills and projectiles.size() == 1 and projectiles[0].skill == 2: return
	super._draw_projectiles()

func _draw_healing_hymn(caster_id: int, elapsed: float, mint: Color) -> void:
	if not response_fx.skills: super._draw_healing_hymn(caster_id,elapsed,mint)

func _draw_vault_trail(foot: Vector2, motion: Dictionary) -> void:
	if not response_fx.skills: super._draw_vault_trail(foot,motion)

func _draw() -> void:
	super._draw()
	if take < 0: return
	var caster: int = Stage.CASTERS[take]
	var identity: int = heroes[caster].hero_index
	var skill: int = identity*2 + Stage.SLOTS[take]
	var accent := [Color("#ffbc59"),Color("#73eaff"),Color("#90ffce"),Color("#efafff")][take] as Color
	var box := Rect2(196,189,472,82)
	_frame(box,GOLD,Color("#091627"))
	draw_texture_rect(Ui.SKILLS[skill],Rect2(209,197,66,66),false)
	_text(HERO_NAMES[identity].to_upper(),Vector2(291,218),20,accent)
	_text(SKILL_NAMES[skill],Vector2(290,254),32,PALE)
	for i in 4:
		var center := Vector2(581+i*20,230)
		var radius := 8.0 if i == take else 5.0
		var diamond := PackedVector2Array()
		for dir in [Vector2.UP,Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT]:
			diamond.append(center+radius*dir)
		draw_colored_polygon(diamond,accent if i == take else Color("#475572"))
	if not Progress.reduce_motion:
		var focus := _skill_rect(caster,Stage.SLOTS[take])
		var strength := 1.0-smoothstep(0.0,16.0,float(abs(frame-Stage.INPUT_FRAMES[take])))
		if strength > 0:
			draw_rect(focus.grow(3),Color(accent,strength),false,4)
		var dim := 1.0-smoothstep(0.0,7.0,float(mini(frame,149-frame)))
		if dim>0: draw_rect(Rect2(0,0,864,1536),Color(0.008,0.015,0.04,dim))
