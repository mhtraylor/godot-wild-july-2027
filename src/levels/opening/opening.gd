class_name Opening extends LevelVisual


var facing_direction: Vector2i = Vector2i.RIGHT

@onready var sprite: Sprite2D = %Sprite2D


func set_opening_direction(direction: Vector2i) -> void:
	sprite.position = direction * Vector2i(4, 4)
