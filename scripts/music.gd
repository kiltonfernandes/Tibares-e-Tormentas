extends Node
## Contos de Malpetrim • OST original em estéreo + efeitos PCM.
## Os instrumentos, as ondas do cais e a percussão foram sintetizados para o jogo.
## Os laços e o formato PCM sem compressão estão definidos nos arquivos .import.

const SONGS := {
	"menu": preload("res://assets/sound/menu.ogg"),
	"tavern": preload("res://assets/sound/tavern.ogg"),
	"port": preload("res://assets/sound/port.ogg"),
	"market": preload("res://assets/sound/market.ogg"),
	"battle": preload("res://assets/sound/battle.ogg"),
	"boss": preload("res://assets/sound/boss.ogg"),
	"victory": preload("res://assets/sound/victory.ogg"),
	"defeat": preload("res://assets/sound/defeat.ogg")
}
const BANK: AudioStreamWAV = preload("res://assets/sound/foley.wav")
# Limites de cada efeito em bytes. Banco mono PCM 16 bits, 24 kHz.
const CLIPS := {
	"cursor": Vector2i(0,5904),
	"ok": Vector2i(5904,19824),
	"back": Vector2i(19824,32304),
	"dice": Vector2i(32304,73584),
	"coin": Vector2i(73584,96144),
	"move": Vector2i(96144,112464),
	"hit": Vector2i(112464,129744),
	"miss": Vector2i(129744,143664),
	"heavy": Vector2i(143664,175824),
	"thrust": Vector2i(175824,197424),
	"sneak": Vector2i(197424,219504),
	"magic": Vector2i(219504,251184),
	"area": Vector2i(251184,290064),
	"heal": Vector2i(290064,334128),
	"guard": Vector2i(334128,360528),
	"push": Vector2i(360528,382128),
	"slow": Vector2i(382128,422832),
	"drain": Vector2i(422832,448752),
	"stun": Vector2i(448752,483792),
	"trap": Vector2i(483792,502032),
	"warning": Vector2i(502032,539472),
	"summon": Vector2i(539472,588192),
	"fire": Vector2i(588192,625632),
	"frost": Vector2i(625632,657312),
	"shield": Vector2i(657312,685152),
	"poison": Vector2i(685152,707712),
}
const FADE_SECONDS := 0.72
const MUSIC_GAIN := 0.56
const EFFECT_GAIN := 0.72
var _decks: Array[AudioStreamPlayer] = []
var _voices: Array[AudioStreamPlayer] = []
var _samples: Dictionary = {}
var _music_level := 0.72
var _fx_level := 0.85
var _current := 0
var _voice := 0
var _last_fx_frame: Dictionary = {}
var _track := ""
var _fade := 1.0
var _prior_level := 0.0

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i in 2:
		_decks.append(_player())
	for i in 8:
		_voices.append(_player())
	var pcm := BANK.data
	if BANK.format != AudioStreamWAV.FORMAT_16_BITS or BANK.stereo or pcm.size() != CLIPS.poison.y:
		push_error("Banco de áudio inválido. Confira o modo PCM em foley.wav.import.")
		return
	for key in CLIPS:
		var span: Vector2i = CLIPS[key]
		var sample := AudioStreamWAV.new()
		sample.format = AudioStreamWAV.FORMAT_16_BITS
		sample.mix_rate = BANK.mix_rate
		sample.data = pcm.slice(span.x, span.y)
		_samples[key] = sample
	set_process(false)
	if not _track.is_empty():
		var pending := _track
		_track = ""
		theme(pending)

func _player() -> AudioStreamPlayer:
	var p := AudioStreamPlayer.new()
	p.volume_db = -80.0
	add_child(p)
	return p

func theme(key: String) -> void:
	if key == _track:
		return
	if not SONGS.has(key) and not key.is_empty():
		return
	_track = key
	if _decks.is_empty() or DisplayServer.get_name()=="headless":
		return
	# Evita interromper o tema mais alto durante uma troca rápida de telas.
	if _fade < 0.5 and _decks[1 - _current].playing:
		_current = 1 - _current
		_prior_level *= cos(_fade * PI * 0.5)
	else:
		_prior_level = sin(_fade * PI * 0.5)
	_current = 1 - _current
	_fade = 0.0
	var active := _decks[_current]
	active.stop()
	if not key.is_empty():
		active.stream = SONGS[key]
		active.volume_db = -80.0
		active.play()
	set_process(true)
	_balance()

func _process(delta: float) -> void:
	_fade = minf(1.0, _fade + delta / FADE_SECONDS)
	_balance()
	if _fade >= 1.0:
		_decks[1 - _current].stop()
		set_process(false)

func _balance() -> void:
	var angle := _fade * PI * 0.5
	var gain := _music_level * MUSIC_GAIN
	_decks[_current].volume_db = _db(gain * sin(angle))
	_decks[1 - _current].volume_db = _db(gain * cos(angle) * _prior_level)

func _db(gain: float) -> float:
	return linear_to_db(maxf(0.0001, gain))

func volumes(music: float, fx: float) -> void:
	_music_level = clampf(music, 0.0, 1.0)
	_fx_level = clampf(fx, 0.0, 1.0)
	if not _decks.is_empty():
		_balance()
	for p in _voices:
		p.volume_db = _db(_fx_level * EFFECT_GAIN)

func sfx(key: String) -> void:
	if not _samples.has(key) or _fx_level <= 0.0 or DisplayServer.get_name()=="headless":
		return
	# Efeitos em área podem atingir vários alvos no mesmo quadro.
	var frame := Engine.get_process_frames()
	if _last_fx_frame.get(key,-1) == frame:
		return
	_last_fx_frame[key] = frame
	var p := _voices[_voice]
	_voice = (_voice + 1) % _voices.size()
	p.stream = _samples[key]
	p.volume_db = _db(_fx_level * EFFECT_GAIN)
	# A pequena variação do timbre é independente da semente da partida.
	p.pitch_scale = 1.0 + 0.018 * ((_voice % 5) - 2) if key in ["move", "hit", "dice", "coin"] else 1.0
	p.play()

func silence() -> void:
	set_process(false)
	for player in _decks + _voices:
		player.stop()
		player.stream = null
