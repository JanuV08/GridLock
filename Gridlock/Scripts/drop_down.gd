extends CanvasLayer

@onready var top_btn: TextureButton = $TopBtn
@onready var exit_btn: TextureButton = $TextureRect/ExitBtn
@onready var settings_btn: TextureButton = $TextureRect/SettBtn
@onready var background: TextureRect = $TextureRect

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	
	exit_btn.pivot_offset = exit_btn.size / 2
	settings_btn.pivot_offset = settings_btn.size / 2
	
func _input(event: InputEvent) -> void:
	if background.visible and event is InputEventMouseMotion:
		var in_menu := Rect2(Vector2.ZERO, background.size).grow(10.0).has_point(background.get_local_mouse_position())
		var in_top_btn := Rect2(Vector2.ZERO, top_btn.size).has_point(top_btn.get_local_mouse_position())
		if not in_menu and not in_top_btn:
			background.visible = false

func _on_top_btn_pressed() -> void:
	Music.play_click()
	background.visible = !background.visible

func _on_exit_btn_mouse_entered() -> void:
	exit_btn.scale = Vector2(1.1, 1.1)

func _on_exit_btn_mouse_exited() -> void:
	exit_btn.scale = Vector2(1.0, 1.0)

func _on_sett_btn_mouse_entered() -> void:
	settings_btn.scale = Vector2(1.1, 1.1)

func _on_sett_btn_mouse_exited() -> void:
	settings_btn.scale = Vector2(1.0, 1.0)

func _on_exit_btn_pressed() -> void:
	Music.play_click()
	get_tree().paused = false
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")


func _on_sett_btn_pressed() -> void:
	Music.play_click()
	$settings.visible = true
	$TextureRect.visible = false
