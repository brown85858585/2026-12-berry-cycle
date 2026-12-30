class_name Crops
extends RefCounted
## Единый источник данных о культурах: спрайтлист, список культур,
## разметка рядов и генерация кадров из Crop_Spritesheet.png.
## Раньше всё это дублировалось в flower_frames.tres (80 ручных AtlasTexture)
## и в спавнере. Новая культура = одна строка в LAYOUT + строка в CROPS.

## Формат спрайтлиста: 10 рядов по 2 культуры, 16x16 без отступов.
## Кадр i стадии культуры слева лежит в (16 + 16*i, ряд*16),
## справа — в (112 + 16*i, ряд*16). Первые 4 кадра каждой пары — стадии
## роста/увядания: 0 самый живой, 3 самый вялый.
const SHEET := preload("res://assets/sprites/Crop_Spritesheet.png")
const FRAME_SIZE := 16
const STAGE_COUNT := 4
const ANIM_SPEED := 5.0
const LEFT_X := 16
const RIGHT_X := 112

## Культура -> (номер ряда, половина листа: 0 левая, 1 правая).
const LAYOUT: Dictionary[StringName, Vector2i] = {
	&"turnip": Vector2i(0, 0),     &"rose": Vector2i(0, 1),
	&"cucumber": Vector2i(1, 0),   &"tulip": Vector2i(1, 1),
	&"tomato": Vector2i(2, 0),     &"melon": Vector2i(2, 1),
	&"eggplant": Vector2i(3, 0),   &"lemon": Vector2i(3, 1),
	&"pineapple": Vector2i(4, 0),  &"rice": Vector2i(4, 1),
	&"wheat": Vector2i(5, 0),      &"grapes": Vector2i(5, 1),
	&"strawberry": Vector2i(6, 0), &"cassava": Vector2i(6, 1),
	&"potato": Vector2i(7, 0),     &"coffee": Vector2i(7, 1),
	&"orange": Vector2i(8, 0),     &"avocado": Vector2i(8, 1),
	&"corn": Vector2i(9, 0),       &"sunflower": Vector2i(9, 1),
}
## Полный список культур. Должен совпадать с ключами LAYOUT.
const CROPS: Array[StringName] = [
	&"turnip", &"rose", &"cucumber", &"tulip", &"tomato",
	&"melon", &"eggplant", &"lemon", &"pineapple", &"rice",
	&"wheat", &"grapes", &"strawberry", &"cassava", &"potato",
	&"coffee", &"orange", &"avocado", &"corn", &"sunflower",
]

## Кэш общих кадров: SpriteFrames собирается один раз на всю игру.
static var _shared_frames: SpriteFrames


## Кадры всех культур одним ресурсом. Цветок берёт отсюда
## вместо файла flower_frames.tres.
static func frames() -> SpriteFrames:
	if _shared_frames == null:
		_shared_frames = build_frames()
	return _shared_frames


static func build_frames() -> SpriteFrames:
	var result := SpriteFrames.new()
	for crop: StringName in CROPS:
		var pos: Vector2i = LAYOUT[crop]
		result.add_animation(crop)
		result.set_animation_speed(crop, ANIM_SPEED)
		result.set_animation_loop(crop, true)
		var x: int = LEFT_X if pos.y == 0 else RIGHT_X
		for stage: int in STAGE_COUNT:
			var atlas := AtlasTexture.new()
			atlas.atlas = SHEET
			atlas.region = Rect2(x + stage * FRAME_SIZE, pos.x * FRAME_SIZE, FRAME_SIZE, FRAME_SIZE)
			result.add_frame(crop, atlas)
	return result
