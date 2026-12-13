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
	var values: Dictionary = {"effect_volume": effect_volume, "music_volume": music_volume,
		"vibration": vibration_enabled, "theme": theme, "effects": effects_enabled}
	for key: String in values:
		config.set_value("settings", key, values[key])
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
	var selected_theme: int = selected if selected is int and selected >= 0 and selected < ScreenPalette.THEME_NAMES.size() else 0
	if is_instance_valid(ScreenPalette) and ScreenPalette.is_node_ready():
		set_theme(selected_theme)
	else:
		theme = selected_theme

func _volume(value: Variant) -> float:
	if (value is float or value is int) and is_finite(float(value)):
		return clampf(float(value), 0.0, 1.0)
	return 1.0
