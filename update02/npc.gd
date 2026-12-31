extends Node3D
var id := ""
var phase := 0.0
var _home := Vector3.ZERO
var _work := Vector3.ZERO

func setup(npc_id: String) -> void:
    id = npc_id
    var d: Dictionary = NPCManager.npcs[id]
    _home = Vector3(d.home[0], 0, d.home[1])
    _work = Vector3(d.work[0], 0, d.work[1])
    position = _work
    scale = Vector3.ONE * float(d.height)
    phase = float(int(id.trim_prefix("n"))) * 0.37
    _make_person(Color(d.shirt), Color(d.pants))
    var label := Label3D.new()
    label.text = d.name
    label.position.y = 2.05
    label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
    label.font_size =  thirty_two()
    label.pixel_size = 0.004
    add_child(label)

func thirty_two() -> int:
    return 32

func _make_person(shirt: Color, pants: Color) -> void:
    _piece(CapsuleMesh.new(), Vector3(0, 1.18, 0), shirt, Vector3(0.43, 0.55, 0.28))
    _piece(CapsuleMesh.new(), Vector3(-0.14, 0.48, 0), pants, Vector3(0.17, 0.48, 0.19))
    _piece(CapsuleMesh.new(), Vector3(0.14, 0.48, 0), pants, Vector3(0.17, 0.48, 0.19))
    _piece(SphereMesh.new(), Vector3(0, 1.82, 0), Color("d7a27c"), Vector3(0.29, 0.31, 0.27))
    _piece(CapsuleMesh.new(), Vector3(-0.31, 1.18, 0), shirt, Vector3(0.13, 0.43, 0.14))
    _piece(CapsuleMesh.new(), Vector3(0.31, 1.18, 0), shirt, Vector3(0.13, 0.43, 0.14))
    _piece(SphereMesh.new(), Vector3(0, 2.03, -0.015), Color("30251f"), Vector3(0.29, 0.12, 0.27))

func _piece(mesh: Mesh, pos: Vector3, color: Color, dims: Vector3) -> void:
    var part := MeshInstance3D.new()
    if mesh is CapsuleMesh:
        mesh.radius = 0.5
        mesh.height = 1.4
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.9
    part.mesh = mesh
    part.material_override = mat
    part.position = pos
    part.scale = dims
    add_child(part)

func routine(hour: int, delta: float) -> void:
    var d: Dictionary = NPCManager.npcs[id]
    var target: Vector3 = _work if hour >= 8 and hour < 18 else _home
    var old := position
    position = position.move_toward(target, 1.1 * delta)
    if position.distance_to(old) > 0.001:
        look_at(Vector3(target.x, position.y, target.z), Vector3.UP)
