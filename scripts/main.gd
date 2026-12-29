extends Node2D
## Этап 0: каркас. Держит сцену и даёт перетаскивать окно мышью.
## Бот и интерфейс общаются через Services — main их связи не прокидывает.

var _dragging: bool = false


func _unhandled_input(event: InputEvent) -> void:
	# Окно без рамки, поэтому тянем его мышью за любую точку.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		get_window().position += event.screen_relative
