extends CanvasLayer
## Этап 0: заглушка интерфейса. Позже добавим сытость, ягоды и монеты.

@onready var _status_label: Label = $Root/StatusLabel


func _ready() -> void:
	# Бот регистрируется в Services в своём _ready(); в main.tscn узел Bot
	# стоит выше UI, поэтому к этому моменту ссылка уже есть.
	var bot: Variant = Services.get_service(&"bot")
	bot.status_changed.connect(_on_bot_status_changed)


func _on_bot_status_changed(text: String) -> void:
	_status_label.text = "Коровка: " + text
