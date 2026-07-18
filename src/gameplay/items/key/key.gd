class_name Key extends Item


enum KeyColors {
	RED,
	GREEN,
	BLUE,
}

var color: KeyColors = KeyColors.BLUE


func instantiate(data: Dictionary) -> void:
	color = data.get("color", KeyColors.BLUE)
