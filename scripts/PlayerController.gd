extends CharacterBody3D
class_name PlayerController

@export var walk_speed: float = 5.5
@export var sprint_speed: float = 9.5
@export var jump_velocity: float = 5.2
@export var rotation_speed: float = 12.0

var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var touch_move: Vector2 = Vector2.ZERO
var is_sprinting: bool = false
var active: bool = true
var nearby_vehicle: Node3D = null

@onready var mesh: Node3D = $MeshInstance3D

func _physics_process(delta: float) -> void:
	if not active:
		return
	if not is_on_floor():
		velocity.y -= gravity * delta

	var input_dir := Vector2.ZERO
	if touch_move.length() > 0.05:
		input_dir = touch_move
	else:
		input_dir.x = Input.get_axis("ui_left", "ui_right")
		input_dir.y = Input.get_axis("ui_up", "ui_down")

	var cam := get_viewport().get_camera_3d()
	var dir := Vector3.ZERO
	if cam and input_dir.length() > 0.05:
		var forward := -cam.global_transform.basis.z
		var right := cam.global_transform.basis.x
		forward.y = 0
		right.y = 0
		dir = (forward.normalized() * -input_dir.y + right.normalized() * input_dir.x).normalized()

	var target_speed := sprint_speed if is_sprinting else walk_speed
	if dir.length() > 0.01:
		velocity.x = move_toward(velocity.x, dir.x * target_speed, 28.0 * delta)
		velocity.z = move_toward(velocity.z, dir.z * target_speed, 28.0 * delta)
		var target_yaw := atan2(dir.x, dir.z)
		mesh.rotation.y = lerp_angle(mesh.rotation.y, target_yaw, rotation_speed * delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, 24.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, 24.0 * delta)

	move_and_slide()

func trigger_jump() -> void:
	if active and is_on_floor():
		velocity.y = jump_velocity
