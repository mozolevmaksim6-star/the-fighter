class_name GameSettings
extends RefCounted

const CFG_PATH := "user://settings.cfg"

static var mouse_sensitivity := 1.0
static var master_volume := 1.0
static var music_volume := 1.0


static func load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) == OK:
		mouse_sensitivity = cfg.get_value("settings", "mouse_sensitivity", 1.0)
		master_volume = cfg.get_value("settings", "master_volume", 1.0)
		music_volume = cfg.get_value("settings", "music_volume", 1.0)
	apply_audio()


static func save() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("settings", "mouse_sensitivity", mouse_sensitivity)
	cfg.set_value("settings", "master_volume", master_volume)
	cfg.set_value("settings", "music_volume", music_volume)
	cfg.save(CFG_PATH)


static func apply_audio() -> void:
	_set_bus(&"Master", master_volume)
	_set_bus(&"music", music_volume)


static func _set_bus(bus_name: StringName, volume: float) -> void:
	var idx := AudioServer.get_bus_index(bus_name)
	if idx < 0:
		return
	AudioServer.set_bus_mute(idx, volume <= 0.0)
	AudioServer.set_bus_volume_db(idx, linear_to_db(maxf(volume, 0.0001)))
