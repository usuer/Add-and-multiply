extends RefCounted

const SAMPLE_RATE := 32000
const END_FADE := 0.012


static func make_streams() -> Dictionary:
	return {
		"click": _wood_click(),
		"decision": _seal_stamp(),
		"period": _turn_transition(),
		"alert": _announcement(),
		"battle": _battle_impact(),
		"battle_bow": _bow_release(),
		"battle_move": _formation_march()
	}


static func _wood_click() -> AudioStreamWAV:
	var samples := _new_signal(0.065)
	_add_resonance(samples, 0.0, 435.0, 0.18, 0.012)
	_add_resonance(samples, 0.0, 790.0, 0.11, 0.008)
	_add_resonance(samples, 0.0, 1310.0, 0.05, 0.004)
	_add_texture(samples, 0.0, Vector2(700.0, 4500.0), 0.16, 0.005, 17239)
	return _to_stream(samples, 0.24)


static func _seal_stamp() -> AudioStreamWAV:
	var samples := _new_signal(0.18)
	_add_texture(samples, 0.0, Vector2(850.0, 3800.0), 0.18, 0.019, 8147, 0.012)
	_add_resonance(samples, 0.035, 142.0, 0.22, 0.019)
	_add_resonance(samples, 0.035, 286.0, 0.13, 0.014)
	_add_resonance(samples, 0.035, 630.0, 0.055, 0.006)
	_add_texture(samples, 0.050, Vector2(980.0, 4200.0), 0.13, 0.024, 6871, 0.008)
	return _to_stream(samples, 0.29)


static func _turn_transition() -> AudioStreamWAV:
	var samples := _new_signal(0.36)
	_add_resonance(samples, 0.0, 293.66, 0.14, 0.134, 0.018)
	_add_resonance(samples, 0.0, 587.33, 0.045, 0.070, 0.014)
	_add_resonance(samples, 0.077, 440.0, 0.13, 0.123, 0.019)
	_add_resonance(samples, 0.077, 880.0, 0.034, 0.063, 0.020)
	return _to_stream(samples, 0.27)


static func _announcement() -> AudioStreamWAV:
	var samples := _new_signal(0.31)
	_add_resonance(samples, 0.0, 247.0, 0.22, 0.038, 0.009)
	_add_resonance(samples, 0.0, 494.0, 0.066, 0.024, 0.007)
	_add_resonance(samples, 0.111, 196.0, 0.20, 0.049, 0.010)
	_add_resonance(samples, 0.111, 392.0, 0.056, 0.026, 0.007)
	return _to_stream(samples, 0.30)


static func _battle_impact() -> AudioStreamWAV:
	var samples := _new_signal(0.28)
	_add_resonance(samples, 0.0, 91.0, 0.23, 0.052, 0.005)
	_add_resonance(samples, 0.003, 182.0, 0.14, 0.028)
	_add_texture(samples, 0.006, Vector2(150.0, 2550.0), 0.16, 0.021, 12851, 0.005)
	_add_resonance(samples, 0.024, 697.0, 0.10, 0.044)
	_add_resonance(samples, 0.024, 1411.0, 0.064, 0.024)
	_add_texture(samples, 0.058, Vector2(480.0, 2300.0), 0.13, 0.032, 25847, 0.012)
	return _to_stream(samples, 0.32)

static func _bow_release() -> AudioStreamWAV:
	var samples := _new_signal(0.30)
	for shot in range(3):
		var onset := float(shot) * 0.032
		_add_resonance(samples, onset, 337.0 - shot * 13.0, 0.13, 0.017)
		_add_resonance(samples, onset, 795.0 - shot * 17.0, 0.058, 0.013)
		_add_texture(samples, onset + 0.012, Vector2(940.0, 2750.0), 0.21, 0.025, 35963 + shot * 177)
	return _to_stream(samples, 0.23)

static func _formation_march() -> AudioStreamWAV:
	var samples := _new_signal(0.34)
	for step in range(3):
		var onset := float(step) * 0.073
		_add_resonance(samples, onset, 101.0 + step * 6.0, 0.12, 0.023, 0.006)
		_add_texture(samples, onset + 0.009, Vector2(180.0, 1700.0), 0.24, 0.038, 11969 + step * 719, 0.013)
	return _to_stream(samples, 0.20)


static func _new_signal(duration: float) -> PackedFloat32Array:
	var samples := PackedFloat32Array()
	samples.resize(roundi(duration * SAMPLE_RATE))
	return samples


static func _add_resonance(samples: PackedFloat32Array, onset: float, frequency: float,
		amplitude: float, decay: float, attack: float = 0.002) -> void:
	var start := roundi(onset * SAMPLE_RATE)
	var end := mini(samples.size(), start + roundi((attack + decay * 8.0) * SAMPLE_RATE))
	var falloff := exp(-1.0 / (decay * SAMPLE_RATE))
	var level := amplitude
	for index in range(start, end):
		var elapsed := float(index - start) / SAMPLE_RATE
		samples[index] += sin(TAU * frequency * elapsed) * smoothstep(0.0, attack, elapsed) * level
		level *= falloff


static func _add_texture(samples: PackedFloat32Array, onset: float, band: Vector2,
		amplitude: float, decay: float, noise_seed: int, attack: float = 0.002) -> void:
	var lower_response := 1.0 - exp(-TAU * band.x / SAMPLE_RATE)
	var upper_response := 1.0 - exp(-TAU * band.y / SAMPLE_RATE)
	var lower := 0.0
	var upper := 0.0
	var random_value := noise_seed
	var start := roundi(onset * SAMPLE_RATE)
	var end := mini(samples.size(), start + roundi((attack + decay * 8.0) * SAMPLE_RATE))
	var falloff := exp(-1.0 / (decay * SAMPLE_RATE))
	var level := amplitude
	# Two low-pass responses isolate the part of the seeded noise that fits the material.
	for index in range(start, end):
		random_value = (random_value * 1664525 + 1013904223) & 0xffffffff
		var white := float(random_value) / 2147483648.0 - 1.0
		lower += lower_response * (white - lower)
		upper += upper_response * (white - upper)
		var elapsed := float(index - start) / SAMPLE_RATE
		samples[index] += (upper - lower) * smoothstep(0.0, attack, elapsed) * level
		level *= falloff


static func _to_stream(samples: PackedFloat32Array, peak_limit: float) -> AudioStreamWAV:
	var peak := 0.0
	for value in samples:
		peak = maxf(peak, absf(value))
	var gain := peak_limit / maxf(peak, peak_limit)
	var pcm := PackedByteArray()
	pcm.resize(samples.size() * 2)
	var last_frame := samples.size() - 1
	for index in range(samples.size()):
		var fade := smoothstep(0.0, END_FADE, float(last_frame - index) / SAMPLE_RATE)
		pcm.encode_s16(index * 2, roundi(samples[index] * gain * fade * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.data = pcm
	return stream
