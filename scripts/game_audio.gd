extends Node
## One soundtrack for the whole menu/battle session. Playback runs on real time,
## independent of combat speed, hit stops and encounter boundaries.

const THEMES := ["camp", "road", "reach", "boss"]
const RESULTS := ["victory", "defeat"]
const EFFECT_DB := {
	"tap": -11.0, "success": -7.0, "warning": -6.0, "roar": -10.0,
	"strike": -14.0, "hit": -15.0, "bow": -14.0,
}
const FADE_SECONDS := 0.75
const MUSIC_DB := -8.0
const RESULT_DB := -4.0

var music: Dictionary[String, AudioStreamPlayer] = {}
var effects: Dictionary[String, AudioStreamPlayer] = {}
var current := ""
var frozen := false


func _ready() -> void:
	for key in THEMES + RESULTS:
		var path := "res://assets/audio/music/%s.ogg" % key
		# Support both exported resources and headless checks before editor import.
		var track := ResourceLoader.load(path) as AudioStreamOggVorbis if ResourceLoader.exists(path) else AudioStreamOggVorbis.load_from_file(path)
		track.loop = key in THEMES
		music[key] = _player(track)
	for key in EFFECT_DB:
		var path := "res://assets/audio/effects/%s.wav" % key
		var sample := ResourceLoader.load(path) as AudioStreamWAV if ResourceLoader.exists(path) else AudioStreamWAV.load_from_file(path)
		effects[key] = _player(sample)
		effects[key].volume_db = EFFECT_DB[key]
	Progress.changed.connect(_sync_settings)
	play_music("camp")


func _player(stream: AudioStream) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.stream = stream
	add_child(player)
	return player


func _sync_settings() -> void:
	if not Progress.effects_enabled:
		for voice in effects.values(): voice.stop()
	if not Progress.music_enabled:
		for voice in music.values(): voice.stop()
	elif current in THEMES and not music[current].playing:
		_start_track()


func play_music(key: String) -> void:
	if current == key: return
	current = key
	if Progress.music_enabled and not music[key].playing:
		_start_track()


func _start_track() -> void:
	var player := music[current]
	# Let the first note of each result fanfare through immediately.
	player.volume_linear = 0.0 if current in THEMES else db_to_linear(RESULT_DB)
	player.play()
	player.stream_paused = frozen


func _process(delta: float) -> void:
	if frozen: return
	for key in music:
		var player := music[key]
		if not player.playing: continue
		var level := db_to_linear(MUSIC_DB if key in THEMES else RESULT_DB)
		var target := level if key == current else 0.0
		if target > 0 and is_equal_approx(player.volume_linear, target): continue
		player.volume_linear = move_toward(player.volume_linear, target, level * delta / FADE_SECONDS)
		if target == 0.0 and is_zero_approx(player.volume_linear): player.stop()


func play_effect(key: String) -> void:
	# One voice per sound keeps volleys and party-wide hits from stacking.
	if frozen or not Progress.effects_enabled or effects[key].playing: return
	effects[key].play()


func boss_arrived() -> void:
	play_music("boss")
	play_effect("roar")


func set_frozen(value: bool) -> void:
	if frozen == value: return
	frozen = value
	for voice in music.values() + effects.values():
		if voice.playing or voice.stream_paused: voice.stream_paused = frozen


func back_to_menu() -> void:
	for voice in effects.values(): voice.stop()
	set_frozen(false)
	play_music("camp")
