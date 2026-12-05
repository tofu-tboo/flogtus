extends SceneTree

const ORDER_LIMIT: int = 1000
const FLOW_SPEED: float = 240.0
const SAMPLER_SEED: int = 3
const EPSILON: float = 0.01

var scene: Node
var generator: Node
var last_order: int = 0
var frames: int = 0
var checks: int = 0
var elapsed: float = 0.0
var minimum_gap: float = INF
var live_floatings: int = 0
var peak_live_floatings: int = 0
var violations: Array = []
var disconnected: Array = []
var strict_disconnected: Array = []
var motion_tolerance: float = 0.0
var upward_only_unreachable: Array = []
var first_disconnection: Dictionary = {}
var placement_gaps: Dictionary = {}

func _initialize() -> void:
	call_deferred("start")

func start() -> void:
	Engine.max_fps = 0
	# Allow one physics tick of flow displacement for connectivity only.
	motion_tolerance = FLOW_SPEED / Engine.physics_ticks_per_second
	seed(42)
	var river = load("res://scripts/class/river.gd")
	river.flow_speed = FLOW_SPEED
	scene = load("res://scenes/main2.tscn").instantiate()
	root.add_child(scene)
	current_scene = scene
	generator = scene.find_child("PairGapFiller", true, false).get_parent()
	generator._sampler._rng.seed = SAMPLER_SEED
	scene.child_entered_tree.connect(record_placement)
	generator.get_node("Guideliner")._rng.seed = 101
	generator.get_node("MainPathChain")._rng.seed = 102
	generator.get_node("PairGapFiller")._rng.seed = 103
	print("SOAK_STARTED flow_speed=", FLOW_SPEED, " order_limit=", ORDER_LIMIT)

func record_placement(node: Node) -> void:
	if not node.has_meta(&"spawn_order") or not is_instance_valid(generator._y_highest):
		return
	var origin = generator._y_highest
	placement_gaps[node.get_meta(&"spawn_order")] = {"origin_order": origin.get_meta(&"spawn_order"), "gap": origin.global_position.distance_to(node.global_position) - origin.get_space_radius() - node.get_space_radius()}

func _process(delta: float) -> bool:
	if generator == null:
		return false
	elapsed += delta
	frames += 1
	var order: int = generator._spawn_order
	if order != last_order or frames % 60 == 0:
		inspect()
		if order != last_order:
			print("SOAK_PROGRESS order=", order, " simulated_seconds=", snappedf(elapsed, 0.01))
		last_order = order
	if order >= ORDER_LIMIT or elapsed >= 600.0:
		generator.stop = true
		print("SOAK_RESULT ", JSON.stringify({
			"spawn_order": order - 1,
			"sampler_seed": SAMPLER_SEED,
			"flow_speed": FLOW_SPEED,
			"spawn_count": order,
			"live_floatings": live_floatings,
			"peak_live_floatings": peak_live_floatings,
			"order_limit": ORDER_LIMIT,
			"simulated_seconds": elapsed,
			"checks": checks,
			"minimum_gap": minimum_gap,
			"required_min_gap": generator.MIN_GAP,
			"edge_max_gap": generator.MAX_GAP,
			"physics_ticks_per_second": Engine.physics_ticks_per_second,
			"motion_tolerance": motion_tolerance,
			"compensated_edge_max_gap": generator.MAX_GAP + motion_tolerance,
			"strict_disconnected": strict_disconnected,
			"overlaps": violations.filter(func(v: Dictionary) -> bool: return v.gap < 0.0),
			"spacing_violations": violations,
			"disconnected": disconnected,
			"first_disconnection": first_disconnection,
			"upward_only_unreachable": upward_only_unreachable,
			"reached_limit": order >= ORDER_LIMIT,
		}))
		quit(0 if order >= ORDER_LIMIT and violations.is_empty() and disconnected.is_empty() else 1)
	return false

func inspect() -> void:
	var floatings: Array[Node2D] = []
	for child: Node in scene.get_children():
		if child is Node2D and child.has_meta(&"spawn_order") and not child.is_queued_for_deletion():
			floatings.append(child)
	live_floatings = floatings.size()
	peak_live_floatings = maxi(peak_live_floatings, live_floatings)
	if floatings.is_empty():
		return
	checks += 1
	var strict_links: Array = []
	var links: Array = []
	var upward_links: Array = []
	for i in floatings.size():
		strict_links.append([])
		links.append([])
		upward_links.append([])
	var first: int = 0
	for i in floatings.size():
		if floatings[i].get_meta(&"spawn_order") < floatings[first].get_meta(&"spawn_order"):
			first = i
		for j in range(i + 1, floatings.size()):
			var a: Node2D = floatings[i]
			var b: Node2D = floatings[j]
			var gap: float = a.global_position.distance_to(b.global_position) - a.get_space_radius() - b.get_space_radius()
			minimum_gap = minf(minimum_gap, gap)
			if gap < generator.MIN_GAP - EPSILON:
				var pair: Array = [a.get_meta(&"spawn_order"), b.get_meta(&"spawn_order")]
				if not violations.any(func(v: Dictionary) -> bool: return v.pair == pair):
					violations.append({"pair": pair, "gap": gap, "at_order": generator._spawn_order - 1, "a": a.global_position, "b": b.global_position})
			if gap <= generator.MAX_GAP + EPSILON:
				strict_links[i].append(j)
				strict_links[j].append(i)
			if gap <= generator.MAX_GAP + motion_tolerance + EPSILON:
				links[i].append(j)
				links[j].append(i)
				if b.global_position.y < a.global_position.y:
					upward_links[i].append(j)
				if a.global_position.y < b.global_position.y:
					upward_links[j].append(i)
	var strict_reached: Array = traverse(strict_links, first)
	var reached: Array = traverse(links, first)
	var upward_reached: Array = traverse(upward_links, first)
	if reached.size() < floatings.size() and first_disconnection.is_empty():
		var cross_gap: float = INF
		for i: int in reached:
			for j in floatings.size():
				if reached.has(j):
					continue
				var a: Node2D = floatings[i]
				var b: Node2D = floatings[j]
				var gap: float = a.global_position.distance_to(b.global_position) - a.get_space_radius() - b.get_space_radius()
				if gap < cross_gap:
					cross_gap = gap
					first_disconnection = {"at_order": generator._spawn_order - 1, "gap": gap, "pair": [a.get_meta(&"spawn_order"), b.get_meta(&"spawn_order")], "positions": [a.global_position, b.global_position], "radii": [a.get_space_radius(), b.get_space_radius()], "velocities": [a.linear_velocity, b.linear_velocity], "physics_frames": Engine.get_physics_frames(), "at_placement": placement_gaps.get(b.get_meta(&"spawn_order"), {})}
		print("SOAK_FIRST_DISCONNECTION ", JSON.stringify(first_disconnection))
	for i in floatings.size():
		var order: int = floatings[i].get_meta(&"spawn_order")
		if not strict_reached.has(i) and not strict_disconnected.has(order):
			strict_disconnected.append(order)
		if not reached.has(i) and not disconnected.has(order):
			disconnected.append(order)
		if not upward_reached.has(i) and not upward_only_unreachable.has(order):
			upward_only_unreachable.append(order)

func traverse(links: Array, first: int) -> Array:
	var reached: Array = [first]
	var cursor: int = 0
	while cursor < reached.size():
		for next: int in links[reached[cursor]]:
			if not reached.has(next):
				reached.append(next)
		cursor += 1
	return reached
