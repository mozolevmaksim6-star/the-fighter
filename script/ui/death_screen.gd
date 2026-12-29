extends CanvasLayer

var selected := 0

var _box_sel := StyleBoxFlat.new()
var _box_empty := StyleBoxEmpty.new()

@onready var _buttons: Array[Button] = [$Panel/Items/Retry, $Panel/Items/Menu]
@onready var _title: Label = $Panel/Title
@onready var _hint: Label = $Panel/Hint


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_box_sel.bg_color = Color("ffc21a")
	_box_sel.shadow_color = Color(0, 0, 0, 0.6)
	_box_sel.shadow_size = 6
	_box_sel.shadow_offset = Vector2(6, 6)
	_box_sel.content_margin_left = 78
	_box_empty.content_margin_left = 78

	for i in _buttons.size():
		_buttons[i].pressed.connect(_activate.bind(i))
		_buttons[i].mouse_entered.connect(_select.bind(i))

	_apply_lang()
	visible = false
	SceneManager.scene_change_started.connect(_on_scene_change_started)


func open() -> void:
	if visible:
		return
	visible = true
	get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_apply_lang()
	_select(0)


func close() -> void:
	visible = false
	get_tree().paused = false


func _on_scene_change_started(_path: String) -> void:
	visible = false


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("up") or event.is_action_pressed("ui_up"):
		_move(-1)
	elif event.is_action_pressed("down") or event.is_action_pressed("ui_down"):
		_move(1)
	elif event.is_action_pressed("accept") or event.is_action_pressed("ui_accept"):
		_activate(selected)
	elif event.is_action_pressed("cancel"):
		_activate(0)
	get_viewport().set_input_as_handled()


func _move(step: int) -> void:
	var i := selected
	for _n in _buttons.size():
		i = wrapi(i + step, 0, _buttons.size())
		_select(i)
		return


func _select(i: int) -> void:
	selected = i
	for n in _buttons.size():
		var on := n == i
		var box: StyleBox = _box_sel if on else _box_empty
		var col := Color("0a0a10") if on else Color("9aa3b2")
		_buttons[n].add_theme_stylebox_override("normal", box)
		_buttons[n].add_theme_stylebox_override("hover", box)
		_buttons[n].add_theme_stylebox_override("pressed", box)
		_buttons[n].add_theme_stylebox_override("focus", box)
		_buttons[n].add_theme_color_override("font_color", col)
		_buttons[n].add_theme_color_override("font_hover_color", col)
		_buttons[n].add_theme_color_override("font_pressed_color", col)
		_buttons[n].get_node("Marker").visible = on


func _activate(i: int) -> void:
	match i:
		0:
			close()
			SceneManager.reload_level()
		1:
			close()
			SceneManager.go_to_menu()


func _apply_lang() -> void:
	var s: Dictionary = UiLocale.s()
	_title.text = s["death_title"]
	for i in _buttons.size():
		_buttons[i].text = s["death_items"][i]
	_hint.text = s["death_hint"]
