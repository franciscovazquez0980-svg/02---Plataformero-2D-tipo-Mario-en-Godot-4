# player.gd
extends CharacterBody2D

# --- Señales ---
signal health_changed(new_health)
signal player_died
signal fire_power_collected

# --- Variables de Vida ---
@export var max_health: int = 3
var current_health: int
var is_invincible = false

# --- Variables de Movimiento ---
@export var speed: float = 200.0
@export var run_speed: float = 350.0
@export var jump_velocity: float = -350.0
var gravity = ProjectSettings.get_setting("physics/2d/default_gravity")

# --- Variables de Habilidades ---
var has_fire_power: bool = false

# --- Nodos Hijos ---
@onready var animated_sprite = $AnimatedSprite2D
@onready var invincibility_timer = $InvincibilityTimer
@onready var sword_hitbox = $AnimatedSprite2D/SwordHitbox
@onready var fire_hitbox = $AnimatedSprite2D/FireHitbox
@onready var jump_sound = $JumpSound
@onready var sword_sound = $SwordSound
@onready var fire_sound = $FireSound

# --- Inicialización ---
func _ready():
	current_health = max_health
	sword_hitbox.monitoring = false
	fire_hitbox.monitoring = false
	animated_sprite.animation_finished.connect(_on_animation_finished)
	invincibility_timer.timeout.connect(_on_invincibility_timer_timeout)

# --- Bucle Físico ---
func _physics_process(delta):
	if animated_sprite.animation in ["hurt", "death"]:
		velocity.y += gravity * delta
		move_and_slide()
		return
		
	if not is_on_floor():
		velocity.y += gravity * delta

	if Input.is_action_just_pressed("move_up") and is_on_floor() and not is_attacking():
		velocity.y = jump_velocity
		jump_sound.play()

	var direction_x = Input.get_axis("move_left", "move_right")
	
	if not is_attacking():
		var is_running = Input.is_action_pressed("run") and is_on_floor()
		var current_speed = run_speed if is_running else speed
		velocity.x = direction_x * current_speed
	else:
		velocity.x = 0

	update_animation(direction_x)
	move_and_slide()

# --- Funciones de Estado y Animación ---
func is_attacking():
	return animated_sprite.animation.begins_with("ataque") and animated_sprite.is_playing()

func update_animation(direction):
	if not is_attacking():
		if direction > 0:
			animated_sprite.flip_h = false
		elif direction < 0:
			animated_sprite.flip_h = true

	if is_attacking() or animated_sprite.animation == "hurt":
		return

	if Input.is_action_just_pressed("ataque"):
		animated_sprite.play("ataque")
		sword_hitbox.monitoring = true
		sword_sound.play()
		return
		
	if Input.is_action_just_pressed("ataque2"):
		animated_sprite.play("ataque2")
		sword_hitbox.monitoring = true
		sword_sound.play()
		return

	if Input.is_action_just_pressed("fire_attack") and has_fire_power:
		animated_sprite.play("ataque_fuego")
		fire_hitbox.monitoring = true
		fire_sound.play()
		return
		
	if not is_on_floor():
		animated_sprite.play("fall" if velocity.y > 0 else "jump")
	else:
		if direction != 0:
			if Input.is_action_pressed("run"):
				animated_sprite.play("run")
			else:
				animated_sprite.play("walk")
		else:
			animated_sprite.play("idle")

# --- Lógica de Habilidades y Daño ---
func collect_fire_power():
	print("¡Poder de fuego adquirido!")
	has_fire_power = true
	fire_power_collected.emit()

func take_damage():
	if is_invincible or current_health <= 0:
		return

	current_health -= 1
	health_changed.emit(current_health)
	is_invincible = true
	invincibility_timer.start(0.5)
	
	if current_health > 0:
		animated_sprite.play("hurt")
	else:
		die()

func die():
	print("El jugador ha sido derrotado.")
	animated_sprite.play("deathr")
	player_died.emit()
	set_physics_process(false)

# --- Conexiones de Señales ---
func _on_animation_finished():
	var anim_name = animated_sprite.animation
	
	if anim_name.begins_with("ataque"):
		animated_sprite.play("idle")
		if anim_name == "ataque_fuego":
			fire_hitbox.monitoring = false
		else:
			sword_hitbox.monitoring = false
	
	elif anim_name == "hurt":
		animated_sprite.play("idle")

	elif anim_name == "death":
		queue_free()

func _on_invincibility_timer_timeout():
	is_invincible = false

# --- Conexión para los Hitboxes ---
func _on_sword_hitbox_body_entered(body):
	if body.has_method("take_damage"):
		body.take_damage()
	# ¡CORREGIDO! Se usa set_deferred para apagar el hitbox de forma segura y evitar el error.
	sword_hitbox.set_deferred("monitoring", false)

func _on_fire_hitbox_body_entered(body):
	if body.has_method("take_fire_damage"):
		body.take_fire_damage()
	elif body.has_method("take_damage"):
		body.take_damage()

func _on_zona_muerte_body_entered(_body):
	die()
