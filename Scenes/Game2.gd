extends Node2D

var score = 0
var combo = 0

var max_combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0

var bpm = 110  # Updated for Another One Bites the Dust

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
	print(bpm,"game")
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
	
	var adjusted_beat = song_position_in_beats
	
	# BASED ON COMMON RHYTHM GAME CHARTS FOR THIS SONG:
	
	if adjusted_beat <= 57:  # Intro (0:00-0:28) - Beats 1-51
		# Charts: Sparse bassline notes on strong beats
		spawn_1_beat = 1
		spawn_2_beat = 0
		spawn_3_beat = 0
		spawn_4_beat = 0
	
	elif adjusted_beat > 57 and adjusted_beat <= 101:  # Verse 1 (0:28-0:52)
		# Charts: Steady quarter notes throughout verse
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 101 and adjusted_beat <= 145:  # Chorus 1 (0:52-1:16)
		# Charts: Dense patterns with doubles on downbeats
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 145 and adjusted_beat <= 189:  # Verse 2 (1:16-1:40)
		# Charts: Similar to verse 1 but with slight variation
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 189 and adjusted_beat <= 233:  # Chorus 2 (1:40-2:04)
		# Charts: Increased intensity from first chorus
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	elif adjusted_beat > 233 and adjusted_beat <= 277:  # Bridge (2:04-2:28)
		# Charts: Syncopated patterns matching guitar
		spawn_1_beat = 1
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 277 and adjusted_beat <= 321:  # Guitar Solo (2:28-2:52)
		# Charts: Complex patterns following solo melody
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	elif adjusted_beat > 321 and adjusted_beat <= 365:  # Final Chorus (2:52-3:16)
		# Charts: Most intense section - lots of doubles
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 365 and adjusted_beat <= 394:  # Outro (3:16-3:35)
		# Charts: Gradual fade with sparse notes
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 0
		spawn_4_beat = 0
	
	elif adjusted_beat > 394:
		Global.set_score(score)
		Global.combo = max_combo
		Global.great = great
		Global.good = good
		Global.okay = okay
		Global.missed = missed
		if get_tree().change_scene("res://Scenes/End.tscn") != OK:
			print("Error changing scene to End")	# Your existing end game code...
		

func _spawn_notes(to_spawn):
	var lanes_used = []
	
	if to_spawn > 0:
		lane = randi() % 3
		lanes_used.append(lane)
		instance = note.instance()
		instance.initialize(lane)
		add_child(instance)
	
	if to_spawn > 1:
		# Find a different lane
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
	
	# Judgment tracking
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
	
	# Score system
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
