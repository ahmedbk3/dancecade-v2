extends Node2D

var score = 0
var combo = 0
var max_combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0

var bpm = 127  # Corrected Rasputin BPM

var song_position = 0.0
var song_position_in_beats = 0
var last_spawned_beat = 0
var sec_per_beat = 60.0 / bpm

var spawn_1_beat = 1
var spawn_2_beat = 0
var spawn_3_beat = 0
var spawn_4_beat = 0

var lane = 0
var rand = 0
var note = load("res://Scenes/Note.tscn")
var instance

var life = 100
var max_life = 100.0

func _process(delta):
	_add_life(-0.2 * delta)
	$LifeBar.value = lerp($LifeBar.value, life, 5 * delta)

func _ready():
	randomize()
	$Conductor.play_with_beat_offset(6)
	print(bpm, " game - Rasputin")

func _input(event):
	if event.is_action("escape"):
		if get_tree().change_scene("res://Scenes/Menu.tscn") != OK:
			print("Error changing scene to Menu")

func _on_Conductor_measure(position):
	if position == 1:
		_spawn_notes(spawn_1_beat)
	elif position == 2:
		_spawn_notes(spawn_2_beat)
	elif position == 3:
		_spawn_notes(spawn_3_beat)
	elif position == 4:
		_spawn_notes(spawn_4_beat)

func _on_Conductor_beat(position):
	song_position_in_beats = position
	
	var adjusted_beat = song_position_in_beats  # Includes 6-beat offset
	
	# RASPUTIN BY BONEY M - Updated with correct BPM and length
	# BPM: 127 | Length: 4:27 = 267 seconds ≈ 565 beats total
	
	# INTRO (0:00-0:20) - Famous synth intro
	if adjusted_beat < 49:  # Beats 1-43 + 6 offset
		# Strong quarter note pulse matching synth
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 0
		spawn_4_beat = 0
	
	# VERSE 1 (0:20-1:00) - "There lived a certain man in Russia long ago"
	elif adjusted_beat >= 49 and adjusted_beat < 134:  # Beats 44-129 + 6 offset
		# Steady disco beat with vocal rhythm
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# PRE-CHORUS (1:00-1:20) - Building tension
	elif adjusted_beat >= 134 and adjusted_beat < 169:  # Beats 130-164 + 6 offset
		# Increasing density before chorus
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# CHORUS 1 (1:20-2:00) - "Ra Ra Rasputin, Russia's greatest love machine"
	elif adjusted_beat >= 169 and adjusted_beat < 254:  # Beats 165-249 + 6 offset
		# High energy with doubles on accents
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	# VERSE 2 (2:00-2:40) - "He could preach the bible like a preacher"
	elif adjusted_beat >= 254 and adjusted_beat < 339:  # Beats 250-334 + 6 offset
		# Return to verse rhythm but slightly more intense
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	# PRE-CHORUS 2 (2:40-3:00) - Building again
	elif adjusted_beat >= 339 and adjusted_beat < 374:  # Beats 335-369 + 6 offset
		# Similar to first pre-chorus
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	# CHORUS 2 (3:00-3:40) - "Ra Ra Rasputin, lover of the Russian queen"
	elif adjusted_beat >= 374 and adjusted_beat < 459:  # Beats 370-454 + 6 offset
		# More intense than first chorus
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# BRIDGE (3:40-3:55) - Instrumental break with accordion
	elif adjusted_beat >= 459 and adjusted_beat < 487:  # Beats 455-482 + 6 offset
		# Syncopated patterns matching accordion
		spawn_1_beat = 1
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	# GUITAR SOLO (3:55-4:10) - Rock guitar section
	elif adjusted_beat >= 487 and adjusted_beat < 515:  # Beats 483-510 + 6 offset
		# Fast, complex patterns
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 2
		spawn_4_beat = 2
	
	# FINAL CHORUS (4:10-4:27) - "Ra Ra Rasputin" finale
	elif adjusted_beat >= 515 and adjusted_beat < 571:  # Beats 511-566 + 6 offset
		# Peak intensity for finale
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	# SONG END
	elif adjusted_beat >= 571:
		Global.set_score(score)
		Global.combo = max_combo
		Global.great = great
		Global.good = good
		Global.okay = okay
		Global.missed = missed
		if get_tree().change_scene("res://Scenes/End.tscn") != OK:
			print("Error changing scene to End")

# KEEP ALL YOUR EXISTING FUNCTIONS BELOW (same as before)
func _spawn_notes(to_spawn):
	var lanes_used = []
	
	if to_spawn > 0:
		lane = randi() % 3
		lanes_used.append(lane)
		instance = note.instance()
		instance.initialize(lane)
		add_child(instance)
	
	if to_spawn > 1:
		var available_lanes = [0, 1, 2]
		for used_lane in lanes_used:
			available_lanes.erase(used_lane)
		
		if available_lanes.size() > 0:
			lane = available_lanes[randi() % available_lanes.size()]
			instance = note.instance()
			instance.initialize(lane)
			add_child(instance)

func increment_score(by):
	if by > 0:
		combo += 1
	else:
		combo = 0
	
	if by == 3:
		great += 1
		_add_life(2.5)
	elif by == 2:
		good += 1
		_add_life(1.5)
	elif by == 1:
		okay += 1
		_add_life(0.5)
	else:
		missed += 1
		_add_life(-2.0)
	
	score += by * combo
	$Label.text = str(score)
	
	if combo > 0:
		$Combo.text = str(combo) + " combo!"
		if combo > max_combo:
			max_combo = combo
	else:
		$Combo.text = ""

func reset_combo():
	combo = 0
	$Combo.text = ""

func _add_life(amount):
	life += amount
	life = clamp(life, 0, max_life)
	$LifeBar.value = life
	
	if life <= 1:
		_on_player_failed()

func _on_player_failed():
	Global.fail = true
	Global.set_score(score)
	Global.combo = max_combo
	Global.great = great
	Global.good = good
	Global.okay = okay
	Global.missed = missed
	if get_tree().change_scene("res://Scenes/End.tscn") != OK:
		print("Error changing scene to End")
