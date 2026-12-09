extends Node

var health: int = 5
var max_health: int = 5
var enemyCount: int = 1
var wave: int = 1
var level: int = 1
var enemiesKilled: int = 0
var enemiesSpawned: int = 0
var levelWon: bool = false
var nextBtnPressed: bool = false

var lvl1Completed: bool = false
var lvl2Completed: bool = false
var lvl3Completed: bool = false
var lvl4Completed: bool = false
var lvl5Completed: bool = false
var lvl6Completed: bool = false
var lvl7Completed: bool = false
var lvl8Completed: bool = false
var lvl9Completed: bool = false
var lvl10Completed: bool = false

var gold: int = 250
var turretLVL1_cost: int = 100
var turretLVL2_cost: int = 220
var turretLVL3_cost: int = 500
var volume: float = 1.0

const FLOATING_FONT: Font = preload("res://assets/fonts/MidnightLetters-Regular.ttf")
# Základní staty věží (Tier 0)
const BASE_CANNON_DMG: int = 14
const BASE_CANNON_SPEED: float = 0.95

const BASE_TESLA_DMG: int = 4
const BASE_TESLA_SPEED: float = 0.70

const BASE_RAIL_DMG: int = 100
const BASE_RAIL_SPEED: float = 2.60

var cannonDMG: int = BASE_CANNON_DMG
var cannonSpeed: float = BASE_CANNON_SPEED

var teslaDMG: int = BASE_TESLA_DMG
var teslaSpeed: float = BASE_TESLA_SPEED

var railDMG: int = BASE_RAIL_DMG
var railSpeed: float = BASE_RAIL_SPEED

const SAVE_PATH = "user://save.cfg"
const TOTAL_LEVELS: int = 10

var unlocked_level: int = 1
var level_stars: Array = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]

var is_endless: bool = false
var best_endless_wave: int = 0

var want_fullscreen: bool = false

func _ready() -> void:
	reset_turret_stats()
	load_game()
	if OS.has_feature("web"):
		JavaScriptBridge.eval("""
			window.wantFullscreen = false;
			const canvas = document.querySelector('canvas');
			if (canvas && !window._fsHookAdded) {
				window._fsHookAdded = true;
				canvas.addEventListener('pointerdown', () => {
					if (window.wantFullscreen && !document.fullscreenElement) {
						canvas.requestFullscreen().catch(() => {});
					}
				});
			}
		""")

func set_want_fullscreen(enabled: bool) -> void:
	want_fullscreen = enabled
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.wantFullscreen = %s;" % ("true" if enabled else "false"))
	if enabled:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
	else:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)

func reset_turret_stats() -> void:
	cannonDMG = BASE_CANNON_DMG
	cannonSpeed = BASE_CANNON_SPEED
	teslaDMG = BASE_TESLA_DMG
	teslaSpeed = BASE_TESLA_SPEED
	railDMG = BASE_RAIL_DMG
	railSpeed = BASE_RAIL_SPEED

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_level", unlocked_level)
	config.set_value("settings", "volume", volume)
	config.set_value("progress", "level_stars", level_stars)
	config.set_value("progress", "best_endless_wave", best_endless_wave)
	config.save(SAVE_PATH)

func load_game() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	
	unlocked_level = config.get_value("progress", "unlocked_level", 1)
	volume = config.get_value("settings", "volume", 1.0)
	best_endless_wave = config.get_value("progress", "best_endless_wave", 0)
	
	lvl1Completed = unlocked_level >= 2
	lvl2Completed = unlocked_level >= 3
	lvl3Completed = unlocked_level >= 4
	lvl4Completed = unlocked_level >= 5
	lvl5Completed = unlocked_level >= 6
	lvl6Completed = unlocked_level >= 7
	lvl7Completed = unlocked_level >= 8
	lvl8Completed = unlocked_level >= 9
	lvl9Completed = unlocked_level >= 10
	lvl10Completed = unlocked_level >= 11
	
	var loaded_stars = config.get_value("progress", "level_stars", [0, 0, 0, 0, 0, 0, 0, 0, 0, 0])
	if loaded_stars is Array:
		while loaded_stars.size() < TOTAL_LEVELS:
			loaded_stars.append(0)
		level_stars = loaded_stars.slice(0, TOTAL_LEVELS)

func reset_progress() -> void:
	unlocked_level = 1
	level_stars = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0]
	best_endless_wave = 0
	save_game()
	load_game()

func spawn_floating_text(world_pos: Vector2, text_str: String, color: Color = Color(1.0, 0.88, 0.25), font_size: int = 24) -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	var lbl := Label.new()
	lbl.text = text_str
	lbl.z_index = 60
	lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lbl.custom_minimum_size = Vector2(120, 0)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.add_theme_font_override("font", FLOATING_FONT)
	lbl.add_theme_font_size_override("font_size", font_size)
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	lbl.add_theme_constant_override("outline_size", 4)
	lbl.position = world_pos + Vector2(-60, -24)
	lbl.pivot_offset = Vector2(60, 14)
	lbl.scale = Vector2(1.35, 1.35)
	scene_root.add_child(lbl)

	var tween := lbl.create_tween()
	tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	tween.set_ignore_time_scale(true)
	tween.set_parallel(true)
	tween.tween_property(lbl, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.35).set_delay(0.30)
	tween.chain().tween_callback(lbl.queue_free)
func set_level_stars(lvl: int, stars: int) -> void:
	var idx := lvl - 1
	if idx >= 0 and idx < level_stars.size():
		level_stars[idx] = maxi(level_stars[idx], stars)
		
func get_level_max_health(_lvl: int) -> int:
	return 5
		
func update_endless_record(reached_wave: int) -> bool:
	if reached_wave > best_endless_wave:
		best_endless_wave = reached_wave
		save_game()
		return true
	return false
