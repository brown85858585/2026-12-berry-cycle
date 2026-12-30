class_name WaterWaves
extends Node2D
## Эффект полива: расходящиеся волны-дуги в конусе перед ботом.
## Рисуется кодом в _draw(), спрайты и анимации не нужны.
## Узел сам управляет своей жизнью: start() запускает поток волн,
## stop() гасит его, aim() поворачивает конус на цель.
## Живёт не в сцене, а создаётся ботом, поэтому в инспекторе не виден.
## Все параметры дублируются @export-ами бота (группа "Поток воды");
## значения ниже — умолчания и запас на случай, если волны появятся
## где-то ещё, помимо бота.

## Цвет воды.
@export var wave_color: Color = Color(0.45, 0.75, 1.0, 0.9)
## Радиус последней дуги, пиксели (дальность полива).
@export var max_radius: float = 22.0
## Радиус первой дуги, пиксели.
@export var min_radius: float = 4.0
## Половинный угол конуса, градусы.
@export var cone_half_angle_deg: float = 32.0
## Сколько волн одновременно летит по конусу.
@export var wave_count: int = 3
## Скорость разлёта волны, пиксели в сек.
@export var wave_speed: float = 45.0
## Пауза между волнами, сек.
@export var spawn_interval: float = 0.22
## Толщина линии дуги.
@export var line_width: float = 1.5

var active: bool = false

var _progresses: Array[float] = []
var _spawn_timer: float = 0.0


func start() -> void:
	active = true
	_progresses.clear()
	_spawn_timer = 0.0
	_spawn_wave()


func stop() -> void:
	active = false
	_progresses.clear()
	queue_redraw()


func aim(angle_rad: float) -> void:
	rotation = angle_rad


func _process(delta: float) -> void:
	if not active:
		return
	_spawn_timer -= delta
	if _spawn_timer <= 0.0 and _progresses.size() < wave_count:
		_spawn_timer = spawn_interval
		_spawn_wave()
	var travel_time: float = (max_radius - min_radius) / maxf(wave_speed, 0.1)
	for i in range(_progresses.size() - 1, -1, -1):
		_progresses[i] += delta / travel_time
		if _progresses[i] >= 1.0:
			_progresses.remove_at(i)
	queue_redraw()


func _spawn_wave() -> void:
	_progresses.append(0.0)
	queue_redraw()


func _draw() -> void:
	if not active:
		return
	var half_angle := deg_to_rad(cone_half_angle_deg)
	for progress in _progresses:
		var radius := lerpf(min_radius, max_radius, progress)
		var alpha: float = (1.0 - progress) * wave_color.a
		var outer := Color(wave_color.r, wave_color.g, wave_color.b, alpha)
		var inner := Color(wave_color.r, wave_color.g, wave_color.b, alpha * 0.5)
		# Основная дуга конуса и вторая, уже и по радиусу, и по углу —
		# вместе они дают эффект «живой» волны, а не одного кольца.
		draw_arc(Vector2.ZERO, radius, -half_angle, half_angle, 20, outer, line_width, true)
		draw_arc(
			Vector2.ZERO, radius * 0.75,
			-half_angle * 0.8, half_angle * 0.8,
			16, inner, line_width, true
		)
