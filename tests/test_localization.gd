class_name TestLocalizationAndUiContract
extends RefCounted

## Prueft: DE/EN Lokalisierung, Vollstaendigkeit aller Schluessel, Zahlenformatierung,
## fehlende Schluessel sowie Einhaltung der sieben verbindlichen Activity-Bereiche.


static func run(t: TestRunner) -> void:
	print("[Suite] Localization & UI Contract")

	var loc := LocalizationService.new()
	var load_res := loc.load_from_csv()
	t.assert_true(load_res.ok, "translations.csv loads cleanly")
	t.assert_true(int(load_res.key_count) >= 60, "Contains full UI translation key set")

	var missing_report := loc.get_missing_keys_report()
	t.assert_true(missing_report.is_empty(), "No missing translation keys between DE and EN")

	loc.set_locale("de")
	t.assert_eq(loc.tr_key("ACTIVITY_OBSERVE"), "Beobachten", "DE label for Observe")
	t.assert_eq(loc.format_decimal(0.732, 3), "0,732", "DE decimal uses comma")
	t.assert_eq(loc.format_integer(100000), "100.000", "DE thousands separator uses dot")

	loc.set_locale("en")
	t.assert_eq(loc.tr_key("ACTIVITY_OBSERVE"), "Observe", "EN label for Observe")
	t.assert_eq(loc.format_decimal(0.732, 3), "0.732", "EN decimal uses dot")
	t.assert_eq(loc.format_integer(100000), "100,000", "EN thousands separator uses comma")

	# Fehlender Schluessel faellt im Entwicklungsbetrieb sofort auf
	var missing_val := loc.tr_key("NON_EXISTENT_TEST_KEY")
	t.assert_eq(missing_val, "[MISSING:NON_EXISTENT_TEST_KEY]", "Missing translation key is clearly flagged")

	# Verbindliche Reihenfolge und Vollstaendigkeit der sieben Activity-Bereiche
	var act_bar := ActivityBar.new()
	act_bar.setup(loc)
	var ids := act_bar.get_activity_ids()
	t.assert_eq(ids.size(), 7, "ActivityBar contains exactly 7 activity areas")
	t.assert_eq(
		ids,
		["observe", "investigate", "experiment", "influence", "shape", "sustain", "expand"],
		"ActivityBar order matches PLAYER_CAPABILITIES.md and UI-Reference.png"
	)
	act_bar.free()
