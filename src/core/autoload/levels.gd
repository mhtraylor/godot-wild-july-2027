extends Node

var test_dungeon: Dictionary = {
	Vector2i(0, 0): {
		"openings": [
			Vector2i.RIGHT,
		],
		"spawn": {
			"facing": Vector2i.RIGHT
		},
	},
	Vector2i(1, 0): {
		"openings": [
			Vector2i.RIGHT,
			Vector2i.LEFT,
		],
	},
	Vector2i(2, 0): {
		"openings": [
			Vector2i.RIGHT,
			Vector2i.DOWN,
			Vector2i.LEFT,
		],
	},
	Vector2i(3, 0): {
		"openings": [
			Vector2i.RIGHT,
			Vector2i.LEFT,
		],
		"world_object": {
			"type": WorldObject.WorldObjectType.STATUE,
		},
	},
	Vector2i(4, 0): {
		"openings": [
			Vector2i.LEFT,
		],
	},
	Vector2i(2, 1): {
		"openings": [
			Vector2i.UP,
			Vector2i.DOWN,
		],
		#"enemy": {
			#"type": Enemy.EnemyType.SLIME,
		#},
	},
	Vector2i(2, 2): {
		"openings": [
			Vector2i.UP,
			Vector2i.RIGHT,
			Vector2i.DOWN,
			Vector2i.LEFT,
		],
		"world_object": {
			"type": WorldObject.WorldObjectType.DOOR,
			"direction": Vector2i.UP,
			"locked": false
		}
	},
	Vector2i(2, 3): {
		"openings": [
			Vector2i.UP,
		]
	},
	Vector2i(3, 2): {
		"openings": [
			Vector2i.RIGHT,
			Vector2i.LEFT,
		],
		"world_object": {
			"type": WorldObject.WorldObjectType.DOOR,
			"direction": Vector2i.LEFT,
			"locked": true,
			#"color": Key.KeyColors.BLUE
		}
	},
	Vector2i(4, 2): {
		"openings": [
			Vector2i.LEFT,
		],
		"goal": {},
	},
	Vector2i(1, 2): {
		"openings": [
			Vector2i.RIGHT,
			Vector2i.LEFT,
		],
	},
	Vector2i(0, 2): {
		"openings": [
			Vector2i.RIGHT,
			Vector2i.DOWN,
		],
	},
	Vector2i(0, 3): {
		"openings": [
			Vector2i.UP,
			Vector2i.RIGHT,
		],
	},
	Vector2i(1, 3): {
		"openings": [
			Vector2i.LEFT,
		],
		"item": {
			"type": Item.ItemType.KEY,
			#"color": Key.KeyColors.BLUE,
			"display_name": "Generic Key"
		},
	},
}
