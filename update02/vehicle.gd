extends Node3D
var speed := 0.0
var steering := 0.0
var driving := false
const MAX_SPEED := 18.0
const ACCEL := 12.0
const BRAKE := 20.0

func _ready() -> void:
    _box(Vector3(0, 0.85, 0), Vector3(2.0, 0.75, 4.0), Color("d7dce2"))
    _box(Vector3(0, 1.48, -0.15), Vector3(1.65, 0.65, 1.9), Color("8fb4c9"))
    _box(Vector3(0, 0.45, 0), Vector3(1.9, 0.18, 3.8), Color("25282b"))
    for x in [-1.02, 1.02]:
        for z in [-1.25, 1.25]:
            var wheel := MeshInstance3D.new()
            var m := CylinderMesh.new()
            m.top_radius = 0.38
            m.bottom_radius = 0.38
            m.height = 0.22
            var mat := StandardMaterial3D.new()
            mat.albedo_color = Color("202020")
            m.material = mat
            wheel.mesh = m
            wheel.position = Vector3(x, 0.42, z)
            wheel.rotation.z = PI / 2
            add_child(wheel)
    _box(Vector3(0.65, 0.9, -2.02), Vector3(0.25, 0.2, 0.08), Color("fff0b0"))
    _box(Vector3(-0.65, 0.9, -2.02), Vector3(0.25, 0.2, 0.08), Color("fff0b0"))

func _box(pos: Vector3, dims: Vector3, color: Color) -> void:
    var part := MeshInstance3D.new()
    var mesh := BoxMesh.new()
    mesh.size = dims
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.72
    mesh.material = mat
    part.mesh = mesh
    part.position = pos
    add_child(part)

func drive(delta: float, throttle: float, brake: float, turn: float) -> void:
    if throttle > 0.0:
        speed = move_toward(speed, MAX_SPEED * throttle, ACCEL * delta)
    elif brake > 0.0:
        speed = move_toward(speed, 0.0, BRAKE * delta)
    else:
        speed = move_toward(speed, 0.0, 4.0 * delta)
    steering = move_toward(steering, turn, 3.0 * delta)
    rotation.y -= steering * clampf(absf(speed) / MAX_SPEED, 0.15, 1.0) * delta
    position += -global_transform.basis.z * speed * delta
