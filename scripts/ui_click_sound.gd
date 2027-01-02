class_name UIClickSound
extends Node

## Щелчок для всех кнопок интерфейса.
## Плеер живет на корне дерева (root), а не на этой ноде —
## поэтому клик доигрывает даже когда сцена перезагружается
## или закрывается (Exit, Reload), и не падает с ошибкой
## "Playback can only happen when a node is inside the scene tree".

const CLICK_SOUNDS: Array[AudioStream] = [
	preload("res://assets/audio/ui_click.wav"),
]

@export_range(0.0, 2.0) var click_volume: float = 0.8:
	set(value):
		click_volume = value
		if _player != null:
			_player.volume_db = linear_to_db(click_volume)

@export_range(0.0, 0.5) var pitch_variation: float = 0.05

var _player: AudioStreamPlayer
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func _ready() -> void:
	# Плеер вешаем на корень дерева, а не на себя:
	# он переживет перезагрузку сцены и выход из игры.
	_player = AudioStreamPlayer.new()
	_player.stream = CLICK_SOUNDS[0]
	_player.volume_db = linear_to_db(click_volume)
	get_tree().root.add_child.call_deferred(_player)

	for node in get_tree().root.find_children("*", "BaseButton", true, false):
		var button := node as BaseButton
		if button != null:
			# button_down срабатывает в момент нажатия мыши, раньше
			# обработчика самой кнопки — щелчок гарантированно звучит
			# до перезагрузки сцены или выхода.
			button.button_down.connect(_play)

	# Регистрация в сервис-локаторе нужна, только если автозагрузка
	# Services вообще есть в проекте.
	if get_tree().root.has_node("Services"):
		get_tree().root.get_node("Services").register(&"ui_click_sound", self)


func _play() -> void:
	if _player == null or not _player.is_inside_tree():
		return
	_player.pitch_scale = 1.0 + _rng.randf_range(-pitch_variation, pitch_variation)
	_player.play()
