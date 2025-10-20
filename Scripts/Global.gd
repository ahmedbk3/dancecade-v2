extends Node2D


var score = 0
var combo = 0
var great = 0
var good = 0
var okay = 0
var missed = 0
var grade = "NA"
var fail=false


func set_score(new):
	score = new
	if fail == false : 
		if score > 16000:

			grade = "15 POINTS"
		elif score > 12000:
			grade = "10 POINTS"
		elif score > 6000:
			grade = "5 POINTS"
		else:
			grade = "0 POINTS"
	if fail == true:
		grade = "You failed !! TRY AGAIN"
