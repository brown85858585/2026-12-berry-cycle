class_name EditorBackground
extends Node2D
## Фон только для тестов из редактора (F5). В экспортном билде узел
## отключает сам себя, и окно остаётся прозрачным, как настроено в проекте.
##
## Подключение: узел Node2D «EditorBackground» в main.tscn,
## в списке узлов ниже всего остального, чтобы фон был сзади.
## Цвета и подсказка настраиваются в инспекторе.

## Верхний цвет градиента.
@export var top_color: Color = Color(0.16, 0.27, 0.16)
## Нижний цвет градиента.
@export var bottom_color: Color = Color(0.30, 0.17, 0.13)
## Подсказка в углу: показывает, что фон виден только в F5.
@export var show_label: bool = true
## Текст подсказки.
@export var label_text: String = "F5 DEV BG"

var _backdrop: TextureRect
var _veil: ColorRect


func _ready() -> void:
	# В билде (экспортированной игре) фича "editor" не объявляется —
	# узел тут же выключается и ничего не рисует.
	if not OS.has_feature("editor"):
		visible = false
		process_mode = Node.PROCESS_MODE_DISABLED
		return
	_build_background()
	# При смене размера окна подгоняем фон заново.
	get_viewport().size_changed.connect(_fit_background)


func _build_background() -> void:
	# Подложка на весь вьюпорт с вертикальным градиентом.
	var gradient := Gradient.new()
	gradient.set_color(0, top_color)
	gradient.set_color(1, bottom_color)
	var texture := GradientTexture2D.new()
	texture.gradient = gradient
	texture.fill_from = Vector2(0.0, 0.0)
	texture.fill_to = Vector2(0.0, 1.0)

	_backdrop = TextureRect.new()
	_backdrop.name = "Gradient"
	_backdrop.z_index = -100
	_backdrop.texture = texture
	_backdrop.stretch_mode = TextureRect.STRETCH_SCALE
	add_child(_backdrop)

	# Едва заметный слой сверху — помогает убедиться, что фон именно здесь,
	# а не где-то под прозрачным окном.
	_veil = ColorRect.new()
	_veil.name = "Veil"
	_veil.z_index = -99
	_veil.color = Color(0.0, 0.0, 0.0, 0.04)
	add_child(_veil)

	if show_label:
		var label := Label.new()
		label.name = "DevLabel"
		label.z_index = -98
		label.text = label_text
		label.position = Vector2(8.0, 4.0)
		label.modulate = Color(1.0, 1.0, 1.0, 0.35)
		label.add_theme_font_size_override(&"font_size", 12)
		add_child(label)

	_fit_background()


## Задаёт размеры подложке и вуали вручную: у Control-узлов под Node2D
## анкоры не работают, поэтому привязываемся к размеру вьюпорта напрямую.
func _fit_background() -> void:
	var rect := get_viewport_rect()
	if _backdrop != null:
		_backdrop.position = rect.position
		_backdrop.size = rect.size
	if _veil != null:
		_veil.position = rect.position
		_veil.size = rect.size
