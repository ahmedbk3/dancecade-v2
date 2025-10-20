extends Node2D

var score = 0
var combo = 0
var max_combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0

var bpm = 103  # Levitating BPM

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
	print(bpm, " game - Levitating")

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
	
	# LEVITATING BY DUA LIPA - Future Nostalgia disco-pop
	# BPM: 103 | Length: 3:50 = 230 seconds ≈ 395 beats total
	
	# INTRO (0:00-0:15) - Spacey synth intro
	if adjusted_beat < 32:  # Beats 1-26 + 6 offset
		# Sparse, atmospheric intro matching the space theme
		spawn_1_beat = 1
		spawn_2_beat = 0
		spawn_3_beat = 0
		spawn_4_beat = 0
	
	# VERSE 1 (0:15-0:45) - "If you wanna run away with me, I know a galaxy"
	elif adjusted_beat >= 32 and adjusted_beat < 83:  # Beats 27-78 + 6 offset
		# Groovy verse rhythm with disco bassline
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 0
		spawn_4_beat = 1
	
	# PRE-CHORUS (0:45-1:00) - "You can fly away with me tonight"
	elif adjusted_beat >= 83 and adjusted_beat < 103:  # Beats 79-98 + 6 offset
		# Building energy before the drop
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# CHORUS 1 (1:00-1:30) - "I'm levitating, the Milky Way is driving"
	elif adjusted_beat >= 103 and adjusted_beat < 154:  # Beats 99-149 + 6 offset
		# High-energy disco-pop chorus
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	# POST-CHORUS (1:30-1:45) - "My love is like a rocket, watch it blast off"
	elif adjusted_beat >= 154 and adjusted_beat < 174:  # Beats 150-169 + 6 offset
		# Fun, bouncy synth breakdown
		spawn_1_beat = 1
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# VERSE 2 (1:45-2:15) - "I got you, moonlight, you're my starlight"
	elif adjusted_beat >= 174 and adjusted_beat < 225:  # Beats 170-220 + 6 offset
		# Return to verse with more energy
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	# PRE-CHORUS 2 (2:15-2:30) - "You can fly away with me tonight"
	elif adjusted_beat >= 225 and adjusted_beat < 245:  # Beats 221-240 + 6 offset
		# More intense build-up
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	# CHORUS 2 (2:30-3:00) - "I'm levitating, the Milky Way is driving"
	elif adjusted_beat >= 245 and adjusted_beat < 296:  # Beats 241-291 + 6 offset
		# Even more energetic second chorus
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# BRIDGE (3:00-3:15) - DaBaby rap verse (if original version)
	elif adjusted_beat >= 296 and adjusted_beat < 316:  # Beats 292-311 + 6 offset
		# Different rhythmic feel for rap section
		spawn_1_beat = 1
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	# FINAL CHORUS (3:15-3:40) - "I'm levitating" finale
	elif adjusted_beat >= 316 and adjusted_beat < 367:  # Beats 312-362 + 6 offset
		# Peak intensity with ad-libs
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	# OUTRO (3:40-3:50) - "Levitating" fade
	elif adjusted_beat >= 367 and adjusted_beat < 401:  # Beats 363-396 + 6 offset
		# Gradual fade with sparse notes
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 0
		spawn_4_beat = 0
	
	# SONG END
	elif adjusted_beat >= 401:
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
