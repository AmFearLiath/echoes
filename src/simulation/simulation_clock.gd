class_name SimulationClock
extends RefCounted

## Bildratenunabhaengige Simulationsuhr mit festem Zeitschritt (Fixed-Step).
## Garantiert deterministische Fortschritte unabhaengig von FPS.

const FIXED_STEP_SEC: float = 0.1
const MIN_TIME_SCALE: float = 0.25
const MAX_TIME_SCALE: float = 4.0
const MAX_ACCUMULATED_DELTA: float = 1.0

var sim_time: float = 0.0
var tick_count: int = 0
var time_scale: float = 1.0
var is_paused: bool = false
var _accumulator: float = 0.0


func reset(initial_sim_time: float = 0.0, initial_tick_count: int = 0, initial_scale: float = 1.0, paused: bool = false) -> void:
	sim_time = maxf(0.0, initial_sim_time)
	tick_count = maxi(0, initial_tick_count)
	time_scale = clampf(initial_scale, MIN_TIME_SCALE, MAX_TIME_SCALE)
	is_paused = paused
	_accumulator = 0.0


func set_paused(paused: bool) -> void:
	is_paused = paused


func set_time_scale(scale_value: float) -> void:
	time_scale = clampf(scale_value, MIN_TIME_SCALE, MAX_TIME_SCALE)


func accumulate_and_consume_ticks(real_delta: float) -> int:
	if is_paused or real_delta <= 0.0:
		return 0
	var clamped_delta := minf(real_delta, MAX_ACCUMULATED_DELTA)
	_accumulator += clamped_delta * time_scale
	var ticks := 0
	# Kleine Rundungstoleranz verhindert Gleitkomma-Verlust bei 1/60s-Schritten.
	while _accumulator + 1e-9 >= FIXED_STEP_SEC:
		_accumulator = maxf(0.0, _accumulator - FIXED_STEP_SEC)
		ticks += 1
	return ticks


func advance_one_tick() -> float:
	tick_count += 1
	# Exakte Berechnung ueber tick_count verhindert akkumulierte Float-Drift.
	sim_time = float(tick_count) * FIXED_STEP_SEC
	return FIXED_STEP_SEC
