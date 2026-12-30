extends Node2D
## Спавнер цветов: при запуске выбирает несколько случайных культур
## и расставляет их внутри world_rect со случайными отступами от краёв.
## Добавьте узел Node2D в main.tscn и повесьте на него этот скрипт.

const FlowerScene: PackedScene = preload("res://scenes/flower.tscn")

## Сколько культур берём на прогон: случайно из диапазона.
@export var min_flowers: int = 4
@export var max_flowers: int = 6

## Границы поля. По умолчанию берутся из GameConfig, но можно переопределить
## в инспекторе, если захотите, например, второе поле меньшего размера.
@export var world_rect: Rect2 = GameConfig.WORLD_RECT
## Отступ от краёв: для каждого цветка случайно в диапазоне.
@export var min_margin: float = 12.0
@export var max_margin: float = 30.0
## Минимальная дистанция между цветками, чтобы не слипались.
@export var min_distance: float = 26.0


func _ready() -> void:
	spawn_flowers()


func spawn_flowers() -> void:
	var count: int = randi_range(min_flowers, max_flowers)
	var picks: Array[StringName] = Crops.CROPS.duplicate()
	picks.shuffle()
	var placed: Array[Vector2] = []
	for i: int in count:
		var flower: Flower = FlowerScene.instantiate()
		flower.crop_name = picks[i % picks.size()]
		flower.position = _random_point(placed)
		placed.append(flower.position)
		add_child(flower)


func _random_point(placed: Array[Vector2]) -> Vector2:
	var margin: float = randf_range(min_margin, max_margin)
	var rect := world_rect.grow(-margin)
	for _attempt: int in 20:
		var point := Vector2(
			randf_range(rect.position.x, rect.end.x),
			randf_range(rect.position.y, rect.end.y)
		)
		var free_spot := true
		for p: Vector2 in placed:
			if point.distance_to(p) < min_distance:
				free_spot = false
				break
		if free_spot:
			return point
	# Не нашлось свободного места за 20 попыток — ставим в центр поля.
	return rect.get_center()
