class_name WindowPassthrough
extends Node
## Опциональный «клик-сквозь» для прозрачного окна: пустые области пропускают
## клики в окна под игрой, область вокруг бота и цветов ловит мышь.
## Работает только вместе с настройками прозрачности из project.godot
## (per_pixel_transparency/allowed). По умолчанию выключен: если включить,
## окно получится таскать только за робота и цветы — пустые места
## «сдадут» клик программе под окном.

## Включить клик-сквозь мимо бота и цветов.
@export var enabled: bool = false
## Запас вокруг бота и цветов, чтобы клики по краю спрайта не проваливались.
@export var margin: float = 10.0
## Как часто обновлять полигон, сек (бот ходит, полигон должен следовать).
@export_range(0.1, 2.0) var update_interval: float = 0.4

var _cooldown: float = 0.0


func _ready() -> void:
	Services.register(&"window_passthrough", self)
	# Пока выключено — гарантируем «целое» окно: пустой массив снимает
	# любой ранее заданный полигон.
	if not enabled:
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array())


func _process(delta: float) -> void:
	if not enabled:
		return
	_cooldown -= delta
	if _cooldown > 0.0:
		return
	_cooldown = update_interval
	_update_polygon()


## Собирает одну общую рамку вокруг бота и всех цветов — polygon один,
## поэтому несколько объектов накрываем их общим габаритом.
func _update_polygon() -> void:
	var window := get_window()
	var full := Rect2(Vector2.ZERO, Vector2(window.size))
	var boxes: Array[Rect2] = []
	var bot: Node2D = Services.get_service(&"bot")
	if bot != null and is_instance_valid(bot):
		# Радиус коллизии бота 7, спрайт 32x32 — берём с запасом.
		boxes.append(Rect2(bot.position - Vector2(18.0, 22.0), Vector2(36.0, 44.0)))
	for node in get_tree().get_nodes_in_group(&"flowers"):
		var flower := node as Node2D
		if flower == null or not is_instance_valid(flower):
			continue
		# Кадр цветка 16x16, верхушка выше точки на 12 px.
		boxes.append(Rect2(flower.position - Vector2(10.0, 14.0), Vector2(20.0, 26.0)))
	if boxes.is_empty():
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array())
		return
	var area := boxes[0]
	for box in boxes.slice(1):
		area = area.merge(box)
	area = area.grow(margin).intersection(full)
	if area.size.x < 1.0 or area.size.y < 1.0:
		DisplayServer.window_set_mouse_passthrough(PackedVector2Array())
		return
	var p := area.position
	var e := area.end
	# Полигон задаётся в пикселях окна. При текущих настройках проекта
	# (окно 320x220 == вьюпорт, масштаб 1:1) координаты сцены совпадают
	# с оконными; если когда-нибудь увеличите окно с масштабом, умножайте
	# точки на content_scale_factor.
	DisplayServer.window_set_mouse_passthrough(PackedVector2Array([
		p, Vector2(e.x, p.y), e, Vector2(p.x, e.y)
	]))
