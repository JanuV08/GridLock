extends Node2D

@onready var damage_timer: Timer = $DamageTimer
@onready var range_shape: CollisionShape2D = $range_Area2D/CollisionShape2D

var target: Node2D = null
@export var damage_amount = Global.cannonDMG
@export var cost: int = 100
@export var bullet_scene: PackedScene = preload("res://Scenes/Shell_canon.tscn")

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
	$DamageTimer.wait_time = Global.cannonSpeed
	if is_instance_valid(target) and not target.get("is_dead"):
		$vez_turrety.look_at(target.global_position)
		$vez_turrety.rotation += deg_to_rad(180)
	else:
		find_target()

func find_target() -> void:
	var overlapping_bodies = $range_Area2D.get_overlapping_bodies()
	
	target = null
	var closest_dist: float = INF
	
	for body in overlapping_bodies:
		var enemy = _get_enemy_node(body)
		if enemy != null and not enemy.get("is_dead"):
			var dist: float = global_position.distance_to(enemy.global_position)
			if dist < closest_dist:
				closest_dist = dist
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
		_play_recoil(target.global_position)
		_spawn_muzzle_flash($vez_turrety/Marker2D.global_position, target.global_position)
		if bullet_scene != null:
			var bullet = bullet_scene.instantiate()
			bullet.global_position = $vez_turrety/Marker2D.global_position
			bullet.target = target
			bullet.target_pos = target.global_position
			bullet.damage_amount = Global.cannonDMG
			bullet.look_at(target.global_position)
			get_tree().current_scene.add_child(bullet)
		else:
			if target.has_method("take_damage"):
				target.take_damage(Global.cannonDMG)
			elif "current_hp" in target:
				target.current_hp -= Global.cannonDMG
		

func _play_recoil(target_pos: Vector2) -> void:
	if _recoil_tween and _recoil_tween.is_valid():
		_recoil_tween.kill()
	var dir: Vector2 = (target_pos - global_position).normalized()
	_recoil_tween = create_tween()
	_recoil_tween.tween_property($vez_turrety, "position", _base_vez_pos - dir * 5.0, 0.04)
	_recoil_tween.tween_property($vez_turrety, "position", _base_vez_pos, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _spawn_muzzle_flash(muzzle_pos: Vector2, target_pos: Vector2) -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	var flash := Polygon2D.new()
	flash.polygon = PackedVector2Array([Vector2(10, 0), Vector2(0, 4), Vector2(-4, 0), Vector2(0, -4)])
	flash.color = Color(2.5, 1.8, 0.5, 1.0)
	flash.global_position = muzzle_pos
	flash.rotation = (target_pos - muzzle_pos).angle()
	flash.z_index = 14
	scene_root.add_child(flash)
	var t := flash.create_tween()
	t.set_parallel(true)
	t.tween_property(flash, "scale", Vector2(0.1, 0.1), 0.07)
	t.tween_property(flash, "modulate:a", 0.0, 0.07)
	t.chain().tween_callback(flash.queue_free)

func toggle_range() -> void:
	show_range = not show_range
	queue_redraw()

func _draw() -> void:
	if not show_range or not range_shape:
		return
	
	var circle := range_shape.shape as CircleShape2D
	if circle:
		draw_circle(Vector2.ZERO, circle.radius, Color(0.0, 0.9, 1.0, 0.12))
		draw_arc(Vector2.ZERO, circle.radius, 0, TAU, 64, Color(0.0, 0.9, 1.0, 0.85), 2.0)

@export var click_radius: float = 32.0

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var dist := global_position.distance_to(get_global_mouse_position())
		if dist <= click_radius:
			toggle_range()
		elif show_range:
			show_range = false
			queue_redraw()
