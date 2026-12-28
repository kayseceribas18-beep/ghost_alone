extends CharacterBody2D

enum Direction { LEFT = -1, RIGHT = 1 }

@export var speed: float = 80.0
@export var start_direction: Direction = Direction.RIGHT
@export var turn_at_ledges: bool = true
@export var patrol_distance: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var ledge_ray: RayCast2D = $LedgeRay

var _dir: int = 1
var _start_x: float = 0.0
var _gravity: float = ProjectSettings.get_setting("physics/2d/default_gravity", 980.0)


func _ready() -> void:
	add_to_group("Traps")
	_dir = int(start_direction)
	_start_x = global_position.x
	_apply_facing()


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += _gravity * delta
	else:
		velocity.y = 0.0

	velocity.x = _dir * speed
	move_and_slide()

	var should_turn := is_on_wall()

	if not should_turn and turn_at_ledges and is_on_floor() and ledge_ray != null:
		ledge_ray.force_raycast_update()
		if not ledge_ray.is_colliding():
			should_turn = true

	if not should_turn and patrol_distance > 0.0:
		if abs(global_position.x - _start_x) >= patrol_distance:
			should_turn = true

	if should_turn:
		_dir *= -1
		_start_x = global_position.x
		_apply_facing()


func _apply_facing() -> void:
	if sprite != null:
		sprite.flip_h = (_dir < 0)
	if ledge_ray != null:
		var ray_x := absf(ledge_ray.position.x)
		ledge_ray.position.x = ray_x * _dir
