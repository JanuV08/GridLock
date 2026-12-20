extends Node2D

const SHADOW_CYAN := Color("00e5ff")
const SHADOW_PINK := Color("ff007a")

@onready var damage_timer: Timer = $DamageTimer
@onready var range_shape: CollisionShape2D = $range_Area2D/CollisionShape2D

var target: Node2D = null
@export var damage_amount = Global.railDMG
@export var reload_speed = Global.railSpeed
@export var cost: int = Global.turretLVL3_cost
@export var bullet_scene: PackedScene = preload("res://Scenes/Shell_railgun.tscn")
@export var bullet_speed: float = 1600.0
@export var click_radius: float = 32.0

var refund: int = 0
var show_range: bool = false
var _base_vez_pos: Vector2 = Vector2.ZERO
var _recoil_tween: Tween = null

var raildmg: int = 0
var railspeed: int = 0

func _ready() -> void:
	_base_vez_pos = $vez_turrety.position
	if $vez_turrety.material != null:
		$vez_turrety.material = $vez_turrety.material.duplicate()
	update_labels()
	_aktualizuj_barvy()

func _aktualizuj_barvy() -> void:
	var mat := $vez_turrety.material as ShaderMaterial
	if mat == null:
		return
	mat.set_shader_parameter("dmg_progress", float(raildmg) / 3.0)
	mat.set_shader_parameter("reload_progress", float(railspeed) / 3.0)

func update_labels() -> void:
	var safe_reload: float = maxf(reload_speed, 0.05)
	$DamageTimer.wait_time = safe_reload
	$Upgrades/DPS.text = str(roundi(damage_amount / safe_reload)) + " DPS"
	refund = roundi(cost * 0.7)
	$sell_Btn/Label2.text = "+" + str(refund)

func _get_enemy_node(body: Node2D) -> Node2D:
	if body == null:
		return null
	if body.has_method("take_damage") or "current_hp" in body:
		return body
	if body.get_parent() != null and (body.get_parent().has_method("take_damage") or "current_hp" in body.get_parent()):
		return body.get_parent()
	return null

func _process(_delta: float) -> void:
	if is_instance_valid(target) and not target.get("is_dead"):
		$vez_turrety.look_at(target.global_position)
	else:
		find_target()

func find_target() -> void:
	var overlapping_bodies = $range_Area2D.get_overlapping_bodies()
	target = null
	var highest_hp: float = 0.0
	for body in overlapping_bodies:
		var enemy = _get_enemy_node(body)
		if enemy != null and not enemy.get("is_dead") and "current_hp" in enemy:
			if enemy.current_hp > highest_hp:
				highest_hp = enemy.current_hp
				target = enemy

	if target != null:
		if damage_timer.is_stopped():
			damage_timer.start()
	else:
		damage_timer.stop()

func _on_range_area_2d_body_entered(_body: Node2D) -> void:
	find_target()

func _on_range_area_2d_body_exited(body: Node2D) -> void:
	var enemy = _get_enemy_node(body)
	if enemy == target or body == target:
		target = null
		find_target()

func _on_damage_timer_timeout() -> void:
	find_target()
	if is_instance_valid(target) and not target.get("is_dead"):
		$fire.pitch_scale = randf_range(0.92, 1.08)
		$fire.volume_db = randf_range(-1.5, 1.5)
		$fire.play()
		var muzzle_pos: Vector2 = $vez_turrety/Marker2D.global_position
		_play_recoil(target.global_position)
		_spawn_muzzle_flash(muzzle_pos, target.global_position)
		_spawn_rail_tracer(muzzle_pos, target.global_position)
		var scene_root := get_tree().current_scene
		if scene_root and scene_root.has_method("shake_screen"):
			scene_root.shake_screen(4.5, 0.12)
		if bullet_scene != null:
			var bullet = bullet_scene.instantiate()
			bullet.global_position = muzzle_pos
			bullet.target = target
			bullet.target_pos = target.global_position
			bullet.damage_amount = damage_amount
			bullet.speed = bullet_speed
			bullet.look_at(target.global_position)
			get_tree().current_scene.add_child(bullet)
		else:
			if target.has_method("take_damage"):
				target.take_damage(damage_amount)
			elif "current_hp" in target:
				target.current_hp -= damage_amount

func _play_recoil(target_pos: Vector2) -> void:
	if _recoil_tween and _recoil_tween.is_valid():
		_recoil_tween.kill()
	var dir: Vector2 = (target_pos - global_position).normalized()
	_recoil_tween = create_tween()
	_recoil_tween.tween_property($vez_turrety, "position", _base_vez_pos - dir * 10.0, 0.04)
	_recoil_tween.tween_property($vez_turrety, "position", _base_vez_pos, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _spawn_muzzle_flash(muzzle_pos: Vector2, target_pos: Vector2) -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	var flash := Polygon2D.new()
	flash.polygon = PackedVector2Array([Vector2(14, 0), Vector2(0, 5), Vector2(-5, 0), Vector2(0, -5)])
	flash.color = Color(0.4, 2.2, 3.0, 1.0)
	flash.global_position = muzzle_pos
	flash.rotation = (target_pos - muzzle_pos).angle()
	flash.z_index = 16
	scene_root.add_child(flash)
	var t := flash.create_tween()
	t.set_parallel(true)
	t.tween_property(flash, "scale", Vector2(0.1, 0.1), 0.08)
	t.tween_property(flash, "modulate:a", 0.0, 0.08)
	t.chain().tween_callback(flash.queue_free)

func _spawn_rail_tracer(from_pos: Vector2, to_pos: Vector2) -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	for layer in [
		{"width": 5.0, "color": Color(0.2, 1.6, 3.0, 0.9)},
		{"width": 2.0, "color": Color(2.5, 2.5, 2.5, 1.0)},
	]:
		var line := Line2D.new()
		line.width = layer["width"]
		line.default_color = layer["color"]
		line.z_index = 15
		line.add_point(from_pos)
		line.add_point(to_pos)
		scene_root.add_child(line)
		var t := line.create_tween()
		t.set_parallel(true)
		t.tween_property(line, "width", 0.0, 0.22)
		t.tween_property(line, "modulate:a", 0.0, 0.22)
		t.chain().tween_callback(line.queue_free)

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

func _on_rail_dmg_btn_pressed() -> void:
	match raildmg:
		0:
			if Global.gold >= 350:
				Music.play_click()
				Global.gold -= 350
				cost += 350
				raildmg = 1
				damage_amount += 15
				$Upgrades/Cost.text = "550"
				$Upgrades/Count.text = "1/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		1:
			if Global.gold >= 550:
				Music.play_click()
				Global.gold -= 550
				cost += 550
				raildmg = 2
				damage_amount += 20
				$Upgrades/Cost.text = "850"
				$Upgrades/Count.text = "2/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		2:
			if Global.gold >= 850:
				Music.play_click()
				Global.gold -= 850
				cost += 850
				raildmg = 3
				damage_amount += 30
				$Upgrades/Cost.text = "MAX"
				$Upgrades/Count.text = "3/3"
				update_labels()
				_aktualizuj_barvy()
				$Upgrades/RailDmgBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
				$Upgrades/RailDmgBtn.disabled = true
			else:
				Music.play_error()

func _on_rail_speed_btn_pressed() -> void:
	match railspeed:
		0:
			if Global.gold >= 320:
				Music.play_click()
				Global.gold -= 320
				cost += 320
				railspeed = 1
				reload_speed = maxf(reload_speed - 0.15, 0.05)
				$Upgrades/Cost2.text = "500"
				$Upgrades/Count2.text = "1/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		1:
			if Global.gold >= 500:
				Music.play_click()
				Global.gold -= 500
				cost += 500
				railspeed = 2
				reload_speed = maxf(reload_speed - 0.15, 0.05)
				$Upgrades/Cost2.text = "750"
				$Upgrades/Count2.text = "2/3"
				update_labels()
				_aktualizuj_barvy()
			else:
				Music.play_error()
		2:
			if Global.gold >= 750:
				Music.play_click()
				Global.gold -= 750
				cost += 750
				railspeed = 3
				reload_speed = maxf(reload_speed - 0.20, 0.05)
				$Upgrades/Cost2.text = "MAX"
				$Upgrades/Count2.text = "3/3"
				update_labels()
				_aktualizuj_barvy()
				$Upgrades/RailSpeedBtn/Label2.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
				$Upgrades/RailSpeedBtn.disabled = true
			else:
				Music.play_error()

func _on_rail_dmg_btn_mouse_entered() -> void:
	if not $Upgrades/RailDmgBtn.disabled:
		$Upgrades/RailDmgBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_PINK)

func _on_rail_dmg_btn_mouse_exited() -> void:
	$Upgrades/RailDmgBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_CYAN)

func _on_rail_speed_btn_mouse_entered() -> void:
	if not $Upgrades/RailSpeedBtn.disabled:
		$Upgrades/RailSpeedBtn/Label2.add_theme_color_override("font_shadow_color", SHADOW_PINK)

func _on_rail_speed_btn_mouse_exited() -> void:
	$Upgrades/RailSpeedBtn/Label2.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
