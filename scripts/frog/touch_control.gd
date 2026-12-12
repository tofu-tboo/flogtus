extends TouchScreenButton

func _ready() -> void:
	get_viewport().size_changed.connect(_resize)
	_resize()

func _resize() -> void:
	var view: Rect2 = get_viewport_rect()
	position = view.get_center()
	var touch_shape: RectangleShape2D = shape
	touch_shape.size = view.size
