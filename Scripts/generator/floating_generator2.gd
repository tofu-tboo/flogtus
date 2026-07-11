extends Node2D
class_name FloatingGenerator2

const MARGIN: float = 20.0
static var active_window_l: float = MARGIN
static var active_window_w: float = Utility.world_size.x - 2 * MARGIN
static var active_window_t: float = -Utility.world_size.y
static var active_window_h: float = Utility.world_size.y - MARGIN
static var active_window_b: float = active_window_y + active_window_h
static var active_window_r: float = active_window_x + active_window_w
static var active_window: Rect2 = Rect2(active_window_l, active_window_t, active_window_w, active_window_h)
static func pt_valid_test(pt: Vector2) -> bool:
	return active_window.has_point(pt)
static func x_valid_test(x: float) -> bool:
	return active_window_l <= x and x <= active_window_right

var _lotus_leaves: Array[LotusLeaf] = [
    func():
	    
]
var _sampler: ProbSampler.Weight = ProbSampler.Weight()

func _ready() -> void:
	SingletonHook.sure_only_one_load(self)
	
	generate()
	
func generate() -> void:
	var prev_res: Variant = null
	for ch in get_children():
		if ch is not GeneratorTask:
			continue
		prev_res = ch.exe(prev_res, _sample_floating)

func _sample_floating() -> Floating:
    

