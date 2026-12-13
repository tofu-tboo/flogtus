extends Node

const ENTER_DURATION: float = 0.3
const EXIT_DURATION: float = 0.25

@onready var _canvas: CanvasLayer = $CanvasLayer
@onready var _overlay: Control = $CanvasLayer/Overlay
@onready var _panel: PanelContainer = $CanvasLayer/Overlay/Center/Panel
@onready var _title_panel: PanelContainer = $CanvasLayer/Overlay/Center/Panel/HeaderAnchor/TitlePanel
@onready var _title: Label = $CanvasLayer/Overlay/Center/Panel/HeaderAnchor/TitlePanel/Title

var _was_paused: bool = false
var _quit_on_back: bool = true
var _busy: bool = false
var _slide: float = 0.0

func _ready() -> void:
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
	if not Curtain.is_clear() or get_tree().get_nodes_in_group(&"open_modal").size() > 0:
		return false
	_was_paused = get_tree().paused
	_quit_on_back = get_tree().quit_on_go_back
	get_tree().quit_on_go_back = false
	_prepare_open()
	_busy = true
	_set_slide(-1.0)
	add_to_group(&"open_modal")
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
	if not _can_close():
		return false
	_busy = true
	var tween: Tween = create_tween()
	tween.tween_method(_set_slide, 0.0, 1.0, EXIT_DURATION).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	await tween.finished
	_overlay.hide()
	remove_from_group(&"open_modal")
	_set_slide(0.0)
	get_tree().paused = _was_paused
	get_tree().quit_on_go_back = _quit_on_back
	_busy = false
	return true

func _set_slide(value: float) -> void:
	_slide = value
	_canvas.offset.y = value * get_viewport().get_visible_rect().size.y

func _prepare_open() -> void:
	pass

func _can_close() -> bool:
	return true

func back() -> void:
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
