extends SceneTree
## Exercise real menu and battle routing, then measure the mixed stereo output.
const SAVE := "user://audio_v30_check.cfg"
const Mixer = preload("res://tools/audio_test.gd")
var checks := 0
var failed := false
var menu: Node
var audio: Node
var capture := AudioEffectCapture.new()
var events: Array[String] = []


func _initialize() -> void:
	call_deferred("run")


func verify(ok: bool, label: String) -> void:
	checks += 1
	if not ok:
		failed = true
		printerr("FAIL: ", label)


func toggle(index: int) -> void:
	var event := InputEventScreenTouch.new()
	event.position = menu._option_rect(index).get_center()
	event.pressed = true
	menu._input(event)


func peak(seconds := 0.2) -> float:
	# Read fresh frames instead of relying on simulated combat or display time.
	var count := int(AudioServer.get_mix_rate() * seconds)
	var timeout := Time.get_ticks_msec() + 3000
	while not capture.can_get_buffer(count) and Time.get_ticks_msec() < timeout:
		await process_frame
	if not capture.can_get_buffer(count):
		verify(false,"audio mixer produced frames")
		return 0.0
	var level := 0.0
	for frame in capture.get_buffer(count):
		level = maxf(level,maxf(absf(frame.x),absf(frame.y)))
	return level


func run() -> void:
	var progress := root.get_node("Progress")
	progress.save_path = SAVE
	var bus_slot := AudioServer.get_bus_effect_count(0)
	capture.buffer_length = 1.0
	AudioServer.add_bus_effect(0,capture)
	menu = load("res://scenes/game.tscn").instantiate()
	root.add_child(menu)
	audio = menu.audio
	await process_frame
	verify(audio.current == "camp" and audio.music.camp.playing,"startup theme")
	for key in audio.music:
		var stream: AudioStreamOggVorbis = audio.music[key].stream
		verify(stream.get_length() > 3.0 and stream.loop == (key in audio.THEMES),"valid music and loop mode "+key)
	for key in audio.effects:
		var sample: AudioStreamWAV = audio.effects[key].stream
		verify(sample.mix_rate == 48000 and sample.get_length() > 0.1,"valid effect "+key)
	await Mixer.drain(self)
	capture.clear_buffer()
	var level := await peak()
	verify(level > 0.001 and level < 1.0,"music reaches stereo output without clipping")
	var camp: AudioStreamPlayer = audio.music.camp
	camp.seek(camp.stream.get_length() - 0.15)
	await Mixer.drain(self)
	capture.clear_buffer()
	verify(await peak() > 0.001 and camp.playing and camp.get_playback_position() < 2.0,"camp loops across its endpoint")
	menu.show_page("options")
	verify(audio.effects.tap.playing,"menu navigation click")
	toggle(5)
	verify(not progress.effects_enabled and not audio.effects.tap.playing and audio.music.camp.playing,"effects mute independent of music")
	toggle(6)
	verify(not progress.music_enabled and not audio.music.camp.playing and progress.skill_sound,"both mutes leave skill audio on")
	progress.music_enabled = true
	progress.effects_enabled = true
	progress.load_progress()
	verify(not progress.music_enabled and not progress.effects_enabled and progress.skill_sound,"independent mute preferences reload")
	await Mixer.drain(self)
	capture.clear_buffer()
	verify(await peak() < 0.00001,"muted session is silent")
	toggle(5)
	await Mixer.drain(self)
	capture.clear_buffer()
	audio.play_effect("warning")
	verify(await peak() > 0.01,"effects audible with music off")
	toggle(6)
	verify(audio.music.camp.playing,"music restarts on enabling")
	toggle(4)
	verify(menu.start_stage(0),"campaign starts")
	var b: Node = menu.battle
	b.set_process(false)
	verify(b.sound.muted and audio.current == "road" and audio.music.road.playing,"campaign respects individual skill mute")
	audio._process(1.0)
	verify(not audio.music.camp.playing and audio.music.road.playing,"old loop stops after crossfade")
	b.start_battle()
	b.speed = 2
	b.paused = true
	b._process(0.01)
	verify(audio.frozen and audio.music.road.stream_paused and b.sound.frozen,"pause freezes both audio layers")
	await Mixer.drain(self)
	capture.clear_buffer()
	verify(await peak() < 0.00001,"paused mix is silent")
	b.paused = false
	b._process(0.01)
	verify(not audio.frozen and not audio.music.road.stream_paused and audio.music.road.pitch_scale == 1.0,"resume at normal pitch during double speed")
	capture.clear_buffer()
	verify(await peak() > 0.001,"music resumes audibly")
	b.paused = true
	b._process(0.01)
	menu._return_from_battle()
	verify(not audio.frozen and audio.current == "camp" and audio.music.camp.playing,"retreat from pause restores menu audio")
	await process_frame
	menu.show_page("options")
	toggle(4)
	verify(menu.start_stage(30,true),"sea practice starts")
	b = menu.battle
	b.set_process(false)
	verify(not b.sound.muted and audio.current == "reach" and audio.music.reach.playing,"sea practice music and spatial sound")
	for i in range(40,48):
		var sample: AudioStreamWAV = b.sound.samples["skill_%d" % i]
		verify(sample.mix_rate == 48000 and not sample.stereo and sample.get_length() > 0.2,"seafarer positional sample %d" % i)
	b.presentation.enabled = false
	b.road.phase = "boss"
	b._spawn_boss()
	verify(audio.current == "boss" and audio.music.boss.playing and audio.effects.roar.playing,"boss introduction")
	b.sound_effect.connect(func(kind: String): events.append(kind))
	b._begin_threat(b.boss,"slam")
	b.boss.anim = b.boss.windup - 0.4
	b._process(0.01)
	b._process(0.01)
	verify(events.count("warning") == 1,"single warning per actionable NOW")
	b._response_success("Guard",true,"Blocked")
	verify(events.count("success") == 1,"perfect response confirmation")
	# Stress the combined music, effects and spatial buses beyond a normal party.
	capture.clear_buffer()
	for i in range(40,48):
		b.sound.cue("skill_%d" % i, Vector2(200 if i%2 == 0 else 664,690))
	for key in ["strike","hit","bow"]: audio.play_effect(key)
	var combined := await peak(0.75)
	verify(combined > 0.15 and combined < 0.86,"busy mix stays within the master limiter ceiling")
	b._finish_run(true)
	verify(audio.current == "victory" and audio.music.victory.playing,"practice victory")
	menu._return_from_battle()
	await process_frame
	verify(menu.start_trial() and audio.current == "road","original trial uses road music")
	menu.battle._finish_run(false)
	verify(audio.current == "defeat" and audio.music.defeat.playing,"defeat ending")
	menu._return_from_battle()
	audio._process(1.0)
	verify(audio.current == "camp" and audio.music.values().filter(func(v): return v.playing).size() == 1,"rapid transitions leave just one theme")
	menu.queue_free()
	AudioServer.remove_bus_effect(0,bus_slot)
	await Mixer.drain(self)
	DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE))
	print("AUDIO_V30_CHECK: ", "FAIL" if failed else "PASS", " (", checks, " assertions)")
	quit(1 if failed else 0)
