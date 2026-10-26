extends SceneTree
## Native desktop stills for the corrected v26 + Frostfall campaign. No video.
const OUT := "res://previews/v27_corrected"
const World = preload("res://scripts/parallax_world.gd")
const REGIONS := ["windridge", "caverns", "inferno", "sky_ruins", "frostfall"]
const WINTER_PARTY := [16,17,18,19]
const WINTER_KINDS := ["dragoon", "rune_witch", "bard", "trapper"]
var p: Node
var menu: Node
var b: Node
var failed := false
var captures: Array[Dictionary] = []

class SceneryCanvas extends Node2D:
	const BACK = Color("#101d31")
	const CAMERAS = [0.0,1535.0,1536.0,1537.0,4608.0,100000.0]
	var stage := 24
	var preview_rects: Array[Rect2] = []

	func _draw() -> void:
		draw_rect(Rect2(0,0,864,1536),BACK)
		draw_string(ThemeDB.fallback_font,Vector2(20,42),"Chapter %d / scenery and scroll seams" % (stage+1),HORIZONTAL_ALIGNMENT_LEFT,-1,27,Color("#cfeaff"))
		preview_rects.clear()
		for index in range(CAMERAS.size()):
			var rect := Rect2(12+(index%2)*426,80+(index/2)*478,414,432)
			preview_rects.append(rect)
			World.draw_preview(self,rect,Color.WHITE,CAMERAS[index],stage)
			draw_string(ThemeDB.fallback_font,rect.position+Vector2(4,455),"Camera %d" % CAMERAS[index],HORIZONTAL_ALIGNMENT_LEFT,-1,19,Color("#cfeaff"))

func _initialize() -> void:
	call_deferred("run")

func verify(ok: bool, label: String) -> void:
	if not ok:
		failed = true
		printerr("CAPTURE ASSERTION FAILED: ",label)

func simulation_snapshot() -> String:
	if not is_instance_valid(b): return ""
	return var_to_str([b.heroes,b.enemies,b.projectiles,b.stats,b.camera_x,b.clock])

func capture(label: String, purpose: String, scenery: SceneryCanvas = null) -> void:
	var before := simulation_snapshot()
	for frame in range(4):
		if is_instance_valid(menu): menu.queue_redraw()
		if is_instance_valid(b): b.queue_redraw()
		if scenery: scenery.queue_redraw()
		await process_frame
		await RenderingServer.frame_post_draw
	var stable := before == simulation_snapshot()
	verify(stable,label+" rendering preserves actors, projectiles, statistics, camera and clock")
	var picture := root.get_texture().get_image()
	if scenery:
		for rect in scenery.preview_rects:
			for y in range(int(rect.position.y)+5,int(rect.end.y)-5,23):
				for x in [int(rect.position.x)-2,int(rect.end.x)+2]:
					var actual := picture.get_pixel(x,y)
					verify(absf(actual.r-scenery.BACK.r)<0.01 and absf(actual.g-scenery.BACK.g)<0.01 and absf(actual.b-scenery.BACK.b)<0.01,label+" preview keeps its side gutter")
	var saved := picture.save_png(OUT.path_join(label+".png"))
	verify(saved==OK and picture.get_size()==Vector2i(864,1536),label+" saves native PNG")
	captures.append({"name":label,"purpose":purpose,"stage":b.stage_id+1 if is_instance_valid(b) else -1,"png_result":saved,"preserves_simulation":stable})
	print("CAPTURE ",label,": ",saved," stable=",stable)

func leave_battle() -> void:
	if is_instance_valid(b):
		menu._return_from_battle()
		b = null
		await process_frame

func start_combat(stage: int, party: Array, practice: bool = false) -> bool:
	await leave_battle()
	p.party.assign(party)
	var started: bool = menu.start_stage(stage,practice)
	verify(started,"menu starts chapter %d%s" % [stage+1," practice" if practice else ""])
	if not started: return false
	b = menu.battle
	b.set_process(false)
	if b.state=="ready": b.start_battle()
	b.auto_mode = true
	var elapsed := 0.0
	while b.road.phase=="travel" and b.state=="battle" and elapsed<60:
		b._process(0.1)
		elapsed += 0.1
	for frame in range(12 if stage>=24 else 30): b._process(0.1)
	verify(b.enemies.any(func(enemy): return enemy.hp>0),"chapter %d reaches a real first encounter with living enemies" % (stage+1))
	return true

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	p = root.get_node("Progress")
	p.save_path = "user://v27_corrected_stills.cfg"
	p.party.assign(WINTER_PARTY)
	p.hero_ranks.fill(12)
	p.skill_ranks.fill(2)
	p.stars.fill(3)
	p.coins = 12640
	p.gems = 512
	p.auto_enabled = false
	p.default_speed = 1
	p.show_damage = true
	p.reduce_motion = false
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await capture("camp","corrected v27 camp with the appended winter party")
	menu.show_page("stages")
	for page in range(REGIONS.size()):
		menu.stage_page = page
		await capture("campaign_"+REGIONS[page],"all six retained route cards for "+REGIONS[page])
	menu.selected_stage = 27
	menu.stage_modal = true
	await capture("frostfall_details","Frostfall Keep now appends as chapter 28 after the complete v26 campaign")
	menu.show_page("heroes")
	menu.hero_page = 4
	for index in range(WINTER_PARTY.size()):
		menu.selected_hero = WINTER_PARTY[index]
		await capture("training_"+WINTER_KINDS[index],"winter hero training with preserved skill names and appended hero ID")
	menu.party_modal = true
	for page in range(3):
		menu.party_page = page
		await capture("party_page_%d" % page,"party picker page %d of three; all twenty heroes remain selectable" % (page+1))
	menu.party_modal = false
	if await start_combat(12,[8,9,10,11]):
		await capture("inferno_combat","retained Inferno roster, scenery and right-side responses in real campaign combat")
	if await start_combat(18,[12,13,14,15]):
		await capture("sky_ruins_combat","retained Sky Ruins roster, scenery and right-side responses in real campaign combat")
	for stage in range(24,30):
		if not await start_combat(stage,WINTER_PARTY): continue
		await capture("chapter_%02d_combat" % (stage+1),"real Frostfall campaign first encounter after the complete v26 regions")
		if stage==27:
			var elapsed := 0.0
			while b.boss.is_empty() and b.state=="battle" and elapsed<600:
				b._process(0.1)
				elapsed += 0.1
			verify(not b.boss.is_empty(),"chapter 28 reaches the Frost King through its real route")
			if not b.boss.is_empty():
				for frame in range(45): b._process(0.1)
				await capture("frost_king_battle","Frost King after natural travel and all four encounters")
				b.paused = true
				await capture("frostfall_paused","paused winter boss encounter")
				b.paused = false
				p.reduce_motion = true
				await capture("frostfall_reduced_motion","winter encounter with decorative body motion and snowfall disabled")
				p.reduce_motion = false
	await leave_battle()
	# A different selected party demonstrates that practice has independent actors.
	p.party.assign([8,9,10,11])
	p.save_progress()
	var saved := FileAccess.get_file_as_bytes(p.save_path)
	var wallet := [p.coins,p.gems]
	if await start_combat(27,[8,9,10,11],true):
		verify(b.heroes.map(func(h): return h.hero_index)==WINTER_PARTY,"practice uses the appended winter party independently of the selected Inferno party")
		await capture("frostfall_practice","reward-free winter practice with a different saved party")
		verify(p.party==[8,9,10,11] and [p.coins,p.gems]==wallet and FileAccess.get_file_as_bytes(p.save_path)==saved,"practice rendering and combat preserve selected party, wallet and saved bytes")
	await leave_battle()
	verify(FileAccess.get_file_as_bytes(p.save_path)==saved,"leaving practice preserves saved bytes")
	menu.queue_free()
	menu = null
	await process_frame
	var scenery := SceneryCanvas.new()
	root.add_child(scenery)
	for stage in range(24,30):
		scenery.stage = stage
		await capture("scenery_%02d_scroll" % (stage+1),"road seams, extreme landmark drift and preview clipping",scenery)
	var report := FileAccess.open(OUT.path_join("capture_results.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed":not failed,"version":ProjectSettings.get_setting("application/config/version"),"engine":Engine.get_version_info(),"type":"native Compatibility PNG fixtures; no gameplay video","captures":captures},"\t")+"\n")
	report.close()
	scenery.queue_free()
	await process_frame
	quit(1 if failed else 0)
