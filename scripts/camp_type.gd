extends RefCounted
## One-line serif labels for the Camp screen.

const REGULAR: Font = preload("res://assets/ui/fonts/crimson_text/CrimsonText-Regular.ttf")
const SEMIBOLD: Font = preload("res://assets/ui/fonts/crimson_text/CrimsonText-SemiBold.ttf")
const IVORY := Color("#fff2d2")
const GOLD := Color("#ffda78")
const MUTED := Color("#c8d7e6")
const SHADOW := Color("#10101ede")


static func label(canvas: CanvasItem, value: String, rect: Rect2, size: int, color: Color = IVORY,
		alignment: HorizontalAlignment = HORIZONTAL_ALIGNMENT_CENTER, bold: bool = true) -> void:
	if value.is_empty() or not rect.has_area():
		return
	var font := SEMIBOLD if bold else REGULAR
	var width := font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x
	if width > rect.size.x:
		size = maxi(1, floori(size * rect.size.x / width))
		while size > 1 and font.get_string_size(value, HORIZONTAL_ALIGNMENT_LEFT, -1, size).x > rect.size.x:
			size -= 1
	var baseline := roundf(rect.get_center().y + (font.get_ascent(size) - font.get_descent(size)) * 0.5)
	var origin := Vector2(rect.position.x, baseline)
	var outline := 1 if size < 26 else 2
	canvas.draw_string_outline(font, origin + Vector2.DOWN, value, alignment, rect.size.x, size, outline, SHADOW)
	canvas.draw_string(font, origin, value, alignment, rect.size.x, size, color)
