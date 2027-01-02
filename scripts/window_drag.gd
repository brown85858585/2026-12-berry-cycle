extends Node

@export var drag_button: MouseButton = MOUSE_BUTTON_LEFT
@export var hold_to_drag := true

var _dragging := false
var _grab_offset := Vector2i.ZERO


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton):
		return
	var mb := event as InputEventMouseButton
	if mb.button_index != drag_button:
		return
	if hold_to_drag:
		if mb.pressed:
			_dragging = true
			_grab_offset = get_window().position - DisplayServer.mouse_get_position()
		else:
			_dragging = false
	else:
		if mb.pressed:
			_dragging = not _dragging
			if _dragging:
				_grab_offset = get_window().position - DisplayServer.mouse_get_position()


func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == drag_button and not mb.pressed:
			_dragging = false


func _process(_delta: float) -> void:
	if _dragging:
		get_window().position = DisplayServer.mouse_get_position() + _grab_offset
