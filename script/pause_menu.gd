extends Control

@onready var return_button: Button = $menu_buttons/Return
@onready var settings_button: Button = $menu_buttons/Settings
@onready var menu_: CanvasLayer = $menu_buttons
@export var can_pause := false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	set_paused(false)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel") and can_pause:
		set_paused(not visible)
		get_viewport().set_input_as_handled()


func set_paused(paused: bool) -> void:
	visible = paused
	menu_.visible = paused
	get_tree().paused = paused
	
	# Меняем режим курсора только во время игры, чтобы не скрыть его в главном меню
	if can_pause:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED


func _on_return_pressed() -> void:
	set_paused(false)


func _on_quit_pressed() -> void:
	get_tree().quit(0)


func _on_replay_pressed() -> void:
	get_tree().reload_current_scene()
	set_paused(false)
