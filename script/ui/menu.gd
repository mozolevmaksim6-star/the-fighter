extends Control

var selected := 0

var _box_sel := StyleBoxFlat.new()
var _box_empty := StyleBoxEmpty.new()

@onready var _buttons: Array[Button] = [
	$Items/NewGame, $Items/Continue, $Items/Options, $Items/Quit
]
@onready var _title: Label = $Title
@onready var _tagline: Label = $Tagline
@onready var _hint: Label = $Hint
@onready var _credit: Label = $Credit/CreditLabel
@onready var _note: Label = $Items/Continue/Note
@onready var _toast: Label = $Toast
@onready var _lang_btn: Button = $LangButton


func _ready() -> void:
	# Важно: главное меню должно работать, даже если мы вернулись сюда из паузы
	process_mode = Node.PROCESS_MODE_ALWAYS
	PauseMenu.can_pause = false
	PauseMenu.set_paused(false)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	_box_sel.bg_color = Color("ffc21a")
	_box_sel.shadow_color = Color(0, 0, 0, 0.6)
	_box_sel.shadow_size = 6
	_box_sel.shadow_offset = Vector2(6, 6)
	_box_sel.content_margin_left = 78
	_box_empty.content_margin_left = 78

	UiLocale.load_lang()

	for i in _buttons.size():
		_buttons[i].pressed.connect(_activate.bind(i))
		_buttons[i].mouse_entered.connect(_select.bind(i))
	_lang_btn.pressed.connect(_toggle_lang)

	_apply_lang()
	_select(0)
	_update_continue()


func _update_continue() -> void:
	var has := SaveGame.has_save()
	_buttons[1].disabled = not has
	_note.visible = not has


func _input(event: InputEvent) -> void:
	if SettingsPanel.visible:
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


func _move(step: int) -> void:
	var i := selected
	for _n in _buttons.size():
		i = wrapi(i + step, 0, _buttons.size())
		if not _buttons[i].disabled:
			_select(i)
			return


func _select(i: int) -> void:
	if _buttons[i].disabled:
		return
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
	if _buttons[i].disabled:
		return
	match i:
		0:
			SaveGame.clear()
			PauseMenu.can_pause = true
			SceneManager.go_to_level("main")
		1:
			PauseMenu.can_pause = true
			SceneManager.resume_save()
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
	_title.text = s["title"]
	_tagline.text = s["tagline"]
	for i in _buttons.size():
		_buttons[i].text = s["items"][i]
	_note.text = s["no_save"]
	_hint.text = s["hint"]
	_credit.text = s["credit"]
	_lang_btn.text = s["lang_btn"]