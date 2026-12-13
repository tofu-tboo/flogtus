extends Node

const THEME_NAMES: PackedStringArray = ["Default", "Reverse", "Jungle", "Autumn", "Rainy", "Blossom", "Retro"]
const THEME_COLORS: Dictionary = {
	"Jungle": [Color("#235333"), Color("#d5eea5")],
	"Autumn": [Color("#4e4034"), Color("#e8d8b5")],
	"Retro": [Color("#49385c"), Color("#f4deb1")],
	"Rainy": [Color("#304653"), Color("#dce7ea")],
	"Blossom": [Color("#85536e"), Color("#f1dfe7")],
}

var _base_dark: Color
var _base_light: Color
var _initializing: bool = true

@export var dark_color: Color = Color(0.184314, 0.243137, 0.203922):
	set(value):
		if not _can_change() or not _valid_color(value):
			return
		dark_color = value
		_sync_colors()
@export var light_color: Color = Color(1.0, 0.992157, 0.976471):
	set(value):
		if not _can_change() or not _valid_color(value):
			return
		light_color = value
		_sync_colors()

@onready var _material: ShaderMaterial = $CanvasLayer/PaletteRect.material

func _ready() -> void:
	_base_dark = dark_color
	_base_light = light_color
	set_theme(GameSettings.theme)
	_initializing = false
	_sync_colors()

func set_theme(index: int) -> bool:
	if index < 0 or index >= THEME_NAMES.size():
		return false
	if index < 2:
		return set_colors(_base_dark if index == 0 else _base_light, _base_light if index == 0 else _base_dark)
	var colors: Array = THEME_COLORS[THEME_NAMES[index]]
	return set_colors(colors[0], colors[1])

func set_colors(dark: Color, light: Color) -> bool:
	if not _can_change() or not _valid_color(dark) or not _valid_color(light):
		return false
	dark_color = dark
	light_color = light
	return true

func _can_change() -> bool:
	return _initializing or Curtain.is_clear()

func _valid_color(value: Color) -> bool:
	return is_finite(value.r) and is_finite(value.g) and is_finite(value.b) and value.a == 1.0

func _sync_colors() -> void:
	if not is_node_ready():
		return
	_material.set_shader_parameter(&"dark_color", dark_color)
	_material.set_shader_parameter(&"light_color", light_color)
