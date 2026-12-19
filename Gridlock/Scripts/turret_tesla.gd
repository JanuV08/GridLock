extends Node2D

@onready var damage_timer = $DamageTimer
@onready var range_shape: CollisionShape2D = $attackRange/CollisionShape2D


var enemies_in_range: Array = []
var damage_amount = Global.teslaDMG
@export var cost: int = 220
@export var click_radius: float = 32.0

func _process(_delta: float) -> void:
	$DamageTimer.wait_time = Global.teslaSpeed

func _get_enemy_node(body: Node2D) -> Node2D:
	if body == null:
		return null
		
	if body.has_method("take_damage"):
		return body
		
	var parent = body.get_parent()
	if parent != null and parent.has_method("take_damage"):
		return parent
		
	if body.is_in_group("enemy"):
		return body
	if parent != null and parent.is_in_group("enemy"):
		return parent
		
	return null

func _on_attack_range_body_entered(body: Node2D) -> void:
	var enemy = _get_enemy_node(body)
	
	if enemy and not enemy in enemies_in_range:
		enemies_in_range.append(enemy)

		if damage_timer.is_stopped():
			damage_timer.start()

func _on_attack_range_body_exited(body: Node2D) -> void:
	var enemy = _get_enemy_node(body)
	
	if enemy in enemies_in_range:
		enemies_in_range.erase(enemy)
	elif body in enemies_in_range:
		enemies_in_range.erase(body)
		
	_clean_enemies_array()

func _on_damage_timer_timeout() -> void:
	_clean_enemies_array()
	
	if enemies_in_range.is_empty():
		damage_timer.stop()
		return
		
	var hit_any: bool = false
	for enemy in enemies_in_range.duplicate():
		if is_instance_valid(enemy):
			hit_any = true
			_spawn_lightning(enemy.global_position)
			if enemy.has_method("take_damage"):
				enemy.take_damage(Global.teslaDMG)
			elif "current_hp" in enemy:
				enemy.current_hp -= Global.teslaDMG

	if hit_any:
		$fire.pitch_scale = clampf(0.92 + enemies_in_range.size() * 0.05, 0.92, 1.35) + randf_range(-0.03, 0.03)
		$fire.volume_db = randf_range(-1.5, 1.0)
		$fire.play()

func _spawn_lightning(target_pos: Vector2) -> void:
	var outer_bolt = Line2D.new()
	outer_bolt.width = 3.0
	outer_bolt.default_color = Color(0.2, 1.8, 3.0, 1.0)
	add_child(outer_bolt)
	
	var inner_bolt = Line2D.new()
	inner_bolt.width = 1.0
	inner_bolt.default_color = Color(2.5, 2.5, 2.5, 1.0)
	add_child(inner_bolt)
	
	var start = Vector2(0, -10)
	var end = to_local(target_pos)
	
	outer_bolt.add_point(start)
	inner_bolt.add_point(start)
	
	for i in range(1, 4):
		var mid = start.lerp(end, float(i) / 4.0)
		mid += Vector2(randf_range(-8, 8), randf_range(-8, 8))
		outer_bolt.add_point(mid)
		inner_bolt.add_point(mid)
		
	outer_bolt.add_point(end)
	inner_bolt.add_point(end)
	
	await get_tree().create_timer(0.1).timeout
	outer_bolt.queue_free()
	inner_bolt.queue_free()

func _clean_enemies_array() -> void:
	enemies_in_range = enemies_in_range.filter(func(e): return is_instance_valid(e))
	if enemies_in_range.is_empty() and not damage_timer.is_stopped():
		damage_timer.stop()

var show_range: bool = false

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
	var refund: int = roundi(Global.turretLVL2_cost * 0.7)
	Global.gold += refund
	Global.spawn_floating_text(global_position, "+%dg" % refund)
	Music.play_click()
	$".".queue_free()
