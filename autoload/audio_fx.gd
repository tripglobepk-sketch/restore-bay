extends Node
## Sound effects, looping tool sounds and background music.
## Every sample was synthesised for this game (see tools/audio_gen.py).

const SFX_DIR := "res://assets/audio/sfx/"
const SFX_NAMES := ["ui_click", "ui_back", "ui_pop", "ui_error", "spray", "vacuum", "scrub",
	"polish", "foam", "splash", "coin", "star", "success", "level_complete", "unlock",
	"whoosh", "reward"]

var _streams: Dictionary = {}
var _pool: Array[AudioStreamPlayer] = []
var _next := 0
var _loop_player: AudioStreamPlayer
var _loop_name := ""
var _music_player: AudioStreamPlayer
var _music_name := ""
var _music_fade := 0.0
var _music_target := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_ensure_bus("SFX")
	_ensure_bus("Music")
	for n in SFX_NAMES:
		var path: String = SFX_DIR + n + ".wav"
		if ResourceLoader.exists(path):
			_streams[n] = load(path)
	for i in 10:
		var p := AudioStreamPlayer.new()
		p.bus = "SFX"
		add_child(p)
		_pool.append(p)
	_loop_player = AudioStreamPlayer.new()
	_loop_player.bus = "SFX"
	add_child(_loop_player)
	_music_player = AudioStreamPlayer.new()
	_music_player.bus = "Music"
	add_child(_music_player)
	apply_settings()


func _ensure_bus(bus_name: String) -> void:
	if AudioServer.get_bus_index(bus_name) == -1:
		AudioServer.add_bus()
		var idx := AudioServer.bus_count - 1
		AudioServer.set_bus_name(idx, bus_name)
		AudioServer.set_bus_send(idx, "Master")


func _process(delta: float) -> void:
	if _music_player.playing and not is_equal_approx(_music_player.volume_db, _music_target):
		_music_player.volume_db = move_toward(_music_player.volume_db, _music_target, delta * 60.0)
	if not _music_player.playing and _music_target > -50.0 and _music_name != "":
		_music_player.play()


func apply_settings() -> void:
	var s: Dictionary = SaveManager.settings()
	var sfx_vol := clampf(float(s.get("sfx", 0.9)), 0.0, 1.0)
	var mus_vol := clampf(float(s.get("music", 0.7)), 0.0, 1.0)
	var sfx_bus := AudioServer.get_bus_index("SFX")
	var mus_bus := AudioServer.get_bus_index("Music")
	AudioServer.set_bus_volume_db(sfx_bus, linear_to_db(maxf(sfx_vol, 0.0001)))
	AudioServer.set_bus_mute(sfx_bus, sfx_vol <= 0.001)
	AudioServer.set_bus_volume_db(mus_bus, linear_to_db(maxf(mus_vol * 0.8, 0.0001)))
	AudioServer.set_bus_mute(mus_bus, mus_vol <= 0.001)


func _looped(stream: AudioStream) -> AudioStream:
	if stream is AudioStreamWAV:
		var w := stream as AudioStreamWAV
		w.loop_mode = AudioStreamWAV.LOOP_FORWARD
		w.loop_begin = 0
		w.loop_end = int(w.get_length() * w.mix_rate)
	return stream


func play(name: String, pitch: float = 1.0, volume_db: float = 0.0) -> void:
	if not _streams.has(name):
		return
	var p := _pool[_next]
	_next = (_next + 1) % _pool.size()
	p.stream = _streams[name]
	p.pitch_scale = pitch
	p.volume_db = volume_db
	p.play()


func start_loop(name: String) -> void:
	if name == "" or not _streams.has(name) or _loop_name == name:
		return
	_loop_name = name
	_loop_player.stop()
	_loop_player.stream = _looped(_streams[name])
	_loop_player.volume_db = -6.0
	_loop_player.play()


func stop_loop() -> void:
	if _loop_name == "":
		return
	_loop_name = ""
	_loop_player.stop()


func play_music(track: String) -> void:
	if track == _music_name and _music_player.playing:
		return
	_music_name = track
	var path := "res://assets/audio/music_" + track + ".wav"
	if not ResourceLoader.exists(path):
		return
	_music_player.stop()
	_music_player.stream = _looped(load(path))
	_music_player.volume_db = -40.0
	_music_target = -10.0
	_music_player.play()


func stop_music() -> void:
	_music_target = -50.0
	_music_name = ""
