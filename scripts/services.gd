extends Node
## Сервис-локатор. Автозагрузка из project.godot: [autoload] Services.
## Сервис сам регистрируется в своём _ready(), потребители сами берут ссылку.
## Ключ — роль сервиса, а не имя сцены: &"bot", &"ui", &"inventory"...

var _services: Dictionary[StringName, Object] = {}


func register(key: StringName, service: Object) -> void:
	_services[key] = service


## Возвращает Variant намеренно: у сервиса свой набор методов,
## статическую проверку членов он не проходит. Отсутствие ключа — ошибка.
func get_service(key: StringName) -> Variant:
	assert(_services.has(key), "Сервис не зарегистрирован: %s" % key)
	return _services.get(key)
