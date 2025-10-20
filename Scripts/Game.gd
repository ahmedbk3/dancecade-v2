extends Node2D

var score = 0
var combo = 0
var max_combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0

var bpm = 98  # Dance Monkey BPM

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
	# NO OFFSET NEEDED - song starts at 15s with music directly
	$Conductor.play_with_beat_offset(0)
	print(bpm, " game - Dance Monkey")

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
	
	var adjusted_beat = song_position_in_beats  # No offset needed
	
	# DANCE MONKEY BY TONES AND I
	# BPM: 98 | Length: 3:56 = 236 seconds ≈ 386 beats total
	# Music starts immediately at 15s - no intro countdown needed
	
	# INTRO/VERSEL 1 (0:00-0:45) - "They say oh my god I see the way you shine"
	if adjusted_beat < 74:  # Beats 1-74 (first 45 seconds)
		# Bouncy, repetitive synth pattern
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 0
		spawn_4_beat = 1
	
	# CHORUS 1 (0:45-1:15) - "Dance for me, dance for me, dance for me"
	elif adjusted_beat >= 74 and adjusted_beat < 123:  # Beats 75-123
		# Higher energy with the iconic hook
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# POST-CHORUS (1:15-1:30) - Synthesizer breakdown
	elif adjusted_beat >= 123 and adjusted_beat < 148:  # Beats 124-148
		# Fun, bouncy synth patterns
		spawn_1_beat = 1
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# VERSE 2 (1:30-2:00) - "I see you, see you, see you every time"
	elif adjusted_beat >= 148 and adjusted_beat < 197:  # Beats 149-197
		# Return to verse rhythm with slight variation
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	# CHORUS 2 (2:00-2:30) - "Dance for me, dance for me, dance for me"
	elif adjusted_beat >= 197 and adjusted_beat < 246:  # Beats 198-246
		# More intense second chorus
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 2
		spawn_4_beat = 1
	
	# BRIDGE (2:30-2:45) - Emotional build-up
	elif adjusted_beat >= 246 and adjusted_beat < 271:  # Beats 247-271
		# Building tension before final drop
		spawn_1_beat = 2
		spawn_2_beat = 1
		spawn_3_beat = 1
		spawn_4_beat = 2
	
	# FINAL CHORUS (2:45-3:30) - Epic finale
	elif adjusted_beat >= 271 and adjusted_beat < 345:  # Beats 272-345
		# Peak intensity with ad-libs and variations
		spawn_1_beat = 2
		spawn_2_beat = 2
		spawn_3_beat = 1
		spawn_4_beat = 1
	
	# OUTRO (3:30-3:56) - "Oh-oh-oh" fade out
	elif adjusted_beat >= 345 and adjusted_beat < 386:  # Beats 346-386
		# Gradual fade with sparse, bouncy notes
		spawn_1_beat = 1
		spawn_2_beat = 1
		spawn_3_beat = 0
		spawn_4_beat = 0
	
	# SONG END
	elif adjusted_beat >= 386:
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
