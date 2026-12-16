extends VehicleBody3D
class_name VehicleController

@export var max_engine_force: float = 45.0
@export var max_brake_force: float = 42.0
@export var max_steer_angle: float = 0.42
@export var steering_response: float = 2.8

var driver: Node3D = null
var touch_throttle: float = 0.0
var touch_steer: float = 0.0
var touch_brake: bool = false

@onready var exit_point: Marker3D = $ExitPoint

func _physics_process(delta: float) -> void:
	if driver == null:
		engine_force = 0.0
		brake = 12.0
		steering = move_toward(steering, 0.0, steering_response * delta)
		return
	var throttle_input := touch_throttle
	var steer_input := touch_steer
	if abs(throttle_input) < 0.05:
		throttle_input = Input.get_axis("ui_down", "ui_up")
	if abs(steer_input) < 0.05:
		steer_input = Input.get_axis("ui_right", "ui_left")
	steering = move_toward(steering, steer_input * max_steer_angle, steering_response * delta)
	engine_force = throttle_input * max_engine_force
	brake = max_brake_force if touch_brake else (18.0 if abs(throttle_input) < 0.04 else 0.0)

func get_speed_kmh() -> int:
	return int(linear_velocity.length() * 3.6)
