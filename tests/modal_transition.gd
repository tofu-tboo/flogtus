extends SceneTree

var failures: int = 0
var open_finished: bool = false
var close_finished: bool = false
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	run.call_deferred()
func open_modal(modal: Node) -> void:
	check(await modal.open(), "Opening completes successfully")
	open_finished = true
func close_modal(modal: Node) -> void:
	check(await modal.close(), "Closing completes successfully")
	close_finished = true
func send_cancel() -> void:
	var event: InputEventAction = InputEventAction.new()
	event.action = &"ui_cancel"
	event.pressed = true
	root.push_input(event, true)
func click(position: Vector2) -> void:
	for pressed: bool in [true, false]:
		var event: InputEventMouseButton = InputEventMouseButton.new()
		event.position = position
		event.button_index = MOUSE_BUTTON_LEFT
		event.pressed = pressed
		root.push_input(event, true)
func run() -> void:
	await create_timer(0.8).timeout
	var modal: Node = root.get_node_or_null("SettingsModal")
	if modal == null or not modal.has_method("is_transitioning"):
		check(false, "Modal must expose its transition state")
		quit(1)
		return
	var had_file: bool = FileAccess.file_exists("user://settings.cfg")
	var original: PackedByteArray = FileAccess.get_file_as_bytes("user://settings.cfg") if had_file else PackedByteArray()
	var layer: CanvasLayer = modal.get_node("CanvasLayer")
	var panel: Control = modal.get_node("CanvasLayer/Overlay/Center/Panel")
	var toggle: CheckButton = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/Vibration")
	root.get_node("VisualEffects").enabled = false
	open_modal(modal)
	check(modal.is_transitioning() and not open_finished and paused, "Opening is asynchronous and pauses immediately")
	check(panel.get_global_transform_with_canvas().origin.y + panel.size.y <= 0, "Panel starts fully above viewport")
	check(not await modal.close() and not await modal.open(), "Overlapping requests are rejected")
	var previous: bool = toggle.button_pressed
	click(toggle.get_global_transform_with_canvas() * (toggle.size * 0.5))
	send_cancel()
	modal.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	root.go_back_requested.emit()
	check(toggle.button_pressed == previous and modal.is_open(), "Input during entry cannot toggle or dismiss")
	await create_timer(0.12).timeout
	check(layer.offset.y < 0.0 and layer.offset.y > -root.get_visible_rect().size.y, "Entry travels downward toward center")
	click(toggle.get_global_transform_with_canvas() * (toggle.size * 0.5))
	check(toggle.button_pressed == previous, "Visible controls remain blocked midway through entry")
	await create_timer(0.3).timeout
	check(open_finished and not modal.is_transitioning() and layer.offset.is_zero_approx(), "Entry settles at center with effects disabled")
	click(toggle.get_global_transform_with_canvas() * (toggle.size * 0.5))
	check(toggle.button_pressed != previous, "Controls become usable after entry")
	close_modal(modal)
	check(modal.is_transitioning() and modal.is_open() and paused and not close_finished, "Exit retains overlay and pause until completion")
	var current: bool = toggle.button_pressed
	click(toggle.get_global_transform_with_canvas() * (toggle.size * 0.5))
	send_cancel()
	check(toggle.button_pressed == current, "Exit blocks control input")
	await create_timer(0.1).timeout
	check(layer.offset.y > 0.0, "Exit moves downward")
	root.size = Vector2i(320, 180)
	await create_timer(0.25).timeout
	check(close_finished and not modal.is_open() and not paused and quit_on_go_back, "Exit restores policies only when complete")
	await modal.open()
	check(layer.offset.is_zero_approx(), "Reopen after resize returns to center")
	await modal.close()
	await modal.open()
	var header: Control = modal.get_node("CanvasLayer/Overlay/Center/Panel/HeaderAnchor/TitlePanel")
	click(header.get_global_transform_with_canvas() * Vector2(header.size.x * 0.5, 2.0))
	check(modal.is_open() and not modal.is_transitioning(), "Protruding header counts as inside")
	click(panel.get_global_transform_with_canvas() * Vector2(panel.size.x * 0.5, panel.size.y - 3.0))
	check(modal.is_open() and not modal.is_transitioning(), "Inside body press does not dismiss")
	click(Vector2(2, root.get_visible_rect().size.y * 0.5))
	check(modal.is_transitioning() and paused, "Outside mouse press begins exit and retains pause")
	await create_timer(0.35).timeout
	check(not modal.is_open() and not paused, "Outside mouse press dismisses only after exit")
	await modal.close()
	await modal.open()
	for pressed: bool in [true, false]:
		var touch: InputEventScreenTouch = InputEventScreenTouch.new()
		touch.position = Vector2(2, root.get_visible_rect().size.y * 0.5)
		touch.pressed = pressed
		root.push_input(touch, true)
	await create_timer(0.35).timeout
	check(not modal.is_open() and not paused, "Outside touch dismisses the modal")
	await modal.close()
	if had_file:
		var file: FileAccess = FileAccess.open("user://settings.cfg", FileAccess.WRITE)
		file.store_buffer(original)
		file.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://settings.cfg"))
	print("MODAL_TRANSITION_RESULT failures=", failures)
	quit(1 if failures else 0)
