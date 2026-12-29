class_name UiLocale
extends RefCounted

const STRINGS := {
	"ru": {
		"title": "БОЕЦ",
		"tagline": "ГОРОД ПОГАС. ДЕЛО НЕ ЗАКРЫТО.",
		"items": ["НОВАЯ ИГРА", "ПРОДОЛЖИТЬ", "НАСТРОЙКИ", "ВЫХОД"],
		"no_save": "НЕТ СОХРАНЕНИЯ",
		"hint": "W/S ВЫБОР   ПРОБЕЛ ПРИНЯТЬ   ESC НАЗАД",
		"credit": "IO SHIFT · v0.0.1 ПРОТОТИП",
		"soon": "СКОРО",
		"loading": "ЗАГРУЗКА",
		"lang_btn": "ENGLISH",
		"pause_title": "ПАУЗА",
		"pause_items": ["ПРОДОЛЖИТЬ", "СОХРАНИТЬ", "ЗАНОВО", "НАСТРОЙКИ", "ВЫХОД"],
		"pause_hint": "W/S ВЫБОР   ПРОБЕЛ ПРИНЯТЬ   ESC ПРОДОЛЖИТЬ",
		"saved": "СОХРАНЕНО",
		"skills_title": "НАВЫКИ",
		"skills": ["ВЫНОСЛИВОСТЬ", "СИЛА", "СКОРОСТЬ", "ТЕХНИКА"],
		"skill_level": "УР.",
		"skills_hint": "TAB ИЛИ ESC — ЗАКРЫТЬ",
		"skills_close": "ЗАКРЫТЬ",
		"death_title": "ВЫ ПОГИБЛИ",
		"death_items": ["ЗАНОВО", "В МЕНЮ"],
		"death_hint": "W/S ВЫБОР   ПРОБЕЛ ПРИНЯТЬ   ESC ЗАНОВО",
		"health": "ЗДОРОВЬЕ",
		"settings_title": "НАСТРОЙКИ",
		"settings_rows": ["ЯЗЫК", "ЧУВСТВИТЕЛЬНОСТЬ МЫШИ", "ОБЩАЯ ГРОМКОСТЬ", "МУЗЫКА", "ЭКСПОРТ СОХРАНЕНИЯ", "ИМПОРТ СОХРАНЕНИЯ", "УДАЛИТЬ СОХРАНЕНИЕ", "НАЗАД"],
		"settings_hint": "W/S ВЫБОР   A/D ИЗМЕНИТЬ   ESC НАЗАД",
		"exported": "ЭКСПОРТИРОВАНО В ЗАГРУЗКИ",
		"imported": "СОХРАНЕНИЕ ИМПОРТИРОВАНО",
		"deleted": "СОХРАНЕНИЕ УДАЛЕНО",
		"no_file": "ФАЙЛ НЕ НАЙДЕН В ЗАГРУЗКАХ",
		"invalid_file": "НЕВЕРНЫЙ ФАЙЛ СОХРАНЕНИЯ",
		"save_error": "ОШИБКА ЗАПИСИ",
		"delete_confirm": "ТОЧНО? SPACE — ДА",
	},
	"en": {
		"title": "THE FIGHTER",
		"tagline": "THE CITY WENT DARK. THE CASE DIDN'T.",
		"items": ["NEW GAME", "CONTINUE", "OPTIONS", "QUIT"],
		"no_save": "NO SAVE",
		"hint": "W/S SELECT   SPACE CONFIRM   ESC BACK",
		"credit": "IO SHIFT · v0.0.1 PROTOTYPE",
		"soon": "COMING SOON",
		"loading": "LOADING",
		"lang_btn": "РУССКИЙ",
		"pause_title": "PAUSE",
		"pause_items": ["RESUME", "SAVE", "REPLAY", "OPTIONS", "QUIT"],
		"pause_hint": "W/S SELECT   SPACE CONFIRM   ESC RESUME",
		"saved": "SAVED",
		"skills_title": "SKILLS",
		"skills": ["STAMINA", "STRENGTH", "SPEED", "TECHNIQUE"],
		"skill_level": "LV.",
		"skills_hint": "TAB OR ESC — CLOSE",
		"skills_close": "CLOSE",
		"death_title": "YOU DIED",
		"death_items": ["RETRY", "MAIN MENU"],
		"death_hint": "W/S SELECT   SPACE CONFIRM   ESC RETRY",
		"health": "HEALTH",
		"settings_title": "SETTINGS",
		"settings_rows": ["LANGUAGE", "MOUSE SENSITIVITY", "MASTER VOLUME", "MUSIC", "EXPORT SAVE", "IMPORT SAVE", "DELETE SAVE", "BACK"],
		"settings_hint": "W/S SELECT   A/D CHANGE   ESC BACK",
		"exported": "EXPORTED TO DOWNLOADS",
		"imported": "SAVE IMPORTED",
		"deleted": "SAVE DELETED",
		"no_file": "FILE NOT FOUND IN DOWNLOADS",
		"invalid_file": "INVALID SAVE FILE",
		"save_error": "WRITE ERROR",
		"delete_confirm": "SURE? SPACE — YES",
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