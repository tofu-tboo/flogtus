extends SceneTree

var failures: int = 0
var frog_spawn: Vector2
var frog_spawns: int = 0
var frog_hidden_on_spawn: bool = false
var frog_inactive_on_spawn: bool = false
var start_completed: bool = false
var touch_mode: bool = "--touch" in OS.get_cmdline_user_args()

func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	start.call_deferred()

func track_start(scene: Node) -> void:
	await scene._start_game()
	start_completed = true

func start() -> void:
	Engine.max_fps = 0
	seed(42)
	var scene: Node = load("res://scenes/main2.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	await process_frame
	var manager: Node = scene.get_node_or_null("DirectionManager")
	check(manager != null and manager.get_class() == "Node", "Presentation manager must be a Node")
	if manager == null:
		quit(1)
		return
	var frog_class = load("res://scripts/frog/frog.gd")
	var leaf_class = load("res://scripts/platform/lotus_leaf.gd")
	var title: Label = scene.find_child("TitleLabel", true, false)
	check(title.get_theme_font("font").get_font_name() == "Press Start 2P", "main2 must use Press Start 2P")
	check(scene.find_child("LeaderboardButton", true, false) == null, "Leaderboard must be removed")
	if not scene.has_method("_start_game"):
		check(false, "main2 must connect Play to offscreen entry")
		quit(1)
		return
	for _frame: int in range(Engine.physics_ticks_per_second * 5):
		if not root.gui_disable_input:
			break
		await physics_frame
	check(not root.gui_disable_input, "Startup curtain releases menu input")
	var play: Button = scene.find_child("PlayButton", true, false)
	check(scene.find_children("*", "Camera2D", true, false).is_empty(), "Main2 must not contain a gameplay camera")
	check(frog_class.instance == null, "No frog before Play")
	check(root.get_canvas_transform().is_equal_approx(Transform2D.IDENTITY), "World and viewport origins align")
	check(scene.get_node("FloatingGenerator").active_window.end.y < 0.0, "Generation window remains above the viewport")
	check(scene.get_node("FloatingGenerator")._spawn_order > 0, "Generation starts before Play")
	var indicator: Node2D = load("res://objects/offscreen_tracker.tscn").instantiate()
	check(not indicator.visible, "Offscreen indicators stay hidden until their first update")
	indicator.free()
	check(title.get_global_rect().position.y < 60.0, "Title stays at the top")
	check(title.get_minimum_size().x <= title.size.x, "Title must fit the viewport")
	for node: Node in scene.find_children("*Button", "Button", true, false):
		var button: Button = node
		check(button.get_minimum_size().x <= 148.0, "Menu text fits: " + button.name)

	var menu: Control = scene.get_node("Menu/MainUI")
	check(scene.find_child("HowToPlayButton", true, false) == null, "How to Play is removed")
	check(scene.get_node_or_null("Menu/SecondaryPage") == null, "Unused secondary page is removed")
	scene.find_child("SettingsButton", true, false).pressed.emit()
	var modal: Node = root.get_node("SettingsModal")
	await create_timer(0.35).timeout
	check(modal.is_open() and menu.visible and paused, "Settings opens global modal over the paused menu")
	await modal.close()
	check(menu.visible and not paused, "Closing settings restores menu input")
	scene.find_child("CreditsButton", true, false).pressed.emit()
	await create_timer(0.35).timeout
	var credits: Node = root.get_node("CreditsModal")
	check(credits.is_open() and menu.visible and paused, "Credits opens over paused menu")
	var notice: RichTextLabel = credits.get_node("CanvasLayer/Overlay/Center/Panel/Margin/Scroll/Content/CreditsText")
	check(notice.text.contains("SIL OPEN FONT LICENSE") and notice.text.contains("Copyright 2012"), "Credits contains complete font notice")
	check(not notice.text.contains("MIT License"), "Credits omits MIT notice per preference")
	check(not await modal.open(), "Modal cannot open over Credits")
	credits.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
	root.go_back_requested.emit()
	await create_timer(0.35).timeout
	check(not credits.is_open() and menu.visible and not paused, "Device Back closes Credits and restores menu")
	for node: Node in scene.find_children("*Button", "Button", true, false):
		check(root.get_visible_rect().encloses(node.get_global_rect()), "Menu button fits viewport: " + node.name)
	if "--no-landing" in OS.get_cmdline_user_args():
		scene.get_node("FloatingGenerator").stop = true
		for child: Node in scene.get_children():
			if child.has_meta(&"spawn_order"):
				child.queue_free()
		await process_frame
		await scene._start_game()
		check(menu.visible and not scene._starting, "Missing landing leaf restores the menu and permits retry")
		check(frog_class.instance == null, "Failed entrance creates no frog")
		print("MAIN2_MENU_RESULT failures=", failures)
		quit(0 if failures == 0 else 1)
		return

	scene.child_entered_tree.connect(func(node: Node) -> void:
		if node.get_script() == frog_class:
			frog_spawns += 1
			frog_spawn = node.global_position
			frog_hidden_on_spawn = not node.visible
			frog_inactive_on_spawn = node.process_mode == Node.PROCESS_MODE_DISABLED
			node.visibility_changed.connect(func() -> void:
				var view: Rect2 = root.get_canvas_transform().affine_inverse() * root.get_visible_rect()
				var sprite: AnimatedSprite2D = node.get_node("Sprite")
				var size: Vector2 = sprite.sprite_frames.get_frame_texture(&"jump", 0).get_size()
				var bounds: Rect2 = sprite.global_transform * Rect2(-size * 0.5, size)
				check(not view.intersects(bounds), "Whole frog sprite is outside the view when activated")
			, CONNECT_ONE_SHOT)
	)
	track_start(scene)
	play.pressed.emit()
	check(not menu.visible, "Play immediately hides the menu")
	await create_timer(0.1).timeout
	check(not start_completed, "Main2 awaits the entrance sequence")
	check(frog_class.instance == null, "Early Play waits for an incoming landing leaf")
	for _frame: int in range(Engine.physics_ticks_per_second * 60):
		if is_instance_valid(frog_class.instance):
			break
		await physics_frame
	if not is_instance_valid(frog_class.instance):
		check(false, "An incoming leaf eventually permits the frog entrance")
		quit(1)
		return
	await create_timer(0.1).timeout
	if is_instance_valid(frog_class.instance):
		check(frog_class.instance.get_node("Sprite").animation == &"jump", "Offscreen entry plays the jump animation")
		check(not frog_class.instance.is_processing_input(), "Input stays disabled during entry")
	await create_timer(0.8).timeout
	check(start_completed, "Start completes after the entry sequence finishes")
	check(frog_spawns == 1, "Repeated early Play spawns exactly one frog")
	check(frog_hidden_on_spawn, "Frog is hidden before entering the scene tree")
	check(frog_inactive_on_spawn, "Frog is inactive while positioning offscreen")
	check(not root.get_visible_rect().has_point(frog_spawn), "Frog is created outside the world viewport")
	var frog = frog_class.instance
	check(is_instance_valid(frog), "Frog survives arrival")
	if is_instance_valid(frog):
		check(frog.state == frog_class.STATE.LANDED, "Entry lands on a real moving leaf")
		check(frog.get_parent().get_script() == leaf_class, "Frog rides its landing leaf")
		check(frog.get_node("CanvasLayer/TouchControl").visible, "Gameplay input enabled after arrival")
	check(root.get_canvas_transform().is_equal_approx(Transform2D.IDENTITY), "Entry does not introduce a camera offset")
	var platform = frog.platform if is_instance_valid(frog) else null
	if is_instance_valid(platform):
		var old_y: float = platform.global_position.y
		await create_timer(0.2).timeout
		check(platform.global_position.y > old_y, "Leaf continues flowing during gameplay")
	if DisplayServer.get_name() != "headless":
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("/tmp/flogtus-playing.png")
	if is_instance_valid(frog) and touch_mode:
		var touch_control: TouchScreenButton = frog.get_node("CanvasLayer/TouchControl")
		touch_control.visibility_mode = TouchScreenButton.VISIBILITY_ALWAYS
		check(touch_control.shape.size.is_equal_approx(root.get_visible_rect().size), "Touch area initially covers the viewport")
		root.mode = Window.MODE_WINDOWED
		root.size = Vector2i(640, 320)
		await process_frame
		await process_frame
		var view: Rect2 = root.get_visible_rect()
		check(touch_control.shape.size.is_equal_approx(view.size), "Touch area follows viewport resizing")
		check(touch_control.position.is_equal_approx(view.get_center()), "Touch area stays centered after resizing")
		var touch: InputEventScreenTouch = InputEventScreenTouch.new()
		touch.position = view.position + view.size * Vector2(0.9, 0.5)
		touch.pressed = true
		root.push_input(touch, true)
		await create_timer(0.2).timeout
		check(touch_control.is_pressed(), "Right-side screen touch reaches the button")
		check(frog.is_ready, "Touch charges the jump after entry")
		var release_touch: InputEventScreenTouch = InputEventScreenTouch.new()
		release_touch.position = touch.position
		release_touch.pressed = false
		root.push_input(release_touch, true)
		await process_frame
		check(frog.state == frog_class.STATE.JUMPED, "Releasing screen touch starts a jump")
		await create_timer(0.2).timeout
	elif is_instance_valid(frog):
		var press: InputEventAction = InputEventAction.new()
		press.action = &"Jump"
		press.pressed = true
		Input.parse_input_event(press)
		await create_timer(0.2).timeout
		check(frog.is_ready, "Gameplay accepts a charge after entry")
		var release: InputEventAction = InputEventAction.new()
		release.action = &"Jump"
		release.pressed = false
		Input.parse_input_event(release)
		await process_frame
		check(frog.state == frog_class.STATE.JUMPED, "Releasing the charge starts a jump")
		await create_timer(0.2).timeout
	for player: AudioStreamPlayer2D in scene.find_children("*", "AudioStreamPlayer2D", true, false):
		player.stop()
	scene.queue_free()
	await process_frame
	print("MAIN2_MENU_RESULT failures=", failures)
	quit(0 if failures == 0 else 1)
