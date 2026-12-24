extends Control


func _ready() -> void:
	# Важно: главное меню должно работать, даже если мы вернулись сюда из паузы
	process_mode = Node.PROCESS_MODE_ALWAYS
	PauseMenu.can_pause = false
	PauseMenu.set_paused(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _on_play_pressed() -> void:
	PauseMenu.can_pause = true
	get_tree().change_scene_to_file("res://scene/main/main_scene.tscn")


func _on_quit_pressed() -> void:
	get_tree().quit(0)
