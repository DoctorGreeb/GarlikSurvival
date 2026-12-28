extends Node

## Главный менеджер игры. Следит за временем, событиями, сохранениями.

signal day_changed(day: int)
signal time_of_day_changed(hour: float)

var current_day: int = 1
var time_of_day: float = 8.0  # 0–24 часов
var time_speed: float = 1.0  # множитель скорости времени (для тестов можно ускорять)

var is_paused: bool = false

func _ready() -> void:
	print("[GameManager] Garlik Survival запущен. День 1, 08:00")

func _process(delta: float) -> void:
	if is_paused:
		return
	# 1 реальная секунда = 1 игровая минута при time_speed=1
	time_of_day += (delta * time_speed) / 60.0
	if time_of_day >= 24.0:
		time_of_day -= 24.0
		current_day += 1
		day_changed.emit(current_day)
		print("[GameManager] Новый день: ", current_day)

func get_time_string() -> String:
	var h = int(time_of_day)
	var m = int((time_of_day - h) * 60)
	return "%02d:%02d" % [h, m]

func is_night() -> bool:
	return time_of_day < 6.0 or time_of_day > 22.0
