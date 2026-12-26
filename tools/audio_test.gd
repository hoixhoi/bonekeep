extends RefCounted
## Godot retires playback on the audio thread. Fast headless checks can free an
## entire scene and quit within a single Dummy driver buffer (4096 samples).
static func drain(tree: SceneTree) -> void:
	var end := Time.get_ticks_msec() + ceili(2.0 * 4096 * 1000 / AudioServer.get_mix_rate())
	while Time.get_ticks_msec() < end:
		await tree.process_frame
