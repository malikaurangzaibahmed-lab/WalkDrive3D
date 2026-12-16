extends Node3D

func _ready() -> void:
	_build_road(Vector3(0, 0.015, 0), Vector3(100, 0.08, 9))
	_build_road(Vector3(0, 0.02, 0), Vector3(9, 0.08, 100))
	for z in [-12.0, 12.0]:
		_build_road(Vector3(0, 0.025, z), Vector3(100, 0.08, 3.2))
	for x in [-12.0, 12.0]:
		_build_road(Vector3(x, 0.03, 0), Vector3(3.2, 0.08, 100))
	for i in range(18):
		var side := -1.0 if i % 2 == 0 else 1.0
		var building := MeshInstance3D.new()
		var box := BoxMesh.new()
		box.size = Vector3(5.5, 3.0 + float(i % 4) * 1.3, 5.5)
		building.mesh = box
		building.position = Vector3(side * (19.0 + float(i % 3) * 7.0), box.size.y * 0.5, -40.0 + float(i) * 4.7)
		var mat := StandardMaterial3D.new()
		mat.albedo_color = [Color("#c7c0b3"), Color("#9eaaa3"), Color("#b8a58e")][i % 3]
		mat.roughness = 0.9
		building.material_override = mat
		add_child(building)
	for i in range(22):
		var tree := Node3D.new()
		tree.position = Vector3(-48.0 + float(i) * 4.5, 0, 28.0 if i % 2 == 0 else -28.0)
		var trunk := MeshInstance3D.new()
		var trunk_mesh := CylinderMesh.new()
		trunk_mesh.top_radius = 0.18
		trunk_mesh.bottom_radius = 0.25
		trunk_mesh.height = 1.8
		trunk.mesh = trunk_mesh
		trunk.position.y = 0.9
		var bark := StandardMaterial3D.new()
		bark.albedo_color = Color("#79634d")
		trunk.material_override = bark
		tree.add_child(trunk)
		var crown := MeshInstance3D.new()
		var crown_mesh := SphereMesh.new()
		crown_mesh.radius = 1.35
		crown_mesh.height = 2.7
		crown.mesh = crown_mesh
		crown.position.y = 2.7
		var leaves := StandardMaterial3D.new()
		leaves.albedo_color = Color("#657b62")
		crown.material_override = leaves
		tree.add_child(crown)
		add_child(tree)

func _build_road(pos: Vector3, size: Vector3) -> void:
	var road := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	road.mesh = mesh
	road.position = pos
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color("#45494a")
	mat.roughness = 0.95
	road.material_override = mat
	add_child(road)
