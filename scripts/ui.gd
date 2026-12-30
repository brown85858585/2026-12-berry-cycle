## ui.gd — HUD: статус бота и подсказка про звук.
## Подписывается на бота через сервис-локатор (AGENTS.md).
extends CanvasLayer

## Общая прозрачность интерфейса. Настраивается в инспекторе узла UI
## (группа "Прозрачность UI"), сцену руками править не нужно.
@export_range(0.0, 1.0, 0.05) var ui_opacity: float = 1.0:
	set(value):
		ui_opacity = clampf(value, 0.0, 1.0)
		if is_node_ready():
			_apply_opacity()


@onready var _root: Control = %Root
@onready var _status_label: Label = %StatusLabel
@onready var _mute_label: Label = %MuteLabel


func _ready() -> void:
	_apply_opacity()
	var bot: Node = Services.get_service(&"bot")
	bot.status_changed.connect(_on_bot_status_changed)
	_update_mute_label()


func _apply_opacity() -> void:
	if _root != null:
		_root.modulate.a = ui_opacity


func _on_bot_status_changed(text: String) -> void:
	_set_label_text(_status_label, "Коровка: %s" % text)


func _update_mute_label() -> void:
	var master := AudioServer.get_bus_index("Master")
	_set_label_text(_mute_label, "M: звук выкл" if AudioServer.is_bus_mute(master) else "M: звук вкл")


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo \
			and event.keycode == KEY_M:
		var master := AudioServer.get_bus_index("Master")
		AudioServer.set_bus_mute(master, not AudioServer.is_bus_mute(master))
		_update_mute_label()


## Записывает текст только если лейбл найден: сломанное дерево сцены
## больше не роняет игру, а пишет в консоль, что именно потерялось.
func _set_label_text(label: Label, value: String) -> void:
	if label == null:
		push_warning("UI: лейбл не найден — проверь дерево scenes/ui.tscn (Root/StatusLabel, Root/MuteLabel)")
		return
	label.text = value
