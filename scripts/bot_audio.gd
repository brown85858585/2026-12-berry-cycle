class_name BotAudio
extends Node
## Звуки бота: шаги при ходьбе, писк при переходе в отдых, луп воды при поливе.
## Живёт в scenes/bot.tscn как узел Bot/Audio: пауза шагов, разброс высоты
## и набор шагов — на этом узле, звук и громкость каждого эффекта —
## на дочерних плеерах (Steps, PeepIdle, Watering) в инспекторе.
##
## bot.gd не публикует сигнал смены состояния (только status_changed с текстом),
## поэтому BotAudio читает bot.state каждый кадр.
## Плееры необязательны: если узла нет или сэмпл не назначен,
## звук просто не играет и ошибок не возникает.

## Пауза между шагами при ходьбе, сек.
@export var step_interval: float = 0.35
## Разброс высоты шага: каждый шаг звучит чуть иначе.
@export var step_pitch_min: float = 0.9
@export var step_pitch_max: float = 1.1
## Сэмплы шагов: играются по одному случайно, с высотой из диапазона выше.
@export var step_streams: Array[AudioStream] = [
	preload("res://assets/audio/steps/step_1.wav"),
	preload("res://assets/audio/steps/step_2.wav"),
	preload("res://assets/audio/steps/step_3.wav"),
	preload("res://assets/audio/steps/step_4.wav"),
	preload("res://assets/audio/steps/step_5.wav"),
	preload("res://assets/audio/steps/step_6.wav"),
	preload("res://assets/audio/steps/step_7.wav"),
	preload("res://assets/audio/steps/step_8.wav"),
	preload("res://assets/audio/steps/step_9.wav"),
	preload("res://assets/audio/steps/step_10.wav"),
]

var _bot: Node = null
var _state: StringName = &""
var _step_timer: float = 0.0
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

@onready var _steps: AudioStreamPlayer = get_node_or_null(^"Steps") as AudioStreamPlayer
@onready var _peep_idle: AudioStreamPlayer = get_node_or_null(^"PeepIdle") as AudioStreamPlayer
@onready var _watering: AudioStreamPlayer = get_node_or_null(^"Watering") as AudioStreamPlayer


func _ready() -> void:
	_bot = get_parent()


func _process(delta: float) -> void:
	if _bot == null or not is_instance_valid(_bot):
		set_process(false)
		return
	var new_state: StringName = _bot.get(&"state")
	if new_state != _state:
		_state = new_state
		# Переход в отдых озвучивается писком; переход в полив озвучен
		# самим лупом воды, отдельный писк ему не нужен.
		if new_state == &"idle" and _peep_idle != null and _peep_idle.stream != null:
			_peep_idle.play()
	if (new_state == &"walk" or new_state == &"walk_to_flower") and _steps != null:
		_step_timer -= delta
		if _step_timer <= 0.0:
			_play_step()
			_step_timer = step_interval
	else:
		_step_timer = 0.0
	if _watering != null:
		if new_state == &"watering":
			if not _watering.playing:
				_watering.play()
		elif _watering.playing:
			_watering.stop()


func _play_step() -> void:
	if _steps == null or step_streams.is_empty():
		return
	_steps.stream = step_streams[_rng.randi_range(0, step_streams.size() - 1)]
	_steps.pitch_scale = _rng.randf_range(step_pitch_min, step_pitch_max)
	_steps.play()
