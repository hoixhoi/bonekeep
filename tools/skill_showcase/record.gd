extends SceneTree
## Godot Movie Maker records the mixed positional audio and the actual battle
## viewport together. Optional --stills=DIR skips unrequested render frames.
const Stage = preload("res://tools/skill_showcase/stage.gd")
const LENGTH := 150
const FPS := 30
const PREVIEWS := [25, 36, 42, 47, 52, 60, 68, 73, 81, 92, 108, 133]
const SLASH_PREVIEWS := [25, 36, 41, 44, 45, 47, 49, 52, 55, 58, 65, 76, 89, 110]
const EXPECTED := [
	["fire_charge","fire_flight","fire_hit"],
	["vault_lift","vault_hit"],
	["hymn","chime","chime","chime","chime"],
	["suppress","break"],
	["slash_draw","slash_hit","slash_splash"],
]
var takes := [0, 1, 2, 3]
var stage := Stage.new()
var battle: Node
var current := 0
var sounds: Array[String] = []
var stills := ""
var pending := ""
var failed := false

func _initialize() -> void:
	call_deferred("setup")

func setup() -> void:
	var progress := root.get_node("Progress")
	progress.save_path = "user://showcase.cfg"
	progress.reduce_motion = OS.get_cmdline_user_args().has("--reduced")
	for arg in OS.get_cmdline_user_args():
		if arg == "--skill=power-slash": takes = [Stage.POWER_SLASH]
		if arg.begins_with("--stills="):
			stills = arg.trim_prefix("--stills=")
			DirAccess.make_dir_recursive_absolute(stills)
	battle = load("res://tools/skill_showcase/preview_battle.gd").new()
	battle.campaign_mode = true
	root.add_child(battle)
	battle.set_process(false)
	battle.set_process_input(false)
	battle.played.connect(_on_cue)
	if battle.sound.samples.size() != battle.sound.CUES.size():
		push_error("Missing showcase audio")
		quit(1)

func _on_cue(kind: String, at: Vector2) -> void:
	sounds.append(kind)
	print("CUE ", current, " ", kind, " ", at)

func _process(_delta: float) -> bool:
	if not is_instance_valid(battle): return false
	if not pending.is_empty():
		if root.get_texture().get_image().save_png(pending) != OK: failed = true
		pending = ""
	while current < LENGTH*takes.size():
		var chapter: int = takes[current/LENGTH]
		var tick := current%LENGTH
		if tick == 0:
			sounds.clear()
			stage.setup(battle,chapter)
			battle.take = chapter
		battle.frame = tick
		stage.drive(battle,chapter,tick)
		battle._process(1.0/FPS)
		if tick == LENGTH-1:
			# Fast validation can finish before the realtime mixer plays its tails.
			battle.sound.clear()
			var ok: bool = sounds == EXPECTED[chapter] and battle.cues.is_empty()
			if chapter == 2: ok = ok and battle.heroes[1].hp > 0
			if chapter == 3: ok = ok and battle.response_stats.disrupt == 1
			print("TAKE ",chapter+1," ", "PASS" if ok else "FAIL")
			failed = failed or not ok
		current += 1
		if stills.is_empty(): return false
		if tick in (SLASH_PREVIEWS if chapter == Stage.POWER_SLASH else PREVIEWS):
			pending = stills.path_join("%d-%d.png" % [chapter,tick])
			return false
	print("SHOWCASE ", "FAIL" if failed else "PASS", " frames=",current)
	quit(1 if failed else 0)
	return true
