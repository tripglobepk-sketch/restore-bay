extends Node
## Persistent player profile: money, progress, upgrades, settings, statistics.
## The profile is a plain dictionary stored as JSON in user://.

signal coins_changed(value: int)
signal progress_changed()
signal achievement_unlocked(id: String)

const SAVE_PATH := "user://restore_bay_profile.json"
const SAVE_VERSION := 1

var data: Dictionary = {}
var _booted := false


func _ready() -> void:
	if OS.has_feature("web"):
		# Web builds wait for HostBridge to load portal/cloud storage first.
		data = _defaults()
	else:
		load_profile()


## Called once by main after portal storage has finished loading.
func boot() -> void:
	if _booted:
		return
	_booted = true
	load_profile()
	coins_changed.emit(coins())
	progress_changed.emit()


func _defaults() -> Dictionary:
	return {
		"version": SAVE_VERSION,
		"coins": 0,
		"levels": {},          # level id -> {stars, best_score, best_time, plays}
		"tools": {},           # tool id -> level (1 = standard)
		"achievements": [],    # unlocked ids
		"stats": {
			"restored": 0,
			"trash": 0,
			"coins_earned": 0,
			"stars": 0,
			"strokes": 0,
			"wasted": 0,
			"play_seconds": 0.0,
			"sessions": 0,
		},
		"settings": {"music": 0.7, "sfx": 0.9, "haptics": true, "muted": false},
		"daily": {"last_ts": 0, "streak": 0},
		"contract_day": -1,
		"bay_level": 0,
		"rewarded_ready_at": 0.0,
		"selected_level": 0,
	}


func load_profile() -> void:
	data = _defaults()
	if HostBridge.uses_external_storage:
		var cloud := HostBridge.cloud_profile()
		if cloud != "":
			var cloud_parsed: Variant = JSON.parse_string(cloud)
			if typeof(cloud_parsed) == TYPE_DICTIONARY:
				data = _merge(_defaults(), cloud_parsed as Dictionary)
				data["version"] = SAVE_VERSION
		return
	if not FileAccess.file_exists(SAVE_PATH):
		if not OS.has_feature("web"):
			save_profile()
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("profile is damaged, starting a new one")
		save_profile()
		return
	data = _merge(_defaults(), parsed as Dictionary)
	data["version"] = SAVE_VERSION


func _merge(base: Dictionary, over: Dictionary) -> Dictionary:
	var out := base.duplicate(true)
	for k in over.keys():
		if out.has(k) and typeof(out[k]) == TYPE_DICTIONARY and typeof(over[k]) == TYPE_DICTIONARY:
			out[k] = _merge(out[k], over[k])
		else:
			out[k] = over[k]
	return out


func save_profile() -> void:
	if HostBridge.uses_external_storage:
		HostBridge.save_cloud(JSON.stringify(data))
		return
	var f := FileAccess.open(SAVE_PATH + ".tmp", FileAccess.WRITE)
	if f == null:
		push_warning("cannot write profile")
		return
	f.store_string(JSON.stringify(data, "\t"))
	f.flush()
	var error := f.get_error()
	f.close()
	var path := ProjectSettings.globalize_path(SAVE_PATH)
	if error != OK or DirAccess.rename_absolute(path + ".tmp", path) != OK:
		push_warning("could not replace saved profile")


# ------------------------------------------------------------------ money
func coins() -> int:
	return int(data["coins"])


func add_coins(amount: int) -> void:
	data["coins"] = maxi(0, coins() + amount)
	if amount > 0:
		data["stats"]["coins_earned"] = int(data["stats"]["coins_earned"]) + amount
	coins_changed.emit(coins())
	save_profile()
	check_achievements()


func spend_coins(amount: int) -> bool:
	if coins() < amount:
		return false
	data["coins"] = coins() - amount
	coins_changed.emit(coins())
	save_profile()
	return true


# ------------------------------------------------------------------ tools
func tool_level(tool_id: String) -> int:
	return int(data["tools"].get(tool_id, 1))


func upgrade_tool(tool_id: String) -> bool:
	var lvl := tool_level(tool_id)
	if lvl >= GameData.UPGRADES.size():
		return false
	var cost: int = GameData.upgrade_cost(tool_id, lvl)
	if cost < 0 or not spend_coins(cost):
		return false
	data["tools"][tool_id] = lvl + 1
	save_profile()
	check_achievements()
	progress_changed.emit()
	return true


func tool_stats(tool_id: String) -> Dictionary:
	var lvl := clampi(tool_level(tool_id) - 1, 0, GameData.UPGRADES.size() - 1)
	var base: Dictionary = GameData.tool(tool_id).duplicate()
	base["radius"] = float(base["radius"]) * float(GameData.UPGRADES[lvl]["radius"])
	base["power"] = float(base["power"]) * float(GameData.UPGRADES[lvl]["power"])
	return base


# ------------------------------------------------------------------ levels
func level_record(level_id: String) -> Dictionary:
	if not data["levels"].has(level_id):
		return {"stars": 0, "best_score": 0, "best_time": 0.0, "plays": 0}
	return data["levels"][level_id]


func is_level_unlocked(index: int) -> bool:
	if index <= 0:
		return true
	var prev: String = GameData.LEVELS[index - 1]["id"]
	return int(level_record(prev).get("stars", 0)) > 0


func next_level_to_play() -> int:
	for i in GameData.LEVELS.size():
		if not is_level_unlocked(i):
			return i - 1
		if int(level_record(GameData.LEVELS[i]["id"]).get("stars", 0)) == 0:
			return i
	return GameData.LEVELS.size() - 1


func total_stars() -> int:
	var t := 0
	for l in GameData.LEVELS:
		t += int(level_record(l["id"]).get("stars", 0))
	return t


func restored_count() -> int:
	var n := 0
	for l in GameData.LEVELS:
		if int(level_record(l["id"]).get("stars", 0)) > 0:
			n += 1
	return n


func record_result(level_index: int, stars: int, score: int, time: float, trash: int,
		coins: int, strokes: int, wasted: int) -> Dictionary:
	var lvl: Dictionary = GameData.LEVELS[level_index]
	var id: String = lvl["id"]
	var rec := level_record(id)
	var first := int(rec.get("stars", 0)) == 0
	var payload := {
		"stars": maxi(int(rec.get("stars", 0)), stars),
		"best_score": maxi(int(rec.get("best_score", 0)), score),
		"best_time": time if float(rec.get("best_time", 0.0)) == 0.0 else minf(float(rec["best_time"]), time),
		"plays": int(rec.get("plays", 0)) + 1,
	}
	data["levels"][id] = payload
	data["stats"]["restored"] = int(data["stats"]["restored"]) + 1
	data["stats"]["trash"] = int(data["stats"]["trash"]) + trash
	data["stats"]["stars"] = total_stars()
	data["stats"]["strokes"] = int(data["stats"]["strokes"]) + strokes
	data["stats"]["wasted"] = int(data["stats"]["wasted"]) + wasted
	data["stats"]["play_seconds"] = float(data["stats"]["play_seconds"]) + time
	data["stats"]["sessions"] = int(data["stats"]["sessions"]) + 1
	add_coins(coins)
	save_profile()
	progress_changed.emit()
	check_achievements()
	return {"first_clear": first, "stars": payload["stars"], "best_score": payload["best_score"]}


func best_overall_score() -> int:
	var best := 0
	for l in GameData.LEVELS:
		best = maxi(best, int(level_record(l["id"]).get("best_score", 0)))
	return best


# ------------------------------------------------------------------ daily
func daily_available() -> bool:
	var last := int(data["daily"]["last_ts"])
	if last == 0:
		return true
	var now := int(Time.get_unix_time_from_system())
	return now - last >= 20 * 3600


func claim_daily() -> int:
	if not daily_available():
		return 0
	var last := int(data["daily"]["last_ts"])
	var now := int(Time.get_unix_time_from_system())
	var streak := 1
	if last != 0 and now - last < 48 * 3600:
		streak = int(data["daily"]["streak"]) + 1
	data["daily"] = {"last_ts": now, "streak": streak}
	var amount := GameData.DAILY_COINS + mini(streak, 7) * 20
	add_coins(amount)
	save_profile()
	check_achievements()
	return amount


func daily_streak() -> int:
	return int(data["daily"]["streak"])


# ------------------------------------------------------------------ settings
func settings() -> Dictionary:
	return data["settings"]


func set_setting(key: String, value: Variant) -> void:
	data["settings"][key] = value
	save_profile()


# ------------------------------------------------------------------ achievements
func has_achievement(id: String) -> bool:
	return (data["achievements"] as Array).has(id)


func unlock_achievement(id: String) -> void:
	if has_achievement(id):
		return
	data["achievements"].append(id)
	save_profile()
	achievement_unlocked.emit(id)


func check_achievements() -> void:
	var st: Dictionary = data["stats"]
	if int(st["restored"]) >= 1:
		unlock_achievement("first_wash")
	if total_stars() >= 3 and int((data["levels"] as Dictionary).size()) > 0:
		for l in GameData.LEVELS:
			if int(level_record(l["id"]).get("stars", 0)) >= 3:
				unlock_achievement("three_stars")
				break
	if int(st["trash"]) >= 50:
		unlock_achievement("trash_50")
	if int(st["coins_earned"]) >= 1000:
		unlock_achievement("coins_1000")
	if restored_count() >= GameData.LEVELS.size():
		unlock_achievement("all_cars")
	for l in GameData.LEVELS:
		var bt := float(level_record(l["id"]).get("best_time", 0.0))
		if bt > 0.0 and bt < 90.0:
			unlock_achievement("speed_run")
			break
	for t in data["tools"].keys():
		if int(data["tools"][t]) > 1:
			unlock_achievement("upgrade")
			break
	if int(data["daily"]["last_ts"]) > 0:
		unlock_achievement("daily")


func reset_progress() -> void:
	data = _defaults()
	save_profile()
	coins_changed.emit(coins())
	progress_changed.emit()



func upgrade_bay() -> bool:
	var tier := int(data["bay_level"])
	var price := 500 * (tier + 1)
	if tier >= 3 or coins() < price:
		return false
	data["bay_level"] = tier + 1
	data["coins"] = coins() - price
	save_profile()
	coins_changed.emit(coins())
	if tier == 2:
		unlock_achievement("master_bay")
	return true


func contract_day() -> int:
	return floori(Time.get_unix_time_from_system() / 86400.0)


func contract_goal() -> int:
	return 740 + (contract_day() % 4) * 30


func contract_available() -> bool:
	return int(data["contract_day"]) < contract_day()
