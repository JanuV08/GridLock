extends Control

func _ready() -> void:
	$ColorRect/GameSpeed.pivot_offset = $ColorRect/GameSpeed.size / 2

func _process(_delta) -> void:
	$labelHP.text = "Health: " + str(Global.health) + "\nEnemies left: " + str(Global.enemyCount) + "\nCurrent level: " + str(Global.level) + "\nGold: " + str(Global.gold)


func _on_game_speed_value_changed(value: float) -> void:
	Engine.time_scale = value
	$ColorRect/Label.text = str(roundi(value)) + "X"

func _on_game_speed_mouse_entered() -> void:
	$ColorRect/GameSpeed.scale = Vector2(1.1,1.1)

func _on_game_speed_mouse_exited() -> void:
	$ColorRect/GameSpeed.scale = Vector2(1.0,1.0)
