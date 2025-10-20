extends Node2D

var score = 0
var combo = 0
var max_combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0

var bpm = 81  # We Will Rock You BPM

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
	# 2-beat offset for 6-second start
	$Conductor.play_with_beat_offset(2)
	print(bpm, " game - We Will Rock You (Starts at 6s)")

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
	
	var adjusted_beat = song_position_in_beats  # Includes 2-beat offset
	
	# WE WILL ROCK YOU BY QUEEN - Starts at 6 seconds
	# BPM: 81 | Length: 2:14 = 134 seconds ≈ 181 beats total
	# Music starts at 6 seconds = beat 9 (6 * 81/60 = 8.1 ≈ beat 8 + 2 offset = beat 10 display)
	
	# INTRO (6s-31s) - Famous stomp-stomp-clap pattern
	if adjusted_beat < 36:  # Beats 3-35 + 2 offset (6-31 seconds)
		# Complex version of stomp-stomp-clap with off-beats
		if adjusted_beat % 4 == 0:  # First stomp
			spawn_1_beat = 2
			spawn_2_beat = 0
			spawn_3_beat = 1
			spawn_4_beat = 0
		elif adjusted_beat % 4 == 1:  # Second stomp
			spawn_1_beat = 0
			spawn_2_beat = 2
			spawn_3_beat = 0
			spawn_4_beat = 1
		elif adjusted_beat % 4 == 2:  # Clap with variations
			spawn_1_beat = 1
			spawn_2_beat = 1
			spawn_3_beat = 2
			spawn_4_beat = 0
		else:  # Rest beat with surprises
			spawn_1_beat = 0
			spawn_2_beat = 0
			spawn_3_beat = 1
			spawn_4_beat = 2
	
	# VERSE 1 (31s-56s) - "Buddy you're a boy make a big noise"
	elif adjusted_beat >= 36 and adjusted_beat < 71:  # Beats 36-70 + 2 offset
		# Challenging: Mixed patterns that change frequently
		var pattern_type = adjusted_beat % 8
		match pattern_type:
			0, 1:  # Dense start
				spawn_1_beat = 2
				spawn_2_beat = 1
				spawn_3_beat = 2
				spawn_4_beat = 1
			2, 3:  # Syncopated
				spawn_1_beat = 1
				spawn_2_beat = 2
				spawn_3_beat = 1
				spawn_4_beat = 2
			4, 5:  # Cross-rhythm
				spawn_1_beat = 2
				spawn_2_beat = 2
				spawn_3_beat = 1
				spawn_4_beat = 1
			_:     # Complex finish
				spawn_1_beat = 1
				spawn_2_beat = 1
				spawn_3_beat = 2
				spawn_4_beat = 2
	
	# CHORUS 1 (56s-76s) - "We will, we will rock you"
	elif adjusted_beat >= 71 and adjusted_beat < 95:  # Beats 71-94 + 2 offset
		# Intense: Very dense patterns with many doubles
		if adjusted_beat % 2 == 0:
			spawn_1_beat = 2
			spawn_2_beat = 2
			spawn_3_beat = 1
			spawn_4_beat = 1
		else:
			spawn_1_beat = 1
			spawn_2_beat = 1
			spawn_3_beat = 2
			spawn_4_beat = 2
	
	# GUITAR SOLO (76s-96s) - Brian May's iconic solo
	elif adjusted_beat >= 95 and adjusted_beat < 119: # Beats 95-118 + 2 offset
		# Very challenging: Fast, complex patterns matching guitar
		var solo_pattern = adjusted_beat % 6
		match solo_pattern:
			0: 
				spawn_1_beat = 2
				spawn_2_beat = 1
				spawn_3_beat = 2
				spawn_4_beat = 2
			1:
				spawn_1_beat = 1
				spawn_2_beat = 2
				spawn_3_beat = 2
				spawn_4_beat = 1
			2:
				spawn_1_beat = 2
				spawn_2_beat = 2
				spawn_3_beat = 2
				spawn_4_beat = 1
			3:
				spawn_1_beat = 1
				spawn_2_beat = 2
				spawn_3_beat = 1
				spawn_4_beat = 2
			4:
				spawn_1_beat = 2
				spawn_2_beat = 1
				spawn_3_beat = 1
				spawn_4_beat = 2
			_:
				spawn_1_beat = 2
				spawn_2_beat = 2
				spawn_3_beat = 1
				spawn_4_beat = 2
	
	# FINAL CHORUS (96s-126s) - "We will, we will rock you" with ad-libs
	elif adjusted_beat >= 119 and adjusted_beat < 153:  # Beats 119-152 + 2 offset
		# Extreme: Maximum density for finale
		if adjusted_beat % 4 == 0:  # Every 4th beat - ultra dense
			spawn_1_beat = 2
			spawn_2_beat = 2
			spawn_3_beat = 2
			spawn_4_beat = 2
		elif adjusted_beat % 2 == 0:  # Even beats - very dense
			spawn_1_beat = 2
			spawn_2_beat = 2
			spawn_3_beat = 1
			spawn_4_beat = 2
		else:  # Odd beats - still challenging
			spawn_1_beat = 2
			spawn_2_beat = 1
			spawn_3_beat = 2
			spawn_4_beat = 1
	
	# OUTRO (126s-140s) - Power chord finish
	elif adjusted_beat >= 153 and adjusted_beat < 183:  # Beats 153-182 + 2 offset
		# Final challenge: Unpredictable patterns
		var outro_rng = adjusted_beat % 5
		match outro_rng:
			0:
				spawn_1_beat = 2
				spawn_2_beat = 2
				spawn_3_beat = 0
				spawn_4_beat = 1
			1:
				spawn_1_beat = 1
				spawn_2_beat = 0
				spawn_3_beat = 2
				spawn_4_beat = 2
			2:
				spawn_1_beat = 2
				spawn_2_beat = 1
				spawn_3_beat = 1
				spawn_4_beat = 2
			3:
				spawn_1_beat = 1
				spawn_2_beat = 2
				spawn_3_beat = 2
				spawn_4_beat = 1
			_:
				spawn_1_beat = 2
				spawn_2_beat = 2
				spawn_3_beat = 1
				spawn_4_beat = 1
	
	# SONG END
	elif adjusted_beat >= 183:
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
