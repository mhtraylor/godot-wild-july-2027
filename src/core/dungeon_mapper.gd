class_name DungeonMapper extends Node


const SOURCE_ID: int = 0  ## tileset source
const FLOOR_TILE: Vector2i = Vector2i(0, 0) ## tile position on tileset

@onready var entity_factory: EntityFactory = %EntityFactory
@onready var floor_layer: TileMapLayer = %FloorLayer
@onready var openings_root: Node2D = %OpeningsRoot
@onready var item_root: Node2D = %ItemRoot
@onready var enemy_root: Node2D = %EnemyRoot
@onready var world_object_root: Node2D = %WorldObjectRoot

var current_dungeon: Dictionary = {}
var spawned_openings: Dictionary[String, Opening] = {}
var spawned_items: Dictionary[Vector2i, Item] = {}
var spawned_world_objects: Dictionary[Vector2i, WorldObject] = {}
var spawned_enemies: Dictionary[Vector2i, Enemy] = {}



func generate_dungeon(newDungeon: Dictionary) -> void:
	current_dungeon = newDungeon
	for roomPosition: Vector2i in current_dungeon:
		var roomData: Dictionary = current_dungeon[roomPosition]
		draw_room(roomPosition)
		generate_room_contents(roomPosition, roomData)


func draw_room(roomPosition: Vector2i) -> void:
	floor_layer.set_cell(roomPosition, SOURCE_ID, FLOOR_TILE)


func generate_room_contents(roomPosition: Vector2i, roomData: Dictionary) -> void:
	if roomData.has("openings"):
		spawn_openings(roomPosition, roomData.get("openings"))
	
	if roomData.has("goal"):
		spawn_goal(roomPosition)
	
	if roomData.has("item"):
		spawn_item(roomPosition, roomData.get("item"))
	
	if roomData.has("world_object"):
		spawn_world_object(roomPosition, roomData.get("world_object"))
	
	if roomData.has("enemy"):
		spawn_enemy(roomPosition, roomData.get("enemy"))


## returns the center position of a specific room in local space
func get_local_position(gridPosition: Vector2i) -> Vector2:
	return floor_layer.map_to_local(gridPosition)


## spawns the sprite to show an opening
func spawn_openings(roomPosition: Vector2i, openingsData: Array) -> void:
	for direction: Vector2i in openingsData:
		var openingKey: String = get_opening_key(roomPosition, direction)
		
		if spawned_openings.has(openingKey):
			continue
		
		var opening: Opening = entity_factory.create_opening()
		
		openings_root.add_child(opening)
		opening.global_position = get_local_position(roomPosition)
		opening.set_opening_direction(direction)
		
		spawned_openings[openingKey] = opening


## generates a key for an opening between two rooms
func get_opening_key(roomPosition: Vector2i, direction: Vector2i) -> String:
	var otherRoom: Vector2i = roomPosition + direction
	
	var currentRoom: Vector2i = roomPosition
	var nextRoom: Vector2i = otherRoom
	
	if (
		nextRoom.x < currentRoom.x 
		or (nextRoom.x == currentRoom.x and nextRoom.y < currentRoom.y)
	):
		currentRoom = otherRoom
		nextRoom = roomPosition
	
	return "%d,%d:%d,%d" % [currentRoom.x, currentRoom.y, nextRoom.x, nextRoom.y]


## spawns the goal room (if we want this)
func spawn_goal(roomPosition: Vector2i) -> void:
	var goal: Goal = entity_factory.create_goal()
	
	if goal == null:
		return
	
	world_object_root.add_child(goal)
	goal.global_position = get_local_position(roomPosition)


## spawns a new Item into the passed room
func spawn_item(roomPosition: Vector2i, itemData: Dictionary) -> void:
	var itemType: Item.ItemType = itemData.get("type")
	var item: Item = entity_factory.create_item(itemType)
	
	if item == null:
		return
	
	item_root.add_child(item)
	item.global_position = get_local_position(roomPosition)
	
	spawned_items[roomPosition] = item


## removes an Item from the passed room
func remove_item_at(roomPosition: Vector2i) -> void:
	## remove dungeon item
	if not current_dungeon.has(roomPosition):
		return
	current_dungeon[roomPosition].erase("item")
	
	## remove visual item
	if not spawned_items.has(roomPosition):
		return
	
	var item: Item = spawned_items[roomPosition]
	if is_instance_valid(item):
		item.queue_free()
	
	spawned_items.erase(roomPosition)


## spawns a new WorldObject into the passed room
func spawn_world_object(roomPosition: Vector2i, worldObjectData: Dictionary) -> void:
	var worldObjectType: WorldObject.WorldObjectType = worldObjectData.get("type")
	var worldObject: WorldObject = entity_factory.create_world_object(worldObjectType)
	
	if worldObject == null:
		return
	
	if worldObjectType == WorldObject.WorldObjectType.DOOR:
		var doorDirection: Vector2i = worldObjectData.get("direction")
		var doorLocked: Variant = worldObjectData.get("locked")
		world_object_root.add_child(worldObject)
		worldObject.global_position = get_local_position(roomPosition)
		worldObject.set_door_direction(doorDirection)
		if doorLocked:
			worldObject.set_door_locked()
	else:
		world_object_root.add_child(worldObject)
		worldObject.global_position = get_local_position(roomPosition)
	
	spawned_world_objects[roomPosition] = worldObject


## handles unlocking a door
func unlock_door(doorPosition: Vector2i) -> void:
	## unlock the dungeon door
	if not current_dungeon.has(doorPosition):
		return
	current_dungeon[doorPosition]["world_object"]["locked"] = false
	
	## unlock the visual door
	if not spawned_world_objects.has(doorPosition):
		return
	
	var door: Door = spawned_world_objects[doorPosition]
	if is_instance_valid(door):
		door.set_door_unlocked()


## handles opening a door
func open_door(doorPosition: Vector2i) -> void:
	## remove dungeon item
	if not current_dungeon.has(doorPosition):
		return
	current_dungeon[doorPosition].erase("world_object")
	
	## remove visual item
	if not spawned_world_objects.has(doorPosition):
		return
	
	var door: Door = spawned_world_objects[doorPosition]
	if is_instance_valid(door):
		door.queue_free()
	
	spawned_world_objects.erase(doorPosition)


## spawns a new Enemy into the passed room
func spawn_enemy(roomPosition: Vector2i, enemyData: Dictionary) -> void:
	var enemyType: Enemy.EnemyType = enemyData.get("type")
	var enemy: Enemy = entity_factory.create_enemy(enemyType)
	
	if enemy == null:
		return
	
	enemy_root.add_child(enemy)
	enemy.global_position = get_local_position(roomPosition)
	
	spawned_enemies[roomPosition] = enemy
	pass


## returns the enemy node at passed position
func get_enemy_at(gridPosition: Vector2i) -> Enemy:
	if not spawned_enemies.has(gridPosition):
		return null
	
	return spawned_enemies[gridPosition]


## returns the player spawn position and facing direction
func get_player_spawn_data() -> Dictionary:
	for roomPosition: Vector2i in current_dungeon:
		var roomData: Dictionary = current_dungeon[roomPosition]
		
		if roomData.has("spawn"):
			var spawnData: Dictionary = roomData["spawn"]
		
			return {
				"position": roomPosition,
				"facing": spawnData.get("facing", Vector2i.RIGHT)
			}
	
	## didn't find a spawn room in the dungeon
	push_warning("Dungeon does not contain a player spawn")
	return {
		"position": Vector2i.ZERO,
		"facing": Vector2i.DOWN
	}


## checks if two rooms are connected
func rooms_are_connected(fromPosition: Vector2i, direction: Vector2i) -> bool:
	var targetPosition: Vector2i = fromPosition + direction
	
	if not current_dungeon.has(fromPosition):
		return false
	
	if not current_dungeon.has(targetPosition):
		return false
	
	return (
		room_has_opening(fromPosition, direction)
		and room_has_opening(targetPosition, -direction)
	)


## checks if a room has an opening at a passed direction
func room_has_opening(roomPosition: Vector2i, direction: Vector2i) -> bool:
	if not current_dungeon.has(roomPosition):
		return false
	
	var roomData: Dictionary = current_dungeon[roomPosition]
	var openings: Array = roomData.get("openings", [])
	
	return openings.has(direction)


## checks wheither a player can enter target position
func can_player_enter(current: Vector2i, target: Vector2i, direction: Vector2i) -> Dictionary:
	if not current_dungeon.has(target):
		return {
			"can_enter": false,
			"reason": "no_room",
		}
	
	if not rooms_are_connected(current, direction):
		return {
			"can_enter": false,
			"reason": "wall",
		}
	
	var roomData: Dictionary = current_dungeon[target]
	
	if roomData.has("enemy"):
		return {
			"can_enter": false,
			"reason": "enemy",
		}
	
	if roomData.has("world_object"):
		var objectData: Dictionary = roomData["world_object"]
		if objectData.get("blocks_movement", true):
			return {
				"can_enter": false,
				"reason": "world object"
			}
	
	return {
		"can_enter": true,
		"reason": ""
	}
