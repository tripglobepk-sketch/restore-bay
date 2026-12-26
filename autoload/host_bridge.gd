extends Node
## Connects the game to web portals (Playgama Bridge, GameMonetize, CrazyGames)
## and handles host pause, audio, cloud profile and reward-ad results.
## On Android and in headless tests it is a quiet stub.

signal ad_result(kind: String, ok: bool)
signal host_event(name: String, data: Dictionary)

var mode := "native"
var platform_name := ""
var language := "en"
var host_ready := false
var ads_supported := false
var rewarded_supported := false
var audio_enabled := true
var host_paused := false
var uses_external_storage := false

var _js := false
var _rcb: JavaScriptObject = null
var _poll_clock := 0.0
var _cloud_profile := ""


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if OS.has_feature("web"):
		_setup_web()


func _setup_web() -> void:
	_js = true
	var cb := JavaScriptBridge.create_callback(_on_js_callback)
	_rcb = cb
	JavaScriptBridge.eval("window.RestoreBayGodot = window.RestoreBayGodot || {};", true)
	var iface: Variant = JavaScriptBridge.get_interface("RestoreBayGodot")
	if iface != null:
		iface.onEvent = cb
	var raw: Variant = JavaScriptBridge.eval("window.RestoreBayHost ? JSON.stringify(window.RestoreBayHost.info()) : ''", true)
	var info: Dictionary = _parse_dict(raw)
	_apply_info(info)


func _apply_info(info: Dictionary) -> void:
	if info.is_empty():
		return
	mode = String(info.get("mode", "local"))
	platform_name = String(info.get("platform", ""))
	language = String(info.get("language", "en"))
	host_ready = bool(info.get("ready", false))
	uses_external_storage = bool(info.get("usesStorage", false))
	ads_supported = bool(info.get("interstitialSupported", false)) or bool(info.get("rewardedSupported", false))
	rewarded_supported = bool(info.get("rewardedSupported", false)) and mode in ["bridge", "gamemonetize", "crazygames"]
	audio_enabled = bool(info.get("audioEnabled", true))
	host_paused = bool(info.get("paused", false))
	var cloud: Variant = JavaScriptBridge.eval("window.RestoreBayHost ? (window.RestoreBayHost.cloudProfile || '') : ''", true)
	if cloud != null and String(cloud) != "":
		_cloud_profile = String(cloud)


func _parse_dict(raw: Variant) -> Dictionary:
	if raw == null:
		return {}
	var text := String(raw)
	if text == "":
		return {}
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) == TYPE_DICTIONARY:
		return parsed as Dictionary
	return {}


## Awaited by main before loading the save so cloud progress arrives first.
func initialise() -> void:
	if not _js:
		host_ready = true
		return
	# The web shell awaits RestoreBayHost.init() before starting the engine.
	for i in 180:
		if host_ready:
			break
		await get_tree().process_frame
		var raw: Variant = JavaScriptBridge.eval("window.RestoreBayHost ? JSON.stringify(window.RestoreBayHost.info()) : ''", true)
		_apply_info(_parse_dict(raw))
	if not host_ready:
		mode = "local"
		uses_external_storage = false
		ads_supported = false
		rewarded_supported = false
	host_ready = true
	if host_paused and is_inside_tree():
		get_tree().paused = true
	var audio: Node = get_node_or_null("/root/AudioFX")
	if audio != null and audio.has_method("apply_settings"):
		audio.apply_settings()


func _process(delta: float) -> void:
	if not _js or not host_ready:
		return
	_poll_clock += delta
	if _poll_clock < 0.08:
		return
	_poll_clock = 0.0
	var raw: Variant = JavaScriptBridge.eval("window.RestoreBayHost ? window.RestoreBayHost.poll() : ''", true)
	if raw == null:
		return
	var text := String(raw)
	if text == "":
		return
	var parsed: Variant = JSON.parse_string(text)
	if typeof(parsed) != TYPE_ARRAY:
		return
	for item in (parsed as Array):
		if typeof(item) == TYPE_DICTIONARY:
			_handle_event(item as Dictionary)


func _on_js_callback(args: Array) -> void:
	if args.is_empty():
		return
	var parsed: Variant = JSON.parse_string(String(args[0]))
	if typeof(parsed) == TYPE_DICTIONARY:
		_handle_event(parsed as Dictionary)


func _handle_event(ev: Dictionary) -> void:
	var ev_name := String(ev.get("name", ""))
	var data_v: Variant = ev.get("data", {})
	var data: Dictionary = data_v if typeof(data_v) == TYPE_DICTIONARY else {}
	match ev_name:
		"pause":
			_apply_pause(bool(data.get("paused", false)))
		"audio":
			_apply_audio(bool(data.get("enabled", true)))
		"ad_result":
			ad_result.emit(String(data.get("kind", "")), bool(data.get("ok", false)))
	host_event.emit(ev_name, data)


func _apply_pause(paused: bool) -> void:
	if host_paused == paused:
		return
	host_paused = paused
	if is_inside_tree():
		get_tree().paused = paused
	var audio: Node = get_node_or_null("/root/AudioFX")
	if audio != null and audio.has_method("apply_settings"):
		audio.apply_settings()
	host_event.emit("pause_changed", {"paused": paused})


func _apply_audio(enabled: bool) -> void:
	if audio_enabled == enabled:
		return
	audio_enabled = enabled
	var audio: Node = get_node_or_null("/root/AudioFX")
	if audio != null and audio.has_method("apply_settings"):
		audio.apply_settings()
	host_event.emit("audio_changed", {"enabled": enabled})


# ------------------------------------------------------------------ web calls
func _eval(code: String) -> Variant:
	if not _js:
		return null
	return JavaScriptBridge.eval(code, true)


func cloud_profile() -> String:
	return _cloud_profile


func save_cloud(json: String) -> void:
	if mode == "bridge" or uses_external_storage:
		var quoted := JSON.stringify(json)
		_eval("window.RestoreBayHost && window.RestoreBayHost.saveProfile(%s);" % quoted)


func clear_cloud() -> void:
	# Defaults are written on the next save; profile key stays under the same name.
	pass


func request_interstitial() -> void:
	if ads_supported or mode in ["bridge", "gamemonetize", "crazygames"]:
		_eval("window.RestoreBayHost && window.RestoreBayHost.showInterstitial();")


func request_start_ad() -> void:
	if mode in ["gamemonetize", "bridge", "crazygames"]:
		_eval("window.RestoreBayHost && window.RestoreBayHost.requestStartAd();")


func request_rewarded() -> void:
	if not rewarded_supported:
		ad_result.emit("rewarded", false)
		return
	_eval("window.RestoreBayHost && window.RestoreBayHost.showRewarded();")


func game_ready() -> void:
	_eval("window.RestoreBayHost && window.RestoreBayHost.gameReady();")


func send_message(name: String, data: Dictionary = {}) -> void:
	if not _js:
		return
	var data_code := "undefined"
	if not data.is_empty():
		data_code = JSON.stringify(data)
	_eval("window.RestoreBayHost && window.RestoreBayHost.sendMessage(%s, %s);" % [JSON.stringify(name), data_code])


func is_hosted() -> bool:
	return mode in ["bridge", "gamemonetize", "crazygames"]


func is_mock_bridge() -> bool:
	return _js and mode == "bridge" and platform_name == "mock"
