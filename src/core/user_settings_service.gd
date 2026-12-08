class_name UserSettingsService
extends RefCounted

## Persistente Benutzereinstellungen fuer ECHOES (P1.3).
## Alle Optionen sind direkt an reale Systeme angebunden (Audio, Grafik/LOD/Bloom,
## Kameraempfindlichkeit, Simulationsgeschwindigkeit, Sprache, Hilfesystem & Barrierefreiheit).

signal settings_changed(settings: Dictionary)

const DEFAULT_SETTINGS_PATH := "user://echoes_settings.cfg"

const DEFAULTS := {
	"audio_enabled": true,
	"master_volume": 0.85,
	"music_volume": 0.80,
	"sfx_volume": 0.85,
	"graphics_quality": "high", # "high" | "medium" | "low"
	"particle_density": 1.0, # 0.5 .. 1.0
	"bloom_enabled": true,
	"camera_sensitivity": 1.0, # 0.5 .. 2.0
	"camera_speed": 1.0, # 0.5 .. 2.0
	"default_time_scale": 1.0, # 0.25 .. 4.0
	"locale": "de",
	"hints_enabled": true,
	"large_text": false,
}

var config_path: String = DEFAULT_SETTINGS_PATH
var data: Dictionary = {}


func _init(p_path: String = DEFAULT_SETTINGS_PATH) -> void:
	config_path = p_path
	data = DEFAULTS.duplicate(true)


func load_settings() -> Dictionary:
	data = DEFAULTS.duplicate(true)
	var cfg := ConfigFile.new()
	if cfg.load(config_path) != OK:
		return data.duplicate(true)
	for key in DEFAULTS.keys():
		if cfg.has_section_key("settings", key):
			data[key] = cfg.get_value("settings", key, DEFAULTS[key])
	_sanitize()
	return data.duplicate(true)


func save_settings() -> bool:
	_sanitize()
	var cfg := ConfigFile.new()
	for key in DEFAULTS.keys():
		cfg.set_value("settings", key, data[key])
	return cfg.save(config_path) == OK


func set_value(key: String, value: Variant, auto_save: bool = true) -> void:
	if not DEFAULTS.has(key):
		return
	data[key] = value
	_sanitize()
	if auto_save:
		save_settings()
	settings_changed.emit(data.duplicate(true))


func get_value(key: String) -> Variant:
	return data.get(key, DEFAULTS.get(key))


func reset_to_defaults(auto_save: bool = true) -> void:
	data = DEFAULTS.duplicate(true)
	if auto_save:
		save_settings()
	settings_changed.emit(data.duplicate(true))


func _sanitize() -> void:
	data["audio_enabled"] = bool(data.get("audio_enabled", true))
	data["master_volume"] = clampf(float(data.get("master_volume", 0.85)), 0.0, 1.0)
	data["music_volume"] = clampf(float(data.get("music_volume", 0.80)), 0.0, 1.0)
	data["sfx_volume"] = clampf(float(data.get("sfx_volume", 0.85)), 0.0, 1.0)
	var q := String(data.get("graphics_quality", "high"))
	if q != "high" and q != "medium" and q != "low":
		q = "high"
	data["graphics_quality"] = q
	data["particle_density"] = clampf(float(data.get("particle_density", 1.0)), 0.5, 1.0)
	data["bloom_enabled"] = bool(data.get("bloom_enabled", true))
	data["camera_sensitivity"] = clampf(float(data.get("camera_sensitivity", 1.0)), 0.5, 2.0)
	data["camera_speed"] = clampf(float(data.get("camera_speed", 1.0)), 0.5, 2.0)
	data["default_time_scale"] = clampf(float(data.get("default_time_scale", 1.0)), SimulationClock.MIN_TIME_SCALE, SimulationClock.MAX_TIME_SCALE)
	var loc := String(data.get("locale", "de")).to_lower()
	data["locale"] = "en" if loc == "en" else "de"
	data["hints_enabled"] = bool(data.get("hints_enabled", true))
	data["large_text"] = bool(data.get("large_text", false))
