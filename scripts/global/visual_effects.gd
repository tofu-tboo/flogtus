extends Node

signal enabled_changed(value: bool)

var enabled: bool = true:
	set(value):
		if enabled == value:
			return
		enabled = value
		RenderingServer.global_shader_parameter_set(&"effects_enabled", enabled)
		if not enabled:
			for id: int in _active.keys():
				_finish(id)
		enabled_changed.emit(enabled)

var _active: Dictionary = {}

func _ready() -> void:
	RenderingServer.global_shader_parameter_set(&"effects_enabled", enabled)

func slosh(target: Node2D) -> void:
	if not enabled or not is_instance_valid(target):
		return
	var id: int = target.get_instance_id()
	_finish(id)
	var original_scale: Vector2 = target.scale
	var tween: Tween = target.create_tween()
	var cleanup: Callable = _finish.bind(id)
	_active[id] = {"target": weakref(target), "scale": original_scale, "tween": tween, "cleanup": cleanup}
	target.tree_exiting.connect(cleanup, CONNECT_ONE_SHOT)
	tween.tween_method(func(t: float) -> void:
		var offset: float = 0.2 * exp(-8.0 * t) * -sin(TAU * 2.0 * t)
		target.scale = original_scale * (1.0 + offset)
	, 0.0, 1.0, 2.0).set_ease(Tween.EASE_IN_OUT)
	tween.finished.connect(cleanup, CONNECT_ONE_SHOT)

func _finish(id: int) -> void:
	if not _active.has(id):
		return
	var effect: Dictionary = _active[id]
	_active.erase(id)
	var target: Node2D = effect.target.get_ref()
	if is_instance_valid(target):
		target.scale = effect.scale
		if target.tree_exiting.is_connected(effect.cleanup):
			target.tree_exiting.disconnect(effect.cleanup)
	var tween: Tween = effect.tween
	if tween.is_valid():
		tween.kill()
