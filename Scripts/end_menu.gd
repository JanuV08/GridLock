extends Control

var star_done = preload("res://assets/GUI/endMenu/end_menu_star_completed.png")
var spusteno: bool = false

# Počet levelů ve hře (zatím máte 1 level s 8 vlnami; až přidáte další mapy, zvedněte číslo)
const TOTAL_LEVELS: int = 5

func _ready() -> void:
	# Pojistka, aby tlačítka Retry a Menu fungovala i po zapauzování hry
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _process(_delta: float) -> void:
	# 1. Okamžitá prohra, jakmile dojdou životy základny (nemusí se čekat na konec vlny)
	if Global.health <= 0 and not spusteno:
		visible = true

	# 2. Spustí se jen jednou ve chvíli, kdy se menu zobrazí (výhra z main.gd nebo prohra výše)
	if visible and not spusteno:
		spusteno = true
		Music.stop_music()
		get_tree().paused = true
		
		if Global.health > 0:
			# --- VÝHRA (všech 8 vln poraženo) ---
			$levelWon.play()
			Global.levelWon = true
			_set_level_completed(Global.level, true)
			Global.unlocked_level = maxi(Global.unlocked_level, Global.level + 1)
			Global.save_game()
			
			var star_count: int = 1
			if Global.health == 5:
				star_count = 3
			elif Global.health >= 3:
				star_count = 2
			_animate_stars(star_count)
				
			$TextureRect/Label.text = "SECTOR CLEARED"
			$TextureRect/nextBtn/Label.text = "NEXT"
			
			# Pokud je tohle poslední (jediný) level, skryjeme tlačítko NEXT a necháme jen MENU
			if Global.level >= TOTAL_LEVELS:
				$TextureRect/nextBtn.visible = false
		else:
			# --- PROHRA ---
			$levelLost.play()
			Global.levelWon = false
			$TextureRect/Label.text = "DEFENSES BREACHED"
			$TextureRect/nextBtn.visible = true
			$TextureRect/nextBtn/Label.text = "RETRY"

func _set_level_completed(lvl: int, completed: bool) -> void:
	match lvl:
		1: Global.lvl1Completed = completed
		2: Global.lvl2Completed = completed
		3: Global.lvl3Completed = completed
		4: Global.lvl4Completed = completed
		5: Global.lvl5Completed = completed

func _animate_stars(star_count: int) -> void:
	var stars: Array[Sprite2D] = [$TextureRect/star_1, $TextureRect/star_2, $TextureRect/star_3]
	for i in range(mini(star_count, stars.size())):
		await get_tree().create_timer(0.22, true).timeout
		if not visible:
			return
		var star := stars[i]
		var base_scale: Vector2 = star.scale
		star.texture = star_done
		star.scale = base_scale * 0.2
		var t := star.create_tween()
		t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		t.tween_property(star, "scale", base_scale * 1.3, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(star, "scale", base_scale, 0.10)
		Music.play_click_pitched(1.0 + i * 0.15)

func _reset_global_stats() -> void:
	Global.health = 5
	Global.enemyCount = 0
	Global.enemiesKilled = 0
	Global.enemiesSpawned = 0
	Global.gold = 250 # Startovní zlato podle vybalancované ekonomiky
	Global.wave_leaked = false
	Global.flawless_streak = 0

func _on_next_btn_pressed() -> void:
	Music.play_click()
	if Global.levelWon:
		Global.level += 1
	else:
		Global.levelWon = false

	_reset_global_stats()
	spusteno = false
	visible = false
	get_tree().paused = false
	Global.nextBtnPressed = true

func _on_menu_btn_pressed() -> void:
	Music.play_click()
	_reset_global_stats()
	Global.levelWon = false
	spusteno = false
	get_tree().paused = false
	Global.save_game()

	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")
