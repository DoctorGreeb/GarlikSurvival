extends Interactable

## Точка продажи / покупки (пока только продажа чеснока).

func get_interact_text() -> String:
	var count = Inventory.get_count("garlic")
	if count > 0:
		return "Продать чеснок (%d шт)" % count
	return "Нечего продавать"

func interact(_player: Node) -> void:
	var count = Inventory.get_count("garlic")
	if count > 0:
		Economy.sell_item("garlic", count)
		print("[Shop] Весь чеснок продан!")
	else:
		print("[Shop] Нет чеснока для продажи")
