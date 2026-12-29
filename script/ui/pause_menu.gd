extends Control

@export var can_pause := false

var selected := 0

var _box_sel := StyleBoxFlat.new()
var _box_empty := StyleBoxEmpty.new()

@onready var _layer: CanvasLayer = $menu_buttons
@onready var _buttons: Array[Button] = [
	$menu_buttons/Panel/Items/Return, $menu_buttons/Panel/Items/Replay,
	$menu_buttons/Panel/Items/Settings, $menu_buttons/Panel/Items/Quit
]
@onready var _title: Label = $menu_buttons/Panel/Title
@onready var _hint: Label = $menu_buttons/Panel/Hint
@onready var _toast: Label = $menu_buttons/Panel/Toast
@onready var _lang_btn: Button = $menu_buttons/Panel/LangButton


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	UiLocale.load_lang()

	_box_sel.bg_color = Color("ffc21a")
	_box_sel.shadow_color = Color(0, 0, 0, 0.6)
	_box_sel.shadow_size = 6
	_box_sel.shadow_offset = Vector2(6, 6)
	_box_sel.content_margin_left = 78
	_box_empty.content_margin_left = 78

	for i in _buttons.size():
		_buttons[i].pressed.connect(_activate.bind(i))
		_buttons[i].mouse_entered.connect(_select.bind(i))
	_lang_btn.pressed.connect(_toggle_lang)

	_apply_lang()
	set_paused(false)


func _unhandled_input(event: InputEvent) -> void:
	if SettingsPanel.visible:
		return
	if event.is_action_pressed("cancel") and can_pause and not DeathScreen.visible:
		set_paused(not visible)
		get_viewport().set_input_as_handled()
		return
	if not visible:
		return
	if event.is_action_pressed("up") or event.is_action_pressed("ui_up"):
		_move(-1)
	elif event.is_action_pressed("down") or event.is_action_pressed("ui_down"):
		_move(1)
	elif event.is_action_pressed("accept") or event.is_action_pressed("ui_accept"):
		_activate(selected)
	elif event is InputEventKey and event.pressed and not event.echo \
			and event.physical_keycode == KEY_L:
		_toggle_lang()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_android_back()


func _android_back() -> void:
	if SettingsPanel.visible:
		SettingsPanel.close()
	elif SkillsPanel.visible:
		SkillsPanel.close()
	elif DeathScreen.visible:
		return
	elif can_pause:
		set_paused(not visible)
	else:
		get_tree().quit(0)


func set_paused(paused: bool) -> void:
	visible = paused
	_layer.visible = paused
	get_tree().paused = paused

	# Меняем режим курсора только во время игры, чтобы не скрыть его в главном меню
	if can_pause:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE if paused else Input.MOUSE_MODE_CAPTURED
	if paused:
		_select(0)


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
			set_paused(false)
		1:
			SceneManager.reload_level()
		2:
			SettingsPanel.open()
		3:
			get_tree().quit(0)


func _show_toast(msg: String) -> void:
	_toast.text = msg
	_toast.visible = true
	get_tree().create_timer(1.2).timeout.connect(func() -> void: _toast.visible = false)


func _toggle_lang() -> void:
	UiLocale.toggle()
	_apply_lang()


func _apply_lang() -> void:
	var s: Dictionary = UiLocale.s()
	_title.text = s["pause_title"]
	for i in _buttons.size():
		_buttons[i].text = s["pause_items"][i]
	_hint.text = s["pause_hint"]
	_lang_btn.text = s["lang_btn"]