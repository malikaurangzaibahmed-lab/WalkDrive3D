extends Node3D
class_name CameraRigController

@export var target: Node3D
@export var follow_speed: float = 7.5
@export var distance: float = 6.5
@export var height: float = 2.6
var yaw: float = 0.0
var pitch: float = -0.22

func _process(delta: float) -> void:
	if target == null:
		return
	var desired := target.global_position + Vector3(0, height, 0)
	global_position = global_position.lerp(desired, 1.0 - exp(-follow_speed * delta))
	rotation = Vector3(pitch, yaw, 0)

func add_look_delta(delta_xy: Vector2) -> void:
	yaw -= delta_xy.x * 0.006
	pitch = clamp(pitch - delta_xy.y * 0.005, -0.85, 0.2)
