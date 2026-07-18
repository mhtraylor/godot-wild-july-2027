class_name Player extends Node2D


const DIRECTION_ROTATIONS: Dictionary = {
	Vector2i.RIGHT: 0.0,
	Vector2i.DOWN: 90.0,
	Vector2i.LEFT: 180.0,
	Vector2i.UP: 270.0,
}

var facing_direction: Vector2i = Vector2i.RIGHT

@onready var sprite: Sprite2D = %Sprite2D


func set_facing_direction(direction: Vector2i) -> void:
	if not DIRECTION_ROTATIONS.has(direction):
		return
	
	facing_direction = direction
	sprite.rotation_degrees = DIRECTION_ROTATIONS.get(facing_direction)
