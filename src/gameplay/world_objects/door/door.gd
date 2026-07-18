class_name Door extends WorldObject


const DIRECTION_ROTATIONS: Dictionary = {
	Vector2i.RIGHT: 0.0,
	Vector2i.DOWN: 90.0,
	Vector2i.LEFT: 180.0,
	Vector2i.UP: 270.0,
}

var facing_direction: Vector2i = Vector2i.RIGHT
var is_locked: bool = false

@onready var sprite: Sprite2D = %Sprite2D


func set_door_direction(direction: Vector2i) -> void:
	if not DIRECTION_ROTATIONS.has(direction):
		return
	
	facing_direction = direction
	sprite.rotation_degrees = DIRECTION_ROTATIONS.get(facing_direction)
	sprite.position = facing_direction * Vector2i(4, 4)


func set_door_locked() -> void:
	sprite.modulate = Color("#ff80aa")
	is_locked = true


func set_door_unlocked() -> void:
	sprite.modulate = Color.WHITE
	is_locked = false
