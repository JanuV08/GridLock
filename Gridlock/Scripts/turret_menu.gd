extends Control

@onready var cannon_btn: TextureButton = $TextureRect/TextureButton
@onready var tesla_btn: TextureButton = $TextureRect/TextureButton2
@onready var railgun_btn: TextureButton = $TextureRect/TextureButton3
@onready var panel_bg: TextureRect = $TextureRect

@export var turret_cannon_scene: PackedScene = preload("res://Scenes/Turret_cannon.tscn")
@export var turret_tesla_scene: PackedScene = preload("res://Scenes/Turret_tesla.tscn")
@export var turret_railgun_scene: PackedScene = preload("res://Scenes/Turret_railgun.tscn")

@export var textura_kanon: Texture2D = preload("res://assets/Turrets/turret_cannon.png")
@export var textura_tesla: Texture2D
@export var textura_railgun: Texture2D

@export var kontejner_vezi: Node2D
@export var scale_kanon: Vector2 = Vector2(4.0, 4.0)
@export var scale_tesla: Vector2 = Vector2(3.0, 3.0)
@export var scale_railgun: Vector2 = Vector2(4.0, 4.0)

@export_flags_2d_physics var blokovane_vrstvy: int
@export var polomer_zakladny: float = 24.0

@export var offset_kanon: Vector2 = Vector2.ZERO
@export var offset_tesla: Vector2 = Vector2.ZERO
@export var offset_railgun: Vector2 = Vector2.ZERO

var muzu_postavit: bool = false
var _testovaci_tvar := CircleShape2D.new()

signal turret_selected(turret_type: int)

var _open_tween: Tween = null
var _shake_tweens: Dictionary = {}
var _base_btn_x: Dictionary = {}

var ghost: Sprite2D = null
var vybrana_vez: int = 0

func _ready() -> void:
	#hide()
	cannon_btn.pivot_offset = cannon_btn.size / 2.0
	tesla_btn.pivot_offset = tesla_btn.size / 2.0
	railgun_btn.pivot_offset = railgun_btn.size / 2.0
	_base_btn_x[cannon_btn] = cannon_btn.position.x
	_base_btn_x[tesla_btn] = tesla_btn.position.x
	_base_btn_x[railgun_btn] = railgun_btn.position.x
	_refresh_affordability()

func _exit_tree() -> void:
	zrusit_vyber()

func _process(_delta: float) -> void:
	if visible:
		_refresh_affordability()
		var dps1 := cannon_btn.get_node_or_null("DPS") as Label
		var dps2 := tesla_btn.get_node_or_null("DPS") as Label
		var dps3 := railgun_btn.get_node_or_null("DPS") as Label
		if dps1:
			dps1.text = "DPS: " + str(roundi(Global.cannonDMG / Global.cannonSpeed))
		if dps2:
			dps2.text = "DPS: " + str(roundi(Global.teslaDMG / Global.teslaSpeed))
		if dps3:
			dps3.text = "DPS: " + str(roundi(Global.railDMG / Global.railSpeed))
	if is_instance_valid(ghost):
		ghost.global_position = ghost.get_global_mouse_position()

func _get_svet() -> Node:
	return kontejner_vezi if kontejner_vezi else get_tree().current_scene

func _get_turret_texture(turret_type: int) -> Texture2D:
	match turret_type:
		1:
			return textura_kanon if textura_kanon else cannon_btn.texture_normal
		2:
			return textura_tesla if textura_tesla else tesla_btn.texture_normal
		3:
			return textura_railgun if textura_railgun else railgun_btn.texture_normal
	return null

func _get_turret_offset(turret_type: int) -> Vector2:
	match turret_type:
		1:
			return offset_kanon
		2:
			return offset_tesla
		3:
			return offset_railgun
	return Vector2.ZERO
	
func _get_turret_scale(turret_type: int) -> Vector2:
	match turret_type:
		1:
			return scale_kanon
		2:
			return scale_tesla
		3:
			return scale_railgun
	return Vector2.ONE

func vybrat_vez(textura: Texture2D, typ_veze: int) -> void:
	zrusit_vyber()
	muzu_postavit = false
	if textura == null:
		push_warning("Chybí textura náhledu pro věž typu %d." % typ_veze)
		return
	vybrana_vez = typ_veze
	ghost = Sprite2D.new()
	ghost.texture = textura
	ghost.modulate = Color(1.0, 1.0, 1.0, 0.6)
	ghost.scale = _get_turret_scale(typ_veze)
	ghost.offset = _get_turret_offset(typ_veze)
	ghost.z_index = 100
	_get_svet().add_child(ghost)
	ghost.global_position = ghost.get_global_mouse_position()

func zrusit_vyber() -> void:
	if is_instance_valid(ghost):
		ghost.queue_free()
	ghost = null
	muzu_postavit = false
	vybrana_vez = 0

func _physics_process(_delta: float) -> void:
	if not is_instance_valid(ghost):
		return

	muzu_postavit = _je_misto_volne(ghost.global_position)
	ghost.modulate = Color(0.3, 1.0, 0.3, 0.7) if muzu_postavit else Color(1.0, 0.25, 0.25, 0.7)

func _je_misto_volne(pozice: Vector2) -> bool:
	_testovaci_tvar.radius = polomer_zakladny
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = _testovaci_tvar
	params.transform = Transform2D(0.0, pozice)
	params.collision_mask = blokovane_vrstvy
	params.collide_with_areas = true
	params.collide_with_bodies = true

	var kolize := ghost.get_world_2d().direct_space_state.intersect_shape(params, 1)
	return kolize.is_empty()

func spawn_turret(turret_type: int) -> void:
	if not is_instance_valid(ghost):
		return
	if not muzu_postavit:
		Music.play_ui_error()
		return

	var scena: PackedScene = null
	var cost: int = 0

	match turret_type:
		1:
			scena = turret_cannon_scene
			cost = Global.turretLVL1_cost
		2:
			scena = turret_tesla_scene
			cost = Global.turretLVL2_cost
		3:
			scena = turret_railgun_scene
			cost = Global.turretLVL3_cost

	if scena == null or Global.gold < cost:
		zrusit_vyber()
		return

	var turret := scena.instantiate() as Node2D
	var pozice := ghost.global_position
	_get_svet().add_child(turret)
	turret.global_position = pozice
	Global.gold -= cost
	Music.play_build()
	zrusit_vyber()

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(ghost):
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			spawn_turret(vybrana_vez)
			get_viewport().set_input_as_handled()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			zrusit_vyber()
			get_viewport().set_input_as_handled()
	elif event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_ESCAPE:
			zrusit_vyber()
			get_viewport().set_input_as_handled()

func open_menu() -> void:
	_refresh_affordability()
	show()
	if _open_tween and _open_tween.is_valid():
		_open_tween.kill()
	panel_bg.scale = Vector2(0.42, 0.42)
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.tween_property(panel_bg, "scale", Vector2(0.6, 0.6), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _refresh_affordability() -> void:
	_update_affordability_visual(cannon_btn, Global.turretLVL1_cost)
	_update_affordability_visual(tesla_btn, Global.turretLVL2_cost)
	_update_affordability_visual(railgun_btn, Global.turretLVL3_cost)

func _update_affordability_visual(btn: TextureButton, cost: int) -> void:
	if btn == null:
		return
	btn.disabled = false
	var is_shaking: bool = _shake_tweens.has(btn) and is_instance_valid(_shake_tweens[btn]) and _shake_tweens[btn].is_running()
	if not is_shaking:
		if Global.gold >= cost:
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		else:
			btn.modulate = Color(0.6, 0.6, 0.65, 0.85)

func _shake_button(btn: TextureButton) -> void:
	Music.play_ui_error()
	if _shake_tweens.has(btn) and is_instance_valid(_shake_tweens[btn]):
		_shake_tweens[btn].kill()
	var base_x: float = _base_btn_x.get(btn, btn.position.x)
	btn.modulate = Color(1.6, 0.35, 0.35, 1.0)
	var t := create_tween()
	_shake_tweens[btn] = t
	t.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	t.tween_property(btn, "position:x", base_x + 6.0, 0.035)
	t.tween_property(btn, "position:x", base_x - 6.0, 0.035)
	t.tween_property(btn, "position:x", base_x + 4.0, 0.035)
	t.tween_property(btn, "position:x", base_x - 4.0, 0.035)
	t.tween_property(btn, "position:x", base_x, 0.035)
	t.parallel().tween_property(btn, "modulate", Color(0.6, 0.6, 0.65, 0.85), 0.14)

func _start_placing(turret_type: int, cost: int, btn: TextureButton) -> void:
	if Global.gold >= cost:
		Music.play_click()
		vybrat_vez(_get_turret_texture(turret_type), turret_type)
	else:
		_shake_button(btn)

func _on_button_1_pressed() -> void:
	_start_placing(1, Global.turretLVL1_cost, cannon_btn)

func _on_button_2_pressed() -> void:
	_start_placing(2, Global.turretLVL2_cost, tesla_btn)

func _on_button_3_pressed() -> void:
	_start_placing(3, Global.turretLVL3_cost, railgun_btn)

#func _on_texture_rect_mouse_exited() -> void:
	#hide()

func _on_texture_button_mouse_entered() -> void:
	cannon_btn.scale = Vector2(1.1, 1.1)

func _on_texture_button_mouse_exited() -> void:
	cannon_btn.scale = Vector2(1.0, 1.0)

func _on_texture_button_2_mouse_entered() -> void:
	tesla_btn.scale = Vector2(1.1, 1.1)

func _on_texture_button_2_mouse_exited() -> void:
	tesla_btn.scale = Vector2(1.0, 1.0)

func _on_texture_button_3_mouse_entered() -> void:
	railgun_btn.scale = Vector2(1.1, 1.1)

func _on_texture_button_3_mouse_exited() -> void:
	railgun_btn.scale = Vector2(1.0, 1.0)

func setup_for_slot(_is_railgun_slot: bool = false) -> void:
	_refresh_affordability()
