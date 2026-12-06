class_name TestRunner
extends RefCounted

## Leichtgewichtiger Test-Runner fuer automatisierte Headless-Pruefungen in Godot 4.7.2.

var passed: int = 0
var failed: int = 0
var failures: Array[String] = []
var metrics: Dictionary = {}


func assert_true(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		var msg := "FAIL: %s" % label
		failures.append(msg)
		printerr("  [FAIL] ", label)


func assert_eq(actual: Variant, expected: Variant, label: String) -> void:
	if actual == expected:
		passed += 1
	else:
		failed += 1
		var msg := "FAIL: %s (expected=%s, actual=%s)" % [label, str(expected), str(actual)]
		failures.append(msg)
		printerr("  [FAIL] ", msg)


func assert_near(actual: float, expected: float, eps: float, label: String) -> void:
	if absf(actual - expected) <= eps:
		passed += 1
	else:
		failed += 1
		var msg := "FAIL: %s (expected=%s +/- %s, actual=%s)" % [label, str(expected), str(eps), str(actual)]
		failures.append(msg)
		printerr("  [FAIL] ", msg)


func record_metric(key: String, value: Variant) -> void:
	metrics[key] = value
