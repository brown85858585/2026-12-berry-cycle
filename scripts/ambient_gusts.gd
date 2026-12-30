class_name AmbientGusts
extends Node
## Фоновый ветер: эмбиент не играет постоянно, а изредка запускает дуновение.
## Плеер берется из сцены (Ambient/Gust), если он там есть; если узла нет —
## скрипт создает AudioStreamPlayer сам, поэтому сцена не обязана его
## содержать (раньше отсюда была ошибка "finished on null instance").

## Дуновения ветра. Добавьте свои файлы в массив, если заведете второй сэмпл.
const GUSTS: Array[AudioStream] = [
	preload("res://assets/audio/ambient_wind_loop.wav")
]

## Минимальная пауза между дуновениями, сек.
@export var interval_min: float = 25.0
## Максимальная пауза между дуновениями, сек.
@export var interval_max: float = 70.0
## Громкость дуновений, 0..1.
@export_range(0.0, 1.0) var gust_volume: float = 0.55:
	set(value):
		gust_volume = value
		if is_node_ready():
			_apply_volume()

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _player: AudioStreamPlayer


func _ready() -> void:
	Services.register(&"ambient", self)
	_player = get_node_or_null(^"Gust") as AudioStreamPlayer
	if _player == null:
		_player = AudioStreamPlayer.new()
		_player.name = &"Gust"
		add_child(_player)
	_apply_volume()
	_player.finished.connect(_on_gust_finished)
	_schedule_next_gust()


## Переносит ползунок инспектора в плеер (0..1 -> дБ).
func _apply_volume() -> void:
	if _player != null:
		_player.volume_db = linear_to_db(gust_volume)


## Планирует следующее дуновение через случайную паузу.
func _schedule_next_gust() -> void:
	var pause: float = _rng.randf_range(interval_min, interval_max)
	var timer: SceneTreeTimer = get_tree().create_timer(pause)
	timer.timeout.connect(_play_gust)


func _play_gust() -> void:
	_player.stream = GUSTS[_rng.randi_range(0, GUSTS.size() - 1)]
	_player.play()


func _on_gust_finished() -> void:
	_schedule_next_gust()
