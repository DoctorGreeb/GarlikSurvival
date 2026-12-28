extends CanvasLayer

## HUD: статы, деньги, время, инвентарь.

@onready var health_bar: ProgressBar = $Stats/HealthBar
@onready var hunger_bar: ProgressBar = $Stats/HungerBar
@onready var thirst_bar: ProgressBar = $Stats/ThirstBar
@onready var stamina_bar: ProgressBar = $Stats/StaminaBar
@onready var money_label: Label = $TopBar/MoneyLabel
@onready var time_label: Label = $TopBar/TimeLabel
@onready var day_label: Label = $TopBar/DayLabel
@onready var inventory_panel: Panel = $InventoryPanel
@onready var inv_list: ItemList = $InventoryPanel/ItemList

var inv_visible: bool = false

func _ready() -> void:
	PlayerStats.stats_changed.connect(_update_stats)
	Economy.money_changed.connect(_update_money)
	Inventory.inventory_changed.connect(_update_inventory)
	_update_stats()
	_update_money(Economy.money)
	_update_inventory()
	inventory_panel.visible = false

func _process(_delta: float) -> void:
	time_label.text = GameManager.get_time_string()
	day_label.text = "День %d" % GameManager.current_day

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("inventory"):
		inv_visible = not inv_visible
		inventory_panel.visible = inv_visible
		if inv_visible:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _update_stats() -> void:
	health_bar.value = PlayerStats.health
	hunger_bar.value = PlayerStats.hunger
	thirst_bar.value = PlayerStats.thirst
	stamina_bar.value = PlayerStats.stamina

func _update_money(amount: int) -> void:
	money_label.text = "%d ₽" % amount

func _update_inventory() -> void:
	inv_list.clear()
	for item_id in Inventory.items:
		var count = Inventory.items[item_id]
		var name = Inventory.get_item_name(item_id)
		inv_list.add_item("%s  x%d" % [name, count])
