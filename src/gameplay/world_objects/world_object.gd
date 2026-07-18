class_name WorldObject extends Node2D


enum WorldObjectType {
	DOOR,
	GOAL,
	STATUE
}

@export var type: WorldObjectType
@export var display_sprite: Texture2D
