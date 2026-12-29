class_name UiLocale
extends RefCounted

const STRINGS := {
	"ru": {
		"title": "БОЕЦ",
		"tagline": "ГОРОД ПОГАС. ДЕЛО НЕ ЗАКРЫТО.",
		"items": ["НОВАЯ ИГРА", "ПРОДОЛЖИТЬ", "НАВЫКИ", "НАСТРОЙКИ", "ВЫХОД"],
		"no_save": "НЕТ СОХРАНЕНИЯ",
		"hint": "W/S ВЫБОР   ПРОБЕЛ ПРИНЯТЬ   ESC НАЗАД",
		"credit": "IO SHIFT · v0.0.1 ПРОТОТИП",
		"soon": "СКОРО",
		"lang_btn": "ENGLISH",
		"pause_title": "ПАУЗА",
		"pause_items": ["ПРОДОЛЖИТЬ", "ЗАНОВО", "НАСТРОЙКИ", "ВЫХОД"],
		"pause_hint": "W/S ВЫБОР   ПРОБЕЛ ПРИНЯТЬ   ESC ПРОДОЛЖИТЬ",
	},
	"en": {
		"title": "THE FIGHTER",
		"tagline": "THE CITY WENT DARK. THE CASE DIDN'T.",
		"items": ["NEW GAME", "CONTINUE", "SKILLS", "OPTIONS", "QUIT"],
		"no_save": "NO SAVE",
		"hint": "W/S SELECT   SPACE CONFIRM   ESC BACK",
		"credit": "IO SHIFT · v0.0.1 PROTOTYPE",
		"soon": "COMING SOON",
		"lang_btn": "РУССКИЙ",
		"pause_title": "PAUSE",
		"pause_items": ["RESUME", "REPLAY", "OPTIONS", "QUIT"],
		"pause_hint": "W/S SELECT   SPACE CONFIRM   ESC RESUME",
	},
}
const CFG_PATH := "user://ui.cfg"

static var lang := "ru"


static func s() -> Dictionary:
	return STRINGS[lang]


static func load_lang() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(CFG_PATH) == OK:
		var saved: String = cfg.get_value("ui", "lang", "ru")
		if STRINGS.has(saved):
			lang = saved


static func toggle() -> void:
	lang = "en" if lang == "ru" else "ru"
	var cfg := ConfigFile.new()
	cfg.set_value("ui", "lang", lang)
	cfg.save(CFG_PATH)