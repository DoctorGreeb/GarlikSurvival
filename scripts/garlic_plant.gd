extends Interactable

## Куст чеснока: посадил → растёт → полил → собрал.

enum Stage { EMPTY, PLANTED, GROWING, READY }

@export var grow_time: float = 45.0  # секунд до готовности (базовое)

var stage: Stage = Stage.EMPTY
var grow_progress: float = 0.0
var is_watered: bool = false

@onready var mesh: MeshInstance3D = $Mesh
@onready var label_3d: Label3D = $Label3D

func _ready() -> void:
	_update_visual()

func _process(delta: float) -> void:
	if stage == Stage.PLANTED or stage == Stage.GROWING:
		var mult = PlayerStats.get_grow_speed_mult()
		if is_watered:
			mult *= 1.5
		grow_progress += delta * mult
		if grow_progress >= grow_time:
			stage = Stage.READY
			grow_progress = grow_time
			_update_visual()
			print("[Garlic] Чеснок созрел!")
		elif stage == Stage.PLANTED and grow_progress > grow_time * 0.3:
			stage = Stage.GROWING
			_update_visual()

func get_interact_text() -> String:
	match stage:
		Stage.EMPTY:
			return "Посадить чеснок" if Inventory.has_item("garlic_seed") else "Нужны семена"
		Stage.PLANTED, Stage.GROWING:
			if not is_watered:
				return "Полить" if Inventory.has_item("water_bottle") else "Нужна вода"
			else:
				var pct = int((grow_progress / grow_time) * 100)
				return "Растёт... %d%%" % pct
		Stage.READY:
			return "Собрать чеснок"
	return interact_text

func interact(_player: Node) -> void:
	match stage:
		Stage.EMPTY:
			_plant()
		Stage.PLANTED, Stage.GROWING:
			if not is_watered:
				_water()
		Stage.READY:
			_harvest()

func _plant() -> void:
	if Inventory.remove_item("garlic_seed", 1):
		stage = Stage.PLANTED
		grow_progress = 0.0
		is_watered = false
		_update_visual()
		PlayerStats.add_xp("agronomy", 5)
		print("[Garlic] Посажено!")

func _water() -> void:
	if Inventory.remove_item("water_bottle", 1):
		is_watered = true
		_update_visual()
		PlayerStats.add_xp("agronomy", 3)
		print("[Garlic] Полито!")

func _harvest() -> void:
	var amount = 2 + PlayerStats.get_skill_level("agronomy")  # больше с навыком
	Inventory.add_item("garlic", amount)
	PlayerStats.add_xp("agronomy", 15)
	stage = Stage.EMPTY
	grow_progress = 0.0
	is_watered = false
	_update_visual()
	print("[Garlic] Собрано %d чеснока!" % amount)

func _update_visual() -> void:
	if not mesh:
		return
	match stage:
		Stage.EMPTY:
			mesh.scale = Vector3(0.3, 0.05, 0.3)
			mesh.position.y = 0.025
			if label_3d: label_3d.text = "Грядка"
		Stage.PLANTED:
			mesh.scale = Vector3(0.15, 0.1, 0.15)
			mesh.position.y = 0.05
			if label_3d: label_3d.text = "🌱"
		Stage.GROWING:
			mesh.scale = Vector3(0.25, 0.35, 0.25)
			mesh.position.y = 0.18
			if label_3d: label_3d.text = "🌿"
		Stage.READY:
			mesh.scale = Vector3(0.35, 0.5, 0.35)
			mesh.position.y = 0.25
			if label_3d: label_3d.text = "🧄 ГОТОВ"
