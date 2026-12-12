extends Node

enum Tone { DARK, LIGHT }
const DURATION: float = 0.6

@onready var _viewport: Viewport = get_viewport()
@onready var _curtain: ColorRect = $CanvasLayer/CurtainRect
@onready var _material: ShaderMaterial = _curtain.material

var _progress: float = 0.0
var _busy: bool = false
var _input_was_disabled: bool = false

func _ready() -> void:
	_input_was_disabled = _viewport.gui_disable_input
	_viewport.gui_disable_input = true
	await get_tree().process_frame
	await fade_in()

func set_tone(tone: Tone) -> bool:
	if not is_clear() or tone not in Tone.values():
		return false
	_material.set_shader_parameter(&"use_light", tone == Tone.LIGHT)
	return true

func is_clear() -> bool:
	return not _busy and _progress == 1.0

func fade_in() -> bool:
	return await _fade(1.0)

func fade_out() -> bool:
	return await _fade(0.0)

func _fade(target: float) -> bool:
	if _busy:
		return false
	if _progress == target:
		return true
	_busy = true
	if _progress == 1.0:
		_input_was_disabled = _viewport.gui_disable_input
	_viewport.gui_disable_input = true
	_curtain.show()
	var tween: Tween = create_tween()
	tween.tween_method(_set_progress, _progress, target, DURATION).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	await tween.finished
	_set_progress(target)
	if target == 1.0:
		_curtain.hide()
		_viewport.gui_disable_input = _input_was_disabled
	_busy = false
	return true

func _set_progress(value: float) -> void:
	_progress = value
	_material.set_shader_parameter(&"progress", value)
