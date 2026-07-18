class_name MainGame extends Node


@onready var gameplay_controller: GameplayController = %GameplayController

# this is debug nonsense until UI is setup
@onready var message: RichTextLabel = $HudLayer/HudRoot/Message
@onready var inventory: RichTextLabel = $HudLayer/HudRoot/Inventory


func _ready() -> void:
	gameplay_controller.initialize(Levels.test_dungeon)



# this is debug nonsense until UI is setup
func some_message(text: String) -> void:
	message.text = text

func some_inventory(text: String) -> void:
	inventory.text = text
