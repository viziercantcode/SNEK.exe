extends Label

var apples_eaten: int = 0

func add_apple() -> void:
	apples_eaten += 1
	text = str(apples_eaten)
