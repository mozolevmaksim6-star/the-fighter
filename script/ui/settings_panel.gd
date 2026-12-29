extends CanvasLayer

const MENU_SCENE := "res://scene/ui/menu.tscn"
const ROW_LANG := 0
const ROW_MOUSE := 1
const ROW_MASTER := 2
const ROW_MUSIC := 3
const ROW_EXPORT := 4
const ROW_IMPORT := 5
const ROW_DELETE := 6
const ROW_BACK := 7

var selected := 0
var _delete_armed := false

var _box_sel := StyleBoxFlat.new()
var _box_empty := StyleBoxEmpty.new()

@onready var _buttons: Array[Button] = [
	$Panel/Items/Language, $Panel/Items/Mouse, $Panel/Items/Master,
	$Panel/Items/Music, $Panel/Items/Export, $Panel/Items/Import,
	$Panel/Items/Delete, $Panel/Items/Back
]
@onready var _values: Array[Label] = [
	$Panel/Items/Language/Value, $Panel/Items/Mouse/Value,
	$Panel/Items/Master/Value, $Panel/Items/Music/Value
]
@onready var _delete_value: Label = $Panel/Items/Delete/Value
@onready var _title: Label = $Panel/Title
@onready var _hint: Label = $Panel/Hint
@onready var _toast: Label = $Panel/Toast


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

	GameSettings.load_settings()
	_apply_lang()
	visible = false


func open() -> void:
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	_delete_armed = false
	_apply_lang()
	_select(0)


func close() -> void:
	visible = false
	GameSettings.save()
	if PauseMenu.visible or _in_menu():
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	else:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _in_menu() -> bool:
	var cur := get_tree().current_scene
	return cur != null and cur.scene_file_path == MENU_SCENE


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed("up") or event.is_action_pressed("ui_up"):
		_move(-1)
	elif event.is_action_pressed("down") or event.is_action_pressed("ui_down"):
		_move(1)
	elif event.is_action_pressed("left") or event.is_action_pressed("ui_left"):
		_change(-1)
	elif event.is_action_pressed("right") or event.is_action_pressed("ui_right"):
		_change(1)
	elif event.is_action_pressed("accept") or event.is_action_pressed("ui_accept"):
		_activate(selected)
	elif event.is_action_pressed("cancel"):
		close()
	get_viewport().set_input_as_handled()


func _move(step: int) -> void:
	_select(wrapi(selected + step, 0, _buttons.size()))


func _select(i: int) -> void:
	selected = i
	if i != ROW_DELETE:
		_delete_armed = false
		_delete_value.text = ""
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
		if n < _values.size():
			_values[n].add_theme_color_override("font_color", col)


func _activate(i: int) -> void:
	selected = i
	match i:
		ROW_LANG:
			_toggle_lang()
		ROW_EXPORT:
			_do_export()
		ROW_IMPORT:
			_do_import()
		ROW_DELETE:
			_do_delete()
		ROW_BACK:
			close()
		_:
			_change(1)


func _do_export() -> void:
	match SaveGame.export_save():
		"ok":
			_show_toast(UiLocale.s()["exported"])
		"no_save":
			_show_toast(UiLocale.s()["no_save"])
		_:
			_show_toast(UiLocale.s()["save_error"])


func _do_import() -> void:
	match SaveGame.import_save():
		"ok":
			_show_toast(UiLocale.s()["imported"])
			_refresh_menu()
		"no_file":
			_show_toast(UiLocale.s()["no_file"])
		"invalid":
			_show_toast(UiLocale.s()["invalid_file"])
		_:
			_show_toast(UiLocale.s()["save_error"])


func _do_delete() -> void:
	if not SaveGame.has_save():
		_show_toast(UiLocale.s()["no_save"])
		return
	if not _delete_armed:
		_delete_armed = true
		_delete_value.text = UiLocale.s()["delete_confirm"]
		return
	_delete_armed = false
	_delete_value.text = ""
	SaveGame.clear()
	_show_toast(UiLocale.s()["deleted"])
	_refresh_menu()


func _refresh_menu() -> void:
	if _in_menu():
		get_tree().current_scene._update_continue()


func _show_toast(msg: String) -> void:
	_toast.text = msg
	_toast.visible = true
	get_tree().create_timer(1.6).timeout.connect(func() -> void: _toast.visible = false)


func _change(dir: int) -> void:
	match selected:
		ROW_LANG:
			_toggle_lang()
		ROW_MOUSE:
			GameSettings.mouse_sensitivity = clampf(snappedf(GameSettings.mouse_sensitivity + dir * 0.1, 0.1), 0.2, 3.0)
			_apply_mouse()
			GameSettings.save()
		ROW_MASTER:
			GameSettings.master_volume = clampf(snappedf(GameSettings.master_volume + dir * 0.05, 0.05), 0.0, 1.0)
			GameSettings.apply_audio()
			GameSettings.save()
		ROW_MUSIC:
			GameSettings.music_volume = clampf(snappedf(GameSettings.music_volume + dir * 0.05, 0.05), 0.0, 1.0)
			GameSettings.apply_audio()
			GameSettings.save()
	_update_values()


func _apply_mouse() -> void:
	var player := get_tree().get_first_node_in_group("player")
	if player:
		player.mouse_sensitivity = Player.BASE_SENSITIVITY * GameSettings.mouse_sensitivity


func _toggle_lang() -> void:
	UiLocale.toggle()
	_apply_lang()
	PauseMenu._apply_lang()
	if _in_menu():
		get_tree().current_scene._apply_lang()
	var player := get_tree().get_first_node_in_group("player")
	if player:
		var hud := player.get_node_or_null("PlayerHud")
		if hud:
			hud.get_node("Title").text = UiLocale.s()["health"]


func _apply_lang() -> void:
	var s: Dictionary = UiLocale.s()
	_title.text = s["settings_title"]
	for i in _buttons.size():
		_buttons[i].text = s["settings_rows"][i]
	_hint.text = s["settings_hint"]
	_update_values()


func _update_values() -> void:
	_values[ROW_LANG].text = "РУССКИЙ" if UiLocale.lang == "ru" else "ENGLISH"
	_values[ROW_MOUSE].text = "%.1fx" % GameSettings.mouse_sensitivity
	_values[ROW_MASTER].text = "%d%%" % roundi(GameSettings.master_volume * 100.0)
	_values[ROW_MUSIC].text = "%d%%" % roundi(GameSettings.music_volume * 100.0)
