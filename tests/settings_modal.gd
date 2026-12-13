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
	if "--startup-extra-theme-check" in OS.get_cmdline_user_args():
		check_extra_startup.call_deferred()
		return
	if "--startup-theme-check" in OS.get_cmdline_user_args():
		check_startup.call_deferred()
		return
	run.call_deferred()

func check_extra_startup() -> void:
	var palette: Node = root.get_node("ScreenPalette")
	check(root.get_node("GameSettings").theme == 5, "Additional saved theme loads at startup")
	check(palette.dark_color.is_equal_approx(Color("#85536e")) and palette.light_color.is_equal_approx(Color("#f1dfe7")), "Blossom colors load before reveal")
	check(not root.get_node("Curtain").is_clear(), "Additional theme restores under the covered curtain")
	quit(1 if failures else 0)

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
	check(await modal.open(), "Open succeeds when curtain clear")
	var heading: Control = modal.find_child("TitlePanel", true, false)
	var frame: Control = modal.get_node("CanvasLayer/Overlay/Center/Panel")
	check(is_equal_approx(heading.get_global_rect().get_center().y, frame.get_global_rect().position.y), "Half of heading extends above the modal")
	check(is_equal_approx(heading.get_global_rect().get_center().x, frame.get_global_rect().get_center().x), "Heading centered horizontally")
	check(heading.size.y >= 30.0, "Heading has increased height and padding")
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
	check(await modal.open(), "Repeated open is idempotent")
	var effects_slider: HSlider = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/EffectVolume")
	var music_slider: HSlider = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/MusicVolume")
	check(effects_slider.get_theme_stylebox("grabber_area").get_minimum_size().y == 4.0, "Filled slider track is 4 pixels high")
	check(effects_slider.get_theme_stylebox("slider").get_minimum_size().y == 4.0, "Unfilled slider track is 4 pixels high")
	var expected_sizes: Array[Vector2i] = [Vector2i(14, 14), Vector2i(14, 14), Vector2i(20, 20), Vector2i(20, 20), Vector2i(26, 28), Vector2i(26, 28)]
	var test_values: Array[float] = [-60.0, -41.0, -40.0, -21.0, -20.0, 0.0]
	for i: int in range(test_values.size()):
		effects_slider.value = test_values[i]
		var grabber: Texture2D = effects_slider.get_theme_icon("grabber")
		check(grabber.get_image().get_used_rect().size == expected_sizes[i], "Flower stage matches slider third at " + str(test_values[i]))
		check(grabber.get_size() == Vector2(28, 28), "All flower stages keep identical control bounds")
	check(modal.get_node("CanvasLayer/Overlay/Center/Panel/HeaderAnchor/TitlePanel/Title").get_theme_font_size("font_size") == 10, "Header font size retained")
	check(modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/EffectLabel").get_theme_font_size("font_size") == 7, "Body font size reduced")
	var previous_volume: float = settings.effect_volume
	effects_slider.set_display_value(-30.0)
	check(settings.effect_volume == previous_volume, "Silent refresh does not change stored volume")
	check(effects_slider.get_theme_icon("grabber").get_image().get_used_rect().size == Vector2i(20, 20), "Silent refresh updates flower stage")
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
	var controls: Node = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls")
	check(controls.get_child(-1).name == "Theme", "Theme is the final settings item")
	var palette: Node = root.get_node("ScreenPalette")
	check(palette.THEME_NAMES == PackedStringArray(["Default", "Reverse", "Jungle", "Autumn", "Rainy", "Blossom", "Retro"]), "Seven theme names and order match")
	var pairs: Array[String] = []
	for index: int in range(7):
		check(settings.set_theme(index), "Theme selection accepted: " + str(index))
		var pair: String = palette.dark_color.to_html(false) + ":" + palette.light_color.to_html(false)
		check(not pairs.has(pair), "Each theme has a distinct palette")
		pairs.append(pair)
		var dark_luma: float = palette.dark_color.srgb_to_linear().get_luminance()
		var light_luma: float = palette.light_color.srgb_to_linear().get_luminance()
		check((maxf(dark_luma, light_luma) + 0.05) / (minf(dark_luma, light_luma) + 0.05) >= 4.5, "Theme contrast is at least 4.5:1")
		check(settings.save_preferences() == OK, "Theme saves")
		settings.load_preferences()
		check(settings.theme == index, "Theme index reloads: " + str(index))
	check(settings.set_theme(5), "Select Blossom for startup check")
	check(settings.save_preferences() == OK, "Save Blossom for startup check")
	var extra_output: Array = []
	var extra_result: int = OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "tests/settings_modal.gd", "--", "--startup-extra-theme-check"], extra_output, true)
	check(extra_result == 0, "Added theme survives new process startup: " + str(extra_output))
	check(settings.set_theme(0), "Theme cycle starts at Default")
	var theme_button: Button = controls.get_node("Theme")
	for index: int in range(1, 8):
		theme_button.pressed.emit()
		check(settings.theme == index % 7, "Theme button cycles and wraps")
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
	check(await modal.close(), "Close saves preferences")
	check(not paused, "Close restores unpaused state")
	check(quit_on_go_back, "Close restores automatic device Back policy")
	var child_output: Array = []
	var result: int = OS.execute(OS.get_executable_path(), ["--headless", "--path", ProjectSettings.globalize_path("res://"), "--script", "tests/settings_modal.gd", "--", "--startup-theme-check"], child_output, true)
	check(result == 0, "New process restores saved theme at startup: " + str(child_output))
	settings.set_effect_volume(1.0)
	settings.load_preferences()
	check(is_equal_approx(settings.effect_volume, db_to_linear(-45.0)) and not settings.vibration_enabled and not settings.effects_enabled and settings.theme == 1, "Preferences reload correctly")
	paused = true
	await modal.open()
	check(is_equal_approx(effects_slider.value, -45.0), "Reloaded linear gain displays its dB position without double conversion")
	await modal.close()
	check(paused, "Previously paused state preserved")
	paused = false
	var curtain: Node = root.get_node("Curtain")
	await curtain.fade_out()
	check(not await modal.open(), "Cannot open during curtain coverage")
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
	await modal.open()
	modal.show_license()
	await modal.close()
	await modal.open()
	check(modal.get_node("CanvasLayer/Overlay/Center/Panel/HeaderAnchor/TitlePanel/Title").text == "Settings", "Reopening resets the license title")
	var close_button: Button = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Close")
	for pressed: bool in [true, false]:
		var click: InputEventMouseButton = InputEventMouseButton.new()
		click.position = close_button.get_global_rect().get_center()
		click.button_index = MOUSE_BUTTON_LEFT
		click.pressed = pressed
		root.push_input(click, true)
	await create_timer(0.35).timeout
	check(not modal.is_open() and not paused, "Native close button receives input while underlying game is paused")
	await modal.open()
	modal.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	check(not quit_on_go_back, "Device Back keeps quitting disabled until window dispatch completes")
	root.go_back_requested.emit()
	await process_frame
	await process_frame
	await create_timer(0.35).timeout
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
