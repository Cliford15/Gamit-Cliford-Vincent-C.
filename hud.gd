extends CanvasLayer

signal start_game

@onready var start_button = $StartButton
@onready var message_label = $Message
@onready var message_timer = $MessageTimer
@onready var score_label = $ScoreLabel
@onready var high_score_label = $HighScoreLabel   

func _ready():
	start_button.pressed.connect(_on_start_button_pressed)
	message_timer.timeout.connect(_on_message_timer_timeout)
	start_button.show()
	display_high_score(0)   

func show_message(text):
	message_timer.stop()
	message_label.text = text
	message_label.show()
	message_timer.start()

func show_game_over():
	show_message("Game Over")
	await message_timer.timeout
	message_label.text = "Dodge the Creeps!"
	message_label.show()
	await get_tree().create_timer(1.0).timeout
	start_button.show()

func update_score(score):
	score_label.text = str(score)

func display_high_score(value):
	high_score_label.text = "High Score: " + str(value)

func _on_start_button_pressed():
	start_button.hide()
	start_game.emit()

func _on_message_timer_timeout():
	message_label.hide()
