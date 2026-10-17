extends RefCounted
## Shared Boss warning, Perfect Guard and enrage VFX. All clocks/anchors come from the live battle; no combat RNG.
const WolfMotion = preload("res://scripts/wolf_motion.gd")
const RED := Color("#ff354c")
const HOT := Color("#ff9b63")
const CRACK_PATHS := [
	[Vector2(0.25,0.18),Vector2(0.31,0.32),Vector2(0.27,0.41),Vector2(0.35,0.56),Vector2(0.31,0.72)],
	[Vector2(0.48,0.12),Vector2(0.44,0.28),Vector2(0.52,0.37),Vector2(0.48,0.51),Vector2(0.55,0.64)],
	[Vector2(0.70,0.22),Vector2(0.65,0.36),Vector2(0.72,0.47),Vector2(0.67,0.62),Vector2(0.73,0.80)],
	[Vector2(0.35,0.56),Vector2(0.46,0.58),Vector2(0.51,0.69)],
	[Vector2(0.52,0.37),Vector2(0.60,0.32),Vector2(0.65,0.36)]
]
var enabled := true
var reduced_motion := false
var boss_id := -1
var foot := Vector2.ZERO
var height := 150.0
var age := 0.0
var enraged := false
var burst := -1.0
var warning: Dictionary = {}
var crack_textures: Dictionary = {}
var source_images: Dictionary = {}

func clear() -> void:
	boss_id=-1; age=0; enraged=false; burst=-1.0
	warning.clear()
	# Bounded per-pose textures are reused across resets, never written to assets.

static func warning_energy(state: Dictionary, reduced: bool) -> float:
	if state.is_empty(): return 0.0
	var progress: float=state.progress
	var pulse := 0.0 if reduced else 0.12*sin(progress*TAU*4.0)
	return clampf(0.46+0.38*progress+(0.12 if state.now else 0.0)+pulse,0.32,1.0)

func sync(actor: Dictionary, world_foot: Vector2, state: Dictionary, shot: Dictionary, active: bool, reduced: bool) -> void:
	reduced_motion=reduced
	if not enabled or not active or actor.is_empty() or actor.hp<=0:
		clear()
		return
	if boss_id!=actor.id:
		clear()
		boss_id=actor.id
	foot=world_foot; height=actor.height; enraged=actor.enraged
	warning=state
	burst=float(shot.age)/float(shot.duration) if not shot.is_empty() and shot.kind=="enrage" and shot.id==boss_id else -1.0

func tick(dt: float) -> void:
	if boss_id>=0: age+=dt

func _glow(canvas: CanvasItem, points: PackedVector2Array, color: Color, strength: float, width: float=2.0) -> void:
	canvas.draw_polyline(points,Color(color,0.18*strength),width+9,false)
	canvas.draw_polyline(points,Color(color,0.44*strength),width+3,false)
	canvas.draw_polyline(points,Color(color,0.9*strength),width,false)

func _ellipse(canvas: CanvasItem, center: Vector2, radius: Vector2, strength: float, near: bool) -> void:
	var points := PackedVector2Array()
	for i in range(33):
		var angle := (0.0 if near else PI)+i*PI/32.0
		points.append(center+Vector2(cos(angle)*radius.x,sin(angle)*radius.y))
	_glow(canvas,points,RED,strength)

func draw_pass(canvas: CanvasItem, camera_x: float, near: bool) -> void:
	if boss_id<0 or not enabled: return
	var center := foot-Vector2(camera_x,0)
	if enraged:
		var pulse := 0.8 if reduced_motion else 0.8+0.12*sin(age*3.0)
		_ellipse(canvas,center+Vector2(0,-3),Vector2(121,29),pulse*0.65,near)
		# Fixed branching ground cracks; no random flicker or implied damage zone.
		for i in range(7):
			var angle := float(i)*TAU/7.0+0.25
			if (sin(angle)>=0)!=near: continue
			var direction := Vector2(cos(angle),sin(angle)*0.28)
			var normal := Vector2(-direction.y,direction.x*0.23)
			var points := PackedVector2Array([center+direction*25,center+direction*53+normal*12,center+direction*83-normal*9,center+direction*127+normal*6])
			_glow(canvas,points,RED,pulse*0.8,1.6)
			_glow(canvas,PackedVector2Array([points[2],points[2]+direction*18+normal*30]),HOT,pulse*0.42,1.0)
		if not near:
			# A few curved tongues of energy frame the body rather than cover it.
			var haze := PackedVector2Array()
			for j in range(33):
				var angle := j*TAU/32.0
				haze.append(center+Vector2(cos(angle)*height*0.76,-height*0.54+sin(angle)*height*0.64))
			canvas.draw_colored_polygon(haze,Color(RED,0.09*pulse))
			for i in range(7):
				var side := -1.0 if i%2==0 else 1.0
				var travel := 0.0 if reduced_motion else fmod(age*0.38+i*0.17,1.0)
				var points := PackedVector2Array()
				for j in range(12):
					var f := float(j)/11.0
					var x := side*(height*0.36+i*5+sin(f*TAU+travel*2.0)*11)
					points.append(center+Vector2(x,-height*(0.12+f*(0.88+i%3*0.12))))
				var flame := PackedVector2Array(points)
				for j in range(points.size()-1,-1,-1):
					var width := 9.0*sin(float(j)/float(points.size()-1)*PI)
					flame.append(points[j]+Vector2(-side*width,0))
				canvas.draw_colored_polygon(flame,Color(RED,pulse*0.16))
				_glow(canvas,points,RED,pulse*(0.65+i%3*0.10),2.3)
			if not reduced_motion:
				for i in range(8):
					var t := fmod(age*0.5+i*0.137,1.0)
					var point := center+Vector2((i%2*2-1)*(65+i*5),-height*(0.1+t))
					canvas.draw_rect(Rect2(point,Vector2(2,5)),Color(HOT,(1.0-t)*0.7))
		if burst>=0:
			var expansion := 105.0 if reduced_motion else lerpf(38.0,165.0,burst)
			_ellipse(canvas,center,Vector2(expansion,expansion*0.25),(1.0-burst)*0.9,near)
	if not near and not warning.is_empty() and not reduced_motion:
		var progress: float=warning.progress
		for i in range(3):
			var points := PackedVector2Array()
			for j in range(25):
				var f := float(j)/24.0
				points.append(center+Vector2(-118*f+18,-12-sin(f*PI)*(height*(0.42+i*0.14))-f*26+sin(progress*PI)*i*4))
			_glow(canvas,points,Color("#ffad4a"),warning.energy*(0.88+i*0.12),2.5)

func draw_hud(canvas: CanvasItem, rect: Rect2) -> void:
	if not enabled or not enraged: return
	var strength := 0.75 if reduced_motion else 0.75+0.1*sin(age*3.0)
	canvas.draw_rect(rect.grow(4),Color(RED,0.12*strength),false,8)
	canvas.draw_rect(rect,Color(RED,0.85*strength),false,2)
	for side in [-1.0,1.0]:
		var x: float=rect.get_center().x+side*rect.size.x*0.5
		var points := PackedVector2Array([Vector2(x+side*4,rect.position.y+9),Vector2(x+side*10,rect.position.y+22),Vector2(x+side*5,rect.get_center().y),Vector2(x+side*11,rect.end.y-19),Vector2(x+side*3,rect.end.y-7)])
		_glow(canvas,points,HOT,strength,2)

func _crack_texture(data: Dictionary) -> Texture2D:
	var key := "%s:%s" % [data.texture.resource_path,data.region]
	if crack_textures.has(key): return crack_textures[key]
	if not source_images.has(data.texture.resource_path):
		var source: Image=data.texture.get_image()
		if source.is_compressed(): source.decompress()
		source_images[data.texture.resource_path]=source
	var source: Image=source_images[data.texture.resource_path]
	var size := Vector2i(data.region.size)
	var region := Vector2i(data.region.position)
	var image := Image.create(size.x,size.y,false,Image.FORMAT_RGBA8)
	# Rasterize thin deterministic cracks, clipped to this exact pose's alpha.
	for path in CRACK_PATHS:
		for i in range(path.size()-1):
			var a: Vector2=path[i]*Vector2(size)
			var b: Vector2=path[i+1]*Vector2(size)
			var steps := ceili(a.distance_to(b)*1.5)
			for step in range(steps+1):
				var point := Vector2i(a.lerp(b,float(step)/maxi(1,steps)))
				for dy in range(-2,3):
					for dx in range(-2,3):
						var p := point+Vector2i(dx,dy)
						if p.x<0 or p.y<0 or p.x>=size.x or p.y>=size.y: continue
						var alpha := source.get_pixelv(p+region).a
						if alpha<0.1: continue
						var distance := Vector2(dx,dy).length()
						var color := Color("#ffd09c",alpha*0.92) if distance<0.8 else Color(RED,alpha*(0.68 if distance<1.5 else 0.19))
						if color.a>image.get_pixelv(p).a: image.set_pixelv(p,color)
	var texture := ImageTexture.create_from_image(image)
	crack_textures[key]=texture
	return texture

func draw_body(canvas: CanvasItem, data: Dictionary, scale_factor: float, bend: float=0.0) -> void:
	if not enabled or not enraged: return
	var strength := 0.78 if reduced_motion else 0.78+0.12*sin(age*3.0)
	# Sample the same lattice as the wolf so alpha-clipped cracks follow its neck.
	var overlay := data.duplicate()
	overlay.texture=_crack_texture(data)
	overlay.region=Rect2(Vector2.ZERO,data.region.size)
	WolfMotion.draw_body(canvas,overlay,float(data.base_height)*scale_factor,Color(1,1,1,strength),bend)
