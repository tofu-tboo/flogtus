extends Node2D
class_name FloatingTracker

signal regen()

var target: Floating

func _ready() -> void:
	var timer: Timer = Timer.new()
	timer.wait_time = 0.2
	timer.autostart = true
	timer.one_shot = false
	add_child(timer)
	
	timer.timeout.connect(_regenerate)

func _regenerate() -> void:
	if self.global_position.y > FloatingGenerator2.active_window_b:
		regen.emit()
		self.queue_free()
