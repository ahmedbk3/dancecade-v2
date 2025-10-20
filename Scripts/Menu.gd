extends Node2D
   

func _input(event):
	if event.is_action_pressed("ui_cancel"):  # Touche Échap
		get_tree().quit()
		
func _on_Start_Button_button_down():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), 
								linear2db($HSlider.value))
	if get_tree().change_scene("res://Scenes/Game.tscn") != OK:
		print ("Error changing scene to Game")

func _on_Start_Button2_button_down():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), 
								linear2db($HSlider.value))
	if get_tree().change_scene("res://Scenes/Game1.tscn") != OK:
		print ("Error changing scene to Game")

func _on_HSlider_value_changed(value):
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"),
								linear2db(value))


func _on_TextureButton_pressed():
	$TextureButton/AudioStreamPlayer.play()


func _on_Start_Button3_button_down():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), 
								linear2db($HSlider.value))
	if get_tree().change_scene("res://Scenes/Game2.tscn") != OK:
		print ("Error changing scene to Game")


func _on_Start_Button4_button_down():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), 
								linear2db($HSlider.value))
	if get_tree().change_scene("res://Scenes/Game3.tscn") != OK:
		print ("Error changing scene to Game")



func _on_Start_Button5_button_down():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), 
								linear2db($HSlider.value))
	if get_tree().change_scene("res://Scenes/Game4.tscn") != OK:
		print ("Error changing scene to Game")	


func _on_Start_Button6_button_down():
	AudioServer.set_bus_volume_db(AudioServer.get_bus_index("Master"), 
								linear2db($HSlider.value))
	if get_tree().change_scene("res://Scenes/Game5.tscn") != OK:
		print ("Error changing scene to Game")	
