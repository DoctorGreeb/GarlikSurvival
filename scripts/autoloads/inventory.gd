extends Node

## Простой инвентарь на словаре {item_id: quantity}

signal inventory_changed

var items: Dictionary = {}
var max_slots: int = 20

const ITEM_DATA := {
	"garlic": {"name": "Чеснок", "stack": 99, "sell_price": 15},
	"garlic_seed": {"name": "Семена чеснока", "stack": 50, "sell_price": 5},
	"water_bottle": {"name": "Бутылка воды", "stack": 10, "sell_price": 8},
	"bread": {"name": "Хлеб", "stack": 10, "sell_price": 12},
	"soil": {"name": "Грунт", "stack": 20, "sell_price": 3},
}

func _ready() -> void:
	# Стартовые предметы
	add_item("garlic_seed", 5)
	add_item("water_bottle", 2)
	add_item("bread", 1)

func add_item(item_id: String, amount: int = 1) -> bool:
	if not ITEM_DATA.has(item_id):
		push_warning("Неизвестный предмет: " + item_id)
		return false
	var current = items.get(item_id, 0)
	var max_stack = ITEM_DATA[item_id].stack
	if current + amount > max_stack:
		amount = max_stack - current
	if amount <= 0:
		return false
	items[item_id] = current + amount
	inventory_changed.emit()
	return true

func remove_item(item_id: String, amount: int = 1) -> bool:
	if not has_item(item_id, amount):
		return false
	items[item_id] -= amount
	if items[item_id] <= 0:
		items.erase(item_id)
	inventory_changed.emit()
	return true

func has_item(item_id: String, amount: int = 1) -> bool:
	return items.get(item_id, 0) >= amount

func get_count(item_id: String) -> int:
	return items.get(item_id, 0)

func get_item_name(item_id: String) -> String:
	if ITEM_DATA.has(item_id):
		return ITEM_DATA[item_id].name
	return item_id

func get_sell_price(item_id: String) -> int:
	if ITEM_DATA.has(item_id):
		return ITEM_DATA[item_id].sell_price
	return 0
