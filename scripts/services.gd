extends Node

var _services: Dictionary[StringName, Object] = {}


func register(key: StringName, service: Object) -> void:
	_services[key] = service


func get_service(key: StringName) -> Variant:
	assert(_services.has(key), "Сервис не зарегистрирован: %s" % key)
	return _services.get(key)
