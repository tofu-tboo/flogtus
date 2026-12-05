extends GeneratorTask

const DIST_STEP: float = 5.0

var _rng: RandomNumberGenerator

class LC_Root:
	var p1: Vector2 = Vector2.INF
	var p2: Vector2 = Vector2.INF
	var cnt: int = 0

	func _init(a: Vector2 = Vector2.INF, b: Vector2 = Vector2.INF) -> void:
		assign(a, b)

	func clear() -> void:
		p1 = Vector2.INF
		p2 = Vector2.INF
		cnt = 0

	func assign(a: Vector2, b: Vector2 = Vector2.INF) -> int:
		p1 = a
		p2 = b
		cnt = int(a != Vector2.INF) + int(b != Vector2.INF)
		return cnt

	func add_root(v: Vector2) -> int:
		if p1 == Vector2.INF:
			p1 = v
			cnt += 1
		elif p2 == Vector2.INF:
			p2 = v
			cnt += 1

		return cnt

class SearchPath:
	var segs: PackedVector2Array
	var skip: int
	
	func _init(path: PackedVector2Array, s: int = 0) -> void:
		segs = path
		skip = s
		
	func skip_as(value: int) -> void:
		skip = mini(skip + value, segs.size() - 1)
	
	func begin() -> int:
		return skip

func _ready() -> void:
	super._ready()
	_rng = RandomNumberGenerator.new()
	_rng.randomize()
	
	
func exe(ctx: FloatingGenerator2, path: PackedVector2Array, conti: Disk = Disk.new()) -> Array[Disk]:
	assert(path is PackedVector2Array)
	var main_path_disks: Array[Disk] = []
	var search_path: SearchPath = SearchPath.new(path)
	var init_f: bool = true # DEBUG
	var tip_f: Floating # DEBUG
	
	if conti.radius <= 1e-9:
		var init_floating: Floating = ctx._sample_floating()
		conti.radius = init_floating.get_space_radius()
		conti.pos = path[0]
		
		ctx._place_floating(path[0], init_floating)
		
	var test_disk: Disk = conti
	
	main_path_disks.append(test_disk)
	while test_disk.pos.y - test_disk.radius - FloatingGenerator2.MAX_GAP > FloatingGenerator2.active_window_t - 1e-9:

		var floating: Floating = ctx._sample_floating()
		var next_r: float = floating.get_space_radius()

		var initial_skip: int = search_path.skip
		var rng_state: int = _rng.state
		var blockers: Array[Floating] = []
		var collision_test: Callable = func(d: Disk) -> bool:
			var collisions: Array[Floating] = ctx.get_collision_floatings(d)
			if d.pos.is_finite() and d.pos.y < test_disk.pos.y:
				for other: Floating in collisions:
					if not blockers.has(other):
						blockers.append(other)
			return not collisions.is_empty()
		var next_pos: Vector2
		while true:
			search_path.skip = initial_skip
			_rng.state = rng_state
			blockers.clear()
			next_pos = _find_next_pos(search_path, test_disk, next_r, collision_test)
			if next_pos != Vector2.INF:
				break
			var victim: Floating = _latest_blocker(blockers, conti.pos, test_disk.pos)
			if victim == null:
				break
			var removed_pos: Vector2 = victim.global_position
			ctx.remove_floating(victim)
			for i in range(main_path_disks.size() - 1, -1, -1):
				if main_path_disks[i].pos == removed_pos:
					main_path_disks.remove_at(i)

		if next_pos == Vector2.INF:
			floating.queue_free()
			break
			
		ctx._place_floating(next_pos, floating)
		floating.modulate = Color(0.5, 0, 0)

		tip_f = floating
		if init_f:
			tip_f.modulate = Color(0, 0.8, 0.8)
			init_f = false
		
		test_disk = Disk.new(next_pos, next_r)
		main_path_disks.append(test_disk)
	if is_instance_valid(tip_f) and not tip_f.is_queued_for_deletion():
		tip_f.modulate = Color(0, 0, 0.8)

	return main_path_disks

func _latest_blocker(blockers: Array[Floating], origin: Vector2, tip: Vector2) -> Floating:
	var latest: Floating = null
	var latest_order: int = -1
	for floating: Floating in blockers:
		if not is_instance_valid(floating) or floating.is_queued_for_deletion():
			continue
		if floating.global_position == origin or floating.global_position == tip:
			continue
		var order: int = floating.get_meta(&"spawn_order", -1)
		if order > latest_order:
			latest = floating
			latest_order = order
	return latest


func _find_next_pos(
	path: SearchPath,
	last: Disk,
	next_r: float,
	is_collided: Callable
) -> Vector2:

	var dist: float = last.radius + next_r + _rng.randf_range(FloatingGenerator2.MIN_GAP, FloatingGenerator2.MAX_GAP)
	var max_dist: float = last.radius + next_r + FloatingGenerator2.MAX_GAP + 1e-9
	var test_disk: Disk = Disk.new()
	var MAX_SEARCH_GAP: float = Floating.MAX_R + FloatingGenerator2.MAX_GAP

	while dist <= max_dist:
		var best: Vector2 = Vector2.INF
		var best_sim: float = -INF

		var search_radius: float = last.radius + MAX_SEARCH_GAP
		var search_radius2: float = search_radius * search_radius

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

			var hits: LC_Root = _lc_intersection(st, ed, last.pos, dist)

			var p1: Vector2 = hits.p1
			var p2: Vector2 = hits.p2
			test_disk.pos = p1
			test_disk.radius = next_r
			if not is_collided.call(test_disk) and hits.p1.y < last.pos.y:
				var sim: float = (p1 - last.pos).dot(dir)

				if sim > best_sim:
					best_sim = sim
					best = p1

			test_disk.pos = p2
			if not is_collided.call(test_disk) and hits.p2.y < last.pos.y:
				var sim: float = (p2 - last.pos).dot(dir)

				if sim > best_sim:
					best_sim = sim
					best = p2

		if best != Vector2.INF:
			return best

		dist += DIST_STEP

	return Vector2.INF

func _lc_intersection(st: Vector2, end: Vector2, o: Vector2, r: float) -> LC_Root:
	var root: LC_Root = LC_Root.new()
	var dx: float = end.x - st.x
	var dy: float = end.y - st.y
	var a: float = dx*dx + dy*dy
	
	if a < 1e-9:
		return root
		
	var b: float = 2 * (dx * (st.x - o.x) + dy * (st.y - o.y))
	var c: float = (st.x - o.x) ** 2 + (st.y - o.y) ** 2 - r * r
	var det: float = b*b - 4 * a * c
	
	if det < 0:
		return root
	var s: float = sqrt(det)
	
	var t1: float = (-b - s) / (2 * a)
	var t2: float = (-b + s) / (2 * a)
	if 0 <= t1 and t1 <= 1:
		root.add_root(Vector2(st.x + t1 * dx, st.y + t1 * dy))
	if 0 <= t2 and t2 <= 1:
		root.add_root(Vector2(st.x + t2 * dx, st.y + t2 * dy))
		
	return root
