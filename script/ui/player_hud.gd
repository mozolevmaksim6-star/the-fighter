extends CanvasLayer

const MAX_HEALTH := 100
const LOW_HEALTH := 30

var _fill_normal := StyleBoxFlat.new()
var _fill_low := StyleBoxFlat.new()
var _was_low := false

@onready var _player: Player = get_parent()
@onready var _bar: ProgressBar = $Bar
@onready var _value: Label = $Value
@onready var _title: Label = $Title


func _ready() -> void:
	_fill_normal.bg_color = Color("ffc21a")
	_fill_low.bg_color = Color("db2e1f")
	_bar.add_theme_stylebox_override("fill", _fill_normal)
	_title.text = UiLocale.s()["health"]
	_update()


func _process(_delta: float) -> void:
	_update()


func _update() -> void:
	var hp := clampi(_player.default_health, 0, MAX_HEALTH)
	_bar.value = hp
	_value.text = str(hp)
	var low := hp <= LOW_HEALTH
	if low != _was_low:
		_was_low = low
		_bar.add_theme_stylebox_override("fill", _fill_low if low else _fill_normal)
		_value.add_theme_color_override("font_color", Color("db2e1f") if low else Color("ffc21a"))
