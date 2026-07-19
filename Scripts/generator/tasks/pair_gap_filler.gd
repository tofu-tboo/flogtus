extends GeneratorTask

var SPAWN_PROB: float = 0.75
const MAX_TRY_2_ADJ: int = 10
const DIST_STEP: float = 5.0

var _rng: RandomNumberGenerator

class CC_Root:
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

class NeighData:
	var aboves: Array[float] = []
	var belows: Array[float] = []
	var min_gap: float = INF
	
	func append_a(g: float) -> void:
		aboves.append(g)

	func append_b(g: float) -> void:
		belows.append(g)

	func set_min(v: float) -> void:
		if v < min_gap:
			min_gap = v

class DistAdjData:
	var d1: float
	var d2: float
	var changed: bool = false

	func _init(a: float = 0.0, b: float = 0.0) -> void:
		d1 = a
		d2 = b
	func set_d1(v: float) -> void:
		d1 = v
		changed = true

	func set_d2(v: float) -> void:
		d2 = v
		changed = true

func _ready() -> void:
	_rng = RandomNumberGenerator.new()
	_rng.randomize()

func exe(ctx: FloatingGenerator2, main_path_disks: Array[Disk]) -> void:
	var att: int = 0
	var fail: int = 0
	
	for i in range(1, main_path_disks.size()):
		var placed: bool = false
		if _rng.randf() >= SPAWN_PROB:
			continue
		att += 1
		var new_one: Floating = ctx._sample_floating()
		var a: Disk = main_path_disks[i - 1]
		var b: Disk = main_path_disks[i]
		var r: float = new_one.get_space_radius()
		var d1: float = _sample_dist(a.radius, r)
		var d2: float = _sample_dist(b.radius, r)
		prints("disks", a.radius, b.radius, r)
		
		for _i in MAX_TRY_2_ADJ:
			var cands: CC_Root = _cc_intersection(a.pos, d1, b.pos, d2)
			var target: Vector2
			
			if cands.cnt == 0:
				prints("no roots(c1 r1 c2 r2)", a.pos, d1, b.pos, d2)
				d1 = _sample_dist(a.radius, r)
				d2 = _sample_dist(b.radius, r)
				continue
			elif FloatingGenerator2.pt_valid_test(cands.p1):
				target = cands.p1
			elif FloatingGenerator2.pt_valid_test(cands.p2):
				target = cands.p2
			else:
				d1 = _sample_dist(a.radius, r)
				d2 = _sample_dist(b.radius, r)
				prints("invalid pt", cands.p1, cands.p2, "BIGBIGBIGBIG" if r >= 25.0 else "")
				continue
			
			var neigh: NeighData = _check_neighbors(target, r, ctx._grid)
			var res: DistAdjData = _adjust_dist(neigh, a.radius, b.radius, r, d1, d2)
			d1 = res.d1
			d2 = res.d2
			if res.changed:
				prints("adjusted", res.d1, res.d2, r)
				continue
			elif ctx._collision_around(Disk.new(target, new_one.get_space_radius())):
				d1 = _sample_dist(a.radius, r)
				d2 = _sample_dist(b.radius, r)
				prints("coll")
				continue
			ctx._place_floating(target, new_one)
			new_one.modulate = Color(0.3, 0.15 * i,0)
			
			placed = true
			break
		if not placed:
			fail += 1
	prints("ratio", fail, "/", att)

func _check_neighbors(vpos: Vector2, r: float, grid: FloatingGenerator2._SerialGrid) -> NeighData:
	var sr: float = Floating.MAX_R + r + FloatingGenerator2.MAX_GAP
	var dat: NeighData = NeighData.new()
	
	for y in range(grid.ypos(vpos.y - sr), grid.ypos(vpos.y + sr) + 1):
		for x in range(grid.xpos(vpos.x - sr), grid.xpos(vpos.x + sr) + 1):
			var other: Dock = grid.get_at(x, y)
			if other == null or other.disk.pos == vpos:
				continue
			var ddx: float = vpos.x - other.disk.pos.x
			var ddy: float = vpos.y - other.disk.pos.y
			var d_i: float = sqrt(ddx*ddx + ddy*ddy)
			var gap: float = d_i - other.disk.radius - r
			
			dat.set_min(gap)
			if other.disk.pos.y < vpos.y:
				dat.append_a(gap)
			else:
				dat.append_b(gap)
	return dat

func _adjust_dist(neigh_dat: NeighData, r1: float, r2: float, r3: float, d1: float, d2: float, step: float = DIST_STEP) -> DistAdjData:
	var res: DistAdjData = DistAdjData.new(d1, d2)
	# 케이스 A (all / 충돌 방지): 주변 이웃 중 하나라도 실제 gap이 MIN_GAP 미만이면
	# -> a/b 쪽 거리를 늘려서 후보점 자체를 더 멀리 밀어냄 (양쪽 다 확장)
	if neigh_dat.min_gap < INF:
		var deficit: float = ceilf(FloatingGenerator2.MIN_GAP - neigh_dat.min_gap)
		if deficit > 0:
			res.set_d1(_gap_clamp_to_dist(d1 + deficit, r1, r3))
			res.set_d2(_gap_clamp_to_dist(d2 + deficit, r2, r3))
			prints(
				"adjust",
				"deficit", deficit,
				"old", d1, d2,
				"new", res.d1, res.d2,
				"r", r1, r2, r3)
			return res

	# 케이스 B (any / 연결성): 위쪽 방향에 [MIN_GAP, MAX_GAP] 안에 드는 이웃이
	# 하나도 없으면 그쪽만 확장. a가 위쪽 이웃으로 잡혀 있다면 이 케이스는
	# a와의 gap이 이미 보장돼 있어 사실상 트리거되지 않음 -- 트리거된다면
	# a/b가 _check_neighbors의 탐색 반경 밖으로 빠졌거나 grid에 없는 상황.
	if not _direction_ok(neigh_dat.aboves):
		res.set_d1(_gap_clamp_to_dist(d1 + step, r1, r3))
	if not _direction_ok(neigh_dat.belows):
		res.set_d2(_gap_clamp_to_dist(d2 + step, r2, r3))

	return res


func _direction_ok(gaps: Array[float]) -> bool:
	if gaps.is_empty():
		return true
	for g in gaps:
		if FloatingGenerator2.MIN_GAP <= g and g <= FloatingGenerator2.MAX_GAP:
			return true
	return false

func _gap_clamp_to_dist(val: float, my_r: float, your_r: float) -> float:
	var MIN_GAP: float = FloatingGenerator2.MIN_GAP
	var MAX_GAP: float = FloatingGenerator2.MAX_GAP
	
	return clampf(val, my_r + your_r + MIN_GAP, my_r + your_r + MAX_GAP)

func _sample_dist(r1: float, r2: float) -> float:
	return r1 + r2 + _rng.randf_range(FloatingGenerator2.MIN_GAP, FloatingGenerator2.MAX_GAP)

func _cc_intersection(c1: Vector2, r1: float, c2: Vector2, r2: float) -> CC_Root:

	var root: CC_Root = CC_Root.new()

	var d: float = c1.distance_to(c2)

	# 교점 없음
	if d < 1e-9:
		return root
	if d > r1 + r2:
		return root
	if d < absf(r1 - r2):
		return root

	var a: float = (r1 * r1 - r2 * r2 + d * d) / (2.0 * d)
	var h2: float = r1 * r1 - a * a

	if h2 < -1e-6:
		return root

	h2 = maxf(h2, 0.0)
	var h: float = sqrt(h2)

	var p: Vector2 = c1 + (c2 - c1) * (a / d)
	var perp: Vector2 = Vector2(-(c2.y - c1.y), c2.x - c1.x).normalized()

	if h <= 1e-6:
		root.assign(p) # 접점
	else:
		root.assign(
			p + perp * h,
			p - perp * h
		)

	return root
