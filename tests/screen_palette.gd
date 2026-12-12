extends SceneTree

var failures: int = 0

func cover(curtain: Node) -> void:
	await curtain.fade_out()

func reveal(curtain: Node) -> void:
	await curtain.fade_in()

func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	run.call_deferred()

func run() -> void:
	var palette: Node = root.get_node_or_null("ScreenPalette")
	if palette == null:
		check(false, "ScreenPalette autoload is required")
		quit(1)
		return
	var curtain: Node = root.get_node("Curtain")
	await create_timer(0.8).timeout
	var layer: CanvasLayer = palette.get_node("CanvasLayer")
	var rect: ColorRect = layer.get_node("PaletteRect")
	check(layer.layer == 10000, "Palette order is exactly 10000")
	check(rect.mouse_filter == Control.MOUSE_FILTER_IGNORE, "Palette passes GUI input through")
	var dark: Color = Color(0.2, 0.1, 0.3)
	var light: Color = Color(0.8, 0.9, 0.7)
	check(palette.set_colors(dark, light), "Clear curtain permits palette update")
	var material: ShaderMaterial = rect.material
	check(material.get_shader_parameter("dark_color") == dark, "Dark uniform is synchronized")
	check(material.get_shader_parameter("light_color") == light, "Light uniform is synchronized")
	check(not palette.set_colors(Color(NAN, 0, 0), light), "Nonfinite colors rejected")
	check(not palette.set_colors(Color(0, 0, 0, 0.5), light), "Transparent colors rejected")
	cover(curtain)
	check(not palette.set_colors(Color.RED, Color.BLUE), "Closing curtain locks palette")
	await create_timer(0.7).timeout
	check(not palette.set_colors(Color.RED, Color.BLUE), "Covered curtain locks palette")
	palette.dark_color = Color.RED
	check(palette.dark_color == dark, "Property setter respects cycle lock")
	reveal(curtain)
	check(not palette.set_colors(Color.RED, Color.BLUE), "Opening curtain locks palette")
	await create_timer(0.7).timeout
	palette.light_color = Color.WHITE
	check(material.get_shader_parameter("light_color") == Color.WHITE, "Property assignment updates shader")
	palette.set_colors(dark, light)
	var source_layer: CanvasLayer = CanvasLayer.new()
	source_layer.layer = 900
	root.add_child(source_layer)
	var source: ColorRect = ColorRect.new()
	source.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	source_layer.add_child(source)
	for size: Vector2i in [Vector2i(180, 320), Vector2i(320, 180)]:
		root.size = size
		await process_frame
		await process_frame
		check(rect.size.is_equal_approx(root.get_visible_rect().size), "Palette resizes to full viewport")
		if DisplayServer.get_name() != "headless":
			for brightness: float in [0.0, 0.49, 0.51, 1.0]:
				source.color = Color(brightness, brightness, brightness)
				await RenderingServer.frame_post_draw
				await RenderingServer.frame_post_draw
				var picture: Image = root.get_texture().get_image()
				var expected: Color = dark if brightness < 0.5 else light
				for point: Vector2i in [Vector2i.ZERO, picture.get_size() / 2, picture.get_size() - Vector2i.ONE]:
					var actual: Color = picture.get_pixelv(point)
					check(absf(actual.r - expected.r) < 0.015 and absf(actual.g - expected.g) < 0.015 and absf(actual.b - expected.b) < 0.015, "Rendered pixel uses exactly the brightness-selected theme color")
			await curtain.fade_out()
			await RenderingServer.frame_post_draw
			var covered: Color = root.get_texture().get_image().get_pixel(0, 0)
			check(absf(covered.r - dark.r) < 0.015, "Palette maps the curtain above source layer")
			await curtain.fade_in()
	source_layer.queue_free()
	await process_frame
	check(root.get_node("ScreenPalette") == palette, "Palette survives source scene removal")
	print("SCREEN_PALETTE_RESULT failures=", failures)
	quit(1 if failures else 0)
