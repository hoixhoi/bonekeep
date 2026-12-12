extends Node
## Local audio rig for the isolated showcase. Each mono cue includes its room tail.
const CUES := ["fire_charge", "fire_flight", "fire_hit", "vault_lift", "vault_hit",
	"hymn", "chime", "suppress", "break", "slash_draw", "slash_hit", "slash_splash"]
# One quiet return from across the field gives each impact a sense of space.
const RETURNS := {"fire_hit":0.185, "vault_hit":0.124, "hymn":0.151, "suppress":0.235,
	"break":0.117, "slash_hit":0.164, "slash_splash":0.109}
const CHORD := [1.0, 1.25992, 1.49831, 2.0]
const VOICES := 16
var directory := "res://tools/skill_showcase/audio"
var samples := {}
var echoes := {}
var voices: Array[AudioStreamPlayer3D] = []
var moving := {}
var pending: Array[AudioStreamPlayer3D] = []
var chime := 0
var frozen := false

func _ready() -> void:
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
		var sample := AudioStreamWAV.load_from_file(directory.path_join(kind + ".wav"))
		if sample != null:
			samples[kind] = sample
			if RETURNS.has(kind):
				# Samples from synth.py are mono PCM16. Prefix the delay so it
				# stays sample accurate and respects the same pause/clear rules.
				var delay := PackedByteArray()
				delay.resize(2 * roundi(sample.mix_rate * RETURNS[kind]))
				delay.append_array(sample.data)
				var echo := sample.duplicate() as AudioStreamWAV
				echo.data = delay
				echoes[kind] = echo
	for i in VOICES:
		var voice := AudioStreamPlayer3D.new()
		voice.attenuation_model = AudioStreamPlayer3D.ATTENUATION_DISABLED
		voice.panning_strength = 1.6
		add_child(voice)
		voices.append(voice)

func _location(at: Vector2) -> Vector3:
	# A little depth follows the road perspective. Keep far-side cues audible
	# on both speakers instead of hard-panning the edges of the portrait field.
	return Vector3((at.x - 432.0) / 100.0, 0.0, -3.2 + (at.y - 680.0) / 500.0)

func cue(kind: String, at: Vector2) -> void:
	if frozen or not samples.has(kind): return
	if kind == "hymn": chime = 0
	if moving.has(kind): stop_motion(kind)
	_play(kind, at, false)
	if echoes.has(kind):
		_play(kind, Vector2(864 - at.x, at.y), true)

func _play(kind: String, at: Vector2, reflected: bool) -> void:
	for voice in voices:
		if voice.playing: continue
		for previous in moving.keys():
			if moving[previous] == voice: moving.erase(previous)
		voice.position = _location(at)
		voice.stream = echoes[kind] if reflected else samples[kind]
		voice.pitch_scale = 0.993 if reflected else 1.0
		voice.volume_db = -16.0 if reflected else -2.0
		if kind == "chime":
			voice.pitch_scale = CHORD[chime % CHORD.size()]
			chime += 1
		if kind in ["fire_flight", "vault_lift", "slash_draw"]:
			moving[kind] = voice
		voice.play()
		return

func follow(kind: String, at: Vector2) -> void:
	if moving.has(kind) and not frozen:
		moving[kind].position = _location(at)

func stop_motion(kind: String) -> void:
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

func clear() -> void:
	for voice in voices:
		voice.stop()
	pending.clear()
	moving.clear()
	chime = 0
	frozen = false
