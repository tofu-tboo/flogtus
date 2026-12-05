class_name ProbSampler
extends RefCounted

class Weight:
	var _rng: RandomNumberGenerator
	var _items: Array
	var _weights: PackedFloat32Array
	var _accum_w: PackedFloat32Array
	
	var _immu: bool = false
	
	func _init(items: Array, weights: PackedFloat32Array, iseed: int = INT32_MAX) -> void:
		_rng = RandomNumberGenerator.new()
		if iseed != INT32_MAX:
			_rng.seed = iseed
		else:
			_rng.randomize()
		
		sets_prob(items, weights)
		
	func _accumulate() -> void:
		var sum: float = 0.0
		for i in _weights.size():
			sum += _weights[i]
			_accum_w[i] = sum
			
	func immutable() -> Weight:
		_immu = true
		return self
		
	func append(item: Variant, weight: float) -> void:
		assert(not _immu)
		_items.append(item)
		_weights.append(weight)
		_accum_w.append(0.0)
		_accumulate()

	func insert(idx: int, item: Variant, weight: float) -> void:
		assert(not _immu)
		_items.insert(idx, item)
		_weights.insert(idx, weight)
		_accum_w.insert(idx, 0.0)
		_accumulate()
	
	func remove(idx: int) -> void:
		assert(not _immu)
		_items.remove_at(idx)
		_weights.remove_at(idx)
		_accum_w.remove_at(idx)
		_accumulate()
	
	func set_prob(idx: int, item: Variant, weight: float) -> void:
		assert(not _immu)
		_items[idx] = item
		_weights[idx] = weight
		_accumulate()
	
	func sets_prob(items: Array, weights: PackedFloat32Array) -> void:
		assert(not _immu)
		for w in weights:
			assert(w >= 0) # 0 has a role of filter
		
		var i_sz: int = items.size()
		var w_sz: int = weights.size()
		
		assert(i_sz > 0 and w_sz > 0)
		
		_items = items.duplicate()
		_weights = weights.duplicate()
		
		if i_sz > w_sz:
			var last: float = _weights[-1]
			_weights.resize(i_sz)
			
			for i in range(w_sz, i_sz):
				_weights[i] = last
		elif i_sz < w_sz:
			_weights.resize(i_sz)
		
		_accum_w.resize(i_sz)
		_accumulate()
		
	func sample() -> Variant:
		var idx := sample_idx()
		if idx == -1:
			return null
	
		return _items[idx]
		
	func sample_idx() -> int:
		if _items.is_empty():
			return -1
	
		var total := _accum_w[-1]
		if total <= 0.0:
			return -1
	
		var r: float = _rng.randf() * total
	
		for i in _accum_w.size():
			if r < _accum_w[i]:
				return i
				
		return _accum_w.size() - 1
			

class Uniform extends Weight:
	const UNIFORM_WEIGHT: float = 1.0
	
	func _init(items: Array, iseed: int = INT32_MAX) -> void:
		var uni_w := PackedFloat32Array()
		uni_w.resize(items.size())
		uni_w.fill(UNIFORM_WEIGHT)
		
		super(items, uni_w, iseed)
		
	func _toggle_prob(toggle: bool) -> float:
		return UNIFORM_WEIGHT if toggle else 0.0
	
	func append(_item: Variant, _weight: float) -> void:
		pass
	func insert(_idx: int, _item: Variant, _weight: float) -> void:
		pass
	func set_prob(_idx: int, _item: Variant, _weight: float) -> void:
		pass
	func sets_prob(_is: Array, _ws: PackedFloat32Array) -> void:
		pass
	
	func append_tog(item: Variant, toggle: bool) -> void:
		super.append(item, _toggle_prob(toggle))

	func insert_tog(idx: int, item: Variant, toggle: bool) -> void:
		super.insert(idx, item, _toggle_prob(toggle))

	func set_tog(idx: int, item: Variant, toggle: bool) -> void:
		super.set_prob(idx, item, _toggle_prob(toggle))

	func sets_tog(items: Array, toggles: Array[bool]) -> void:
		var new_w := PackedFloat32Array()
		new_w.resize(toggles.size())
		
		for i in toggles.size():
			new_w[i] = _toggle_prob(toggles[i])

		super.sets_prob(items, new_w)
