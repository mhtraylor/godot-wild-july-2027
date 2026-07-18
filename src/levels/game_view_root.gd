class_name GameViewRoot extends Node2D


const WALL_PIECE: Dictionary[String, PackedScene] = {
	"current_end": preload("uid://dsibx7y4kd3xd"),
	"current_open": preload("uid://v2gmj0xwddqs"),
	"current_wall": preload("uid://bxyjrg8ccjl6h"),
	"middle_end": preload("uid://xkntvo6js7cb"),
	"middle_open": preload("uid://d64s4sn8lew8"),
	"middle_wall": preload("uid://bkjydu4157wxs"),
	"far_end": preload("uid://bh4n5toxng45k"),
	"far_open": preload("uid://eh358w1c5llp"),
	"far_wall": preload("uid://bn0e0hixixcp6"),
}

var near_brightness: Color = Color(1.0, 1.0, 1.0)
var middle_brightness: Color = Color(0.5, 0.5, 0.5)
var far_brightness: Color = Color(0.25, 0.25, 0.25)

@onready var dungeon_mapper: DungeonMapper = %DungeonMapper
@onready var gameplay_controller: GameplayController = %GameplayController

@onready var renders: Node2D = %Renders
@onready var current_room_root: Node2D = %CurrentRoomRoot
@onready var middle_room_root: Node2D = %MiddleRoomRoot
@onready var far_room_root: Node2D = %FarRoomRoot


func _ready() -> void:
	gameplay_controller.player_entered_room.connect(_on_player_entered_room)
	gameplay_controller.player_rotated.connect(_on_player_rotated)


func _on_player_entered_room(_roomPosition: Vector2i, _roomData: Dictionary) -> void:
	_render()
	
func _on_player_rotated(_direction: Vector2i) -> void:
	_render()


## triggers a new render
func _render() -> void:
	var viewData: Array[Dictionary] = build_first_person_view()
	clear_current_room()
	render_view(viewData)


## renders the game view based on room positions
func render_view(viewData: Array[Dictionary]) -> void:
	for room: Dictionary in viewData:
		match room.depth:
			0:
				draw_current_room(room)
			1:
				draw_middle_room(room)
			2:
				draw_far_room(room)
			_:
				continue


## handles drawing the current room
func draw_current_room(room: Dictionary) -> void:
	var markers: Array[Node] = current_room_root.get_children()
	var wallSprite: Node2D
	
	for marker: Node2D in markers:
		match marker.name:
			"Left":
				if room.left_open:
					wallSprite = _instantiate_wall("current_open")
				else:
					wallSprite = _instantiate_wall("current_wall")
				renders.add_child(wallSprite)
				wallSprite.position = marker.position
				wallSprite.sprite.self_modulate = near_brightness
			"Right":
				if room.right_open:
					wallSprite = _instantiate_wall("current_open")
				else:
					wallSprite = _instantiate_wall("current_wall")
				renders.add_child(wallSprite)
				wallSprite.position = marker.position
				wallSprite.sprite.self_modulate = near_brightness
				wallSprite.sprite.flip_h = true
			"Front":
				if room.forward_open:
					continue
				else:
					wallSprite = _instantiate_wall("current_end")
					renders.add_child(wallSprite)
					wallSprite.position = marker.position
					wallSprite.sprite.self_modulate = near_brightness
			_:
				continue


## handles drawing the middle room
func draw_middle_room(room: Dictionary) -> void:
	var markers: Array[Node] = middle_room_root.get_children()
	var wallSprite: Node2D
	
	for marker: Node2D in markers:
		match marker.name:
			"Left":
				if room.left_open:
					wallSprite = _instantiate_wall("middle_open")
				else:
					wallSprite = _instantiate_wall("middle_wall")
				renders.add_child(wallSprite)
				wallSprite.position = marker.position
				wallSprite.sprite.self_modulate = middle_brightness
			"Right":
				if room.right_open:
					wallSprite = _instantiate_wall("middle_open")
				else:
					wallSprite = _instantiate_wall("middle_wall")
				renders.add_child(wallSprite)
				wallSprite.position = marker.position
				wallSprite.sprite.self_modulate = middle_brightness
				wallSprite.sprite.flip_h = true
			"Front":
				if room.forward_open:
					continue
				else:
					wallSprite = _instantiate_wall("middle_end")
					renders.add_child(wallSprite)
					wallSprite.position = marker.position
					wallSprite.sprite.self_modulate = middle_brightness
			_:
				continue


## handles drawing the far room
func draw_far_room(room: Dictionary) -> void:
	var markers: Array[Node] = far_room_root.get_children()
	var wallSprite: Node2D
	
	for marker: Node2D in markers:
		match marker.name:
			"Left":
				if room.left_open:
					wallSprite = _instantiate_wall("far_open")
				else:
					wallSprite = _instantiate_wall("far_wall")
				renders.add_child(wallSprite)
				wallSprite.position = marker.position
				wallSprite.sprite.self_modulate = far_brightness
			"Right":
				if room.right_open:
					wallSprite = _instantiate_wall("far_open")
				else:
					wallSprite = _instantiate_wall("far_wall")
				renders.add_child(wallSprite)
				wallSprite.position = marker.position
				wallSprite.sprite.self_modulate = far_brightness
				wallSprite.sprite.flip_h = true
			"Front":
				if room.forward_open:
					continue
				else:
					wallSprite = _instantiate_wall("far_end")
					renders.add_child(wallSprite)
					wallSprite.position = marker.position
					wallSprite.sprite.self_modulate = far_brightness
			_:
				continue


## clears the renders
func clear_current_room() -> void:
	for child: Node2D in renders.get_children():
		child.queue_free()


## generates an object for first person rendering
func build_first_person_view() -> Array[Dictionary]:
	var viewData: Array[Dictionary] = []
	var visibleRooms: Array[Vector2i] = get_visible_rooms()
	
	for depth: int in visibleRooms.size():
		var roomViewData: Dictionary = get_visible_room_data(visibleRooms[depth])
		roomViewData["depth"] = depth
		roomViewData["room_data"] = dungeon_mapper.current_dungeon[visibleRooms[depth]]
		
		viewData.append(roomViewData)
		
		if not roomViewData["forward_open"]:
			break
	
	return viewData


## returns a list of visible rooms based on player facing direction
func get_visible_rooms() -> Array[Vector2i]:
	var visibleRooms: Array[Vector2i] = []
	var playerGridPosition: Vector2i = gameplay_controller.player_grid_position
	var playerFacingDirection: Vector2i = gameplay_controller.player_facing_direction
	var checkPosition: Vector2i = playerGridPosition
	
	for distance: int in range(3):
		if not dungeon_mapper.current_dungeon.has(checkPosition):
			break
		
		visibleRooms.append(checkPosition)
		
		if distance == 2:
			break
		
		if not dungeon_mapper.rooms_are_connected(
			checkPosition,
			playerFacingDirection
		):
			break
		
		checkPosition += playerFacingDirection
	return visibleRooms


## returns the wall data for a passed visible room
func get_visible_room_data(roomPosition: Vector2i) -> Dictionary:
	var playerFacingDirection: Vector2i = gameplay_controller.player_facing_direction
	var leftDirection: Vector2i = gameplay_controller.get_left_direction(
		playerFacingDirection
	)
	
	var rightDirection: Vector2i = gameplay_controller.get_right_direction(
		playerFacingDirection
	)
	
	return {
		"position": roomPosition,
		"forward_open": dungeon_mapper.rooms_are_connected(
			roomPosition,
			playerFacingDirection
		),
		"left_open": dungeon_mapper.rooms_are_connected(
			roomPosition,
			leftDirection
		),
		"right_open": dungeon_mapper.rooms_are_connected(
			roomPosition,
			rightDirection
		)
	}


## instantiates a new entity from the registry
func _instantiate_wall(key: String) -> Node2D:
	if not WALL_PIECE.has(key):
		push_error("No scene registered for wall key: %s" % key)
		return null
	
	var scene: PackedScene = WALL_PIECE[key]
	var instance: Node = scene.instantiate()
	
	if not is_instance_valid(instance):
		push_error("Instantiated scene is not valid.")
		instance.queue_free()
		return null
	
	return instance
