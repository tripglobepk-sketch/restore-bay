extends Node
## Rewarded ads through the web portal host (Playgama Bridge, GameMonetize or
## CrazyGames). A reward is granted only after the host confirms the ad was
## watched to the end. Android builds ship without an ad plugin, so the offer is
## hidden there rather than faked.

const REWARD_COINS := 150
const OFFER_COOLDOWN := 150.0

signal reward_granted(amount: int)

var _pending := false
var _pending_callback: Callable = Callable()


func _ready() -> void:
	HostBridge.ad_result.connect(_on_ad_result)


func is_available() -> bool:
	return OS.has_feature("web") and HostBridge.rewarded_supported


## Rewarded ads are special offers, not a constant button.
func can_offer() -> bool:
	if not is_available() or _pending:
		return false
	var ready_at := float(SaveManager.data.get("rewarded_ready_at", 0.0))
	return Time.get_unix_time_from_system() >= ready_at


func mark_offered() -> void:
	SaveManager.data["rewarded_ready_at"] = Time.get_unix_time_from_system() + OFFER_COOLDOWN
	SaveManager.save_profile()


func show_rewarded(on_granted: Callable) -> void:
	if not is_available() or _pending:
		if on_granted.is_valid():
			on_granted.call(false)
		return
	_pending = true
	_pending_callback = on_granted
	HostBridge.request_rewarded()


func _on_ad_result(kind: String, ok: bool) -> void:
	if kind != "rewarded" or not _pending:
		return
	_pending = false
	var cb := _pending_callback
	_pending_callback = Callable()
	if ok:
		deliver_reward()
	if cb.is_valid():
		cb.call(ok)


func deliver_reward() -> void:
	SaveManager.add_coins(REWARD_COINS)
	reward_granted.emit(REWARD_COINS)
