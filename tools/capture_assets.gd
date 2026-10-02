extends SceneTree
## Still-image QA only; run with a display, never --headless. Uses an isolated save.
var menu: Node
var progress: Node

func _initialize() -> void:
	call_deferred("run")

func capture(filename: String) -> void:
	menu.queue_redraw()
	if is_instance_valid(menu.battle): menu.battle.queue_redraw()
	await process_frame
	await RenderingServer.frame_post_draw
	var image := root.get_texture().get_image()
	var error := image.save_png("res://previews/" + filename)
	print("CAPTURE ", filename, " ", image.get_size(), " error=",error)

func run() -> void:
	progress = root.get_node("Progress")
	progress.save_path = "user://small_heroes_capture_v11.cfg"
	progress.stars.assign([1,1,1,1,1,1,1,1,1,1,1,0])
	progress.party.assign([4,5,6,7])
	progress.hero_ranks.assign([8,8,8,8,12,12,12,12])
	progress.skill_ranks.assign([2,2,2,2,2,2,2,2,3,3,3,3,3,3,3,3])
	progress.auto_enabled = true
	progress.default_speed = 1
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await process_frame
	menu.show_page("stages")
	menu.stage_page = 1
	await capture("v11_campaign.png")
	menu.selected_stage = 11
	menu.stage_modal = true
	await capture("v11_stage_detail.png")
	menu.show_page("heroes")
	menu.selected_hero = 6
	await capture("v11_heroes.png")
	menu.party_modal = true
	await capture("v11_party.png")
	menu.show_page("home")
	await capture("v11_camp.png")
	menu.show_page("heroes")
	for hero in range(4,8):
		menu.selected_hero=hero
		await capture("v11_hero_%s.png" % ["paladin","rogue","druid","gunner"][hero-4])
	for stage in range(6,12):
		menu.start_stage(stage)
		var battle: Node = menu.battle
		battle.set_process(false)
		var elapsed := 0.0
		while battle.road.phase == "travel" and elapsed < 70:
			battle._process(0.1)
			elapsed += 0.1
		for i in range(65): battle._process(0.1)
		battle.notice_time = 0
		await capture("v11_stage_%02d.png" % (stage+1))
		while battle.road.phase != "boss" and elapsed < 250:
			battle._process(0.05)
			elapsed += 0.05
		if not battle.boss.is_empty():
			var visual: Dictionary=battle.Fighter.sprite(battle.boss.skin,15)
			var size_scale: float=battle.boss.height/visual.base_height
			var foot_x: float=minf(655,838-(visual.region.size.x-visual.pivot.x)*size_scale)
			battle.boss.pos=Vector2(battle.camera_x+foot_x,795)
			battle.Fighter.attack(battle.boss,battle.heroes[0].id,-1,true)
			await capture("v11_boss_%02d.png" % (stage+1))
		menu._return_from_battle()
		await process_frame
	for suffix in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(progress.save_path+suffix))
	quit()
