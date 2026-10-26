extends SceneTree
## Render each lane against an independent opaque-floor reference.
## Requires Compatibility graphics; use -- --output=/tmp/floor-checks.
const World = preload("res://scripts/parallax_world.gd")
const CAMERAS = [0.0,1535.0,1536.0,1537.0,4608.0]
const SAMPLE_ROWS = [1,25,49,74,95]
var checks := 0
var failed := false

class FloorCanvas extends Node2D:
	var stage := 0
	var camera := 0.0
	var tint := Color.WHITE
	var expected := false

	func floor_rect() -> Rect2:
		if stage >= 24: return World.winter_road_rect()
		if stage >= 12: return Rect2(0,555,1536,394)
		if stage >= 6: return Rect2(0,553,1536,396)
		return Rect2(0,554,1536,395)

	func floor_tint() -> Color:
		if stage >= 24: return World.FROST_LIGHT[stage-24]*tint
		if stage >= 6 and stage < 12: return World.CAVE_NEAR_TINTS[stage-6]*tint
		return tint

	func _draw() -> void:
		if expected:
			# A conspicuous independent backdrop exposes any accidental alpha.
			draw_rect(Rect2(0,0,864,949),Color.MAGENTA)
			World._strip(self,World.floor_texture(stage),floor_rect(),camera*World.ROAD_SPEED,floor_tint(),0,949,Rect2(0,0,864,949))
		else:
			World.draw_back(self,camera,tint,Rect2(0,0,864,949),stage)
			draw_string(ThemeDB.fallback_font,Vector2(16,36),"Chapter %02d / opaque floor" % (stage+1),HORIZONTAL_ALIGNMENT_LEFT,-1,28,Color.WHITE)

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",message)

func make_view(canvas: FloorCanvas) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.size = Vector2i(864,949)
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	viewport.add_child(canvas)
	root.add_child(viewport)
	return viewport

func run() -> void:
	var output := "/tmp/bonekeep-floor-checks"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): output = argument.trim_prefix("--output=")
	verify(DirAccess.make_dir_recursive_absolute(output) == OK,"output directory exists")
	var actual := FloorCanvas.new()
	var expected := FloorCanvas.new()
	expected.expected = true
	var actual_view := make_view(actual)
	var expected_view := make_view(expected)
	var contact := Image.create(1080,1422,false,Image.FORMAT_RGBA8)
	var report := []
	var progress := root.get_node("Progress")
	for stage in range(30):
		actual.stage = stage
		expected.stage = stage
		actual.tint = progress.STAGES[stage].tint
		expected.tint = actual.tint
		var floor_y := int(actual.floor_rect().position.y)
		for camera in CAMERAS:
			actual.camera = camera
			expected.camera = camera
			actual.queue_redraw()
			expected.queue_redraw()
			for frame in range(2):
				await process_frame
				await RenderingServer.frame_post_draw
			var image := actual_view.get_texture().get_image()
			var reference := expected_view.get_texture().get_image()
			verify(image != null and reference != null,"render readback succeeds")
			if image == null or reference == null: continue
			var floor_area := Rect2i(0,floor_y,864,949-floor_y)
			var identical := image.get_region(floor_area).get_data() == reference.get_region(floor_area).get_data()
			verify(identical,"chapter %d camera %d: entire floor equals opaque reference" % [stage+1,camera])
			for row in SAMPLE_ROWS:
				for x in [0,1,2,431,432,862,863]:
					verify(image.get_pixel(x,floor_y+row) == reference.get_pixel(x,floor_y+row),"chapter %d camera %d floor pixel %d/%d is opaque" % [stage+1,camera,x,row])
			report.append({"stage":stage+1,"camera":camera,"floor_y":floor_y,"matches_opaque_reference":identical})
			if camera == 0:
				verify(image.save_png(output.path_join("chapter_%02d.png" % (stage+1))) == OK,"stage image saved")
				image.resize(216,237,Image.INTERPOLATE_NEAREST)
				contact.blit_rect(image,Rect2i(0,0,216,237),Vector2i((stage%5)*216,(stage/5)*237))
	verify(contact.save_png(output.path_join("all_stages.png")) == OK,"all-stage contact sheet saved")
	var file := FileAccess.open(output.path_join("results.json"),FileAccess.WRITE)
	verify(file != null,"result file opens")
	if file != null:
		file.store_string(JSON.stringify({"passed":not failed,"renderer":RenderingServer.get_video_adapter_name(),"checks":checks,"scenarios":report},"\t")+"\n")
		file.close()
	actual_view.queue_free()
	expected_view.queue_free()
	print("DISPLAY_FLOOR_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
