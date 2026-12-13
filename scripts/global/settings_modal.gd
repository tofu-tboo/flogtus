extends Node

const FONT_LICENSE: Resource = preload("res://fonts/press_start_2p_license.tres")

@onready var _overlay: Control = $CanvasLayer/Overlay
@onready var _panel: PanelContainer = $CanvasLayer/Overlay/Center/Panel
@onready var _controls: VBoxContainer = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls
@onready var _effect_volume: HSlider = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/EffectVolume
@onready var _music_volume: HSlider = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/MusicVolume
@onready var _vibration: CheckButton = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Vibration
@onready var _effects: CheckButton = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Effects
@onready var _theme: Button = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Theme
@onready var _license: RichTextLabel = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/LicenseText
@onready var _close: Button = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Close
@onready var _status: Label = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Status

var _was_paused: bool = false
var _quit_on_back: bool = true

func _ready() -> void:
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
	$CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/License.pressed.connect(show_license)
	_close.pressed.connect(back)
	get_viewport().size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	_panel.custom_minimum_size = Vector2(minf(164.0, maxf(0.0, size.x - 16.0)), minf(264.0, maxf(0.0, size.y - 16.0)))

func is_open() -> bool:
	return _overlay.visible

func open() -> bool:
	if is_open():
		return true
	if not Curtain.is_clear():
		return false
	_was_paused = get_tree().paused
	_quit_on_back = get_tree().quit_on_go_back
	get_tree().quit_on_go_back = false
	_refresh()
	$CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Title.text = "Settings"
	_controls.show()
	_license.hide()
	_status.hide()
	_close.text = "Close"
	_overlay.show()
	get_tree().paused = true
	return true

func close() -> bool:
	if not is_open():
		return true
	var error: Error = GameSettings.save_preferences()
	if error != OK:
		_status.text = "Save failed"
		_status.show()
		push_warning("Settings save failed: " + error_string(error))
		return false
	_overlay.hide()
	get_tree().paused = _was_paused
	get_tree().quit_on_go_back = _quit_on_back
	return true

func _refresh() -> void:
	_effect_volume.set_value_no_signal(_effect_volume.min_value if GameSettings.effect_volume <= 0.0 else linear_to_db(GameSettings.effect_volume))
	_music_volume.set_value_no_signal(_music_volume.min_value if GameSettings.music_volume <= 0.0 else linear_to_db(GameSettings.music_volume))
	_vibration.set_pressed_no_signal(GameSettings.vibration_enabled)
	_effects.set_pressed_no_signal(GameSettings.effects_enabled)
	_theme.text = "Theme: " + ScreenPalette.THEME_NAMES[GameSettings.theme] + " >"

func show_license() -> void:
	_controls.hide()
	$CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Title.text = "Font license"
	_license.text = FONT_LICENSE.get_meta(&"text")
	_license.scroll_to_line(0)
	_license.show()
	_close.text = "Back"

func back() -> void:
	if _license.visible:
		_license.hide()
		$CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Title.text = "Settings"
		_controls.show()
		_close.text = "Close"
	else:
		close()

func _input(event: InputEvent) -> void:
	if is_open() and event.is_action_pressed(&"ui_cancel"):
		back()
		get_viewport().set_input_as_handled()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready() and is_open():
		# Restore automatic quitting after the window finishes dispatching Back.
		back.call_deferred()
