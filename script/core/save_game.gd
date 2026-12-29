class_name SaveGame
extends RefCounted

const SAVE_PATH := "user://save.cfg"
const EXPORT_NAME := "the_fighter_save.cfg"


static func export_path() -> String:
	return OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS).path_join(EXPORT_NAME)


## Копирует сейв в папку Загрузки. Возвращает статус: ok / no_save / error.
static func export_save() -> String:
	if not has_save():
		return "no_save"
	var dir := OS.get_system_dir(OS.SYSTEM_DIR_DOWNLOADS)
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(export_path(), FileAccess.WRITE)
	if f == null:
		return "error"
	f.store_buffer(FileAccess.get_file_as_bytes(SAVE_PATH))
	f.close()
	return "ok"


## Загружает сейв из папки Загрузки. Возвращает статус: ok / no_file / invalid / error.
static func import_save() -> String:
	var src := export_path()
	if not FileAccess.file_exists(src):
		return "no_file"
	var cfg := ConfigFile.new()
	if cfg.load(src) != OK or not cfg.has_section("save"):
		return "invalid"
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f == null:
		return "error"
	f.store_buffer(FileAccess.get_file_as_bytes(src))
	f.close()
	return "ok"


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


static func save_current() -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var player := tree.get_first_node_in_group("player")
	var cur := tree.current_scene
	if player == null or cur == null:
		return
	var cfg := ConfigFile.new()
	cfg.set_value("save", "level", cur.scene_file_path)
	cfg.set_value("save", "pos", player.global_position)
	cfg.set_value("save", "health", player.default_health)
	cfg.save(SAVE_PATH)


static func load_data() -> Dictionary:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) != OK:
		return {}
	return {
		"level": cfg.get_value("save", "level", ""),
		"pos": cfg.get_value("save", "pos", Vector3.ZERO),
		"health": cfg.get_value("save", "health", 100),
	}


static func apply_to_player(player: Node) -> void:
	var d := load_data()
	if d.is_empty():
		return
	player.global_position = d["pos"]
	player.default_health = d["health"]


static func clear() -> void:
	if has_save():
		DirAccess.remove_absolute(SAVE_PATH)
