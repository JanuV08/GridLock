extends Node

var health: int = 5
var enemyCount: int = 1
var wave: int = 1
var level: int
var enemiesKilled: int = 0
var enemiesSpawned: int 
var levelWon: bool
var lvl1Completed = false
var lvl2Completed = false
var lvl3Completed = false
var lvl4Completed = false
var lvl5Completed = false
var nextBtnPressed = false
var gold: int = 250
var turretLVL1_cost: int = 100
var turretLVL2_cost: int = 220
var turretLVL3_cost: int = 500
var volume: float = 1.0
var wave_leaked: bool = false
var flawless_streak: int = 0

const FLOATING_FONT: Font = preload("res://assets/fonts/MidnightLetters-Regular.ttf")

const SAVE_PATH = "user://save.cfg"

var unlocked_level: int = 1

func _ready() -> void:
	load_game()

func save_game() -> void:
	var config := ConfigFile.new()
	config.set_value("progress", "unlocked_level", unlocked_level)
	config.set_value("settings", "volume", volume)
	config.save(SAVE_PATH)

func load_game() -> void:
	var config := ConfigFile.new()
	# Pokud soubor ještě neexistuje (hráč hru zapnul poprvé), nechají se výchozí hodnoty
	if config.load(SAVE_PATH) != OK:
		return
	
	unlocked_level = config.get_value("progress", "unlocked_level", 1)
	volume = config.get_value("settings", "volume", 1.0)
	match unlocked_level:
		0:
			lvl1Completed = false
			lvl2Completed = false
			lvl3Completed = false
			lvl4Completed = false
			lvl5Completed = false
		1: 
			lvl1Completed = true
		2: 
			lvl1Completed = true
			lvl2Completed = true
		3: 
			lvl1Completed = true
			lvl2Completed = true
			lvl3Completed = true
		4: 
			lvl1Completed = true
			lvl2Completed = true
			lvl3Completed = true
			lvl4Completed = true
		5: 
			lvl1Completed = true
			lvl2Completed = true
			lvl3Completed = true
			lvl4Completed = true
			lvl5Completed = true

func reset_progress() ->void:
	unlocked_level = 0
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
	tween.set_parallel(true)
	tween.tween_property(lbl, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "position:y", lbl.position.y - 38.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	tween.tween_property(lbl, "modulate:a", 0.0, 0.35).set_delay(0.30)
	tween.chain().tween_callback(lbl.queue_free)
