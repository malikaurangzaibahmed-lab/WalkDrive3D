extends Node3D

@export_range(1, 12) var traffic_count := 5
@export var cruise_speed := 7.5
var route: Array[Vector3] = [Vector3(-42, 0.35, -12), Vector3(-12, 0.35, -12), Vector3(18, 0.35, -12), Vector3(42, 0.35, -12), Vector3(42, 0.35, 12), Vector3(12, 0.35, 12), Vector3(-18, 0.35, 12), Vector3(-42, 0.35, 12)]
var cars: Array[Dictionary] = []
var rng := RandomNumberGenerator.new()

func _ready() -> void:
	rng.randomize()
	for i in range(traffic_count):
		var car := _make_car(i)
		add_child(car)
		var index := (i * 2) % route.size()
		car.position = route[index]
		cars.append({"node": car, "index": index, "speed": cruise_speed * rng.randf_range(0.75, 1.15), "wait": 0.0})

func _physics_process(delta: float) -> void:
	for data in cars:
		var car: Node3D = data.node
		var index: int = data.index
		var target: Vector3 = route[(index + 1) % route.size()]
		var to_target := target - car.position
		if to_target.length() < 1.3:
			data.index = (index + 1) % route.size()
			data.node = car
			continue
		var blocked := false
		for other in cars:
			if other.node != car and car.global_position.distance_to(other.node.global_position) < 3.2 and car.global_position.direction_to(other.node.global_position).dot(-car.global_transform.basis.z) > 0.35:
				blocked = true
				break
		var speed: float = float(data.speed) * (0.0 if blocked else 1.0)
		car.position += to_target.normalized() * speed * delta
		car.look_at(target, Vector3.UP)

func _make_car(seed: int) -> Node3D:
	var root := Node3D.new()
	root.name = "TrafficVehicle_%02d" % seed
	var body := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(1.65, 0.75, 3.0)
	body.mesh = mesh
	body.position.y = 0.55
	var mat := StandardMaterial3D.new()
	mat.albedo_color = [Color("#c45b43"), Color("#d4d0c5"), Color("#526c78"), Color("#b9a36c")][seed % 4]
	mat.roughness = 0.48
	body.material_override = mat
	root.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.35, 0.65, 1.45)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.18, -0.15)
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color("#34434a")
	cabin.material_override = glass
	root.add_child(cabin)
	return root
