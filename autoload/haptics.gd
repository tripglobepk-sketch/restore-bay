extends Node
## Short vibration pulses for supported phones. Silently ignored elsewhere.

func buzz(ms: int = 18) -> void:
	if not bool(SaveManager.settings().get("haptics", true)):
		return
	if OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios"):
		Input.vibrate_handheld(clampi(ms, 1, 200))


func tap() -> void:
	buzz(14)


func success() -> void:
	buzz(40)
