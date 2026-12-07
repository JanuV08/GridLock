extends Control

var btn_locked = preload("res://assets/GUI/levelSelect/level-select-locked.png")
var btn_completed = preload("res://assets/GUI/levelSelect/level-select-completed.png")
var btn_unlocked = preload("res://assets/GUI/levelSelect/level-select-idle.png")

var star_done = preload("res://assets/GUI/endMenu/end_menu_star_completed.png")
var star_empty = preload("res://assets/GUI/endMenu/end_menu_star_uncompleted.png")

@onready var lvl1Btn: TextureButton = $lvl1Btn
@onready var lvl2Btn: TextureButton = $lvl2Btn
@onready var lvl3Btn: TextureButton = $lvl3Btn
@onready var lvl4Btn: TextureButton = $lvl4Btn
@onready var lvl5Btn: TextureButton = $lvl5Btn
@onready var lvl6Btn: TextureButton = $lvl6Btn
@onready var lvl7Btn: TextureButton = $lvl7Btn
@onready var lvl8Btn: TextureButton = $lvl8Btn
@onready var lvl9Btn: TextureButton = $lvl9Btn
@onready var lvl10Btn: TextureButton = $lvl10Btn
@onready var endlessBtn: TextureButton = $endlessBtn

const SHADOW_CYAN := Color("00e5ff")
const SHADOW_PINK := Color("ff007a")
const SHADOW_GOLD := Color("ffbb00")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

func _ready() -> void:
	var buttons: Array[TextureButton] = [
		lvl1Btn, lvl2Btn, lvl3Btn, lvl4Btn, lvl5Btn,
		lvl6Btn, lvl7Btn, lvl8Btn, lvl9Btn, lvl10Btn
	]
	
	for btn in buttons:
		btn.pivot_offset = btn.size / 2
	
	endlessBtn.pivot_offset = endlessBtn.size / 2
	
	$Label2.text = "BEST WAVE: " + str(Global.best_endless_wave)
	#lvl 1
	if Global.lvl1Completed == true:
		$lvl1Btn.texture_normal = btn_completed
		
	#lvl 2 
	if Global.lvl1Completed == true:
		$lvl2Btn.texture_normal = btn_unlocked
	if Global.lvl2Completed == true:
		$lvl2Btn.texture_normal = btn_completed
	if Global.lvl2Completed == false and Global.lvl1Completed == false: 
		$lvl2Btn.texture_normal = btn_locked
		$lvl2Btn/Label.text = ""
		$lvl2Btn.disabled = true
		
	#lvl 3
	if Global.lvl2Completed == true:
		$lvl3Btn.texture_normal = btn_unlocked
	if Global.lvl3Completed == true:
		$lvl3Btn.texture_normal = btn_completed
	if Global.lvl3Completed == false and Global.lvl2Completed == false: 
		$lvl3Btn.texture_normal = btn_locked
		$lvl3Btn/Label.text = ""
		$lvl3Btn.disabled = true
	
	# lvl 1
	if Global.lvl1Completed:
		$lvl1Btn.texture_normal = btn_completed
		
	# lvl 2
	_setup_level_button($lvl2Btn, Global.lvl1Completed, Global.lvl2Completed)
	# lvl 3
	_setup_level_button($lvl3Btn, Global.lvl2Completed, Global.lvl3Completed)
	# lvl 4
	_setup_level_button($lvl4Btn, Global.lvl3Completed, Global.lvl4Completed)
	# lvl 5
	_setup_level_button($lvl5Btn, Global.lvl4Completed, Global.lvl5Completed)
	# lvl 6
	_setup_level_button($lvl6Btn, Global.lvl5Completed, Global.lvl6Completed)
	# lvl 7
	_setup_level_button($lvl7Btn, Global.lvl6Completed, Global.lvl7Completed)
	# lvl 8
	_setup_level_button($lvl8Btn, Global.lvl7Completed, Global.lvl8Completed)
	# lvl 9
	_setup_level_button($lvl9Btn, Global.lvl8Completed, Global.lvl9Completed)
	# lvl 10
	_setup_level_button($lvl10Btn, Global.lvl9Completed, Global.lvl10Completed)

	for i in range(buttons.size()):
		var btn := buttons[i]
		var lbl: Label = btn.get_node("Label")
		var stars_box: HBoxContainer = btn.get_node("Stars")
		var is_completed: bool = (btn.texture_normal == btn_completed)
		var base_shadow: Color = SHADOW_GOLD if is_completed else SHADOW_CYAN
		
		lbl.add_theme_color_override("font_shadow_color", base_shadow)
		
		if btn.disabled:
			stars_box.visible = false
		else:
			stars_box.visible = true
			var earned: int = Global.level_stars[i] if i < Global.level_stars.size() else 0
			for s in range(3):
				var star_rect: TextureRect = stars_box.get_child(s)
				star_rect.texture = star_done if s < earned else star_empty
		
		btn.mouse_entered.connect(func():
			if not btn.disabled:
				lbl.add_theme_color_override("font_shadow_color", SHADOW_PINK)
		)
		btn.mouse_exited.connect(func():
			lbl.add_theme_color_override("font_shadow_color", base_shadow)
		)
	

func _setup_level_button(btn: TextureButton, prev_completed: bool, is_completed: bool) -> void:
	if prev_completed:
		btn.texture_normal = btn_unlocked
	if is_completed:
		btn.texture_normal = btn_completed
	if not is_completed and not prev_completed:
		btn.texture_normal = btn_locked
		btn.get_node("Label").text = ""
		btn.disabled = true

func reset(lvl: int, enemyCount: int, _hp: int = 5) -> void:
	Global.level = lvl
	Global.enemiesSpawned = enemyCount
	Global.enemiesKilled = 0
	Global.health = 5
	Global.max_health = 5
	Global.gold = 250 + (lvl - 1) * 50
	
func _setup_level_button(btn: TextureButton, prev_completed: bool, is_completed: bool) -> void:
	if prev_completed:
		btn.texture_normal = btn_unlocked
	if is_completed:
		btn.texture_normal = btn_completed
	if not is_completed and not prev_completed:
		btn.texture_normal = btn_locked
		btn.get_node("Label").text = ""
		btn.disabled = true

func _on_back_btn_pressed() -> void:
	Music.play_click()
	get_tree().change_scene_to_file("res://Scenes/main_menu.tscn")

# --- LEVEL 1 ---
func _on_lvl_1_btn_pressed() -> void:
	Music.play_click()
	reset(1, 2, 5)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_1_btn_mouse_entered() -> void:
	lvl1Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_1_btn_mouse_exited() -> void:
	lvl1Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 2 ---
func _on_lvl_2_btn_pressed() -> void:
	Music.play_click()
	reset(2, 2, 4)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_2_btn_mouse_entered() -> void:
	lvl2Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_2_btn_mouse_exited() -> void:
	lvl2Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 3 ---
func _on_lvl_3_btn_pressed() -> void:
	Music.play_click()
	reset(3, 2, 3)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_3_btn_mouse_entered() -> void:
	lvl3Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_3_btn_mouse_exited() -> void:
	lvl3Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 4 ---
func _on_lvl_4_btn_pressed() -> void:
	Music.play_click()
	reset(4, 2, 2)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_4_btn_mouse_entered() -> void:
	lvl4Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_4_btn_mouse_exited() -> void:
	lvl4Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 5 ---
func _on_lvl_5_btn_pressed() -> void:
	Music.play_click()
	reset(5, 2, 1)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_5_btn_mouse_entered() -> void:
	lvl5Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_5_btn_mouse_exited() -> void:
	lvl5Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 6 ---
func _on_lvl_6_btn_pressed() -> void:
	Music.play_click()
	reset(6, 2, 4)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_6_btn_mouse_entered() -> void:
	lvl6Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_6_btn_mouse_exited() -> void:
	lvl6Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 7 ---
func _on_lvl_7_btn_pressed() -> void:
	Music.play_click()
	reset(7, 2, 3)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_7_btn_mouse_entered() -> void:
	lvl7Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_7_btn_mouse_exited() -> void:
	lvl7Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 8 ---
func _on_lvl_8_btn_pressed() -> void:
	Music.play_click()
	reset(8, 2, 3)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_8_btn_mouse_entered() -> void:
	lvl8Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_8_btn_mouse_exited() -> void:
	lvl8Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 9 ---
func _on_lvl_9_btn_pressed() -> void:
	Music.play_click()
	reset(9, 2, 2)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_9_btn_mouse_entered() -> void:
	lvl9Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_9_btn_mouse_exited() -> void:
	lvl9Btn.scale = Vector2(1.0, 1.0)

# --- LEVEL 10 ---
func _on_lvl_10_btn_pressed() -> void:
	Music.play_click()
	reset(10, 2, 1)
	get_tree().change_scene_to_file("res://Scenes/main.tscn")
func _on_lvl_10_btn_mouse_entered() -> void:
	lvl10Btn.scale = Vector2(1.1, 1.1)
func _on_lvl_10_btn_mouse_exited() -> void:
	lvl10Btn.scale = Vector2(1.0, 1.0)
	


func _on_endless_btn_pressed() -> void:
	Music.play_click()
	Global.is_endless = true
	Global.level = 1 # Nebo číslo mapy vyhrazené pro Endless (např. Level1)
	Global.health = 5
	Global.max_health = 5
	Global.gold = 250
	Global.enemiesSpawned = 0
	Global.enemiesKilled = 0
	get_tree().change_scene_to_file("res://Scenes/main.tscn")


func _on_endless_btn_mouse_entered() -> void:
	endlessBtn.scale = Vector2(1.1,1.1)
	$endlessBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_PINK)


func _on_endless_btn_mouse_exited() -> void:
	endlessBtn.scale = Vector2(1.0,1.0)
	$endlessBtn/Label.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
