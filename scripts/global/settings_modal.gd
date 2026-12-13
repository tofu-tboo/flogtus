extends Node

const FONT_LICENSE: Resource = preload("res://fonts/press_start_2p_license.tres")
const ENTER_DURATION: float = 0.3
const EXIT_DURATION: float = 0.25
const LotusSlider = preload("res://scripts/ui/lotus_slider.gd")

@onready var _canvas: CanvasLayer = $CanvasLayer
@onready var _overlay: Control = $CanvasLayer/Overlay
@onready var _panel: PanelContainer = $CanvasLayer/Overlay/Center/Panel
@onready var _title_panel: PanelContainer = $CanvasLayer/Overlay/Center/Panel/HeaderAnchor/TitlePanel
@onready var _title: Label = $CanvasLayer/Overlay/Center/Panel/HeaderAnchor/TitlePanel/Title
@onready var _controls: VBoxContainer = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls
@onready var _effect_volume: LotusSlider = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/EffectVolume
@onready var _music_volume: LotusSlider = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/MusicVolume
@onready var _vibration: CheckButton = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Vibration
@onready var _effects: CheckButton = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Effects
@onready var _theme: Button = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Theme
@onready var _license: RichTextLabel = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/LicenseText
@onready var _close: Button = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Close
@onready var _status: Label = $CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Status

var _was_paused: bool = false
var _quit_on_back: bool = true
var _busy: bool = false
var _slide: float = 0.0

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
	_panel.resized.connect(_layout_title)
	_title_panel.minimum_size_changed.connect(_fit)
	_fit()

func _fit() -> void:
	var size: Vector2 = get_viewport().get_visible_rect().size
	var header_height: float = _title_panel.get_combined_minimum_size().y
	_panel.custom_minimum_size = Vector2(minf(164.0, maxf(0.0, size.x - 16.0)), minf(272.0, maxf(0.0, size.y - header_height - 16.0)))
	_layout_title()
	_set_slide(_slide)

func _layout_title() -> void:
	_title_panel.size = _title_panel.get_combined_minimum_size()
	var style: StyleBox = _panel.get_theme_stylebox(&"panel")
	_title_panel.position = Vector2(
		(_panel.size.x - _title_panel.size.x) * 0.5 - style.get_margin(SIDE_LEFT),
		-_title_panel.size.y * 0.5 - style.get_margin(SIDE_TOP))

func is_open() -> bool:
	return _overlay.visible

func is_transitioning() -> bool:
	return _busy

func open() -> bool:
	if _busy:
		return false
	if is_open():
		return true
	if not Curtain.is_clear():
		return false
	_was_paused = get_tree().paused
	_quit_on_back = get_tree().quit_on_go_back
	get_tree().quit_on_go_back = false
	_refresh()
	_title.text = "Settings"
	_controls.show()
	_license.hide()
	_status.hide()
	_close.text = "Close"
	_busy = true
	_set_slide(-1.0)
	_overlay.show()
	get_tree().paused = true
	var tween: Tween = create_tween()
	tween.tween_method(_set_slide, -1.0, 0.0, ENTER_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	await tween.finished
	_set_slide(0.0)
	_busy = false
	return true

func close() -> bool:
	if _busy:
		return false
	if not is_open():
		return true
	var error: Error = GameSettings.save_preferences()
	if error != OK:
		_status.text = "Save failed"
		_status.show()
		push_warning("Settings save failed: " + error_string(error))
		return false
	_busy = true
	var tween: Tween = create_tween()
	tween.tween_method(_set_slide, 0.0, 1.0, EXIT_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tween.finished
	_overlay.hide()
	_set_slide(0.0)
	get_tree().paused = _was_paused
	get_tree().quit_on_go_back = _quit_on_back
	_busy = false
	return true

func _set_slide(value: float) -> void:
	_slide = value
	_canvas.offset.y = value * get_viewport().get_visible_rect().size.y

func _refresh() -> void:
	_effect_volume.set_display_value(_effect_volume.min_value if GameSettings.effect_volume <= 0.0 else linear_to_db(GameSettings.effect_volume))
	_music_volume.set_display_value(_music_volume.min_value if GameSettings.music_volume <= 0.0 else linear_to_db(GameSettings.music_volume))
	_vibration.set_pressed_no_signal(GameSettings.vibration_enabled)
	_effects.set_pressed_no_signal(GameSettings.effects_enabled)
	_theme.text = "Theme: " + ScreenPalette.THEME_NAMES[GameSettings.theme] + " >"

func show_license() -> void:
	if _busy:
		return
	_controls.hide()
	_title.text = "Font license"
	_license.text = FONT_LICENSE.get_meta(&"text")
	_license.scroll_to_line(0)
	_license.show()
	_close.text = "Back"

func back() -> void:
	if _busy:
		return
	if _license.visible:
		_license.hide()
		_title.text = "Settings"
		_controls.show()
		_close.text = "Close"
	else:
		await close()

func _input(event: InputEvent) -> void:
	if _busy:
		get_viewport().set_input_as_handled()
		return
	if not is_open():
		return
	if event.is_action_pressed(&"ui_cancel"):
		back()
		get_viewport().set_input_as_handled()
		return
	var point: Vector2
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		point = event.position
	elif event is InputEventScreenTouch and event.pressed:
		point = event.position
	else:
		return
	for region: Control in [_panel, _title_panel]:
		var local_point: Vector2 = region.get_global_transform_with_canvas().affine_inverse() * point
		if Rect2(Vector2.ZERO, region.size).has_point(local_point):
			return
	get_viewport().set_input_as_handled()
	close()

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST and is_node_ready() and is_open() and not _busy:
		# Restore automatic quitting after the window finishes dispatching Back.
		back.call_deferred()
