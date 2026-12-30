extends CanvasLayer
## Этап 1: интерфейс со статусом и переключателем звука (клавиша M).
## Звуков в проекте пока нет, но шина Master глушится уже сейчас:
## когда появятся звуки, клавиша будет работать без переделок.

@onready var _status_label: Label = $Root/StatusLabel
@onready var _mute_label: Label = $Root/MuteLabel

var _muted: bool = false


func _ready() -> void:
	# Бот регистрируется в Services в своём _ready(); в main.tscn узел Bot
	# стоит выше UI, поэтому к этому моменту ссылка уже есть.
	var bot: Variant = Services.get_service(&"bot")
	bot.status_changed.connect(_on_bot_status_changed)
	_update_mute_label()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		_toggle_mute()


func _toggle_mute() -> void:
	_muted = not _muted
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), _muted)
	_update_mute_label()


func _update_mute_label() -> void:
	_mute_label.text = "M: звук вкл" if _muted else "M: звук выкл"


func _on_bot_status_changed(text: String) -> void:
	_status_label.text = "Коровка: " + text
