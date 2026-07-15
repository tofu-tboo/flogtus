extends GeneratorTask

const DIST_STEP: float = 5.0

var _rng: RandomNumberGenerator

class SearchPath:
	var segs: PackedVector2Array
	var skip: int
	
	func _init(path: PackedVector2Array, s: int = 0) -> void:
		segs = path
		skip = s
		
	func skip_as(value: int) -> void:
		if skip < segs.size() - 1:
			skip += value
	
	func begin() -> int:
		return skip

func _ready() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.randomize()
	
	
func exe(ctx: FloatingGenerator2, path: PackedVector2Array, conti: Disk = Disk.new(Vector2.INF, 0.0)) -> void:
	assert(path is PackedVector2Array)
	var search_path: SearchPath = SearchPath.new(path)
	
	if conti.radius <= 1e-9:
		var init_floating: Floating = ctx._sample_floating()
		conti.radius = init_floating.get_space_radius()
		conti.pos = path[0]
		
		ctx._place_floating(path[0], init_floating)
		
	var last_disk: Disk = conti
	while last_disk.pos.y - last_disk.radius - FloatingGenerator2.MAX_GAP > FloatingGenerator2.active_window_t:

		var floating: Floating = ctx._sample_floating()
		var next_r: float = floating.get_space_radius()

		var next_pos: Vector2 = _find_next_pos(
			search_path,
			last_disk,
			next_r,
			ctx._collision_around
		)

		if next_pos == Vector2.INF:
			break

		var next_disk: Disk = Disk.new(next_pos, next_r)

		ctx._place_floating(next_pos, floating)

		last_disk = next_disk

func _find_next_pos(
	path: SearchPath,
	last: Disk,
	next_r: float,
	is_collided: Callable
) -> Vector2:

	var dist: float = last.radius + next_r + FloatingGenerator2.MIN_GAP
	var max_dist: float = last.radius + next_r + FloatingGenerator2.MAX_GAP

	while dist <= max_dist:

		var best: Vector2 = Vector2.INF
		var best_sim: float = -INF

		var search_radius2: float = (last.radius + Floating.MAX_R + FloatingGenerator2.MAX_GAP) ** 2

		for i in range(path.begin(), path.segs.size() - 1):
			var st: Vector2 = path.segs[i]
			var ed: Vector2 = path.segs[i + 1]
			
			if st.distance_squared_to(last.pos) > search_radius2 and ed.distance_squared_to(last.pos) > search_radius2:
				if ed.y > last.pos.y:
					path.skip_as(1)
					continue
				else:
					break

			var dir: Vector2 = (ed - st).normalized()

			var hits: PackedVector2Array = _lc_intersection(st, ed, last.pos, dist)

			for p in hits:

				if p.y >= last.pos.y:
					continue

				if is_collided.call(Disk.new(p, next_r)):
					continue

				var sim: float = (p - last.pos).dot(dir)

				if sim > best_sim:
					best_sim = sim
					best = p

		if best != Vector2.INF:
			return best

		dist += DIST_STEP

	return Vector2.INF

func _lc_intersection(st: Vector2, end: Vector2, o: Vector2, r: float) -> PackedVector2Array:
	var dx: float = end.x - st.x
	var dy: float = end.y - st.y
	var a: float = dx*dx + dy*dy
	
	if a < 1e-9:
		return []
		
	var b: float = 2 * (dx * (st.x - o.x) + dy * (st.y - o.y))
	var c: float = (st.x - o.x) ** 2 + (st.y - o.y) ** 2 - r * r
	var det: float = b*b - 4 * a * c
	
	if det < 0:
		return []
	var s: float = sqrt(det)
	var res: PackedVector2Array = []
	for t: float in [(-b - s) / (2 * a), (-b + s) / (2 * a)]:
		if 0 <= t and t <= 1: res.append(Vector2(st.x + t * dx, st.y + t * dy))
	return res
