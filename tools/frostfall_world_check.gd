extends SceneTree
## Presentation geometry stays proportional, covered and deterministic.
const World = preload("res://scripts/parallax_world.gd")
const Env = preload("res://scripts/environment_assets.gd")
var checks := 0
var failed := false

func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",label)

func _initialize() -> void:
	var road: Rect2 = World.winter_road_rect()
	verify(is_equal_approx(road.size.aspect(),World.SNOW.get_size().aspect()),"snow road preserves source aspect ratio")
	verify(road.position.y < 949 and road.end.y >= 949 and road.size.x >= 864,"road covers the combat lane through the HUD boundary")
	var unique := {}
	for backdrop in World.FROST_BACKDROPS:
		unique[backdrop.resource_path] = true
		verify(backdrop.get_width()>=1536 and backdrop.get_height()>=1024,"winter panorama has full-resolution source")
		for camera in [-10000.0,0.0,360.0,1535.0,1536.0,1537.0,4608.0,100000.0]:
			var bounds: Rect2 = World.winter_backdrop_rect(camera,backdrop.get_size())
			verify(is_equal_approx(bounds.size.aspect(),backdrop.get_size().aspect()),"panorama keeps its aspect ratio at camera %s" % camera)
			verify(bounds.position.x<=0 and bounds.end.x>=864,"panorama covers both viewport edges at camera %s" % camera)
			verify(bounds.position.y<=0 and bounds.end.y>=road.position.y+96,"panorama covers the full road blend at camera %s" % camera)
	verify(unique.size()==6,"each winter stage uses a distinct panorama")
	verify(World.winter_backdrop_rect(100000,World.FROST_BACKDROPS[0].get_size())==World.winter_backdrop_rect(200000,World.FROST_BACKDROPS[0].get_size()),"distant landmark drift stops before exposing an edge")
	for stage in range(6):
		verify(World.floor_texture(stage)==Env.WINDRIDGE["road"],"original outdoor stage keeps its road %d" % stage)
	for stage in range(6,12):
		verify(World.floor_texture(stage)==Env.CRYSTAL_CAVERNS["floor"],"original cavern stage keeps its floor %d" % stage)
	for stage in range(12,18):
		verify(World.floor_texture(stage)==Env.INFERNO["floor"],"Inferno stage retains its floor %d" % stage)
	for stage in range(18,24):
		verify(World.floor_texture(stage)==Env.SKY_RUINS["floor"],"Sky Ruins stage retains its floor %d" % stage)
	for stage in range(24,30):
		verify(World.floor_texture(stage)==Env.FROSTFALL_REFINED["snow"],"winter stage selects the refined road %d" % stage)
	var still: Array[Dictionary] = World.winter_snow(0,true)
	verify(still==World.winter_snow(98765,true),"Reduce Motion freezes every snow particle")
	var moving: Array[Dictionary] = World.winter_snow(12.75,false)
	verify(moving==World.winter_snow(12.75,false),"snow sampling is deterministic for paused captures")
	verify(moving!=World.winter_snow(13.75,false),"ordinary snow advances with the battle clock")
	var weather_clip := Rect2(0,110,864,839)
	for time in [0.0,0.01,12.75,10000.0]:
		var samples: Array[Dictionary] = World.winter_snow(time,false)
		verify(samples.size()==54,"snow particle count remains bounded")
		var sizes := {}
		for flake in samples:
			var rect: Rect2 = flake.rect
			var color: Color = flake.color
			verify(weather_clip.encloses(rect),"snow stays out of the header and HUD")
			verify(rect.position==rect.position.floor() and rect.size.x<=4 and rect.size.y<=4 and color.a>0 and color.a<1,"snow remains small and translucent")
			sizes[rect.size] = true
		verify(sizes.size()>=3,"snow retains near and far particle sizes")
	# A consumer cannot change later samples by editing an earlier result.
	var untouched: Array[Dictionary] = World.winter_snow(12.75,false)
	moving[0].rect = Rect2(-999,-999,1000,1000)
	verify(World.winter_snow(12.75,false)==untouched,"weather sampling has no shared mutable particle state")
	print("FROSTFALL_WORLD_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
