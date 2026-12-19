extends RefCounted
## The harp's first sweep travels to the party, then curls into a rising stave.
## All animation is sampled from the spell age, including the staggered chimes.
const GOLD := Color("#ffbc36")
const PEARL := Color("#fffbd5")
const MINT := Color("#76ffd4")
const JADE := Color("#0bb990")


static func render(back, front, origin: Vector2, feet: Array, age: float) -> void:
	var harp := Vector3(origin.x, origin.y, 0)
	for index in range(feet.size()):
		var point: Vector2 = feet[index]
		var foot := Vector3(point.x, point.y - 4, 0)
		var chime := 0.12 + 0.10 * index
		if age < 1.22:
			_string(back, harp, foot, age, chime)
		if age >= chime:
			_seal(back, front, foot, age - chime, index)
	_stave(back, harp, age)
	var flash := 1.0 - smoothstep(0.12, 0.94, age)
	if flash > 0.0:
		front.glow(harp, 64.0, Color(GOLD, flash * 0.78))
		front.star(harp, 38.0 * flash, Color(PEARL, flash), age * 2.1)


static func _string(back, harp: Vector3, end: Vector3, age: float, chime: float) -> void:
	var reach := minf(1.0, age / chime)
	var alpha := 1.0 - smoothstep(chime + 0.14, 1.22, age)
	var rim := Color(GOLD, alpha * 0.65)
	var core := Color(PEARL, alpha)
	var prev := harp
	for i in range(1, 17):
		var u := i / 16.0 * reach
		var p := harp.lerp(end, u)
		var phase := u * TAU - age * 6.0
		p += Vector3(22.0 * sin(phase), -43.0 - 14.0 * cos(phase), 32.0 * cos(phase)) * sin(PI * u)
		back.line(prev, p, 8.0, 8.0, rim, rim)
		back.line(prev, p, 3.0, 3.0, core, core)
		prev = p
	if reach < 1.0:
		back.glow(prev, 32.0, GOLD)
		back.star(prev, 24.0, PEARL, age)


static func _seal(back, front, foot: Vector3, t: float, index: int) -> void:
	# Place the near and far halves in separate passes so the seal wraps the boots.
	var alpha := 1.0 - smoothstep(1.05, 2.0, t)
	if alpha <= 0.0: return
	var pulse := exp(-t * 6.0)
	var radius := 63.0 * (0.42 + 0.58 * smoothstep(0.0, 0.19, t) + 0.22 * pulse)
	var phase := index * 2.4 + t * 1.48
	var light := Color(PEARL, alpha)
	var rim := Color(MINT, alpha)
	back.glow(foot, radius * 1.75, Color(JADE, alpha * 0.93), 0.48)
	# Rays grow upward from the ring with a softer, widening crown.
	var height := (235.0 + 110.0 * pulse) * smoothstep(0.0, 0.28, t)
	for i in range(-4, 5):
		var wave := 0.5 + 0.5 * sin(i * 3.6 + phase * 3.0)
		var base := foot + Vector3(i * 13.0, 0, -8)
		var tip := base + Vector3(3.0 * i, -height * (0.68 + wave * 0.4), -8)
		var c := Color(PEARL if i % 2 else MINT, alpha * (0.35 + 0.42 * wave))
		back.line(base, tip, 15.0, 17.0, c, Color(c, 0))
		back.line(base, tip, 4.0, 1.0, light, Color(light, 0))
	var prev := Vector3(radius, 0, 0)
	for i in range(1, 33):
		var angle := TAU * i / 32.0
		var p := Vector3(cos(angle), sin(angle) * 0.32, sin(angle)) * radius
		var layer = front if i <= 16 else back
		var edge := Color(JADE, alpha * 0.82)
		layer.line(foot + prev, foot + p, 9.0, 9.0, edge, edge)
		layer.line(foot + prev, foot + p, 3.5, 3.5, light, light)
		layer.line(foot + prev * 0.82, foot + p * 0.82, 2.6, 2.6, rim, rim)
		prev = p
	for i in range(8):
		var a := phase + TAU * i / 8.0
		var p := foot + Vector3(cos(a), sin(a) * 0.32, sin(a)) * radius * 1.09
		var layer = front if p.z >= 0.0 else back
		layer.shard(p + Vector3.DOWN * 6, p + Vector3.UP * 10, 4.0, Color(GOLD, alpha), a)
		# Tiny lights lift off in a spiral. Keep the foreground ones low or off to the sides.
		var lift := fposmod(t * 0.73 + i * 0.37, 1.0)
		p.y -= lift * height
		if absf(p.x - foot.x) < 45.0 and lift > 0.13: layer = back
		var sparkle := sin(lift * PI)
		layer.star(p, 13.0 * sparkle, Color(PEARL, alpha * sparkle), 0.25 * sin(a))
	# A readable healing cross sits just above the near rim.
	var cross := foot + Vector3(0, 10 - pulse * 25.0, 65)
	front.glow(cross, radius * (0.62 + pulse), Color(MINT, 0.80 * alpha))
	for bar in [Vector3.RIGHT, Vector3.UP]:
		var v: Vector3 = bar * 12.0
		var border := Color("#056c61", alpha)
		front.line(cross - v, cross + v, 11.0, 11.0, border, border)
	for bar in [Vector3.RIGHT, Vector3.UP]:
		var v: Vector3 = bar * 12.0
		front.line(cross - v, cross + v, 6.0, 6.0, light, rim)


static func _curve(harp: Vector3, u: float, phase: float) -> Vector3:
	return harp + Vector3(148 * sin(phase) + 116 * u, -284 * u - 37 * sin(PI * u), -95 * cos(phase))


static func _stave(back, harp: Vector3, age: float) -> void:
	var alpha := smoothstep(0.06, 0.38, age) * (1.0 - smoothstep(1.45, 2.38, age))
	if alpha <= 0.0: return
	var reach := smoothstep(0.0, 1.05, age)
	var drift := 0.26 * sin(age * 3.4)
	var last := harp
	var offset := Vector3.ZERO
	for i in range(1, 45):
		var u := reach * i / 44.0
		var phase := u * TAU * 0.82 + drift * u
		var p := _curve(harp, u, phase)
		var spread := Vector3(0, 8.0, cos(phase) * 10.0) * sin(PI * u)
		var opacity := alpha * smoothstep(0.0, 0.15, u) * (1.0 - smoothstep(0.88, 1.0, u))
		var edge := Color(GOLD, opacity * 0.84)
		var core := Color(PEARL, opacity)
		back.line(last, p, 18.0, 18.0, Color(GOLD, opacity * 0.2), Color(GOLD, opacity * 0.2))
		back.line(last, p, 3.0, 3.0, core, core)
		for side in [-1.0, 1.0]:
			back.line(last + offset * side, p + spread * side, 2.0, 2.0, edge, edge)
		last = p
		offset = spread
	back.star(last, 30.0, Color(PEARL, alpha), age * 1.7)
	for i in range(5):
		var u := 0.20 + i * 0.144 + age * 0.050
		if u > reach: continue
		var phase := u * TAU * 0.82 + drift * u
		var note := _curve(harp, u, phase)
		note.y += 12 * sin(i * 1.7 + age * 4.0)
		_quaver(back, note, alpha * smoothstep(0, 0.08, reach - u), phase)


static func _quaver(back, p: Vector3, alpha: float, phase: float) -> void:
	var gold := Color(GOLD, alpha)
	var light := Color(PEARL, alpha)
	back.glow(p, 31.0, Color(GOLD, alpha * 0.67))
	var top := p + Vector3(8.0 + sin(phase) * 4.0, -34, 0)
	var flag := top + Vector3(13, 10, 0)
	var bottom := p + Vector3(7, 0, 0)
	back.line(bottom, top, 5.5, 4.0, gold, light)
	back.line(top, flag, 6.6, 7.0, light, gold)
	back.line(flag, flag + Vector3(-1, 11, 0), 7.0, 1.0, gold, light)
	var prev := p + Vector3(9.0, -3.0, 0)
	for i in range(1, 11):
		var a := TAU * i / 10.0
		var point := p + Vector3(9.0 * cos(a), 7.0 * sin(a) - 3.0 * cos(a), 0)
		back.tri(p, prev, point, light, gold, gold)
		prev = point
