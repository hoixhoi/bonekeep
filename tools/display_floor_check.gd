extends SceneTree
## Compare the solid lane and its mirrored terrain edge with an independent render.
## Requires Compatibility graphics; use -- --output=/tmp/floor-checks.
const World = preload("res://scripts/parallax_world.gd")
const CAMERAS = [0.0,1104.0,1535.0,1536.0,1537.0,4608.0]
const FIELD := Rect2(0,0,864,949)
const EDGE_SIZE := Vector2i(1536,128)
const EDGE_RISE := 72
var checks := 0
var failed := false

class FloorCanvas extends Node2D:
	var stage := 0
	var camera := 0.0
	var tint := Color.WHITE
	var expected := false
	var clip := FIELD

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
		draw_rect(FIELD,Color.MAGENTA)
		if expected:
			var floor_area := floor_rect()
			World._strip(self,World.floor_texture(stage),floor_area,camera,floor_tint(),0,949,FIELD)
			# Draw unscaled sprites, independent of the production strip's clipped UVs.
			var edge := World.floor_edge_texture(stage)
			var offset := posmod(floori(camera),2*EDGE_SIZE.x)
			for i in range(3):
				var x := i*EDGE_SIZE.x - offset
				var mirrored := i%2 == 1
				var origin := Vector2(x + (EDGE_SIZE.x if mirrored else 0),floor_area.position.y-EDGE_RISE)
				draw_set_transform(origin,0.0,Vector2(-1 if mirrored else 1,1))
				draw_texture(edge,Vector2.ZERO,floor_tint())
			draw_set_transform(Vector2.ZERO)
		else:
			World.draw_back(self,camera,tint,clip,stage)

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

func check_silhouette(edge: Image, stage: int) -> void:
	var highest := EDGE_RISE
	var lowest := 0
	for x in range(0,edge.get_width(),4):
		var row := 0
		while row < EDGE_RISE and edge.get_pixel(x,row).a < 0.5:
			row += 1
		highest = mini(highest,row)
		lowest = maxi(lowest,row)
	verify(lowest-highest >= 8,"chapter %d distant terrain has a varying silhouette" % (stage+1))

func check_upper_edge(image: Image, reference: Image, edge: Image, floor_y: int, camera: int, clip := FIELD) -> void:
	var samples := 0
	var matches := true
	for x in [0,1,150,305,431,432,608,759,862,863]:
		var source_x := posmod(camera+x,2*EDGE_SIZE.x)
		if source_x >= EDGE_SIZE.x: source_x = 2*EDGE_SIZE.x-1-source_x
		for row in range(EDGE_RISE):
			# Only opaque artwork must match on two different backgrounds.
			if edge.get_pixel(source_x,row).a < 1.0: continue
			var y := floor_y-EDGE_RISE+row
			if not clip.has_point(Vector2(x,y)): continue
			matches = matches and image.get_pixel(x,y) == reference.get_pixel(x,y)
			samples += 1
	verify(samples > 0 and matches,"opaque terrain details meet the same world texels at camera %d" % camera)

func check_clipping(canvas: FloorCanvas, view: SubViewport, full: Image, edge: Image, floor_y: int) -> void:
	# A menu-like crop across the horizon and the mirrored join at screen x=432.
	var crop := Rect2i(225,floor_y-48,416,86)
	canvas.clip = Rect2(crop)
	canvas.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := view.get_texture().get_image()
	canvas.clip = FIELD
	if image == null:
		verify(false,"clipped view reads back")
		return
	var body := Rect2i(crop.position.x,floor_y,crop.size.x,crop.end.y-floor_y)
	verify(image.get_region(body).get_data() == full.get_region(body).get_data(),"clipped terrain keeps its original texture placement")
	check_upper_edge(image,full,edge,floor_y,int(canvas.camera),Rect2(crop))
	var clear := Image.create(image.get_width(),image.get_height(),false,image.get_format())
	clear.fill(Color.MAGENTA)
	image.fill_rect(crop,Color.MAGENTA)
	verify(image.get_data() == clear.get_data(),"scenery stays inside the preview boundary")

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
		var edge := World.floor_edge_texture(stage).get_image()
		var fits := edge != null and edge.get_size() == EDGE_SIZE
		verify(fits,"chapter %d edge fits a native lane tile" % (stage+1))
		if not fits: continue
		if stage%6 == 0: check_silhouette(edge,stage)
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
			verify(identical,"chapter %d camera %d: solid lane and edge overlay match the opaque reference" % [stage+1,camera])
			check_upper_edge(image,reference,edge,floor_y,int(camera))
			if stage%6 == 0 and camera == 1104.0:
				await check_clipping(actual,actual_view,image,edge,floor_y)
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
