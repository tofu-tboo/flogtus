extends GeneratorTask

const SEG_STEP = 30.0
const JITTERING = SEG_STEP / 2
const MIN_SEG_UNITS = 3
const MAX_SEG_UNITS = 5
const SEG_STEER_ANGLE = 60
const MIN_STEER = deg_to_rad(-90 - SEG_STEER_ANGLE)
const STEER_RAD = deg_to_rad(SEG_STEER_ANGLE)
const RAD_UP = deg_to_rad(-90)
const MAX_STEER = deg_to_rad(-90 + SEG_STEER_ANGLE)

var _rng: RandomNumberGenerator

func _ready() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.randomize()

func exe(conti: Vector2 = Vector2.INF) -> PackedVector2Array:
	var guideline: PackedVector2Array = _create_guideline(conti)
	var jitterline: PackedVector2Array = _create_jittered_guide(guideline)
	
	return jitterline

func _create_guideline(conti: Vector2 = Vector2.INF) -> PackedVector2Array:
	print("_create_guideline")
	var path: PackedVector2Array = [conti] if conti != Vector2.INF else [_get_y_floor_pt()]
	var last_dir: Vector2 = Vector2.UP
	
	while path[-1].y > FloatingGenerator2.active_window_t - 1e-9:
		var k: int = _rng.randi_range(MIN_SEG_UNITS, MAX_SEG_UNITS)
		var prev_angle: float = last_dir.angle()
		var angle: float = _rng.randf_range(maxf(prev_angle - STEER_RAD, MIN_STEER), minf(prev_angle + STEER_RAD, MAX_STEER))
		var dir: Vector2 = Vector2.from_angle(angle)
		var new_end: Vector2 = path[-1] + dir * k * SEG_STEP
		print("new angle sampled", new_end)
		while not FloatingGenerator2.x_valid_test(new_end.x):
			print("x valid failed")
			var wall_limit: float
			if new_end.x <= FloatingGenerator2.active_window_l: # left wall
				wall_limit = -acos(clampf((FloatingGenerator2.active_window_l - path[-1].x) / (k * SEG_STEP), -1.0, 1.0))
				angle = _rng.randf_range(maxf(prev_angle - STEER_RAD, MIN_STEER), minf(minf(prev_angle + STEER_RAD, MAX_STEER), wall_limit))
			elif new_end.x >= FloatingGenerator2.active_window_r: # right wall
				wall_limit = acos(clampf((FloatingGenerator2.active_window_r - path[-1].x) / (k * SEG_STEP), -1.0, 1.0))
				angle = _rng.randf_range(maxf(maxf(prev_angle - STEER_RAD, MIN_STEER), wall_limit), minf(prev_angle + STEER_RAD, MAX_STEER))
			dir = Vector2.from_angle(angle)
			new_end = path[-1] + dir * k * SEG_STEP
			prints("wl angle sampled", new_end)	
		path.append(new_end)
		last_dir = dir
	print("_create_guideline")
	return path

func _create_jittered_guide(guideline: PackedVector2Array) -> PackedVector2Array:
	print("_create_jittered_guide")
	assert(guideline.size() > 0)
	
	var st: Vector2 = guideline[0]
	var end: Vector2
	var path: PackedVector2Array = [st]
	
	for l in guideline:
		if path[0] == l:
			continue
		end = l
		
		path.append_array(_build_jitter(st, end))
		st = end
	print("_create_jittered_guide")
	return path

func _get_y_floor_pt() -> Vector2:
	return Vector2(_rng.randf_range(FloatingGenerator2.active_window_l, FloatingGenerator2.active_window_r), FloatingGenerator2.active_window_b) # align to bottom of window
	
	
func _build_jitter(start: Vector2, end: Vector2) -> PackedVector2Array:
	print("_build_jitter")
	var pts: PackedVector2Array = []
	var dist: float = start.distance_to(end)
	var steps: int = max(1, int(dist / SEG_STEP))
	var dir: Vector2 = (end - start).normalized()
	var normal: Vector2 = Vector2(-dir.y, dir.x)

	for i in range(1, steps): # except for 1st & last pt
		var t: float = float(i) / float(steps)
		var base: Vector2 = start + dir * dist * t
		var jitter: float = _rng.randf_range(-JITTERING, JITTERING)
		pts.append(base + normal * jitter)
	pts.append(end)
	print(pts)
	print("_build_jitter")
	return pts
