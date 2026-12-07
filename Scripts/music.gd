extends Node

const DEATH_SOUNDS: Array[AudioStream] = [
	preload("res://assets/Sounds/nove_zvuky/enemy_death_01.wav"),
	preload("res://assets/Sounds/nove_zvuky/enemy_death_02.wav"),
]
const TANK_DEATH_SOUND: AudioStream = preload("res://assets/Sounds/nove_zvuky/robot_destroy_03.wav")
const ROUND_START_SOUND: AudioStream = preload("res://assets/Sounds/round_start.wav")
const UI_ERROR_SOUND: AudioStream = preload("res://assets/Sounds/nove_zvuky/ui_error_01.wav")
const EXPLOSION_SOUNDS: Array[AudioStream] = [
	preload("res://assets/Sounds/nove_zvuky/building_explosion_01.wav"),
	preload("res://assets/Sounds/nove_zvuky/building_explosion_02.wav"),
	preload("res://assets/Sounds/nove_zvuky/building_explosion_03.wav"),
]

@onready var player: AudioStreamPlayer = $lobby_music

var _death_player: AudioStreamPlayer
var _sfx_player: AudioStreamPlayer
var _explosion_player: AudioStreamPlayer

var _kill_streak: int = 0
var _last_kill_time_ms: int = 0
var _music_tween: Tween = null

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS

	_death_player = AudioStreamPlayer.new()
	_death_player.max_polyphony = 6
	_death_player.volume_db = -6.0
	add_child(_death_player)

	_sfx_player = AudioStreamPlayer.new()
	_sfx_player.max_polyphony = 6
	_sfx_player.volume_db = -3.0
	add_child(_sfx_player)

	_explosion_player = AudioStreamPlayer.new()
	_explosion_player.max_polyphony = 4
	_explosion_player.volume_db = 4.0
	add_child(_explosion_player)

func play_music(nova_hudba: AudioStream) -> void:
	# Pokud už stejná skladba hraje, nerestartuje se od začátku
	if player.stream == nova_hudba and player.playing:
		return
	player.stream = nova_hudba
	player.volume_db = 0.0
	player.pitch_scale = 1.0
	player.play()

func stop_music() -> void:
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()
	player.stop()

func play_click() -> void:
	$ClickPlayer.pitch_scale = 1.0
	$ClickPlayer.play()

func play_click_pitched(pitch: float = 1.0) -> void:
	$ClickPlayer.pitch_scale = pitch
	$ClickPlayer.play()

func play_build() -> void:
	$BuildSound.pitch_scale = randf_range(0.96, 1.06)
	$BuildSound.play()

func play_enemy_death(enemy_type: String = "lvl1") -> void:
	var now_ms := Time.get_ticks_msec()
	if now_ms - _last_kill_time_ms <= 800:
		_kill_streak = mini(_kill_streak + 1, 8)
	else:
		_kill_streak = 0
	_last_kill_time_ms = now_ms

	if enemy_type == "lvl3":
		_death_player.stream = TANK_DEATH_SOUND
		_death_player.pitch_scale = clampf(0.92 + _kill_streak * 0.04, 0.92, 1.25)
	else:
		_death_player.stream = DEATH_SOUNDS[randi() % DEATH_SOUNDS.size()]
		_death_player.pitch_scale = clampf(1.0 + _kill_streak * 0.06, 1.0, 1.45)
	_death_player.play()

func play_round_start() -> void:
	_sfx_player.stream = ROUND_START_SOUND
	_sfx_player.pitch_scale = 1.0
	_sfx_player.play()

func play_wave_clear() -> void:
	_sfx_player.stream = ROUND_START_SOUND
	_sfx_player.pitch_scale = 1.25
	_sfx_player.play()

func play_ui_error() -> void:
	_sfx_player.stream = UI_ERROR_SOUND
	_sfx_player.pitch_scale = randf_range(0.95, 1.05)
	_sfx_player.play()

func play_building_explosion() -> void:
	_explosion_player.stream = EXPLOSION_SOUNDS[randi() % EXPLOSION_SOUNDS.size()]
	_explosion_player.pitch_scale = randf_range(0.92, 1.08)
	_explosion_player.play()

func set_combat_intensity(active: bool, health: int = 5) -> void:
	if not is_instance_valid(player):
		return
	if _music_tween and _music_tween.is_valid():
		_music_tween.kill()
	var target_vol := 0.0 if active else -8.0
	var target_pitch := 1.04 if (active and health <= 1) else 1.0
	_music_tween = create_tween()
	_music_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_music_tween.set_parallel(true)
	_music_tween.tween_property(player, "volume_db", target_vol, 0.45)
	_music_tween.tween_property(player, "pitch_scale", target_pitch, 0.45)

func play_death(enemy_type: String = "lvl1") -> void:
	play_enemy_death(enemy_type)

func play_error() -> void:
	play_ui_error()
