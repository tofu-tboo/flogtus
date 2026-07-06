extends Node2D
class_name FloatingGenerator2

const MARGIN: float = 20.0
static var active_window_x: float = MARGIN
static var active_window_w: float = Utility.world_size.x - 2 * MARGIN
static var active_window_y: float = -Utility.world_size.y
static var active_window_h: float = Utility.world_size.y - MARGIN
static var active_window_bottom: float = active_window_y + active_window_h
static var active_window_right: float = active_window_x + active_window_w
static var active_window: Rect2 = Rect2(active_window_x, active_window_y, active_window_w, active_window_h)
static func pt_valid_test(pt: Vector2) -> bool:
	return active_window.has_point(pt)
static func x_valid_test(x: float) -> bool:
	return active_window_x <= x and x <= active_window_right

func _ready() -> void:
	SingletonHook.sure_only_one_load(self)
	
	generate()
	
func generate() -> void:
	var prev_res: Variant = null
	for ch in get_children():
		if ch is not GeneratorTask:
			continue
		prev_res = ch.exe(prev_res)

	
