extends Control

var star_done = preload("res://assets/GUI/endMenu/end_menu_star_completed.png")
var star_empty = preload("res://assets/GUI/endMenu/end_menu_star_uncompleted.png")
var spusteno: bool = false

const TOTAL_LEVELS: int = 10

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false

func _process(_delta: float) -> void:
	if Global.health <= 0 and not spusteno:
		visible = true

	if visible and not spusteno:
		spusteno = true
		Music.stop_music()
		await get_tree().create_timer(0.2).timeout
		get_tree().paused = true
		
		if Global.health > 0:
			$levelWon.play()
			Global.levelWon = true
			_set_level_completed(Global.level, true)
			
			var star_count: int = 1
			if Global.health == 5:
				star_count = 3
			elif Global.health >= 3:
				star_count = 2
			_animate_stars(star_count)
			$TextureRect/star_1.texture = star_empty
			$TextureRect/star_2.texture = star_empty
			$TextureRect/star_3.texture = star_empty
			
			var earned_stars := 1
			if Global.health >= Global.max_health:
				earned_stars = 3
				$TextureRect/star_1.texture = star_done
				$TextureRect/star_2.texture = star_done
				$TextureRect/star_3.texture = star_done
			elif Global.health >= ceili(Global.max_health / 2.0):
				earned_stars = 2
				$TextureRect/star_1.texture = star_done
				$TextureRect/star_2.texture = star_done
			else:
				$TextureRect/star_1.texture = star_done
			
			Global.set_level_stars(Global.level, earned_stars)
			Global.unlocked_level = maxi(Global.unlocked_level, Global.level + 1)
			Global.save_game()
				
			$TextureRect/Label.text = "SECTOR CLEARED"
			$TextureRect/nextBtn/Label.text = "NEXT"
			
			if Global.level >= TOTAL_LEVELS:
				$TextureRect/nextBtn.visible = false
		else:
			$levelLost.play()
			Global.levelWon = false
			$TextureRect/nextBtn.visible = true
			$TextureRect/nextBtn/Label.text = "RETRY"
			
			if Global.is_endless:
				# Skryjeme hvězdy, v Endlessu se nehrají
				$TextureRect/star_1.visible = false
				$TextureRect/star_2.visible = false
				$TextureRect/star_3.visible = false
				
				var is_new_record: bool = Global.update_endless_record(Global.wave)
				if is_new_record:
					$TextureRect/Label.text = "NEW RECORD: WAVE " + str(Global.wave)
				else:
					$TextureRect/Label.text = "WAVE " + str(Global.wave) + " (BEST: " + str(Global.best_endless_wave) + ")"
			else:
				$TextureRect/star_1.visible = true
				$TextureRect/star_2.visible = true
				$TextureRect/star_3.visible = true
				$TextureRect/Label.text = "DEFENSES BREACHED"

func _set_level_completed(lvl: int, completed: bool) -> void:
	match lvl:
		1: Global.lvl1Completed = completed
		2: Global.lvl2Completed = completed
		3: Global.lvl3Completed = completed
		4: Global.lvl4Completed = completed
		5: Global.lvl5Completed = completed
		6: Global.lvl6Completed = completed
		7: Global.lvl7Completed = completed
		8: Global.lvl8Completed = completed
		9: Global.lvl9Completed = completed
		10: Global.lvl10Completed = completed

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
	Global.max_health = Global.get_level_max_health(Global.level)
	Global.health = Global.max_health
	Global.enemyCount = 0
	Global.enemiesKilled = 0
	Global.enemiesSpawned = 0
	Global.gold = 250 + (Global.level - 1) * 50
	Global.reset_turret_stats()
	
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
