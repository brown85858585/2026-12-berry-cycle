extends CanvasLayer
## Этап 0: заглушка интерфейса. Позже добавим сытость, ягоды и монеты.

@onready var _status_label: Label = $Root/StatusLabel

func _on_bot_status_changed(text: String) -> void:
	_status_label.text = "Коровка: " + text
