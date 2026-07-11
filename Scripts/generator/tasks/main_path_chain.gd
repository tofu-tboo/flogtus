extends GeneratorTask

var _rng: RandomNumberGenerator

func _ready() -> void:
    _rng = RandomNumberGenerator.new()
	_rng.randomize()
	
	
func exe(path: PackedVector2Array, ctx: ) -> Variant:
    assert(path is PackedVector2Array)
	
	var cur_center: Vector2 = path[0]
	for l in path:
	    
		
	
    return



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
    for t in [(-b - s) / (2 * a), (-b + s) / (2 * a)]:
        if 0 <= t <= 1: res.append((st.x + t * dx, st.y + t * dy))
    return res


