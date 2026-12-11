extends Node

const RATE := 11025

var engine_player: AudioStreamPlayer
var radio_player: AudioStreamPlayer
var radio_tracks: Array[AudioStreamWAV] = []
var current_station: int = 0 # 0=OFF, 1=Классика, 2=Фонк, 3=HM1, 4=HM2, 5=HM3
var radio_jammed: bool = false

var snd_static_loop: AudioStreamWAV
var snd_smack: AudioStreamWAV
var snd_wipe: AudioStreamWAV
var snd_click: AudioStreamWAV
var snd_clunk: AudioStreamWAV
var snd_grind: AudioStreamWAV
var snd_starter: AudioStreamWAV
var snd_stall: AudioStreamWAV
var snd_gulp: AudioStreamWAV
var snd_throw: AudioStreamWAV
var snd_puff: AudioStreamWAV
var snd_exhale: AudioStreamWAV
var snd_wheeze: AudioStreamWAV
var snd_heart: AudioStreamWAV
var snd_wood: AudioStreamWAV
var snd_brick: AudioStreamWAV
var snd_crash: AudioStreamWAV
var snd_alarm: AudioStreamWAV
var snd_dice: AudioStreamWAV
var snd_coin: AudioStreamWAV
var snd_pig_angry: AudioStreamWAV
var snd_swipe: AudioStreamWAV
var snd_cough: AudioStreamWAV
var snd_siren: AudioStreamWAV
var snd_shotgun: AudioStreamWAV
var snd_reload: AudioStreamWAV
var snd_explosion: AudioStreamWAV
var snd_pump: AudioStreamWAV

func _ready() -> void:
	_build_sounds()
	_build_radio_tracks()

	engine_player = AudioStreamPlayer.new()
	engine_player.stream = _make_engine_loop()
	engine_player.volume_db = -5.0
	add_child(engine_player)

	radio_player = AudioStreamPlayer.new()
	radio_player.volume_db = 1.5
	add_child(radio_player)

func _pack_wav(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size())
	for i in range(samples.size()):
		var v: int = int(clampf(samples[i], -1.0, 1.0) * 127.0)
		bytes[i] = v & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = RATE
	wav.stereo = false
	wav.data = bytes
	if loop:
		wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
		wav.loop_begin = 0
		wav.loop_end = samples.size()
	return wav

func _make_engine_loop() -> AudioStreamWAV:
	var n: int = int(RATE * 0.42)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var chug: float = 0.45 + 0.55 * pow(maxf(0.0, sin(TAU * 9.5 * t)), 1.6)
		var miss: float = 0.80 + 0.20 * sin(TAU * 2.38 * t)
		var saw: float = fmod(t * 36.0, 1.0) * 2.0 - 1.0
		var sub: float = sin(TAU * 18.5 * t)
		var rattle: float = (1.0 if fmod(t * 145.0, 1.0) < 0.25 else -0.3) * randf_range(0.4, 1.0) * 0.28
		var raw: float = (saw * 0.52 + sub * 0.48 + rattle) * chug * miss
		s[i] = clampf(raw * 1.45, -0.98, 0.98)
	return _pack_wav(s, true)

func _make_static_loop() -> AudioStreamWAV:
	var n: int = int(RATE * 0.5)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var crackle: float = 1.0 if randf() < 0.08 else 0.45
		var hum: float = sin(TAU * 60.0 * t) * 0.18 + sin(TAU * 1180.0 * t) * 0.08
		s[i] = clampf(randf_range(-0.65, 0.65) * crackle + hum, -0.95, 0.95)
	return _pack_wav(s, true)

# --- 5 ГРОМКИХ РАДИОСТАНЦИЙ ---
func _build_radio_tracks() -> void:
	radio_tracks.clear()
	radio_tracks.append(_make_classical_track())  # 1: Классика
	radio_tracks.append(_make_phonk_track())      # 2: Фонк
	radio_tracks.append(_make_hotline_track_1())  # 3: Hotline Miami 1
	radio_tracks.append(_make_hotline_track_2())  # 4: Hotline Miami 2 (Dark Arp)
	radio_tracks.append(_make_hotline_track_3())  # 5: Hotline Miami 3 (Hydrogen Pulse)

func _make_classical_track() -> AudioStreamWAV:
	var step_dur: float = 0.22
	var lead_notes: Array[float] = [
		440.0, 523.25, 659.25, 880.0,
		698.46, 523.25, 698.46, 880.0,
		587.33, 698.46, 880.0, 698.46,
		659.25, 830.61, 987.77, 830.61
	]
	var bass_notes: Array[float] = [
		110.0, 110.0, 110.0, 110.0,
		87.31, 87.31, 87.31, 87.31,
		73.42, 73.42, 73.42, 73.42,
		82.41, 82.41, 82.41, 82.41
	]
	var total_dur: float = step_dur * float(lead_notes.size())
	var n: int = int(RATE * total_dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var idx: int = mini(lead_notes.size() - 1, int(t / step_dur))
		var lt: float = fmod(t, step_dur) / step_dur
		var env: float = pow(1.0 - lt, 1.4)
		var f: float = lead_notes[idx]
		var bf: float = bass_notes[idx]
		var lead: float = (sin(TAU * f * t) * 0.55 + sin(TAU * f * 2.0 * t) * 0.30 + sin(TAU * f * 3.0 * t) * 0.15) * env
		var bass: float = (sin(TAU * bf * t) * 0.65 + (fmod(t * bf, 1.0) * 2.0 - 1.0) * 0.25) * (0.65 + 0.35 * (1.0 - lt))
		s[i] = clampf((lead * 0.62 + bass * 0.52), -0.98, 0.98)
	return _pack_wav(s, true)

func _make_phonk_track() -> AudioStreamWAV:
	var step_dur: float = 0.21
	var cowbell_notes: Array[float] = [
		587.33, 0.0, 587.33, 698.46,
		587.33, 523.25, 0.0, 440.0,
		587.33, 0.0, 698.46, 783.99,
		698.46, 587.33, 523.25, 0.0
	]
	var total_dur: float = step_dur * float(cowbell_notes.size())
	var n: int = int(RATE * total_dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var idx: int = mini(cowbell_notes.size() - 1, int(t / step_dur))
		var lt: float = fmod(t, step_dur) / step_dur
		var v: float = 0.0
		var cf: float = cowbell_notes[idx]
		if cf > 0.0:
			var c_env: float = pow(1.0 - lt, 1.8)
			var sq1: float = 1.0 if fmod(t * cf, 1.0) < 0.5 else -1.0
			var sq2: float = 1.0 if fmod(t * (cf * 1.48), 1.0) < 0.5 else -1.0
			v += (sq1 * 0.55 + sq2 * 0.45) * c_env * 0.52
		if idx in [0, 3, 6, 8, 10, 14]:
			var k_env: float = pow(1.0 - lt, 1.1)
			var kf: float = lerpf(115.0, 42.0, minf(1.0, lt * 3.5))
			v += clampf(sin(TAU * kf * t) * 2.2, -1.0, 1.0) * k_env * 0.65
		if idx == 4 or idx == 12:
			var sn_env: float = pow(1.0 - lt, 2.6)
			v += (randf_range(-1.0, 1.0) * 0.75 + sin(TAU * 190.0 * t) * 0.35) * sn_env * 0.65
		var ht: float = fmod(lt * 2.0, 1.0)
		if ht < 0.25:
			v += randf_range(-1.0, 1.0) * (1.0 - ht * 4.0) * 0.22
		s[i] = clampf(v * 1.25, -0.98, 0.98)
	return _pack_wav(s, true)

func _make_hotline_track_1() -> AudioStreamWAV:
	var step_dur: float = 0.115
	var steps: int = 32
	var bass_seq: Array[float] = [
		73.42, 73.42, 146.83, 73.42, 73.42, 73.42, 146.83, 73.42,
		58.27, 58.27, 116.54, 58.27, 58.27, 58.27, 116.54, 58.27,
		65.41, 65.41, 130.81, 65.41, 65.41, 65.41, 130.81, 65.41,
		55.00, 55.00, 110.00, 55.00, 82.41, 82.41, 110.00, 82.41
	]
	var lead_seq: Array[float] = [
		293.66, 0.0, 349.23, 0.0, 440.0, 0.0, 349.23, 329.63,
		233.08, 0.0, 293.66, 0.0, 349.23, 0.0, 293.66, 0.0,
		261.63, 0.0, 329.63, 0.0, 392.0, 0.0, 523.25, 0.0,
		440.0, 0.0, 392.0, 349.23, 329.63, 0.0, 261.63, 0.0
	]
	var total_dur: float = step_dur * float(steps)
	var n: int = int(RATE * total_dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var idx: int = mini(steps - 1, int(t / step_dur))
		var lt: float = fmod(t, step_dur) / step_dur
		var v: float = 0.0
		var bf: float = bass_seq[idx]
		var saw: float = (fmod(t * bf, 1.0) * 2.0 - 1.0) * 0.5 + (fmod(t * bf * 1.008, 1.0) * 2.0 - 1.0) * 0.5
		v += saw * (1.0 - lt * 0.45) * 0.48
		var lf: float = lead_seq[idx]
		if lf > 0.0:
			var l_saw: float = (fmod(t * lf, 1.0) * 2.0 - 1.0)
			var l_sq: float = 1.0 if fmod(t * (lf * 0.5), 1.0) < 0.5 else -1.0
			v += (l_saw * 0.6 + l_sq * 0.4) * (1.0 - lt * 0.5) * 0.42
		if idx % 4 == 0:
			var kf: float = lerpf(135.0, 44.0, minf(1.0, lt * 2.8))
			v += sin(TAU * kf * t) * pow(1.0 - lt, 1.2) * 0.65
		if idx % 8 == 4:
			v += randf_range(-1.0, 1.0) * pow(1.0 - lt, 1.6) * 0.60
		s[i] = clampf(v * 1.2, -0.98, 0.98)
	return _pack_wav(s, true)

func _make_hotline_track_2() -> AudioStreamWAV:
	# Агрессивный Dark Synthwave (в духе Carpenter Brut / Roller Mobster): быстрый 16-дольный арпеджиатор + жёсткий перегруз
	var step_dur: float = 0.105
	var steps: int = 32
	var arp_seq: Array[float] = [
		164.81, 246.94, 329.63, 493.88, 329.63, 246.94, 196.00, 293.66,
		164.81, 246.94, 329.63, 523.25, 493.88, 392.00, 329.63, 246.94,
		130.81, 196.00, 261.63, 392.00, 261.63, 196.00, 146.83, 220.00,
		146.83, 220.00, 293.66, 440.00, 392.00, 329.63, 293.66, 246.94
	]
	var bass_root: Array[float] = [82.41, 82.41, 65.41, 73.42]
	var total_dur: float = step_dur * float(steps)
	var n: int = int(RATE * total_dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var idx: int = mini(steps - 1, int(t / step_dur))
		var lt: float = fmod(t, step_dur) / step_dur
		var v: float = 0.0

		# Жёсткий перегруженный синт-бас на октаву ниже
		var br: float = bass_root[idx / 8]
		var b_wave: float = (fmod(t * br, 1.0) * 2.0 - 1.0) + (1.0 if fmod(t * br * 0.5, 1.0) < 0.5 else -1.0) * 0.6
		v += clampf(b_wave * 1.4, -1.0, 1.0) * (1.0 - lt * 0.35) * 0.42

		# Быстрое кислотное арпеджио
		var af: float = arp_seq[idx]
		var a1: float = fmod(t * af, 1.0) * 2.0 - 1.0
		var a2: float = fmod(t * af * 1.012, 1.0) * 2.0 - 1.0
		v += (a1 + a2) * 0.32 * pow(1.0 - lt, 0.9)

		# Мощный 4/4 кик и гейт-снэр
		if idx % 4 == 0:
			var kf: float = lerpf(150.0, 42.0, minf(1.0, lt * 3.0))
			v += sin(TAU * kf * t) * pow(1.0 - lt, 1.1) * 0.72
		if idx % 8 == 4:
			v += (randf_range(-1.0, 1.0) * 0.8 + sin(TAU * 220.0 * t) * 0.3) * pow(1.0 - lt, 1.4) * 0.65

		s[i] = clampf(v * 1.25, -0.98, 0.98)
	return _pack_wav(s, true)

func _make_hotline_track_3() -> AudioStreamWAV:
	# Гипнотический M|O|O|N — Hydrogen / Paris стиль: тяжёлый пульсирующий синт-хук + плотный бит
	var step_dur: float = 0.125
	var steps: int = 32
	var hook_seq: Array[float] = [
		110.0, 110.0, 0.0, 110.0, 130.81, 0.0, 146.83, 0.0,
		110.0, 110.0, 0.0, 164.81, 146.83, 0.0, 130.81, 0.0,
		98.0,  98.0,  0.0, 98.0,  110.0,  0.0, 130.81, 0.0,
		87.31, 87.31, 0.0, 130.81, 110.0, 0.0, 98.0,   0.0
	]
	var total_dur: float = step_dur * float(steps)
	var n: int = int(RATE * total_dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var idx: int = mini(steps - 1, int(t / step_dur))
		var lt: float = fmod(t, step_dur) / step_dur
		var v: float = 0.0

		# Глубокий пульсирующий синт-хук (квадрат + пила + октава вверх)
		var hf: float = hook_seq[idx]
		if hf > 0.0:
			var sq: float = 1.0 if fmod(t * hf, 1.0) < 0.45 else -1.0
			var sw: float = fmod(t * hf * 2.0, 1.0) * 2.0 - 1.0
			var env: float = pow(1.0 - lt, 0.75)
			v += clampf((sq * 0.65 + sw * 0.45) * 1.4, -1.0, 1.0) * env * 0.56

		# Высокий кислотный отзвук на слабых долях
		if idx % 4 == 2:
			var hi: float = 440.0 if idx < 16 else 392.0
			v += sin(TAU * hi * t) * pow(1.0 - lt, 2.0) * 0.25

		# Плотный кик (на 0, 4, 8...) + клэп/снэр (на 4, 12...) + открытый хэт на 2, 6...
		if idx % 4 == 0:
			var kf: float = lerpf(130.0, 40.0, minf(1.0, lt * 3.2))
			v += sin(TAU * kf * t) * pow(1.0 - lt, 1.2) * 0.75
		if idx % 8 == 4:
			v += randf_range(-1.0, 1.0) * pow(1.0 - lt, 1.7) * 0.62
		if idx % 4 == 2:
			v += randf_range(-1.0, 1.0) * pow(1.0 - lt, 2.8) * 0.25

		s[i] = clampf(v * 1.22, -0.98, 0.98)
	return _pack_wav(s, true)

func set_radio(station: int) -> void:
	current_station = clampi(station, 0, 5)
	radio_jammed = false
	_apply_radio_state()

func set_radio_jammed(jammed: bool) -> void:
	radio_jammed = jammed
	_apply_radio_state()

func _apply_radio_state() -> void:
	if current_station == 0 or not GameState.sound_enabled:
		if radio_player.playing:
			radio_player.stop()
		return
	if radio_jammed:
		radio_player.stream = snd_static_loop
		radio_player.volume_db = -2.0
		radio_player.play()
	else:
		radio_player.stream = radio_tracks[current_station - 1]
		radio_player.volume_db = 1.5
		radio_player.play()

func _build_sounds() -> void:
	snd_static_loop = _make_static_loop()
	snd_smack = _tone(145.0, 48.0, 0.14, "noise_thud", 0.92)
	snd_wipe = _noise_burst(0.10, 0.0, 0.22)
	snd_click = _tone(520.0, 260.0, 0.04, "square", 0.5)
	snd_clunk = _metallic_clunk()
	snd_grind = _noise_burst(0.28, 95.0, 0.75)
	snd_starter = _starter_crank()
	snd_stall = _tone(130.0, 38.0, 0.35, "saw", 0.65)
	snd_gulp = _gulp_sound()
	snd_throw = _tone(380.0, 140.0, 0.22, "noise_sweep", 0.55)
	snd_puff = _noise_burst(0.16, 0.0, 0.35)
	snd_exhale = _noise_burst(0.45, 0.0, 0.48)
	snd_wheeze = _wheeze_sound()
	snd_heart = _heartbeat_sound()
	snd_wood = _tone(160.0, 68.0, 0.16, "noise_thud", 0.8)
	snd_brick = _tone(110.0, 42.0, 0.14, "noise_thud", 0.85)
	snd_crash = _noise_burst(0.55, 55.0, 0.95)
	snd_alarm = _alarm_sound()
	snd_dice = _dice_sound()
	snd_coin = _tone(1280.0, 1760.0, 0.11, "square", 0.42)
	snd_pig_angry = _tone(190.0, 85.0, 0.42, "saw", 0.85)
	snd_swipe = _tone(340.0, 680.0, 0.07, "sine", 0.45)
	snd_cough = _cough_sound()
	snd_siren = _siren_sound()
	snd_shotgun = _shotgun_sound()
	snd_reload = _reload_sound()
	snd_explosion = _explosion_sound()
	snd_pump = _pump_sound()

func _tone(f1: float, f2: float, dur: float, mode: String, amp: float) -> AudioStreamWAV:
	var n: int = int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var k: float = float(i) / float(max(1, n - 1))
		var freq: float = lerpf(f1, f2, k)
		phase += freq / float(RATE)
		var env: float = 1.0 - k
		var val: float = 0.0
		match mode:
			"square": val = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
			"saw": val = fmod(phase, 1.0) * 2.0 - 1.0
			"noise_sweep": val = randf_range(-1.0, 1.0) * sin(k * PI)
			"noise_thud": val = (sin(TAU * phase) * 0.7 + randf_range(-0.5, 0.5))
			_: val = sin(TAU * phase)
		s[i] = val * env * amp
	return _pack_wav(s)

func _metallic_clunk() -> AudioStreamWAV:
	var n: int = int(RATE * 0.09)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var k: float = float(i) / float(n)
		var t: float = float(i) / float(RATE)
		var env: float = pow(1.0 - k, 2.2)
		var v: float = sin(TAU * 240.0 * t) * 0.5 + sin(TAU * 890.0 * t) * 0.35 + randf_range(-0.4, 0.4)
		s[i] = v * env * 0.75
	return _pack_wav(s)

func _noise_burst(dur: float, tone_hz: float, amp: float) -> AudioStreamWAV:
	var n: int = int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var k: float = float(i) / float(n)
		var t: float = float(i) / float(RATE)
		var env: float = sin(k * PI) if tone_hz == 0.0 else (1.0 - k)
		var v: float = randf_range(-1.0, 1.0) * 0.7
		if tone_hz > 0.0:
			v += (1.0 if fmod(t * tone_hz, 1.0) < 0.5 else -1.0) * 0.45
		s[i] = v * env * amp
	return _pack_wav(s)

func _starter_crank() -> AudioStreamWAV:
	var n: int = int(RATE * 0.52)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var pulse: float = 0.5 + 0.5 * sin(TAU * 7.5 * t)
		var crank: float = fmod(t * (75.0 + pulse * 35.0), 1.0) * 2.0 - 1.0
		s[i] = (crank * 0.6 + randf_range(-0.25, 0.25)) * (0.35 + 0.65 * pulse) * 0.65
	return _pack_wav(s)

func _gulp_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.28)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var k: float = float(i) / float(n)
		var sub: float = fmod(k * 2.0, 1.0)
		var freq: float = lerpf(210.0, 440.0, sub)
		phase += freq / float(RATE)
		s[i] = sin(TAU * phase) * sin(sub * PI) * 0.65
	return _pack_wav(s)

func _wheeze_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.45)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var k: float = float(i) / float(n)
		var t: float = float(i) / float(RATE)
		var env: float = sin(k * PI)
		var rasp: float = sin(TAU * (310.0 + sin(t * 28.0) * 45.0) * t)
		var air: float = randf_range(-1.0, 1.0) * 0.55
		s[i] = (rasp * 0.45 + air) * env * 0.55
	return _pack_wav(s)

func _heartbeat_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.22)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var v: float = 0.0
		if t < 0.07:
			v = sin(TAU * 58.0 * t) * sin((t / 0.07) * PI)
		elif t > 0.11 and t < 0.19:
			var dt: float = t - 0.11
			v = sin(TAU * 48.0 * dt) * sin((dt / 0.08) * PI) * 0.75
		s[i] = v * 0.85
	return _pack_wav(s)

func _alarm_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.36)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var ring: float = 1.0 if fmod(t * 16.0, 1.0) < 0.5 else 0.0
		var bell: float = sin(TAU * 1350.0 * t) * 0.5 + sin(TAU * 2120.0 * t) * 0.35
		s[i] = bell * ring * 0.65
	return _pack_wav(s)

func _dice_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.24)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var hit: float = 1.0 if fmod(t * 24.0, 1.0) < 0.25 else 0.0
		s[i] = (sin(TAU * 480.0 * t) * 0.4 + randf_range(-0.6, 0.6)) * hit * 0.6
	return _pack_wav(s)

func update_engine(rpm: float, running: bool) -> void:
	if not GameState.sound_enabled or not running:
		if engine_player.playing:
			engine_player.stop()
		return
	if not engine_player.playing:
		engine_player.play()
	engine_player.pitch_scale = lerpf(0.72, 2.25, clampf(rpm, 0.0, 1.0))
	engine_player.volume_db = lerpf(-6.5, -1.0, clampf(rpm, 0.0, 1.0))

func play(stream: AudioStreamWAV, vol_db: float = -6.0, pitch: float = 1.0) -> void:
	if not GameState.sound_enabled or stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = vol_db
	p.pitch_scale = pitch
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()
func _cough_sound() -> AudioStreamWAV:
	# Реалистичный надрывный кашель курильщика (3 толчка + резонанс горла + хриплый вдох)
	var dur: float = 0.86
	var n: int = int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	var lp: float = 0.0
	var bp: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var env: float = 0.0
		var pitch: float = 125.0
		if t >= 0.02 and t < 0.19:
			var k: float = (t - 0.02) / 0.17
			env = pow(sin(k * PI), 0.55) * (1.0 - k * 0.35)
			pitch = lerpf(145.0, 95.0, k)
		elif t >= 0.25 and t < 0.44:
			var k: float = (t - 0.25) / 0.19
			env = pow(sin(k * PI), 0.5) * 1.05
			pitch = lerpf(138.0, 88.0, k)
		elif t >= 0.50 and t < 0.72:
			var k: float = (t - 0.50) / 0.22
			env = pow(sin(k * PI), 0.45) * 1.15
			pitch = lerpf(128.0, 76.0, k)
		elif t >= 0.74 and t < 0.85:
			# Короткий хриплый вдох после приступа
			var k: float = (t - 0.74) / 0.11
			env = sin(k * PI) * 0.28
			pitch = 320.0

		var noise: float = randf_range(-1.0, 1.0)
		# Полосовой фильтр (эмуляция резонанса груди и горла ~650 Гц)
		var f: float = 0.36 if t < 0.73 else 0.58
		lp += f * bp
		var hp: float = noise - lp - 0.48 * bp
		bp += f * hp

		var glottal: float = (1.0 if fmod(t * pitch, 1.0) < 0.32 else -0.5) * 0.42
		var chest: float = sin(TAU * (pitch * 0.85) * t) * 0.45
		var raw: float = (bp * 1.35 + glottal * 0.45 + chest * 0.55) if t < 0.73 else (bp * 1.1 + hp * 0.4)
		s[i] = clampf(raw * env * 1.15, -0.98, 0.98)
	return _pack_wav(s)

func _pump_sound() -> AudioStreamWAV:
	# Чёткий помповый «чик-чак» при передёргивании цевья
	var dur: float = 0.28
	var n: int = int(RATE * dur)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var v: float = 0.0
		if t < 0.09:
			var k: float = t / 0.09
			var e: float = pow(1.0 - k, 1.6)
			v = (randf_range(-0.8, 0.8) * 0.65 + sin(TAU * 1650.0 * t) * 0.35 + sin(TAU * 310.0 * t) * 0.45) * e
		elif t >= 0.14 and t < 0.26:
			var k: float = (t - 0.14) / 0.12
			var e: float = pow(1.0 - k, 1.4)
			v = (randf_range(-0.7, 0.7) * 0.55 + sin(TAU * 1180.0 * t) * 0.35 + sin(TAU * 210.0 * t) * 0.65) * e
		s[i] = clampf(v * 1.1, -0.98, 0.98)
	return _pack_wav(s)

func _siren_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.72)
	var s := PackedFloat32Array()
	s.resize(n)
	var phase: float = 0.0
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var freq: float = lerpf(640.0, 980.0, 0.5 + 0.5 * sin(TAU * 1.6 * t))
		phase += freq / float(RATE)
		var sq: float = 1.0 if fmod(phase, 1.0) < 0.5 else -1.0
		s[i] = sq * 0.42
	return _pack_wav(s)

func _shotgun_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.48)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var k: float = float(i) / float(n)
		var t: float = float(i) / float(RATE)
		var punch: float = sin(TAU * lerpf(180.0, 38.0, minf(1.0, k * 4.0)) * t) * pow(1.0 - k, 1.5)
		var blast: float = randf_range(-1.0, 1.0) * pow(1.0 - k, 1.9)
		s[i] = clampf((punch * 0.75 + blast * 0.95) * 1.35, -0.98, 0.98)
	return _pack_wav(s)

func _reload_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.22)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var t: float = float(i) / float(RATE)
		var v: float = 0.0
		if t < 0.07:
			v = (sin(TAU * 620.0 * t) * 0.5 + randf_range(-0.5, 0.5)) * (1.0 - t / 0.07)
		elif t > 0.12:
			var dt: float = (t - 0.12) / 0.10
			v = (sin(TAU * 340.0 * t) * 0.6 + randf_range(-0.4, 0.4)) * (1.0 - dt)
		s[i] = clampf(v * 0.85, -0.98, 0.98)
	return _pack_wav(s)

func _explosion_sound() -> AudioStreamWAV:
	var n: int = int(RATE * 0.95)
	var s := PackedFloat32Array()
	s.resize(n)
	for i in range(n):
		var k: float = float(i) / float(n)
		var t: float = float(i) / float(RATE)
		var sub: float = sin(TAU * lerpf(92.0, 26.0, k) * t) * pow(1.0 - k, 1.1)
		var roar: float = randf_range(-1.0, 1.0) * pow(1.0 - k, 1.35)
		s[i] = clampf((sub * 0.85 + roar * 0.80) * 1.4, -0.98, 0.98)
	return _pack_wav(s)