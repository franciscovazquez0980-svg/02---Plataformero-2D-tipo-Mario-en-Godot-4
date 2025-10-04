# enemigo.gd
extends CharacterBody2D

# --- Variables de Comportamiento ---
@export var speed: float = 70.0
@export var attack_range: float = 50.0
@export var patrol_point_a: Marker2D
@export var patrol_point_b: Marker2D

# --- Variables de Físicas ---
@export var gravity: int = 800

# --- Variables de Combate ---
@export var max_health: int = 2
var current_health: int
var can_attack: bool = true

# --- Nodos Hijos ---
@onready var animated_sprite = $AnimatedSprite2D
@onready var area_deteccion = $AreaDeteccion
@onready var attack_cooldown = $AttackCooldown
@onready var collision_shape = $CollisionShape2D
@onready var enemy_hitbox = $EnemyHitbox

# --- Variables Internas ---
var player_ref = null
var is_chasing = false
var patrol_target = null

# --- Inicialización ---
func _ready():
	current_health = max_health
	enemy_hitbox.monitoring = false
	if patrol_point_a:
		patrol_target = patrol_point_a.global_position
	# Conexiones de señales
	attack_cooldown.timeout.connect(_on_attack_cooldown_timeout)
	animated_sprite.animation_finished.connect(_on_animation_finished)

# --- Bucle Físico Principal ---
func _physics_process(delta):
	# ¡CORREGIDO! Se cambió "ataque uno" por "ataque".
	if animated_sprite.animation in ["hurt", "ataque", "dead"]:
		if not is_on_floor():
			velocity.y += gravity * delta
		move_and_slide()
		return

	if not is_on_floor():
		velocity.y += gravity * delta

	if is_chasing and player_ref:
		chase_player()
	else:
		patrol()

	move_and_slide()
	update_sprite_direction()

# --- Funciones de Combate ---
func take_damage():
	if current_health <= 0: return
	current_health -= 1
	if current_health > 0:
		animated_sprite.play("hurt")
	else:
		die()

# ¡NUEVO! Función para recibir daño de fuego (muerte instantánea)
func take_fire_damage():
	if current_health <= 0: return
	current_health = 0
	die()

func die():
	animated_sprite.play("dead")
	# ¡CORREGIDO! Se usa set_deferred para evitar errores al deshabilitar la colisión.
	collision_shape.set_deferred("disabled", true)
	set_collision_layer_value(3, false)

func attack():
	can_attack = false
	velocity.x = 0
	# ¡CORREGIDO! Se cambió "ataque uno" por "ataque". Revisa que este sea el nombre correcto en tu AnimatedSprite2D.
	animated_sprite.play("ataque")
	enemy_hitbox.monitoring = true
	attack_cooldown.start(1.5)

# --- Lógica de Comportamiento ---
func chase_player():
	if global_position.distance_to(player_ref.global_position) <= attack_range:
		if can_attack:
			attack()
		else:
			velocity.x = 0
			animated_sprite.play("reposo")
	else:
		var direction = (player_ref.global_position - global_position).normalized()
		velocity.x = direction.x * speed
		animated_sprite.play("caminar")

func patrol():
	if not patrol_point_a:
		velocity.x = 0
		animated_sprite.play("reposo")
		return

	var direction = (patrol_target - global_position).normalized()
	velocity.x = direction.x * speed
	animated_sprite.play("caminar")

	if global_position.distance_to(patrol_target) < 10:
		patrol_target = patrol_point_b.global_position if patrol_target == patrol_point_a.global_position else patrol_point_a.global_position

func update_sprite_direction():
	if player_ref and is_chasing:
		animated_sprite.flip_h = player_ref.global_position.x < global_position.x
	else:
		if velocity.x > 0.1: animated_sprite.flip_h = false
		elif velocity.x < -0.1: animated_sprite.flip_h = true

# --- Conexión de Señales ---
func _on_area_deteccion_body_entered(body):
	if body.is_in_group("player"):
		player_ref = body
		is_chasing = true

func _on_area_deteccion_body_exited(body):
	if body.is_in_group("player"):
		player_ref = null
		is_chasing = false

func _on_attack_cooldown_timeout():
	can_attack = true

func _on_animation_finished():
	# ¡CORREGIDO! Se cambió "ataque uno" por "ataque".
	if animated_sprite.animation == "ataque":
		enemy_hitbox.monitoring = false
		var bodies = area_deteccion.get_overlapping_bodies()
		is_chasing = false
		for body in bodies:
			if body.is_in_group("player"): is_chasing = true
	
	elif animated_sprite.animation == "hurt":
		animated_sprite.play("reposo")

	elif animated_sprite.animation == "dead":
		queue_free()

func _on_enemy_hitbox_body_entered(body):
	print("¡El enemigo te ha golpeado!")
	if body.has_method("take_damage"):
		body.take_damage()
	# ¡CORREGIDO! Se usa set_deferred para apagar el hitbox de forma segura.
	enemy_hitbox.set_deferred("monitoring", false)
