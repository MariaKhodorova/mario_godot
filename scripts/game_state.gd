extends Node
## Общее состояние: живёт между сценами (меню, уровень, смерть).

var score := 0
var coins := 0
var lives := 3


func reset() -> void:
	score = 0
	coins = 0
	lives = 3
