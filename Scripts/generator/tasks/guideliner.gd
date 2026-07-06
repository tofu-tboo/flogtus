extends GeneratorTask

const SIM_GUIDE_UNIT = 30.0
const JITTERING = SIM_GUIDE_UNIT / 2
const MIN_DIR_PERSISTENCY = 3
const MAX_DIR_PERSISTENCY = 5
const DIR_WIDE = 60
const MIN_DIR = deg_to_rad(-90 - DIR_WIDE)
const RAD_DIR = deg_to_rad(DIR_WIDE)
const RAD90 = deg_to_rad(-90)
const MAX_DIR = deg_to_rad(-90 + DIR_WIDE)

func exe(_args: Variant) -> Variant:
	var sim_path: PackedVector2Array = _create_simple_guide()
	
	return

func _create_simple_guide(conti: Vector2 = Vector2.INF) -> PackedVector2Array:
	var path: PackedVector2Array = [conti] if conti != Vector2.INF else [_get_y_floor_pt()]
	var last_dir: Vector2 = Vector2.UP
	
	while path[-1].y > FloatingGenerator2.active_window_y:
		var k: int = randi_range(MIN_DIR_PERSISTENCY, MAX_DIR_PERSISTENCY)
		var prev_angle: float = last_dir.angle()
		var angle: float = randf_range(prev_angle - RAD_DIR if prev_angle >= RAD90 else MIN_DIR, prev_angle + RAD_DIR if prev_angle <= RAD90 else MAX_DIR)
		var dir: Vector2 = Vector2.from_angle(angle)
		
		while k >= 1: # shrink
			var new_end: Vector2 = path[-1] + dir * k * SIM_GUIDE_UNIT
			if FloatingGenerator2.x_valid_test(new_end.x):
				path.append(new_end)
				last_dir = dir
				break
			k -= 1
			
	return path

func _create_jittered_guide(path: PackedVector2Array) -> PackedVector2Array:
	assert(path.size() > 0)
	
	return

func _get_y_floor_pt() -> Vector2:
	return Vector2(randf_range(FloatingGenerator2.active_window_x, FloatingGenerator2.active_window_right), FloatingGenerator2.active_window_bottom) # align to bottom of window
	
