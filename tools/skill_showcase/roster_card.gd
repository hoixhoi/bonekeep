extends "res://scripts/skill_reaction_battle.gd"
## Capture-only title, positioned between the progress bar and response prompt.
const Reel = preload("res://tools/skill_showcase/roster.gd")
var featured := 0
var tick := 0


func _label() -> String:
	var caster := featured / 2 % 4
	if featured < 16 and featured % 2 == _response_slot(caster): return _response_name(caster)
	return SKILL_NAMES[featured]


func chapter_title() -> String:
	return HERO_NAMES[featured / 2] + " · " + _label()


func _draw() -> void:
	super._draw()
	var caster := featured / 2 % 4
	var color: Color = HERO_COLORS[featured / 2]
	var icon: Texture2D = Ui.SKILLS[featured]
	if featured < 16 and featured % 2 == _response_slot(caster):
		icon = _response_icon(caster, _response_role(caster))
	_frame(Rect2(199, 188, 466, 86), GOLD, Color("#091627"))
	draw_texture_rect(icon, Rect2(214, 198, 66, 66), false)
	_text(HERO_NAMES[featured / 2].to_upper(), Vector2(295, 219), 20, color)
	_text(_label(), Vector2(294, 254), 32, PALE)
	_text("%02d / 40" % (featured + 1), Vector2(565, 220), 19, GOLD)
	var pulse := 1.0 - smoothstep(0.0, 12.0, absf(tick - Reel.CAST))
	if pulse > 0: draw_rect(_skill_rect(caster, featured % 2).grow(3), Color(color, pulse), false, 4)
	var fade := 1.0 - smoothstep(0.0, 3.0, mini(tick, Reel.LENGTH - 1 - tick))
	if fade > 0: draw_rect(Rect2(0, 0, 864, 1536), Color(0.008, 0.015, 0.04, fade*0.6))
