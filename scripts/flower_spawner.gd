extends Node2D
## Спавнер цветов: при запуске выбирает несколько случайных культур
## и расставляет их внутри world_rect со случайными отступами от краёв.
## Добавьте узел Node2D в main.tscn и повесьте на него этот скрипт.

const FlowerScene := preload("res://scenes/flower.tscn")

const CROPS: Array[String] = [
	"turnip", "rose", "cucumber", "tulip", "tomato",
	"melon", "eggplant", "lemon", "pineapple", "rice",
	"wheat", "grapes", "strawberry", "cassava", "potato",
	"coffee", "orange", "avocado", "corn", "sunflower",
]

## Сколько культур берём на прогон: случайно из диапазона.
@export var min_flowers := 4
@export var max_flowers := 6

## Границы поля — те же, что WORLD_RECT у бота.
@export var world_rect := Rect2(16, 16, 288, 188)
## Отступ от краёв: для каждого цветка случайно в диапазоне.
@export var min_margin := 12.0
@export var max_margin := 30.0
## Минимальная дистанция между цветками, чтобы не слипались.
@export var min_distance := 26.0


func _ready() -> void:
	spawn_flowers()


func spawn_flowers() -> void:
	var count := randi_range(min_flowers, max_flowers)
	var picks := CROPS.duplicate()
	picks.shuffle()
	var placed: Array[Vector2] = []
	for i in count:
		var flower := FlowerScene.instantiate()
		flower.crop_name = picks[i % picks.size()]
		flower.position = _random_point(placed)
		placed.append(flower.position)
		add_child(flower)


func _random_point(placed: Array[Vector2]) -> Vector2:
	for _attempt in 40:
		var margin := Vector2(randf_range(min_margin, max_margin), randf_range(min_margin, max_margin))
		var pos := Vector2(
			randf_range(world_rect.position.x + margin.x, world_rect.end.x - margin.x),
			randf_range(world_rect.position.y + margin.y, world_rect.end.y - margin.y)
		)
		var far_enough := true
		for p in placed:
			if pos.distance_to(p) < min_distance:
				far_enough = false
				break
		if far_enough:
			return pos
	# Места кончились — ставим в центр поля, чтобы не потерять цветок.
	return world_rect.get_center()


func clear_flowers() -> void:
	for child in get_children():
		child.queue_free()
