extends Control

@onready var cannon_btn: TextureButton = $TextureRect/TextureButton
@onready var tesla_btn: TextureButton = $TextureRect/TextureButton2
@onready var railgun_btn: TextureButton = $TextureRect/TextureButton3
@onready var panel_bg: TextureRect = $TextureRect

signal turret_selected(turret_type: int)

var _is_railgun_slot: bool = false
var _open_tween: Tween = null
var _shake_tweens: Dictionary = {}
var _base_btn_x: Dictionary = {}

func _ready():
	hide()
	cannon_btn.pivot_offset = cannon_btn.size / 2
	tesla_btn.pivot_offset = tesla_btn.size / 2
	railgun_btn.pivot_offset = railgun_btn.size / 2
	_base_btn_x[cannon_btn] = cannon_btn.position.x
	_base_btn_x[tesla_btn] = tesla_btn.position.x
	_base_btn_x[railgun_btn] = railgun_btn.position.x
	_sync_prices()

func _process(_delta: float) -> void:
	if visible:
		_refresh_affordability()

func open_menu() -> void:
	_sync_prices()
	_refresh_affordability()
	show()
	if _open_tween and _open_tween.is_valid():
		_open_tween.kill()
	panel_bg.scale = Vector2(0.42, 0.42)
	_open_tween = create_tween()
	_open_tween.tween_property(panel_bg, "scale", Vector2(0.6, 0.6), 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _sync_prices() -> void:
	$TextureRect/TextureButton/Label2.text = "Cost: %d\nDPS: 15" % Global.turretLVL1_cost
	$TextureRect/TextureButton2/Label2.text = "Cost: %d\nDPS: 15/t" % Global.turretLVL2_cost
	$TextureRect/TextureButton3/Label2.text = "Cost: %d\nDPS: 40" % Global.turretLVL3_cost

func _refresh_affordability() -> void:
	if _is_railgun_slot:
		_set_button_locked(cannon_btn, true)
		_set_button_locked(tesla_btn, true)
		_update_affordability_visual(railgun_btn, Global.turretLVL3_cost)
	else:
		_update_affordability_visual(cannon_btn, Global.turretLVL1_cost)
		_update_affordability_visual(tesla_btn, Global.turretLVL2_cost)
		_set_button_locked(railgun_btn, true)

func _update_affordability_visual(btn: TextureButton, cost: int) -> void:
	if btn == null:
		return
	btn.disabled = false
	var price_lbl := btn.get_node_or_null("Label2") as Label
	var is_shaking: bool = _shake_tweens.has(btn) and is_instance_valid(_shake_tweens[btn]) and _shake_tweens[btn].is_running()
	if Global.gold >= cost:
		if not is_shaking:
			btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if price_lbl:
			price_lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
	else:
		if not is_shaking:
			btn.modulate = Color(0.6, 0.6, 0.65, 0.85)
		if price_lbl:
			price_lbl.modulate = Color(1.0, 0.35, 0.35, 1.0)

func _shake_button(btn: TextureButton) -> void:
	Music.play_ui_error()
	if _shake_tweens.has(btn) and is_instance_valid(_shake_tweens[btn]):
		_shake_tweens[btn].kill()
	var base_x: float = _base_btn_x.get(btn, btn.position.x)
	btn.modulate = Color(1.6, 0.35, 0.35, 1.0)
	var t := create_tween()
	_shake_tweens[btn] = t
	t.tween_property(btn, "position:x", base_x + 6.0, 0.035)
	t.tween_property(btn, "position:x", base_x - 6.0, 0.035)
	t.tween_property(btn, "position:x", base_x + 4.0, 0.035)
	t.tween_property(btn, "position:x", base_x - 4.0, 0.035)
	t.tween_property(btn, "position:x", base_x, 0.035)
	t.parallel().tween_property(btn, "modulate", Color(0.6, 0.6, 0.65, 0.85), 0.14)
	
func _process(_delta: float) -> void:
	$TextureRect/TextureButton/DPS.text = "DPS: " + str(roundi(Global.cannonDMG/Global.cannonSpeed))
	$TextureRect/TextureButton2/DPS.text = "DPS: " + str(roundi(Global.teslaDMG/Global.teslaSpeed))
	$TextureRect/TextureButton3/DPS.text ="DPS: " + str(roundi(Global.railDMG/Global.railSpeed))
	

func _on_button_1_pressed():
	if Global.gold >= Global.turretLVL1_cost:
		Music.play_click()
		turret_selected.emit(1)
		Global.gold -= Global.turretLVL1_cost
		Music.play_build()
		hide()
	else:
		_shake_button(cannon_btn)
		Music.play_error()
	hide()

func _on_button_2_pressed():
	if Global.gold >= Global.turretLVL2_cost:
		Music.play_click()
		turret_selected.emit(2)
		Global.gold -= Global.turretLVL2_cost
		Music.play_build()
		hide()
	else:
		_shake_button(tesla_btn)
		Music.play_error()
	hide()

func _on_button_3_pressed():
	if Global.gold >= Global.turretLVL3_cost:
		Music.play_click()
		turret_selected.emit(3)
		Global.gold -= Global.turretLVL3_cost
		Music.play_build()
		hide()
	else:
		_shake_button(railgun_btn)
		Music.play_error()
	hide()

# Místo $TextureRect.visible = false schováme celé TurretMenu pomocí hide()
func _on_texture_rect_mouse_exited() -> void:
	hide()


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
	
func setup_for_slot(is_railgun_slot: bool) -> void:
	_is_railgun_slot = is_railgun_slot
	_refresh_affordability()

func _set_button_locked(btn: TextureButton, locked: bool) -> void:
	if btn == null:
		return
	btn.disabled = locked
	var price_lbl := btn.get_node_or_null("Label2") as Label
	if locked:
		btn.modulate = Color(0.35, 0.35, 0.35, 0.55)
		if price_lbl:
			price_lbl.modulate = Color(0.6, 0.6, 0.6, 0.7)
	else:
		btn.modulate = Color(1.0, 1.0, 1.0, 1.0)
		if price_lbl:
			price_lbl.modulate = Color(1.0, 1.0, 1.0, 1.0)
