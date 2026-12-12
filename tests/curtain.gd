extends SceneTree

class InputProbe extends Node:
	var events: int = 0
	var frames: int = 0
	func _input(event: InputEvent) -> void:
		if event is InputEventKey or event is InputEventScreenTouch or event is InputEventMouseButton:
			events += 1
	func _process(_delta: float) -> void:
		frames += 1

var failures: int = 0
var curtain: Node
var rectangle: ColorRect
var material: ShaderMaterial
var probe: InputProbe
var clicks: int = 0
var cover_finished: bool = false
var reveal_finished: bool = false
var cover_result: bool = false
var reveal_result: bool = false

func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func send_inputs() -> void:
	for pressed: bool in [true, false]:
		var key: InputEventKey = InputEventKey.new()
		key.keycode = KEY_SPACE
		key.pressed = pressed
		root.push_input(key, true)
	for pressed: bool in [true, false]:
		var touch: InputEventScreenTouch = InputEventScreenTouch.new()
		touch.position = Vector2(100, 200)
		touch.pressed = pressed
		root.push_input(touch, true)
	for pressed: bool in [true, false]:
		var mouse: InputEventMouseButton = InputEventMouseButton.new()
		mouse.position = Vector2(40, 40)
		mouse.button_index = MOUSE_BUTTON_LEFT
		mouse.pressed = pressed
		root.push_input(mouse, true)

func check_blocked() -> void:
	var old_events: int = probe.events
	var old_clicks: int = clicks
	send_inputs()
	check(probe.events == old_events, "Curtain blocks gameplay keyboard/touch/mouse callbacks")
	check(clicks == old_clicks, "Curtain blocks GUI clicks")

func cover() -> void:
	cover_result = await curtain.fade_out()
	cover_finished = true

func reveal() -> void:
	reveal_result = await curtain.fade_in()
	reveal_finished = true

func is_background(color: Color) -> bool:
	return color.r > 0.9 and color.g < 0.1 and color.b > 0.9

func capture_geometry(label: String, light: bool) -> void:
	if DisplayServer.get_name() == "headless":
		return
	# Test shader geometry at a fixed radius while the idle controller is covered.
	material.set_shader_parameter(&"progress", 0.25)
	await RenderingServer.frame_post_draw
	var picture: Image = root.get_texture().get_image()
	var center: Vector2 = Vector2(picture.get_size()) * 0.5
	var radius: float = center.length() * 0.25
	check(is_background(picture.get_pixelv(Vector2i(center))), "Circle reveals the center")
	var corner: Color = picture.get_pixel(0, 0)
	check(not is_background(corner), "Curtain covers corners above layer 900")
	check(corner.g > 0.9 if light else corner.g < 0.7, "Shader uses the selected palette fallback")
	for axis: Vector2 in [Vector2.RIGHT, Vector2.DOWN]:
		check(is_background(picture.get_pixelv(Vector2i(center + axis * radius * 0.8))), "Equal-radius samples inside the circle are clear")
		check(not is_background(picture.get_pixelv(Vector2i(center + axis * radius * 1.2))), "Equal-radius samples outside the circle are covered")
	picture.save_png("/tmp/flogtus-curtain-" + label + ".png")
	material.set_shader_parameter(&"progress", 0.0)

func check_clear_render() -> void:
	if DisplayServer.get_name() == "headless":
		return
	await RenderingServer.frame_post_draw
	var picture: Image = root.get_texture().get_image()
	for point: Vector2i in [Vector2i.ZERO, Vector2i(picture.get_width() - 1, 0), picture.get_size() - Vector2i.ONE]:
		check(is_background(picture.get_pixelv(point)), "Full reveal leaves no corner residue")

func run() -> void:
	root.get_node("ScreenPalette/CanvasLayer/PaletteRect").hide()
	root.mode = Window.MODE_WINDOWED
	root.size = Vector2i(180, 320)
	curtain = root.get_node_or_null("Curtain")
	if curtain == null:
		check(false, "Global Curtain autoload is required")
		quit(1)
		return
	check(curtain.get_class() == "Node", "Global curtain root is a Node")
	check(curtain.get_node("CanvasLayer").layer == 1000, "Curtain has a widely separated top canvas layer")
	rectangle = curtain.get_node("CanvasLayer/CurtainRect")
	material = rectangle.material
	var background_layer: CanvasLayer = CanvasLayer.new()
	background_layer.layer = 900
	root.add_child(background_layer)
	var background: ColorRect = ColorRect.new()
	background.color = Color.MAGENTA
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	background_layer.add_child(background)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var button: Button = Button.new()
	button.position = Vector2(10, 10)
	button.size = Vector2(60, 60)
	button.pressed.connect(func() -> void: clicks += 1)
	background_layer.add_child(button)
	var touch_button: TouchScreenButton = TouchScreenButton.new()
	var touch_shape: RectangleShape2D = RectangleShape2D.new()
	touch_shape.size = Vector2(30, 30)
	touch_button.shape = touch_shape
	touch_button.position = Vector2(100, 200)
	touch_button.action = &"Jump"
	background_layer.add_child(touch_button)
	probe = InputProbe.new()
	root.add_child(probe)

	check(root.gui_disable_input, "Startup blocks input before its first reveal")
	check(not curtain.set_tone(1), "Startup tone is locked")
	check(material.get_shader_parameter(&"use_light"), "Startup defaults to light")
	check_blocked()
	await create_timer(0.8).timeout
	check(not rectangle.visible and is_equal_approx(material.get_shader_parameter(&"progress"), 1.0), "Startup fully reveals the screen")
	check(not root.gui_disable_input, "Startup restores input")
	send_inputs()
	check(probe.events >= 6 and clicks > 0, "Gameplay and GUI input work after reveal")
	check(await curtain.fade_in(), "Repeated reveal is a successful no-op")
	check(curtain.set_tone(1), "Tone can change while fully clear")
	check(not curtain.set_tone(9), "Invalid tone is rejected")

	var old_frames: int = probe.frames
	cover()
	check(root.gui_disable_input and rectangle.visible, "Cover blocks input immediately")
	check(not curtain.set_tone(0), "Closing tone cannot change")
	check(not await curtain.fade_in(), "Overlapping transition is rejected")
	await create_timer(0.2).timeout
	check_blocked()
	check(probe.frames > old_frames, "Blocking input does not pause game updates")
	await create_timer(0.6).timeout
	check(cover_finished and cover_result, "Awaited cover completes at its endpoint")
	check(is_zero_approx(material.get_shader_parameter(&"progress")), "Cover endpoint is fully closed")
	check(await curtain.fade_out(), "Repeated cover is a successful no-op")
	check(not curtain.set_tone(0) and material.get_shader_parameter(&"use_light"), "Covered tone remains light")
	check_blocked()
	await capture_geometry("light-portrait", true)

	var old_scene: Node = Node.new()
	root.add_child(old_scene)
	current_scene = old_scene
	var next_scene: Node = Node.new()
	root.add_child(next_scene)
	current_scene = next_scene
	old_scene.queue_free()
	await process_frame
	check(root.get_node("Curtain") == curtain and root.gui_disable_input, "Curtain survives scene replacement while covered")
	reveal()
	await create_timer(0.2).timeout
	check(not curtain.set_tone(0), "Opening tone cannot change")
	check_blocked()
	await create_timer(0.6).timeout
	check(reveal_finished and reveal_result and not rectangle.visible, "Awaited reveal fully opens and hides the overlay")
	check(not root.gui_disable_input, "Reveal restores its original input state")
	await check_clear_render()

	check(curtain.set_tone(0), "A completed cycle allows dark again")
	root.size = Vector2i(320, 180)
	await process_frame
	await process_frame
	check(rectangle.size.is_equal_approx(root.get_visible_rect().size), "Curtain follows viewport resizing")
	paused = true
	check(await curtain.fade_out(), "Cover works while the game is paused")
	await capture_geometry("dark-landscape", false)
	check(await curtain.fade_in(), "Reveal works while the game is paused")
	paused = false
	await check_clear_render()

	root.gui_disable_input = true
	check(await curtain.fade_out(), "Cover preserves an existing input lock")
	check(await curtain.fade_in(), "Reveal completes with an existing input lock")
	check(root.gui_disable_input, "Previous input lock is restored rather than unconditionally cleared")
	check_blocked()
	root.gui_disable_input = false
	print("CURTAIN_TEST_RESULT failures=", failures)
	quit(0 if failures == 0 else 1)
