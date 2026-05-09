extends Area2D
signal hit

@export var speed = 400
var screen_size
var is_invincible = false

func _ready():
	screen_size = get_viewport_rect().size

func _process(delta):
	if not visible:
		return

	var velocity = Vector2.ZERO
	if Input.is_action_pressed("move_right"):
		velocity.x += 1
	if Input.is_action_pressed("move_left"):
		velocity.x -= 1
	if Input.is_action_pressed("move_up"):
		velocity.y -= 1
	if Input.is_action_pressed("move_down"):
		velocity.y += 1

	if velocity != Vector2.ZERO:
		velocity = velocity.normalized() * speed
		$AnimatedSprite2D.play()
	else:
		$AnimatedSprite2D.stop()
		$AnimatedSprite2D.frame = 0

	position += velocity * delta
	var margin = Vector2(16, 16)
	position = position.clamp(margin, screen_size - margin)

	if abs(velocity.x) > abs(velocity.y):
		$AnimatedSprite2D.animation = "walk"
		$AnimatedSprite2D.flip_h = velocity.x < 0
		$AnimatedSprite2D.flip_v = false
	else:
		$AnimatedSprite2D.animation = "up"
		$AnimatedSprite2D.flip_v = velocity.y > 0
		$AnimatedSprite2D.flip_h = false

func _on_body_entered(body: Node2D):
	if is_invincible:
		return
	hide()
	hit.emit()
	$CollisionShape2D.set_deferred("disabled", true)


func start(pos):
	position = pos
	show()
	is_invincible = true
	$CollisionShape2D.set_deferred("disabled", false)

	for i in range(6):
		$AnimatedSprite2D.visible = !$AnimatedSprite2D.visible
		await get_tree().create_timer(0.1).timeout

	$AnimatedSprite2D.visible = true
	is_invincible = false

func disable():
	hide()
	$CollisionShape2D.set_deferred("disabled", true)

func enable():
	show()
	$CollisionShape2D.set_deferred("disabled", false)
