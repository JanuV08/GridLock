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
		queue_free()
