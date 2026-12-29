extends Node
## Менеджер сцен с загрузочной заставкой. Автолоад SceneManager.
##
## Register levels (один раз, например в _ready уровня):
##   SceneManager.register_level("alley", "res://scene/main/alley.tscn")
##
## Переходы (из любого скрипта):
##   SceneManager.go_to_level("alley")                 # запуск уровня по id
##   SceneManager.go_to_menu()                         # выход в главное меню
##   SceneManager.reload_level()                       # перезапуск текущего уровня
##   SceneManager.change_scene("res://scene/...tscn")  # переход по прямому пути
##
## Условие перехода — Callable без аргументов, возвращающий bool:
##   SceneManager.go_to_level("alley", func(): return enemies_left == 0)
##
## Правило-наблюдатель: условие проверяется каждый кадр, переход срабатывает
## один раз, когда условие стало истинным (вне загрузки):
##   SceneManager.watch(func(): return player.default_health <= 0, "main")
##   SceneManager.watch(func(): return quest_done, "res://scene/main/alley.tscn")

signal scene_change_started(path: String)
signal scene_change_finished(path: String)

const MENU_SCENE := "res://scene/ui/menu.tscn"

## Минимальное время показа заставки, секунды
@export var min_splash_time := 1.2

var _levels := {
	"main": "res://scene/main/main_scene.tscn",
	"prologue": "res://scene/main/first_level_prologue.tscn",
}
var _watches: Array[Dictionary] = []
var _splash: CanvasLayer
var _target_path := ""
var _busy := false
var _finishing := false
var _elapsed := 0.0
var _resuming := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_splash = preload("res://scene/ui/loading_screen.tscn").instantiate()
	add_child(_splash)


## Регистрирует уровень под коротким id для go_to_level().
func register_level(id: String, path: String) -> void:
	_levels[id] = path


func level_path(id: String) -> String:
	return _levels.get(id, "")


func go_to_level(level: String, condition := Callable()) -> void:
	if not _levels.has(level):
		push_error("SceneManager: неизвестный уровень '%s' (зарегистрируйте через register_level)" % level)
		return
	change_scene(_levels[level], condition)


func go_to_menu(condition := Callable()) -> void:
	change_scene(MENU_SCENE, condition)


func reload_level(condition := Callable()) -> void:
	var current := get_tree().current_scene
	if current == null or current.scene_file_path.is_empty():
		return
	change_scene(current.scene_file_path, condition)


## Загружает уровень из сохранения и восстанавливает состояние игрока.
func resume_save() -> void:
	var d := SaveGame.load_data()
	if d.is_empty() or not ResourceLoader.exists(d["level"]):
		return
	_resuming = true
	change_scene(d["level"])


## Следит за условием каждый кадр; когда оно истинно — переходит на target
## (id уровня или путь к сцене) и удаляет правило.
func watch(condition: Callable, target: String) -> void:
	_watches.append({"condition": condition, "target": target})


func clear_watches() -> void:
	_watches.clear()


## Переход с заставкой. condition — необязательный Callable() -> bool:
## если задан и вернул false, переход не выполняется.
func change_scene(path: String, condition := Callable()) -> void:
	if _busy:
		return
	if condition.is_valid() and not condition.call():
		return
	if not ResourceLoader.exists(path):
		push_error("SceneManager: сцена не найдена '%s'" % path)
		return
	_busy = true
	_target_path = path
	_elapsed = 0.0
	PauseMenu.set_paused(false)
	if SkillsPanel.visible:
		SkillsPanel.close()
	_splash.show_screen()
	# Мир замирает на время загрузки; заставка и менеджер живут в ALWAYS
	get_tree().paused = true
	scene_change_started.emit(path)
	if ResourceLoader.load_threaded_request(path) != OK:
		_fail()
		return


func is_loading() -> bool:
	return _busy


func _process(delta: float) -> void:
	if _busy:
		_poll_loading(delta)
	else:
		_check_watches()


func _check_watches() -> void:
	for i in range(_watches.size() - 1, -1, -1):
		var rule: Dictionary = _watches[i]
		var condition: Callable = rule["condition"]
		if not condition.is_valid():
			_watches.remove_at(i)
			continue
		if condition.call():
			_watches.remove_at(i)
			var target: String = rule["target"]
			change_scene(_levels.get(target, target))
			return


func _poll_loading(delta: float) -> void:
	if _finishing:
		return
	_elapsed += delta
	var progress := []
	match ResourceLoader.load_threaded_get_status(_target_path, progress):
		ResourceLoader.THREAD_LOAD_IN_PROGRESS:
			_splash.set_progress(progress[0])
		ResourceLoader.THREAD_LOAD_LOADED:
			_splash.set_progress(1.0)
			if _elapsed >= min_splash_time:
				_finish()
		ResourceLoader.THREAD_LOAD_FAILED, ResourceLoader.THREAD_LOAD_INVALID_RESOURCE:
			_fail()


func _finish() -> void:
	_finishing = true
	var packed: PackedScene = ResourceLoader.load_threaded_get(_target_path)
	get_tree().change_scene_to_packed(packed)
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().paused = false
	var player := get_tree().get_first_node_in_group("player")
	if player:
		if _resuming:
			SaveGame.apply_to_player(player)
			_resuming = false
		else:
			SaveGame.save_current()
	await _splash.hide_screen()
	_busy = false
	_finishing = false
	scene_change_finished.emit(_target_path)


func _fail() -> void:
	_finishing = true
	push_error("SceneManager: не удалось загрузить сцену '%s'" % _target_path)
	get_tree().paused = false
	await _splash.hide_screen()
	_busy = false
	_finishing = false
