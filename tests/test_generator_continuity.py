"""Run production continuity methods in Godot without unrelated game resources."""
from pathlib import Path
import subprocess
import tempfile
import unittest

ROOT = Path(__file__).resolve().parents[1]


class GeneratorContinuityTest(unittest.TestCase):
    def test_cross_session_obstacles(self):
        source = (ROOT / 'scripts/generator/floating_generator2.gd').read_text()
        self.assertIn('func _collect_y_highs(', source, 'Missing continuity collection')
        constants = source[source.index('const MARGIN:'):source.index('var stop:')]
        grid = source[source.index('class _SerialGrid:'):source.index('var _grid:')]
        collect = source[source.index('func generate('):source.index('func _sample_floating(')]
        collision = source[source.index('func get_nearby_disks('):source.index('func _place_floating(')]
        with tempfile.TemporaryDirectory() as directory:
            path = Path(directory)
            (path / 'project.godot').write_text('[application]\nconfig/name="Continuity regression"\n')
            (path / 'floating.gd').write_text('''class_name Floating extends Node2D
const MIN_R: float = 10.0
const MAX_R: float = 30.0
func get_space_radius() -> float:
	return 10.0
''')
            (path / 'disk.gd').write_text((ROOT / 'scripts/class/disk.gd').read_text())
            (path / 'dock.gd').write_text((ROOT / 'scripts/class/dock.gd').read_text().replace('Platform', 'Floating'))
            (path / 'generator_task.gd').write_text((ROOT / 'scripts/generator/generator_task.gd').read_text())
            (path / 'generator.gd').write_text('class_name FloatingGenerator2 extends Node\n' + constants + grid + '''
var _grid: _SerialGrid
var _y_highs: Array[Floating] = []
var _y_highest: Floating
var _last_dir: Vector2 = Vector2.UP
var stop: bool = false
var _spawn_order: int = 0
var last_sample: Floating
func _sample_floating() -> Floating:
	last_sample = Floating.new()
	return last_sample
''' + collect + collision + source[source.index('func _place_floating('):])
            (path / 'main_path_chain.gd').write_text((ROOT / 'scripts/generator/tasks/main_path_chain.gd').read_text())
            (path / 'pair_gap_filler.gd').write_text((ROOT / 'scripts/generator/tasks/pair_gap_filler.gd').read_text())
            (path / 'test.gd').write_text('''extends SceneTree
class Guide extends Node:
	var end_dir: Vector2 = Vector2.UP
	func exe(origin: Vector2 = Vector2.INF, _last_dir: Vector2 = Vector2.UP) -> PackedVector2Array:
		return PackedVector2Array([Vector2(100, 0) if origin == Vector2.INF else origin])
class Main extends Node:
	func exe(ctx: FloatingGenerator2, path: PackedVector2Array, conti: Disk = Disk.new()) -> Array[Disk]:
		if conti.radius == 0:
			var first: Floating = Floating.new()
			ctx._place_floating(path[0], first)
			conti = Dock.make_from(first).disk
		var next: Floating = Floating.new()
		ctx._place_floating(conti.pos + Vector2(0, -40), next)
		return [conti, Dock.make_from(next).disk]
class Tracker extends Node:
	var target: Floating
	func exe(_ctx: FloatingGenerator2, highest: Floating) -> void:
		target = highest
class RetryChain extends "res://main_path_chain.gd":
	var draws: Array[int] = []
	var calls: int = 0
	func _find_next_pos(path: SearchPath, _last: Disk, _radius: float, is_collided: Callable) -> Vector2:
		assert(path.skip == 0)
		path.skip = 1
		draws.append(_rng.randi())
		calls += 1
		if is_collided.call(Disk.new(Vector2(115, -160), 10)):
			return Vector2.INF
		return Vector2(100, -400)
var ctx: FloatingGenerator2
func platform_at(y: float, x: float = 100.0) -> Floating:
	var f: Floating = Floating.new()
	f.position = Vector2(x, y)
	ctx.add_child(f)
	ctx._grid.insert(f.position, Dock.make_from(f))
	return f
func _initialize() -> void:
	call_deferred("_run")
func _run() -> void:
	ctx = FloatingGenerator2.new()
	root.add_child(ctx)
	current_scene = ctx
	ctx._grid = FloatingGenerator2._SerialGrid.new(10.0, 50, 100, Vector2(0, -300))
	var far: Floating = platform_at(121, 50)
	var boundary: Floating = platform_at(120)
	var checkpoint: Floating = platform_at(0)
	var older: Floating = platform_at(110)
	ctx._y_highs = [older, checkpoint]
	var high: Floating = platform_at(-20, 200)
	var filler_boundary: Floating = platform_at(120, 200)
	var filler_far: Floating = platform_at(121, 300)
	var filler_inside: Floating = platform_at(100, 400)
	var main_path_disks: Array[Disk] = [Dock.make_from(far).disk, Dock.make_from(boundary).disk, Dock.make_from(checkpoint).disk]
	var pair_gap_floatings: Array[Floating] = [high, filler_boundary, filler_far, filler_inside]
	ctx._collect_y_highs(main_path_disks, pair_gap_floatings)
	assert(ctx._y_highest == checkpoint and ctx._y_highs.has(high))
	assert(ctx._y_highs.size() == 5)
	assert(ctx._y_highs.has(boundary) and ctx._y_highs.has(filler_boundary))
	assert(not ctx._y_highs.has(older) and ctx._y_highs.has(filler_inside))
	assert(not ctx._y_highs.has(far) and not ctx._y_highs.has(filler_far))
	# Reinsert retained obstacles exactly as generate() does.
	ctx._grid.clear()
	for plat: Floating in ctx._y_highs:
		ctx._grid.insert(plat.position, Dock.make_from(plat))
	assert(ctx._collision_around(Disk.new(Vector2(400, 70), 30)))
	# Only current phase results contribute to the new continuity state.
	var next: Floating = platform_at(-10, 300)
	main_path_disks = [Dock.make_from(next).disk]
	ctx._collect_y_highs(main_path_disks, [])
	assert(ctx._y_highs == [next] and ctx._y_highest == next)
	# A new far-above checkpoint prunes obsolete obstacles.
	var above: Floating = platform_at(-250, 100)
	main_path_disks = [Dock.make_from(above).disk]
	ctx._collect_y_highs(main_path_disks, [])
	assert(ctx._y_highs == [above])
	# Execute the actual filler against an empty path and a deterministic pair.
	var filler = load("res://pair_gap_filler.gd").new()
	filler._rng = RandomNumberGenerator.new()
	filler._rng.seed = 123
	main_path_disks = []
	assert(filler.exe(ctx, main_path_disks).is_empty())
	ctx._grid.clear()
	var self_platform: Floating = platform_at(-100, 100)
	platform_at(-160, 100)
	platform_at(-40, 100)
	platform_at(-100, 200)
	platform_at(-100, 210)
	assert(ctx.get_nearby_disks(self_platform.position, 100).size() == 4)
	assert(ctx.get_nearby_disks(Vector2(400, 400), 10).is_empty())
	var neigh = filler._check_neighbors(self_platform.position, 10, ctx)
	assert(neigh.min_gap == 40)
	assert(neigh.aboves.size() == 1 and neigh.aboves[0] == 40)
	assert(neigh.belows.size() == 2 and neigh.belows.has(40.0) and neigh.belows.has(80.0))
	ctx._grid.clear()
	var a: Floating = platform_at(-100, 100)
	var b: Floating = platform_at(-100, 180)
	FloatingGenerator2.active_window = Rect2(0, -300, 500, 600)
	filler.SPAWN_PROB = 1.0
	main_path_disks = [Dock.make_from(a).disk, Dock.make_from(b).disk]
	var result: Array[Floating] = filler.exe(ctx, main_path_disks)
	assert(result.size() == 1)
	assert(ctx._grid.get_v(result[0].position).platform == result[0])
	# Failed placement must release the instantiated, unparented platform.
	FloatingGenerator2.active_window = Rect2()
	result = filler.exe(ctx, main_path_disks)
	assert(result.is_empty())
	assert(ctx.last_sample.get_parent() == null)
	assert(ctx.last_sample.is_queued_for_deletion())
	# Exercise initial/follow-up generation and fixed grid reuse.
	var guide: Guide = Guide.new()
	guide.name = "Guideliner"
	ctx.add_child(guide)
	var main: Main = Main.new()
	main.name = "MainPathChain"
	ctx.add_child(main)
	filler.name = "PairGapFiller"
	ctx.add_child(filler)
	filler.SPAWN_PROB = 0.0
	var tracker: Tracker = Tracker.new()
	tracker.name = "TrackerPatcher"
	ctx.add_child(tracker)
	FloatingGenerator2.active_window_t = -300
	FloatingGenerator2.active_window_b = 0
	FloatingGenerator2.active_window_w = 500
	ctx._grid.clear()
	var grid = ctx._grid
	ctx.generate(true)
	assert(ctx._y_highest.position.y == -40)
	for plat: Floating in ctx._y_highs:
		plat.position.y += 80
	ctx.generate()
	assert(ctx._y_highest.position.y == 0)
	assert(ctx._y_highs.size() == 2)
	assert(tracker.target == ctx._y_highest)
	assert(ctx._grid == grid)
	# Actual MainPathChain retry loop removes newest blockers, preserves RNG and skip.
	ctx._grid.clear()
	var start: Floating = Floating.new()
	ctx._place_floating(Vector2(60, 0), start)
	var older_blocker: Floating = Floating.new()
	ctx._place_floating(Vector2(100, -160), older_blocker)
	var recent_blocker: Floating = Floating.new()
	ctx._place_floating(Vector2(130, -160), recent_blocker)
	assert(recent_blocker.get_meta(&"spawn_order") > older_blocker.get_meta(&"spawn_order"))
	var before_reinsert: int = ctx._spawn_order
	ctx._y_highs = [older_blocker, recent_blocker]
	var chain: RetryChain = RetryChain.new()
	chain._rng = RandomNumberGenerator.new()
	chain._rng.seed = 42
	var blocked: Array[Floating] = [start, recent_blocker, older_blocker]
	assert(chain._latest_blocker(blocked, start.global_position, older_blocker.global_position) == recent_blocker)
	var retry_path: PackedVector2Array = [Vector2(60, 0), Vector2(100, -450)]
	var retry_result: Array[Disk] = chain.exe(ctx, retry_path, Dock.make_from(start).disk)
	assert(chain.calls == 3 and retry_result.size() == 2)
	assert(chain.draws[0] == chain.draws[1] and chain.draws[1] == chain.draws[2])
	assert(older_blocker.is_queued_for_deletion() and recent_blocker.is_queued_for_deletion())
	assert(not start.is_queued_for_deletion())
	assert(ctx._y_highs.is_empty())
	assert(ctx.get_collision_floatings(Disk.new(Vector2(115, -160), 10)).is_empty())
	assert(ctx._spawn_order == before_reinsert + 1)
	chain.free()
	ctx.free()
	print("CONTINUITY_TEST_PASSED")
	quit()
''')
            imported = subprocess.run(['godot', '--headless', '--path', directory, '--editor', '--quit'], capture_output=True, text=True, timeout=30)
            self.assertNotIn('SCRIPT ERROR', imported.stdout + imported.stderr)
            run = subprocess.run(['godot', '--headless', '--path', directory, '--quit-after', '2', '--script', 'test.gd'], capture_output=True, text=True, timeout=15)
            output = run.stdout + run.stderr
            self.assertEqual(run.returncode, 0, output)
            self.assertNotIn('SCRIPT ERROR', output)
            self.assertIn('CONTINUITY_TEST_PASSED', output)


if __name__ == '__main__':
    unittest.main()
