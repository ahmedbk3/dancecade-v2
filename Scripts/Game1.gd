extends Node2D

var score = 0
var combo = 0

var max_combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0

var bpm = 117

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

var life = 100  # starting life
var max_life = 100.0

func _process(delta):
	_add_life(-0.2 * delta)
	$LifeBar.value = lerp($LifeBar.value, life, 5 * delta)

func _ready():
	randomize()
	$Conductor.play_with_beat_offset(6)
	print(bpm)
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
	$Label2.text = str(song_position_in_beats)
	
	# Billie Jean rhythm pattern WITH 6-BEAT OFFSET
	# The displayed beat position already includes the offset, so we use it directly
	
	# Adjusting for the 6-beat offset in our pattern logic
	var adjusted_beat = song_position_in_beats
	
	if adjusted_beat <= 14:  # Was 8 + 6 offset
		# Intro - sparse notes (starts at beat 7 due to offset)
		spawn_1_beat = 1
		spawn_2_beat = 0
		spawn_3_beat = 0
		spawn_4_beat = 0
	
	elif adjusted_beat > 14 and adjusted_beat <= 46:  # Was 40 + 6 offset
		# Verse 1 - established beat
		spawn_1_beat = 1  # Strong downbeat
		spawn_2_beat = 1  # Backbeat
		spawn_3_beat = 0
		spawn_4_beat = 1  # Syncopated rhythm
	
	elif adjusted_beat > 46 and adjusted_beat <= 78:  # Was 72 + 6 offset
		# Chorus - more intense
		spawn_1_beat = 2  # Double notes on downbeat
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 78 and adjusted_beat <= 110:  # Was 104 + 6 offset
		# Verse 2 - variation
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 2  # More syncopation
	
	elif adjusted_beat > 110 and adjusted_beat <= 142:  # Was 136 + 6 offset
		# Chorus 2 - building intensity
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	elif adjusted_beat > 142 and adjusted_beat <= 206:  # Was 200 + 6 offset
		# Bridge - different rhythm pattern
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 206 and adjusted_beat <= 270:  # Was 264 + 6 offset
		# Guitar solo section - faster patterns
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	elif adjusted_beat > 270 and adjusted_beat <= 398:  # Was 328 + 6 offset
		# Final chorus - most intense
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	elif adjusted_beat > 398 and adjusted_beat <= 540:  # Was 392 + 6 offset
		# Outro - fading out
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 0
		spawn_4_beat = 1
	elif adjusted_beat > 540 and adjusted_beat <= 570:  # Was 392 + 6 offset
		# Outro - fading out
		spawn_1_beat = 1
		spawn_2_beat = 0
		spawn_3_beat = 1
		spawn_4_beat = 0	
	elif adjusted_beat > 570:
		# Song ended
		Global.set_score(score)
		Global.combo = max_combo
		Global.great = great
		Global.good = good
		Global.okay = okay
		Global.missed = missed
		if get_tree().change_scene("res://Scenes/End.tscn") != OK:
			print("Error changing scene to End")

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
		_add_life(-2.0)   # Miss drains life!
	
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
