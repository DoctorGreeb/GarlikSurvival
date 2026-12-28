extends StaticBody3D
class_name Interactable

## Базовый класс для всех интерактивных объектов.

@export var interact_text: String = "Взаимодействовать"

func get_interact_text() -> String:
	return interact_text

func interact(_player: Node) -> void:
	print("[Interactable] Взаимодействие с ", name)
