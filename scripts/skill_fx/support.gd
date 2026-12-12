extends RefCounted
## The controller supplies the feet of actual recipients every frame. Spin the
## ornaments around those anchors, with the far halves behind the sprites.
const Batch = preload("res://scripts/skill_fx/batch.gd")
const PEARL := Color("#fffddd")
const SUN := Color("#ffc640")
const AMBER := Color("#ff891c")
const MINT := Color("#89ffae")
const LEAF := Color("#bcff3c")
const JADE := Color("#00e478")
const AQUA := Color("#54ffeb")
const UP := Vector3(0, -1, 0)

static func render(back: Batch, front: Batch, id: int, source: Vector2, feet: Array[Vector2], age: float) -> void:
	if feet.is_empty() or age >= 1.65: return
	var tint := SUN
	match id:
		4: tint = MINT
		13: tint = LEAF
		29: tint = AQUA
		37: tint = AMBER
	var flash := 1.0 - smoothstep(0.0, 0.36, age)
	var origin := Vector3(source.x, source.y, 0)
	if flash > 0:
		back.glow(origin, 118, Color(tint, flash))
		front.star(origin + Vector3(36, -6, 0), flash * 35, Color(PEARL, flash), age * 3)
	for i in feet.size():
		var foot := Vector3(feet[i].x, feet[i].y - 4, 0)
		var t := age - 0.045 * i
		if t < 0: continue
		var alpha := 1.0 - smoothstep(0.84, 1.65, age)
		var reach := smoothstep(0.0, 0.24, t)
		back.glow(foot, 74 + 58 * reach, Color(tint, alpha * 0.82), 0.32)
		back.glow(foot + UP * 79, 110, Color(tint, alpha * (0.25 + 0.4 * flash)))
		match id:
			4: _heal(back, front, foot, t, alpha)
			5: _shield(back, front, foot, t, alpha)
			13: _vines(back, front, foot, t, alpha)
			20: _sunbeam(back, front, foot, t, alpha)
			21: _sanctuary(back, front, foot, t, alpha)
			29: _mist(back, front, foot, t, alpha)
			37: _anthem(back, front, foot, t, alpha)
		for j in 8:
			var lift := fmod(0.82 * t + j * 0.38, 1.0)
			var p := foot + _orbit(j * 2.4 + 2.2 * t + i, 75) + UP * lift * 222
			var layer := front if p.z > 0 and absf(p.x - foot.x) > 38 else back
			var light := alpha * sin(lift * PI)
			layer.glow(p, 15, Color(tint, light * 0.8))
			layer.star(p, light * 11, Color(PEARL, light), t + j)

static func _orbit(a: float, radius: float) -> Vector3:
	return Vector3(cos(a), 0.27 * sin(a), sin(a)) * radius

static func _heal(back: Batch, front: Batch, foot: Vector3, t: float, alpha: float) -> void:
	# Two bright streams of ascending crosses around the existing recovery seal.
	var reach := 0.28 + 0.72 * smoothstep(0, 0.31, t)
	for side: float in [-1.0, 1.0]:
		var prev := foot
		for j in 25:
			var u := j / 24.0
			var p := foot + _orbit(4 * t - TAU * u, side * (64 + 13 * sin(u * PI))) + UP * 220 * u * reach
			var layer := front if p.z > 0 and (u < 0.25 or absf(p.x - foot.x) > 42) else back
			var shine := alpha * sin(PI * u)
			if j > 0:
				layer.line(prev, p, 15, 8, Color(JADE, shine * 0.42), Color(MINT, shine * 0.32))
				layer.line(prev, p, 3, 2, Color(MINT, shine), Color(PEARL, shine))
			if j % 8 == 4:
				layer.glow(p, 36, Color(JADE, shine))
				for axis in [UP, Vector3.RIGHT]:
					var arm: Vector3 = axis * (8 + shine * 8)
					layer.line(p - arm, p + arm, 13, 13, Color(JADE, shine), Color(MINT, shine))
					layer.line(p - arm, p + arm, 7, 7, Color(PEARL, shine), Color(PEARL, shine))
			prev = p

static func _shield(back: Batch, front: Batch, foot: Vector3, t: float, alpha: float) -> void:
	# A domed escutcheon turns broadside and locks beside the hero.
	var lock := smoothstep(0, 0.26, t)
	var yaw := 1.25 * (1 - lock) + sin(4 * t) * 0.25
	var right := Vector3(cos(yaw), 0, -sin(yaw))
	var center := foot + Vector3(49 + lock * 6, -24 - 39 * lock + 4 * sin(7 * t), 36)
	var boss := center + Vector3(sin(yaw), 0, cos(yaw)) * 18
	var size := 0.42 + 0.58 * lock
	var outline: Array[Vector2] = [Vector2(0, 40), Vector2(16, 30), Vector2(32, 27), Vector2(29, -9),
		Vector2(19, -29), Vector2(0, -44), Vector2(-19, -29), Vector2(-29, -9),
		Vector2(-32, 27), Vector2(-16, 30)]
	back.glow(center, 98, Color(AMBER, alpha))
	front.glow(center, 67, Color(SUN, alpha * 0.66))
	var prev := center + (right * outline[-1].x + UP * outline[-1].y) * size
	for corner in outline:
		var p := center + (right * corner.x + UP * corner.y) * size
		var face := Color(AMBER if corner.x > 0 else SUN, alpha * 0.63)
		front.tri(prev, p, boss, face, face, Color(PEARL, alpha * 0.88))
		front.line(prev, p, 9, 9, Color(AMBER, alpha), Color(SUN, alpha))
		front.line(prev, p, 3, 3, Color(PEARL, alpha), Color(PEARL, alpha))
		prev = p
	front.star(boss, 25 * size, Color(AMBER, alpha))
	front.shard(boss - UP * 17, boss + UP * 21, 9, Color(PEARL, alpha), yaw + t)

static func _vines(back: Batch, front: Batch, foot: Vector3, t: float, alpha: float) -> void:
	var growth := smoothstep(0, 0.55, t)
	for side: float in [-1.0, 1.0]:
		var prev := foot
		for j in range(1, 25):
			var u := j / 24.0
			var p := foot + _orbit(1.25 - 3.5 * u + 0.32 * sin(5 * t), 82 * side) * sin(PI * u * 0.79)
			p += UP * (190 * u * growth + 12 * sin(PI * u))
			var layer := front if p.z > 0 else back
			layer.line(prev, p, 8, 6, Color(JADE, alpha), Color(JADE, alpha))
			layer.line(prev, p, 3, 2, Color(LEAF, alpha), Color(PEARL, alpha))
			if j % 4 == 0:
				# Leaves unfurl along the stem. A raised vein divides the two faces.
				var open := smoothstep(u * 0.42, u * 0.42 + 0.18, t)
				var angle := j * 1.04 + 1.2 * sin(t * 4 + u)
				var axis := (UP * (24 + 10 * sin(angle)) + Vector3(side * 29, 0, cos(angle) * 22)) * open
				var mid := p + axis * 0.5 + Vector3(0, 0, 8 * open)
				var cross := axis.cross(Vector3.BACK).normalized() * (10 + 5 * cos(angle)) * open
				for edge: float in [-1.0, 1.0]:
					var outer := p + axis * 0.47 + cross * edge
					var hue := Color(JADE if edge < 0 else LEAF, alpha)
					layer.quad(p, outer, p + axis, mid, Color(JADE, alpha), hue, Color(PEARL, alpha), Color(LEAF, alpha))
				layer.line(p, p + axis, 2.4, 1.2, Color(PEARL, alpha), Color(LEAF, alpha))
			prev = p
		front.star(prev, 24 * growth, Color(PEARL, alpha), t)

static func _sunbeam(back: Batch, front: Batch, foot: Vector3, t: float, alpha: float) -> void:
	var ray := smoothstep(0, 0.16, t)
	var crown := foot + UP * (225 + 25 * (1 - ray) + 10 * t)
	var lit := Color(PEARL, alpha)
	for j in range(-3, 4):
		var start := crown + Vector3(j * 6, 0, -50)
		var end := foot + Vector3(j * 21, 0, -50)
		back.line(start, end, 9, 24, Color(SUN, 0.65 * alpha), Color(AMBER, 0.05 * alpha))
		back.line(start, end, 3, 1, lit, Color(SUN, alpha * 0.28))
		front.star(end, (6 + 5 * sin(12 * t + j)) * ray, lit, 0.14)
	back.glow(crown, 86, Color(AMBER, alpha))
	for j in 16:
		var a := TAU * j / 16.0 + t * 0.65
		var dir := Vector3(cos(a), sin(a), cos(a * 2) * 0.28)
		var length := ray * (45 + 17 * cos(j * PI))
		back.line(crown, crown + dir * length, 6, 1, lit, Color(SUN, alpha * 0.64))
	back.star(crown, 51 * ray, lit)
	back.glow(crown, 20, lit)

static func _sanctuary(back: Batch, front: Batch, foot: Vector3, t: float, alpha: float) -> void:
	# A translucent vault rises from the ring. Keep the front panes clear at eye level.
	var height := 208 * (0.2 + 0.8 * smoothstep(0, 0.28, t))
	var radius := 106 + 6 * sin(5 * t)
	var crown := foot + UP * height
	var light := Color(PEARL, alpha)
	back.glow(crown, 104, Color(SUN, alpha * 0.9))
	for j in 24:
		var a := TAU * j / 24.0
		var b := TAU * (j + 1) / 24.0
		var layer := front if j < 12 else back
		var p := foot + _orbit(a, radius)
		var q := foot + _orbit(b, radius)
		layer.line(p, q, 10, 10, Color(AMBER, alpha), Color(SUN, alpha))
		layer.line(p, q, 4, 4, light, light)
		for k in range(1, 9):
			var arc := PI * k / 16.0
			var end := foot + UP * height * sin(arc)
			var r := end + _orbit(a, radius * cos(arc))
			var s := end + _orbit(b, radius * cos(arc))
			var glint := pow(cos(a + 2 * t), 8)
			var pane := Color(SUN, alpha * (0.08 + 0.28 * glint + 0.28 * pow(cos(a), 8)))
			layer.quad(p, q, s, r, pane, pane, pane, pane)
			if j % 4 == 0:
				layer.line(p, r, 3, 2, Color(SUN, alpha * 0.48), Color(PEARL, alpha * 0.42))
			if k == 6 and j % 2 == 0: layer.star(r, 14, light, t)
			p = r
			q = s
	front.star(crown, 39, light, t * 0.38)

static func _mist(back: Batch, front: Batch, foot: Vector3, t: float, alpha: float) -> void:
	for i in 22:
		var u := fmod(i * 0.43 + t * 0.68, 1.0)
		var a := 2.4 * i + t * 2.6
		var p := foot + _orbit(a, 42 + u * 54) + UP * (148 * u)
		var layer := front if p.z > 0 and (u < 0.3 or absf(p.x - foot.x) > 42) else back
		var density := sin(PI * u) * alpha
		layer.glow(p, 72 * u + 34, Color(JADE, density * 0.55), 0.69)
		layer.glow(p, 36, Color(AQUA, density * 0.32))
		if i % 2 == 0:
			layer.glow(p, 10, Color(PEARL, density))
			layer.star(p, 8, Color(AQUA, density), a)
	var drop := foot + UP * (225 - 36 * smoothstep(0.6, 1.57, t))
	back.glow(drop, 64, Color(JADE, alpha))
	back.shard(drop - UP * 21, drop + UP * 37, 21, Color(AQUA, alpha), t * 3)
	back.star(drop + Vector3(-10, 2, 18), 13, Color(PEARL, alpha), -0.2)

static func _anthem(back: Batch, front: Batch, foot: Vector3, t: float, alpha: float) -> void:
	# A wrapping stave at the feet, double rising chevrons and a gold quaver.
	var lift := smoothstep(0, 0.55, t)
	var light := Color(PEARL, alpha)
	var gold := Color(SUN, alpha)
	for j in 20:
		var a := TAU * j / 20.0
		var b := TAU * (j + 1) / 20.0
		var layer := front if j < 10 else back
		var p := foot + _orbit(a, 67) + UP * (10 + 11 * sin(a + t * 5))
		var q := foot + _orbit(b, 67) + UP * (10 + 11 * sin(b + t * 5))
		for k in 3:
			var offset := UP * 7 * k
			layer.line(p + offset, q + offset, 2.5, 2.5, gold, light)
	var note := foot + Vector3(54, -114 - 76 * lift - 16 * t, 14)
	front.glow(note, 45, Color(AMBER, alpha))
	var top := note + Vector3(11, -36, 0)
	front.line(note + Vector3(8, 0, 0), top, 6, 5, gold, light)
	front.line(top, top + Vector3(17, 17, 0), 9, 2, light, gold)
	for j in 12:
		var a := TAU * j / 12.0
		var b := TAU * (j + 1) / 12.0
		front.tri(note, note + Vector3(11*cos(a), 7*sin(a) - 4*cos(a), 0),
			note + Vector3(11*cos(b), 7*sin(b) - 4*cos(b), 0), light, gold, gold)
	for k in 2:
		var crest := foot + UP * (167 + 24 * k + 51 * lift + t * 11)
		back.glow(crest, 58, Color(AMBER, alpha), 0.7)
		for side: float in [-1.0, 1.0]:
			var wing := crest + Vector3(32 * side, 16, -12)
			back.line(crest, wing, 16, 4, gold, Color(AMBER, alpha))
			back.line(crest, wing, 6, 2, light, gold)
