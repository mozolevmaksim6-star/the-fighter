extends CanvasLayer

const FADE_TIME := 0.25

@onready var _root: Control = $Root
@onready var _title: Label = $Root/Title
@onready var _tagline: Label = $Root/Tagline
@onready var _bar: ProgressBar = $Root/Bar
@onready var _percent: Label = $Root/Percent


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_root.modulate.a = 0.0
	visible = false


func show_screen() -> void:
	UiLocale.load_lang()
	var s: Dictionary = UiLocale.s()
	_title.text = s["loading"]
	_tagline.text = s["tagline"]
	set_progress(0.0)
	visible = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 1.0, FADE_TIME)


func hide_screen() -> void:
	var tween := create_tween()
	tween.tween_property(_root, "modulate:a", 0.0, FADE_TIME)
	await tween.finished
	visible = false


func set_progress(value: float) -> void:
	_bar.value = value
	_percent.text = "%d%%" % roundi(value * 100.0)
