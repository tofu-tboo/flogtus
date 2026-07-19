extends GeneratorTask
class_name Guideliner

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

class _ReturnContinuity:
	var dir: Vector2 = Vector2.UP
	var path: PackedVector2Array

class _ParamContinuity:
	var origin: Vector2 = Vector2.INF
	var dir: Vector2 = Vector2.UP

func _ready() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.randomize()

func exe(conti: _ParamContinuity) -> _ReturnContinuity:
	var res: _ReturnContinuity = _ReturnContinuity.new()
	var guideline: PackedVector2Array = _create_guideline(conti)
	var jitterline: PackedVector2Array = _create_jittered_guide(guideline)
	
	res.dir = guideline[-1] - guideline[-2]
	res.path = jitterline
	return res

func _create_guideline(conti: _ParamContinuity) -> PackedVector2Array:
	var path: PackedVector2Array = [conti.origin] if conti.origin != Vector2.INF else [_get_y_floor_pt()]
	var last: Vector2 = path[-1]
	var last_dir: Vector2 = conti.dir
	last_dir = Vector2.UP
	
	while last.y > FloatingGenerator2.active_window_t - 1e-9:  
		var l: float = _rng.randi_range(MIN_SEG_UNITS, MAX_SEG_UNITS) * SEG_STEP
		var prev_angle: float = last_dir.angle()  
		var angle: float = _rng.randf_range(maxf(prev_angle - STEER_RAD, MIN_STEER), minf(prev_angle + STEER_RAD, MAX_STEER))  
		var dir: Vector2 = Vector2.from_angle(angle)  
		var new_end: Vector2 = last + dir * l

		var min_angle: float = maxf(prev_angle - STEER_RAD, MIN_STEER)
		var max_angle: float = minf(prev_angle + STEER_RAD, MAX_STEER)

		while not FloatingGenerator2.x_valid_test(new_end.x):
			var wall_limit: float

			if new_end.x <= FloatingGenerator2.active_window_l: # left wall
				wall_limit = -acos(clampf((FloatingGenerator2.active_window_l - last.x) / l, -1.0, 1.0))
				min_angle = maxf(min_angle, wall_limit)

			elif new_end.x >= FloatingGenerator2.active_window_r: # right wall
				wall_limit = -acos(clampf((FloatingGenerator2.active_window_r - last.x) / l, -1.0, 1.0))
				max_angle = minf(max_angle, wall_limit)

			assert(min_angle <= max_angle)

			angle = _rng.randf_range(min_angle, max_angle)

			dir = Vector2.from_angle(angle)
			new_end = last + dir * l

		path.append(new_end)
		last = new_end
		last_dir = dir  

	return path

func _create_jittered_guide(guideline: PackedVector2Array) -> PackedVector2Array:
	assert(guideline.size() > 0)
	
	var st: Vector2 = guideline[0]
	var path: PackedVector2Array = [st]
	
	for l in guideline:
		if path[0] == l:
			continue
		
		path.append_array(_build_jitter(st, l))
		st = l

	return path

func _get_y_floor_pt() -> Vector2:
	return Vector2(_rng.randf_range(FloatingGenerator2.active_window_l, FloatingGenerator2.active_window_r), FloatingGenerator2.active_window_b) # align to bottom of window
	
	
func _build_jitter(start: Vector2, end: Vector2) -> PackedVector2Array:
	var pts: PackedVector2Array = []
	var dist: float = start.distance_to(end)
	var steps: int = max(1, int(dist / SEG_STEP))
	var dir: Vector2 = (end - start).normalized()
	var normal: Vector2 = Vector2(-dir.y, dir.x)

	for i in range(1, steps): # except for 1st & last pt
		var t: float = float(i) / float(steps)
		var base: Vector2 = start.lerp(end, t)
		var jitter: float = _rng.randf_range(-JITTERING, JITTERING)
		pts.append(base + normal * jitter)
	pts.append(end)

	return pts
