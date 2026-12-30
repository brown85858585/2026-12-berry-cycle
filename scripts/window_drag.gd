extends Node
## Перетаскивание безрамочного окна мышью (Godot 4).
## Прикрепите этот скрипт к любому узлу в основной сцене,
## например к корню main.tscn, где уже висит main.gd.
## Окно тянется левой кнопкой мыши. Кнопки UI не мешают:
## нажатие ловится в _unhandled_input, поэтому интерфейс
## по-прежнему обрабатывает свои клики первым.

@export var drag_button: MouseButton = MOUSE_BUTTON_LEFT
## Если true — двигать окно только во время удержания кнопки (обычное поведение).
## Если false — окно «приклеивается» к курсору по первому клику.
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
			# Где именно внутри окна схватили курсор.
			# Оба слагаемых Vector2i — складываются без ошибок типов.
			_grab_offset = get_window().position - DisplayServer.mouse_get_position()
		else:
			_dragging = false
	else:
		if mb.pressed:
			_dragging = not _dragging
			if _dragging:
				_grab_offset = get_window().position - DisplayServer.mouse_get_position()


func _input(event: InputEvent) -> void:
	# Отпускание кнопки ловим и здесь, на случай если курсор
	# в момент отпускания оказался за пределами окна.
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == drag_button and not mb.pressed:
			_dragging = false


func _process(_delta: float) -> void:
	# Обновляем позицию каждый кадр, пока тянем: окно не отстаёт
	# от курсора даже при быстрой перетаске и у краёв экрана.
	if _dragging:
		get_window().position = DisplayServer.mouse_get_position() + _grab_offset
