extends "res://scripts/ui/menu_modal.gd"

const LotusSlider = preload("res://scripts/ui/lotus_slider.gd")

@onready var _effect_volume: LotusSlider = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/EffectVolume
@onready var _music_volume: LotusSlider = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/MusicVolume
@onready var _vibration: CheckButton = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Vibration
@onready var _effects: CheckButton = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Effects
@onready var _theme: Button = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Theme
@onready var _status: Label = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Status
@onready var _close: Button = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Close

func _ready() -> void:
	super._ready()
	_close.pressed.connect(back)
	_effect_volume.value_changed.connect(func(db: float) -> void:
		GameSettings.set_effect_volume(0.0 if db <= _effect_volume.min_value else db_to_linear(db))
	)
	_music_volume.value_changed.connect(func(db: float) -> void:
		GameSettings.set_music_volume(0.0 if db <= _music_volume.min_value else db_to_linear(db))
	)
	_vibration.toggled.connect(func(value: bool) -> void: GameSettings.vibration_enabled = value)
	_effects.toggled.connect(func(value: bool) -> void: GameSettings.effects_enabled = value)
	_theme.pressed.connect(func() -> void:
		GameSettings.set_theme((GameSettings.theme + 1) % ScreenPalette.THEME_NAMES.size())
		_refresh()
	)

func _prepare_open() -> void:
	_refresh()
	_status.hide()

func _can_close() -> bool:
	var error: Error = GameSettings.save_preferences()
	if error == OK:
		return true
	_status.text = "Save failed"
	_status.show()
	push_warning("Settings save failed: " + error_string(error))
	return false

func _refresh() -> void:
	_effect_volume.set_display_value(_effect_volume.min_value if GameSettings.effect_volume <= 0.0 else linear_to_db(GameSettings.effect_volume))
	_music_volume.set_display_value(_music_volume.min_value if GameSettings.music_volume <= 0.0 else linear_to_db(GameSettings.music_volume))
	_vibration.set_pressed_no_signal(GameSettings.vibration_enabled)
	_effects.set_pressed_no_signal(GameSettings.effects_enabled)
	_theme.text = "Theme: " + ScreenPalette.THEME_NAMES[GameSettings.theme] + " >"
