extends CanvasLayer
## ui.gd — HUD: статус бота и подсказку про звук.
## Клик по M переключает звук и проигрывает дочерний плеер UiClick
## (scenes/ui.tscn); его громкость и сэмпл меняются в инспекторе.

## Общая прозрачность интерфейса. Настраивается в инспекторе узла UI
## (группа "Прозрачность UI"), сцену руками править не нужно.
@export_range(0.0, 1.0, 0.05) var ui_opacity: float = 1.0:
	set(value):
		ui_opacity = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_apply_opacity()


@onready var _root: Control = $Root
@onready var _status_label: Label = $Root/StatusLabel
@onready var _mute_label: Label = $Root/MuteLabel
@onready var _click: AudioStreamPlayer = $UiClick


func _ready() -> void:
	_apply_opacity()
	var bot: Node = Services.get_service(&"bot")
	bot.status_changed.connect(_on_bot_status_changed)
	_update_mute_label()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_M:
		_toggle_mute()


func _toggle_mute() -> void:
	var master := AudioServer.get_bus_index("Master")
	var muted := not AudioServer.is_bus_mute(master)
	AudioServer.set_bus_mute(master, muted)
	# Клик играем только когда звук включаем: при выключении его не услышать.
	if not muted:
		_click.play()
	_update_mute_label()


func _apply_opacity() -> void:
	if _root != null:
		_root.modulate.a = ui_opacity


func _on_bot_status_changed(text: String) -> void:
	_set_label_text(_status_label, "Коровка: %s" % text)


func _update_mute_label() -> void:
	var master := AudioServer.get_bus_index("Master")
	_set_label_text(_mute_label, "M: звук выкл" if AudioServer.is_bus_mute(master) else "M: звук вкл")


## Записывает текст только если лейбл найден: сломанное дерево сцены
## больше не роняет игру, а пишет в консоль, что именно потерялось.
func _set_label_text(label: Label, value: String) -> void:
	if label == null:
		push_warning("UI: лейбл не найден — проверь дерево scenes/ui.tscn (Root/StatusLabel, Root/MuteLabel)")
		return
	label.text = value
