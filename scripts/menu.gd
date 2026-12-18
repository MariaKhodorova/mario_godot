extends Control
## Меню. Заголовок и кнопки лежат в scenes/menu.tscn — тут только действия.


func _ready() -> void:
	$Play.pressed.connect(_on_play)
	$Quit.pressed.connect(_on_quit)
	$Play.grab_focus()


func _on_play() -> void:
	GameState.reset()
	get_tree().change_scene_to_file("res://scenes/main.tscn")


func _on_quit() -> void:
	get_tree().quit()
