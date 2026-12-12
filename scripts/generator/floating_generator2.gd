extends Generator
class_name FloatingGenerator2

const MARGIN: float = 30.0
const MAX_GAP: float = 60.0
const MIN_GAP: float = 20.0
const BOT_EXTRA: float = MAX_GAP + Floating.MAX_R * 2.0

static var active_window_l: float
static var active_window_w: float
static var active_window_t: float
static var active_window_h: float
static var active_window_b: float
static var active_window_r: float
static var active_window: Rect2
static func pt_valid_test(pt: Vector2) -> bool:
	return active_window.has_point(pt)
static func x_valid_test(x: float) -> bool:
	return active_window_l <= x and x <= active_window_r
static func y_high_enough(y: float, origin_y: float) -> bool:
	return y - 1e-9 < origin_y + BOT_EXTRA

var stop: bool = false
var _spawn_order: int = 0

var _lotus_leaf: PackedScene = load("res://objects/lotus_leaf.tscn")
var _lotus_flower: PackedScene = load("res://objects/lotus_flower.tscn")
var _floatings: Array[Callable] = [
	func() -> Floating:
		var inst: LotusLeaf = _lotus_leaf.instantiate()
		inst.assign_size(LotusLeaf.SIZE.LARGE)
		return inst,
	func() -> Floating:
		var inst: LotusLeaf = _lotus_leaf.instantiate()
		inst.assign_size(LotusLeaf.SIZE.BIG)
		return inst,
	func() -> Floating:
		var inst: LotusLeaf = _lotus_leaf.instantiate()
		inst.assign_size(LotusLeaf.SIZE.MEDIUM)
		return inst,
	func() -> Floating:
		var inst: LotusLeaf = _lotus_leaf.instantiate()
		inst.assign_size(LotusLeaf.SIZE.SMALL)
		return inst,
	func() -> Floating:
		var inst: LotusLeaf = _lotus_leaf.instantiate()
		inst.assign_size(LotusLeaf.SIZE.TINY)
		return inst,
	func() -> Floating:
		return _lotus_flower.instantiate()

]
var _spawn_weights: PackedFloat32Array = [35, 30, 20, 10, 5, 5]
var _sampler: ProbSampler.Weight = ProbSampler.Weight.new(_floatings, _spawn_weights)


class _SerialGrid:
	var _cell: Array = []
	var _cell_sz: float
	var _sz: Vector2i
	var _offset: Vector2
	
	func _init(csz: float, x: int, y: int, ofs: Vector2) -> void:
		_cell_sz = csz
		_sz = Vector2i(x, y)
		_cell.resize(x * y)
		_offset = ofs
	
	func insert(vec: Vector2, entry: Variant) -> void:
		var idx: int = vec2idx(vec)
		assert(_cell[idx] == null)
		_cell[idx] = entry
	func insert_at(x: int, y: int, entry: Variant) -> void:
		var idx: int = pos2idx(x, y)
		assert(_cell[idx] == null)
		_cell[idx] = entry

	func del(vec: Vector2) -> void:
		_cell[vec2idx(vec)] = null

	func clear() -> void:
		_cell.fill(null)

	func get_v(vec: Vector2) -> Variant:
		return _cell[vec2idx(vec)]
	func get_at(x: int, y: int) -> Variant:
		return _cell[pos2idx(x, y)]

	func size() -> Vector2i:
		return _sz

	func pos2idx(x: int, y: int) -> int:
		return clamp(x, 0, _sz.x - 1) + clamp(y, 0, _sz.y - 1) * _sz.x
	func vec2idx(vec: Vector2) -> int:
		return pos2idx(xpos(vec.x), ypos(vec.y))
	func vec2pos(vec: Vector2) -> Vector2i:
		return Vector2(xpos(vec.x), ypos(vec.y))

	func xpos(x: float) -> int:
		return clamp(floor((x - _offset.x) / _cell_sz), 0, _sz.x - 1)
	func ypos(y: float) -> int:
		return clamp(floor((y - _offset.y) / _cell_sz), 0, _sz.y - 1)

	func rangey() -> Array[int]:
		return range(0, _sz.y)
	func rangex() -> Array[int]:
		return range(0, _sz.x)
	func rrangey() -> Array[int]:
		return range(_sz.y - 1, -1, -1)
	func rrangex() -> Array[int]:
		return range(_sz.x - 1, -1, -1)


var _grid: _SerialGrid

# continuity
var _y_highs: Array[Floating] = []
var _y_highest: Floating = null
var _last_dir: Vector2 = Vector2.UP

func _ready() -> void:
	active_window_l = MARGIN
	active_window_w = Utility.world_size.x - 2.0 * MARGIN
	active_window_h = Utility.world_size.y - MARGIN
	# Keep the largest rotated sprite fully above the viewport at birth.
	active_window_b = -Floating.MAX_R * 2.0
	active_window_t = active_window_b - active_window_h
	active_window_r = active_window_l + active_window_w
	active_window = Rect2(active_window_l, active_window_t, active_window_w, active_window_h)

	SingletonHook.sure_only_one_load(self)
	
	var cell_sz: float = (Floating.MIN_R * 2.0 + MIN_GAP) / 1.414
	_grid = _SerialGrid.new(
		cell_sz,
		ceili(active_window_w / cell_sz),
		ceili((active_window_h + BOT_EXTRA) / cell_sz),
		Vector2(0, active_window_t)
	)

	generate.call_deferred(true)
	
func generate(init: bool = false) -> void:
	var p1_last: Floating = null
	var main_path_disks: Array[Disk]
	if stop:
		return
	if not init:
		p1_last = _y_highest
		for plat: Floating in _y_highs:
			_grid.insert(plat.position, Dock.make_from(plat))

	var origin: Vector2 = Vector2.INF
	if p1_last != null:
		origin = p1_last.position
	var path: PackedVector2Array = $Guideliner.exe(origin, _last_dir)
	_last_dir = $Guideliner.end_dir
	
	if p1_last != null:
		main_path_disks = $MainPathChain.exe(self, path, Disk.new(p1_last.position, p1_last.get_space_radius()))
	else:
		main_path_disks = $MainPathChain.exe(self, path)

	var pair_gap_floatings: Array[Floating] = $PairGapFiller.exe(self, main_path_disks)
	_collect_y_highs(main_path_disks, pair_gap_floatings)

	$TrackerPatcher.exe(self, _y_highest)
	
	_grid.clear()


func _collect_y_highs(main_path_disks: Array[Disk], pair_gap_floatings: Array[Floating]) -> void:
	_y_highs = []
	var origin_y: float = main_path_disks.back().pos.y
	_y_highest = _grid.get_v(main_path_disks.back().pos).platform as Floating

	for i in range(main_path_disks.size() - 1, -1, -1):
		var disk: Disk = main_path_disks[i]
		if not y_high_enough(disk.pos.y, origin_y):
			break
		_y_highs.append(_grid.get_v(disk.pos).platform as Floating)

	for plat: Floating in pair_gap_floatings:
		if not y_high_enough(plat.position.y, origin_y):
			continue
		_y_highs.append(plat)



func _sample_floating() -> Floating:
	var sample: Floating = _sampler.sample().call()
	sample.hide()
	return sample

func get_nearby_disks(vpos: Vector2, radius: float) -> Array[Disk]:
	var disks: Array[Disk] = []
	for y in range(_grid.ypos(vpos.y - radius), _grid.ypos(vpos.y + radius) + 1):
		for x in range(_grid.xpos(vpos.x - radius), _grid.xpos(vpos.x + radius) + 1):
			var other: Dock = _grid.get_at(x, y)
			if other != null:
				disks.append(other.disk)
	return disks


func _collision_bw(d1: Disk, d2: Disk) -> bool:
	return Disk.gap(d1, d2) < MIN_GAP

func get_collision_floatings(d: Disk) -> Array[Floating]:
	var collisions: Array[Floating] = []
	if not d.pos.is_finite():
		return collisions
	var half_range: float = d.radius + MIN_GAP + Floating.MAX_R
	for y in range(_grid.ypos(d.pos.y - half_range), _grid.ypos(d.pos.y + half_range) + 1):
		for x in range(_grid.xpos(d.pos.x - half_range), _grid.xpos(d.pos.x + half_range) + 1):
			var other: Dock = _grid.get_at(x, y)
			if other != null and _collision_bw(other.disk, d):
				collisions.append(other.platform as Floating)
	return collisions

func _collision_around(d: Disk) -> bool:
	return not get_collision_floatings(d).is_empty()

func remove_floating(floating: Floating) -> void:
	_grid.del(floating.global_position)
	_y_highs.erase(floating)
	floating.queue_free()


func _place_floating(pos: Vector2, f: Floating) -> void:
	f.set_meta(&"spawn_order", _spawn_order)
	_spawn_order += 1
	f.global_position = pos
	get_tree().current_scene.add_child(f)
	_grid.insert(pos, Dock.make_from(f))
	f.show()
