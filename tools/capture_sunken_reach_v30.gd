extends SceneTree
## Native desktop stills for the v30 Sunken Reach expansion. No video.
const OUT := "res://previews/v30"
const World = preload("res://scripts/parallax_world.gd")
const SEA_PARTY := [20,21,22,23]
const SEA_KINDS := ["corsair", "tidecaller", "pearlkeeper", "harpooner"]
var p: Node
var menu: Node
var b: Node
var failed := false
var captures: Array[Dictionary] = []

# One-page design reference drawn with the same assets as the playable campaign.
class FieldGuide extends Node2D:
	const Sea = preload("res://scripts/sunken_reach_data.gd")
	const Fighter = preload("res://scripts/fighter.gd")
	const Env = preload("res://scripts/environment_assets.gd")
	const Ui = preload("res://scripts/ui_assets.gd")
	const GOLD = Color("#ffda8d")
	const IVORY = Color("#fff5db")
	const TEAL = Color("#87e1de")

	func label(value: String, x: float, y: float, size: int, color: Color, width := -1.0) -> void:
		var align := HORIZONTAL_ALIGNMENT_CENTER if width > 0 else HORIZONTAL_ALIGNMENT_LEFT
		var font := ThemeDB.fallback_font
		draw_string_outline(font,Vector2(x,y),value,align,width,size,4,Color("#03101d"))
		draw_string(font,Vector2(x,y),value,align,width,size,color)

	func actor(kind: String, center_x: float, bottom: float, height: float, width: float) -> void:
		var data := Fighter.sprite(kind,0)
		var source: Rect2 = data.region
		var size := source.size * minf(height/source.size.y,width/source.size.x)
		draw_set_transform(Vector2(center_x,bottom),0,Vector2(1,0.13))
		draw_circle(Vector2.ZERO,size.x*0.46,Color("#0209179a"))
		draw_set_transform(Vector2.ZERO)
		Fighter.draw_sprite(self,data,Rect2(Vector2(center_x-size.x*0.5,bottom-size.y),size))

	func _draw() -> void:
		draw_rect(Rect2(0,0,864,1536),Color("#071827"))
		draw_texture_rect(Env.SUNKEN_REACH.coral,Rect2(0,-134,864,576),false,Color("#4a7090"))
		draw_rect(Rect2(0,0,864,442),Color("#04172855"))
		label("SMALL HEROES    •    V30",0,40,22,TEAL,864)
		label("SUNKEN REACH",0,110,66,GOLD,864)
		draw_rect(Rect2(0,327,864,162),Color("#091c30"))
		draw_line(Vector2(0,327),Vector2(864,327),GOLD,2)
		for i in Sea.HERO_KINDS.size():
			var x := 24.0+i*206.0
			actor(Sea.HERO_KINDS[i],x+99,321,176,178)
			label(Sea.HERO_NAMES[i],x,364,27,Sea.COLORS[i],198)
			for slot in 2:
				var index := 2*i+slot
				var icon := Rect2(x+16,379+49*slot,38,38)
				draw_rect(icon.grow(2),GOLD)
				draw_texture_rect(Ui.SKILLS[Sea.SKILL_OFFSET+index],icon,false)
				label(Sea.SKILL_NAMES[index],x+65,icon.position.y+26,19,IVORY)
			if i > 0: draw_line(Vector2(x-4,345),Vector2(x-4,467),Color("#37506b"),2)
		for i in Sea.STAGES.size():
			var y := 490.0+171.0*i
			var stage: Dictionary = Sea.STAGES[i]
			var boss: Dictionary = Sea.BOSSES[i]
			var panel := Rect2(23,y,818,161)
			draw_rect(panel,Color("#102b40"))
			draw_rect(panel,Color("#476481"),false,2)
			var view := Rect2(27,y+4,239,153)
			draw_texture_rect(Env.SUNKEN_REACH[Sea.SCENES[i]],view,false)
			draw_rect(Rect2(27,y+4,55,41),Color("#031323e0"))
			label(str(Sea.STAGE_OFFSET+i+1),27,y+33,24,GOLD,55)
			label(stage.region,288,y+32,17,TEAL)
			label(stage.name,288,y+70,31,IVORY)
			label(boss.name,288,y+110,22,GOLD)
			label(boss.move,288,y+138,17,Color("#b8cde0"))
			actor(boss.kind,746,y+144,131,158)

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
	for frame in range(31): b._process(0.1)
	verify(b.enemies.any(func(enemy): return enemy.hp>0),"chapter %d reaches a real first encounter with living enemies" % (stage+1))
	return true

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var guide := FieldGuide.new()
	root.add_child(guide)
	await capture("sunken_reach","new heroes, skills, routes and bosses from the campaign assets")
	guide.free()
	p = root.get_node("Progress")
	p.save_path = "user://v30_stills.cfg"
	p.party.assign(SEA_PARTY)
	p.hero_ranks.fill(12)
	p.skill_ranks.fill(2)
	p.stars.fill(3)
	p.coins = 17342
	p.gems = 612
	p.auto_enabled = false
	p.default_speed = 1
	p.show_damage = true
	p.reduce_motion = false
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await capture("camp","camp with seafarers and both expansion practice buttons")
	menu.show_page("stages")
	menu.stage_page = 5
	await capture("campaign_sunken","six new stage cards and all six campaign tabs")
	menu.selected_stage = 35
	menu.stage_modal = true
	await capture("throne_details","final stage boss preview and roster")
	menu.show_page("heroes")
	for i in range(4):
		menu.selected_hero = SEA_PARTY[i]
		await capture("training_"+SEA_KINDS[i],"new hero, level preview and two skills")
	menu.party_modal = true
	await capture("party_frost_sunken","all 24 heroes in the party picker with the seafarers equipped")
	menu.party_modal = false
	for stage in range(30,36):
		if not await start_combat(stage,SEA_PARTY): continue
		await capture("chapter_%02d_combat" % (stage+1),"natural first encounter with new scenery, heroes and monsters")
		if stage==35:
			var elapsed := 0.0
			while b.boss.is_empty() and b.state=="battle" and elapsed<600:
				b._process(0.1)
				elapsed += 0.1
			verify(not b.boss.is_empty(),"natural final route reaches the Abyss Sovereign")
			if not b.boss.is_empty():
				for frame in range(45): b._process(0.1)
				await capture("abyss_sovereign","Abyss Sovereign after the full five encounters")
				b.paused = true
				await capture("paused","paused final boss battle")
				b.paused = false
				p.reduce_motion = true
				await capture("reduced_motion","final boss battle with decorative motion disabled")
				p.reduce_motion = false
	await leave_battle()
	menu.queue_free()
	menu = null
	await process_frame
	var scenery := SceneryCanvas.new()
	root.add_child(scenery)
	for stage in range(30,36):
		scenery.stage = stage
		await capture("scenery_%02d_scroll" % (stage+1),"scroll extremes and clipped preview gutters",scenery)
	var report := FileAccess.open(OUT.path_join("capture_results.json"),FileAccess.WRITE)
	report.store_string(JSON.stringify({"passed":not failed,"version":ProjectSettings.get_setting("application/config/version"),"engine":Engine.get_version_info(),"type":"native Compatibility PNG fixtures; no gameplay video","captures":captures},"\t")+"\n")
	report.close()
	scenery.queue_free()
	await process_frame
	quit(1 if failed else 0)
