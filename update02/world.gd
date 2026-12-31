extends Node3D
const NPC = preload("res://update02/npc.gd")
const TouchControls = preload("res://update02/touch_controls.gd")
const Vehicle = preload("res://update02/vehicle.gd")
var touch: Control = null
var pivot := Node3D.new()
var player := CharacterBody3D.new()
var sun := DirectionalLight3D.new()
var people: Array = []
var hud := Label.new()
var panel := PanelContainer.new()
var box := VBoxContainer.new()
var minutes := 9.0 * 60.0
var day := 1
var car: Node3D
var in_car := false

func _ready() -> void:
    _lighting()
    _build_city()
    _build_player()
    _build_vehicle()
    for id in NPCManager.npcs:
        var n := NPC.new()
        add_child(n)
        n.setup(id)
        people.append(n)
    _build_ui()

func _lighting() -> void:
    sun.rotation_degrees = Vector3(-55, 25, 0)
    sun.shadow_enabled = not OS.has_feature("web")
    add_child(sun)
    var env := WorldEnvironment.new()
    env.environment = Environment.new()
    env.environment.background_mode = Environment.BG_SKY
    env.environment.sky = Sky.new()
    env.environment.sky.sky_material = ProceduralSkyMaterial.new()
    env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.environment.ambient_light_color = Color(0.55, 0.57, 0.62)
    env.environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
    add_child(env)

func _build_city() -> void:
    _block(Vector3(0,-0.5,0), Vector3(150,1,150), Color("6b716e"))
    # Two asphalt streets and sidewalks.
    _block(Vector3(0,0.03,0), Vector3(120,0.08,12), Color("34383b"))
    _block(Vector3(0,0.05,0), Vector3(12,0.1,90), Color("34383b"))
    for x in range(-55, 56, 8):
        _block(Vector3(x,0.09,0), Vector3(4,0.025,0.16), Color("e8dfb8"))
    for z in range(-42, 43, 8):
        _block(Vector3(0,0.10,z), Vector3(0.16,0.025,4), Color("e8dfb8"))
    # Sidewalks.
    for z in [-7.5,7.5]: _block(Vector3(0,0.18,z), Vector3(120,0.25,3), Color("a6a39a"))
    for x in [-7.5,7.5]: _block(Vector3(x,0.18,0), Vector3(3,0.25,90), Color("a6a39a"))
    # 120 procedurally varied building instances across the district.
    var palettes := [Color("b9a58c"),Color("c7c2b7"),Color("9eaa9d"),Color("b47e68"),Color("d1c7b3"),Color("8f9ba7")]
    var rng := RandomNumberGenerator.new(); rng.seed = 2027
    var count := 0
    for row in range(8):
        for col in range(15):
            var side := -1.0 if row % 2 == 0 else 1.0
            var x := -52.0 + col * 7.4
            var z := side * (14.0 + int(row / 2) * 17.0)
            var h := rng.randf_range(7.0, 19.0)
            var w := rng.randf_range(5.2, 6.7)
            _building(Vector3(x,h/2,z), Vector3(w,h, rng.randf_range(6.0,10.0)), palettes[rng.randi_range(0,palettes.size()-1)], count)
            count += 1
    # Shop row near spawn: colorful awnings and signs.
    for i in 8:
        var x := -28.0 + i * 8.0
        _block(Vector3(x,1.5,10.5),Vector3(6.5,3,4),Color("c4a77d"))
        _block(Vector3(x,2.8,8.35),Vector3(5.8,0.35,0.15),[Color("b64e42"),Color("4c7890"),Color("678b62")][i%3])
        _block(Vector3(x,1.5,8.25),Vector3(3.2,1.5,0.08),Color("83a9b8"))
    # Street lamps.
    for x in range(-48,49,16):
        _block(Vector3(x,2.2,9.3),Vector3(0.12,4.4,0.12),Color("34383a"))
        _block(Vector3(x+0.55,4.35,9.3),Vector3(1.1,0.1,0.1),Color("34383a"))

func _building(pos: Vector3, dims: Vector3, color: Color, index: int) -> void:
    _block(pos,dims,color)
    var floors := max(2,int(dims.y/3.0))
    for floor in floors:
        for col in 2:
            var wx := pos.x - dims.x*0.25 + col*dims.x*0.5
            var wz := pos.z - dims.z*0.5 - 0.055 if pos.z < 0 else pos.z + dims.z*0.5 + 0.055
            _block(Vector3(wx,0.8+floor*2.65,wz),Vector3(0.85,1.05,0.08),Color("71909d"))
    _block(Vector3(pos.x,pos.y+dims.y*0.5+0.12,pos.z),Vector3(dims.x+0.25,0.24,dims.z+0.25),Color("56595b"))

func _block(pos: Vector3, dims: Vector3, color: Color) -> void:
    var b := MeshInstance3D.new()
    var mesh := BoxMesh.new(); mesh.size = dims
    var mat := StandardMaterial3D.new(); mat.albedo_color = color; mat.roughness = 0.88
    mesh.material = mat; b.mesh = mesh; b.position = pos
    add_child(b)

func _build_player() -> void:
    var shape := CollisionShape3D.new(); shape.shape = CapsuleShape3D.new(); shape.position.y = 0.9
    player.add_child(shape)
    var body := MeshInstance3D.new(); var capsule := CapsuleMesh.new(); capsule.radius=0.35; capsule.height=1.8
    var mat := StandardMaterial3D.new(); mat.albedo_color=Color("34495e"); capsule.material=mat
    body.mesh=capsule; body.position.y=0.9; player.add_child(body)
    pivot.position = Vector3(0,1.5,0)
    var cam := Camera3D.new(); cam.position=Vector3(0,3.2,6.5); cam.rotation_degrees.x=-18; cam.current=true
    pivot.add_child(cam); player.add_child(pivot)
    player.position=Vector3(0,0,20); add_child(player)

func _build_vehicle() -> void:
    car = Vehicle.new(); car.position=Vector3(4,0,20); add_child(car)

func _build_ui() -> void:
    var ui := CanvasLayer.new(); add_child(ui)
    hud.position=Vector2(16,12); hud.add_theme_font_size_override("font_size",18); ui.add_child(hud)
    panel.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE); panel.grow_vertical=Control.GROW_DIRECTION_BEGIN
    panel.add_child(box); panel.hide(); ui.add_child(panel)
    if DisplayServer.is_touchscreen_available() or OS.has_feature("web"):
        touch=TouchControls.new(); ui.add_child(touch); ui.move_child(touch,panel.get_index())
        touch.interact_pressed.connect(_interact)

func _physics_process(delta: float) -> void:
    minutes += delta*2.0
    if minutes >= 1440.0: minutes-=1440.0; day+=1
    var hour:=int(minutes/60); sun.light_energy=1.0 if hour>=7 and hour<19 else 0.15
    for n in people: n.routine(hour,delta)
    var dir:=Vector3.ZERO
    var throttle:=0.0; var brake:=0.0
    if not panel.visible:
        if Input.is_physical_key_pressed(KEY_W): dir.z-=1
        if Input.is_physical_key_pressed(KEY_S): dir.z+=1
        if Input.is_physical_key_pressed(KEY_A): dir.x-=1
        if Input.is_physical_key_pressed(KEY_D): dir.x+=1
        if Input.is_physical_key_pressed(KEY_W): throttle=1.0
        if Input.is_physical_key_pressed(KEY_S): brake=1.0
    if touch:
        touch.set_enabled(not panel.visible)
        if not panel.visible:
            dir += Vector3(touch.move.x,0,touch.move.y)
            var look:Vector2=touch.take_look(); pivot.rotation.y-=look.x*0.006
            pivot.rotation.x=clampf(pivot.rotation.x-look.y*0.004,-0.35,0.3)
            throttle=maxf(throttle,touch.throttle); brake=maxf(brake,touch.brake)
    if in_car:
        var turn := Input.get_axis("ui_right","ui_left")
        if touch: turn += touch.steer
        car.drive(delta,throttle,brake,turn)
        player.global_position=car.global_position+Vector3(0,0.1,0)
        car.global_position.y=0
    else:
        player.velocity=dir.limit_length(1.0).rotated(Vector3.UP,pivot.rotation.y)*6.0
        player.move_and_slide()
    hud.text="Gün %d  %02d:%02d   Para: %d TL
%s
%s" % [day,hour,int(minutes)%60,EconomyManager.cash,"Araç: W gaz / S fren / A-D direksiyon / E in-bin" if in_car else "WASD: yürü   E: konuş / araca bin",QuestManager.tracker()]

func _unhandled_key_input(event: InputEvent) -> void:
    if event.pressed and not event.echo and event.physical_keycode==KEY_E: _interact()

func _interact() -> void:
    if panel.visible: return
    if not in_car and player.global_position.distance_to(car.global_position)<3.5:
        in_car=true; player.hide(); return
    if in_car:
        in_car=false; player.show(); player.global_position=car.global_position+Vector3(2,0,0); return
    var best=null
    for n in people:
        var dist:float=n.position.distance_to(player.position)
        if dist<3.0 and (best==null or dist<best.position.distance_to(player.position)): best=n
    if best: _talk(best.id)

func _talk(id: String) -> void:
    var quest:Dictionary=QuestManager.turn_in_at(id)
    if not quest.is_empty():
        var options=[]
        for i in quest.choices.size(): options.append([quest.choices[i].label,func(): _say(id,QuestManager.complete(quest.id,i))])
        _say(id,quest.title+" — Ne diyeceksin?",options); return
    var line:String=NPCManager.talk(id)
    quest=QuestManager.offer_from(id)
    if quest.is_empty(): _say(id,line)
    else: _say(id,line+"
"+quest.text,[["Görevi kabul et",_accept.bind(quest.id)]])
    QuestManager.save_game()

func _say(id: String, text: String, options: Array=[]) -> void:
    for c in box.get_children(): c.queue_free()
    var label:=Label.new(); label.text=NPCManager.npcs[id].name+": "+text
    label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART; box.add_child(label)
    for o in options+[["Kapat",panel.hide]]:
        var b:=Button.new(); b.text=o[0]; b.custom_minimum_size.y=56 if touch else 38
        b.focus_mode=Control.FOCUS_NONE; b.pressed.connect(o[1]); box.add_child(b)
    panel.show()

func _accept(quest_id: String) -> void:
    QuestManager.accept(quest_id); panel.hide()
