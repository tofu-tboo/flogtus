extends HSlider

const FLOWER_SHEET: Texture2D = preload("res://textures/platforms/floatings/lotus_flower_small.png")

var _grabbers: Array[AtlasTexture] = []
var _stage: int = -1

func _ready() -> void:
	for column: int in [3, 2, 1]:
		var frame: AtlasTexture = AtlasTexture.new()
		frame.atlas = FLOWER_SHEET
		frame.region = Rect2(column * 34 + 3, 3, 28, 28)
		frame.filter_clip = true
		_grabbers.append(frame)
	value_changed.connect(_update_grabber)
	_update_grabber(value)

func set_display_value(db: float) -> void:
	set_value_no_signal(db)
	_update_grabber(value)

func _update_grabber(_value: float) -> void:
	var stage: int = mini(int(ratio * 3.0), _grabbers.size() - 1)
	if stage == _stage:
		return
	_stage = stage
	for icon: StringName in [&"grabber", &"grabber_highlight", &"grabber_disabled"]:
		add_theme_icon_override(icon, _grabbers[stage])
