extends Node2D

const VYBUCH = preload("res://Scenes/vybuch_budovy.tscn")
var LVL1: PackedScene = preload("res://Scenes/enemyLVL1.tscn")
var LVL2: PackedScene = preload("res://Scenes/enemyLVL2.tscn")
var LVL3: PackedScene = preload("res://Scenes/enemyLVL3.tscn")
var path_script: Script = preload("res://Scripts/path_follow_2d.gd")

@export var play_idle: Texture2D = preload("res://assets/GUI/gameUI/game_start_idle.png")
@export var play_hover: Texture2D = preload("res://assets/GUI/gameUI/game_start_hover.png")
@export var pause_idle: Texture2D = preload("res://assets/GUI/gameUI/game_pause_idle.png")
@export var pause_hover: Texture2D = preload("res://assets/GUI/gameUI/game_pause_hover.png")

@export_group("Balanc Levelů")
@export var starting_gold: int = 250
@export var gold_per_level: int = 25
@export var hp_scale_per_level: float = 0.13
@export var count_scale_per_level: float = 0.10


var current_wave: int = 1
var wave_total_enemies: int = 0
var MAX_WAVES = 8

var wave_running: bool = false
var is_paused: bool = false
var is_spawning: bool = false

var _mapa_base_pos: Vector2 = Vector2.ZERO
var _shake_tween: Tween = null
var _last_music_health: int = 5

func get_max_waves() -> int:
	return clampi(2 + Global.level, 3, 8)
	
func _ready() -> void:
	Music.stop_music()
	Music.play_music(preload("res://assets/Sounds/game_loop.wav"))
	
	# Odstraníme z paměti všechny levely kromě aktuálně hraného (Level1..Level10)
	for i in range(1, 11):
		var lvl_node = get_node_or_null("Level" + str(i))
		if lvl_node and i != Global.level:
			lvl_node.queue_free()
	
	Global.gold = starting_gold if Global.is_endless else starting_gold + (Global.level - 1) * 75
	current_wave = 1
	Global.enemyCount = 0
	Global.enemiesSpawned = 0
	Global.enemiesKilled = 0
	Global.gold = starting_gold + (Global.level - 1) * 75
	_last_music_health = Global.health

	var mapa = _get_active_level_root().get_node_or_null("mapa")
	if mapa:
		_mapa_base_pos = mapa.position

	$main_ui.sync_initial_state()
	$main_ui.update_wave_counter(current_wave, MAX_WAVES)
	Music.set_combat_intensity(false, Global.health)
	Global.gold = starting_gold + (Global.level - 1) * gold_per_level
	Global.reset_turret_stats()
	
	$waveButton.process_mode = Node.PROCESS_MODE_ALWAYS
	$waveButton.disabled = false
	_update_wave_button()
	
	Global.max_health = 5
	Global.health = 5

func _get_active_level_root() -> Node:
	var lvl_node = get_node_or_null("Level" + str(Global.level))
	return lvl_node if lvl_node != null else self

func _process(_delta: float) -> void:
	$main_ui/ColorRect/enemiesLeftIcon/enemiesLeft.text = "1".repeat(maxi(0, wave_total_enemies - Global.enemiesKilled))
	$main_ui/ColorRect/gold.text = str(Global.gold)
	$main_ui/ColorRect/HealthBar/HP.text = str(Global.health) + " / 5"

	if wave_running and not is_paused and Global.health != _last_music_health:
		_last_music_health = Global.health
		Music.set_combat_intensity(true, Global.health)

	# Kontrola konce aktuální vlny
	if wave_running and not is_spawning and Global.enemyCount <= 0:
		wave_running = false
		is_paused = false
		get_tree().paused = false
		wave_total_enemies = 0
		Global.enemiesKilled = 0

		$main_ui.show_wave_banner("WAVE %d CLEARED!" % current_wave, "", Color(1.0, 0.85, 0.2))
		Music.play_wave_clear()
		Music.set_combat_intensity(false, Global.health)
		
		if Global.is_endless or current_wave < get_max_waves():
			current_wave += 1
			$main_ui.update_wave_counter(current_wave,MAX_WAVES)
			Global.wave = current_wave
			_update_wave_button()
		else:
			$waveButton.disabled = true
			_update_wave_button()
			if has_node("end_menu") and Global.health > 0:
				$end_menu.visible = true

	# Restart celé scény main.tscn pro NEXT i RETRY
	if Global.nextBtnPressed == true:
		$end_menu.visible = false
		Global.nextBtnPressed = false
		get_tree().paused = false
		get_tree().reload_current_scene()

	var lvl_root = _get_active_level_root()
	for i in range(1, 6):
		if Global.health <= (i - 1):
			var budova = lvl_root.get_node_or_null("mapa/foreground/budova" + str(i))
			if budova:
				znic(budova)

func znic(budova) -> void:
	if not budova.visible or budova.scale != Vector2.ONE:
		return

	Music.play_building_explosion()
	var vybuch = VYBUCH.instantiate()
	vybuch.global_position = budova.global_position
	vybuch.z_index = 10
	add_child(vybuch)
	vybuch.emitting = true
	for jiskry in vybuch.get_children():
		if jiskry is CPUParticles2D:
			jiskry.emitting = true
	vybuch.finished.connect(vybuch.queue_free)

	var tween = create_tween()
	budova.modulate = Color(5.0, 2.0, 3.0)
	tween.tween_property(budova, "scale", Vector2(1.25, 1.25), 0.06)
	tween.tween_property(budova, "scale", Vector2.ZERO, 0.25)
	tween.parallel().tween_property(budova, "modulate", Color(1, 1, 1, 0), 0.25)
	tween.tween_callback(func(): budova.visible = false)

	shake_screen(8.0, 0.20)

func shake_screen(intensity: float = 4.0, duration: float = 0.12) -> void:
	var mapa = _get_active_level_root().get_node_or_null("mapa")
	if not mapa:
		return
	if _shake_tween and _shake_tween.is_valid():
		_shake_tween.kill()
	var step_time: float = duration / 4.0
	_shake_tween = create_tween()
	_shake_tween.tween_property(mapa, "position", _mapa_base_pos + Vector2(intensity, -intensity * 0.75), step_time)
	_shake_tween.tween_property(mapa, "position", _mapa_base_pos + Vector2(-intensity, intensity * 0.75), step_time)
	_shake_tween.tween_property(mapa, "position", _mapa_base_pos + Vector2(intensity * 0.6, intensity * 0.5), step_time)
	_shake_tween.tween_property(mapa, "position", _mapa_base_pos, step_time)

func wait(time: float) -> void:
	await get_tree().create_timer(time, false).timeout

func spawn(lvl: PackedScene) -> void:
	var path2d = _get_active_level_root().get_node_or_null("Path2D")
	if not path2d or not lvl:
		return
		
	Global.enemyCount += 1
	Global.enemiesSpawned += 1
	
	var new_path_follow = PathFollow2D.new()
	new_path_follow.set_script(path_script)
	
	var new_enemy = lvl.instantiate()
	var hp_mult: float = 1.0 if Global.is_endless else (1.0 + (Global.level - 1) * hp_scale_per_level)
	if Global.is_endless and current_wave > 8:
		# Od 9. vlny rostou HP nepřátel o +14 % každou vlnu
		hp_mult *= pow(1.14, current_wave - 8)
	new_enemy.max_hp = roundi(new_enemy.max_hp * hp_mult)
	
	new_path_follow.add_child(new_enemy)
	path2d.add_child(new_path_follow)

func spawn_group(enemy_scene: PackedScene, count: int, delay: float = 0.6) -> void:
	for i in range(count):
		if not is_inside_tree():
			return
		spawn(enemy_scene)
		await wait(delay)

func spawn_wave(wave: int) -> void:
	is_spawning = true
	Music.play_round_start()
	Music.set_combat_intensity(true, Global.health)
	$main_ui.update_wave_counter(wave, MAX_WAVES)
	if Global.is_endless:
		$main_ui.show_wave_banner("WAVE %d " % [wave], "INCOMING!", Color(0.25, 0.72, 1.0))
	else:
		$main_ui.show_wave_banner("WAVE %d / %d" % [wave, MAX_WAVES], "INCOMING!", Color(0.25, 0.72, 1.0))
	Global.enemiesSpawned = 0
	Global.enemiesKilled = 0
	
	var mult: float = 1.0 if Global.is_endless else (1.0 + (Global.level - 1) * count_scale_per_level)
	# Formát položky: [scéna_nepřítele, počet_kusů, rozestup_v_sekundách]
	var sequence: Array = []
	
	match wave:
		1:
			sequence = [
				[LVL1, 8, 0.7]
			]
		2:
			sequence = [
				[LVL1, 14, 0.6]
			]
		3:
			sequence = [
				[LVL1, 3, 0.6], [LVL2, 1, 0.8],
				[LVL1, 3, 0.6], [LVL2, 1, 0.8],
				[LVL1, 2, 0.6], [LVL2, 1, 0.8]
			]
		4:
			sequence = [
				[LVL1, 4, 0.6], [LVL2, 2, 0.75],
				[LVL1, 3, 0.6], [LVL2, 2, 0.75],
				[LVL1, 3, 0.6], [LVL2, 2, 0.75]
			]
		5:
			sequence = [
				[LVL1, 4, 0.6], [LVL2, 2, 0.75],
				[LVL3, 1, 1.0],
				[LVL1, 4, 0.6], [LVL2, 2, 0.75]
			]
		6:
			sequence = [
				[LVL1, 5, 0.55], [LVL2, 2, 0.75], [LVL3, 1, 1.0],
				[LVL1, 5, 0.55], [LVL2, 2, 0.75],
				[LVL1, 5, 0.55], [LVL2, 2, 0.75], [LVL3, 1, 1.0]
			]
		7:
			sequence = [
				[LVL1, 4, 0.55], [LVL2, 3, 0.7], [LVL3, 1, 0.95],
				[LVL1, 4, 0.55], [LVL2, 3, 0.7], [LVL3, 1, 0.95],
				[LVL1, 4, 0.55], [LVL2, 2, 0.7], [LVL3, 1, 0.95]
			]
		8:
			sequence = [
				[LVL1, 4, 0.5], [LVL2, 2, 0.65], [LVL3, 1, 0.9],
				[LVL1, 4, 0.5], [LVL2, 2, 0.65], [LVL3, 1, 0.9],
				[LVL1, 4, 0.5], [LVL2, 2, 0.65], [LVL3, 1, 0.9],
				[LVL1, 4, 0.5], [LVL2, 2, 0.65], [LVL3, 1, 0.9],
				[LVL1, 4, 0.5], [LVL3, 1, 0.9]
			]
		_:
			sequence = _generate_endless_sequence(wave)
	
	# Spočítáme přesný celkový počet nepřátel pro UI ($enemiesLeft) ještě před startem
	var new_wave_count: int = 0
	wave_total_enemies = 0
	for batch in sequence:
		new_wave_count += roundi(batch[1] * mult)
	wave_total_enemies = new_wave_count
	Global.enemiesKilled = 0
		
	for batch in sequence:
		var count: int = roundi(batch[1] * mult)
		if count > 0:
			await spawn_group(batch[0], count, batch[2])
			
	is_spawning = false

func _generate_endless_sequence(wave: int) -> Array:
	var seq: Array = []
	var extra_waves: int = wave - 8
	
	var batches: int = clampi(3 + int(extra_waves / 3.0), 3, 6)
	var base_delay: float = maxf(0.25, 0.55 - extra_waves * 0.015)
	
	var total_lvl1: int = clampi(14 - extra_waves, 0, 14)
	var total_lvl2: int = clampi(6 + extra_waves, 6, 22)
	var total_lvl3: int = clampi(2 + int(extra_waves * 0.7), 2, 18)
	
	for b in range(batches):
		var c1: int = int(ceil(float(total_lvl1) / batches))
		var c2: int = int(ceil(float(total_lvl2) / batches))
		var c3: int = int(ceil(float(total_lvl3) / batches))
		
		if c1 > 0:
			seq.append([LVL1, c1, base_delay])
		if c2 > 0:
			seq.append([LVL2, c2, base_delay * 1.2])
		if c3 > 0:
			seq.append([LVL3, c3, base_delay * 1.5])
			
	return seq

func _on_button_pressed() -> void:
	if not wave_running:
		if not Global.is_endless and current_wave > get_max_waves():
			return
		wave_running = true
		is_paused = false
		get_tree().paused = false
		_update_wave_button()
		spawn_wave(current_wave)
	else:
		is_paused = not is_paused
		get_tree().paused = is_paused
		Music.set_combat_intensity(not is_paused, Global.health)
		_update_wave_button()

func _update_wave_button() -> void:
	if not wave_running or is_paused:
		Music.play_click()
		$waveButton.texture_normal = play_idle
		$waveButton.texture_hover = play_hover
	else:
		Music.play_click()
		$waveButton.texture_normal = pause_idle
		$waveButton.texture_hover = pause_hover
