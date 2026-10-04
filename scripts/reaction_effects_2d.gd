extends RefCounted
## Stage 1 lightweight world-space particles and real movement snapshots.
## All timing comes from battle simulation, never from autonomous particle nodes.
const MAX_EVENTS := 12
const MAX_GHOSTS := 3
const WIND := Color("#b9eef0")
var events: Array[Dictionary]=[]
var reduced_motion := false
var last_guard_key := ""

func clear() -> void:
	events.clear()
	last_guard_key=""

func perfect_guard(boss_id: int, threat_id: int, contact: Vector2, foot: Vector2) -> void:
	var key := "%d:%d" % [boss_id,threat_id]
	if key==last_guard_key: return
	last_guard_key=key
	_push({"kind":"perfect_guard","anchor":contact,"foot":foot,"age":0.0,"duration":0.48})

func clear_boss_guard() -> void:
	for i in range(events.size()-1,-1,-1):
		if events[i].kind=="perfect_guard": events.remove_at(i)
	last_guard_key=""

func _push(event: Dictionary) -> void:
	if events.size()>=MAX_EVENTS: events.pop_front()
	events.append(event)

func sidestep(id: int, foot: Vector2, height: float) -> void:
	_push({"kind":"sidestep","id":id,"anchor":foot,"current":foot,"height":height,
		"age":0.0,"duration":0.5,"sample_age":-1.0,"ghosts":[]})

func miss(point: Vector2, direction: float) -> void:
	_push({"kind":"miss","anchor":point,"direction":direction,"age":0.0,"duration":0.34})

func landing(foot: Vector2, height: float, body_width: float=0.0) -> void:
	_push({"kind":"landing","anchor":foot,"radius":clampf(maxf(height*0.23,body_width*0.42),28,84),"age":0.0,"duration":0.48})

func sample_actor(id: int, foot: Vector2, sprite: Dictionary, height: float, motion: Dictionary) -> void:
	for event in events:
		if event.kind!="sidestep" or event.id!=id: continue
		event.current=foot
		# Capture the actual outgoing positions, not a repeated displaced current frame.
		if reduced_motion or event.age>0.21 or event.age-event.sample_age<0.045: return
		if not event.ghosts.is_empty() and event.ghosts.back().foot.distance_to(foot)<5: return
		event.sample_age=event.age
		if event.ghosts.size()>=MAX_GHOSTS: event.ghosts.pop_front()
		event.ghosts.append({"foot":foot,"data":sprite,"size_scale":height/sprite.base_height,
			"angle":motion.angle,"scale":motion.scale,"age":0.0})
		return

func cancel_sidestep(id: int) -> void:
	for i in range(events.size()-1,-1,-1):
		if events[i].kind=="sidestep" and events[i].id==id: events.remove_at(i)

func tick(dt: float) -> void:
	for i in range(events.size()-1,-1,-1):
		var event: Dictionary=events[i]
		event.age+=dt
		if event.kind=="sidestep":
			if reduced_motion: event.ghosts.clear()
			for j in range(event.ghosts.size()-1,-1,-1):
				event.ghosts[j].age+=dt
				if event.ghosts[j].age>=0.18: event.ghosts.remove_at(j)
		if event.age>=event.duration: events.remove_at(i)

func _ellipse(canvas: CanvasItem, center: Vector2, radius: Vector2, color: Color, width: float, start: float=0.0, finish: float=TAU) -> void:
	var points := PackedVector2Array()
	for i in range(33):
		var a := lerpf(start,finish,float(i)/32.0)
		points.append(center+Vector2(cos(a)*radius.x,sin(a)*radius.y))
	canvas.draw_polyline(points,color,width,true)

func _wind(canvas: CanvasItem, event: Dictionary, camera_x: float) -> void:
	var t: float=event.age/event.duration
	var fade := clampf((1.0-t)/0.55,0,1)
	var current: Vector2=event.current-Vector2(camera_x,0)
	var origin: Vector2=event.anchor-Vector2(camera_x,0)
	if reduced_motion:
		_ellipse(canvas,current+Vector2(0,-3),Vector2(25,6),Color(WIND,0.35*fade),1.5)
		return
	for ghost in event.ghosts:
		var data: Dictionary=ghost.data
		var alpha: float=0.28*(1.0-ghost.age/0.18)*fade
		canvas.draw_set_transform(ghost.foot-Vector2(camera_x,0),ghost.angle,ghost.scale)
		canvas.draw_texture_rect_region(data.texture,Rect2(-data.pivot*ghost.size_scale,data.region.size*ghost.size_scale),data.region,Color(0.62,0.9,1,alpha))
		canvas.draw_set_transform(Vector2.ZERO)
	if current.distance_to(origin)<7: return
	# Two slim wind curves trace the vacated space at ankle/waist height.
	for band in range(2):
		var points := PackedVector2Array()
		for i in range(13):
			var f := float(i)/12.0
			var point := current.lerp(origin,f)
			point.y-=event.height*(0.16+band*0.25)+sin(f*PI)*9.0
			points.append(point)
		canvas.draw_polyline(points,Color(WIND,0.68*fade),2.5,true)

func _miss(canvas: CanvasItem, event: Dictionary, camera_x: float) -> void:
	var t: float=event.age/event.duration
	var center: Vector2=event.anchor-Vector2(camera_x,0)
	var fade := 1.0-t
	var travel := 0.0 if reduced_motion else 25.0*t
	for i in range(2):
		var points := PackedVector2Array()
		for j in range(15):
			var f := float(j)/14.0
			points.append(center+Vector2(event.direction*(f*62-20+travel),-sin(f*PI)*16+i*9))
		canvas.draw_polyline(points,Color("#e6e1d2",fade*0.8),2.5,true)

func _landing(canvas: CanvasItem, event: Dictionary, camera_x: float, front: bool) -> void:
	var t: float=event.age/event.duration
	var fade := 1.0-t
	var center: Vector2=event.anchor-Vector2(camera_x,0)
	var expansion := 1.0 if reduced_motion else 0.55+t*0.8
	# The lower half remains visible in front of wide fallen sprites.
	_ellipse(canvas,center+Vector2(0,-2),Vector2(event.radius*expansion,8*expansion),Color("#e0cfb0",0.48*fade),2.0,0.0 if front else PI,PI if front else TAU)
	if not front:
		if reduced_motion: return
		for i in range(6):
			var direction := -1.0 if i%2 else 1.0
			var drift := Vector2(direction*(event.radius*(0.55+i*0.12)+t*25),-3-t*(6+i%3*3))
			var radius := 4.0+sin(t*PI)*(3+i%3)
			var points := PackedVector2Array()
			for j in range(7):
				var a := float(j)*TAU/6
				points.append(center+drift+Vector2(cos(a)*radius,sin(a)*radius*0.6))
			canvas.draw_colored_polygon(points,Color("#bfae8f",0.36*fade))
	elif not reduced_motion:
		for i in range(4):
			var side := -1.0 if i%2 else 1.0
			var point := center+Vector2(side*(event.radius*(0.55+i*0.14)+t*24),-sin(t*PI)*(12+i%2*8))
			var size := 2.0+float(i%2)
			canvas.draw_colored_polygon(PackedVector2Array([point+Vector2(-size,0),point+Vector2(0,-size*0.8),point+Vector2(size,1),point+Vector2(0,size)]),Color("#b8ada0",fade*0.7))

func _perfect_guard(canvas: CanvasItem, event: Dictionary, camera_x: float, front: bool) -> void:
	var t: float=event.age/event.duration
	var foot: Vector2=event.foot-Vector2(camera_x,0)
	var contact: Vector2=event.anchor-Vector2(camera_x,0)
	var fade := 1.0-t
	var expansion := 72.0 if reduced_motion else 30.0+130.0*sqrt(t)
	_ellipse(canvas,foot+Vector2(0,-2),Vector2(expansion,expansion*0.22),Color("#ffc45c",fade*0.18),9.0,0.0 if front else PI,PI if front else TAU)
	_ellipse(canvas,foot+Vector2(0,-2),Vector2(expansion,expansion*0.22),Color("#ffdc86",fade*0.8),2.4,0.0 if front else PI,PI if front else TAU)
	if not front: return
	if reduced_motion:
		canvas.draw_circle(contact,5,Color("#fff0b9",fade*0.65))
		return
	var spark_fade := maxf(0.0,1.0-event.age/0.27)
	canvas.draw_circle(contact,27*spark_fade,Color("#ffcd64",0.22*spark_fade))
	canvas.draw_circle(contact,12*spark_fade,Color("#ffe89a",0.6*spark_fade))
	canvas.draw_circle(contact,7*spark_fade,Color("#fffbe1",spark_fade))
	for i in range(12):
		var angle := float(i)*TAU/12.0-0.12
		var direction := Vector2.from_angle(angle)
		var distance: float=event.age*(160.0+i%3*28.0)
		var a: Vector2=contact+direction*(4+distance)
		var end: Vector2=a+direction*(19.0+i%3*7.0)*spark_fade
		canvas.draw_line(a,end,Color("#ffc95c",spark_fade*0.25),6,false)
		canvas.draw_line(a,end,Color("#fff0bd",spark_fade),2,false)
	for i in range(5):
		var side := -1.0 if i%2==0 else 1.0
		var point := foot+Vector2(side*(22.0+i*15.0+t*38.0),-sin(t*PI)*(14+i%3*7))
		canvas.draw_rect(Rect2(point,Vector2(3+i%2,3)),Color("#cfb998",fade*0.65))

func draw_pass(canvas: CanvasItem, camera_x: float, front: bool) -> void:
	for event in events:
		match event.kind:
			"sidestep":
				if not front: _wind(canvas,event,camera_x)
			"miss":
				if not front: _miss(canvas,event,camera_x)
			"landing": _landing(canvas,event,camera_x,front)
			"perfect_guard": _perfect_guard(canvas,event,camera_x,front)
