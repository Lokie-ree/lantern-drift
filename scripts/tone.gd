extends RefCounted
## Builds placeholder sounds in code, so the graybox needs no audio files.
## An AudioStreamWAV is just raw samples: we compute a sine wave, scale it to 16-bit
## integers, and pack them into a PackedByteArray. Load with preload() and call the static funcs.

## Samples per second. 22050 is plenty for simple tones and keeps generation fast.
const MIX_RATE: int = 22050
## Fade-in at the start of a blip (seconds), so it doesn't click.
const ATTACK: float = 0.005


## How much the blip has faded by its last sample (e^-3 ≈ 5% of full loudness).
const FADE_EXPONENT: float = 3.0


## A short sound whose pitch slides from freq_start to freq_end (Hz) and fades out over
## `seconds`. Adds a soft octave overtone for warmth.
static func blip(freq_start: float, freq_end: float, seconds: float) -> AudioStreamWAV:
	var decay: float = FADE_EXPONENT / seconds
	var count: int = int(seconds * MIX_RATE)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase: float = 0.0
	for i in count:
		var t: float = float(i) / MIX_RATE
		phase += TAU * lerpf(freq_start, freq_end, t / seconds) / MIX_RATE
		var envelope: float = minf(t / ATTACK, 1.0) * exp(-decay * t)
		var sample: float = (0.8 * sin(phase) + 0.2 * sin(phase * 2.0)) * envelope
		data.encode_s16(i * 2, int(clampf(sample, -1.0, 1.0) * 32767.0))
	return _make_stream(data, false)


## A seamless looping hum. MIX_RATE / freq should be a whole number (e.g. 105 Hz) so the
## loop point lands exactly at the end of a wave cycle and doesn't click.
static func hum(freq: float, cycles: int) -> AudioStreamWAV:
	var per_cycle: int = roundi(MIX_RATE / freq)
	var count: int = per_cycle * cycles
	var data := PackedByteArray()
	data.resize(count * 2)
	for i in count:
		var phase: float = TAU * float(i % per_cycle) / per_cycle
		var sample: float = 0.7 * sin(phase) + 0.2 * sin(phase * 2.0) + 0.1 * sin(phase * 3.0)
		data.encode_s16(i * 2, int(sample * 32767.0))
	return _make_stream(data, true)


## A seamless looping "rush" of soft noise, like distant moving water or air.
## smoothing (0..1): higher = darker, lower-pitched noise. The loop crossfades its ends so it doesn't click.
static func rush(seconds: float, smoothing: float) -> AudioStreamWAV:
	var count: int = int(seconds * MIX_RATE)
	var raw := PackedFloat32Array()
	raw.resize(count)
	var rng := RandomNumberGenerator.new()
	rng.seed = 7  # same sound every run
	var value: float = 0.0
	var peak: float = 0.0001
	for i in count:
		# One-pole low-pass filter: each sample moves part of the way toward fresh random noise.
		value = lerpf(rng.randf_range(-1.0, 1.0), value, smoothing)
		raw[i] = value
		peak = maxf(peak, absf(value))
	var fade: int = int(0.1 * MIX_RATE)  # crossfade the last 0.1 s into the first
	var data := PackedByteArray()
	data.resize((count - fade) * 2)
	for i in count - fade:
		var sample: float = raw[i]
		if i < fade:
			var t: float = float(i) / fade
			sample = lerpf(raw[count - fade + i], sample, t)
		data.encode_s16(i * 2, int(sample / peak * 0.9 * 32767.0))
	return _make_stream(data, true)


static func _make_stream(data: PackedByteArray, looping: bool) -> AudioStreamWAV:
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = MIX_RATE
	stream.stereo = false
	stream.data = data
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_begin = 0
		stream.loop_end = data.size() / 2
	return stream
