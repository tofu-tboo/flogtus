extends SceneTree

var failures: int = 0
func check(ok: bool, message: String) -> void:
	if not ok:
		failures += 1
		push_error(message)
func _initialize() -> void:
	run.call_deferred()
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
	check(paused, "Modal pauses underlying game")
	check(modal.open(), "Repeated open is idempotent")
	var effects_slider: HSlider = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/EffectVolume")
	var music_slider: HSlider = modal.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/Controls/MusicVolume")
	effects_slider.value = 0.25
	music_slider.value = 0.75
	check(is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("Effect")), 0.25), "Effects volume uses Effect bus")
	check(is_equal_approx(AudioServer.get_bus_volume_linear(AudioServer.get_bus_index("BGM")), 0.75), "Music volume uses BGM bus")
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
	modal.back()
	check(modal.is_open(), "License Back returns to settings")
	check(modal.close(), "Close saves preferences")
	check(not paused, "Close restores unpaused state")
	settings.set_effect_volume(1.0)
	settings.load_preferences()
	check(is_equal_approx(settings.effect_volume, 0.25) and not settings.vibration_enabled and not settings.effects_enabled and settings.theme == 1, "Preferences reload correctly")
	paused = true
	modal.open()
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
	if had_file:
		var file: FileAccess = FileAccess.open("user://settings.cfg", FileAccess.WRITE)
		file.store_buffer(original)
		file.close()
	else:
		DirAccess.remove_absolute(ProjectSettings.globalize_path("user://settings.cfg"))
	print("SETTINGS_MODAL_RESULT failures=", failures)
	quit(1 if failures else 0)
