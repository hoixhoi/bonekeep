extends SceneTree
## Reproducible PNG review, using an isolated profile and desktop renderer.
var menu: Node
var failed := false
var captures: Array[Dictionary] = []
const OUT = "res://previews/v27_corrected/legacy_review"

func _initialize() -> void: call_deferred("run")

func capture(label: String) -> void:
	menu.queue_redraw()
	if is_instance_valid(menu.battle): menu.battle.queue_redraw()
	for i in range(3):
		await process_frame
		await RenderingServer.frame_post_draw
	var result := root.get_texture().get_image().save_png(OUT.path_join(label+".png"))
	failed = failed or result != OK
	captures.append({"name":label,"png_result":result})
	print("CAPTURE ",label,": ",result)

func run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT))
	var p: Node = root.get_node("Progress")
	p.save_path="user://v27_capture.cfg"
	p.party.assign([16,17,18,19])
	p.coins=12640
	p.gems=512
	menu=load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.set_process(false)
	await capture("camp")
	menu.show_page("stages")
	menu.stage_page=4
	for i in range(27): p.stars[i]=3
	await capture("winter_campaign")
	menu.selected_stage=27
	menu.stage_modal=true
	await capture("frostfall_details")
	menu.show_page("heroes")
	menu.hero_page=4
	menu.selected_hero=17
	await capture("rune_witch_skills")
	menu.party_modal=true
	menu.party_page=2
	await capture("twenty_hero_party")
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
		await capture("chapter_%02d_combat" % (stage+1))
		if stage==27:
			# Capture the genuine final encounter after normal route simulation.
			while b.boss.is_empty() and b.state=="battle" and elapsed<600:
				b._process(0.1)
				elapsed+=0.1
			for i in range(45): b._process(0.1)
			await capture("frost_king_battle")
			b.paused=true
			await capture("frostfall_paused")
			b.paused=false
			p.reduce_motion=true
			await capture("frostfall_reduced_motion")
			p.reduce_motion=false
		menu._return_from_battle()
		await process_frame
	var file := FileAccess.open(OUT.path_join("capture_results.json"),FileAccess.WRITE)
	file.store_string(JSON.stringify({"passed":not failed,"captures":captures},"\t")+"\n")
	file.close()
	menu.queue_free()
	await process_frame
	quit(1 if failed else 0)
