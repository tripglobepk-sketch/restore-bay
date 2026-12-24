extends Node
## Rewarded ad architecture. Real ad delivery is deliberately not implemented:
## the game ships with monetization disabled. A studio that wants ads supplies a
## plugin that calls `deliver_reward()` when the ad was watched to the end.

const ENABLED := false                     # flip on when a real ad plugin is wired
const REWARD_COINS := 150
const PROVIDER := "none"                   # e.g. "admob", "applovin"

signal reward_granted(amount: int)


func is_available() -> bool:
	if not ENABLED or PROVIDER == "none":
		return false
	return OS.has_feature("mobile")


func show_rewarded(on_granted: Callable) -> void:
	## Never claims to have shown an ad. Without a provider this is a no-op.
	if not is_available():
		push_warning("rewarded ads are not configured")
		return
	# A provider plugin would load the ad here and call deliver_reward() on
	# completion, or on_granted.call(false) if the player skipped it.
	pending_callback = on_granted
	pending_callback.call(false)


var pending_callback: Callable = Callable()


func deliver_reward() -> void:
	SaveManager.add_coins(REWARD_COINS)
	reward_granted.emit(REWARD_COINS)
	if pending_callback.is_valid():
		pending_callback.call(true)
		pending_callback = Callable()
