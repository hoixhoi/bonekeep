extends SceneTree
## Interactive Sky review using a separate save filename, never player progress.
func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var progress := root.get_node("Progress")
	progress.save_path = "user://sky_ruins_v26_preview.cfg"
	progress.party.assign([12,13,14,15])
	progress.hero_ranks.fill(12)
	progress.skill_ranks.fill(3)
	progress.stars.fill(3)
	progress.stars[23] = 0
	progress.coins = 5320
	progress.gems = 173
	progress.auto_enabled = false
	progress.default_speed = 1
	progress.show_damage = true
	progress.reduce_motion = false
	var menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	menu.show_page("stages")
	menu.stage_page = 3
