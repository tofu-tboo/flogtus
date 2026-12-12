extends Node

const SAVE_PATH: String = "user://settings.cfg"

var effect_volume: float = 1.0
var music_volume: float = 1.0
var vibration_enabled: bool = true
var theme: int = 0
var effects_enabled: bool:
	get:
		return VisualEffects.enabled
	set(value):
		VisualEffects.enabled = value

func _ready() -> void:
	load_preferences()

func set_effect_volume(value: float) -> void:
	if is_finite(value):
		effect_volume = clampf(value, 0.0, 1.0)
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(&"Effect"), effect_volume)

func set_music_volume(value: float) -> void:
	if is_finite(value):
		music_volume = clampf(value, 0.0, 1.0)
		AudioServer.set_bus_volume_linear(AudioServer.get_bus_index(&"BGM"), music_volume)

func set_theme(index: int) -> bool:
	if not ScreenPalette.set_theme(index):
		return false
	theme = index
	return true

func vibrate() -> void:
	if vibration_enabled and OS.has_feature("mobile"):
		Input.vibrate_handheld(20)

func save_preferences() -> Error:
	var config: ConfigFile = ConfigFile.new()
	for key: String in ["effect_volume", "music_volume", "vibration", "theme", "effects"]:
		var value: Variant
		match key:
			"effect_volume": value = effect_volume
			"music_volume": value = music_volume
			"vibration": value = vibration_enabled
			"theme": value = theme
			"effects": value = effects_enabled
		config.set_value("settings", key, value)
	return config.save(SAVE_PATH)

func load_preferences() -> void:
	var config: ConfigFile = ConfigFile.new()
	var error: Error = config.load(SAVE_PATH)
	if error != OK and error != ERR_FILE_NOT_FOUND:
		push_warning("Settings could not be loaded; using defaults: " + error_string(error))
		config = ConfigFile.new()
	set_effect_volume(_volume(config.get_value("settings", "effect_volume", 1.0)))
	set_music_volume(_volume(config.get_value("settings", "music_volume", 1.0)))
	var vibration: Variant = config.get_value("settings", "vibration", true)
	vibration_enabled = vibration if vibration is bool else true
	var effects: Variant = config.get_value("settings", "effects", true)
	effects_enabled = effects if effects is bool else true
	var selected: Variant = config.get_value("settings", "theme", 0)
	theme = selected if selected is int and selected >= 0 and selected < 2 else 0
	if is_instance_valid(ScreenPalette) and ScreenPalette.is_node_ready():
		set_theme(theme)

func _volume(value: Variant) -> float:
	if (value is float or value is int) and is_finite(float(value)):
		return clampf(float(value), 0.0, 1.0)
	return 1.0
