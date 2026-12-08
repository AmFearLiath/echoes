class_name CosmicSoundscape
extends Node

## Prozedurale kosmische Klanglandschaft fuer ECHOES (P1.2 Extension Bonus).
## Synthetisiert in Echtzeit per AudioStreamGenerator einen sanften, meditativen
## kosmischen Oberton-Klangteppich direkt aus realen Simulationsdaten:
##  - Manifestations-Frequenzen -> warme harmonische Grundtoene (110..260 Hz)
##  - Resonanz-Harmonie -> reine Quint-/Oktav-Obertoene vs. feine Dissonanz-Schwebung
##  - Energiefluss -> subtiler, luftiger Oberton-Schimmer
##  - Spieler-Impuls & neue Erkenntnis -> sanfte kristalline Klang-Swells
## Vollstaendig entkoppelt von der Simulation; im Headless-Modus automatisch stumm/inaktiv.

const SAMPLE_RATE: float = 22050.0
const BUFFER_LENGTH_SEC: float = 0.25

var _player: AudioStreamPlayer
var _playback: AudioStreamGeneratorPlayback
var _audio_enabled: bool = true
var _is_headless: bool = false

# Geglaettete Klangparameter aus dem realen Simulationszustand
var _target_base_hz: float = 146.83
var _target_partner_hz: float = 220.0
var _target_harmony: float = 0.78
var _target_flow_energy: float = 0.35
var _target_volume: float = 0.14

var _cur_base_hz: float = 146.83
var _cur_partner_hz: float = 220.0
var _cur_harmony: float = 0.78
var _cur_flow_energy: float = 0.35
var _cur_volume: float = 0.0

# Oszillator-Phasen
var _ph_a: float = 0.0
var _ph_b: float = 0.0
var _ph_fifth: float = 0.0
var _ph_oct: float = 0.0
var _ph_lfo: float = 0.0

# Transiente Klang-Impulse (Frequenz-Abstimmung & Erkenntnis-Klang)
var _chime_env: float = 0.0
var _chime_freq: float = 440.0
var _chime_ph: float = 0.0
var _chime_ph2: float = 0.0
var _is_paused: bool = false


func _ready() -> void:
	_is_headless = DisplayServer.get_name() == "headless"
	if _is_headless:
		return

	_player = AudioStreamPlayer.new()
	_player.name = "CosmicDronePlayer"
	var gen := AudioStreamGenerator.new()
	gen.mix_rate = SAMPLE_RATE
	gen.buffer_length = BUFFER_LENGTH_SEC
	_player.stream = gen
	_player.volume_db = -8.0
	add_child(_player)
	_player.play()
	_playback = _player.get_stream_playback() as AudioStreamGeneratorPlayback


func _exit_tree() -> void:
	set_process(false)
	_playback = null
	if _player != null:
		_player.stop()
		_player.stream = null


func set_audio_enabled(enabled: bool) -> void:
	_audio_enabled = enabled


func is_audio_enabled() -> bool:
	return _audio_enabled


func set_paused(paused: bool) -> void:
	_is_paused = paused


## Liest ausschliesslich reale Simulationsdaten (Frequenz, Harmonie, Fluss) – veraendert niemals State.
func sync_from_state(state: UniverseState) -> void:
	if state == null or state.instances.is_empty():
		_target_volume = 0.0
		return

	var ids := state.get_sorted_instance_ids()
	var primary: ManifestationInstance = state.instances[ids[0]]
	# Abbilden von 0.20..1.45 Hz auf einen warmen, musikalischen Grundtonbereich (110..240 Hz)
	_target_base_hz = map_sim_freq_to_audio_hz(primary.frequency_hz)

	if ids.size() >= 2:
		var partner: ManifestationInstance = state.instances[ids[1]]
		_target_partner_hz = map_sim_freq_to_audio_hz(partner.frequency_hz)
	else:
		_target_partner_hz = _target_base_hz * 1.5

	var best_harmony := 0.5
	for rel in state.relationships:
		best_harmony = maxf(best_harmony, float(rel.get("harmony", 0.5)))
	_target_harmony = clampf(best_harmony, 0.05, 1.0)

	var total_flow := 0.0
	for fl in state.energy_flows:
		if String(fl.get("state", "")) == "active":
			total_flow += float(fl.get("rate_per_sec", 0.0))
	_target_flow_energy = clampf(total_flow / 2.2, 0.0, 1.0)
	_target_volume = 0.04 if _is_paused else 0.14


func trigger_impulse_sound(new_frequency_hz: float, is_harmonic: bool) -> void:
	_chime_freq = map_sim_freq_to_audio_hz(new_frequency_hz) * (2.0 if is_harmonic else 1.42)
	_chime_env = 0.85


func trigger_insight_chime() -> void:
	_chime_freq = 528.0
	_chime_env = 1.0


static func map_sim_freq_to_audio_hz(sim_hz: float) -> float:
	var norm := clampf((sim_hz - 0.20) / 1.25, 0.0, 1.0)
	return lerpf(110.0, 246.94, norm)


func get_audio_snapshot() -> Dictionary:
	return {
		"enabled": _audio_enabled,
		"headless": _is_headless,
		"target_base_hz": snappedf(_target_base_hz, 0.1),
		"target_partner_hz": snappedf(_target_partner_hz, 0.1),
		"target_harmony": snappedf(_target_harmony, 0.01),
		"target_flow_energy": snappedf(_target_flow_energy, 0.01),
	}


func _process(delta: float) -> void:
	if _is_headless or _playback == null:
		return

	var smooth := clampf(delta * 4.5, 0.0, 1.0)
	_cur_base_hz = lerpf(_cur_base_hz, _target_base_hz, smooth)
	_cur_partner_hz = lerpf(_cur_partner_hz, _target_partner_hz, smooth)
	_cur_harmony = lerpf(_cur_harmony, _target_harmony, smooth)
	_cur_flow_energy = lerpf(_cur_flow_energy, _target_flow_energy, smooth)
	var desired_vol := _target_volume if _audio_enabled else 0.0
	_cur_volume = lerpf(_cur_volume, desired_vol, clampf(delta * 6.0, 0.0, 1.0))

	var frames_available := _playback.get_frames_available()
	if frames_available <= 0:
		return

	var inv_sr := 1.0 / SAMPLE_RATE
	var inc_a := _cur_base_hz * TAU * inv_sr
	# Bei hoher Harmonie rastet die zweite Stimme weich Richtung reiner Quinte/Oktave ein;
	# bei Dissonanz bleibt eine lebendige Schwebung hoerbar.
	var fifth_hz := _cur_base_hz * 1.5
	var blended_b := lerpf(_cur_partner_hz, fifth_hz, _cur_harmony * 0.45)
	var inc_b := blended_b * TAU * inv_sr
	var inc_fifth := fifth_hz * TAU * inv_sr
	var inc_oct := (_cur_base_hz * 2.0) * TAU * inv_sr
	var inc_lfo := 0.18 * TAU * inv_sr
	var inc_chime := _chime_freq * TAU * inv_sr
	var inc_chime2 := (_chime_freq * 1.5) * TAU * inv_sr

	var to_fill := mini(frames_available, 1024)
	for _i in range(to_fill):
		var breath := 0.78 + 0.22 * sin(_ph_lfo)
		var drone := sin(_ph_a) * 0.45 + sin(_ph_b) * 0.30
		var shimmer := (sin(_ph_fifth) * 0.16 + sin(_ph_oct) * (0.08 + _cur_flow_energy * 0.10)) * _cur_harmony
		var chime := 0.0
		if _chime_env > 0.001:
			chime = (sin(_chime_ph) * 0.65 + sin(_chime_ph2) * 0.35) * _chime_env * 0.36
			_chime_env *= 0.99982
			_chime_ph = fmod(_chime_ph + inc_chime, TAU)
			_chime_ph2 = fmod(_chime_ph2 + inc_chime2, TAU)

		var sample := clampf((drone + shimmer) * _cur_volume * breath + (chime if _audio_enabled else 0.0), -0.85, 0.85)
		_playback.push_frame(Vector2(sample, sample))

		_ph_a = fmod(_ph_a + inc_a, TAU)
		_ph_b = fmod(_ph_b + inc_b, TAU)
		_ph_fifth = fmod(_ph_fifth + inc_fifth, TAU)
		_ph_oct = fmod(_ph_oct + inc_oct, TAU)
		_ph_lfo = fmod(_ph_lfo + inc_lfo, TAU)
