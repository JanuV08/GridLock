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

var cannonDMG: int = 3
var cannonSpeed: float = 0.55

var teslaDMG: int = 14
var teslaSpeed: float = 0.95

var railDMG: int = 105
var railSpeed: float = 2.6

const SAVE_PATH = "user://save.cfg"

var unlocked_level: int = 1

var level_stars: Array = [0,0,0,0,0]

var max_health: int = 5

var is_endless: bool = false
var best_endless_wave: int = 0

func _ready() -> void:
	load_game()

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
	
	var loaded_stars = config.get_value("progress", "level_stars", [0, 0, 0, 0, 0])
	if loaded_stars is Array and loaded_stars.size() == 5:
		level_stars = loaded_stars

func reset_progress() -> void:
	unlocked_level = 1
	level_stars = [0, 0, 0, 0, 0]
	best_endless_wave = 0
	save_game()
	load_game()

func set_level_stars(lvl: int, stars: int) -> void:
	var idx := lvl - 1
	if idx >= 0 and idx < level_stars.size():
		level_stars[idx] = maxi(level_stars[idx], stars)
		
func get_level_max_health(lvl: int)->int:
	match lvl:
		1: return 5
		2: return 4
		3: return 3
		4: return 2
		5: return 1
		_: return 5
		
func update_endless_record(reached_wave: int) -> bool:
	if reached_wave > best_endless_wave:
		best_endless_wave = reached_wave
		save_game()
		return true
	return false
