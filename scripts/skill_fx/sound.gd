extends Node
## Screen-positioned skill audio. The dry and reflected voices share one mono sample.
const CUES := ["fire_charge", "fire_flight", "fire_hit", "vault_lift", "vault_hit",
	"hymn", "chime", "suppress", "break", "slash_draw", "slash_hit", "slash_splash",
	"skill_1", "skill_3", "skill_4", "skill_5", "skill_6", "skill_7", "skill_8", "skill_9",
	"skill_10", "skill_11", "skill_12", "skill_13", "skill_14", "skill_15", "skill_16",
	"skill_17", "skill_18", "skill_19", "skill_20", "skill_21", "skill_22", "skill_23",
	"skill_24", "skill_25", "skill_26", "skill_27", "skill_28", "skill_29", "skill_30",
	"skill_32", "skill_34", "skill_35", "skill_37", "skill_38", "skill_39",
	"skill_40", "skill_41", "skill_42", "skill_43", "skill_44", "skill_45", "skill_46", "skill_47",
	"launch_7", "launch_12", "launch_14", "launch_18", "launch_24", "launch_28", "launch_30", "launch_38"]
# One quiet return from across the field gives each impact a sense of space.
const RETURNS := {"fire_hit":0.185, "vault_hit":0.124, "hymn":0.151, "suppress":0.235,
	"break":0.117, "slash_hit":0.164, "slash_splash":0.109}
const CHORD := [1.0, 1.25992, 1.49831, 2.0]
const VOICES := 24
const DIRECTORY := "res://assets/skill_audio"
var bus_name: StringName
var muted := false:
	set(value):
		muted = value
		if muted: _silence()

var samples := {}
var echoes: Array[Dictionary] = []
var voices: Array[AudioStreamPlayer3D] = []
var moving := {}
var pending: Array[AudioStreamPlayer3D] = []
var chime := 0
var frozen := false

func _ready() -> void:
	# Limit only this battle's effects when several impacts coincide.
	bus_name = "SkillFX_%d" % get_instance_id()
	var bus := AudioServer.bus_count
	AudioServer.add_bus()
	AudioServer.set_bus_name(bus,bus_name)
	var limiter := AudioEffectHardLimiter.new()
	limiter.ceiling_db = -1.8
	AudioServer.add_bus_effect(bus,limiter)
	# Godot's 3D mixer needs a camera in the listener's own viewport. The two
	# transparent visual layers each have a separate, unrelated camera.
	if get_viewport().get_camera_3d() == null:
		var camera := Camera3D.new()
		add_child(camera)
		camera.make_current()
	var listener := AudioListener3D.new()
	add_child(listener)
	listener.make_current()
	for kind in CUES:
		var path := DIRECTORY.path_join(kind + ".wav")
		# Exports remap WAV paths to imported AudioStreamWAV resources.
		var sample := ResourceLoader.load(path) as AudioStreamWAV if ResourceLoader.exists(path) else AudioStreamWAV.load_from_file(path)
		if sample != null: samples[kind] = sample
	for i in VOICES:
		var voice := AudioStreamPlayer3D.new()
		voice.bus = bus_name
		voice.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		voice.panning_strength = 1.6
		add_child(voice)
		voices.append(voice)

func _exit_tree() -> void:
	var bus := AudioServer.get_bus_index(bus_name)
	if bus > 0: AudioServer.remove_bus(bus)

func _physics_process(delta: float) -> void:
	if frozen: return
	for i in range(echoes.size()-1,-1,-1):
		var echo := echoes[i]
		echo.left -= delta
		if echo.left <= 0.0:
			_play(echo.kind,echo.at,true)
			echoes.remove_at(i)

func _location(at: Vector2) -> Vector3:
	# A little depth follows the road perspective. Keep far-side cues audible
	# on both speakers instead of hard-panning the edges of the portrait field.
	return Vector3((at.x - 432.0) / 100.0, 0.0, -3.2 + (at.y - 680.0) / 500.0)

func cue(kind: String, at: Vector2) -> void:
	if muted or frozen or not samples.has(kind): return
	if kind == "hymn": chime = 0
	if moving.has(kind): stop_motion(kind)
	_play(kind, at, false)
	# Schedule returns on the physics clock. This also supports compressed WAV
	# imports whose data cannot be padded with silence like raw PCM.
	var delay: float = RETURNS.get(kind,0.146 if kind.begins_with("skill_") else 0.0)
	if delay > 0 and echoes.size() < VOICES:
		echoes.append({"kind":kind, "at":Vector2(864-at.x,at.y), "left":delay})

func _play(kind: String, at: Vector2, reflected: bool) -> void:
	for voice in voices:
		if voice.playing: continue
		for previous in moving.keys():
			if moving[previous] == voice: moving.erase(previous)
		voice.position = _location(at)
		voice.stream = samples[kind]
		voice.pitch_scale = 0.993 if reflected else 1.0
		voice.volume_db = -16.0 if reflected else -2.0
		if kind == "chime":
			voice.pitch_scale = CHORD[chime % CHORD.size()]
			chime += 1
		if kind.begins_with("launch_") or kind in ["fire_flight", "vault_lift", "slash_draw"]:
			moving[kind] = voice
		elif kind == "skill_23" and not reflected:
			# If the dodge succeeds, the existing growl moves with the wolf.
			moving["fang"] = voice
		voice.play()
		return

func follow(kind: String, at: Vector2) -> void:
	if moving.has(kind) and not frozen:
		moving[kind].position = _location(at)

func stop_motion(kind: String) -> void:
	if kind == "fang":
		moving.erase(kind) # Let the growl decay at the last position.
		return
	if moving.has(kind):
		pending.erase(moving[kind])
		moving[kind].stop()
		moving.erase(kind)

func set_frozen(value: bool) -> void:
	if frozen == value: return
	frozen = value
	for voice in voices:
		# A new 3D voice starts on the next physics frame and cannot be
		# paused yet. Hold it for resume if the game paused on that same tick.
		if frozen and voice.playing and is_zero_approx(voice.get_playback_position()):
			voice.stop()
			pending.append(voice)
		elif voice.playing or voice.stream_paused:
			voice.stream_paused = frozen
	if not frozen:
		for voice in pending: voice.play()
		pending.clear()

func _silence() -> void:
	for voice in voices:
		voice.stop()
		voice.stream_paused = false
	pending.clear()
	moving.clear()
	echoes.clear()
	chime = 0

func clear() -> void:
	_silence()
	frozen = false
