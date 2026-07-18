class_name InventoryManager extends Node


signal inventory_changed
signal item_added(item_type: Item.ItemType, amount: int)
signal item_removed(item_type: Item.ItemType, amount: int)

var inventory: Dictionary[Item.ItemType, int] = {}

@onready var main_game: MainGame = $"/root/MainGame"

## adds an item to the inventory and sends signals
func add_item(itemType: Item.ItemType, amount: int = 1) -> void:
	if inventory.has(itemType):
		inventory[itemType] += amount
	else:
		inventory[itemType] = amount
	
	item_added.emit()
	inventory_changed.emit()
	print_inventory()


## removes an item to the inventory and sends signals
func remove_item(itemType: Item.ItemType, amount: int = 1) -> bool:
	if not has_item(itemType, amount):
		return false
	
	inventory[itemType] -= amount
	
	if inventory[itemType] <= 0:
		inventory.erase(itemType)
	
	item_removed.emit()
	inventory_changed.emit()
	print_inventory()
	return true


## checks if an item exists in the inventory
func has_item(itemType: Item.ItemType, amount: int = 1) -> bool:
	return inventory.get(itemType, 0) >= amount


## returns the number of a specific item in the inventory
func get_item_count(itemType: Item.ItemType) -> int:
	return inventory.get(itemType, 0)


## debug
func print_inventory() -> void:
	var text: String = "Inventory"
	for itemType: Item.ItemType in inventory:
		var itemName: Variant = Item.ItemType.find_key(itemType)
		var amount: int = inventory[itemType]
		
		text += "\n%s: %d" % [itemName, amount]
	main_game.some_inventory(text)
