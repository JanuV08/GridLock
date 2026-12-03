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
