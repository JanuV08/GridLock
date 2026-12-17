extends Node2D

signal vez_postavena(cena: int)

@export_flags_2d_physics var blokovane_vrstvy: int # Zaškrtni TurretFootprint + NoBuildZone
@export var kontejner_vezi: Node2D # Např. uzel Turrets se zapnutým Y-Sort

var vybrana_scena: PackedScene = null
var vybrana_cena: int = 0
var vybrany_polomer: float = 20.0
var vybrany_dosah: float = 150.0
var ghost_sprite: Sprite2D = null
var platne_misto: bool = false

var _testovaci_tvar := CircleShape2D.new()

func zacit_stavbu(scena: PackedScene, textura: Texture2D, cena: int, polomer_zakladny: float, dosah: float) -> void:
	zrusit_stavbu()
	vybrana_scena = scena
	vybrana_cena = cena
	vybrany_polomer = polomer_zakladny
	vybrany_dosah = dosah
	_testovaci_tvar.radius = polomer_zakladny

	ghost_sprite = Sprite2D.new()
	ghost_sprite.texture = textura
	add_child(ghost_sprite)

func _physics_process(_delta: float) -> void:
	if not vybrana_scena:
		return

	var pozice := get_global_mouse_position()
	ghost_sprite.global_position = pozice
	platne_misto = je_misto_volne(pozice)
	ghost_sprite.modulate = Color(0.3, 1.0, 0.3, 0.65) if platne_misto else Color(1.0, 0.25, 0.25, 0.65)
	queue_redraw()

func _draw() -> void:
	if not vybrana_scena:
		return

	var lokalni := to_local(ghost_sprite.global_position)
	var vypln := Color(0.3, 1.0, 0.3, 0.18) if platne_misto else Color(1.0, 0.25, 0.25, 0.18)
	var okraj := Color(0.3, 1.0, 0.3, 0.8) if platne_misto else Color(1.0, 0.25, 0.25, 0.8)

	draw_circle(lokalni, vybrany_dosah, vypln)
	draw_arc(lokalni, vybrany_dosah, 0.0, TAU, 48, okraj, 2.0, true)
	draw_arc(lokalni, vybrany_polomer, 0.0, TAU, 24, okraj, 1.5, true)

func je_misto_volne(pozice: Vector2) -> bool:
	var params := PhysicsShapeQueryParameters2D.new()
	params.shape = _testovaci_tvar
	params.transform = Transform2D(0.0, pozice)
	params.collision_mask = blokovane_vrstvy
	params.collide_with_areas = true
	params.collide_with_bodies = true

	var kolize := get_world_2d().direct_space_state.intersect_shape(params, 1)
	return kolize.is_empty()

func _unhandled_input(event: InputEvent) -> void:
	if not vybrana_scena:
		return

	if event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_RIGHT:
			zrusit_stavbu()
		elif event.button_index == MOUSE_BUTTON_LEFT and platne_misto:
			var vez := vybrana_scena.instantiate() as Node2D
			vez.global_position = ghost_sprite.global_position
			var cil := kontejner_vezi if kontejner_vezi else get_parent()
			cil.add_child(vez)
			vez_postavena.emit(vybrana_cena)

			if not Input.is_key_pressed(KEY_SHIFT):
				zrusit_stavbu()
	elif event is InputEventKey and event.pressed and event.keycode == KEY_ESCAPE:
		zrusit_stavbu()

func zrusit_stavbu() -> void:
	vybrana_scena = null
	if ghost_sprite:
		ghost_sprite.queue_free()
		ghost_sprite = null
	queue_redraw()
