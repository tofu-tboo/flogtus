extends SceneTree

var failures: int = 0
class InputProbe extends Node:
	var events: int = 0
	func _input(_event: InputEvent) -> void:
		events += 1

func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	if "--startup-theme-check" in OS.get_cmdline_user_args():
		check_startup.call_deferred()
		return
	run.call_deferred()

func check_startup() -> void:
	check(root.get_node("GameSettings").theme == 1, "Saved theme is loaded before startup reveal")
	check(root.get_node("ScreenPalette").dark_color.r > 0.9, "Saved theme colors apply before startup reveal")
	check(not root.get_node("Curtain").is_clear(), "Theme is restored while startup curtain still covers")
	quit(1 if failures else 0)
func run() -> void:
	var modal: Node = root.get_node_or_null("SettingsModal")
	var settings: Node = root.get_node_or_null("GameSettings")
	var effects: Node = root.get_node_or_null("VisualEffects")
	if modal == null or settings == null or effects == null:
		check(false, "SettingsModal, GameSettings and VisualEffects autoloads are required")
		quit(1)
		return
	var had_file: bool = FileAccess.file_exists("user://settings.cfg")
	var original: PackedByteArray = FileAccess.get_file_as_bytes("user://settings.cfg") if had_file else PackedByteArray()
	await create_timer(0.8).timeout
	check(modal.get_node("CanvasLayer").layer == 100, "Modal layer 100 is far below curtain 1000")
	check(not modal.is_open(), "Modal starts hidden")
	check(modal.open(), "Open succeeds when curtain clear")
	for button: Node in modal.find_children("*", "BaseButton", true, false):
		check(button.focus_mode == Control.FOCUS_NONE, "Modal buttons do not accept focus: " + str(button.name))
	check(paused, "Modal pauses underlying game")
	var input_probe: InputProbe = InputProbe.new()
	root.add_child(input_probe)
	var key: InputEventKey = InputEventKey.new()
	key.keycode = KEY_A
	key.pressed = true
	root.push_input(key, true)
	check(input_probe.events == 0, "Underlying game input is blocked while modal is open")
	check(not quit_on_go_back, "Device Back does not automatically quit while modal is open")
	check(modal.open(), "Repeated open is idempotent")
	var effects_slider: HSlider = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/EffectVolume")
	var music_slider: HSlider = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/MusicVolume")
	effects_slider.value = -45.0
	music_slider.value = -15.0
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effect")), -45.0), "Effects slider applies dB travel to Effect bus")
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("BGM")), -15.0), "Music slider applies dB travel to BGM bus")
	for db: float in [-45.0, -30.0, -15.0]:
		effects_slider.value = db
		check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effect")), db), "Equal slider increments yield equal dB increments")
	effects_slider.value = -60.0
	check(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Effect")) == 0.0, "Minimum slider position is exact silence")
	effects_slider.value = 0.0
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Effect")), 0.0), "Maximum slider position is unity gain")
	check(is_equal_approx(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("BGM")), -15.0), "Effects slider does not change music bus")
	effects_slider.value = -45.0
	check(not AudioServer.is_bus_mute(0), "Settings do not mute Master")
	var node: Node2D = Node2D.new()
	node.process_mode = Node.PROCESS_MODE_ALWAYS
	node.scale = Vector2(2, 3)
	root.add_child(node)
	effects.enabled = true
	effects.slosh(node)
	await create_timer(0.1).timeout
	check(not node.scale.is_equal_approx(Vector2(2, 3)), "Global component owns slosh scaling")
	effects.enabled = false
	check(node.scale.is_equal_approx(Vector2(2, 3)), "Disable restores original scale immediately")
	effects.slosh(node)
	await create_timer(0.1).timeout
	check(node.scale.is_equal_approx(Vector2(2, 3)), "Disabled slosh does not animate")
	effects.enabled = true
	effects.slosh(node)
	await create_timer(2.1).timeout
	check(effects._active.is_empty() and node.scale.is_equal_approx(Vector2(2, 3)), "Natural completion restores scale and removes effect tracking")
	effects.slosh(node)
	effects.slosh(node)
	check(effects._active.size() == 1, "Replacement does not accumulate effects")
	node.queue_free()
	await process_frame
	check(effects._active.is_empty(), "Freed target cleans up global effect tracking")
	settings.vibration_enabled = false
	settings.effects_enabled = false
	check(settings.set_theme(1), "Theme changes while modal pauses game")
	check(root.get_node("ScreenPalette").dark_color.r > 0.9, "Reverse theme is applied")
	modal.show_license()
	check(modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/LicenseText").text.contains("SIL OPEN FONT LICENSE"), "License accessible in modal")
	modal.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	root.go_back_requested.emit()
	await process_frame
	await process_frame
	check(modal.is_open(), "License Back returns to settings")
	check(not modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/LicenseText").visible, "Device Back exits license view first")
	check(modal.close(), "Close saves preferences")
	check(not paused, "Close restores unpaused state")
	check(quit_on_go_back, "Close restores automatic device Back policy")
	var child_output: Array = []
	var result: int = OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "tests/settings_modal.gd", "--", "--startup-theme-check"], child_output, true)
	check(result == 0, "New process restores saved theme at startup: " + str(child_output))
	settings.set_effect_volume(1.0)
	settings.load_preferences()
	check(is_equal_approx(settings.effect_volume, db_to_linear(-45.0)) and not settings.vibration_enabled and not settings.effects_enabled and settings.theme == 1, "Preferences reload correctly")
	paused = true
	modal.open()
	check(is_equal_approx(effects_slider.value, -45.0), "Reloaded linear gain displays its dB position without double conversion")
	modal.close()
	check(paused, "Previously paused state preserved")
	paused = false
	var curtain: Node = root.get_node("Curtain")
	await curtain.fade_out()
	check(not modal.open(), "Cannot open during curtain coverage")
	check(not settings.set_theme(0), "Covered curtain locks theme changes")
	await curtain.fade_in()
	check(curtain.is_clear(), "Essential curtain remains active when effects disabled")
	var bad: ConfigFile = ConfigFile.new()
	bad.set_value("settings", "effect_volume", "invalid")
	bad.set_value("settings", "music_volume", NAN)
	bad.set_value("settings", "theme", 99)
	bad.set_value("settings", "vibration", "yes")
	bad.save("user://settings.cfg")
	settings.load_preferences()
	check(settings.effect_volume == 1.0 and settings.music_volume == 1.0 and settings.theme == 0 and settings.vibration_enabled, "Malformed settings safely use defaults")
	modal.open()
	modal.show_license()
	modal.close()
	modal.open()
	check(modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Title").text == "Settings", "Reopening resets the license title")
	var close_button: Button = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Close")
	for pressed: bool in [true, false]:
		var click: InputEventMouseButton = InputEventMouseButton.new()
		click.position = close_button.get_global_rect().get_center()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click, true)
	check(not modal.is_open() and not paused, "Native close button receives input while underlying game is paused")
	modal.open()
	modal.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not quit_on_go_back, "Device Back keeps quitting disabled until window dispatch completes")
	root.go_back_requested.emit()
	await process_frame
	await process_frame
	check(not modal.is_open() and quit_on_go_back, "Deferred device Back closes modal and restores policy without quitting")
	input_probe.queue_free()
	if had_file:
		var file: FileAccess = FileAccess.open("user://settings.cfg", FileAccess.WRITE)
		file.store_buffer(original)
		file.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://settings.cfg"))
	print("SETTINGS_MODAL_RESULT failures=", failures)
	quit(1 if failures else 0)
