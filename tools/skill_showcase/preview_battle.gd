extends "res://scripts/skill_reaction_battle.gd"
## Capture overlays only. Skills and audio are the same as in live battles.
const Stage = preload("res://tools/skill_showcase/stage.gd")
var take := -1
var frame := 0

func _draw() -> void:
	super._draw()
	if take < 0: return
	var caster: int = Stage.CASTERS[take]
	var identity: int = heroes[caster].hero_index
	var skill: int = identity*2 + Stage.SLOTS[take]
	var accent := [Color("#ffbc59"),Color("#73eaff"),Color("#90ffce"),Color("#efafff"),Color("#ffb64d")][take] as Color
	var solo := take == Stage.POWER_SLASH
	var box := Rect2(256,189,352,82) if solo else Rect2(196,189,472,82)
	var x := box.position.x
	_frame(box,GOLD,Color("#091627"))
	draw_texture_rect(Ui.SKILLS[skill],Rect2(x+13,197,66,66),false)
	_text(HERO_NAMES[identity].to_upper(),Vector2(x+95,218),20,accent)
	_text(SKILL_NAMES[skill],Vector2(x+94,254),32,PALE)
	for i in (0 if solo else 4):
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
