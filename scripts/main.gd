extends Node2D
## Этап 0: каркас. Собирает сцену воедино и даёт перетаскивать окно мышью.
## Земля и кусты придут на этапе 1.

@onready var _bot: CharacterBody2D = $Bot
@onready var _ui: CanvasLayer = $UI

var _dragging := false

func _ready() -> void:
	_bot.status_changed.connect(_ui._on_bot_status_changed)

func _unhandled_input(event: InputEvent) -> void:
	# Окно без рамки, поэтому тянем его мышью за любую точку.
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
		_dragging = event.pressed
	elif event is InputEventMouseMotion and _dragging:
		get_window().position += event.screen_relative
