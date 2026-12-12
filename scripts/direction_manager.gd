extends Node

const FROG_SCENE: PackedScene = preload("res://objects/frog.tscn")

func frog_entrance() -> bool:
	await get_tree().process_frame

	var view: Rect2
	var desired: Vector2
	var target: LotusLeaf = null
	var scene: Node = get_parent()
	while target == null:
		view = get_viewport().get_visible_rect()
		var landing_region: Rect2 = view.grow(-Floating.MAX_R)
		desired = view.position + view.size * Vector2(0.5, 0.6)
		for child: Node in scene.get_children():
			if child is LotusLeaf and landing_region.has_point(child.global_position):
				if target == null or child.global_position.distance_squared_to(desired) < target.global_position.distance_squared_to(desired):
					target = child
		if target == null:
			if $"../FloatingGenerator".stop:
				return false
			await get_tree().physics_frame

	var frog: Frog = FROG_SCENE.instantiate()
	var start: Vector2 = Vector2(target.global_position.x, view.end.y + 24.0)
	if target.global_position.y < desired.y:
		start = Vector2(view.position.x - 24.0 if randf() < 0.5 else view.end.x + 24.0, target.global_position.y)
	frog.hide()
	frog.process_mode = Node.PROCESS_MODE_DISABLED
	frog.position = start
	frog.enter_from_offscreen = true
	scene.add_child(frog)
	await get_tree().process_frame
	frog.process_mode = Node.PROCESS_MODE_INHERIT
	frog.show()
	var entry: Tween = create_tween()
	entry.tween_method(func(t: float) -> void: frog.global_position = start.lerp(target.global_position, t), 0.0, 1.0, 0.6).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await entry.finished
	await get_tree().physics_frame
	frog.finish_entry()
	return true
