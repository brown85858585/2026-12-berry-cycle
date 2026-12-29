extends CharacterBody2D
## Этап 0: каркас бота. Пока просто потрошит по полю, чтобы в окошке что-то жило.
## На этапе 2 сюда ляжет ИИ сбора ягод, на этапе 3 — сытость и сон.

signal status_changed(text: String)

@export var speed: float = 60.0
@export var state: StringName = &"idle"

## Границы поля внутри окна 320x220, чтобы бот не уходил за край.
const WORLD_RECT := Rect2(16, 16, 288, 188)

var _target := Vector2.ZERO
var _wait_timer: Timer

func _ready() -> void:
	_wait_timer = Timer.new()
	_wait_timer.one_shot = true
	_wait_timer.timeout.connect(_pick_new_target)
	add_child(_wait_timer)
	_pick_new_target()

func _physics_process(_delta: float) -> void:
	var to_target := _target - position
	var new_state: StringName
	if to_target.length() < 4.0:
		velocity = Vector2.ZERO
		new_state = &"idle"
		if _wait_timer.is_stopped():
			_wait_timer.start(randf_range(1.0, 3.0))
	else:
		velocity = to_target.normalized() * speed
		new_state = &"walk"
	if new_state != state:
		state = new_state
		status_changed.emit("идёт" if state == &"walk" else "отдыхает")
	move_and_slide()

func _pick_new_target() -> void:
	_target = Vector2(
		randf_range(WORLD_RECT.position.x, WORLD_RECT.end.x),
		randf_range(WORLD_RECT.position.y, WORLD_RECT.end.y)
	)
