extends CharacterBody2D
## Этап 1: бот поливает цветы.
## Прогулка (walk/idle) -> путь к цветку (walk_to_flower) -> полив (watering).
## Если все цветы политы, бот бродит по полю, как раньше.

signal status_changed(text: String)

## Скорость движения.
@export var speed: float = 60.0
## Истинно, если на спрайте бот смотрит вправо. Если на экране бот бежит
## спиной вперёд, поменяйте этот флажок в инспекторе на false.
@export var sprite_faces_right: bool = true
## Дистанция, с которой бот начинает полив, пиксели.
@export var water_reach: float = 16.0
## Длительность полива одного цветка, сек.
@export var water_duration_min: float = 0.5
@export var water_duration_max: float = 1.0
## Как часто бот осматривает поле в поисках сухого цветка, сек.
@export var scan_interval: float = 0.4

@export_group("Поток воды")
## Настройки конуса волн полива. Узел волн создаётся кодом, поэтому
## крутилки живут здесь, на боте, и в _ready() переносятся в волну.
## Значения по умолчанию продублированы в water_waves.gd.
## Цвет воды.
@export var waves_color: Color = Color(0.45, 0.75, 1.0, 0.9)
## Дальность полива, пиксели (радиус последней дуги). Обычно чуть больше
## water_reach, чтобы струя доходила до цветка.
@export var waves_max_radius: float = 22.0
## Радиус первой дуги, пиксели.
@export var waves_min_radius: float = 4.0
## Половинный угол конуса, градусы.
@export var waves_cone_half_angle_deg: float = 32.0
## Сколько волн одновременно летит по конусу.
@export var waves_count: int = 3
## Скорость разлёта волны, пиксели в сек.
@export var waves_speed: float = 45.0
## Пауза между волнами, сек.
@export var waves_spawn_interval: float = 0.22
## Толщина линии дуги.
@export var waves_line_width: float = 1.5

const STATE_IDLE := &"idle"
const STATE_WALK := &"walk"
const STATE_TO_FLOWER := &"walk_to_flower"
const STATE_WATERING := &"watering"

## Текст статуса для каждого состояния — в одном месте, без match.
const STATUS_TEXT := {
	STATE_IDLE: "отдыхает",
	STATE_WALK: "идёт",
	STATE_TO_FLOWER: "идёт поливать",
	STATE_WATERING: "поливает",
}

var state: StringName = STATE_IDLE
var _target: Vector2 = Vector2.ZERO
var _flower: Flower = null
var _scan_timer: float = 0.0
var _wait_timer: Timer
var _water_timer: Timer
var _waves: WaterWaves

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	# Бот регистрируется в сервис-локаторе; UI подписывается на него сам.
	Services.register(&"bot", self)

	_wait_timer = Timer.new()
	_wait_timer.one_shot = true
	_wait_timer.timeout.connect(_pick_new_target)
	add_child(_wait_timer)

	_water_timer = Timer.new()
	_water_timer.one_shot = true
	_water_timer.timeout.connect(_finish_watering)
	add_child(_water_timer)

	_waves = WaterWaves.new()
	_waves.visible = false
	_apply_wave_settings()
	add_child(_waves)

	_pick_new_target()


## Переносит инспекторные настройки бота в созданный узел волн.
func _apply_wave_settings() -> void:
	_waves.wave_color = waves_color
	_waves.max_radius = waves_max_radius
	_waves.min_radius = waves_min_radius
	_waves.cone_half_angle_deg = waves_cone_half_angle_deg
	_waves.wave_count = waves_count
	_waves.wave_speed = waves_speed
	_waves.spawn_interval = waves_spawn_interval
	_waves.line_width = waves_line_width


func _physics_process(delta: float) -> void:
	match state:
		STATE_TO_FLOWER:
			_process_to_flower()
		STATE_WATERING:
			_process_watering()
		_:
			_process_wander(delta)
	_update_visuals()
	move_and_slide()


func _process_wander(delta: float) -> void:
	_scan_timer -= delta
	if _scan_timer <= 0.0:
		_scan_timer = scan_interval
		_try_find_flower()
		if _flower != null:
			_wait_timer.stop()
			_change_state(STATE_TO_FLOWER)
			return
	var to_target := _target - position
	if to_target.length() < 4.0:
		velocity = Vector2.ZERO
		_change_state(STATE_IDLE)
		if _wait_timer.is_stopped():
			_wait_timer.start(randf_range(1.0, 3.0))
	else:
		velocity = to_target.normalized() * speed
		_change_state(STATE_WALK)


func _process_to_flower() -> void:
	if _flower == null or not is_instance_valid(_flower) or not _flower.can_be_watered():
		_flower = null
		_pick_new_target()
		_change_state(STATE_WALK)
		return
	var to_flower := _flower.global_position - global_position
	if to_flower.length() <= water_reach:
		_start_watering()
		return
	velocity = to_flower.normalized() * speed


func _process_watering() -> void:
	velocity = Vector2.ZERO
	if _flower == null or not is_instance_valid(_flower):
		_finish_watering()
		return
	_waves.aim((_flower.global_position - global_position).angle())


func _try_find_flower() -> void:
	_flower = null
	var best_distance: float = INF
	for node in get_tree().get_nodes_in_group("flowers"):
		var flower := node as Flower
		if flower == null or not flower.can_be_watered():
			continue
		var distance := global_position.distance_to(flower.global_position)
		if distance < best_distance:
			best_distance = distance
			_flower = flower


func _start_watering() -> void:
	velocity = Vector2.ZERO
	_flower.is_being_watered = true
	_waves.position = Vector2(0.0, -6.0)
	_waves.visible = true
	_waves.start()
	_change_state(STATE_WATERING)
	_water_timer.start(randf_range(water_duration_min, water_duration_max))


func _finish_watering() -> void:
	if is_instance_valid(_flower):
		_flower.water()
		_flower.is_being_watered = false
	_flower = null
	_waves.stop()
	_waves.visible = false
	_pick_new_target()
	_change_state(STATE_WALK)


func _change_state(new_state: StringName) -> void:
	if state == new_state:
		return
	state = new_state
	status_changed.emit(STATUS_TEXT[new_state])


func _pick_new_target() -> void:
	var rect := GameConfig.WORLD_RECT
	_target = Vector2(
		randf_range(rect.position.x, rect.end.x),
		randf_range(rect.position.y, rect.end.y)
	)


func _update_visuals() -> void:
	if state == STATE_WALK or state == STATE_TO_FLOWER:
		_face_direction(velocity)
		_sprite.play(&"walk")
	elif state == STATE_WATERING and _flower != null and is_instance_valid(_flower):
		_face_direction(_flower.global_position - global_position)
		_sprite.play(&"idle")
	else:
		_sprite.play(&"idle")


func _face_direction(direction: Vector2) -> void:
	if absf(direction.x) > 1.0:
		var faces_right := direction.x > 0.0
		_sprite.flip_h = faces_right != sprite_faces_right
