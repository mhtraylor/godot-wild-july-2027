class_name Item extends Node2D


enum ItemType {
	KEY
}

@export var type: ItemType
@export var inventory_sprite: Texture2D
@export var screen_sprite: Texture2D
@export var amount: int = 0
