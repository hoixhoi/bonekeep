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
	progress.save_path = "user://small_heroes_capture_v7.cfg"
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
	await capture("v7_campaign.png")
	menu.selected_stage = 11
	menu.stage_modal = true
	await capture("v7_stage_detail.png")
	menu.show_page("heroes")
	menu.selected_hero = 6
	await capture("v7_heroes.png")
	menu.party_modal = true
	await capture("v7_party.png")
	menu.show_page("home")
	await capture("v7_camp.png")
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
		await capture("v7_stage_%02d.png" % (stage+1))
		if stage == 11:
			while battle.road.phase != "boss" and battle.state == "battle" and elapsed < 500:
				battle._process(0.1)
				elapsed += 0.1
			for i in range(45): battle._process(0.1)
			await capture("v7_final_boss.png")
		menu._return_from_battle()
		await process_frame
	for suffix in ["", ".tmp"]:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(progress.save_path+suffix))
	quit()
