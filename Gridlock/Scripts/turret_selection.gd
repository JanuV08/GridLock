extends Area2D

const SELL_FONT: Font = preload("res://assets/fonts/MidnightLetters-Regular.ttf")

var is_occupied = false
var current_turret = null
var current_turret_cost: int = 0
var sell_button: Button = null

@export var turret_cannon_scene: PackedScene = preload("res://Scenes/Turret_cannon.tscn")
@export var turret_tesla_scene: PackedScene = preload("res://Scenes/Turret_tesla.tscn")
@export var turret_railgun_scene: PackedScene = preload("res://Scenes/Turret_railgun.tscn")
@export var selection_menu_scene: PackedScene = preload("res://Scenes/TurretMenu.tscn")


var selection_menu_instance = null

func _ready():
	$AnimatedSprite2D.play("default")

	if selection_menu_scene:
		selection_menu_instance = selection_menu_scene.instantiate()
		add_child(selection_menu_instance)
		selection_menu_instance.turret_selected.connect(_on_turret_selected)
		var is_railgun_only: bool = name.begins_with("Railgun") or get_parent().name.begins_with("Railgun")
		selection_menu_instance.setup_for_slot(is_railgun_only)

	_create_sell_button()

func _create_sell_button() -> void:
	sell_button = Button.new()
	sell_button.position = Vector2(-58.0, 34.0)
	sell_button.size = Vector2(116.0, 30.0)
	sell_button.z_index = 20
	sell_button.visible = false
	sell_button.add_theme_font_override("font", SELL_FONT)
	sell_button.add_theme_font_size_override("font_size", 14)
	sell_button.add_theme_color_override("font_color", Color(1.0, 0.85, 0.3))
	sell_button.add_theme_color_override("font_hover_color", Color(1.0, 1.0, 1.0))

	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.10, 0.05, 0.08, 0.94)
	style.border_color = Color(1.0, 0.25, 0.45, 0.95)
	style.set_border_width_all(2)
	style.set_corner_radius_all(6)
	sell_button.add_theme_stylebox_override("normal", style)

	var hover := style.duplicate() as StyleBoxFlat
	hover.bg_color = Color(0.24, 0.07, 0.12, 0.98)
	sell_button.add_theme_stylebox_override("hover", hover)
	sell_button.add_theme_stylebox_override("pressed", hover)

	sell_button.pressed.connect(_on_sell_pressed)
	add_child(sell_button)

func _on_mouse_entered():
	if not is_occupied:
		$AnimatedSprite2D.play("hover")

func _on_mouse_exited():
	if not is_occupied:
		$AnimatedSprite2D.play("default")

func _on_input_event(_viewport: Node, event: InputEvent, _shape_idx: int) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Music.play_click()
		if not is_occupied:
			if selection_menu_instance:
				var screen_center_x: float = get_viewport_rect().size.x / 2.0
				var menu_width: float = selection_menu_instance.get_node("TextureRect").size.x
				
				if global_position.x > screen_center_x:
					selection_menu_instance.position.x = -menu_width + 180
				else:
					selection_menu_instance.position.x = 0.0
				
				selection_menu_instance.open_menu()
		else:
			if current_turret:
				current_turret.toggle_range()
				if sell_button:
					sell_button.text = "SELL +%dg" % roundi(current_turret_cost * 0.7)
					sell_button.visible = current_turret.show_range

func _unhandled_input(event: InputEvent) -> void:
	if sell_button and sell_button.visible and event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if global_position.distance_to(get_global_mouse_position()) > 32.0:
			sell_button.visible = false

func _on_sell_pressed() -> void:
	if not is_occupied or current_turret == null:
		return
	var refund: int = roundi(current_turret_cost * 0.7)
	Global.gold += refund
	Global.spawn_floating_text(global_position, "+%dg" % refund)
	Music.play_click()
	current_turret.queue_free()
	current_turret = null
	current_turret_cost = 0
	is_occupied = false
	$AnimatedSprite2D.play("default")
	if sell_button:
		sell_button.visible = false

func _on_turret_selected(turret_type: int):
	spawn_turret(turret_type)

func spawn_turret(turret_type: int):
	is_occupied = true
	var turret: Node2D = null
	if turret_type == 1:
		turret = turret_cannon_scene.instantiate()
		current_turret_cost = Global.turretLVL1_cost
	elif turret_type == 2:
		turret = turret_tesla_scene.instantiate()
		current_turret_cost = Global.turretLVL2_cost
	elif turret_type == 3:
		turret = turret_railgun_scene.instantiate()
		current_turret_cost = Global.turretLVL3_cost

	if turret:
		turret.global_position = global_position
		turret.scale = Vector2(1.35, 1.35)
		turret.modulate = Color(2.2, 2.5, 2.8)
		get_tree().current_scene.add_child(turret)
		current_turret = turret

		var t := turret.create_tween()
		t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		t.set_ignore_time_scale(true)
		t.tween_property(turret, "scale", Vector2(0.9, 0.9), 0.08)
		t.tween_property(turret, "scale", Vector2.ONE, 0.10).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		var flash_t := turret.create_tween()
		flash_t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
		flash_t.set_ignore_time_scale(true)
		flash_t.tween_property(turret, "modulate", Color.WHITE, 0.18)
		
	$AnimatedSprite2D.play("occupied")
