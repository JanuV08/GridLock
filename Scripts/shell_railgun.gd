extends Area2D

var target: Node2D = null
var target_pos: Vector2
var damage_amount: int = 0
var speed: float = 600.0
var hit_distance: float = 10.0

func _process(delta: float) -> void:
	if not is_instance_valid(target) or target.get("is_dead"):
		queue_free()
		return

	target_pos = target.global_position
	look_at(target_pos)
	global_position = global_position.move_toward(target_pos, speed * delta)

	if global_position.distance_to(target_pos) <= hit_distance:
		if target.has_method("take_damage"):
			target.take_damage(damage_amount)
		elif "current_hp" in target:
			target.current_hp -= damage_amount
			if target.current_hp <= 0:
				target.queue_free()
		_spawn_impact_sparks(target_pos)
		if damage_amount >= 100:
			Global.spawn_floating_text(target_pos + Vector2(0, -14), str(damage_amount) + "!", Color(0.3, 0.95, 1.0), 22)
		queue_free()

func _spawn_impact_sparks(pos: Vector2) -> void:
	var scene_root := get_tree().current_scene
	if scene_root == null:
		return
	var p := CPUParticles2D.new()
	p.global_position = pos
	p.z_index = 15
	p.one_shot = true
	p.emitting = true
	p.amount = 14
	p.lifetime = 0.22
	p.explosiveness = 1.0
	p.spread = 180.0
	p.gravity = Vector2.ZERO
	p.initial_velocity_min = 90.0
	p.initial_velocity_max = 200.0
	p.scale_amount_min = 2.5
	p.scale_amount_max = 4.5
	p.color = Color(0.3, 2.0, 3.0, 1.0)
	scene_root.add_child(p)
	p.finished.connect(p.queue_free)
