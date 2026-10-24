extends SceneTree
## Real desktop PNGs, source-pose review and clipped stage previews. No recording.
const OUT = "res://previews/v27_corrected/pose_review"
const Fighter = preload("res://scripts/fighter.gd")
const World = preload("res://scripts/parallax_world.gd")
const KINDS = ["dragoon","rune_witch","bard","trapper","snow_yeti","ice_wraith","frost_drake","snow_wolf","ice_slime","frost_king"]
var menu: Node
var failed := false
var captures: Array[Dictionary] = []

class ReviewCanvas extends Node2D:
	const LABELS = ["Idle A","Idle B","Walk A","Walk B","Walk C","Walk D","Attack windup","Attack impact","Recovery","Cast windup","Cast impact","Hurt","Falling","Down","Victory","Special windup"]
	const CAMERAS = [0.0,1535.0,1536.0,1537.0,4608.0,100000.0]
	const BACK = Color("#101d31")
	var kind := "dragoon"
	var stage := 27
	var mode := "poses"
	var preview_rects: Array[Rect2] = []

	func label(text: String, position: Vector2, size: int = 20, color: Color = Color("#cfeaff")) -> void:
		draw_string(ThemeDB.fallback_font,position,text,HORIZONTAL_ALIGNMENT_LEFT,-1,size,color)

	func _draw() -> void:
		draw_rect(Rect2(0,0,864,1536),BACK)
		preview_rects.clear()
		if mode=="poses":
			label(kind.replace("_"," ").capitalize()+" / authored action poses",Vector2(20,42),28)
			label("Shared scale and foot anchors; source pixels rendered by Godot",Vector2(20,70),17)
			var bounds := Rect2()
			for frame in range(16):
				var sprite: Dictionary = Fighter.sprite(kind,frame)
				var local := Rect2(-sprite.pivot,sprite.region.size)
				bounds = local if frame==0 else bounds.merge(local)
			var scale_factor := minf(188.0/bounds.size.x,260.0/bounds.size.y)
			for frame in range(16):
				var cell := Rect2(8+(frame%4)*214,100+(frame/4)*352,206,338)
				draw_rect(cell,Color("#1a2e46"))
				var foot := cell.position+Vector2(103,161)-bounds.get_center()*scale_factor
				draw_line(Vector2(cell.position.x+12,foot.y),Vector2(cell.end.x-12,foot.y),Color(0.6,0.77,0.86,0.25))
				var sprite: Dictionary = Fighter.sprite(kind,frame)
				draw_texture_rect_region(sprite.texture,Rect2(foot-sprite.pivot*scale_factor,sprite.region.size*scale_factor),sprite.region)
				draw_line(foot-Vector2(4,0),foot+Vector2(4,0),Color("#e8c476"))
				draw_line(foot-Vector2(0,4),foot+Vector2(0,4),Color("#e8c476"))
				label("%02d  %s" % [frame,LABELS[frame]],cell.position+Vector2(10,318),16)
		else:
			label("Chapter %d / scenery and scroll seams" % (stage+1),Vector2(20,42),27)
			for index in range(CAMERAS.size()):
				var rect := Rect2(12+(index%2)*426,80+(index/2)*478,414,432)
				preview_rects.append(rect)
				World.draw_preview(self,rect,Color.WHITE,CAMERAS[index],stage)
				label("Camera %d" % CAMERAS[index],rect.position+Vector2(4,455),19)

func _initialize() -> void: call_deferred("run")

func verify(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		printerr("FAIL: ",label)

func save_frame(label: String, review: ReviewCanvas = null) -> void:
	var snapshot := ""
	if is_instance_valid(menu):
		menu.queue_redraw()
		if is_instance_valid(menu.battle):
			menu.battle.queue_redraw()
			snapshot = var_to_str([menu.battle.heroes,menu.battle.enemies,menu.battle.camera_x,menu.battle.clock])
	if review: review.queue_redraw()
	for i in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	if not snapshot.is_empty():
		verify(snapshot==var_to_str([menu.battle.heroes,menu.battle.enemies,menu.battle.camera_x,menu.battle.clock]),label+" rendering preserves combat state")
	var pixels := root.get_texture().get_image()
	if review and review.mode=="scenery":
		# Sample both sides of every preview: clipping must preserve the gutter.
		for rect in review.preview_rects:
			for y in range(int(rect.position.y)+5,int(rect.end.y)-5,23):
				for x in [int(rect.position.x)-2,int(rect.end.x)+2]:
					var actual := pixels.get_pixel(x,y)
					verify(absf(actual.r-review.BACK.r)<0.01 and absf(actual.g-review.BACK.g)<0.01 and absf(actual.b-review.BACK.b)<0.01,label+" preview keeps its side gutter")
	var result := pixels.save_png(OUT.path_join(label+".png"))
	verify(result==OK,label+" PNG saves successfully")
	captures.append({"name":label,"png_result":result})
	print("CAPTURE ",label,": ",result)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var p: Node = root.get_node("Progress")
	p.save_path="user://v27_refined_capture.cfg"
	p.party.assign([16,17,18,19])
	p.coins=12640
	p.gems=512
	menu=load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await save_frame("camp")
	menu.show_page("stages")
	menu.stage_page=4
	for i in range(27): p.stars[i]=3
	await save_frame("winter_campaign")
	menu.selected_stage=27
	menu.stage_modal=true
	await save_frame("frostfall_details")
	menu.show_page("heroes")
	menu.hero_page=4
	menu.selected_hero=17
	await save_frame("rune_witch_skills")
	menu.party_modal=true
	menu.party_page=2
	await save_frame("twenty_hero_party")
	for stage in range(24,30):
		menu.start_stage(stage,true)
		var b: Node=menu.battle
		b.set_process(false)
		b.auto_mode=true
		var elapsed := 0.0
		while b.road.phase=="travel" and elapsed<60:
			b._process(0.1)
			elapsed+=0.1
		for i in range(30): b._process(0.1)
		await save_frame("chapter_%02d_combat" % (stage+1))
		if stage==27:
			while b.boss.is_empty() and b.state=="battle" and elapsed<600:
				b._process(0.1)
				elapsed+=0.1
			for i in range(45): b._process(0.1)
			await save_frame("frost_king_battle")
			b.paused=true
			await save_frame("frostfall_paused")
			b.paused=false
			p.reduce_motion=true
			await save_frame("frostfall_reduced_motion")
			p.reduce_motion=false
		menu._return_from_battle()
		await process_frame
	menu.queue_free()
	await process_frame
	var review := ReviewCanvas.new()
	root.add_child(review)
	for kind in KINDS:
		review.kind=kind
		await save_frame("poses_"+kind,review)
	review.mode="scenery"
	for stage in range(24,30):
		review.stage=stage
		await save_frame("scenery_%02d_scroll" % (stage+1),review)
	var file := FileAccess.open(OUT.path_join("capture_results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"captures":captures,"checks":["battle state unchanged by rendering","stage preview gutters preserve clipping"]},"\t")+"\n")
	file.close()
	review.queue_free()
	await process_frame
	quit(1 if failed else 0)
