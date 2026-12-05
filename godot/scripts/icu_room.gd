extends Node3D

const WaveformDisplay = preload("res://scripts/waveform_display.gd")

var monitor_values: Label
var elapsed := 0.0

func _ready() -> void:
	_build_room()
	_build_bed_and_patient()
	_build_equipment()
	_build_camera()
	_build_lighting()
	_build_interface()

func _process(delta: float) -> void:
	elapsed += delta
	if monitor_values:
		monitor_values.text = "HR 128    BP 78/42    MAP 54\nSpO2 88%    RR 30    TEMP 39.1 C"

func _material(colour: Color, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	mat.metallic = metallic
	mat.roughness = 0.65
	return mat

func _box(parent: Node3D, title: String, dimensions: Vector3, location: Vector3, colour: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	item.name = title
	var mesh := BoxMesh.new()
	mesh.size = dimensions
	item.mesh = mesh
	item.position = location
	item.material_override = _material(colour)
	parent.add_child(item)
	return item

func _label(parent: Node3D, message: String, location: Vector3, font_size: int = 32) -> void:
	var label := Label3D.new()
	label.text = message
	label.position = location
	label.font_size = font_size
	label.pixel_size = 0.004
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.modulate = Color(0.8, 0.95, 1.0)
	parent.add_child(label)

func _build_room() -> void:
	_box(self, "Floor", Vector3(12, 0.2, 10), Vector3(0, -0.15, 0), Color(0.20, 0.24, 0.28))
	_box(self, "Rear wall", Vector3(12, 4, 0.2), Vector3(0, 1.85, -4.8), Color(0.72, 0.76, 0.78))
	_box(self, "Left wall", Vector3(0.2, 4, 10), Vector3(-5.9, 1.85, 0), Color(0.63, 0.69, 0.72))
	_box(self, "Right wall", Vector3(0.2, 4, 10), Vector3(5.9, 1.85, 0), Color(0.63, 0.69, 0.72))
	_box(self, "Ceiling light", Vector3(3.0, 0.08, 0.7), Vector3(0, 3.75, -1.5), Color(0.88, 0.94, 1.0))
	_box(self, "Window", Vector3(2.2, 1.5, 0.04), Vector3(-3.0, 2.1, -4.68), Color(0.20, 0.48, 0.63))

func _build_bed_and_patient() -> void:
	var bed := Node3D.new()
	bed.name = "PatientBed"
	add_child(bed)
	_box(bed, "Bed base", Vector3(2.8, 0.16, 1.2), Vector3(0, 0.75, 0), Color(0.30, 0.35, 0.39))
	_box(bed, "Mattress", Vector3(2.65, 0.22, 1.12), Vector3(0, 0.96, 0), Color(0.77, 0.82, 0.84))
	_box(bed, "Bed head", Vector3(0.12, 0.75, 1.25), Vector3(-1.42, 1.1, 0), Color(0.45, 0.52, 0.56))
	_box(bed, "Bed foot", Vector3(0.12, 0.65, 1.25), Vector3(1.42, 1.05, 0), Color(0.45, 0.52, 0.56))
	for x in [-1.0, 1.0]:
		for z in [-0.42, 0.42]:
			_box(bed, "Bed leg", Vector3(0.10, 0.75, 0.10), Vector3(x, 0.35, z), Color(0.35, 0.40, 0.44))

	var patient := Node3D.new()
	patient.name = "Patient"
	patient.position = Vector3(0, 1.2, 0)
	bed.add_child(patient)

	var torso := MeshInstance3D.new()
	var body_mesh := CapsuleMesh.new()
	body_mesh.radius = 0.29
	body_mesh.height = 1.25
	torso.mesh = body_mesh
	torso.rotation.z = PI / 2
	torso.position = Vector3(0.05, 0.20, 0)
	torso.material_override = _material(Color(0.78, 0.58, 0.47))
	patient.add_child(torso)

	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	head.mesh = head_mesh
	head.position = Vector3(-0.82, 0.20, 0)
	head.material_override = _material(Color(0.78, 0.58, 0.47))
	patient.add_child(head)

	_box(patient, "Patient gown", Vector3(1.1, 0.12, 0.65), Vector3(0.0, 0.38, 0), Color(0.24, 0.53, 0.65))
	_label(patient, "PATIENT", Vector3(0, 0.85, 0.65), 24)

func _build_equipment() -> void:
	# Bedside monitor
	var monitor := Node3D.new()
	monitor.name = "BedsideMonitor"
	monitor.position = Vector3(-2.25, 0, -0.5)
	add_child(monitor)
	_box(monitor, "Monitor stand", Vector3(0.12, 1.5, 0.12), Vector3(0, 0.8, 0), Color(0.35, 0.40, 0.44))
	_box(monitor, "Monitor housing", Vector3(1.15, 0.85, 0.18), Vector3(0, 1.8, 0), Color(0.10, 0.14, 0.17))
	_box(monitor, "Monitor screen", Vector3(1.02, 0.70, 0.025), Vector3(0, 1.8, 0.105), Color(0.015, 0.06, 0.07))
	_label(monitor, "ICU MONITOR", Vector3(-0.48, 2.35, 0.15), 22)

	# Ventilator
	var vent := Node3D.new()
	vent.name = "MechanicalVentilator"
	vent.position = Vector3(2.25, 0, -0.4)
	add_child(vent)
	_box(vent, "Ventilator trolley", Vector3(0.65, 0.95, 0.55), Vector3(0, 0.65, 0), Color(0.77, 0.80, 0.81))
	_box(vent, "Ventilator display housing", Vector3(0.78, 0.65, 0.18), Vector3(0, 1.55, 0), Color(0.16, 0.21, 0.24))
	_box(vent, "Ventilator display", Vector3(0.65, 0.48, 0.025), Vector3(0, 1.55, 0.105), Color(0.04, 0.12, 0.14))
	_label(vent, "VENTILATOR", Vector3(-0.45, 2.05, 0.12), 22)
	_box(vent, "Breathing circuit", Vector3(0.08, 0.08, 0.85), Vector3(-0.5, 1.2, 0.25), Color(0.82, 0.85, 0.75))

	# Infusion pumps
	for i in range(2):
		var pump := Node3D.new()
		pump.name = "InfusionPump_%d" % i
		pump.position = Vector3(3.15, 1.7 + float(i) * 0.55, 0.25)
		add_child(pump)
		_box(pump, "Pump body", Vector3(0.42, 0.42, 0.22), Vector3.ZERO, Color(0.82, 0.84, 0.84))
		_box(pump, "Pump display", Vector3(0.28, 0.13, 0.025), Vector3(0, 0.06, 0.125), Color(0.02, 0.12, 0.14))
		_label(pump, "PUMP %d" % (i + 1), Vector3(-0.25, 0.32, 0.15), 15)

	_label(self, "VIRTUAL ICU  |  TRAINING ENVIRONMENT", Vector3(-3.5, 3.0, -3.8), 28)

func _build_camera() -> void:
	var camera := Camera3D.new()
	camera.name = "ICUCamera"
	camera.position = Vector3(5.8, 5.2, 7.8)
	camera.fov = 55
	add_child(camera)
	camera.look_at(Vector3(0, 1.0, 0), Vector3.UP)
	camera.current = true

func _build_lighting() -> void:
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-48, -28, 0)
	light.light_energy = 1.15
	add_child(light)
	var fill := OmniLight3D.new()
	fill.position = Vector3(0, 3.3, 1.0)
	fill.light_energy = 0.55
	fill.omni_range = 8
	add_child(fill)
	var environment := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.42, 0.48, 0.55)
	env.ambient_light_energy = 0.55
	environment.environment = env
	add_child(environment)

func _build_interface() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)

	var panel := PanelContainer.new()
	panel.position = Vector2(18, 18)
	panel.size = Vector2(390, 190)
	layer.add_child(panel)

	var column := VBoxContainer.new()
	panel.add_child(column)

	var heading := Label.new()
	heading.text = "BEDSIDE MONITOR  |  SIMULATION"
	heading.add_theme_font_size_override("font_size", 19)
	column.add_child(heading)

	monitor_values = Label.new()
	monitor_values.text = "HR 128    BP 78/42    MAP 54\nSpO2 88%    RR 30    TEMP 39.1 C"
	monitor_values.add_theme_font_size_override("font_size", 17)
	column.add_child(monitor_values)

	var waveform := WaveformDisplay.new()
	waveform.custom_minimum_size = Vector2(350, 75)
	column.add_child(waveform)

	var disclaimer := Label.new()
	disclaimer.text = "EDUCATIONAL SCENE — VALUES NOT YET PHYSIOLOGY-LINKED"
	disclaimer.add_theme_font_size_override("font_size", 11)
	column.add_child(disclaimer)
