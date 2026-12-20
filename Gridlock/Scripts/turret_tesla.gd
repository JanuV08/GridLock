extends Node2D

const SHADOW_CYAN := Color("00e5ff")
const SHADOW_PINK := Color("ff007a")

@onready var damage_timer: Timer = $DamageTimer
@onready var range_shape: CollisionShape2D = $attackRange/CollisionShape2D

@export var damage_amount = Global.teslaDMG
@export var reload_speed = Global.teslaSpeed
@export var cost: int = Global.turretLVL2_cost
@export var click_radius: float = 32.0
@export var max_upgrade_lvl: int = 3
@export var sprite_node: CanvasItem # Volitelně přetáhni uzel se spritem/animací Tesly

var enemies_in_range: Array = []
var refund: int = 0
var show_range: bool = false
var tesladmg: int = 0
var teslaspeed: int = 0
var _shader_mat: ShaderMaterial = null

func _ready() -> void:
	_shader_mat = _find_and_duplicate_shader()
	update_labels()
	_aktualizuj_barvy()

func _find_and_duplicate_shader() -> ShaderMaterial:
	if sprite_node != null and sprite_node.material is ShaderMaterial:
		var mat := sprite_node.material.duplicate() as ShaderMaterial
		sprite_node.material = mat
		return mat
	for child in get_children():
		if (child is Sprite2D or child is AnimatedSprite2D) and child.material is ShaderMaterial:
			var mat := child.material.duplicate() as ShaderMaterial
			child.material = mat
			return mat
	return null

func _aktualizuj_barvy() -> void:
	if _shader_mat == null:
		return
	var max_lvl: float = float(maxi(max_upgrade_lvl, 1))
	_shader_mat.set_shader_parameter("dmg_progress", float(tesladmg) / max_lvl)
	_shader_mat.set_shader_parameter("reload_progress", float(teslaspeed) / max_lvl)

func update_labels() -> void:
	var safe_reload: float = maxf(reload_speed, 0.05)
	damage_timer.wait_time = safe_reload
	$Upgrades/DPS.text = str(roundi(damage_amount / safe_reload)) + " DPS"
	refund = roundi(cost * 0.7)
	$sell_Btn/Label2.text = "+" + str(refund)

func _get_enemy_node(body: Node2D) -> Node2D:
	if body == null:
		return null

	if body.has_method("take_damage"):
		return body

	var parent := body.get_parent() as Node2D
	if parent != null and parent.has_method("take_damage"):
		return parent

	if body.is_in_group("enemy"):
		return body
	if parent != null and parent.is_in_group("enemy"):
		return parent

	return null

func _on_attack_range_body_entered(body: Node2D) -> void:
	var enemy: Node2D = _get_enemy_node(body)
	if enemy != null and not enemy.get("is_dead") and not enemy in enemies_in_range:
		enemies_in_range.append(enemy)
		if damage_timer.is_stopped():
			damage_timer.start()

func _on_attack_range_body_exited(body: Node2D) -> void:
	var enemy: Node2D = _get_enemy_node(body)
	if enemy != null and enemy in enemies_in_range:
		enemies_in_range.erase(enemy)
	elif body in enemies_in_range:
		enemies_in_range.erase(body)

	_clean_enemies_array()

func _on_damage_timer_timeout() -> void:
	_clean_enemies_array()

	if enemies_in_range.is_empty():
		damage_timer.stop()
		return

	var hit_count: int = 0
	for enemy in enemies_in_range.duplicate():
		if is_instance_valid(enemy) and not enemy.get("is_dead"):
			hit_count += 1
			_spawn_lightning(enemy.global_position)
			if enemy.has_method("take_damage"):
				enemy.take_damage(damage_amount)
			elif "current_hp" in enemy:
				enemy.current_hp -= damage_amount

	if hit_count > 0:
		$fire.pitch_scale = clampf(0.92 + hit_count * 0.05, 0.92, 1.35) + randf_range(-0.03, 0.03)
		$fire.volume_db = randf_range(-1.5, 1.0)
		$fire.play()

func _spawn_lightning(target_pos: Vector2) -> void:
	var dmg_ratio: float = clampf(float(tesladmg) / float(maxi(max_upgrade_lvl, 1)), 0.0, 1.0)

	var outer_bolt := Line2D.new()
	outer_bolt.width = 3.0
	outer_bolt.default_color = Color(0.2, 1.8, 3.0, 1.0).lerp(Color(2.0, 0.3, 3.0, 1.0), dmg_ratio)
	add_child(outer_bolt)

	var inner_bolt := Line2D.new()
	inner_bolt.width = 1.0
	inner_bolt.default_color = Color(2.5, 2.5, 2.5, 1.0)
	add_child(inner_bolt)

	var start := Vector2(0, -10)
	var end := to_local(target_pos)

	outer_bolt.add_point(start)
	inner_bolt.add_point(start)

	for i in range(1, 4):
		var mid: Vector2 = start.lerp(end, float(i) / 4.0)
		mid += Vector2(randf_range(-8, 8), randf_range(-8, 8))
		outer_bolt.add_point(mid)
		inner_bolt.add_point(mid)

	outer_bolt.add_point(end)
	inner_bolt.add_point(end)

	await get_tree().create_timer(0.1).timeout
	if is_instance_valid(outer_bolt):
		outer_bolt.queue_free()
	if is_instance_valid(inner_bolt):
		inner_bolt.queue_free()

func _clean_enemies_array() -> void:
	enemies_in_range = enemies_in_range.filter(func(e): return is_instance_valid(e) and not e.get("is_dead"))
	if enemies_in_range.is_empty() and not damage_timer.is_stopped():
		damage_timer.stop()

func toggle_range() -> void:
	show_range = not show_range
	$sell_Btn.visible = show_range
	$Upgrades.visible = show_range
	queue_redraw()

func _draw() -> void:
	if not show_range or not range_shape:
		return

	var circle := range_shape.shape as CircleShape2D
	if circle:
		draw_circle(Vector2.ZERO, circle.radius, Color(0.0, 0.9, 1.0, 0.12))
		draw_arc(Vector2.ZERO, circle.radius, 0, TAU, 64, Color(0.0, 0.9, 1.0, 0.85), 2.0)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var dist := global_position.distance_to(get_global_mouse_position())
		if dist <= click_radius:
			toggle_range()
		elif show_range:
			show_range = false
			$sell_Btn.visible = false
			$Upgrades.visible = false
			queue_redraw()

func _on_sell_btn_pressed() -> void:
	refund = roundi(cost * 0.7)
	Global.gold += refund
	Global.spawn_floating_text(global_position, "+%dg" % refund)
	Music.play_click()
	queue_free()

func _on_tesla_dmg_btn_pressed() -> void:
	match tesladmg:
		0:
			if Global.gold >= 220:
				Music.play_click()
				Global.gold -= 220
				cost += 220
				tesladmg = 1
				damage_amount += 1
				$Upgrades/Cost.text = "380"
				$Upgrades/Count.text = "1/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		1:
			if Global.gold >= 380:
				Music.play_click()
				Global.gold -= 380
				cost += 380
				tesladmg = 2
				damage_amount += 1
				$Upgrades/Cost.text = "600"
				$Upgrades/Count.text = "2/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		2:
			if Global.gold >= 600:
				Music.play_click()
				Global.gold -= 600
				cost += 600
				tesladmg = 3
				damage_amount += 2
				$Upgrades/Cost.text = "MAX"
				$Upgrades/Count.text = "3/3"
				update_labels()
				_aktualizuj_barvy()
				$Upgrades/TeslaDmgBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
				$Upgrades/TeslaDmgBtn.disabled = true
			else:
				Music.play_error()

func _on_tesla_speed_btn_pressed() -> void:
	match teslaspeed:
		0:
			if Global.gold >= 200:
				Music.play_click()
				Global.gold -= 200
				cost += 200
				teslaspeed = 1
				reload_speed = maxf(reload_speed - 0.06, 0.05)
				$Upgrades/Cost2.text = "340"
				$Upgrades/Count2.text = "1/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		1:
			if Global.gold >= 340:
				Music.play_click()
				Global.gold -= 340
				cost += 340
				teslaspeed = 2
				reload_speed = maxf(reload_speed - 0.06, 0.05)
				$Upgrades/Cost2.text = "520"
				$Upgrades/Count2.text = "2/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		2:
			if Global.gold >= 520:
				Music.play_click()
				Global.gold -= 520
				cost += 520
				teslaspeed = 3
				reload_speed = maxf(reload_speed - 0.08, 0.05)
				$Upgrades/Cost2.text = "MAX"
				$Upgrades/Count2.text = "3/3"
				update_labels()
				_aktualizuj_barvy()
				$Upgrades/TeslaSpeedBtn/Label2.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
				$Upgrades/TeslaSpeedBtn.disabled = true
			else:
				Music.play_error()

func _on_tesla_dmg_btn_mouse_entered() -> void:
	if not $Upgrades/TeslaDmgBtn.disabled:
		$Upgrades/TeslaDmgBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_PINK)

func _on_tesla_dmg_btn_mouse_exited() -> void:
	$Upgrades/TeslaDmgBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_CYAN)

func _on_tesla_speed_btn_mouse_entered() -> void:
	if not $Upgrades/TeslaSpeedBtn.disabled:
		$Upgrades/TeslaSpeedBtn/Label2.add_theme_color_override("font_shadow_color", SHADOW_PINK)

func _on_tesla_speed_btn_mouse_exited() -> void:
	$Upgrades/TeslaSpeedBtn/Label2.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
