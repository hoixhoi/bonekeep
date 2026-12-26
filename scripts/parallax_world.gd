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
const FROST_BACKDROPS = [Env.FROSTFALL_REFINED["approach"], Env.FROSTFALL_REFINED["causeway"], Env.FROSTFALL_REFINED["pines"], Env.FROSTFALL_REFINED["keep"], Env.FROSTFALL_REFINED["summit"], Env.FROSTFALL_REFINED["throne"]]
const SNOW = Env.FROSTFALL_REFINED["snow"]
const FROST_NEAR = Env.FROSTFALL_REFINED["foreground"]
const FROST_LIGHT = [Color("#e6f3ff"), Color("#c9dcff"), Color("#d2fff3"), Color.WHITE, Color("#e3d5ff"), Color("#c8e6ff")]
const Sunken = preload("res://scripts/sunken_reach_data.gd")
const VIEW = Vector2(864,949)
const MOUNTAIN_SPEED := 0.08
const CASTLE_SPEED := 0.14
const WOODLAND_SPEED := 0.46
const ROAD_SPEED := 1.0
const FOREGROUND_SPEED := 1.22
const FLOOR_EDGE_RISE := 72.0
const FLOOR_EDGE_HEIGHT := 128.0
const FLOOR_EDGES = [Env.WINDRIDGE["terrain_edge"], Env.CRYSTAL_CAVERNS["terrain_edge"],
	Env.INFERNO["terrain_edge"], Env.SKY_RUINS["terrain_edge"], Env.FROSTFALL_REFINED["terrain_edge"]]

static func draw_back(canvas: CanvasItem, camera: float, tint: Color = Color.WHITE, clip: Rect2 = Rect2(0,0,864,949), stage: int = 0) -> void:
	if stage >= Sunken.STAGE_OFFSET:
		var key: String = Sunken.SCENES[clampi(stage-Sunken.STAGE_OFFSET,0,Sunken.SCENES.size()-1)]
		var backdrop: Texture2D = Env.SUNKEN_REACH[key]
		canvas.draw_rect(clip,Color("#092e46")*tint)
		# Keep the landmark above the lane and preserve the panorama's 3:2 ratio.
		_quad(canvas,backdrop,Rect2(-190-clampf(camera*0.025,0,120),0,1425,950),0,1,false,tint,tint,clip)
		_strip(canvas,Env.SUNKEN_REACH[key+"_floor"],Rect2(0,640,1536,336),camera*ROAD_SPEED,tint,80,949,clip)
		return
	if stage >= 24:
		var backdrop: Texture2D = FROST_BACKDROPS[clampi(stage-24,0,5)]
		canvas.draw_rect(clip,Color("#101e46")*tint)
		# One landmark per stage. Bounded drift keeps the full lane covered at both ends.
		_quad(canvas,backdrop,winter_backdrop_rect(camera,backdrop.get_size()),0,1,false,tint,tint,clip)
		_draw_floor(canvas,stage,winter_road_rect(),camera,FROST_LIGHT[clampi(stage-24,0,5)]*tint,clip)
		return
	if stage >= 18:
		var backdrop: Texture2D = SKY_RUINS_BACKDROPS[clampi(stage-18,0,5)]
		canvas.draw_rect(clip,Color("#b783aa"))
		_strip(canvas,backdrop,Rect2(0,0,1050,1050),camera*0.10,tint,0,949,clip)
		_draw_floor(canvas,stage,Rect2(0,555,1536,394),camera,tint,clip)
		return
	if stage >= 12:
		var backdrop: Texture2D = INFERNO_BACKDROPS[clampi(stage-12,0,5)]
		canvas.draw_rect(clip,Color("#261822"))
		_strip(canvas,backdrop,Rect2(0,0,1050,1050),camera*0.10,tint,0,949,clip)
		_draw_floor(canvas,stage,Rect2(0,555,1536,394),camera,tint,clip)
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
		_draw_floor(canvas,stage,Rect2(0,553,1536,396),camera,CAVE_NEAR_TINTS[cave]*tint,clip)
		return
	canvas.draw_rect(clip,Color("#10294f") * tint)
	_quad(canvas,SKY,Rect2(0,80,864,590),0,1,false,tint,tint,clip)
	_strip(canvas,MOUNTAINS,Rect2(0,98,1584,528),camera*MOUNTAIN_SPEED+160,tint,0,949,clip)
	# A single landmark, never repeated or wrapped at the end of a panorama.
	_quad(canvas,CASTLE,Rect2(96-floorf(camera*CASTLE_SPEED),176,828,552),0,1,false,tint,tint,clip)
	_strip(canvas,WOODLAND,Rect2(0,305,1152,320),camera*WOODLAND_SPEED+100,tint,0,949,clip)
	_draw_floor(canvas,stage,Rect2(0,554,1536,395),camera,tint,clip)

static func draw_front(canvas: CanvasItem, camera: float, tint: Color = Color.WHITE, clip: Rect2 = Rect2(0,0,864,949), stage: int = 0) -> void:
	if stage >= Sunken.STAGE_OFFSET:
		var floor_art: Texture2D = floor_texture(stage)
		_strip(canvas,floor_art,Rect2(0,923,1536,336),camera*FOREGROUND_SPEED+390,Color(0.55,0.65,0.72)*tint,20,949,clip)
		return
	if stage >= 24:
		# Clear upper pixels keep the foreground below combat while the crystals pass faster.
		var width := 1152.0
		var height := width*FROST_NEAR.get_height()/FROST_NEAR.get_width()
		_strip(canvas,FROST_NEAR,Rect2(0,268,width,height),camera*FOREGROUND_SPEED+240,FROST_LIGHT[clampi(stage-24,0,5)]*tint,0,949,clip)
		return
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
	if stage >= Sunken.STAGE_OFFSET: return Env.SUNKEN_REACH[Sunken.SCENES[clampi(stage-Sunken.STAGE_OFFSET,0,Sunken.SCENES.size()-1)]+"_floor"]
	if stage >= 24: return SNOW
	if stage >= 18: return SKY_RUINS_FLOOR
	return INFERNO_FLOOR if stage >= 12 else (CAVE_FLOOR if stage >= 6 else ROAD)

static func floor_edge_texture(stage: int) -> Texture2D:
	return FLOOR_EDGES[clampi(stage / 6,0,FLOOR_EDGES.size()-1)]

static func _draw_floor(canvas: CanvasItem, stage: int, rect: Rect2, camera: float, tint: Color, clip: Rect2) -> void:
	var travel := camera * ROAD_SPEED
	_strip(canvas,floor_texture(stage),rect,travel,tint,0,VIEW.y,clip)
	# The edge shares the lane's horizontal coordinates, including mirrored tile boundaries.
	var edge := Rect2(rect.position - Vector2(0,FLOOR_EDGE_RISE),Vector2(rect.size.x,FLOOR_EDGE_HEIGHT))
	_strip(canvas,floor_edge_texture(stage),edge,travel,tint,0,VIEW.y,clip)

static func draw_hud_backdrop(canvas: CanvasItem, stage: int = 0) -> void:
	canvas.draw_texture_rect(floor_texture(stage),Rect2(0,949,864,587),false,Color("#667084"))
	canvas.draw_rect(Rect2(0,949,864,587),Color(0.025,0.055,0.12,0.68))

static func draw_snow(canvas: CanvasItem, time: float, reduced: bool) -> void:
	for flake in winter_snow(time,reduced):
		canvas.draw_rect(flake.rect,flake.color)

static func draw_bubbles(canvas: CanvasItem, time: float, reduced: bool) -> void:
	var age := 0.0 if reduced else time
	for i in range(24):
		var x := fposmod(i*137.0+sin(age*0.6+i)*9.0,854)+5
		var y := 125+fposmod(i*89.0-age*(9+i%7),810)
		canvas.draw_arc(Vector2(x,y),2+i%3,0,TAU,10,Color(0.5,0.94,1.0,0.26),1.0)

static func winter_backdrop_rect(camera: float, source_size: Vector2) -> Rect2:
	var width := 1344.0
	var drift := clampf(camera*0.035,0,220)
	return Rect2(-(width-VIEW.x)*0.5-drift,0,width,width*source_size.y/source_size.x)

static func winter_road_rect() -> Rect2:
	return Rect2(0,610,1536,1536.0*SNOW.get_height()/SNOW.get_width())

static func winter_snow(time: float, reduced: bool) -> Array[Dictionary]:
	var flakes: Array[Dictionary] = []
	var age := 0.0 if reduced else time
	# Two depths: small slow distant flakes and a few brighter, faster near flakes.
	for i in range(54):
		var near := i >= 38
		var speed := (39.0 if near else 17.0)+posmod(i,13)
		var sway := sin(age*0.8+i*2.37)*(11 if near else 5)
		var size := (3.0 if near else 1.0)+posmod(i,2)
		var x := fposmod(i*137.0+age*(18 if near else 6)+sway,VIEW.x-size)
		var y := 110+fposmod(i*79.0+age*speed,VIEW.y-110-size)
		flakes.append({"rect":Rect2(floorf(x),floorf(y),size,size),"color":Color(0.83,0.94,1.0,(0.48 if near else 0.22)+posmod(i,3)*0.07)})
	return flakes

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
