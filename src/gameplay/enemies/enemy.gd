class_name Enemy extends Node2D


enum EnemyType {
	SLIME_TENTACLE,
	FEMALE_DEVIL
}

@export var type: EnemyType
@export var screen_sprite: Texture2D
