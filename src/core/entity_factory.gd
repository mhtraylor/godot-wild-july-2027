class_name EntityFactory extends Node


const ITEM_SCENES: Dictionary[int, PackedScene] = {
	Item.ItemType.KEY: preload("uid://c5d15pa6cnmlf"),
}

const WORLD_OBJECT_SCENES: Dictionary[int, PackedScene] = {
	WorldObject.WorldObjectType.DOOR: preload("uid://1ymyyi55kfgc"),
	WorldObject.WorldObjectType.GOAL: preload("uid://cbxmayfjrhfhi"),
	WorldObject.WorldObjectType.STATUE: preload("uid://bc3rxpan4fcng"),
}

const ENEMY_SCENES: Dictionary[int, PackedScene] = {
	Enemy.EnemyType.SLIME: preload("uid://dhc6w26m12y23"), #this is using default enemy scene for now
	#Enemy.EnemyType.SLIME: preload("res://enemies/slime.tscn"),
	#Enemy.EnemyType.SKELETON: preload("res://enemies/skeleton.tscn"),
}

const LEVEL_SCENES: Dictionary[int, PackedScene] = {
	LevelVisual.LevelVisualType.OPENING: preload("uid://blevnh7tujd6l"),
}


## handles instantiating an opening between rooms
func create_opening() -> Node2D:
	var instance: Node = _instantiate_from_registry(
		LEVEL_SCENES,
		LevelVisual.LevelVisualType.OPENING,
		Opening
	)
	return instance as Opening


## handles instantiating the goal for the level
func create_goal() -> Node2D:
	var instance: Node = _instantiate_from_registry(
		WORLD_OBJECT_SCENES,
		WorldObject.WorldObjectType.GOAL,
		Goal
	)
	return instance as Goal


## handles instantiating a new Item
func create_item(type: Item.ItemType) -> Node2D:
	var instance: Node = _instantiate_from_registry(ITEM_SCENES, type, Item)
	return instance as Item


## handles instantiating a new WorldObject
func create_world_object(type: WorldObject.WorldObjectType) -> Node2D:
	var instance: Node = _instantiate_from_registry(WORLD_OBJECT_SCENES, type, WorldObject)
	return instance as WorldObject


## handles instantiating a new Door
func create_door() -> Node2D:
	var instance: Node = _instantiate_from_registry(
		WORLD_OBJECT_SCENES,
		WorldObject.WorldObjectType.DOOR,
		Door
	)
	return instance as Door


## handles instantiating a new Enemy
func create_enemy(type: Enemy.EnemyType) -> Node2D:
	var instance: Node = _instantiate_from_registry(ENEMY_SCENES, type, Enemy)
	return instance as Enemy


## instantiates a new entity from the registry
func _instantiate_from_registry(
	registry: Dictionary,
	type: int,
	expectedClass: Variant
) -> Node:
	if not registry.has(type):
		push_error("No scene registered for type: %s" % type)
		return null
	
	var scene: PackedScene = registry[type]
	var instance: Node = scene.instantiate()
	
	if not is_instance_of(instance, expectedClass):
		push_error(
			"Instantiated scene does not inherit from %s."
			% expectedClass
		)
		
		instance.queue_free()
		return null
	
	return instance
