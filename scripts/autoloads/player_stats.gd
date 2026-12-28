extends Node

## Характеристики выживания игрока + навыки.

signal stats_changed
signal died
signal leveled_up(skill_name: String, new_level: int)

# === Выживание ===
var health: float = 100.0
var max_health: float = 100.0
var hunger: float = 80.0
var max_hunger: float = 100.0
var thirst: float = 80.0
var max_thirst: float = 100.0
var stamina: float = 100.0
var max_stamina: float = 100.0

# Скорости убывания (в единицах в секунду)
var hunger_drain: float = 0.8
var thirst_drain: float = 1.2
var stamina_regen: float = 8.0
var stamina_sprint_cost: float = 12.0

# === Навыки ===
var skills := {
	"agronomy": {"level": 1, "xp": 0, "xp_to_next": 50},
	"survival": {"level": 1, "xp": 0, "xp_to_next": 50},
	"engineering": {"level": 1, "xp": 0, "xp_to_next": 50},
	"trading": {"level": 1, "xp": 0, "xp_to_next": 50},
}

func _process(delta: float) -> void:
	if GameManager.is_paused:
		return

	# Убывание голода и жажды
	hunger = max(0.0, hunger - hunger_drain * delta)
	thirst = max(0.0, thirst - thirst_drain * delta)

	# Если голод/жажда на нуле — теряем здоровье
	if hunger <= 0.0:
		health = max(0.0, health - 2.0 * delta)
	if thirst <= 0.0:
		health = max(0.0, health - 4.0 * delta)

	if health <= 0.0:
		died.emit()
		health = 0.0

	stats_changed.emit()

func eat(amount: float) -> void:
	hunger = min(max_hunger, hunger + amount)
	stats_changed.emit()

func drink(amount: float) -> void:
	thirst = min(max_thirst, thirst + amount)
	stats_changed.emit()

func heal(amount: float) -> void:
	health = min(max_health, health + amount)
	stats_changed.emit()

func use_stamina(amount: float) -> bool:
	if stamina >= amount:
		stamina -= amount
		return true
	return false

func regen_stamina(delta: float) -> void:
	stamina = min(max_stamina, stamina + stamina_regen * delta)

func add_xp(skill: String, amount: int) -> void:
	if not skills.has(skill):
		return
	var s = skills[skill]
	s.xp += amount
	while s.xp >= s.xp_to_next:
		s.xp -= s.xp_to_next
		s.level += 1
		s.xp_to_next = int(s.xp_to_next * 1.5)
		leveled_up.emit(skill, s.level)
		print("[PlayerStats] %s повысился до %d уровня!" % [skill, s.level])
	stats_changed.emit()

func get_skill_level(skill: String) -> int:
	if skills.has(skill):
		return skills[skill].level
	return 1

# Модификаторы от навыков
func get_grow_speed_mult() -> float:
	# Агрономия ускоряет рост
	return 1.0 + (get_skill_level("agronomy") - 1) * 0.15

func get_hunger_drain_mult() -> float:
	# Выживание замедляет голод
	return 1.0 - (get_skill_level("survival") - 1) * 0.08

func get_sell_price_mult() -> float:
	# Торговля даёт лучшие цены
	return 1.0 + (get_skill_level("trading") - 1) * 0.10
