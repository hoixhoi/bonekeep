extends SceneTree
## Actual imported Godot textures, explicit frame regions and shared foot anchors.
## Requires Compatibility graphics; use -- --output=/tmp/actor-checks.
const Fighter = preload("res://scripts/fighter.gd")
var checks := 0
var failed := false

class ActorCanvas extends Node2D:
	var kind := "warrior"
	var show_sprites := true
	var cell := Vector2(200,240)
	var image_size := Vector2i(1200,800)
	var bounds := Rect2()
	var scale_factor := 1.0
	var labels: Array[String] = []

	func configure(value: String) -> void:
		kind = value
		var actor: Dictionary = Fighter.atlas[kind]
		var boss: bool = actor.category == "bosses"
		cell = Vector2(240,300) if boss else Vector2(200,240)
		image_size = Vector2i(int(cell.x)*6,int(cell.y)*3+80)
		for index in range(actor.frames.size()):
			var data := Fighter.sprite(kind,index)
			var local := Rect2(-data.pivot,data.region.size)
			if data.has("impact_tip"):
				local = local.merge(Rect2(data.impact_tip.position - data.region.position - data.pivot, data.impact_tip.size))
			bounds = local if index == 0 else bounds.merge(local)
			var names: Array[String] = []
			for role in actor.poses:
				var pose = actor.poses[role]
				if pose is Array:
					for part in range(pose.size()):
						if pose[part] == index: names.append("%s %d" % [role,part+1])
				elif pose == index: names.append(role)
			labels.append(" / ".join(names))
		scale_factor = minf((240.0 if boss else 160.0)/actor.base_height,minf((cell.x-24)/bounds.size.x,(cell.y-70)/bounds.size.y))

	func frame_rect(index: int) -> Rect2:
		return Rect2(Vector2((index%6)*cell.x,80+(index/6)*cell.y),cell)

	func _draw() -> void:
		draw_rect(Rect2(Vector2.ZERO,Vector2(image_size)),Color("#101d31"))
		draw_string(ThemeDB.fallback_font,Vector2(14,31),kind.replace("_"," ").capitalize()+" / %d imported poses" % Fighter.atlas[kind].frames.size(),HORIZONTAL_ALIGNMENT_LEFT,-1,23,Color("#cfeaff"))
		draw_string(ThemeDB.fallback_font,Vector2(14,58),"%s / shared scale %.3f / yellow crosses mark foot anchors" % [Fighter.atlas[kind].category,scale_factor],HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#a2bad1"))
		for index in range(Fighter.atlas[kind].frames.size()):
			var rect := frame_rect(index).grow(-4)
			draw_rect(rect,Color("#1a2e46"))
			var center := rect.position+Vector2(rect.size.x*0.5,(rect.size.y-38)*0.5)
			var foot := center-bounds.get_center()*scale_factor
			draw_line(Vector2(rect.position.x+8,foot.y),Vector2(rect.end.x-8,foot.y),Color("#365269"))
			if show_sprites:
				var data := Fighter.sprite(kind,index)
				Fighter.draw_sprite(self, data, Rect2(foot-data.pivot*scale_factor,data.region.size*scale_factor))
			draw_line(foot-Vector2(3,0),foot+Vector2(3,0),Color("#e8c476"))
			draw_line(foot-Vector2(0,3),foot+Vector2(0,3),Color("#e8c476"))
			draw_string(ThemeDB.fallback_font,Vector2(rect.position.x+8,rect.end.y-18),"%02d  %s" % [index,labels[index]],HORIZONTAL_ALIGNMENT_LEFT,rect.size.x-16,12,Color("#cfeaff"))

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, message: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ",message)

func make_view(canvas: ActorCanvas) -> SubViewport:
	var viewport := SubViewport.new()
	viewport.size = canvas.image_size
	viewport.disable_3d = true
	viewport.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport.canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	viewport.add_child(canvas)
	root.add_child(viewport)
	return viewport

func run() -> void:
	var output := "/tmp/bonekeep-actor-checks"
	for argument in OS.get_cmdline_user_args():
		if argument.begins_with("--output="): output = argument.trim_prefix("--output=")
	verify(DirAccess.make_dir_recursive_absolute(output) == OK,"output directory exists")
	verify(Fighter.atlas.size() == 64,"all 64 visual actors are reviewed")
	var report := []
	var contact := Image.create(1440,1980,false,Image.FORMAT_RGBA8)
	contact.fill(Color("#101d31"))
	var actor_index := 0
	for kind in Fighter.atlas:
		verify(Fighter.atlas[kind].frames.size() == (5 if Fighter.atlas[kind].layout == "actions5" else 18),"actor has its declared poses: "+kind)
		var canvas := ActorCanvas.new()
		canvas.configure(kind)
		var empty := ActorCanvas.new()
		empty.configure(kind)
		empty.show_sprites = false
		var view := make_view(canvas)
		var empty_view := make_view(empty)
		var unit := Fighter.make(0,kind,Fighter.atlas[kind].category == "heroes",Vector2(400,710),1000,31,100,50,1,240 if Fighter.atlas[kind].category == "bosses" else 160)
		var before: Dictionary = unit.duplicate(true)
		Fighter.frame(unit)
		for frame in range(2):
			await process_frame
			await RenderingServer.frame_post_draw
		verify(unit == before,"pose selection and atlas drawing preserve unit: "+kind)
		var image := view.get_texture().get_image()
		var blank := empty_view.get_texture().get_image()
		verify(image != null and blank != null,"render readback succeeds: "+kind)
		var visible := []
		if image != null and blank != null:
			for index in range(Fighter.atlas[kind].frames.size()):
				var area := Rect2i(canvas.frame_rect(index))
				var pixels := image.get_region(area).get_data()
				var background := blank.get_region(area).get_data()
				var changed := 0
				for offset in range(0,pixels.size(),4):
					if pixels[offset] != background[offset] or pixels[offset+1] != background[offset+1] or pixels[offset+2] != background[offset+2]: changed += 1
				verify(changed > 16,"imported pose visibly renders: %s/%d" % [kind,index])
				visible.append(changed)
			verify(image.save_png(output.path_join(kind+".png")) == OK,"actor contact sheet saved: "+kind)
			var thumb_height := roundi(240.0*image.get_height()/image.get_width())
			image.resize(240,thumb_height,Image.INTERPOLATE_NEAREST)
			contact.blit_rect(image,Rect2i(0,0,240,thumb_height),Vector2i((actor_index%6)*240,(actor_index/6)*180))
		report.append({"actor":kind,"category":Fighter.atlas[kind].category,"image_size":[canvas.image_size.x,canvas.image_size.y],"scale":canvas.scale_factor,"visible_pixels":visible})
		print("ACTOR ",kind,": ",visible.size()," rendered poses")
		view.queue_free()
		empty_view.queue_free()
		actor_index += 1
	verify(contact.save_png(output.path_join("all_actors.png")) == OK,"overview saved")
	var file := FileAccess.open(output.path_join("results.json"),FileAccess.WRITE)
	verify(file != null,"result file opens")
	if file != null:
		file.store_string(JSON.stringify({"passed":not failed,"renderer":RenderingServer.get_video_adapter_name(),"checks":checks,"actors":report},"\t")+"\n")
		file.close()
	print("DISPLAY_ACTOR_CHECK: ","FAIL" if failed else "PASS"," (",checks," assertions)")
	quit(1 if failed else 0)
