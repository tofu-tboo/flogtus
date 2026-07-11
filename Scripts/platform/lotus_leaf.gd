class_name LotusLeaf extends Lotus
	
enum SIZE { TINI = 10, SMALL = 15, MEDIUM = 20, BIG = 25, LARGE = 30 }

func _ready() -> void:
	super()
	
	assert($Shape.shape is CircleShape2D)
	
	has_state = false
	can_collapse = false
	
func get_space_radius() -> float:
	return $Shape.shape.radius

func assign_size(size: float) -> void:
	$Shape.shape.radius = floor(size)
	
	match int(size):
		SIZE.TINI:
			$Sprite.texture = load("res://textures/platforms/floatings/lotus_leaf_tini.png")
		SIZE.SMALL:
			$Sprite.texture = load("res://textures/platforms/floatings/lotus_leaf_small.png")
		SIZE.MEDIUM:
			$Sprite.texture = load("res://textures/platforms/floatings/lotus_leaf_medium.png")
		SIZE.BIG:
			$Sprite.texture = load("res://textures/platforms/floatings/lotus_leaf_big.png")
		SIZE.LARGE:
			$Sprite.texture = load("res://textures/platforms/floatings/lotus_leaf_large.png")
