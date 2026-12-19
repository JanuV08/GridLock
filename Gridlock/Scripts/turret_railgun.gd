extends Node2D

@onready var damage_timer: Timer = $DamageTimer
@onready var range_shape: CollisionShape2D = $range_Area2D/CollisionShape2D

var target: Node2D = null
@export var damage_amount = Global.railDMG
@export var cost: int = 500
@export var bullet_scene: PackedScene = preload("res://Scenes/Shell_railgun.tscn")
@export var bullet_speed: float = 1600.0
@export var click_radius: float = 32.0

var show_range: bool = false
var _base_vez_pos: Vector2 = Vector2.ZERO
var _recoil_tween: Tween = null

func _ready() -> void:
	_base_vez_pos = $vez_turrety.position


func _get_enemy_node(body: Node2D) -> Node2D:
	if body == null:
		return null
	if body.has_method("take_damage") or "current_hp" in body:
		return body
	if body.get_parent() != null and (body.get_parent().has_method("take_damage") or "current_hp" in body.get_parent()):
		return body.get_parent()
	return null

func _process(_delta: float) -> void:
	$DamageTimer.wait_time = Global.railSpeed
	if is_instance_valid(target) and not target.get("is_dead"):
		$vez_turrety.look_at(target.global_position)
	else:
		find_target()

func find_target() -> void:
	var overlapping_bodies = $range_Area2D.get_overlapping_bodies()
	target = null
	var highest_hp: int = 0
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
			bullet.damage_amount = Global.railDMG
			bullet.speed = bullet_speed
			bullet.look_at(target.global_position)
			get_tree().current_scene.add_child(bullet)
		else:
			if target.has_method("take_damage"):
				target.take_damage(Global.railDMG)
			elif "current_hp" in target:
				target.current_hp -= Global.railDMG
		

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
			if has_node("sell_Btn"):
				$sell_Btn.visible = false
			queue_redraw()
			
func _on_sell_btn_pressed() -> void:
	var refund: int = roundi(Global.turretLVL3_cost * 0.7)
	Global.gold += refund
	Global.spawn_floating_text(global_position, "+%dg" % refund)
	Music.play_click()
	$".".queue_free()
