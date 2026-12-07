class_name EnemyLVL3
extends Node2D

@onready var animated_sprite: AnimatedSprite2D = $CharacterBody2D/AnimatedSprite2D
@onready var health_bar: ProgressBar = $CharacterBody2D/ProgressBar
@onready var death_particles: CPUParticles2D = $CharacterBody2D/DeathParticles

const VYBUCH_SCENE: PackedScene = preload("res://Scenes/vybuch_budovy.tscn")

var last_position: Vector2 = Vector2.ZERO
var is_dead: bool = false
var _base_sprite_scale: Vector2 = Vector2.ONE
var _squash_tween: Tween = null

@export var damage_to_base : int = 3
@export var enemy_type: String = "lvl3"

@export var max_hp: int = 750
var current_hp: int
@export var speed: float = 48.0

func _ready() -> void:
	last_position = global_position
	current_hp = max_hp
	health_bar.max_value = max_hp
	health_bar.value = current_hp
	if is_instance_valid(animated_sprite):
		_base_sprite_scale = animated_sprite.scale

func _process(_delta: float) -> void:
	if is_dead or not is_instance_valid(animated_sprite):
		return

	health_bar.value = current_hp
	
	var movement_vector: Vector2 = global_position - last_position
	update_animation(movement_vector)
	last_position = global_position

func take_damage(amount: int) -> void:
	if is_dead:
		return
		
	current_hp -= amount
	$CharacterBody2D/hit.pitch_scale = randf_range(0.9, 1.12)
	$CharacterBody2D/hit.play()
	
	if is_instance_valid(health_bar):
		health_bar.value = current_hp
		
	if current_hp <= 0:
		die()
		return

	if is_instance_valid(animated_sprite):
		if _squash_tween and _squash_tween.is_valid():
			_squash_tween.kill()
		animated_sprite.scale = Vector2(_base_sprite_scale.x * 1.18, _base_sprite_scale.y * 0.84)
		_squash_tween = create_tween()
		_squash_tween.tween_property(animated_sprite, "scale", _base_sprite_scale, 0.09).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		
	modulate = Color(3.0, 3.0, 3.0)
	get_tree().create_timer(0.1).timeout.connect(func():
		if is_instance_valid(self) and not is_dead:
			modulate = Color(1, 1, 1)
	)

func die() -> void:
	Music.play_enemy_death(enemy_type)
	is_dead = true
	Global.enemyCount -= 1
	Global.enemiesKilled += 1
	Global.gold += 65
	Music.play_enemy_death(enemy_type)
	Global.spawn_floating_text(global_position, "+65g", Color(1.0, 0.88, 0.25), 28)

	var scene_root := get_tree().current_scene
	if scene_root:
		var vybuch := VYBUCH_SCENE.instantiate()
		vybuch.global_position = global_position
		vybuch.scale = Vector2(0.55, 0.55)
		vybuch.z_index = 12
		scene_root.add_child(vybuch)
		vybuch.emitting = true
		for jiskry in vybuch.get_children():
			if jiskry is CPUParticles2D:
				jiskry.emitting = true
		vybuch.finished.connect(vybuch.queue_free)
		if scene_root.has_method("shake_screen"):
			scene_root.shake_screen(6.0, 0.16)
	
	# Vypneme pohyb a kolizi, aby do něj už věže nestřílely
	set_process(false)
	if has_node("CharacterBody2D/CollisionShape2D"):
		$CharacterBody2D/CollisionShape2D.set_deferred("disabled", true)
	
	# Schováme robota a healthbar
	if is_instance_valid(animated_sprite):
		animated_sprite.visible = false
	if is_instance_valid(health_bar):
		health_bar.visible = false
	modulate = Color(1, 1, 1)
	
	# Odpálíme jiskry a po dohrání smažeme
	if is_instance_valid(death_particles):
		death_particles.emitting = true
		await get_tree().create_timer(0.35).timeout
		
	queue_free()

func update_animation(dir: Vector2) -> void:
	if not is_instance_valid(animated_sprite) or animated_sprite.sprite_frames == null:
		return

	if dir.length() < 0.1:
		animated_sprite.stop()
		return

	var frames: SpriteFrames = animated_sprite.sprite_frames

	if abs(dir.x) > abs(dir.y):
		if frames.has_animation("walk_side"):
			animated_sprite.play("walk_side")
		animated_sprite.flip_h = dir.x < 0
	else:
		animated_sprite.flip_h = false
		if dir.y > 0 and frames.has_animation("walk_down"):
			animated_sprite.play("walk_down")
		elif dir.y <= 0 and frames.has_animation("walk_up"):
			animated_sprite.play("walk_up")
