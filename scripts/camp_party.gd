extends RefCounted
## Draw the roster’s idle poses in the Camp courtyard and Heroes screen.

const Battle = preload("res://scripts/battle.gd")
const Fighter = preload("res://scripts/fighter.gd")
const SLOT_CENTERS := [170.0, 350.0, 527.0, 703.0]
const FLOOR_Y := 595.0
const MAX_HEIGHT := 160.0
const MAX_WIDTH := 171.0

# These idle frames have faint alpha throughout their transparent margins.
# Measurements are relative to the frame, so atlas packing can move the sprite.
const INFERNO_SILHOUETTES := {
	"samurai": Rect2(36, 18, 223, 282),
	"frost_mage": Rect2(27, 24, 226, 268),
	"priest": Rect2(45, 4, 224, 282),
	"beast_tamer": Rect2(47, 12, 186, 273),
}


static func draw(canvas: CanvasItem, party: Array[int], breath: float = 0.0) -> void:
	for slot in range(party.size()):
		var box := Rect2(SLOT_CENTERS[slot] - MAX_WIDTH * 0.5, FLOOR_Y - MAX_HEIGHT, MAX_WIDTH, MAX_HEIGHT)
		draw_hero(canvas, party[slot], box, true, breath if slot % 2 == 0 else -breath)


static func draw_hero(canvas: CanvasItem, hero: int, box: Rect2, in_camp: bool = false, breath: float = 0.0) -> void:
	var kind: String = Battle.HERO_KINDS[hero]
	var actor: Dictionary = Fighter.atlas[kind]
	var sprite := Fighter.sprite(kind, actor.poses.idle[0])
	var frame: Rect2 = sprite.region
	var visible := Rect2(Vector2.ZERO, frame.size)
	if actor.has("preview_bounds"):
		var bounds: Array = actor.preview_bounds
		visible = Rect2(bounds[0], bounds[1], bounds[2], bounds[3])
		visible.position -= frame.position
	elif INFERNO_SILHOUETTES.has(kind):
		visible = INFERNO_SILHOUETTES[kind]

	var factor := minf(box.size.x / visible.size.x, box.size.y / visible.size.y)
	var scale := Vector2(factor, factor * (1.0 + breath * 0.012))
	var pivot: Vector2 = sprite.pivot
	var feet_y := clampf(pivot.y, visible.position.y, visible.end.y) if in_camp else visible.end.y
	var origin := (Vector2(box.get_center().x, box.end.y) - Vector2(visible.get_center().x, feet_y) * scale).round()
	if in_camp:
		var shadow_x := origin.x + pivot.x * factor
		canvas.draw_set_transform(Vector2(shadow_x, box.end.y - 1.0), 0.0, Vector2(1.0, 0.13))
		canvas.draw_circle(Vector2.ZERO, 48.0, Color("#11112f56"))
		canvas.draw_circle(Vector2.ZERO, 36.0, Color("#11112f6b"))
		canvas.draw_set_transform(Vector2.ZERO)
	canvas.draw_texture_rect_region(sprite.texture, Rect2(origin, frame.size * scale), frame)
