extends Control

var cannondmg = 0
var cannonspeed = 0
var tesladmg = 0
var teslaspeed = 0
var raildmg = 0
var railspeed = 0

func _ready() -> void:
	$ColorRect.hide()
	process_mode = Node.PROCESS_MODE_ALWAYS
	$ColorRect.hide()
	_setup_button_hover_shadows()

func _on_texture_button_pressed() -> void:
	Music.play_click()
	$ColorRect.visible = not $ColorRect.visible

func _input(event: InputEvent) -> void:
	if not $ColorRect.visible:
		return

	if event is InputEventMouseMotion:
		var panel := $ColorRect
		var btn := $TextureButton

		var in_panel := Rect2(Vector2.ZERO, panel.size).grow(15.0).has_point(panel.get_local_mouse_position())
		var in_btn := Rect2(Vector2.ZERO, btn.size).grow(15.0).has_point(btn.get_local_mouse_position())

		if not in_panel and not in_btn:
			$ColorRect.hide()
	
func _on_cannon_dmg_btn_pressed() -> void:
	Music.play_click()
	match cannondmg:
		0:
			if Global.gold >= 200:
				Global.gold -= 200
				cannondmg = 1
				Global.cannonDMG += 2
				$ColorRect/Cannon/Cost.text = "300"
				$ColorRect/Cannon/Count.text = " 1/3"
			else: Music.play_error()
		1:
			if Global.gold >= 300:
				Global.gold -= 300
				cannondmg = 2
				Global.cannonDMG += 2
				$ColorRect/Cannon/Cost.text = "400"
				$ColorRect/Cannon/Count.text = "2/3"
			else: Music.play_error()
		2:
			if Global.gold >= 400:
				Global.gold -=400
				cannondmg = 3
				Global.cannonDMG += 2
				$ColorRect/Cannon/Cost.text = "MAX"
				$ColorRect/Cannon/Count.text = "3/3"
				$ColorRect/Cannon/CannonDmgBtn.disabled = true
			else: Music.play_error()



func _on_cannon_speed_btn_pressed() -> void:
	Music.play_click()
	match cannonspeed:
		0:
			if Global.gold >= 200:
				Global.gold -= 200
				cannonspeed = 1
				Global.cannonSpeed -= 0.10
				$ColorRect/Cannon/Cost2.text = "300"
				$ColorRect/Cannon/Count2.text = " 1/3"
			else: Music.play_error()
		1:
			if Global.gold >= 300:
				Global.gold -= 300
				cannonspeed = 2
				Global.cannonSpeed -= 0.10
				$ColorRect/Cannon/Cost2.text = "400"
				$ColorRect/Cannon/Count2.text = "2/3"
			else: Music.play_error()
		2:
			if Global.gold >= 400:
				Global.gold -= 400
				cannonspeed = 3
				Global.cannonSpeed -= 0.10
				$ColorRect/Cannon/Cost2.text = "MAX"
				$ColorRect/Cannon/Count2.text = "3/3"
				$ColorRect/Cannon/CannonSpeedBtn.disabled = true
			else: Music.play_error()
			


func _on_tesla_dmg_btn_pressed() -> void:
	Music.play_click()
	match tesladmg:
		0:
			if Global.gold >= 200:
				Global.gold -= 200
				tesladmg = 1
				Global.teslaDMG += 2
				$ColorRect/Tesla/Cost.text = "300"
				$ColorRect/Tesla/Count.text = " 1/3"
			else: Music.play_error()
		1:
			if Global.gold >= 300:
				Global.gold -= 300
				tesladmg = 2
				Global.teslaDMG += 2
				$ColorRect/Tesla/Cost.text = "400"
				$ColorRect/Tesla/Count.text = "2/3"
			else: Music.play_error()
		2:
			if Global.gold >= 400:
				Global.gold -=400
				tesladmg = 3
				Global.teslaDMG += 2
				$ColorRect/Tesla/Cost.text = "MAX"
				$ColorRect/Tesla/Count.text = "3/3"
				$ColorRect/Tesla/TeslaDmgBtn.disabled = true
			else: Music.play_error()


func _on_tesla_speed_btn_pressed() -> void:
	Music.play_click()
	match teslaspeed:
		0:
			if Global.gold >= 200:
				Global.gold -= 200
				teslaspeed = 1
				Global.teslaSpeed -= 0.05
				$ColorRect/Tesla/Cost2.text = "300"
				$ColorRect/Tesla/Count2.text = "1 /3"
			else: Music.play_error()
		1:
			if Global.gold >= 300:
				Global.gold -= 300
				teslaspeed = 2
				Global.teslaSpeed -= 0.05
				$ColorRect/Tesla/Cost2.text = "400"
				$ColorRect/Tesla/Count2.text = "2/3"
			else: Music.play_error()
		2:
			if Global.gold >= 400:
				Global.gold -= 400
				teslaspeed = 3
				Global.teslaSpeed -= 0.05
				$ColorRect/Tesla/Cost2.text = "MAX"
				$ColorRect/Tesla/Count2.text = "3/3"
				$ColorRect/Tesla/TeslaSpeedBtn.disabled = true
			else: Music.play_error()
			


func _on_rail_dmg_btn_pressed() -> void:
	Music.play_click()
	match raildmg:
		0:
			if Global.gold >= 200:
				Global.gold -= 200
				raildmg = 1
				Global.railDMG += 2
				$ColorRect/Rail/Cost.text = "300"
				$ColorRect/Rail/Count.text = "1 /3"
			else: Music.play_error()
		1:
			if Global.gold >= 300:
				Global.gold -= 300
				raildmg = 2
				Global.railDMG += 2
				$ColorRect/Rail/Cost.text = "400"
				$ColorRect/Rail/Count.text = "2/3"
			else: Music.play_error()
		2:
			if Global.gold >= 400:
				Global.gold -=400
				raildmg = 3
				Global.railDMG += 2
				$ColorRect/Rail/Cost.text = "MAX"
				$ColorRect/Rail/Count.text = "3/3"
				$ColorRect/Rail/RailDmgBtn.disabled = true
			else: Music.play_error()




func _on_rail_speed_btn_pressed() -> void:
	Music.play_click()
	match railspeed:
		0:
			if Global.gold >= 200:
				Global.gold -= 200
				railspeed = 1
				Global.railSpeed -= 0.5
				$ColorRect/Rail/Cost2.text = "300"
				$ColorRect/Rail/Count2.text = "1 /3"
			else: Music.play_error()
		1:
			if Global.gold >= 300:
				Global.gold -= 300
				railspeed = 2
				Global.railSpeed -= 0.5
				$ColorRect/Rail/Cost2.text = "400"
				$ColorRect/Rail/Count2.text = "2/3"
			else: Music.play_error()
		2:
			if Global.gold >= 400:
				Global.gold -=400
				railspeed = 3
				Global.railSpeed -= 0.5
				$ColorRect/Rail/Cost2.text = "MAX"
				$ColorRect/Rail/Count2.text = "3/3"
				$ColorRect/Rail/RailSpeedBtn.disabled = true
			else: Music.play_error()


#hover

const SHADOW_CYAN := Color("00e5ff")
const SHADOW_PINK := Color("ff007a")


func _setup_button_hover_shadows() -> void:
	var buttons: Array[TextureButton] = [
		$ColorRect/Cannon/CannonDmgBtn,
		$ColorRect/Cannon/CannonSpeedBtn,
		$ColorRect/Tesla/TeslaDmgBtn,
		$ColorRect/Tesla/TeslaSpeedBtn,
		$ColorRect/Rail/RailDmgBtn,
		$ColorRect/Rail/RailSpeedBtn
	]

	for btn in buttons:
		var lbl := _get_button_label(btn)
		if lbl == null:
			continue

		lbl.add_theme_color_override("font_shadow_color", SHADOW_CYAN)

		btn.mouse_entered.connect(func():
			if not btn.disabled:
				lbl.add_theme_color_override("font_shadow_color", SHADOW_PINK)
		)
		btn.mouse_exited.connect(func():
			lbl.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
		)

func _get_button_label(btn: Control) -> Label:
	for child in btn.get_children():
		if child is Label:
			return child
	return null


func _on_texture_button_mouse_entered() -> void:
	$TextureButton/Label.add_theme_color_override("font_shadow_color", SHADOW_PINK)


func _on_texture_button_mouse_exited() -> void:
	$TextureButton/Label.add_theme_color_override("font_shadow_color", SHADOW_CYAN)
