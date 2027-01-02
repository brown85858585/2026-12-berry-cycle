extends CanvasLayer

## UI: статус бота, переключатель звука (M или кнопка), перезагрузка, выход.
## Иконки берутся из assets/sprites/buttons/ — там 4 состояния на иконку
## (normal, hover, click, locked), вырезаны из Button.svg.

const ICON_DIR := "res://assets/sprites/buttons/"
const ICONS := {
	speaker_on = ["speaker_normal", "speaker_hover", "speaker_click", "speaker_locked"],
	speaker_off = ["speaker_locked", "speaker_locked", "speaker_locked", "speaker_locked"],
	reload = ["reload_normal", "reload_hover", "reload_click", "reload_locked"],
	door = ["door_normal", "door_hover", "door_click", "door_locked"],
	cross = ["cross_normal", "cross_hover", "cross_click", "cross_locked"],
}

@export var ui_opacity := 1.0

@onready var _root: Control = $Root
@onready var _status_label: Label = $Root/StatusLabel
@onready var _mute_button: TextureButton = $Root/Buttons/MuteButton
@onready var _reload_button: TextureButton = $Root/Buttons/ReloadButton
@onready var _exit_button: TextureButton = $Root/Buttons/ExitButton
@onready var _dialog: Control = $Root/ConfirmDialog
@onready var _dialog_door: TextureRect = $Root/ConfirmDialog/Panel/VBox/Header/DoorIcon
@onready var _yes_button: TextureButton = $Root/ConfirmDialog/Panel/VBox/Row/YesButton
@onready var _no_button: TextureButton = $Root/ConfirmDialog/Panel/VBox/Row/NoButton


func _ready() -> void:
	_apply_opacity()
	_set_states(_mute_button, ICONS.speaker_on)
	_set_states(_reload_button, ICONS.reload)
	_set_states(_exit_button, ICONS.door)
	_set_states(_no_button, ICONS.cross)
	_set_states(_yes_button, ICONS.door)
	_set_icon(_dialog_door, ICONS.door[0])
	_mute_button.pressed.connect(_toggle_mute)
	_reload_button.pressed.connect(_on_reload_pressed)
	_exit_button.pressed.connect(_on_exit_pressed)
	_yes_button.pressed.connect(_on_exit_confirmed)
	_no_button.pressed.connect(_on_exit_cancelled)
	var bot: Node = Services.get_service(&"bot")
	bot.status_changed.connect(_on_bot_status_changed)
	_update_mute_visuals()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_M:
			_toggle_mute()
		elif event.keycode == KEY_ESCAPE and _dialog.visible:
			_on_exit_cancelled()


func _icon(name_: String) -> Texture2D:
	var path := ICON_DIR + name_ + ".png"
	if not ResourceLoader.exists(path):
		push_warning("UI: нет иконки %s — проверь папку assets/sprites/buttons/" % path)
		return null
	return load(path)


func _set_states(button: TextureButton, names: Array) -> void:
	button.texture_normal = _icon(names[0])
	button.texture_hover = _icon(names[1])
	button.texture_pressed = _icon(names[2])
	button.texture_disabled = _icon(names[3])


func _set_icon(rect: TextureRect, name_: String) -> void:
	rect.texture = _icon(name_)


func _toggle_mute() -> void:
	var master := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_mute(master, not AudioServer.is_bus_mute(master))
	_update_mute_visuals()


func _on_reload_pressed() -> void:
	get_tree().reload_current_scene()


func _on_exit_pressed() -> void:
	_dialog.visible = true


func _on_exit_confirmed() -> void:
	get_tree().quit()


func _on_exit_cancelled() -> void:
	_dialog.visible = false


func _apply_opacity() -> void:
	_root.modulate.a = ui_opacity


func _on_bot_status_changed(text: String) -> void:
	_set_label_text(_status_label, "Коровка: %s" % text)


func _update_mute_visuals() -> void:
	var muted := AudioServer.is_bus_mute(AudioServer.get_bus_index("Master"))
	_set_states(_mute_button, ICONS.speaker_off if muted else ICONS.speaker_on)



func _set_label_text(label: Label, value: String) -> void:
	if label == null:
		push_warning("UI: лейбл не найден — проверь дерево scenes/ui.tscn")
		return
	label.text = value
