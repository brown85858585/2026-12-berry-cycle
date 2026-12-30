class_name Flower
extends Area2D
## Цветок с жизненным циклом: свежий -> вянет -> завял.
## Стадии берутся из кадров анимации культуры: кадр 0 самый живой,
## последний самый вялый. Полив возвращает цветок в начало цикла.
## Для бота: цветок в группе "flowers", у него есть can_be_watered() и water().

signal state_changed(stage: int)
signal watered

## Полное время увядания, сек. Каждый цветок получает случайное в этом диапазоне.
@export var wither_min: int = 10
@export var wither_max: int = 20

var crop_name: StringName = &"turnip"
var stage: int = 0
var wither_time: float = 6.0
var is_being_watered: bool = false

var _stage_timer: float = 0.0

@onready var _sprite: AnimatedSprite2D = $Sprite


func _ready() -> void:
	# Кадры генерирует Crops из спрайтлиста. Присваиваем безусловно:
	# в flower.tscn кадров больше нет, а в 4.7 назначать animation
	# спрайту без frames нельзя — отсюда была ошибка "There is no
	# animation with name 'turnip'" при спавне.
	_sprite.sprite_frames = Crops.frames()
	_restart()
	_apply_stage()


func set_crop(cname: StringName) -> void:
	crop_name = cname
	_apply_stage()


func can_be_watered() -> bool:
	return stage > 0 and not is_being_watered


func water() -> void:
	_restart()
	_flash()


func _process(delta: float) -> void:
	if stage >= Crops.STAGE_COUNT - 1 or is_being_watered:
		return
	_stage_timer += delta
	var stage_len: float = wither_time / float(Crops.STAGE_COUNT - 1)
	var new_stage: int = clampi(int(_stage_timer / stage_len), 0, Crops.STAGE_COUNT - 1)
	if new_stage != stage:
		stage = new_stage
		_apply_stage()
		state_changed.emit(stage)


func _restart() -> void:
	stage = 0
	_stage_timer = 0.0
	wither_time = randf_range(wither_min, wither_max)
	_apply_stage()
	watered.emit()


func _apply_stage() -> void:
	if not _sprite:
		return
	if _sprite.sprite_frames == null or not _sprite.sprite_frames.has_animation(crop_name):
		return
	_sprite.animation = crop_name
	_sprite.frame = stage


func _flash() -> void:
	_sprite.modulate = Color(1.5, 1.5, 1.9)
	var tween: Tween = create_tween()
	tween.tween_property(_sprite, "modulate", Color.WHITE, 0.4)
