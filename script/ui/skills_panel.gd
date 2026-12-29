extends CanvasLayer

const MAIN_MENU_SCENE := "res://scene/ui/menu.tscn"

@onready var _title: Label = $Panel/Title
@onready var _hint: Label = $Panel/Hint
@onready var _close: Button = $Panel/CloseButton
@onready var _names: Array[Label] = [
	$Panel/Rows/Stamina/Name, $Panel/Rows/Strength/Name,
	$Panel/Rows/Speed/Name, $Panel/Rows/Technique/Name
]
@onready var _levels: Array[Label] = [
	$Panel/Rows/Stamina/Level, $Panel/Rows/Strength/Level,
	$Panel/Rows/Speed/Level, $Panel/Rows/Technique/Level
]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_close.pressed.connect(close)
	_apply_lang()
	visible = false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("skills"):
		var current := get_tree().current_scene
		if PauseMenu.visible or DeathScreen.visible or current == null or current.scene_file_path == MAIN_MENU_SCENE:
			return
		if visible:
			close()
		else:
			open()
		get_viewport().set_input_as_handled()
	elif visible and event.is_action_pressed("cancel"):
		close()
		get_viewport().set_input_as_handled()


func open() -> void:
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close() -> void:
	visible = false
	get_tree().paused = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _apply_lang() -> void:
	var s: Dictionary = UiLocale.s()
	_title.text = s["skills_title"]
	for i in _names.size():
		_names[i].text = s["skills"][i]
		_levels[i].text = "%s 1" % s["skill_level"]
	_hint.text = s["skills_hint"]
	_close.text = s["skills_close"]