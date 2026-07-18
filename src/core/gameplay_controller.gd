class_name GameplayController extends Node



signal player_moved(from_position: Vector2i, to_position: Vector2i)
signal player_rotated(facing_direction: Vector2i)
signal player_blocked(target_position: Vector2i, reason: String)
signal player_entered_room(room_position: Vector2i, room_data: Dictionary)

@onready var player: Player = %Player
@onready var dungeon_mapper: DungeonMapper = %DungeonMapper
@onready var inventory_manager: InventoryManager = %InventoryManager

# remove once ui iis up
@onready var main_game: MainGame = $"/root/MainGame"

var player_grid_position: Vector2i = Vector2i.ZERO
var player_facing_direction: Vector2i = Vector2i.RIGHT

var has_control: bool = true
var is_moving: bool = false


func _unhandled_input(event: InputEvent) -> void:
	if not has_control or is_moving:
		return
	
	if event.is_action_pressed("player_rotate_counter"):
		rotate_player_counter_clockwise()
		return
	
	if event.is_action_pressed("player_rotate_clockwise"):
		rotate_player_clockwise()
		return
	
	if event.is_action_pressed("player_turn_around"):
		rotate_player_180()
		return
	
	var movement_direction: Vector2i = get_movement_direction(event)
	if movement_direction != Vector2i.ZERO:
		try_move_player(movement_direction)



func initialize(dungeonRooms: Dictionary) -> void:
	dungeon_mapper.generate_dungeon(dungeonRooms)
	
	var spawnData: Dictionary = dungeon_mapper.get_player_spawn_data()
	player_grid_position = spawnData["position"]
	player_facing_direction = spawnData["facing"]
	
	update_player_visual_position()
	update_player_facing()


func update_player_visual_position() -> void:
	if not is_instance_valid(player):
		return
	player.position = dungeon_mapper.get_local_position(player_grid_position)


func update_player_facing() -> void:
	if player.has_method("set_facing_direction"):
		player.set_facing_direction(player_facing_direction)
		player_rotated.emit(player_facing_direction)


func rotate_player_counter_clockwise() -> void:
	player_facing_direction = get_left_direction(player_facing_direction)
	update_player_facing()


func rotate_player_clockwise() -> void:
	player_facing_direction = get_right_direction(player_facing_direction)
	update_player_facing()


func rotate_player_180() -> void:
	player_facing_direction = -player_facing_direction
	update_player_facing()


func get_left_direction(direction: Vector2i) -> Vector2i:
	return Vector2i(direction.y, -direction.x)


func get_right_direction(direction: Vector2i) -> Vector2i:
	return Vector2i(-direction.y, direction.x)


func get_movement_direction(event: InputEvent) -> Vector2i:
	if event.is_action_pressed("player_move_forward"):
		return player_facing_direction
	
	if event.is_action_pressed("player_move_back"):
		return -player_facing_direction
	
	if event.is_action_pressed("player_move_left"):
		return get_left_direction(player_facing_direction)
	
	if event.is_action_pressed("player_move_right"):
		return get_right_direction(player_facing_direction)
	
	return Vector2i.ZERO


## checks whether the player can move in input direction
func try_move_player(direction: Vector2i) -> bool:
	if direction == Vector2i.ZERO:
		return false
	
	var targetPosition: Vector2i = player_grid_position + direction
	
	var result: Dictionary = dungeon_mapper.can_player_enter(
		player_grid_position,
		targetPosition, 
		direction
	)
	if not result["can_enter"]:
		player_blocked.emit(targetPosition, result["reason"])
		handle_blocked_room(targetPosition)
		return false
	
	await move_player_to(targetPosition)
	return true


## moves the player to target
func move_player_to(targetPosition: Vector2i) -> void:
	is_moving = true
	
	var previousPosition: Vector2i = player_grid_position
	player_grid_position = targetPosition
	
	var targetLocalPosition: Vector2 = dungeon_mapper.get_local_position(targetPosition)
	
	var tween: Tween = create_tween()
	tween.tween_property(player, "position", targetLocalPosition, 0.12)
	await tween.finished
	
	is_moving = false
	
	player_moved.emit(previousPosition, player_grid_position)
	handle_player_entered_room()


## handles all interactions when a player enters a new room
func handle_player_entered_room() -> void:
	if not dungeon_mapper.current_dungeon.has(player_grid_position):
		return
	
	var roomData: Dictionary = dungeon_mapper.current_dungeon[player_grid_position]
	player_entered_room.emit(player_grid_position, roomData)
	
	if roomData.has("item"):
		collect_room_item(player_grid_position, roomData["item"])
	
	if roomData.has("goal"):
		main_game.some_message("You escaped the dungeon.")
		print("escaped dungeon -> to next level?")


## handles all interactions when the player is blocked from entering
func handle_blocked_room(targetPosition: Vector2i) -> void:
	if not dungeon_mapper.current_dungeon.has(targetPosition):
		return
	
	var roomData: Dictionary = dungeon_mapper.current_dungeon[targetPosition]
	
	if roomData.has("enemy"):
		handle_blocking_enemy(targetPosition, roomData["enemy"])
	
	if roomData.has("world_object"):
		handle_blocking_world_object(targetPosition, roomData["world_object"])


## handles collecting a room item
func collect_room_item(roomPosition: Vector2i, itemData: Dictionary) -> void:
	var itemType: Item.ItemType = itemData.get("type")
	match itemType:
		Item.ItemType.KEY:
			print("Collected key")
			main_game.some_message("Collected key")
		_:
			push_warning("Unknown item type: %s" % itemType)
	inventory_manager.add_item(itemType)
	dungeon_mapper.remove_item_at(roomPosition)


## handles trying to enter a room containing an enemy
func handle_blocking_enemy(enemyPosition: Vector2i, enemyData: Dictionary) -> void:
	var enemy: Enemy = dungeon_mapper.get_enemy_at(enemyPosition)
	print(enemy)
	#combat_controller.start_combat(enemy, enemyData)
	pass


## handles trying to enter a room containing a world object
func handle_blocking_world_object(objectPosition: Vector2i, objectData: Dictionary) -> void:
	var objectType: WorldObject.WorldObjectType = objectData.get("type")
	match objectType:
		WorldObject.WorldObjectType.DOOR:
			try_open_door(objectPosition, objectData)
		WorldObject.WorldObjectType.STATUE:
			print("A statue blocks the way.")
			main_game.some_message("A statue blocks the way.")
		_:
			print("The way is blocked.")
			main_game.some_message("The way is blocked.")


## handles moving into a closed door
func try_open_door(doorPosition: Vector2i, doorData: Dictionary) -> void:
	if doorData.get("locked", false):
		if inventory_manager.remove_item(Item.ItemType.KEY):
			dungeon_mapper.unlock_door(doorPosition)
			print("You unlocked the door with a key.")
			main_game.some_message("You unlocked the door with a key.")
		else:
			print("The door is locked.")
			main_game.some_message("The door is locked.")
		return
	
	dungeon_mapper.open_door(doorPosition)
	print("You opened the door.")
	main_game.some_message("You opened the door.")
