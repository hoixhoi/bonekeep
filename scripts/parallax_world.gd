extends RefCounted
## Independent camera-driven scenery. Ratios are relative to the fighting lane.
## Mirrored repeats share identical edge pixels and do not expose tile gaps.

const Env = preload("res://scripts/environment_assets.gd")
const SKY = Env.WINDRIDGE["sky"]
const MOUNTAINS = Env.WINDRIDGE["mountains"]
const CASTLE = Env.WINDRIDGE["castle"]
const WOODLAND = Env.WINDRIDGE["woodland"]
const ROAD = Env.WINDRIDGE["road"]
const FOREGROUND = Env.WINDRIDGE["foreground"]
const CAVE_BACKDROPS = [Env.CRYSTAL_CAVERNS["cavern"], Env.CRYSTAL_CAVERNS["fungal"], Env.CRYSTAL_CAVERNS["sanctum"], Env.CRYSTAL_CAVERNS["chasm"], Env.CRYSTAL_CAVERNS["ruins"], Env.CRYSTAL_CAVERNS["heart"]]
const CAVE_NEAR_TINTS = [Color.WHITE, Color(1.0,0.82,1.0), Color(0.8,1.0,1.0), Color(0.87,0.8,1.0), Color(0.75,1.0,0.92), Color(1.0,0.8,1.0)]
const CAVE_FLOOR = Env.CRYSTAL_CAVERNS["floor"]
const CAVE_NEAR = Env.CRYSTAL_CAVERNS["near"]
const INFERNO_BACKDROPS = [Env.INFERNO["approach"], Env.INFERNO["gorge"], Env.INFERNO["bridge"], Env.INFERNO["sanctum"], Env.INFERNO["gate"], Env.INFERNO["bastion"]]
const INFERNO_FLOOR = Env.INFERNO["floor"]
const SKY_RUINS_BACKDROPS = [Env.SKY_RUINS["approach"], Env.SKY_RUINS["aerie"], Env.SKY_RUINS["observatory"], Env.SKY_RUINS["bridge"], Env.SKY_RUINS["foundry"], Env.SKY_RUINS["citadel"]]
const SKY_RUINS_FLOOR = Env.SKY_RUINS["floor"]
const VIEW = Vector2(864,949)
const MOUNTAIN_SPEED := 0.08
const CASTLE_SPEED := 0.14
const WOODLAND_SPEED := 0.46
const ROAD_SPEED := 1.0
const FOREGROUND_SPEED := 1.22

static func draw_back(canvas: CanvasItem, camera: float, tint: Color = Color.WHITE, clip: Rect2 = Rect2(0,0,864,949), stage: int = 0) -> void:
	if stage >= 18:
		var backdrop: Texture2D = SKY_RUINS_BACKDROPS[clampi(stage-18,0,5)]
		canvas.draw_rect(clip,Color("#b783aa"))
		_strip(canvas,backdrop,Rect2(0,0,1050,1050),camera*0.10,tint,0,949,clip)
		_strip(canvas,SKY_RUINS_FLOOR,Rect2(0,555,1536,394),camera*ROAD_SPEED,tint,65,949,clip)
		return
	if stage >= 12:
		var backdrop: Texture2D = INFERNO_BACKDROPS[clampi(stage-12,0,5)]
		canvas.draw_rect(clip,Color("#261822"))
		_strip(canvas,backdrop,Rect2(0,0,1050,1050),camera*0.10,tint,0,949,clip)
		_strip(canvas,INFERNO_FLOOR,Rect2(0,555,1536,394),camera*ROAD_SPEED,tint,65,949,clip)
		return
	if stage >= 6:
		var cave := clampi(stage-6,0,CAVE_BACKDROPS.size()-1)
		canvas.draw_rect(clip,Color("#08122d"))
		# Match panorama aspect ratio; the lower scene is naturally hidden by the floor.
		var backdrop: Texture2D = CAVE_BACKDROPS[cave]
		var width := 1536.0
		var height := width * backdrop.get_height() / backdrop.get_width()
		_strip(canvas,backdrop,Rect2(0,35,width,height),camera*0.10+160,tint,0,949,clip)
		_strip(canvas,CAVE_NEAR,Rect2(0,330,1310,406),camera*WOODLAND_SPEED+240,Color(0.7,0.82,1.0,0.57)*CAVE_NEAR_TINTS[cave]*tint,0,735,clip)
		_strip(canvas,CAVE_FLOOR,Rect2(0,553,1536,396),camera*ROAD_SPEED,CAVE_NEAR_TINTS[cave]*tint,75,949,clip)
		return
	canvas.draw_rect(clip,Color("#10294f") * tint)
	_quad(canvas,SKY,Rect2(0,80,864,590),0,1,false,tint,tint,clip)
	_strip(canvas,MOUNTAINS,Rect2(0,98,1584,528),camera*MOUNTAIN_SPEED+160,tint,0,949,clip)
	# A single landmark, never repeated or wrapped at the end of a panorama.
	_quad(canvas,CASTLE,Rect2(96-floorf(camera*CASTLE_SPEED),176,828,552),0,1,false,tint,tint,clip)
	_strip(canvas,WOODLAND,Rect2(0,305,1152,320),camera*WOODLAND_SPEED+100,tint,0,949,clip)
	# The top of the road blends into the forest floor instead of cutting a hard seam.
	_strip(canvas,ROAD,Rect2(0,554,1536,395),camera*ROAD_SPEED,tint,50,949,clip)

static func draw_front(canvas: CanvasItem, camera: float, tint: Color = Color.WHITE, clip: Rect2 = Rect2(0,0,864,949), stage: int = 0) -> void:
	if stage >= 18:
		_strip(canvas,SKY_RUINS_FLOOR,Rect2(0,908,1536,180),camera*FOREGROUND_SPEED+390,Color(0.69,0.68,0.78)*tint,28,949,clip)
		return
	if stage >= 12:
		# Reuse the dark front lip of the new floor as a shallow foreground layer.
		_strip(canvas,INFERNO_FLOOR,Rect2(0,908,1536,180),camera*FOREGROUND_SPEED+390,Color(0.6,0.5,0.6)*tint,28,949,clip)
		return
	if stage >= 6:
		_strip(canvas,CAVE_NEAR,Rect2(0,608,1300,341),camera*FOREGROUND_SPEED+390,CAVE_NEAR_TINTS[clampi(stage-6,0,5)]*tint,0,949,clip)
		return
	# The texture's clear upper area and clipped bottom keep foliage below the actors.
	_strip(canvas,FOREGROUND,Rect2(0,614,1152,384),camera*FOREGROUND_SPEED+390,tint,0,949,clip)

static func floor_texture(stage: int) -> Texture2D:
	if stage >= 18: return SKY_RUINS_FLOOR
	return INFERNO_FLOOR if stage >= 12 else (CAVE_FLOOR if stage >= 6 else ROAD)

static func draw_hud_backdrop(canvas: CanvasItem, stage: int = 0) -> void:
	canvas.draw_texture_rect(floor_texture(stage),Rect2(0,949,864,587),false,Color("#667084"))
	canvas.draw_rect(Rect2(0,949,864,587),Color(0.025,0.055,0.12,0.68))

static func draw_preview(canvas: CanvasItem, rect: Rect2, tint: Color = Color.WHITE, camera: float = 360.0, stage: int = 0) -> void:
	# Fill each menu frame with a crop, preserving the artwork's proportions.
	var scale_factor := maxf(rect.size.x/VIEW.x,rect.size.y/VIEW.y)
	var visible := rect.size/scale_factor
	var crop := Rect2(Vector2((VIEW.x-visible.x)*0.5,maxf(0,minf(160,VIEW.y-visible.y))),visible)
	canvas.draw_set_transform(rect.position-crop.position*scale_factor,0,Vector2.ONE*scale_factor)
	draw_back(canvas,camera,tint,crop,stage)
	draw_front(canvas,camera,tint,crop,stage)
	canvas.draw_set_transform(Vector2.ZERO)

static func _strip(canvas: CanvasItem, texture: Texture2D, rect: Rect2, distance: float, tint: Color, fade_top: float = 0.0, clip_bottom: float = 949.0, clip: Rect2 = Rect2(0,0,864,949)) -> void:
	var travel := floorf(distance)
	var first := floori(travel/rect.size.x)
	var left := first*rect.size.x-travel
	var index := first
	while left < VIEW.x:
		var tile := Rect2(left,rect.position.y,rect.size.x,rect.size.y)
		var visible := minf(tile.size.y,clip_bottom-tile.position.y)
		var mirrored := posmod(index,2) == 1
		if fade_top > 0:
			_quad(canvas,texture,Rect2(tile.position,Vector2(tile.size.x,fade_top)),0,fade_top/tile.size.y,mirrored,Color(tint,0),tint,clip)
			_quad(canvas,texture,Rect2(tile.position+Vector2(0,fade_top),Vector2(tile.size.x,visible-fade_top)),fade_top/tile.size.y,visible/tile.size.y,mirrored,tint,tint,clip)
		else:
			_quad(canvas,texture,Rect2(tile.position,Vector2(tile.size.x,visible)),0,visible/tile.size.y,mirrored,tint,tint,clip)
		left += rect.size.x
		index += 1

static func _quad(canvas: CanvasItem, texture: Texture2D, rect: Rect2, v_top: float, v_bottom: float, mirrored: bool, top: Color, bottom: Color, clip: Rect2 = Rect2(0,0,864,949)) -> void:
	var x0 := 1.0 if mirrored else 0.0
	var x1 := 0.0 if mirrored else 1.0
	var left := maxf(clip.position.x,rect.position.x)
	var right := minf(clip.end.x,rect.end.x)
	var upper := maxf(clip.position.y,rect.position.y)
	var lower := minf(clip.end.y,rect.end.y)
	if right <= left or lower <= upper: return
	var uv_left := lerpf(x0,x1,(left-rect.position.x)/rect.size.x)
	var uv_right := lerpf(x0,x1,(right-rect.position.x)/rect.size.x)
	var fraction_top := (upper-rect.position.y)/rect.size.y
	var fraction_bottom := (lower-rect.position.y)/rect.size.y
	var uv_top := lerpf(v_top,v_bottom,fraction_top)
	var uv_bottom := lerpf(v_top,v_bottom,fraction_bottom)
	var upper_color := top.lerp(bottom,fraction_top)
	var lower_color := top.lerp(bottom,fraction_bottom)
	canvas.draw_polygon(
		PackedVector2Array([Vector2(left,upper),Vector2(right,upper),Vector2(right,lower),Vector2(left,lower)]),
		PackedColorArray([upper_color,upper_color,lower_color,lower_color]),
		PackedVector2Array([Vector2(uv_left,uv_top),Vector2(uv_right,uv_top),Vector2(uv_right,uv_bottom),Vector2(uv_left,uv_bottom)]),texture)
