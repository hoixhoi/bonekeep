extends RefCounted
## Equipped heroes standing on the Camp courtyard, in party order.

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
		var kind: String = Battle.HERO_KINDS[party[slot]]
		var actor: Dictionary = Fighter.atlas[kind]
		var sprite := Fighter.sprite(kind, actor.poses.idle[0])
		var frame: Rect2 = sprite.region
		var visible := Rect2(Vector2.ZERO, frame.size)
		if actor.has("preview_bounds"):
			var box: Array = actor.preview_bounds
			visible = Rect2(box[0], box[1], box[2], box[3])
			visible.position -= frame.position
		elif INFERNO_SILHOUETTES.has(kind):
			visible = INFERNO_SILHOUETTES[kind]

		var factor := minf(MAX_WIDTH / visible.size.x, MAX_HEIGHT / visible.size.y)
		var scale := Vector2(factor, factor * (1.0 + breath * (0.012 if slot % 2 == 0 else -0.012)))
		var center_x: float = SLOT_CENTERS[slot]
		var pivot: Vector2 = sprite.pivot
		var feet_y := clampf(pivot.y, visible.position.y, visible.end.y)
		var origin := (Vector2(center_x, FLOOR_Y) - Vector2(visible.get_center().x, feet_y) * scale).round()
		var shadow_x := origin.x + pivot.x * factor
		canvas.draw_set_transform(Vector2(shadow_x, FLOOR_Y - 1.0), 0.0, Vector2(1.0, 0.13))
		canvas.draw_circle(Vector2.ZERO, 48.0, Color("#11112f56"))
		canvas.draw_circle(Vector2.ZERO, 36.0, Color("#11112f6b"))
		canvas.draw_set_transform(Vector2.ZERO)
		canvas.draw_texture_rect_region(sprite.texture, Rect2(origin, frame.size * scale), frame)
