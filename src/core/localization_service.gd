class_name LocalizationService
extends RefCounted

## Zentraler Lokalisierungsdienst fuer ECHOES (Deutsch und Englisch ab P0).
## Liest CSV-Uebersetzungen direkt ein, damit Laufzeit-Sprachwechsel sowie
## Headless-Tests ohne vorherigen Editor-Import zuverlaessig funktionieren.

signal locale_changed(new_locale: String)

const DEFAULT_CSV_PATH := "res://data/localization/translations.csv"
const SUPPORTED_LOCALES := ["de", "en"]

var _current_locale: String = "de"
var _tables: Dictionary = {"de": {}, "en": {}}
var _loaded: bool = false


func load_from_csv(csv_path: String = DEFAULT_CSV_PATH) -> Dictionary:
	var result := {"ok": false, "errors": [], "key_count": 0}
	if not FileAccess.file_exists(csv_path):
		result.errors.append("Localization CSV not found: %s" % csv_path)
		return result

	var file := FileAccess.open(csv_path, FileAccess.READ)
	if file == null:
		result.errors.append("Failed to open localization CSV: %s" % csv_path)
		return result

	var header := file.get_csv_line()
	if header.size() < 3 or header[0] != "keys":
		result.errors.append("Invalid CSV header in %s (expected keys,de,en)" % csv_path)
		return result

	var col_map: Dictionary = {}
	for i in range(1, header.size()):
		var lang := header[i].strip_edges()
		if lang != "":
			col_map[lang] = i
			_tables[lang] = {}

	var count := 0
	while not file.eof_reached():
		var row := file.get_csv_line()
		if row.size() == 0:
			continue
		var key := row[0].strip_edges()
		if key == "":
			continue
		for lang in col_map.keys():
			var idx: int = col_map[lang]
			var text := row[idx] if idx < row.size() else ""
			_tables[lang][key] = text
		count += 1

	_sync_translation_server()
	_loaded = true
	result.ok = true
	result.key_count = count
	return result


func _sync_translation_server() -> void:
	for lang in _tables.keys():
		var trans := Translation.new()
		trans.locale = lang
		var lang_dict: Dictionary = _tables[lang]
		for key in lang_dict.keys():
			trans.add_message(key, lang_dict[key])
		TranslationServer.add_translation(trans)
	TranslationServer.set_locale(_current_locale)


func set_locale(locale: String) -> bool:
	if not SUPPORTED_LOCALES.has(locale):
		push_warning("ECHOES LocalizationService: Unsupported locale '%s'" % locale)
		return false
	if _current_locale == locale:
		return true
	_current_locale = locale
	TranslationServer.set_locale(locale)
	locale_changed.emit(locale)
	return true


func toggle_locale() -> String:
	var next_locale := "en" if _current_locale == "de" else "de"
	set_locale(next_locale)
	return _current_locale


func get_locale() -> String:
	return _current_locale


func has_key(key: String, locale: String = "") -> bool:
	var target := locale if locale != "" else _current_locale
	if not _tables.has(target):
		return false
	var table: Dictionary = _tables[target]
	return table.has(key) and String(table[key]).strip_edges() != ""


func tr_key(key: String, args: Array = []) -> String:
	if not _loaded:
		load_from_csv()
	var table: Dictionary = _tables.get(_current_locale, {})
	if not table.has(key) or String(table[key]) == "":
		push_warning("ECHOES LocalizationService: Missing key '%s' for locale '%s'" % [key, _current_locale])
		return "[MISSING:%s]" % key
	var template: String = table[key]
	if args.is_empty():
		return template
	return template % args


func format_decimal(value: float, decimals: int = 2) -> String:
	var format_str := "%%.%df" % decimals
	var formatted := format_str % value
	if _current_locale == "de":
		return formatted.replace(".", ",")
	return formatted


func format_integer(value: int) -> String:
	var neg := value < 0
	var digits := str(absi(value))
	var sep := "." if _current_locale == "de" else ","
	var out := ""
	var length := digits.length()
	for i in range(length):
		if i > 0 and (length - i) % 3 == 0:
			out += sep
		out += digits[i]
	return ("-" + out) if neg else out


func get_missing_keys_report() -> Dictionary:
	var all_keys: Dictionary = {}
	for lang in SUPPORTED_LOCALES:
		for k in _tables.get(lang, {}).keys():
			all_keys[k] = true

	var missing: Dictionary = {}
	for lang in SUPPORTED_LOCALES:
		var lang_missing: Array[String] = []
		var table: Dictionary = _tables.get(lang, {})
		for k in all_keys.keys():
			if not table.has(k) or String(table[k]).strip_edges() == "":
				lang_missing.append(k)
		if not lang_missing.is_empty():
			missing[lang] = lang_missing
	return missing
