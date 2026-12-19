extends Control

const BANNER_FONT: Font = preload("res://assets/fonts/MidnightLetters-Regular.ttf")
const BLUR_SHADER: Shader = preload("res://Shaders/main_menu_blur.gdshader")

@onready var gold_label: Label = $ColorRect/gold
@onready var gold_icon: Sprite2D = $ColorRect/goldIcon
@onready var health_bar: TextureProgressBar = $ColorRect/HealthBar

var _prev_gold: int = -1
var _prev_health: int = -1

var _gold_base_scale: Vector2 = Vector2.ONE
var _gold_icon_base_scale: Vector2 = Vector2.ONE
var _hp_bar_base_pos: Vector2 = Vector2.ZERO

var _gold_tween: Tween = null
var _hp_tween: Tween = null
var _hp_shake_tween: Tween = null
var _vignette_tween: Tween = null
var _banner_tween: Tween = null

var _hud_layer: CanvasLayer
var _vignette: ColorRect
var _top_bar_panel: Control
var _wave_counter_label: Label
var _banner_box: VBoxContainer
var _banner_title: Label
var _banner_sub: Label

func _ready() -> void:
	Engine.time_scale = 1.0
	process_mode = Node.PROCESS_MODE_ALWAYS

	if has_node("ColorRect/GameSpeed"):
		$ColorRect/GameSpeed.pivot_offset = $ColorRect/GameSpeed.size / 2.0

	if has_node("labelHP"):
		$labelHP.visible = false

	gold_label.pivot_offset = gold_label.size / 2.0
	_gold_base_scale = gold_label.scale
	_gold_icon_base_scale = gold_icon.scale
	_hp_bar_base_pos = health_bar.position

	_build_screen_overlay()
	sync_initial_state()

func _build_screen_overlay() -> void:
	_hud_layer = CanvasLayer.new()
	_hud_layer.layer = 5
	_hud_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_hud_layer)

	_vignette = ColorRect.new()
	_vignette.set_anchors_preset(Control.PRESET_FULL_RECT)
	_vignette.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_vignette.color = Color(1.0, 0.05, 0.2, 0.0)
	_hud_layer.add_child(_vignette)

	_top_bar_panel = Control.new()
	_top_bar_panel.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_top_bar_panel.offset_left = -220.0
	_top_bar_panel.offset_top = 10.0
	_top_bar_panel.offset_right = 220.0
	_top_bar_panel.offset_bottom = 58.0
	_top_bar_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud_layer.add_child(_top_bar_panel)

	var blur_bg := ColorRect.new()
	blur_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	blur_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var blur_mat := ShaderMaterial.new()
	blur_mat.shader = BLUR_SHADER
	blur_mat.set_shader_parameter("blur_amount", 2.0)
	blur_bg.material = blur_mat
	_top_bar_panel.add_child(blur_bg)

	var tint_bg := ColorRect.new()
	tint_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	tint_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tint_bg.color = Color(0.03, 0.06, 0.12, 0.50)
	_top_bar_panel.add_child(tint_bg)

	var border := ReferenceRect.new()
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	border.border_color = Color(0.0, 0.8980392, 1.0, 1.0)
	border.border_width = 1.5
	border.editor_only = false
	_top_bar_panel.add_child(border)

	_wave_counter_label = Label.new()
	_wave_counter_label.set_anchors_preset(Control.PRESET_FULL_RECT)
	_wave_counter_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_wave_counter_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_wave_counter_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_wave_counter_label.add_theme_font_override("font", BANNER_FONT)
	_wave_counter_label.add_theme_font_size_override("font_size", 24)
	_wave_counter_label.add_theme_color_override("font_color", Color(0.25, 0.85, 1.0))
	_wave_counter_label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	_wave_counter_label.add_theme_constant_override("outline_size", 4)
	_wave_counter_label.text = "LEVEL 1  |  WAVE 1 / 3"
	_top_bar_panel.add_child(_wave_counter_label)

	_banner_box = VBoxContainer.new()
	_banner_box.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_banner_box.offset_left = -420.0
	_banner_box.offset_top = 74.0
	_banner_box.offset_right = 420.0
	_banner_box.offset_bottom = 185.0
	_banner_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_box.modulate.a = 0.0
	_hud_layer.add_child(_banner_box)

	_banner_title = Label.new()
	_banner_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_title.add_theme_font_override("font", BANNER_FONT)
	_banner_title.add_theme_font_size_override("font_size", 42)
	_banner_title.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_banner_title.add_theme_constant_override("outline_size", 6)
	_banner_box.add_child(_banner_title)

	_banner_sub = Label.new()
	_banner_sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_banner_sub.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_banner_sub.add_theme_font_override("font", BANNER_FONT)
	_banner_sub.add_theme_font_size_override("font_size", 20)
	_banner_sub.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	_banner_sub.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.95))
	_banner_sub.add_theme_constant_override("outline_size", 4)
	_banner_box.add_child(_banner_sub)

func sync_initial_state() -> void:
	_prev_gold = Global.gold
	_prev_health = Global.health
	gold_label.text = str(Global.gold)
	health_bar.max_value = Global.max_health
	health_bar.value = Global.health
	$ColorRect/HealthBar/HP.text = str(Global.health) + " / " + str(Global.max_health)

func _process(_delta: float) -> void:
	gold_label.text = str(Global.gold)
	health_bar.max_value = Global.max_health
	$ColorRect/HealthBar/HP.text = str(Global.health) + " / " + str(Global.max_health)

	if _prev_gold != Global.gold:
		var gained := Global.gold > _prev_gold
		_prev_gold = Global.gold
		_animate_gold(gained)

	if _prev_health != Global.health:
		var lost := Global.health < _prev_health
		_prev_health = Global.health
		_animate_health(lost)

func _animate_gold(gained: bool) -> void:
	if _gold_tween and _gold_tween.is_valid():
		_gold_tween.kill()
	gold_label.pivot_offset = gold_label.size / 2.0
	_gold_tween = create_tween()
	_gold_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_gold_tween.set_parallel(true)
	if gained:
		gold_label.scale = _gold_base_scale * 1.25
		gold_icon.scale = _gold_icon_base_scale * 1.22
		gold_label.modulate = Color(1.6, 1.4, 0.4)
		_gold_tween.tween_property(gold_label, "scale", _gold_base_scale, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_gold_tween.tween_property(gold_icon, "scale", _gold_icon_base_scale, 0.20).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_gold_tween.tween_property(gold_label, "modulate", Color.WHITE, 0.24)
	else:
		gold_label.scale = _gold_base_scale * 0.90
		_gold_tween.tween_property(gold_label, "scale", _gold_base_scale, 0.14).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

func _animate_health(lost: bool) -> void:
	if _hp_tween and _hp_tween.is_valid():
		_hp_tween.kill()
	_hp_tween = create_tween()
	_hp_tween.tween_property(health_bar, "value", float(Global.health), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)

	if not lost:
		return

	if _hp_shake_tween and _hp_shake_tween.is_valid():
		_hp_shake_tween.kill()
	_hp_shake_tween = create_tween()
	_hp_shake_tween.tween_property(health_bar, "position", _hp_bar_base_pos + Vector2(8, 0), 0.04)
	_hp_shake_tween.tween_property(health_bar, "position", _hp_bar_base_pos + Vector2(-8, 0), 0.04)
	_hp_shake_tween.tween_property(health_bar, "position", _hp_bar_base_pos + Vector2(4, 0), 0.04)
	_hp_shake_tween.tween_property(health_bar, "position", _hp_bar_base_pos, 0.04)

	if _vignette_tween and _vignette_tween.is_valid():
		_vignette_tween.kill()
	_vignette.color = Color(1.0, 0.05, 0.2, 0.36)
	_vignette_tween = create_tween()
	_vignette_tween.tween_property(_vignette, "color:a", 0.0, 0.35)

func update_wave_counter(wave: int, max_waves: int) -> void:
	if is_instance_valid(_wave_counter_label):
		if Global.is_endless:
			_wave_counter_label.text = "ENDLESS  |  WAVE %d" % [wave]
		else:
			_wave_counter_label.text = "LEVEL %d  |  WAVE %d / %d" % [Global.level, mini(wave, max_waves), max_waves]
	

func show_wave_banner(title: String, subtitle: String = "", accent: Color = Color(0.25, 0.72, 1.0)) -> void:
	if not is_instance_valid(_banner_box):
		return
	if _banner_tween and _banner_tween.is_valid():
		_banner_tween.kill()

	_banner_title.text = title
	_banner_title.add_theme_color_override("font_color", accent)
	_banner_sub.text = subtitle
	_banner_sub.visible = not subtitle.is_empty()

	_banner_box.offset_top = 44.0
	_banner_box.modulate.a = 0.0

	_banner_tween = create_tween()
	_banner_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_banner_tween.set_parallel(true)
	_banner_tween.tween_property(_banner_box, "offset_top", 74.0, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_banner_tween.tween_property(_banner_box, "modulate:a", 1.0, 0.20)
	_banner_tween.chain().tween_interval(1.45)
	_banner_tween.chain().tween_property(_banner_box, "modulate:a", 0.0, 0.35)

func _on_game_speed_value_changed(value: float) -> void:
	Engine.time_scale = value
	$ColorRect/Label.text = str(roundi(value)) + "X"

func _on_game_speed_mouse_entered() -> void:
	$ColorRect/GameSpeed.scale = Vector2(1.1, 1.1)

func _on_game_speed_mouse_exited() -> void:
	$ColorRect/GameSpeed.scale = Vector2(1.0, 1.0)
