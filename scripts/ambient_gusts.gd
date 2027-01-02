class_name AmbientGusts
extends Node

const GUSTS: Array[AudioStream] = [
	preload("res://assets/audio/ambient_wind_loop.wav")
]

@export var interval_min: float = 25.0
@export var interval_max: float = 70.0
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


func _apply_volume() -> void:
	if _player != null:
		_player.volume_db = linear_to_db(gust_volume)


func _schedule_next_gust() -> void:
	var pause: float = _rng.randf_range(interval_min, interval_max)
	var timer: SceneTreeTimer = get_tree().create_timer(pause)
	timer.timeout.connect(_play_gust)


func _play_gust() -> void:
	_player.stream = GUSTS[_rng.randi_range(0, GUSTS.size() - 1)]
	_player.play()


func _on_gust_finished() -> void:
	_schedule_next_gust()
