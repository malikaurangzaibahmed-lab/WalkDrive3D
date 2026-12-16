extends Node
class_name GameManager

signal mode_changed(mode: int)
signal pause_changed(paused: bool)

enum Mode { ON_FOOT, DRIVING }
var current_mode: Mode = Mode.ON_FOOT
var is_paused := true
var current_screen := "menu"
var cash := 1250
var autosave_elapsed := 0.0

@onready var player: PlayerController = get_parent().get_node("Player")
@onready var vehicle: VehicleController = get_parent().get_node("Vehicle")
@onready var cam_rig: CameraRigController = get_parent().get_node("CameraRig")
@onready var save_backend: SaveBackend = $SaveBackend

func _ready() -> void:
	cam_rig.target = player
	set_paused(true)
	var save := save_backend.load_local()
	cash = int(save.get("cash", cash))
	if save.has("player_pos") and save.player_pos is Array and save.player_pos.size() == 3:
		player.global_position = Vector3(save.player_pos[0], save.player_pos[1], save.player_pos[2])
	if save.has("car_pos") and save.car_pos is Array and save.car_pos.size() == 3:
		vehicle.global_position = Vector3(save.car_pos[0], save.car_pos[1], save.car_pos[2])

func _process(delta: float) -> void:
	if current_screen == "game" and not is_paused:
		autosave_elapsed += delta
		if autosave_elapsed >= 12.0:
			autosave_elapsed = 0.0
			save_progress()

func start_game() -> void:
	current_screen = "game"
	set_paused(false)

func set_paused(value: bool) -> void:
	is_paused = value
	get_tree().paused = value
	pause_changed.emit(value)

func toggle_pause() -> void:
	if current_screen == "game":
		set_paused(not is_paused)

func toggle_vehicle() -> void:
	if current_mode == Mode.ON_FOOT:
		if player.global_position.distance_to(vehicle.global_position) <= 5.0:
			current_mode = Mode.DRIVING
			player.active = false
			player.visible = false
			vehicle.driver = player
			cam_rig.target = vehicle
			cam_rig.distance = 9.0
			cam_rig.height = 3.2
	else:
		current_mode = Mode.ON_FOOT
		vehicle.driver = null
		player.global_position = vehicle.exit_point.global_position
		player.visible = true
		player.active = true
		cam_rig.target = player
		cam_rig.distance = 6.5
		cam_rig.height = 2.6
	mode_changed.emit(current_mode)
	save_progress()

func save_progress() -> void:
	save_backend.save_local(player.global_position, vehicle.global_position, cash)

func return_to_menu() -> void:
	save_progress()
	current_screen = "menu"
	if current_mode == Mode.DRIVING:
		toggle_vehicle()
	set_paused(true)

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if is_node_ready():
			save_progress()
