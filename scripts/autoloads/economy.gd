extends Node

## Экономика: рубли, рыночные цены, продажа.

signal money_changed(new_amount: int)

var money: int = 100  # стартовые рубли

# Базовые цены (могут меняться от рынка в будущем)
var market_prices := {
	"garlic": 15,
	"garlic_seed": 5,
	"water_bottle": 10,
	"bread": 12,
	"soil": 4,
}

func add_money(amount: int) -> void:
	money += amount
	money_changed.emit(money)
	print("[Economy] +%d ₽  (всего: %d ₽)" % [amount, money])

func spend_money(amount: int) -> bool:
	if money >= amount:
		money -= amount
		money_changed.emit(money)
		print("[Economy] -%d ₽  (осталось: %d ₽)" % [amount, money])
		return true
	return false

func sell_item(item_id: String, amount: int = 1) -> bool:
	if not Inventory.has_item(item_id, amount):
		return false
	var base_price = market_prices.get(item_id, Inventory.get_sell_price(item_id))
	var mult = PlayerStats.get_sell_price_mult()
	var total = int(base_price * amount * mult)
	Inventory.remove_item(item_id, amount)
	add_money(total)
	PlayerStats.add_xp("trading", amount * 2)
	return true

func buy_item(item_id: String, amount: int = 1, price_per: int = -1) -> bool:
	var price = price_per if price_per > 0 else market_prices.get(item_id, 10)
	var total = price * amount
	if spend_money(total):
		Inventory.add_item(item_id, amount)
		return true
	return false
