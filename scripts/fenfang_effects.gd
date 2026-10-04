extends RefCounted
## Fenfang-only drawing accents. No particles, RNG, combat mutation or extra clocks.
## Live warning geometry samples the existing windup; impact events use simulation time.
const MAX_EVENTS := 2
const GUARD_TIME := 0.58
const VfxAssets = preload("res://scripts/vfx_assets.gd")
const EMBER := Color("#ff3d35")
const CRIMSON := Color("#b6173e")
const AMBER := Color("#ffae45")
const GOLD := Color("#ffd66c")
const CORE := Color("#fff4c5")
var events: Array[Dictionary] = []
var reduced_motion := false

func clear() -> void:
	events.clear()

static func is_fenfang(unit: Dictionary) -> bool:
	return not unit.is_empty() and unit.get("boss",false) and unit.get("skin",unit.get("kind","")) in ["wolf","fenfang"]

static func warning_state(unit: Dictionary, reduced: bool) -> Dictionary:
	if not is_fenfang(unit) or unit.hp<=0 or unit.state!="special" or unit.released: return {}
	var wind: float=clampf(float(unit.anim)/maxf(0.01,float(unit.windup)),0.0,1.0)
	return {"wind":wind,"radius":clampf(float(unit.height)*1.05,144.0,180.0),
		"alpha":lerpf(0.60,1.0,wind),"phase":0.0 if reduced else floorf(float(unit.anim)*12.0)/12.0,
		"move":unit.move_key}

func guard_impact(unit: Dictionary, shield_anchor: Vector2, enemy_foot: Vector2) -> void:
	if not is_fenfang(unit) or unit.hp<=0: return
	if events.size()>=MAX_EVENTS: events.pop_front()
	events.append({"anchor":shield_anchor,"foot":enemy_foot,"age":0.0,"duration":GUARD_TIME,
		"radius":clampf(float(unit.height)*0.9,118.0,172.0)})

func tick(dt: float) -> void:
	for i in range(events.size()-1,-1,-1):
		events[i].age+=dt
		if events[i].age>=events[i].duration: events.remove_at(i)

func _snap(point: Vector2) -> Vector2:
	return point.snapped(Vector2(2,2))

func _line(canvas: CanvasItem, points: PackedVector2Array, color: Color, width: float=2.0) -> void:
	var pixels := PackedVector2Array()
	for point in points: pixels.append(_snap(point))
	canvas.draw_polyline(pixels,color,width,false)

func _ellipse(canvas: CanvasItem, center: Vector2, radius: Vector2, color: Color, width: float=2.0, start: float=0.0, finish: float=TAU) -> void:
	var points := PackedVector2Array()
	for i in range(49):
		var angle := lerpf(start,finish,float(i)/48.0)
		points.append(center+Vector2(cos(angle)*radius.x,sin(angle)*radius.y))
	_line(canvas,points,color,width)

func _diamond(canvas: CanvasItem, center: Vector2, size: Vector2, color: Color) -> void:
	canvas.draw_colored_polygon(PackedVector2Array([_snap(center-Vector2(size.x,0)),_snap(center-Vector2(0,size.y)),
		_snap(center+Vector2(size.x,0)),_snap(center+Vector2(0,size.y))]),color)

func _rune(canvas: CanvasItem, point: Vector2, angle: float, index: int, color: Color) -> void:
	var radial := Vector2(cos(angle),sin(angle)*0.27)
	var across := Vector2(-sin(angle),cos(angle)*0.27)
	_line(canvas,PackedVector2Array([point-radial*8.0,point+radial*8.0]),color)
	if index%3==0:
		_line(canvas,PackedVector2Array([point-radial*5.0-across*5.0,point+across*5.0,point+radial*5.0-across*5.0]),color)
	elif index%3==1:
		_line(canvas,PackedVector2Array([point-radial*4.0-across*5.0,point+radial*4.0-across*5.0,point+radial*4.0+across*5.0,point-radial*4.0+across*5.0]),color)
	else:
		_line(canvas,PackedVector2Array([point-radial*6.0-across*5.0,point+radial*6.0+across*5.0]),color)
		_line(canvas,PackedVector2Array([point-radial*6.0+across*5.0,point+radial*6.0-across*5.0]),color)

func _warning(canvas: CanvasItem, foot: Vector2, warning: Dictionary, height: float, front: bool) -> void:
	var center := foot+Vector2(0,-3)
	var radius: float=warning.radius
	var alpha: float=warning.alpha
	var start := 0.0 if front else PI
	var finish := PI if front else TAU
	_ellipse(canvas,center,Vector2(radius, radius*0.27),Color(EMBER,0.38*alpha),11.0,start,finish)
	_ellipse(canvas,center,Vector2(radius, radius*0.27),Color(AMBER,alpha),3.0,start,finish)
	_ellipse(canvas,center,Vector2(radius*0.85, radius*0.23),Color(EMBER,alpha),4.0,start,finish)
	_ellipse(canvas,center,Vector2(radius*0.85, radius*0.23),Color(AMBER,0.50*alpha),2.0,start,finish)
	_ellipse(canvas,center,Vector2(radius*0.56, radius*0.15),Color(AMBER,0.46*alpha),2.0,start,finish)
	# The positions stay fixed. Brightness conveys the actual countdown, not a new timer.
	for i in range(12):
		var angle := float(i)*TAU/12.0
		if (sin(angle)>=0.0)!=front: continue
		var point := center+Vector2(cos(angle)*radius*0.925,sin(angle)*radius*0.25)
		_rune(canvas,point,angle,i,Color(AMBER,alpha))
		if not front:
			_line(canvas,PackedVector2Array([center+Vector2(cos(angle)*radius*0.6,sin(angle)*radius*0.16),
				center+Vector2(cos(angle)*radius*0.78,sin(angle)*radius*0.21)]),Color(EMBER,0.44*alpha))
	if front or reduced_motion: return
	# Three curved windup sweeps surround the shoulders while keeping the face clear.
	if warning.move in ["slam","pounce","rend"]:
		for band in range(3):
			var points := PackedVector2Array()
			for j in range(19):
				var t := float(j)/18.0
				points.append(center+Vector2(lerpf(-radius*0.9,radius*0.87,t),
					-sin(t*PI)*(height*(0.94+band*0.18))*(0.82+0.18*float(warning.wind))))
			_line(canvas,points,Color(CRIMSON,alpha*0.36),9.0)
			_line(canvas,points,Color(EMBER,alpha*0.96),4.0)
			_line(canvas,points,Color(AMBER,alpha*(0.88 if band==1 else 0.62)),2.0)
	for i in range(7):
		var angle := PI+float(i)*PI/6.0
		var base := center+Vector2(cos(angle)*radius*0.91,sin(angle)*radius*0.25)
		var rise := 14.0+float(i%3)*9.0+float(warning.wind)*30.0
		_line(canvas,PackedVector2Array([base,base-Vector2(0,rise)]),Color(EMBER,0.46*alpha))
		_diamond(canvas,base-Vector2(0,rise),Vector2(3,4),Color(AMBER,0.74*alpha))

func _cracks(canvas: CanvasItem, foot: Vector2, radius: float, alpha: float, front: bool) -> void:
	for i in range(8):
		var angle := float(i)*TAU/8.0+0.18
		if (sin(angle)>=0.0)!=front: continue
		var radial := Vector2(cos(angle),sin(angle)*0.3)
		var side := Vector2(-sin(angle),cos(angle)*0.3)
		var points := PackedVector2Array([foot+radial*radius*0.2,foot+radial*radius*0.43+side*8.0,
			foot+radial*radius*0.64-side*7.0,foot+radial*radius*(0.88+float(i%3)*0.06)])
		_line(canvas,points,Color(CRIMSON,0.42*alpha),9.0)
		_line(canvas,points,Color(EMBER,0.96*alpha),4.0)
		_line(canvas,points,Color(AMBER,0.45*alpha),2.0)
		_line(canvas,PackedVector2Array([points[1],points[1]+radial*radius*0.16+side*16.0]),Color(AMBER,0.62*alpha))
		_line(canvas,PackedVector2Array([points[2],points[2]+radial*radius*0.12-side*15.0]),Color(EMBER,0.7*alpha))

static func aura_frame(time: float) -> int:
	var data: Dictionary=VfxAssets.DATA.fenfang_enrage
	return int(floorf(maxf(0.0,time)*float(data.fps)))%data.frames.size()

func _aura(canvas: CanvasItem, foot: Vector2, height: float, time: float, burst: float) -> void:
	var data: Dictionary=VfxAssets.DATA.fenfang_enrage
	var box: Array=data.frames[aura_frame(time)]
	var region := Rect2(box[0],box[1],box[2],box[3])
	var origin := Vector2(data.origin[0],data.origin[1])
	var size_scale := Vector2(height/157.0,height/157.0*1.5)
	# The generated corona surrounds the body; its transparent centre keeps the face clear.
	canvas.draw_texture_rect_region(VfxAssets.TEXTURES.fenfang_enrage,
		Rect2(_snap(foot-origin*size_scale),region.size*size_scale),region,Color(1,1,1,0.80+0.06*burst))

func _enrage(canvas: CanvasItem, foot: Vector2, height: float, time: float, burst: float, front: bool) -> void:
	var radius := clampf(height*0.85,115.0,170.0)
	var phase := 0.0 if reduced_motion else floorf(time*10.0)/10.0
	var alpha := 0.58 if reduced_motion else 0.74+0.08*sin(phase*2.2)
	_cracks(canvas,foot+Vector2(0,3),radius,alpha,front)
	_ellipse(canvas,foot,Vector2(radius*0.93,radius*0.24),Color(EMBER,0.38*alpha),2.0,0.0 if front else PI,PI if front else TAU)
	if front:
		if reduced_motion: return
		for i in range(5):
			var rise := fmod(phase*0.46+float(i)*0.23,1.0)
			var point := foot+Vector2(-radius*0.67+float(i)*radius*0.34,8.0-rise*height*0.43)
			_diamond(canvas,point,Vector2(2,4),Color(AMBER,(1.0-rise)*0.76))
		return
	# A quiet outline is retained for Reduce Motion; the large rising flames are removed.
	if reduced_motion:
		_line(canvas,PackedVector2Array([foot+Vector2(-radius*0.8,-4),foot+Vector2(-radius*0.88,-height*0.36),
			foot+Vector2(-radius*0.65,-height*0.57)]),Color(EMBER,0.36),3.0)
		_line(canvas,PackedVector2Array([foot+Vector2(radius*0.72,-4),foot+Vector2(radius*0.8,-height*0.43),
			foot+Vector2(radius*0.63,-height*0.69)]),Color(EMBER,0.36),3.0)
		return
	_aura(canvas,foot,height,time,burst)
	# Fixed, angular bolts at the outside avoid washing out the wolf's eyes and silhouette.
	for side in [-1.0,1.0]:
		var points := PackedVector2Array([foot+Vector2(side*radius*0.8,-height*0.12),
			foot+Vector2(side*radius*0.96,-height*0.43),foot+Vector2(side*radius*0.83,-height*0.50),
			foot+Vector2(side*radius*1.01,-height*0.76),foot+Vector2(side*radius*0.92,-height*0.9)])
		_line(canvas,points,Color(CRIMSON,0.13),7.0)
		_line(canvas,points,Color(EMBER,0.66*alpha),2.0)

func draw_boss(canvas: CanvasItem, unit: Dictionary, foot: Vector2, time: float, shot: Dictionary, front: bool) -> void:
	if not is_fenfang(unit) or unit.hp<=0 or foot.x< -220.0 or foot.x>1084.0: return
	var burst := 0.0
	if shot.get("kind","")=="enrage":
		burst=sin(clampf(float(shot.age)/float(shot.duration),0,1)*PI)
	if unit.enraged: _enrage(canvas,foot,float(unit.height),time,burst,front)
	var warning := warning_state(unit,reduced_motion)
	# A phase-change shot never invents or obscures an active reaction countdown.
	if not warning.is_empty() and shot.get("kind","") not in ["intro","enrage"]:
		_warning(canvas,foot,warning,float(unit.height),front)

func _guard(canvas: CanvasItem, event: Dictionary, camera_x: float, front: bool) -> void:
	var t: float=event.age/event.duration
	var fade := clampf((1.0-t)/0.64,0.0,1.0)
	var anchor: Vector2=event.anchor-Vector2(camera_x,0)
	var foot: Vector2=event.foot-Vector2(camera_x,0)
	var expansion := 1.0 if reduced_motion else 0.75+0.34*t
	var radius: float=event.radius*expansion
	_ellipse(canvas,foot+Vector2(0,-2),Vector2(radius,radius*0.25),Color(AMBER,0.18*fade),7.0,0.0 if front else PI,PI if front else TAU)
	_ellipse(canvas,foot+Vector2(0,-2),Vector2(radius,radius*0.25),Color(GOLD,0.72*fade),2.0,0.0 if front else PI,PI if front else TAU)
	if not front:
		_ellipse(canvas,anchor,Vector2(31,69),Color(GOLD,0.16*fade),10.0)
		if reduced_motion: return
		for i in range(6):
			var side := -1.0 if i%2 else 1.0
			var point := foot+Vector2(side*(radius*0.42+float(i/2)*17.0+t*24.0),-sin(t*PI)*(16.0+float(i%3)*9.0))
			_diamond(canvas,point,Vector2(4+float(i%2)*2,3+float(i%3)),Color("#55424a",0.8*fade))
			_line(canvas,PackedVector2Array([point+Vector2(-3,-3),point+Vector2(2,-4)]),Color(GOLD,0.48*fade))
		return
	# A narrow golden shield complements the existing 3D guard at the true contact point.
	_ellipse(canvas,anchor,Vector2(32,70),Color(AMBER,0.20*fade),8.0)
	_ellipse(canvas,anchor,Vector2(31,69),Color(GOLD,0.94*fade),3.0)
	_ellipse(canvas,anchor,Vector2(25,61),Color(CORE,0.66*fade),2.0)
	for row in range(-3,4):
		for column in range(-1,2):
			var center := anchor+Vector2(float(column)*15.0+float(abs(row)%2)*7.0,float(row)*16.0)
			if pow((center.x-anchor.x)/24.0,2)+pow((center.y-anchor.y)/58.0,2)>0.82: continue
			var hexagon := PackedVector2Array()
			for corner in range(7):
				var angle := float(corner)*TAU/6.0
				hexagon.append(center+Vector2(cos(angle)*8.0,sin(angle)*9.0))
			_line(canvas,hexagon,Color(GOLD,0.46*fade))
	if reduced_motion: return
	var origin := anchor+Vector2(28,-2)
	var force := clampf(1.0-t*1.8,0.0,1.0)
	_diamond(canvas,origin,Vector2(9,17),Color(CORE,0.74*force))
	# Gold rays fan toward the attacking wolf, with a bounded 105 px reach.
	for i in range(11):
		var angle := lerpf(-1.27,1.27,float(i)/10.0)
		var direction := Vector2.from_angle(angle)
		var length := 42.0+float((i*7)%5)*12.0
		var travel := t*25.0
		var start := origin+direction*(12.0+travel)
		var end := origin+direction*(length+travel)
		_line(canvas,PackedVector2Array([start,end]),Color(AMBER,0.18*fade),6.0)
		_line(canvas,PackedVector2Array([start,end]),Color(GOLD,0.80*fade),2.0)
		_diamond(canvas,end,Vector2(2,3),Color(CORE,0.74*fade))

func draw_pass(canvas: CanvasItem, camera_x: float, front: bool) -> void:
	for event in events: _guard(canvas,event,camera_x,front)
