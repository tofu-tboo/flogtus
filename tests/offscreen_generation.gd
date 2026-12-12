extends SceneTree

var scene: Node
var generator: Node
var failures: int = 0
var births: int = 0
var max_birth_bottom: float = -INF

func check(value: bool, message: String) -> void:
	if not value:
		failures += 1
		push_error(message)

func _initialize() -> void:
	start.call_deferred()

func record_birth(node: Node) -> void:
	if not node.has_meta(&"spawn_order"):
		return
	births += 1
	var platform: Node2D = node
	var sprite: Node2D = platform.get_node("Sprite")
	var local_rect: Rect2
	if sprite is Sprite2D:
		local_rect = sprite.get_rect()
	else:
		var animated: AnimatedSprite2D = sprite
		var size: Vector2 = animated.sprite_frames.get_frame_texture(animated.animation, animated.frame).get_size()
		local_rect = Rect2(animated.offset - (size * 0.5 if animated.centered else Vector2.ZERO), size)
	var bounds: Rect2 = platform.global_transform * sprite.transform * local_rect
	max_birth_bottom = maxf(max_birth_bottom, bounds.end.y)
	check(bounds.end.y < 0.0, "Platform must be fully above the viewport at birth: " + str(bounds))

func next_batch(order: int) -> bool:
	for _frame: int in range(Engine.physics_ticks_per_second * 120):
		if generator._spawn_order > order:
			return true
		await physics_frame
	return false

func start() -> void:
	Engine.max_fps = 0
	seed(42)
	scene = load("res://scenes/main2.tscn").instantiate()
	scene.child_entered_tree.connect(record_birth)
	root.add_child(scene)
	current_scene = scene
	generator = scene.get_node("FloatingGenerator")
	generator._sampler._rng.seed = 3
	generator.get_node("Guideliner")._rng.seed = 101
	generator.get_node("MainPathChain")._rng.seed = 102
	generator.get_node("PairGapFiller")._rng.seed = 103
	await process_frame
	check(births > 0, "Generation begins before Play")
	check(root.get_camera_2d() == null, "Offscreen births do not require a camera")
	if failures > 0:
		finish()
		return
	var initial_order: int = generator._spawn_order
	var menu_regenerated: bool = await next_batch(initial_order)
	check(menu_regenerated, "Normal-speed generation continues while the menu is open")
	if not menu_regenerated:
		finish()
		return
	print("OFFSCREEN_MENU_BATCH order=", generator._spawn_order)
	await scene._start_game()
	var frog_script = load("res://scripts/frog/frog.gd")
	check(is_instance_valid(frog_script.instance), "Play creates a frog on an incoming leaf")
	check(not generator.stop, "Play does not stop generation")
	var play_order: int = generator._spawn_order
	for batch: int in 2:
		var regenerated: bool = await next_batch(play_order)
		check(regenerated, "Generation continues after Play, batch " + str(batch))
		if not regenerated:
			break
		play_order = generator._spawn_order
	print("OFFSCREEN_PLAY_BATCH order=", generator._spawn_order)
	finish()

func finish() -> void:
	print("OFFSCREEN_GENERATION_RESULT births=", births, " max_birth_bottom=", max_birth_bottom, " failures=", failures)
	quit(0 if failures == 0 else 1)
