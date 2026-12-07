extends Control

func _ready() -> void:
	Engine.time_scale = 1
	process_mode = Node.PROCESS_MODE_ALWAYS
	$ColorRect/GameSpeed.pivot_offset = $ColorRect/GameSpeed.size / 2

func _process(_delta) -> void:
	$labelHP.text = "Health: " + str(Global.health) + "\nEnemies left: " + str(Global.enemyCount) + "\nCurrent level: " + str(Global.level) + "\nGold: " + str(Global.gold)
	$ColorRect/gold.text = str(Global.gold)
	$ColorRect/HealthBar.max_value = Global.max_health
	$ColorRect/HealthBar/HP.text = str(Global.health) + " / " + str(Global.max_health)
	$ColorRect/HealthBar.value = Global.health


func _on_game_speed_value_changed(value: float) -> void:
	Engine.time_scale = value
	$ColorRect/Label.text = str(roundi(value)) + "X"

func _on_game_speed_mouse_entered() -> void:
	$ColorRect/GameSpeed.scale = Vector2(1.1,1.1)

func _on_game_speed_mouse_exited() -> void:
	$ColorRect/GameSpeed.scale = Vector2(1.0,1.0)
